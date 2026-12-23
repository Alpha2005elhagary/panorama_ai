# Integration API for Panorama Stitching Mobile App
# This service connects to the Computer Vision panorama project WITHOUT
# modifying the original project code. It runs OpenCV stitching as a separate service.
#
# Requirements:
#   pip install fastapi uvicorn opencv-python-headless numpy python-multipart
#
# Run:
#   uvicorn main:app --host 0.0.0.0 --port 8000

import os
import time
import uuid
import json
import logging
import threading
import cv2
import numpy as np
from datetime import datetime
from pathlib import Path
from typing import Optional
from fastapi import FastAPI, File, Form, UploadFile, HTTPException
from fastapi.responses import JSONResponse
from fastapi.middleware.cors import CORSMiddleware
from fastapi.staticfiles import StaticFiles

logging.basicConfig(
    level=logging.INFO,
    format="%(asctime)s %(levelname)s %(name)s: %(message)s",
)
logger = logging.getLogger("panorama-api")

API_VERSION = "2.1.0"
app = FastAPI(title="Panorama Stitching Integration API", version=API_VERSION)

# Max upload size per image (MB), max images per request and max history records.
MAX_UPLOAD_MB = int(os.environ.get("MAX_UPLOAD_MB", "25"))
MAX_IMAGES = int(os.environ.get("MAX_IMAGES", "8"))
MAX_HISTORY_RECORDS = int(os.environ.get("MAX_HISTORY_RECORDS", "200"))

# Serializes metadata file access so concurrent requests cannot corrupt it.
_metadata_lock = threading.Lock()

# Enable CORS for mobile/web clients (no cookies are used by this API).
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=False,
    allow_methods=["*"],
    allow_headers=["*"],
)

# Directories. Allow overriding the data directory for persistent cloud disks.
BASE_DIR = Path(__file__).resolve().parent
DATA_DIR = Path(os.environ.get("PANORAMA_DATA_DIR", str(BASE_DIR)))
UPLOADS_DIR = DATA_DIR / "uploads"
RESULTS_DIR = DATA_DIR / "results"
METADATA_FILE = DATA_DIR / "metadata.json"

UPLOADS_DIR.mkdir(parents=True, exist_ok=True)
RESULTS_DIR.mkdir(parents=True, exist_ok=True)

# Serve stitched panoramas so the mobile app can display/download them.
app.mount("/results", StaticFiles(directory=str(RESULTS_DIR)), name="results")

if not METADATA_FILE.exists():
    METADATA_FILE.write_text(json.dumps([], indent=2), encoding="utf-8")


def load_metadata():
    if not METADATA_FILE.exists():
        return []
    try:
        return json.loads(METADATA_FILE.read_text(encoding="utf-8"))
    except (json.JSONDecodeError, OSError):
        return []


def save_metadata(data):
    tmp = METADATA_FILE.with_suffix(".json.tmp")
    tmp.write_text(json.dumps(data, indent=2), encoding="utf-8")
    tmp.replace(METADATA_FILE)


def _remove_files(records):
    for record in records:
        for key in ("image1_path", "image2_path", "panorama_path"):
            raw = record.get(key)
            if not raw:
                continue
            try:
                Path(raw).unlink(missing_ok=True)
            except OSError:
                pass


def _prune_history(metadata):
    """Keep only the newest MAX_HISTORY_RECORDS entries to bound disk use."""
    if len(metadata) <= MAX_HISTORY_RECORDS:
        return metadata
    old = metadata[: len(metadata) - MAX_HISTORY_RECORDS]
    _remove_files(old)
    return metadata[len(metadata) - MAX_HISTORY_RECORDS :]


def count_keypoints(image) -> int:
    """Estimate matched features using ORB keypoints for telemetry."""
    try:
        gray = cv2.cvtColor(image, cv2.COLOR_BGR2GRAY)
        orb = cv2.ORB_create(nfeatures=5000)
        keypoints = orb.detect(gray, None)
        return len(keypoints)
    except cv2.error:
        return 0


def _resize_for_resolution(images, resolution: str):
    """Downscale input frames according to the selected output resolution."""
    limits = {"original": 3200, "balanced1080p": 2160, "fastPreview": 1280}
    max_side = limits.get(resolution, 2600)
    if max_side is None:
        return images
    resized = []
    for image in images:
        h, w = image.shape[:2]
        longest = max(h, w)
        if longest <= max_side:
            resized.append(image)
            continue
        scale = max_side / float(longest)
        resized.append(cv2.resize(image, (int(w * scale), int(h * scale))))
    return resized


