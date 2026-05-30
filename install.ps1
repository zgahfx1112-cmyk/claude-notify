# Claude Notify Installer for Windows
# Usage: irm https://raw.githubusercontent.com/zgahfx1112-cmyk/claude-notify/main/install.ps1 | iex

$ErrorActionPreference = "Stop"

Write-Host "Installing Claude Notify..." -ForegroundColor Cyan

# Check if Node.js is available
try {
    $null = Get-Command node -ErrorAction Stop
} catch {
    Write-Host "Error: Node.js is required but not installed." -ForegroundColor Red
    Write-Host "Please install Node.js from https://nodejs.org/" -ForegroundColor Yellow
    exit 1
}

# Create temporary directory
$tempDir = Join-Path $env:TEMP "claude-notify-install"
if (Test-Path $tempDir) {
    Remove-Item -Recurse -Force $tempDir
}
New-Item -ItemType Directory -Path $tempDir -Force | Out-Null

Write-Host "Downloading Claude Notify from GitHub..." -ForegroundColor Cyan

# Download repository as zip
$zipUrl = "https://github.com/zgahfx1112-cmyk/claude-notify/archive/refs/heads/main.zip"
$zipPath = Join-Path $tempDir "repo.zip"

try {
    Invoke-WebRequest -Uri $zipUrl -OutFile $zipPath -UseBasicParsing
} catch {
    Write-Host "Error: Failed to download repository." -ForegroundColor Red
    Write-Host $_.Exception.Message -ForegroundColor Red
    exit 1
}

# Extract zip
Write-Host "Extracting files..." -ForegroundColor Cyan
Expand-Archive -Path $zipPath -DestinationPath $tempDir -Force

# Find the extracted directory
$extractedDir = Get-ChildItem -Path $tempDir -Directory | Where-Object { $_.Name -like "claude-notify-*" } | Select-Object -First 1

if (-not $extractedDir) {
    Write-Host "Error: Failed to extract repository." -ForegroundColor Red
    exit 1
}

# Run the installer
Write-Host "Running installer..." -ForegroundColor Cyan
$installScript = Join-Path $extractedDir.FullName "install.js"

try {
    Set-Location $extractedDir.FullName
    node $installScript
} catch {
    Write-Host "Error: Installation failed." -ForegroundColor Red
    Write-Host $_.Exception.Message -ForegroundColor Red
    exit 1
} finally {
    # Cleanup
    Set-Location $env:USERPROFILE
    Remove-Item -Recurse -Force $tempDir -ErrorAction SilentlyContinue
}

Write-Host ""
Write-Host "Installation complete!" -ForegroundColor Green
Write-Host "Please restart Claude Code to activate the skill." -ForegroundColor Yellow
