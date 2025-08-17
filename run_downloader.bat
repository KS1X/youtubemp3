@echo off
title YouTube MP3 Downloader
cd /d "%~dp0"

echo.
echo ==============================================
echo         YouTube MP3 Downloader
echo ==============================================
echo.

REM Check if FFmpeg is available
ffmpeg -version >nul 2>&1
if %errorlevel% neq 0 (
    echo [ERROR] FFmpeg is not installed or not in PATH!
    echo.
    echo FFmpeg is required for audio conversion to MP3.
    echo.
    echo Please choose an option:
    echo 1. Download and install FFmpeg automatically
    echo 2. Get manual installation instructions
    echo 3. Exit
    echo.
    set /p choice="Enter your choice (1-3): "
    
    if "!choice!"=="1" (
        echo.
        echo Downloading FFmpeg...
        call :install_ffmpeg
    ) else if "!choice!"=="2" (
        call :show_manual_instructions
    ) else (
        echo Exiting...
        goto :end
    )
) else (
    echo [OK] FFmpeg is installed and ready!
    echo.
    python tymp3.py
)

goto :end

:install_ffmpeg
echo.
echo Installing FFmpeg automatically...
echo.

REM Create ffmpeg directory
if not exist "ffmpeg" mkdir ffmpeg

REM Download FFmpeg using PowerShell
powershell -Command "& {Invoke-WebRequest -Uri 'https://www.gyan.dev/ffmpeg/builds/ffmpeg-release-essentials.zip' -OutFile 'ffmpeg-temp.zip'}"

if exist "ffmpeg-temp.zip" (
    echo Extracting FFmpeg...
    powershell -Command "& {Expand-Archive -Path 'ffmpeg-temp.zip' -DestinationPath 'ffmpeg-extract' -Force}"
    
    REM Find the extracted folder and copy binaries
    for /d %%i in (ffmpeg-extract\ffmpeg-*) do (
        copy "%%i\bin\*.exe" "ffmpeg\" >nul 2>&1
    )
    
    REM Clean up temporary files
    del "ffmpeg-temp.zip" >nul 2>&1
    rmdir /s /q "ffmpeg-extract" >nul 2>&1
    
    echo.
    echo [SUCCESS] FFmpeg installed successfully!
    echo FFmpeg binaries are now available in the ffmpeg folder.
    echo.
    echo Starting YouTube MP3 Downloader...
    python tymp3.py
) else (
    echo [ERROR] Failed to download FFmpeg.
    echo Please install FFmpeg manually or check your internet connection.
    call :show_manual_instructions
)
goto :eof

:show_manual_instructions
echo.
echo ===============================================
echo          Manual FFmpeg Installation
echo ===============================================
echo.
echo Method 1 - Using Chocolatey (Recommended):
echo   1. Install Chocolatey from https://chocolatey.org/
echo   2. Open Command Prompt as Administrator
echo   3. Run: choco install ffmpeg
echo.
echo Method 2 - Manual Download:
echo   1. Go to https://ffmpeg.org/download.html
echo   2. Download FFmpeg for Windows
echo   3. Extract the files
echo   4. Add the 'bin' folder to your system PATH
echo.
echo Method 3 - Use with this downloader:
echo   1. Download FFmpeg from https://www.gyan.dev/ffmpeg/builds/
echo   2. Extract to a 'ffmpeg' folder in this directory
echo   3. Run this batch file again
echo.
echo After installation, restart this program.
echo.
goto :eof

:end
pause
