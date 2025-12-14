# Script to download and upload old Twitch VODs to YouTube
param(
    [Parameter(Mandatory=$false)]
    [string]$Mode = "menu"
)

function Show-Menu {
    Clear-Host
    Write-Host "======================================" -ForegroundColor Cyan
    Write-Host "     Old VOD Uploader to YouTube     " -ForegroundColor Cyan
    Write-Host "======================================" -ForegroundColor Cyan
    Write-Host ""
    Write-Host "1. Download and upload single VOD (need VOD URL)"
    Write-Host "2. Upload local video file"
    Write-Host "3. Get recent VODs from streamer (requires Twitch API)"
    Write-Host "4. Test upload with sample.mp4"
    Write-Host "5. Exit"
    Write-Host ""
}

function Download-And-Upload-VOD {
    Write-Host ""
    Write-Host "Enter Twitch VOD URL (e.g., https://www.twitch.tv/videos/1234567890)" -ForegroundColor Yellow
    $vodUrl = Read-Host "VOD URL"

    Write-Host "Enter title for YouTube upload" -ForegroundColor Yellow
    $title = Read-Host "Title"

    Write-Host "Enter playlist name (or press Enter for default)" -ForegroundColor Yellow
    $playlist = Read-Host "Playlist"
    if ([string]::IsNullOrWhiteSpace($playlist)) {
        $playlist = "VODs"
    }

    # Generate filename
    $timestamp = Get-Date -Format "yyyyMMdd_HHmmss"
    $filename = "vod_$timestamp.mp4"

    Write-Host ""
    Write-Host "Downloading VOD..." -ForegroundColor Green

    # Download the VOD
    $streamlinkCmd = "streamlink `"$vodUrl`" best -o `"$filename`""
    Invoke-Expression $streamlinkCmd

    if (Test-Path $filename) {
        Write-Host "Download complete! Now uploading to YouTube..." -ForegroundColor Green

        # Upload to YouTube
        $uploadCmd = ".\youtubeuploader.exe -filename `"$filename`" -title `"$title`" -description `"VOD uploaded via AutoVOD`" -privacy unlisted -playlistTitles `"$playlist`""

        $output = Invoke-Expression $uploadCmd 2>&1
        Write-Host $output

        # Extract YouTube URL
        if ($output -match 'https://www\.youtube\.com/watch\?v=[a-zA-Z0-9_-]+') {
            $youtubeUrl = $matches[0]
            Write-Host ""
            Write-Host "Upload successful!" -ForegroundColor Green
            Write-Host "YouTube URL: $youtubeUrl" -ForegroundColor Cyan

            # Update vods.json
            Update-VODsList -url $youtubeUrl -title $title
        }

        # Ask if user wants to keep the file
        Write-Host ""
        $keep = Read-Host "Keep downloaded file? (y/n)"
        if ($keep -ne 'y') {
            Remove-Item $filename
            Write-Host "File deleted." -ForegroundColor Yellow
        }
    } else {
        Write-Host "Download failed!" -ForegroundColor Red
    }
}

function Upload-Local-File {
    Write-Host ""
    Write-Host "Enter path to video file" -ForegroundColor Yellow
    $filepath = Read-Host "File path"

    if (-not (Test-Path $filepath)) {
        Write-Host "File not found!" -ForegroundColor Red
        return
    }

    Write-Host "Enter title for YouTube upload" -ForegroundColor Yellow
    $title = Read-Host "Title"

    Write-Host "Enter playlist name (or press Enter for default)" -ForegroundColor Yellow
    $playlist = Read-Host "Playlist"
    if ([string]::IsNullOrWhiteSpace($playlist)) {
        $playlist = "VODs"
    }

    Write-Host ""
    Write-Host "Uploading to YouTube..." -ForegroundColor Green

    $uploadCmd = ".\youtubeuploader.exe -filename `"$filepath`" -title `"$title`" -description `"VOD uploaded via AutoVOD`" -privacy unlisted -playlistTitles `"$playlist`""

    $output = Invoke-Expression $uploadCmd 2>&1
    Write-Host $output

    # Extract YouTube URL
    if ($output -match 'https://www\.youtube\.com/watch\?v=[a-zA-Z0-9_-]+') {
        $youtubeUrl = $matches[0]
        Write-Host ""
        Write-Host "Upload successful!" -ForegroundColor Green
        Write-Host "YouTube URL: $youtubeUrl" -ForegroundColor Cyan

        # Update vods.json
        Update-VODsList -url $youtubeUrl -title $title
    }
}

function Test-Upload {
    Write-Host ""
    Write-Host "Testing upload with sample.mp4..." -ForegroundColor Green

    if (-not (Test-Path "sample.mp4")) {
        Write-Host "sample.mp4 not found!" -ForegroundColor Red
        return
    }

    $title = "Test Upload - $(Get-Date -Format 'yyyy-MM-dd HH:mm')"

    $uploadCmd = ".\youtubeuploader.exe -filename sample.mp4 -title `"$title`" -description `"Test upload`" -privacy unlisted"

    $output = Invoke-Expression $uploadCmd 2>&1
    Write-Host $output

    if ($output -match 'https://www\.youtube\.com/watch\?v=[a-zA-Z0-9_-]+') {
        $youtubeUrl = $matches[0]
        Write-Host ""
        Write-Host "Test upload successful!" -ForegroundColor Green
        Write-Host "YouTube URL: $youtubeUrl" -ForegroundColor Cyan
    }
}

function Update-VODsList {
    param(
        [string]$url,
        [string]$title
    )

    $vodsFile = "vods.json"

    # Read existing JSON
    if (Test-Path $vodsFile) {
        $vods = Get-Content $vodsFile | ConvertFrom-Json
    } else {
        $vods = @{ vods = @() }
    }

    # Add new VOD
    $newVod = @{
        url = $url
        title = $title
        date = Get-Date -Format "yyyy-MM-dd"
        addedAt = Get-Date -Format "o"
    }

    $vods.vods = @($newVod) + $vods.vods

    # Save to file
    $vods | ConvertTo-Json -Depth 10 | Out-File $vodsFile -Encoding UTF8

    Write-Host "VOD added to vods.json" -ForegroundColor Green

    # Also update vods-site folder if it exists
    if (Test-Path "vods-site\vods.json") {
        $vods | ConvertTo-Json -Depth 10 | Out-File "vods-site\vods.json" -Encoding UTF8
        Write-Host "VOD added to vods-site/vods.json" -ForegroundColor Green
    }
}

# Main loop
do {
    Show-Menu
    $choice = Read-Host "Select option"

    switch ($choice) {
        '1' { Download-And-Upload-VOD }
        '2' { Upload-Local-File }
        '3' {
            Write-Host ""
            Write-Host "This feature requires Twitch API setup." -ForegroundColor Yellow
            Write-Host "For now, you can find VOD URLs manually at:" -ForegroundColor Yellow
            Write-Host "https://www.twitch.tv/STREAMERNAME/videos" -ForegroundColor Cyan
            Read-Host "Press Enter to continue"
        }
        '4' { Test-Upload }
        '5' {
            Write-Host ""
            Write-Host "Goodbye!" -ForegroundColor Green
            break
        }
        default {
            Write-Host "Invalid option. Please try again." -ForegroundColor Red
            Start-Sleep -Seconds 2
        }
    }

    if ($choice -ne '5') {
        Write-Host ""
        Read-Host "Press Enter to continue"
    }
} while ($choice -ne '5')