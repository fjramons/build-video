#!/bin/bash

# --- Configuration ---
export OUTPUT_DIR=${OUTPUT_DIR:-"outputs"}
export INPUT_VIDEO="${OUTPUT_DIR}/${CONCATENATED_VIDEO_FILENAME:-"concatenated_video.mp4"}"
export METADATA_FILE="metadata.txt"
export VIDEO_WITH_CHAPTERS_FILENAME=${VIDEO_WITH_CHAPTERS_FILENAME:-"${CONCATENATED_VIDEO_FILENAME%.mp4}_with_chapters.mp4"}
VIDEO_OUTPUT="${OUTPUT_DIR}/${VIDEO_WITH_CHAPTERS_FILENAME}"

if [[ ! -f "${OUTPUT_DIR}/${METADATA_FILE}" ]]; then
    echo "❌ Error: ${OUTPUT_DIR}/${METADATA_FILE} not found. Run the generator first."
    exit 1
fi

echo "💉 Injecting edited chapters into ${INPUT_VIDEO}..."

# We use -map_metadata 1 to pull the global tags and chapters from the text file
ffmpeg -y -i "${INPUT_VIDEO}" -i "${OUTPUT_DIR}/${METADATA_FILE}" \
       -map_metadata 1 \
       -codec copy \
       "${VIDEO_OUTPUT}" \
       -hide_banner -loglevel error

echo "✨ Done! Video with chapters is available at ${VIDEO_OUTPUT}"
