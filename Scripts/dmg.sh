#!/bin/bash
# Run Scripts/package.sh first. Requires dmgbuild 2.0.0 on PATH.
set -euo pipefail
cd "$(dirname "$0")/.."
name="SmartTouchBar-v$(cat VERSION)-universal"
command -v dmgbuild >/dev/null || { echo "Install dmgbuild 2.0.0 in a virtual environment first." >&2; exit 1; }
tmp=$(mktemp -d "${TMPDIR:-/tmp}/SmartTouchBar.XXXXXXXX")
trap 'rm -r "$tmp"' EXIT
ditto -x -k "dist/$name.zip" "$tmp"
check_app() {
    codesign --verify --all-architectures --deep --strict "$1"
    lipo "$1/Contents/MacOS/SmartTouchBar" -verify_arch arm64 x86_64
    test "$(plutil -extract CFBundleShortVersionString raw "$1/Contents/Info.plist")" = "$(cat VERSION)"
}
check_app "$tmp/SmartTouchBar.app"
swift Scripts/DMG/Background.swift "$tmp" "$(cat VERSION)"
dmgbuild -s Scripts/DMG/settings.py -D root="$tmp" SmartTouchBar "$tmp/$name.dmg"
hdiutil verify "$tmp/$name.dmg"
mkdir "$tmp/mount"
hdiutil attach -readonly -nobrowse -mountpoint "$tmp/mount" "$tmp/$name.dmg"
trap 'hdiutil detach "$tmp/mount" && rm -r "$tmp"' EXIT
test "$(readlink "$tmp/mount/Applications")" = /Applications
ditto "$tmp/mount/SmartTouchBar.app" "$tmp/copied.app"
check_app "$tmp/copied.app"
diff -qr "$tmp/SmartTouchBar.app/Contents" "$tmp/copied.app/Contents"
mv "$tmp/$name.dmg" dist/
(cd dist && shasum -a 256 "$name.dmg" > "$name.dmg.sha256")
