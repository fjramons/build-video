# Video Build Pipeline

A modular, shell-based video processing pipeline designed to automate the assembly of instructional or presentation videos from images, text separators, and pre-recorded clips using FFmpeg.

## Project Overview

This project provides a structured workflow to:

- **Generate Slides:** Convert static images (`.png`, `.jpg`) into short video clips with fade-in effects.
- **Create Separators:** Generate text-based transition screens (black background with centered white text).
- **Concatenate:** Join multiple video files (generated and pre-recorded) into a single master video.
- **Manage Chapters:** Automatically generate a chapter draft based on file durations and inject metadata into the final video.
- **Optimize:** Compress the final output using HEVC (H.265) for efficient storage and sharing.

### Key Technologies

- **FFmpeg & ffprobe:** Core engines for video processing and metadata extraction.
- **Bash:** Scripting for pipeline orchestration.
- **BC:** Used for precise timestamp calculations.

## Usage Guide

### 1. Configuration

Copy and rename `config_build_template.rc` to `config_build.rc` (or similar) and fill in your parameters:

- `RESOLUTION`: Output resolution (e.g., "1920x1080").
- `INPUT_IMAGES`: List of images for slides.
- `SEPARATOR_TITLES`: Section titles for transitions.
- `INPUT_VIDEOS`: The final ordered list of clips to concatenate.
- `CONCATENATION_MODE`: Use `copy` if all clips have identical specs; use `recode` otherwise.

### 2. Execution Steps

#### Automated Run (Recommended)

To run the entire pipeline automatically (including auto-merging chapters based on separators):

```bash
# Provide your configuration file as an argument (defaults to config_build.rc)
./build_video.sh config_build.rc
```

#### Manual/Step-by-Step Run

You can still execute scripts individually for more control. By default, `03-generate_chapter_draft.sh` creates a chapter for _every_ clip.

```bash
# Load configuration first
source ./config_build_template.rc

# 0. Generate video slides from images
./00-generate_slides_from_files.sh

# 1. Create text separator clips
./01-create-separators.sh

# 2. Concatenate all clips into a single video
./02-concatenate.sh

# 3. Generate a draft metadata file for chapters
# Set AUTO_MERGE_CHAPTERS=true to merge clips between separators
./03-generate_chapter_draft.sh

# (Optional) Manually edit outputs/metadata_draft.txt if needed

# 4. Inject chapter metadata into the video
./04-inject_chapters.sh

# 5. Compress the final video using HEVC (H.265)
./05-compress.sh

# 6. Cleanup intermediate files from the outputs directory
./06-remove_intermediate_videos.sh
```

## Advanced Features

### Automated Chapter Merging

The pipeline can automatically group video clips into chapters based on the positions of **Slides** and **Separators**. 

- When `AUTO_MERGE_CHAPTERS="true"` is set (default in `build_video.sh`), the generator script treats any file generated in step 00 or 01 as a "Chapter Header".
- All subsequent raw clips are appended to that chapter until the next separator is encountered.
- This avoids having dozens of micro-chapters in the final video.

## Directory Structure

- `inputs/`: Place your source images and video clips here.
- `outputs/`: Destination for all intermediate and final video files.
- `scripts (00-06)`: The core pipeline logic.

## Markdown Style Conventions

This project follows strict Markdown formatting for all documentation (`README.md`, `GEMINI.md`):

- **Bullets:** Use `-` for all bullet points.
- **Italics:** Use `_` for italics.
- **Bold:** Use `**` for bold text.
- **Headings:** Always include an empty line before and after each headline (except H1, which only has one after).
- **Literal Blocks:** Always include an empty line before and after code blocks.
- **Lists:** Always include an empty line before and after each list block.

## Development Conventions

- **Numbered Steps:** Scripts follow a strict sequence (00-06) for clarity.
- **Environment Variables:** Configuration is passed via exported variables, allowing for easy templating and customization.
- **Slugification:** Filenames are automatically cleaned (lowercased, spaces to underscores) during processing.
- **Non-destructive:** Original inputs are never modified; all work happens in the `outputs/` directory.
