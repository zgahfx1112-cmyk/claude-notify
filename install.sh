#!/bin/bash
# Claude Notify Installer for macOS/Linux
# Usage: bash <(curl -fsSL https://raw.githubusercontent.com/zgahfx1112-cmyk/claude-notify/main/install.sh)

set -e

echo "Installing Claude Notify..."

# Check if Node.js is available
if ! command -v node &> /dev/null; then
    echo "Error: Node.js is required but not installed."
    echo "Please install Node.js from https://nodejs.org/"
    exit 1
fi

# Check if curl or wget is available
if command -v curl &> /dev/null; then
    DOWNLOAD_CMD="curl -fsSL"
elif command -v wget &> /dev/null; then
    DOWNLOAD_CMD="wget -qO-"
else
    echo "Error: curl or wget is required but not installed."
    exit 1
fi

# Create temporary directory
TEMP_DIR=$(mktemp -d)
trap "rm -rf $TEMP_DIR" EXIT

echo "Downloading Claude Notify from GitHub..."

# Download and extract repository
cd "$TEMP_DIR"
$DOWNLOAD_CMD "https://github.com/zgahfx1112-cmyk/claude-notify/archive/refs/heads/main.tar.gz" | tar xz

# Find the extracted directory
EXTRACTED_DIR=$(ls -d claude-notify-* 2>/dev/null | head -n 1)

if [ -z "$EXTRACTED_DIR" ]; then
    echo "Error: Failed to extract repository."
    exit 1
fi

# Run the installer
echo "Running installer..."
cd "$EXTRACTED_DIR"
node install.js

echo ""
echo "Installation complete!"
echo "Please restart Claude Code to activate the skill."
