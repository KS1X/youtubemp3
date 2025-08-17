import yt_dlp
import os
import sys
import shutil
from pathlib import Path

class YouTubeMP3Downloader:
    def __init__(self, download_path="downloads"):
        """
        Initialize the YouTube MP3 downloader
        
        Args:
            download_path (str): Directory to save downloaded files
        """
        self.download_path = Path(download_path)
        self.download_path.mkdir(exist_ok=True)
        
        # Check for FFmpeg and set path
        self.ffmpeg_location = self._find_ffmpeg()
        
        # Configure yt-dlp options for best audio quality
        self.ydl_opts = {
            'format': 'bestaudio/best',  # Download best available audio
            'outtmpl': str(self.download_path / '%(title)s.%(ext)s'),
            'postprocessors': [{
                'key': 'FFmpegExtractAudio',
                'preferredcodec': 'mp3',
                'preferredquality': '320',  # Highest MP3 quality (320 kbps)
            }],
            'postprocessor_args': [
                '-ar', '48000',  # Sample rate
                '-ac', '2',      # Stereo channels
            ],
            'prefer_ffmpeg': True,
            'keepvideo': False,
            'extractaudio': True,
            'audioformat': 'mp3',
            'embed_thumbnail': True,
            'writethumbnail': False,
            'writeinfojson': False,
            'writedescription': False,
            'writesubtitles': False,
            'writeautomaticsub': False,
        }
        
        # Add FFmpeg location if found locally
        if self.ffmpeg_location:
            self.ydl_opts['ffmpeg_location'] = self.ffmpeg_location
    
    def _find_ffmpeg(self):
        """
        Find FFmpeg executable in system PATH or local directory
        
        Returns:
            str: Path to FFmpeg directory or None if not found
        """
        # Check if FFmpeg is in system PATH
        if shutil.which('ffmpeg') and shutil.which('ffprobe'):
            return None  # Use system FFmpeg
        
        # Check for local FFmpeg installation
        local_ffmpeg_dir = Path(__file__).parent / 'ffmpeg'
        if local_ffmpeg_dir.exists():
            ffmpeg_exe = local_ffmpeg_dir / 'ffmpeg.exe'
            ffprobe_exe = local_ffmpeg_dir / 'ffprobe.exe'
            
            if ffmpeg_exe.exists() and ffprobe_exe.exists():
                print(f"✅ Found local FFmpeg installation at: {local_ffmpeg_dir}")
                return str(local_ffmpeg_dir)
        
        # FFmpeg not found
        print("⚠️  FFmpeg not found in system PATH or local directory")
        return None
    
    def check_ffmpeg_available(self):
        """
        Check if FFmpeg is available for use
        
        Returns:
            bool: True if FFmpeg is available, False otherwise
        """
        try:
            with yt_dlp.YoutubeDL({'quiet': True}) as ydl:
                # Try to check FFmpeg availability
                return True
        except Exception:
            return False
    
    def download_audio(self, url):
        """
        Download audio from YouTube URL
        
        Args:
            url (str): YouTube video URL
            
        Returns:
            bool: True if successful, False otherwise
        """
        try:
            print(f"📥 Starting download from: {url}")
            
            with yt_dlp.YoutubeDL(self.ydl_opts) as ydl:
                # Get video info first
                info = ydl.extract_info(url, download=False)
                title = info.get('title', 'Unknown')
                duration = info.get('duration', 0)
                uploader = info.get('uploader', 'Unknown')
                
                print(f"🎵 Title: {title}")
                print(f"👤 Uploader: {uploader}")
                print(f"⏱️  Duration: {self._format_duration(duration)}")
                
                # Check if audio formats are available
                formats = info.get('formats', [])
                audio_formats = [f for f in formats if f.get('acodec') != 'none']
                
                if not audio_formats:
                    print("❌ No audio formats available for this video")
                    return False
                
                # Download the video/audio
                print("⬬ Downloading and converting to MP3...")
                ydl.download([url])
                
                print("✅ Download completed successfully!")
                print(f"📁 Saved to: {self.download_path}")
                return True
                
        except yt_dlp.DownloadError as e:
            print(f"❌ Download error: {e}")
            return False
        except Exception as e:
            print(f"❌ Unexpected error: {e}")
            return False
    
    def download_playlist(self, playlist_url):
        """
        Download all videos from a YouTube playlist
        
        Args:
            playlist_url (str): YouTube playlist URL
            
        Returns:
            bool: True if successful, False otherwise
        """
        try:
            print(f"📥 Starting playlist download from: {playlist_url}")
            
            # Modify options for playlist
            playlist_opts = self.ydl_opts.copy()
            playlist_opts['outtmpl'] = str(self.download_path / '%(playlist_index)s - %(title)s.%(ext)s')
            
            with yt_dlp.YoutubeDL(playlist_opts) as ydl:
                # Get playlist info
                info = ydl.extract_info(playlist_url, download=False)
                playlist_title = info.get('title', 'Unknown Playlist')
                entries = info.get('entries', [])
                
                print(f"🎵 Playlist: {playlist_title}")
                print(f"📊 Total videos: {len(entries)}")
                
                # Download the playlist
                print("⬬ Downloading playlist...")
                ydl.download([playlist_url])
                
                print("✅ Playlist download completed!")
                return True
                
        except Exception as e:
            print(f"❌ Error downloading playlist: {e}")
            return False
    
    def _format_duration(self, seconds):
        """Format duration from seconds to MM:SS or HH:MM:SS"""
        if not seconds:
            return "Unknown"
        
        hours = seconds // 3600
        minutes = (seconds % 3600) // 60
        seconds = seconds % 60
        
        if hours > 0:
            return f"{hours:02d}:{minutes:02d}:{seconds:02d}"
        else:
            return f"{minutes:02d}:{seconds:02d}"
    
    def get_video_info(self, url):
        """
        Get information about a YouTube video without downloading
        
        Args:
            url (str): YouTube video URL
            
        Returns:
            dict: Video information or None if error
        """
        try:
            with yt_dlp.YoutubeDL({'quiet': True}) as ydl:
                info = ydl.extract_info(url, download=False)
                return {
                    'title': info.get('title'),
                    'uploader': info.get('uploader'),
                    'duration': self._format_duration(info.get('duration', 0)),
                    'view_count': info.get('view_count'),
                    'upload_date': info.get('upload_date'),
                    'description': info.get('description', '')[:200] + '...' if info.get('description') else 'No description'
                }
        except Exception as e:
            print(f"❌ Error getting video info: {e}")
            return None

