#!/bin/bash

# Stop the script if any command fails
set -e

# Video Build Pipeline - Umbrella Script
# This script automates the entire process from configuration to final compression.

# 1. Load configuration
CONFIG_FILE=${1:-"config_build.rc"}

if [[ ! -f "${CONFIG_FILE}" ]]; then
    echo "❌ Error: Configuration file '${CONFIG_FILE}' not found."
    echo ""
    echo "To get started:"
    echo "1. Copy the template: cp config_build_template.rc config_build.rc"
    echo "2. Edit 'config_build.rc' with your specific filenames and titles."
    echo "3. Run this script again: ./run_pipeline.sh config_build.rc"
    echo ""
    echo "For detailed instructions, please refer to the README.md file."
    exit 1
fi

echo "🚀 Starting Video Build Pipeline using config: ${CONFIG_FILE}"
# We source the config in the current shell so variables are exported to children
source "./${CONFIG_FILE}"

# 2. Define special behavior for automated run
export AUTO_MERGE_CHAPTERS="true"

# Helper function to run a step
run_step() {
    local step_name=$1
    local script=$2
    echo "--- ${step_name} ---"
    if [[ -x "$script" ]]; then
        "$script"
    else
        bash "$script"
    fi
}

# 3. Execute Steps in Order
run_step "Step 0: Generate Slides" "./00-generate_slides_from_files.sh"
run_step "Step 1: Create Separators" "./01-create-separators.sh"
run_step "Step 2: Concatenate Clips" "./02-concatenate.sh"
run_step "Step 3: Generate Chapters (Auto-Merged)" "./03-generate_chapter_draft.sh"

# Automatically promote draft to final metadata for the automated pipeline
if [[ -f "${OUTPUT_DIR}/${DRAFT_METADATA_FILE}" ]]; then
    cp "${OUTPUT_DIR}/${DRAFT_METADATA_FILE}" "${OUTPUT_DIR}/${METADATA_FILE}"
    echo "📝 Draft chapters automatically promoted to ${METADATA_FILE}"
fi

run_step "Step 4: Inject Chapters" "./04-inject_chapters.sh"
run_step "Step 5: Compress and Optimize" "./05-compress.sh"

# 4. Final Validation before Cleanup
# We only clean up if the final target was actually created
FINAL_PATH="${OUTPUT_DIR}/${OPTIMIZED_VIDEO_FILENAME}"

if [[ -f "${FINAL_PATH}" ]]; then
    echo "--- Step 6: Cleanup ---"
    ./06-remove_intermediate_videos.sh
    echo "===================================================="
    echo "🎉 Pipeline finished successfully!"
    echo "📍 Final video: ${FINAL_PATH}"
    echo "===================================================="
else
    echo "❌ Error: Final optimized video was not found at ${FINAL_PATH}."
    echo "⚠️  Cleanup skipped to allow for investigation."
    exit 1
fi
