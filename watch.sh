#!/bin/sh

ZIG_VERSION="0.15.2"
#ZIG_VERSION="master"

# Check if inotifywait is available (POSIX-compliant version)
if ! command -v inotifywait >/dev/null 2>&1; then
    echo "Error: inotifywait not found. Install inotify-tools."
    exit 1
fi

# Run the initial build
clear
echo "Initial build..."
zvm run $ZIG_VERSION build

# Watch for changes in .zig files only
inotifywait -m -e close_write --include '\.zig$' . |
while read -r path action file; do
    clear
    echo "File changed: $file"
    zvm run $ZIG_VERSION build
done
