#!/bin/bash
# Builds and signs build/DockCycler.app. A real certificate keeps the Accessibility
# permission across rebuilds; the ad-hoc fallback ("-") loses it every time.
set -euo pipefail
cd "$(dirname "$0")"

swift build -c release
app=build/DockCycler.app
rm -rf "$app"
mkdir -p "$app/Contents/MacOS" "$app/Contents/Resources"
cp Resources/Info.plist "$app/Contents/"
cp -R Resources/*.lproj Resources/AppIcon.icns "$app/Contents/Resources/"
cp "$(swift build -c release --show-bin-path)/DockCycler" "$app/Contents/MacOS/"

identity=$(security find-identity -v -p codesigning | awk '/Apple Development|Developer ID Application/ {print $2; exit}')
codesign --force --options runtime --sign "${identity:--}" "$app"
codesign --verify --strict "$app"
echo "Built $PWD/$app"
