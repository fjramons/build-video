# Video Build Pipeline

A modular, FFmpeg-based automated pipeline to assemble instructional and presentation videos from images, text separators, and video clips.

## 🛠 Prerequisites

Ensure you have the following tools installed:

### Linux (Ubuntu/Debian)

```bash
sudo apt update
sudo apt install ffmpeg bc coreutils
```

### macOS

```bash
brew install ffmpeg bc coreutils
# Note: macOS uses an older version of Bash by default. 
# This project requires Bash 4+. You can install it via brew:
brew install bash
```

## 🚀 Quick Start

### 1. Clone the repository

```bash
git clone https://github.com/fjramons/build-video.git
cd build-video
```

### 2. Prepare your inputs

Place your source files in the `inputs/` directory:
- **Images:** `.png`, `.jpg` for slides.
- **Videos:** `.mp4`, `.mov`, etc., for the main content.

### 3. Configure your build

Create your own configuration file from the template:

```bash
cp config_build_template.rc config_build.rc
```

Edit `config_build.rc` to suit your project:
- Define `INPUT_IMAGES` and `SEPARATOR_TITLES`.
- List all videos in `INPUT_VIDEOS` in the desired order.
- Set the `RESOLUTION` and `FPS`.

### 4. Run the pipeline

For a fully automated run (highly recommended):

```bash
./build_video.sh config_build.rc
```

The script will handle everything from slide generation to final HEVC (H.265) compression and cleanup.

## ⚙️ How it Works

The pipeline follows a modular sequence:
- **Slides (`00-*`):** Renders images as 5-second video clips with a fade-in effect.
- **Separators (`01-*`):** Creates text-on-black transition screens.
- **Concatenate (`02-*`):** Joins all clips (generated and source) into one master file.
- **Chapters (`03-*` & `04-*`):** Automatically calculates chapter markers. If `AUTO_MERGE_CHAPTERS="true"` (default in the umbrella script), it groups clips under the nearest separator title.
- **Optimize (`05-*`):** Compresses the final output using H.265 (HEVC) for high quality at small file sizes.
- **Cleanup (`06-*`):** Removes intermediate large files once the final optimized video is ready.


## 📂 Directory Structure

- `inputs/`: Source images and video clips.
- `outputs/`: Intermediate and final video files (ignored by git).
- `config_build_template.rc`: Reference configuration.

## 💡 Advanced Usage

### Manual Chapter Editing

If you want to manually refine the chapters:

1. Run steps 00 through 03 manually.
2. Edit `outputs/metadata_draft.txt` to your liking.
3. Rename it to `outputs/metadata.txt`.
4. Run steps 04, 05, and 06.

### Resolution & Compatibility

By default, the pipeline uses `CONCATENATION_MODE="copy"`, which is extremely fast but requires all input videos to have the same resolution and codec. If your inputs vary, change this to _recode_ in your `.rc` file.
