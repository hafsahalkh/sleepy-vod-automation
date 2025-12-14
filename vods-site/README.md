# VODs Archive

This repository hosts a collection of stream VODs uploaded from Twitch.

## Live Site
Visit the VODs archive at: `https://[your-username].github.io/[repo-name]/`

## How to Add VODs

### Option 1: Manual Edit
1. Edit `vods.json`
2. Add a new entry to the `vods` array:
```json
{
  "url": "https://youtube.com/watch?v=VIDEO_ID",
  "title": "Stream Title - Date",
  "date": "2024-12-12",
  "addedAt": "2024-12-12T10:00:00Z"
}
```
3. Commit and push

### Option 2: GitHub Actions
1. Go to Actions → Update VODs List
2. Click "Run workflow"
3. Enter the YouTube URL and title
4. The VOD will be automatically added

## Local Testing
Open `index.html` in your browser to test locally.

## Setup GitHub Pages
1. Go to Settings → Pages
2. Source: Deploy from a branch
3. Branch: main (or master)
4. Folder: / (root)
5. Save

Your site will be available at `https://[your-username].github.io/[repo-name]/`