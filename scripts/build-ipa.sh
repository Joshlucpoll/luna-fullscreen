#!/bin/sh
# Builds an unsigned LunaFullscreen.ipa for SideStore (it re-signs on the device).
set -eu
cd "$(dirname "$0")/.."
rm -rf build LunaFullscreen.ipa
xcodebuild -project LunaFullscreen.xcodeproj -scheme LunaFullscreen -configuration Release -sdk iphoneos \
  -derivedDataPath build CODE_SIGNING_ALLOWED=NO -quiet build
mkdir -p build/ipa/Payload
cp -R build/Build/Products/Release-iphoneos/LunaFullscreen.app build/ipa/Payload/
(cd build/ipa && zip -qry ../../LunaFullscreen.ipa Payload)
echo "Built $(pwd)/LunaFullscreen.ipa"
