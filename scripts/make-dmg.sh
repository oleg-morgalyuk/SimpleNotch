#!/bin/bash
# Builds the Release app and packs it into dist/SimpleNotch-<version>.dmg.
#
# The app is signed ad hoc, so macOS will not open a downloaded copy without an
# extra step; see "Install" in ReadMe.md.
set -euo pipefail
cd "$(dirname "$0")/.."

xcodebuild build \
  -project DynamicIsland.xcodeproj \
  -scheme DynamicIsland \
  -configuration Release \
  -destination "platform=macOS" \
  -derivedDataPath build \
  -quiet

app="build/Build/Products/Release/SimpleNotch.app"
version=$(plutil -extract CFBundleShortVersionString raw "$app/Contents/Info.plist")
dmg="dist/SimpleNotch-$version.dmg"

stage=$(mktemp -d)
trap 'rm -rf "${stage:?}"' EXIT
ditto "$app" "$stage/Simple Notch.app"
ln -s /Applications "$stage/Applications"

mkdir -p dist
hdiutil create -volname "Simple Notch" -srcfolder "$stage" -ov -format UDZO "$dmg" >/dev/null
hdiutil verify "$dmg" >/dev/null
echo "$dmg"
