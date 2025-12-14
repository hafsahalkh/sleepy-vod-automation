@echo off
echo Testing YouTube upload with sample video...
echo.

REM Test upload with sample video
youtubeuploader.exe -filename sample.mp4 -title "Test VOD Upload" -description "Testing AutoVOD setup" -privacy unlisted -playlistTitles "Test Playlist"

echo.
echo Check above for YouTube URL
echo If successful, the video should be uploaded as unlisted
pause