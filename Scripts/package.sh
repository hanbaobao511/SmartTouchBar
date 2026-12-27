#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."
Scripts/test.sh
Scripts/build.sh
mkdir -p dist
name="SmartTouchBar-v$(cat VERSION)-$(uname -m).zip"
ditto -c -k --keepParent --norsrc --noextattr build/SmartTouchBar.app "dist/$name"
cd dist
shasum -a 256 "$name" > SHA256SUMS.txt
shasum -a 256 -c SHA256SUMS.txt
unzip -tq "$name"
