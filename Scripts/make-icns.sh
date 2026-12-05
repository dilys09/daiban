#!/bin/bash
# 可选：把 AppIcon 转成独立的 .icns。
# 日常编译不需要这一步，Xcode 会直接使用 Assets.xcassets/AppIcon.appiconset。
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
ICONSET="$ROOT/build/AppIcon.iconset"
mkdir -p "$ICONSET"
SRC="$ROOT/Daiban/Assets.xcassets/AppIcon.appiconset"
cp "$SRC/icon_16x16.png"       "$ICONSET/icon_16x16.png"
cp "$SRC/icon_16x16@2x.png"    "$ICONSET/icon_16x16@2x.png"
cp "$SRC/icon_32x32.png"       "$ICONSET/icon_32x32.png"
cp "$SRC/icon_32x32@2x.png"    "$ICONSET/icon_32x32@2x.png"
cp "$SRC/icon_128x128.png"     "$ICONSET/icon_128x128.png"
cp "$SRC/icon_128x128@2x.png"  "$ICONSET/icon_128x128@2x.png"
cp "$SRC/icon_256x256.png"     "$ICONSET/icon_256x256.png"
cp "$SRC/icon_256x256@2x.png"  "$ICONSET/icon_256x256@2x.png"
cp "$SRC/icon_512x512.png"     "$ICONSET/icon_512x512.png"
cp "$SRC/icon_512x512@2x.png"  "$ICONSET/icon_512x512@2x.png"
iconutil -c icns "$ICONSET" -o "$ROOT/build/待办.icns"
echo "已生成 $ROOT/build/待办.icns"
