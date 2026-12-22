# Integration API for Panorama Stitching Mobile App
# This service connects to the Computer Vision panorama project WITHOUT
# modifying the original project code. It runs OpenCV stitching as a separate service.
#
# Requirements:
#   pip install fastapi uvicorn opencv-python numpy python-multipart
#
# Run:
#   uvicorn main:app --host 0.0.0.0 --port 8000

import os
import uuid
import json
import cv2
import numpy as np
from datetime import datetime
from pathlib import Path
from fastapi import FastAPI, File, UploadFile, HTTPException
from fastapi.responses import JSONResponse
from fastapi.middleware.cors import CORSMiddleware
import shutil

app = FastAPI(title="Panorama Stitching Integration API")

# Enable CORS for mobile app
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

# Directories
BASE_DIR = Path(__file__).resolve().parent
UPLOADS_DIR = BASE_DIR / "uploads"
RESULTS_DIR = BASE_DIR / "results"
METADATA_FILE = BASE_DIR / "metadata.json"

UPLOADS_DIR.mkdir(exist_ok=True)
RESULTS_DIR.mkdir(exist_ok=True)

# Initialize metadata file
if not METADATA_FILE.exists():
    METADATA_FILE.write_text(json.dumps([], indent=2), encoding="utf-8")


def load_metadata():
    return json.loads(METADATA_FILE.read_text(encoding="utf-8"))


def save_metadata(data):
    METADATA_FILE.write_text(json.dumps(data, indent=2), encoding="utf-8")


@app.get("/")
async def root():
    return {"message": "Panorama Stitching Integration API", "status": "running"}


@app.get("/api/health")
async def health():
    return {"status": "healthy", "service": "panorama-stitching-api"}


@app.post("/api/stitch")
async def stitch_images(image1: UploadFile = File(...), image2: UploadFile = File(...)):
    """
    Stitch two images into a panorama using OpenCV.
    This is a SEPARATE service - does NOT modify the original project code.
    """
    try:
        # Generate unique IDs
        stitch_id = str(uuid.uuid4())
        timestamp = datetime.now().isoformat()

        # Save uploaded images
        image1_path = UPLOADS_DIR / f"{stitch_id}_image1.jpg"
        image2_path = UPLOADS_DIR / f"{stitch_id}_image2.jpg"

        with open(image1_path, "wb") as f:
            shutil.copyfileobj(image1.file, f)
        with open(image2_path, "wb") as f:
            shutil.copyfileobj(image2.file, f)

        # Read images with OpenCV
        img1 = cv2.imread(str(image1_path))
        img2 = cv2.imread(str(image2_path))

        if img1 is None:
            raise HTTPException(status_code=400, detail="Failed to read image 1")
        if img2 is None:
            raise HTTPException(status_code=400, detail="Failed to read image 2")

        # Perform panorama stitching using OpenCV Stitcher
        # This is independent of the original notebook code
        stitcher = cv2.Stitcher.create(cv2.Stitcher_PANORAMA)
        status, panorama = stitcher.stitch([img1, img2])

        if status != cv2.Stitcher_OK:
            error_messages = {
                cv2.Stitcher_ERR_NEED_MORE_IMGS: "Need more images",
                cv2.Stitcher_ERR_HOMOGRAPHY_EST_FAIL: "Homography estimation failed",
                cv2.Stitcher_ERR_CAMERA_PARAMS_ADJUST_FAIL: "Camera parameters adjustment failed",
            }
            raise HTTPException(
                status_code=422,
                detail=error_messages.get(status, f"Stitching failed with status {status}"),
            )

        # Save panorama result
        panorama_filename = f"{stitch_id}_panorama.jpg"
        panorama_path = RESULTS_DIR / panorama_filename
        cv2.imwrite(str(panorama_path), panorama)

        # Get file sizes
        image1_size = image1_path.stat().st_size
        image2_size = image2_path.stat().st_size

        # Save metadata
        metadata = load_metadata()
        record = {
            "id": stitch_id,
            "image1_path": str(image1_path),
            "image2_path": str(image2_path),
            "panorama_path": str(panorama_path),
            "created_at": timestamp,
            "image1_size": image1_size,
            "image2_size": image2_size,
        }
        metadata.append(record)
        save_metadata(metadata)

        return JSONResponse(content={
            "id": stitch_id,
            "image1_path": str(image1_path),
            "image2_path": str(image2_path),
            "panorama_path": str(panorama_path),
            "created_at": timestamp,
            "image1_size": image1_size,
            "image2_size": image2_size,
            "message": "Panorama stitched successfully",
        })

    except HTTPException:
        raise
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))


@app.get("/api/history")
async def get_history():
    """Get stitching history"""
    metadata = load_metadata()
    return {"items": metadata}


@app.get("/api/history/{stitch_id}")
async def get_stitch_record(stitch_id: str):
    """Get a specific stitch record by ID"""
    metadata = load_metadata()
    for record in metadata:
        if record["id"] == stitch_id:
            return record
    raise HTTPException(status_code=404, detail="Stitch record not found")


@app.delete("/api/history/{stitch_id}")
async def delete_stitch_record(stitch_id: str):
    """Delete a stitch record"""
    metadata = load_metadata()
    for i, record in enumerate(metadata):
        if record["id"] == stitch_id:
            # Delete files
            for key in ["image1_path", "image2_path", "panorama_path"]:
                path = Path(record[key])
                if path.exists():
                    path.unlink()
            metadata.pop(i)
            save_metadata(metadata)
            return {"message": "Record deleted"}
    raise HTTPException(status_code=404, detail="Stitch record not found")


@app.delete("/api/history")
async def clear_history():
    """Clear all stitching history"""
    metadata = load_metadata()
    for record in metadata:
        for key in ["image1_path", "image2_path", "panorama_path"]:
            path = Path(record[key])
            if path.exists():
                path.unlink()
    save_metadata([])
    return {"message": "History cleared"}


if __name__ == "__main__":
    import uvicorn
    uvicorn.run(app, host="0.0.0.0", port=8000)