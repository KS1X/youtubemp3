# YouTube MP3 Downloader - PowerShell Version
# This script automatically installs FFmpeg if needed

$Host.UI.RawUI.WindowTitle = "YouTube MP3 Downloader"

Write-Host ""
Write-Host "=============================================" -ForegroundColor Cyan
Write-Host "         YouTube MP3 Downloader" -ForegroundColor Yellow
Write-Host "=============================================" -ForegroundColor Cyan
Write-Host ""

# Function to check if FFmpeg is installed
function Test-FFmpeg {
    try {
        $ffmpegPath = Get-Command ffmpeg -ErrorAction SilentlyContinue
        $ffprobePath = Get-Command ffprobe -ErrorAction SilentlyContinue
        return ($ffmpegPath -and $ffprobePath)
    } catch {
        return $false
    }
}

# Function to install FFmpeg
function Install-FFmpeg {
    Write-Host "Installing FFmpeg..." -ForegroundColor Yellow
    
    # Create ffmpeg directory
    $ffmpegDir = Join-Path $PSScriptRoot "ffmpeg"
    if (-not (Test-Path $ffmpegDir)) {
        New-Item -ItemType Directory -Path $ffmpegDir | Out-Null
    }
    
    try {
        # Download FFmpeg
        $downloadUrl = "https://www.gyan.dev/ffmpeg/builds/ffmpeg-release-essentials.zip"
        $zipPath = Join-Path $PSScriptRoot "ffmpeg-temp.zip"
        
        Write-Host "Downloading FFmpeg from $downloadUrl..." -ForegroundColor Green
        Invoke-WebRequest -Uri $downloadUrl -OutFile $zipPath -UseBasicParsing
        
        # Extract FFmpeg
        Write-Host "Extracting FFmpeg..." -ForegroundColor Green
        $extractPath = Join-Path $PSScriptRoot "ffmpeg-extract"
        Expand-Archive -Path $zipPath -DestinationPath $extractPath -Force
        
        # Find and copy binaries
        $ffmpegBinDir = Get-ChildItem -Path $extractPath -Directory | Where-Object { $_.Name -like "ffmpeg-*" } | Select-Object -First 1
        if ($ffmpegBinDir) {
            $sourceBinPath = Join-Path $ffmpegBinDir.FullName "bin"
            Copy-Item -Path "$sourceBinPath\*" -Destination $ffmpegDir -Force
        }
        
        # Clean up
        Remove-Item $zipPath -Force -ErrorAction SilentlyContinue
        Remove-Item $extractPath -Recurse -Force -ErrorAction SilentlyContinue
        
        Write-Host ""
        Write-Host "[SUCCESS] FFmpeg installed successfully!" -ForegroundColor Green
        Write-Host "FFmpeg binaries are now available in the ffmpeg folder." -ForegroundColor Green
        Write-Host ""
        
        return $true
    } catch {
        Write-Host ""
        Write-Host "[ERROR] Failed to install FFmpeg: $($_.Exception.Message)" -ForegroundColor Red
        Write-Host "Please install FFmpeg manually or check your internet connection." -ForegroundColor Yellow
        return $false
    }
}

# Function to show manual installation instructions
function Show-ManualInstructions {
    Write-Host ""
    Write-Host "===============================================" -ForegroundColor Cyan
    Write-Host "          Manual FFmpeg Installation" -ForegroundColor Yellow
    Write-Host "===============================================" -ForegroundColor Cyan
    Write-Host ""
    Write-Host "Method 1 - Using Chocolatey (Recommended):" -ForegroundColor Green
    Write-Host "  1. Install Chocolatey from https://chocolatey.org/"
    Write-Host "  2. Open PowerShell as Administrator"
    Write-Host "  3. Run: choco install ffmpeg"
    Write-Host ""
    Write-Host "Method 2 - Using Winget:" -ForegroundColor Green
    Write-Host "  1. Open PowerShell or Command Prompt"
    Write-Host "  2. Run: winget install ffmpeg"
    Write-Host ""
    Write-Host "Method 3 - Manual Download:" -ForegroundColor Green
    Write-Host "  1. Go to https://ffmpeg.org/download.html"
    Write-Host "  2. Download FFmpeg for Windows"
    Write-Host "  3. Extract the files"
    Write-Host "  4. Add the 'bin' folder to your system PATH"
    Write-Host ""
    Write-Host "After installation, restart this program." -ForegroundColor Yellow
    Write-Host ""
}

# Check if Python is available
try {
    $pythonPath = Get-Command python -ErrorAction SilentlyContinue
    if (-not $pythonPath) {
        Write-Host "[ERROR] Python is not installed or not in PATH!" -ForegroundColor Red
        Write-Host "Please install Python from https://python.org" -ForegroundColor Yellow
        Read-Host "Press Enter to exit"
        exit 1
    }
} catch {
    Write-Host "[ERROR] Python is not available!" -ForegroundColor Red
    Read-Host "Press Enter to exit"
    exit 1
}

# Check if FFmpeg is available
$localFFmpegDir = Join-Path $PSScriptRoot "ffmpeg"
$localFFmpegExists = (Test-Path (Join-Path $localFFmpegDir "ffmpeg.exe")) -and (Test-Path (Join-Path $localFFmpegDir "ffprobe.exe"))

if (-not (Test-FFmpeg) -and -not $localFFmpegExists) {
    Write-Host "[ERROR] FFmpeg is not installed or not in PATH!" -ForegroundColor Red
    Write-Host ""
    Write-Host "FFmpeg is required for audio conversion to MP3." -ForegroundColor Yellow
    Write-Host ""
    Write-Host "Please choose an option:" -ForegroundColor Cyan
    Write-Host "1. Download and install FFmpeg automatically"
    Write-Host "2. Get manual installation instructions"
    Write-Host "3. Exit"
    Write-Host ""
    
    $choice = Read-Host "Enter your choice (1-3)"
    
    switch ($choice) {
        "1" {
            if (Install-FFmpeg) {
                Write-Host "Starting YouTube MP3 Downloader..." -ForegroundColor Green
                python (Join-Path $PSScriptRoot "tymp3.py")
            } else {
                Show-ManualInstructions
            }
        }
        "2" {
            Show-ManualInstructions
        }
        default {
            Write-Host "Exiting..." -ForegroundColor Yellow
            exit 0
        }
    }
} else {
    if ($localFFmpegExists) {
        Write-Host "[OK] Local FFmpeg installation found!" -ForegroundColor Green
    } else {
        Write-Host "[OK] FFmpeg is installed and ready!" -ForegroundColor Green
    }
    Write-Host ""
    Write-Host "Starting YouTube MP3 Downloader..." -ForegroundColor Green
    python (Join-Path $PSScriptRoot "tymp3.py")
}

Write-Host ""
Read-Host "Press Enter to exit"
