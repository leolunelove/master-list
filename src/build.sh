#!/bin/bash
set -eu
cd "$(dirname "$0")"
app="../Master List.app"
mkdir -p "$app/Contents/MacOS" "$app/Contents/Resources" ../cache
cp Info.plist "$app/Contents/"
cp releases.json AppIcon.icns art/dash.png art/plane.png art/swoop.png "$app/Contents/Resources/"
for arch in arm64 x86_64; do
  xcrun swiftc -target "$arch-apple-macosx13.0" -module-cache-path ../cache -O -parse-as-library Model.swift ReleaseInfo.swift App.swift -o "../MasterList-$arch"
done
xcrun lipo -create ../MasterList-arm64 ../MasterList-x86_64 -output "$app/Contents/MacOS/MasterList"
codesign -s - --force "$app"
codesign --verify --deep --strict "$app"
