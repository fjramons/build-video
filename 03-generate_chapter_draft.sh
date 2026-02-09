#!/bin/bash

# --- Configuration ---
export OUTPUT_DIR=${OUTPUT_DIR:-"outputs"}
export DRAFT_METADATA_FILE=${DRAFT_METADATA_FILE:-"metadata_draft.txt"}

# --- Input Files List (same as used in concatenation script) ---
if [ -z "${INPUT_VIDEOS_SERIALIZED}" ]; then
    echo "❌ Error: No input videos specified."
    exit 1
fi

# Re-create the INPUT_VIDEOS array using `eval`
eval "${INPUT_VIDEOS_SERIALIZED}"

echo "📝 Generating editable chapter draft..."

# 1. Initialize the FFMETADATA file
{
    echo ";FFMETADATA1"
    echo "title=My Automated Project"
    echo ""
} > "${OUTPUT_DIR}/${DRAFT_METADATA_FILE}"

current_time_ms=0

for file in "${INPUT_VIDEOS[@]}"; do
    if [[ ! -f "${file}" ]]; then continue; fi

    # Get duration in ms
    duration=$(ffprobe -v error -show_entries format=duration -of default=noprint_wrappers=1:nokey=1 "${file}")
    duration_ms=$(echo "${duration} * 1000 / 1" | bc)
    end_time_ms=$((current_time_ms + duration_ms))

    # Format a nice title from the filename
    chapter_title=$(basename -- "${file}")
    chapter_title="${chapter_title%.*}"
    chapter_title="${chapter_title//_/ }"
    chapter_title="${chapter_title^}"

    # Write the block
    {
        echo "[CHAPTER]"
        echo "TIMEBASE=1/1000"
        echo "START=${current_time_ms}"
        echo "END=${end_time_ms}"
        echo "title=${chapter_title}"
        echo ""
    } >> "${OUTPUT_DIR}/${DRAFT_METADATA_FILE}"

    current_time_ms=${end_time_ms}
done

echo "✅ Draft generated: ${OUTPUT_DIR}/${DRAFT_METADATA_FILE}"
echo "👉 You can now edit this file to remove sections or rename chapters."