def _stitch_pair_notebook(img1_bgr, img2_bgr):
    """Stitch one overlapping pair with the exact CV-lab notebook logic.

    Pipeline (same as Untitled22 (1).ipynb):
      grayscale -> SIFT keypoints/descriptors -> BFMatcher (NORM_L2, knn k=2)
      -> Lowe ratio test 0.75 -> RANSAC homography (threshold 5.0)
      -> inverse homography + translation -> warpPerspective (INTER_LINEAR)
      -> overwrite warped s1 pixels on top of s2 canvas.
    """
    img1_gray = cv2.cvtColor(img1_bgr, cv2.COLOR_BGR2GRAY)
    img2_gray = cv2.cvtColor(img2_bgr, cv2.COLOR_BGR2GRAY)

    sift = cv2.SIFT_create()
    kp1, des1 = sift.detectAndCompute(img1_gray, None)
    kp2, des2 = sift.detectAndCompute(img2_gray, None)
    if des1 is None or des2 is None or len(kp1) < 4 or len(kp2) < 4:
        raise HTTPException(
            status_code=422,
            detail="Not enough SIFT features in the frames. Use sharper overlapping photos.",
        )

    bf = cv2.BFMatcher(cv2.NORM_L2, crossCheck=False)
    raw_matches = bf.knnMatch(des1, des2, k=2)
    good_matches = []
    for pair in raw_matches:
        if len(pair) == 2 and pair[0].distance < 0.75 * pair[1].distance:
            good_matches.append(pair[0])
    if len(good_matches) < 4:
        raise HTTPException(
            status_code=422,
            detail="Not enough matching features. Make sure the photos overlap.",
        )
    good_matches = sorted(good_matches, key=lambda x: x.distance)

    src_pts = np.float32([kp1[m.queryIdx].pt for m in good_matches]).reshape(-1, 1, 2)
    dst_pts = np.float32([kp2[m.trainIdx].pt for m in good_matches]).reshape(-1, 1, 2)
    H, mask = cv2.findHomography(src_pts, dst_pts, cv2.RANSAC, ransacReprojThreshold=5.0)
    if H is None or mask is None or not np.all(np.isfinite(H)):
        raise HTTPException(
            status_code=422,
            detail="Homography estimation failed. Use photos with more overlap.",
        )
    inlier_mask = mask.ravel().astype(bool)
    n_inliers = int(inlier_mask.sum())
    n_outliers = int(len(inlier_mask) - n_inliers)
    if n_inliers < 4:
        raise HTTPException(
            status_code=422,
            detail="RANSAC found too few inliers. Use photos with more overlap.",
        )

    # Inverse homography (np.linalg.inv(H) is used by the notebook before warping).
    H_inv = np.linalg.inv(H)
    _ = H_inv

    h1, w1 = img1_bgr.shape[:2]
    h2, w2 = img2_bgr.shape[:2]
    corners_s1 = np.float32([[0, 0], [w1, 0], [w1, h1], [0, h1]]).reshape(-1, 1, 2)
    warped_corners = cv2.perspectiveTransform(corners_s1, H).reshape(-1, 2)
    all_corners = np.vstack([
        warped_corners,
        np.float32([[0, 0], [w2, 0], [w2, h2], [0, h2]]),
    ])
    x_min, y_min = np.floor(all_corners.min(axis=0)).astype(int) - 10
    x_max, y_max = np.ceil(all_corners.max(axis=0)).astype(int) + 10
    canvas_w = int(x_max - x_min)
    canvas_h = int(y_max - y_min)
    if canvas_w <= 0 or canvas_h <= 0 or canvas_w * canvas_h > 80_000_000:
        raise HTTPException(
            status_code=422,
            detail="Homography produced an invalid panorama size.",
        )

    T = np.array([[1, 0, -x_min], [0, 1, -y_min], [0, 0, 1]], dtype=np.float64)
    warped_s1 = cv2.warpPerspective(
        img1_bgr,
        T @ H,
        (canvas_w, canvas_h),
        flags=cv2.INTER_LINEAR,
        borderMode=cv2.BORDER_CONSTANT,
        borderValue=(0, 0, 0),
    )
    canvas_s2 = np.zeros((canvas_h, canvas_w, 3), dtype=np.uint8)
    canvas_s2[-y_min : -y_min + h2, -x_min : -x_min + w2] = img2_bgr

    warped_mask = cv2.cvtColor(warped_s1, cv2.COLOR_BGR2GRAY) > 0
    panorama = canvas_s2.copy()
    panorama[warped_mask] = warped_s1[warped_mask]

    total_pixels = canvas_h * canvas_w
    s2_pixels = np.count_nonzero(cv2.cvtColor(canvas_s2, cv2.COLOR_BGR2GRAY))
    warped_pixels = np.count_nonzero(warped_mask)
    overlap_pixels = np.count_nonzero(
        warped_mask & (cv2.cvtColor(canvas_s2, cv2.COLOR_BGR2GRAY) > 0)
    )
    metrics = {
        "keypoints1": int(len(kp1)),
        "keypoints2": int(len(kp2)),
        "raw_matches": int(len(raw_matches)),
        "good_matches": int(len(good_matches)),
        "inliers": n_inliers,
        "outliers": n_outliers,
        "canvas_width": canvas_w,
        "canvas_height": canvas_h,
        "s2_coverage_percent": float(round(100 * s2_pixels / total_pixels, 2)),
        "warped_coverage_percent": float(round(100 * warped_pixels / total_pixels, 2)),
        "overlap_percent": float(round(100 * overlap_pixels / total_pixels, 2)),
        "homography": [[float(round(v, 6)) for v in row] for row in H],
    }
    return panorama, metrics


