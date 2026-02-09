#!/bin/bash

# --- Configuration ---
export RESOLUTION=${RESOLUTION:-"1920x1080"}
export FPS=${FPS:-30}
export OUTPUT_DIR=${OUTPUT_DIR:-"outputs"}
export DURATION=${DURATION:-"${SLIDE_DURATION:-5}"}

# 1. Prepare Environment
mkdir -p "${OUTPUT_DIR}"
FF_RES=${RESOLUTION//x/:}

# 2. Literal Input Files
if [ -z "${INPUT_IMAGES_SERIALIZED}" ]; then
    echo "❌ Error: No input images specified."
    exit 1
fi

# Re-create the INPUT_IMAGES array using `eval`
eval "${INPUT_IMAGES_SERIALIZED}"

# ALTERNATIVE: Use globs and put them in the array directly (uncomment if needed)
# INPUT_IMAGES=(inputs/*.png)

echo "🎬 Processing image files into video slides..."

# Empty list of generated slide files
generated_slide_files="${OUTPUT_DIR}/slide_files.txt"
rm -rf "${generated_slide_files}"
touch "${generated_slide_files}"

# 3. Iterate and Transform
for file in "${INPUT_IMAGES[@]}"; do
    # Check if the file exists
    if [[ ! -f "${file}" ]]; then
        echo "❌ File not found: ${file}. Skipping..."
        continue
    fi

    # --- Slugification Logic ---
    # A. Get the filename without the path and extension
    filename=$(basename -- "${file}")
    name_no_ext="${filename%.*}"

    # B. Slugify: Lowercase, replace spaces with underscores, remove special chars
    slug="${name_no_ext,,}"
    slug="${slug// /_}"
    slug="${slug//[^a-z0-9_]/}"

    output_file="${OUTPUT_DIR}/${slug}.mp4"

    echo "➡️  Encoding: '$file' -> '${output_file}'"

    # 4. Execute FFmpeg
    ffmpeg -y -loop 1 -r "${FPS}" -i "$file" \
        -f lavfi -i anullsrc=r=48000:cl=stereo \
        -vf "format=yuv420p,scale=${FF_RES},fade=t=in:st=0:d=1" \
        -t "${DURATION}" \
        -c:v libx264 \
        -c:a aac \
        -shortest "${output_file}" \
        -hide_banner -loglevel error

    echo "${output_file}" >> "${generated_slide_files}"
done

echo "✅ Done! All videos are in \"${OUTPUT_DIR}\" folder"
echo "✅ List of generated files can be found at ${generated_slide_files}"
