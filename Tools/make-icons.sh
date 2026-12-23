#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."
tmp=$(mktemp -d); trap 'rm -rf "$tmp"' EXIT
sed '/^struct StageView/,$d' Lauschbande/StageView.swift > "$tmp/StageScene.swift"
xcrun swiftc -swift-version 5 -o "$tmp/icons" Tools/main.swift "$tmp/StageScene.swift" \
  Lauschbande/{Schedule,Daylight,Theme,Characters,Costumes,Scenery,Cat,AudioLevels}.swift
"$tmp/icons" Lauschbande/Assets.xcassets