def main():
    """Main function to run the YouTube MP3 downloader"""
    print("🎵 YouTube MP3 Downloader")
    print("=" * 40)
    
    # Create downloader instance
    downloader = YouTubeMP3Downloader()
    
    # Check if FFmpeg is available
    if not downloader.ffmpeg_location and not shutil.which('ffmpeg'):
        print("\n❌ FFmpeg is not installed!")
        print("\nFFmpeg is required for converting audio to MP3 format.")
        print("\nInstallation options:")
        print("1. Use the batch file (run_downloader.bat) for automatic installation")
        print("2. Install manually from https://ffmpeg.org/download.html")
        print("3. Use Chocolatey: choco install ffmpeg")
        print("\nAfter installation, restart this program.")
        input("\nPress Enter to exit...")
        return
    
    while True:
        print("\nOptions:")
        print("1. Download single video")
        print("2. Download playlist")
        print("3. Get video info")
        print("4. Exit")
        
        choice = input("\nEnter your choice (1-4): ").strip()
        
        if choice == "1":
            url = input("Enter YouTube video URL: ").strip()
            if url:
                downloader.download_audio(url)
            else:
                print("❌ Please enter a valid URL")
                
        elif choice == "2":
            url = input("Enter YouTube playlist URL: ").strip()
            if url:
                downloader.download_playlist(url)
            else:
                print("❌ Please enter a valid playlist URL")
                
        elif choice == "3":
            url = input("Enter YouTube video URL: ").strip()
            if url:
                info = downloader.get_video_info(url)
                if info:
                    print(f"\n📹 Video Information:")
                    print(f"Title: {info['title']}")
                    print(f"Uploader: {info['uploader']}")
                    print(f"Duration: {info['duration']}")
                    print(f"Views: {info['view_count']:,}" if info['view_count'] else "Views: Unknown")
                    print(f"Upload Date: {info['upload_date']}")
                    print(f"Description: {info['description']}")
            else:
                print("❌ Please enter a valid URL")
                
        elif choice == "4":
            print("👋 Goodbye!")
            break
            
        else:
            print("❌ Invalid choice. Please enter 1-4.")

if __name__ == "__main__":
    # Check if URL is provided as command line argument
    if len(sys.argv) > 1:
        url = sys.argv[1]
        print(f"🎵 YouTube MP3 Downloader - Command Line Mode")
        print("=" * 50)
        
        downloader = YouTubeMP3Downloader()
        
        if "playlist" in url.lower():
            downloader.download_playlist(url)
        else:
            downloader.download_audio(url)
    else:
        main()