#!/bin/bash

# --- Configuration ---
export RESOLUTION=${RESOLUTION:-"1920x1080"}
export FPS=${FPS:-30}
export OUTPUT_DIR=${OUTPUT_DIR:-"outputs"}

# --- Build Settings ---
export CONCATENATED_VIDEO_FILENAME=${CONCATENATED_VIDEO_FILENAME:-"concatenated_video.mp4"}
export CONCATENATION_MODE=${CONCATENATION_MODE:-"copy"} # Change to "recode" if clips have different specs

# --- Input Files List ---
if [ -z "${INPUT_VIDEOS_SERIALIZED}" ]; then
    echo "❌ Error: No input videos specified."
    exit 1
fi

# Re-create the INPUT_VIDEOS array using `eval`
eval "${INPUT_VIDEOS_SERIALIZED}"

# ---------------------------------------------------------
# Processing Logic
# ---------------------------------------------------------

mkdir -p "${OUTPUT_DIR}"
OUTPUT_PATH="${OUTPUT_DIR}/${CONCATENATED_VIDEO_FILENAME}"
FF_RES=${RESOLUTION//x/:}

# 1. Generate the temporary manifest
MANIFEST=$(mktemp)
echo "📝 Generating manifest..."

for f in "${INPUT_VIDEOS[@]}"; do
    if [[ -f "$f" ]]; then
        printf "file '%s'\n" "$(realpath "$f")" >> "${MANIFEST}"
    else
        echo "⚠️ Warning: File not found -> $f"
    fi
done

# 2. Run FFmpeg based on the chosen CONCATENATION_MODE
echo "🔗 Joining files in '${CONCATENATION_MODE}' mode..."

if [ "${CONCATENATION_MODE}" == "copy" ]; then
    ffmpeg -y -f concat -safe 0 -i "${MANIFEST}" -c copy "${OUTPUT_PATH}" \
           -hide_banner -loglevel error
else
    ffmpeg -y -f concat -safe 0 -i "${MANIFEST}" \
           -vf "scale=${FF_RES},format=yuv420p" -r "${FPS}" \
           -c:v libx264 -preset fast -crf 23 -c:a aac -b:a 192k \
           "${OUTPUT_PATH}" -hide_banner -loglevel error
fi

# 3. Clean up
rm "${MANIFEST}"

echo "✨ Success! Your concatenated video is ready at: ${OUTPUT_PATH}"
