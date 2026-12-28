#!/bin/bash
# Builds dist/Bytebrook.app for Apple silicon and Intel.
# Set CODESIGN_IDENTITY to sign with a certificate. The default is an ad hoc signature.
set -euo pipefail
cd "$(dirname "$0")/.."

build=(swift build -c release --product Bytebrook --arch arm64 --arch x86_64)
"${build[@]}"
binary="$("${build[@]}" --show-bin-path)/Bytebrook"

app="dist/Bytebrook.app"
rm -rf "$app"
mkdir -p "$app/Contents/MacOS" "$app/Contents/Resources"
cp "$binary" "$app/Contents/MacOS/Bytebrook"
cp Resources/Info.plist "$app/Contents/Info.plist"
cp Resources/AppIcon.icns "$app/Contents/Resources/AppIcon.icns"

codesign --force --options runtime \
    --entitlements Resources/Bytebrook.entitlements \
    --sign "${CODESIGN_IDENTITY:--}" "$app"
codesign --verify --strict "$app"
echo "Built $app"