def stitch_images_notebook(images):
    """Stitch 2+ frames using the notebook SIFT + RANSAC + inverse warp logic."""
    started = time.perf_counter()
    metrics_list = []
    if len(images) == 2:
        panorama, m = _stitch_pair_notebook(images[0], images[1])
        metrics_list.append(m)
    else:
        panorama = images[0]
        for next_frame in images[1:]:
            panorama, m = _stitch_pair_notebook(panorama, next_frame)
            metrics_list.append(m)

    aggregated = {
        "keypoints": sum(m["keypoints1"] + m["keypoints2"] for m in metrics_list),
        "raw_matches": sum(m["raw_matches"] for m in metrics_list),
        "good_matches": sum(m["good_matches"] for m in metrics_list),
        "inliers": sum(m["inliers"] for m in metrics_list),
        "outliers": sum(m["outliers"] for m in metrics_list),
        "overlap_percent": metrics_list[-1]["overlap_percent"],
        "homography": metrics_list[-1]["homography"],
        "pairs": metrics_list,
    }
    return panorama, time.perf_counter() - started, aggregated


@app.get("/")
async def root():
    return {
        "message": "Panorama Stitching Integration API",
        "version": API_VERSION,
        "status": "running",
    }


@app.get("/api/health")
async def health():
    return {
        "status": "healthy",
        "service": "panorama-stitching-api",
        "version": API_VERSION,
    }


