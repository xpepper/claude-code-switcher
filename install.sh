#!/bin/bash

# ABOUTME: Installation script for Claude Code mode switcher
# ABOUTME: Installs claude-switch to ~/bin/

set -e

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
BIN_DIR="$HOME/bin"
TARGET="$BIN_DIR/claude-switch"
SOURCE="$SCRIPT_DIR/bin/claude-switch"

# Create bin directory if it doesn't exist
if [ ! -d "$BIN_DIR" ]; then
    echo "Creating $BIN_DIR..."
    mkdir -p "$BIN_DIR"
fi

# Copy script
echo "Installing claude-switch to $TARGET..."
cp "$SOURCE" "$TARGET"
chmod +x "$TARGET"

# Check if ~/bin is in PATH
if echo ":$PATH:" | grep -q ":$BIN_DIR:"; then
    echo "✓ Installation complete!"
    echo "  Run 'claude-switch status' to verify"
else
    echo "✓ Installation complete!"
    echo "  WARNING: $BIN_DIR is not in your PATH"
    echo "  Add this to your shell profile (~/.zshrc or ~/.bashrc):"
    echo "    export PATH=\"\$HOME/bin:\$PATH\""
fi
