#!/bin/bash

# --- Configuration ---
export OUTPUT_DIR=${OUTPUT_DIR:-"outputs"}
INPUT_VIDEO="${OUTPUT_DIR}/"${VIDEO_WITH_CHAPTERS_FILENAME:-"${CONCATENATED_VIDEO_FILENAME%.mp4}_with_chapters.mp4"}""
FINAL_OPTIMIZED="${OUTPUT_DIR}/"${OPTIMIZED_VIDEO_FILENAME:-"${VIDEO_WITH_CHAPTERS_FILENAME%.mp4}_hevc.mp4"}""

# Compression Settings
## 0 (lossless) to 51 (worst). 28 is a great sweet spot for H.265.
export CRF=${CRF:-28}
## slower = better compression, faster = larger file
export COMPRESSION_PRESET=${COMPRESSION_PRESET:-"medium"}
## Set to true if you want to use the -an flag
export STRIP_AUDIO=${STRIP_AUDIO:-false}

# 1. Validation
if [[ ! -f "${INPUT_VIDEO}" ]]; then
    echo "❌ Error: Input video not found at ${INPUT_VIDEO}"
    exit 1
fi

# 2. Build the Audio Flag
AUDIO_OPTS="-c:a aac -b:a 128k"
if [ "${STRIP_AUDIO}" = true ]; then
    AUDIO_OPTS="-an"
    echo "🔇 Audio will be removed."
else
    echo "🔊 Audio will be compressed to AAC."
fi

echo "⚖️  Optimizing video size using H.265 (HEVC)..."
echo "🛠️  Settings: CRF ${CRF} | Preset ${COMPRESSION_PRESET}"

# 3. Run FFmpeg
# Note: -map_metadata 0 ensures your hard-earned chapters are preserved!
ffmpeg -y -i "${INPUT_VIDEO}" \
    -c:v libx265 \
    -crf "${CRF}" \
    -preset "${COMPRESSION_PRESET}" \
    ${AUDIO_OPTS} \
    -map_metadata 0 \
    -movflags +faststart \
    "${FINAL_OPTIMIZED}" \
    -hide_banner

echo "---"
echo "✅ Optimization complete!"
echo "Original size: $(du -h "${INPUT_VIDEO}" | cut -f1)"
echo "New size:      $(du -h "${FINAL_OPTIMIZED}" | cut -f1)"
echo "📍 Location:   ${FINAL_OPTIMIZED}"