@app.post("/api/stitch")
async def stitch_images(
    images: Optional[list[UploadFile]] = File(default=None),
    image1: Optional[UploadFile] = File(default=None),
    image2: Optional[UploadFile] = File(default=None),
    mode: str = Form("homography"),
    resolution: str = Form("original"),
):
    """
    Stitch two or more images into a panorama using OpenCV.
    Accepts `images` (preferred) or legacy `image1`/`image2` fields.
    """
    uploads = []
    if images:
        uploads.extend(images)
    if image1 is not None:
        uploads.append(image1)
    if image2 is not None:
        uploads.append(image2)
    if len(uploads) < 2:
        raise HTTPException(status_code=400, detail="Select at least 2 frames to stitch.")
    if len(uploads) > MAX_IMAGES:
        raise HTTPException(
            status_code=400, detail=f"Too many frames (max {MAX_IMAGES})."
        )

    stitch_id = str(uuid.uuid4())
    timestamp = datetime.now().isoformat()
    saved_paths = []
    try:
        limit = MAX_UPLOAD_MB * 1024 * 1024
        loaded = []
        for index, upload in enumerate(uploads):
            dest = UPLOADS_DIR / f"{stitch_id}_image{index + 1}.jpg"
            written = 0
            with open(dest, "wb") as f:
                while True:
                    chunk = upload.file.read(1024 * 1024)
                    if not chunk:
                        break
                    written += len(chunk)
                    if written > limit:
                        raise HTTPException(
                            status_code=413,
                            detail=f"Image is larger than {MAX_UPLOAD_MB} MB",
                        )
                    f.write(chunk)
            saved_paths.append(dest)
            image = cv2.imread(str(dest))
            if image is None:
                raise HTTPException(
                    status_code=400,
                    detail=f"Failed to read image {index + 1}",
                )
            loaded.append(image)

        frames = _resize_for_resolution(loaded, resolution)
        panorama, elapsed, metrics = stitch_images_notebook(frames)
        processing_seconds = round(elapsed, 3)

        panorama_filename = f"{stitch_id}_panorama.jpg"
        panorama_path = RESULTS_DIR / panorama_filename
        cv2.imwrite(str(panorama_path), panorama)

        height, width = panorama.shape[:2]
        keypoints = int(metrics["keypoints"])
        result_path = f"/results/{panorama_filename}"

        record = {
            "id": stitch_id,
            "image1_path": str(saved_paths[0]),
            "image2_path": str(saved_paths[1]),
            "panorama_path": str(panorama_path),
            "result_path": result_path,
            "created_at": timestamp,
            "image1_size": saved_paths[0].stat().st_size if saved_paths[0].exists() else 0,
            "image2_size": saved_paths[1].stat().st_size if saved_paths[1].exists() else 0,
            "width": int(width),
            "height": int(height),
            "keypoints": int(keypoints),
            "raw_matches": int(metrics["raw_matches"]),
            "good_matches": int(metrics["good_matches"]),
            "inliers": int(metrics["inliers"]),
            "outliers": int(metrics["outliers"]),
            "overlap_percent": metrics["overlap_percent"],
            "homography": metrics["homography"],
            "pairs": metrics["pairs"],
            "algorithm": "SIFT + Lowe 0.75 + RANSAC 5.0 + inverse warpPerspective (linear) overlay",
            "processing_seconds": processing_seconds,
            "frame_count": len(frames),
            "mode": mode,
            "resolution": resolution,
        }
        with _metadata_lock:
            metadata = load_metadata()
            metadata.append(record)
            metadata = _prune_history(metadata)
            save_metadata(metadata)
        logger.info(
            "stitched %s (%dx%d, %d frames, mode=%s) in %.2fs",
            stitch_id,
            width,
            height,
            len(frames),
            mode,
            processing_seconds,
        )

        return JSONResponse(content={
            **record,
            "message": "Panorama stitched successfully",
        })

    except HTTPException:
        raise
    except Exception as e:
        logger.exception("stitching error")
        raise HTTPException(status_code=500, detail=str(e))
    finally:
        # Input frames are not needed after stitching; keep only the result.
        for path in saved_paths:
            try:
                Path(path).unlink(missing_ok=True)
            except OSError:
                pass


@app.get("/api/history")
async def get_history():
    """Get stitching history"""
    with _metadata_lock:
        metadata = load_metadata()
    return {"items": metadata}


@app.get("/api/history/{stitch_id}")
async def get_stitch_record(stitch_id: str):
    """Get a specific stitch record by ID"""
    with _metadata_lock:
        metadata = load_metadata()
    for record in metadata:
        if record["id"] == stitch_id:
            return record
    raise HTTPException(status_code=404, detail="Stitch record not found")


@app.delete("/api/history/{stitch_id}")
async def delete_stitch_record(stitch_id: str):
    """Delete a stitch record"""
    with _metadata_lock:
        metadata = load_metadata()
        for i, record in enumerate(metadata):
            if record["id"] == stitch_id:
                _remove_files([record])
                metadata.pop(i)
                save_metadata(metadata)
                return {"message": "Record deleted"}
    raise HTTPException(status_code=404, detail="Stitch record not found")


@app.delete("/api/history")
async def clear_history():
    """Clear all stitching history"""
    with _metadata_lock:
        metadata = load_metadata()
        _remove_files(metadata)
        save_metadata([])
    return {"message": "History cleared"}


if __name__ == "__main__":
    import uvicorn
    uvicorn.run(
        app,
        host=os.environ.get("HOST", "0.0.0.0"),
        port=int(os.environ.get("PORT", "8000")),
    )
