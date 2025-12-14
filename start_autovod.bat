@echo off
echo ======================================
echo AutoVOD Windows Runner
echo ======================================
echo.

set /p STREAMER_NAME="Enter Twitch streamer username: sleepyisoffline"

if not exist "%STREAMER_NAME%.config" (
    echo.
    echo ERROR: Config file '%STREAMER_NAME%.config' not found!
    echo Please create a config file for this streamer first.
    echo.
    echo You can copy default.config to %STREAMER_NAME%.config and edit it.
    pause
    exit /b 1
)

echo.
echo Starting AutoVOD for %STREAMER_NAME%...
echo Press Ctrl+C to stop
echo.

powershell -ExecutionPolicy Bypass -File run_autovod_windows.ps1 -StreamerName %STREAMER_NAME%

pause