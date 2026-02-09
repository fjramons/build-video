#!/bin/bash

# --- Configuration ---
export RESOLUTION=${RESOLUTION:-"1920x1080"}
export FPS=${FPS:-30}
export OUTPUT_DIR=${OUTPUT_DIR:-"outputs"}
export DURATION=${DURATION:-"${SEPARATOR_DURATION:-5}"}


# Create output directory if it doesn't exist
mkdir -p "$OUTPUT_DIR"

# --- Title List ---
if [ -z "${SEPARATOR_TITLES_SERIALIZED}" ]; then
    echo "❌ Error: No separator titles specified."
    exit 1
fi

# Re-create the SEPARATOR_TITLES array using `eval`
eval "${SEPARATOR_TITLES_SERIALIZED}"


echo "🎬 Starting title clip generation..."

# Empty list of generated separator files
generated_separator_files="${OUTPUT_DIR}/separator_files.txt"
rm -rf "${generated_separator_files}"
touch "${generated_separator_files}"

for text in "${SEPARATOR_TITLES[@]}"; do
    # 1. Convert to lowercase
    # ${var,,} is a Bash 4+ feature for lowercasing
    clean_name="${text,,}"

    # 2. Replace spaces with underscores
    # ${var//search/replace} replaces all occurrences
    clean_name="${clean_name// /_}"

    # 3. Remove potential special characters (optional but recommended)
    # This keeps only alphanumeric and underscores
    clean_name="${clean_name//[^a-z0-9_]/}"

    output_file="${OUTPUT_DIR}/${clean_name}.mp4"

    echo "➡️  Generating: ${output_file} (${text})"

    # FFmpeg Command
    # -y: Overwrite output files
    # -f lavfi: Use virtual input devices (color and audio)
    ffmpeg -y -f lavfi -i "color=c=black:s=${RESOLUTION}:d=${DURATION}:r=${FPS}" \
           -f lavfi -i "anullsrc=r=48000:cl=stereo" \
           -vf "drawtext=text='${text}':fontcolor=white:fontsize=80:x=(w-text_w)/2:y=(h-text_h)/2, \
                fade=t=in:st=0:d=1" \
           -c:v libx264 -t "${DURATION}" -pix_fmt yuv420p -c:a aac "${output_file}" \
           -hide_banner -loglevel error

    echo "${output_file}" >> "${generated_separator_files}"
done

echo "✅ Done! All clips are ready in \"${OUTPUT_DIR}\" folder."
echo "✅ List of generated files can be found at ${generated_separator_files}"
