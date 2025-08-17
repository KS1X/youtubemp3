# YouTube MP3 Downloader



A vibe coded YouTube to MP3 downloader built with Python using yt-dlp.

## Features

- ✅ Download single videos or entire playlists
- ✅ Best audio quality (320 kbps MP3)
- ✅ Automatic thumbnail embedding
- ✅ Clean, user-friendly interface
- ✅ Command-line support
- ✅ Video information preview
- ✅ Error handling and validation

## Installation

1. **Install Python dependencies:**
   ```bash
   pip install -r requirements.txt
   ```

2. **Install FFmpeg** (required for audio conversion):

   ### Automatic Installation (Recommended)
   - **Windows Batch**: Double-click `run_downloader.bat` - it will automatically download and install FFmpeg
   - **PowerShell**: Run `.\run_downloader.ps1` - includes automatic FFmpeg installation
   
   ### Manual Installation
   
   **Windows (Option 1 - Chocolatey):**
   ```cmd
   # Install Chocolatey first: https://chocolatey.org/install
   choco install ffmpeg
   ```
   
   **Windows (Option 2 - Winget):**
   ```cmd
   winget install ffmpeg
   ```
   
   **Windows (Option 3 - Manual):**
   - Download from https://ffmpeg.org/download.html
   - Extract to a folder
   - Add the `bin` folder to your system PATH
   
   **macOS:**
   ```bash
   brew install ffmpeg
   ```
   
   **Linux (Ubuntu/Debian):**
   ```bash
   sudo apt update
   sudo apt install ffmpeg
   ```

## Usage

### Quick Start (Windows)
1. Double-click `run_downloader.bat` (automatically handles FFmpeg installation)
2. Or run `.\run_downloader.ps1` in PowerShell

### Interactive Mode
Run the script without arguments for an interactive menu:
```bash
python tymp3.py
```

### Command Line Mode
Download a single video:
```bash
python tymp3.py "https://www.youtube.com/watch?v=VIDEO_ID"
```

Download a playlist:
```bash
python tymp3.py "https://www.youtube.com/playlist?list=PLAYLIST_ID"
```

## Audio Quality Settings

The downloader is configured for maximum audio quality:
- **Bitrate:** 320 kbps (highest MP3 quality)
- **Sample Rate:** 48 kHz
- **Channels:** Stereo (2 channels)
- **Format:** MP3 with embedded thumbnails

## Output

Downloaded files are saved in the `downloads/` directory with the following naming:
- Single videos: `{Video Title}.mp3`
- Playlist videos: `{Index} - {Video Title}.mp3`

## Legal Notice

⚠️ **Important:** This tool is for educational purposes only. Please respect YouTube's Terms of Service and copyright laws. Only download content that you have permission to download or that is in the public domain.

## Troubleshooting

### Common Issues

1. **"FFmpeg not found" or "ffprobe and ffmpeg not found" error:**
   
   **Quick Fix (Windows):**
   - Run `run_downloader.bat` - it will automatically install FFmpeg for you
   - Or run `.\run_downloader.ps1` in PowerShell
   
   **Manual Fix:**
   - Install FFmpeg using one of the methods above
   - Make sure FFmpeg is added to your system PATH
   - Restart your terminal/command prompt after installation
   - Verify installation by running: `ffmpeg -version`

2. **"Video unavailable" error:**
   - Check if the video is public and accessible
   - Some videos may be region-restricted or age-restricted
   - Try a different video URL

3. **Slow downloads:**
   - This is normal for high-quality audio extraction
   - Speed depends on video length and your internet connection
   - The script prioritizes quality over speed

4. **Permission errors:**
   - Make sure you have write permissions in the download directory
   - Run as administrator if necessary (Windows)

5. **PowerShell execution policy error:**
   ```powershell
   Set-ExecutionPolicy -ExecutionPolicy RemoteSigned -Scope CurrentUser
   ```

### FFmpeg Installation Verification

To verify FFmpeg is properly installed:
```bash
ffmpeg -version
ffprobe -version
```

Both commands should return version information without errors.

### Getting Help

If you encounter issues:
1. Make sure all dependencies are installed
2. Check that the YouTube URL is valid and accessible
3. Ensure you have write permissions in the download directory

## License

This project is for educational purposes only. Please use responsibly and in accordance with applicable laws and YouTube's Terms of Service.
