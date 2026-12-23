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

API_VERSION = "2.0.0"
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
    limits = {"original": 2600, "balanced1080p": 1920, "fastPreview": 1280}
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


def _stitch_affine_pair(images):
    """Fallback for two frames using an affine transform + feather blend."""
    if len(images) != 2:
        return None
    img1, img2 = images
    gray1 = cv2.cvtColor(img1, cv2.COLOR_BGR2GRAY)
    gray2 = cv2.cvtColor(img2, cv2.COLOR_BGR2GRAY)
    orb = cv2.ORB_create(nfeatures=5000)
    kp1, des1 = orb.detectAndCompute(gray1, None)
    kp2, des2 = orb.detectAndCompute(gray2, None)
    if des1 is None or des2 is None or len(kp1) < 8 or len(kp2) < 8:
        return None
    matcher = cv2.BFMatcher(cv2.NORM_HAMMING, crossCheck=True)
    matches = sorted(matcher.match(des1, des2), key=lambda m: m.distance)[:200]
    if len(matches) < 8:
        return None
    pts1 = np.float32([kp1[m.queryIdx].pt for m in matches])
    pts2 = np.float32([kp2[m.trainIdx].pt for m in matches])
    affine, inliers = cv2.estimateAffinePartial2D(
        pts2, pts1, method=cv2.RANSAC, ransacReprojThreshold=4.0
    )
    if affine is None or inliers is None or int(inliers.sum()) < 8:
        return None
    h2, w2 = img2.shape[:2]
    corners = np.float32([[0, 0], [w2, 0], [w2, h2], [0, h2]]).reshape(-1, 1, 2)
    warped_corners = cv2.transform(corners, affine).reshape(-1, 2)
    h1, w1 = img1.shape[:2]
    all_corners = np.vstack(
        [warped_corners, np.float32([[0, 0], [w1, 0], [w1, h1], [0, h1]])]
    )
    min_x, min_y = np.floor(all_corners.min(axis=0)).astype(int)
    max_x, max_y = np.ceil(all_corners.max(axis=0)).astype(int)
    shift = np.array([[1, 0, -min_x], [0, 1, -min_y]], dtype=np.float64)
    out_w, out_h = int(max_x - min_x), int(max_y - min_y)
    if out_w <= 0 or out_h <= 0 or out_w * out_h > 60_000_000:
        return None
    affine_canvas = np.vstack([affine, [0, 0, 1]])
    affine_canvas = np.vstack([shift, [0, 0, 1]]) @ affine_canvas
    matrix = affine_canvas[:2]
    warped2 = cv2.warpAffine(
        img2, matrix, (out_w, out_h), flags=cv2.INTER_LINEAR
    )
    mask2 = cv2.warpAffine(
        np.full((h2, w2), 255, dtype=np.uint8),
        matrix,
        (out_w, out_h),
        flags=cv2.INTER_NEAREST,
    )
    canvas_mask = np.zeros((out_h, out_w), dtype=np.uint8)
    canvas_mask[-min_y : -min_y + h1, -min_x : -min_x + w1] = 255
    canvas = np.zeros((out_h, out_w, 3), dtype=np.uint8)
    canvas[-min_y : -min_y + h1, -min_x : -min_x + w1] = img1
    both = (canvas_mask > 0) & (mask2 > 0)
    only2 = (canvas_mask == 0) & (mask2 > 0)
    canvas[only2] = warped2[only2]
    if both.any():
        blended = (
            canvas[both].astype(np.uint16) + warped2[both].astype(np.uint16)
        ) // 2
        canvas[both] = blended.astype(np.uint8)
    return canvas


def stitch_images_cv(images, mode: str):
    """Stitch frames with OpenCV Stitcher; returns panorama or raises."""
    if mode == "openCvScans":
        stitcher = cv2.Stitcher.create(cv2.Stitcher_SCANS)
    else:
        stitcher = cv2.Stitcher.create(cv2.Stitcher_PANORAMA)
    started = time.perf_counter()
    status, panorama = stitcher.stitch(images)
    if status == cv2.Stitcher_OK and panorama is not None:
        return panorama, time.perf_counter() - started

    if mode == "affine":
        panorama = _stitch_affine_pair(images)
        if panorama is not None:
            return panorama, time.perf_counter() - started

    # Retry with the SCANS stitcher, which handles flatter or multi-frame
    # captures better when the panorama stitcher cannot find enough overlap.
    if mode != "openCvScans":
        try:
            scan_stitcher = cv2.Stitcher.create(cv2.Stitcher_SCANS)
            scan_status, scan_panorama = scan_stitcher.stitch(images)
            if scan_status == cv2.Stitcher_OK and scan_panorama is not None:
                return scan_panorama, time.perf_counter() - started
        except cv2.error:
            pass

    error_messages = {
        cv2.Stitcher_ERR_NEED_MORE_IMGS: "Need more images (frames do not overlap enough)",
        cv2.Stitcher_ERR_HOMOGRAPHY_EST_FAIL: "Homography estimation failed. Use photos with more overlap.",
        cv2.Stitcher_ERR_CAMERA_PARAMS_ADJUST_FAIL: "Camera parameters adjustment failed",
    }
    raise HTTPException(
        status_code=422,
        detail=error_messages.get(status, f"Stitching failed with status {status}"),
    )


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
        panorama, elapsed = stitch_images_cv(frames, mode)
        processing_seconds = round(elapsed, 3)

        panorama_filename = f"{stitch_id}_panorama.jpg"
        panorama_path = RESULTS_DIR / panorama_filename
        cv2.imwrite(str(panorama_path), panorama)

        height, width = panorama.shape[:2]
        keypoints = sum(count_keypoints(image) for image in frames)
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
