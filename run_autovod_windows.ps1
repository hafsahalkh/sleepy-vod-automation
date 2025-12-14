# AutoVOD Windows Runner with VOD tracking
param(
    [Parameter(Mandatory=$true)]
    [string]$StreamerName
)

# Check if config file exists
$ConfigFile = "$StreamerName.config"
if (-not (Test-Path $ConfigFile)) {
    Write-Host "Error: Config file '$ConfigFile' not found!" -ForegroundColor Red
    Write-Host "Please create a config file named '$StreamerName.config'" -ForegroundColor Yellow
    exit 1
}

Write-Host "Starting AutoVOD for $StreamerName..." -ForegroundColor Green

# Source config file (convert bash config to PowerShell variables)
$config = Get-Content $ConfigFile | Where-Object { $_ -match '^[A-Z_]+=' -and $_ -notmatch '^#' }
foreach ($line in $config) {
    if ($line -match '^([A-Z_]+)="([^"]*)"') {
        Set-Variable -Name $matches[1] -Value $matches[2] -Scope Script
    }
}

# Main monitoring loop
while ($true) {
    Write-Host "`n[$(Get-Date -Format 'HH:mm:ss')] Checking if $StreamerName is live..." -ForegroundColor Cyan

    # Check if streamer is live on Twitch
    $StreamURL = "https://twitch.tv/$StreamerName"

    try {
        # Use streamlink to check if stream is live
        $checkLive = & streamlink --json $StreamURL 2>$null | ConvertFrom-Json

        if ($checkLive.error) {
            Write-Host "Stream is offline. Waiting 60 seconds..." -ForegroundColor Yellow
            Start-Sleep -Seconds 60
            continue
        }

        Write-Host "$StreamerName is LIVE! Starting recording and upload..." -ForegroundColor Green

        # Generate filename with timestamp
        $DateStamp = Get-Date -Format "dd-MM-yy"
        $TimeStamp = Get-Date -Format "HH_mm_ss"
        $VideoTitle = "$StreamerName - $DateStamp $TimeStamp"

        # Create metadata file for YouTube
        $metadataJson = @{
            title = $VideoTitle
            description = "Uploaded using AutoVOD"
            privacyStatus = "unlisted"
            playlistTitles = @("$StreamerName VODs")
        } | ConvertTo-Json

        $metadataFile = "metadata_$StreamerName.json"
        $metadataJson | Out-File -FilePath $metadataFile -Encoding UTF8

        Write-Host "Recording stream and uploading to YouTube..." -ForegroundColor Green

        # Run streamlink and pipe to youtubeuploader, capture output
        $uploadProcess = Start-Process -FilePath "cmd.exe" -ArgumentList "/c", "streamlink $StreamURL best --twitch-disable-reruns --twitch-disable-hosting -O | .\youtubeuploader.exe -metaJSON $metadataFile -filename -" -PassThru -RedirectStandardOutput "upload_output.txt" -RedirectStandardError "upload_error.txt" -NoNewWindow

        # Wait for upload to complete
        $uploadProcess.WaitForExit()

        # Check output for YouTube URL
        $output = Get-Content "upload_output.txt" -ErrorAction SilentlyContinue
        $errorOutput = Get-Content "upload_error.txt" -ErrorAction SilentlyContinue

        # Look for YouTube URL in output
        $youtubeUrl = $null
        foreach ($line in ($output + $errorOutput)) {
            if ($line -match 'https://www\.youtube\.com/watch\?v=[a-zA-Z0-9_-]+') {
                $youtubeUrl = $matches[0]
                break
            }
        }

        if ($youtubeUrl) {
            Write-Host "Upload successful! URL: $youtubeUrl" -ForegroundColor Green

            # Add to VODs JSON
            $vodsFile = "vods.json"
            if (Test-Path $vodsFile) {
                $vods = Get-Content $vodsFile | ConvertFrom-Json
            } else {
                $vods = @{ vods = @() }
            }

            $newVod = @{
                url = $youtubeUrl
                title = $VideoTitle
                date = Get-Date -Format "yyyy-MM-dd"
                addedAt = Get-Date -Format "o"
            }

            $vods.vods = @($newVod) + $vods.vods
            $vods | ConvertTo-Json -Depth 10 | Out-File $vodsFile -Encoding UTF8

            Write-Host "VOD added to list!" -ForegroundColor Green
        } else {
            Write-Host "Upload may have completed but couldn't capture URL" -ForegroundColor Yellow
        }

        # Clean up temp files
        Remove-Item "upload_output.txt" -ErrorAction SilentlyContinue
        Remove-Item "upload_error.txt" -ErrorAction SilentlyContinue
        Remove-Item $metadataFile -ErrorAction SilentlyContinue

        # Wait before checking again (stream ended or upload completed)
        Write-Host "Waiting 5 minutes before checking again..." -ForegroundColor Cyan
        Start-Sleep -Seconds 300

    } catch {
        Write-Host "Error: $_" -ForegroundColor Red
        Start-Sleep -Seconds 60
    }
}