#!/bin/bash
# Builds Bytebrook, installs it in /Applications, and opens it.
set -euo pipefail
cd "$(dirname "$0")/.."

scripts/build-app.sh

destination="/Applications/Bytebrook.app"
running="$destination/Contents/MacOS/Bytebrook"
if pkill -f "^$running"; then
    # Give the running copy time to save its history.
    for _ in {1..50}; do
        pgrep -f "^$running" >/dev/null || break
        sleep 0.1
    done
fi
rm -rf "$destination"
cp -R dist/Bytebrook.app "$destination"
open "$destination"
echo "Installed $destination"
