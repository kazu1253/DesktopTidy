#!/bin/bash
set -euo pipefail

cd "$(dirname "$0")/.."
output_dir="${1:-build/release}"
mkdir -p "$output_dir"
output_dir="$(cd "$output_dir" && pwd)"

scratch_dir="$(mktemp -d)"
trap 'rm -rf "$scratch_dir"' EXIT

xcodebuild build -project DesktopTidy.xcodeproj -scheme DesktopTidy \
    -configuration Release -destination 'generic/platform=macOS' \
    -derivedDataPath "$output_dir/DerivedData" \
    ARCHS='arm64 x86_64' ONLY_ACTIVE_ARCH=NO

app="$output_dir/DerivedData/Build/Products/Release/DesktopTidy.app"
info="$app/Contents/Info.plist"
version="$(/usr/libexec/PlistBuddy -c 'Print CFBundleShortVersionString' "$info")"
zip_name="DesktopTidy-${version}-macOS-universal.zip"

ditto -c -k --keepParent "$app" "$scratch_dir/$zip_name"
ditto -x -k "$scratch_dir/$zip_name" "$scratch_dir/extracted"

extracted_app="$scratch_dir/extracted/DesktopTidy.app"
plutil -lint "$extracted_app/Contents/Info.plist"
lipo "$extracted_app/Contents/MacOS/DesktopTidy" -verify_arch arm64 x86_64
codesign --verify --deep --strict --all-architectures "$extracted_app"

mv "$scratch_dir/$zip_name" "$output_dir/$zip_name"
(
    cd "$output_dir"
    shasum -a 256 "$zip_name" > "$zip_name.sha256"
    shasum -a 256 -c "$zip_name.sha256"
)
