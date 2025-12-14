@echo off
echo ======================================
echo Download Old Twitch VODs
echo ======================================
echo.
echo You need a direct VOD URL like:
echo https://www.twitch.tv/videos/1234567890
echo.
set /p VOD_URL="Enter Twitch VOD URL: "
set /p OUTPUT_NAME="Enter output filename (without extension): "

echo.
echo Downloading VOD...
streamlink "%VOD_URL%" best -o "%OUTPUT_NAME%.mp4"

echo.
echo Download complete! Now uploading to YouTube...
echo.

youtubeuploader.exe -filename "%OUTPUT_NAME%.mp4" -title "%OUTPUT_NAME%" -description "VOD uploaded via AutoVOD" -privacy unlisted -playlistTitles "VODs"

echo.
echo Done!
pause