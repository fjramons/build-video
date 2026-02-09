#!/bin/bash

# Remove intermediate video files (i.e., those that are not the final optimized video)

export OUTPUT_DIR=${OUTPUT_DIR:-"outputs"}

# Delete file at CONCATENATED_VIDEO_FILENAME if the variable is defined
if [ -n "${CONCATENATED_VIDEO_FILENAME}" ]; then
    CONCATENATED_PATH="${OUTPUT_DIR}/${CONCATENATED_VIDEO_FILENAME}"
    if [ -f "${CONCATENATED_PATH}" ]; then
        rm "${CONCATENATED_PATH}"
        echo "🗑️  Removed intermediate file: ${CONCATENATED_PATH}"
    else
        echo "⚠️ Warning: Intermediate file not found, skipping deletion: ${CONCATENATED_PATH}"
    fi
fi

# Delete file at VIDEO_WITH_CHAPTERS_FILENAME if the variable is defined
if [ -n "${VIDEO_WITH_CHAPTERS_FILENAME}" ]; then
    VIDEO_WITH_CHAPTERS_PATH="${OUTPUT_DIR}/${VIDEO_WITH_CHAPTERS_FILENAME}"
    if [ -f "${VIDEO_WITH_CHAPTERS_PATH}" ]; then
        rm "${VIDEO_WITH_CHAPTERS_PATH}"
        echo "🗑️  Removed intermediate file: ${VIDEO_WITH_CHAPTERS_PATH}"
    else
        echo "⚠️  Warning: Intermediate file not found, skipping deletion: ${VIDEO_WITH_CHAPTERS_PATH}"
    fi
fi
