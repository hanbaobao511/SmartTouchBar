#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."
mkdir -p build
clang -arch arm64 -arch x86_64 -mmacosx-version-min=14.0 -fobjc-arc -fblocks -ISources -framework Cocoa \
    -framework QuartzCore -framework CoreAudio -framework ScreenCaptureKit -lsqlite3 \
    Sources/Shared.m Sources/News/Feed.m Sources/AI/*.m Sources/Music/*.m Tests/StateTests.m -o build/StateTests
build/StateTests
for lang in en zh-Hans; do
    plutil -lint "Resources/$lang.lproj/Localizable.strings"
done
clang -arch arm64 -arch x86_64 -mmacosx-version-min=14.0 -fobjc-arc -ISources -framework Cocoa -framework QuartzCore \
    Sources/Shared.m Sources/TouchBar/*.m Sources/News/Ticker.m Tests/LayoutTests.m -o build/LayoutTests
for width in 0 25 30 40 50; do
    build/LayoutTests -NewsWidth "$width"
done
