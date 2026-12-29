#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."
sourceVersion=$(cat VERSION)
app=build/SmartTouchBar.app
contents="$app/Contents"
mkdir -p "$contents/MacOS" "$contents/Resources" build/STB.iconset
swift Scripts/icon.swift build/STB.iconset
iconutil -c icns build/STB.iconset -o "$contents/Resources/SmartTouchBar.icns"
for lang in en zh-Hans; do
    plutil -lint "Resources/$lang.lproj/Localizable.strings"
    mkdir -p "$contents/Resources/$lang.lproj"
    cp "Resources/$lang.lproj/Localizable.strings" "$contents/Resources/$lang.lproj/"
done
cp Resources/Info.plist "$contents/Info.plist"
plutil -replace CFBundleShortVersionString -string "$sourceVersion" "$contents/Info.plist"
clang -arch arm64 -arch x86_64 -mmacosx-version-min=14.0 -fobjc-arc -fblocks -O2 -ISources \
    -framework Cocoa -framework ScreenCaptureKit -framework QuartzCore \
    -framework CoreAudio -lsqlite3 Sources/Shared.m Sources/*/*.m -o "$contents/MacOS/SmartTouchBar"
lipo "$contents/MacOS/SmartTouchBar" -verify_arch arm64 x86_64
codesign --force --sign - "$app"
codesign --verify --all-architectures --deep --strict "$app"
echo "Built $app (v$sourceVersion)"
