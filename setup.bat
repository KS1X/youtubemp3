@echo off
title YouTube MP3 Downloader - Setup
cd /d "%~dp0"

echo.
echo ==============================================
echo    YouTube MP3 Downloader - Setup
echo ==============================================
echo.
echo This will install all required dependencies.
echo.
pause

echo.
echo [1/3] Installing Python dependencies...
pip install -r requirements.txt
if %errorlevel% neq 0 (
    echo [ERROR] Failed to install Python dependencies!
    echo Make sure Python and pip are installed.
    pause
    exit /b 1
)

echo.
echo [2/3] Checking for FFmpeg...
ffmpeg -version >nul 2>&1
if %errorlevel% neq 0 (
    echo FFmpeg not found. Installing FFmpeg...
    
    if not exist "ffmpeg" mkdir ffmpeg
    
    echo Downloading FFmpeg...
    powershell -Command "& {Invoke-WebRequest -Uri 'https://www.gyan.dev/ffmpeg/builds/ffmpeg-release-essentials.zip' -OutFile 'ffmpeg-temp.zip'}"
    
    if exist "ffmpeg-temp.zip" (
        echo Extracting FFmpeg...
        powershell -Command "& {Expand-Archive -Path 'ffmpeg-temp.zip' -DestinationPath 'ffmpeg-extract' -Force}"
        
        for /d %%i in (ffmpeg-extract\ffmpeg-*) do (
            copy "%%i\bin\*.exe" "ffmpeg\" >nul 2>&1
        )
        
        del "ffmpeg-temp.zip" >nul 2>&1
        rmdir /s /q "ffmpeg-extract" >nul 2>&1
        
        echo [SUCCESS] FFmpeg installed locally!
    ) else (
        echo [WARNING] Could not download FFmpeg automatically.
        echo You may need to install it manually.
    )
) else (
    echo [OK] FFmpeg is already installed!
)

echo.
echo [3/3] Creating downloads directory...
if not exist "downloads" mkdir downloads

echo.
echo ==============================================
echo              Setup Complete!
echo ==============================================
echo.
echo You can now use the YouTube MP3 Downloader:
echo - Double-click 'run_downloader.bat' to start
echo - Or run 'python tymp3.py' from command line
echo.
echo Files will be saved to the 'downloads' folder.
echo.
pause
