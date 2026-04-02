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

# 2. Load separators list if AUTO_MERGE_CHAPTERS is enabled
if [[ "${AUTO_MERGE_CHAPTERS}" == "true" ]]; then
    echo "🔗 Auto-merge enabled: Chapters will only be created for separators and slides."
    SEPARATORS_FILE="${OUTPUT_DIR}/separator_files.txt"
    SLIDES_FILE="${OUTPUT_DIR}/slide_files.txt"
    
    # Initialize array
    SEPARATORS_PATHS=()
    
    # Add separators if they exist
    if [[ -f "${SEPARATORS_FILE}" ]]; then
        while IFS= read -r line; do SEPARATORS_PATHS+=("$(realpath "$line")"); done < "${SEPARATORS_FILE}"
    fi
    # Add slides if they exist (slides often represent main sections too)
    if [[ -f "${SLIDES_FILE}" ]]; then
        while IFS= read -r line; do SEPARATORS_PATHS+=("$(realpath "$line")"); done < "${SLIDES_FILE}"
    fi
fi

current_time_ms=0
chapter_start_ms=0
chapter_title=""

for i in "${!INPUT_VIDEOS[@]}"; do
    file="${INPUT_VIDEOS[$i]}"
    if [[ ! -f "${file}" ]]; then continue; fi

    # Get duration in ms
    duration=$(ffprobe -v error -show_entries format=duration -of default=noprint_wrappers=1:nokey=1 "${file}")
    duration_ms=$(echo "${duration} * 1000 / 1" | bc)
    
    # Logic to decide if we start a NEW chapter
    start_new_chapter=false
    
    if [[ "${AUTO_MERGE_CHAPTERS}" == "true" ]]; then
        # Check if this file is a registered separator/slide
        abs_file=$(realpath "${file}")
        for s in "${SEPARATORS_PATHS[@]}"; do
            if [[ "${abs_file}" == "${s}" ]]; then
                start_new_chapter=true
                break
            fi
        done
        # Always start a chapter for the very first file
        if [[ $i -eq 0 ]]; then start_new_chapter=true; fi
    else
        # Default behavior: every file is a chapter
        start_new_chapter=true
    fi

    if [[ "${start_new_chapter}" == "true" ]]; then
        # If we already had a chapter open, close it first
        if [[ -n "${chapter_title}" ]]; then
            {
                echo "[CHAPTER]"
                echo "TIMEBASE=1/1000"
                echo "START=${chapter_start_ms}"
                echo "END=${current_time_ms}"
                echo "title=${chapter_title}"
                echo ""
            } >> "${OUTPUT_DIR}/${DRAFT_METADATA_FILE}"
        fi
        
        # Initialize the next chapter
        chapter_start_ms=${current_time_ms}
        chapter_title=$(basename -- "${file}")
        chapter_title="${chapter_title%.*}"
        chapter_title="${chapter_title//_/ }"
        chapter_title="${chapter_title^}"
    fi

    current_time_ms=$((current_time_ms + duration_ms))
done

# Write the final chapter block
if [[ -n "${chapter_title}" ]]; then
    {
        echo "[CHAPTER]"
        echo "TIMEBASE=1/1000"
        echo "START=${chapter_start_ms}"
        echo "END=${current_time_ms}"
        echo "title=${chapter_title}"
        echo ""
    } >> "${OUTPUT_DIR}/${DRAFT_METADATA_FILE}"
fi

echo "✅ Draft generated: ${OUTPUT_DIR}/${DRAFT_METADATA_FILE}"
echo "👉 You can now edit this file to remove sections or rename chapters."
