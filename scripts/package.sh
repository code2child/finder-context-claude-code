#!/bin/zsh
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "$0")/.." && pwd)"
DIST_DIR="$ROOT_DIR/dist"
APP_NAME="ClaudeCodeFinder.app"
APP_BUNDLE="$ROOT_DIR/build/$APP_NAME"
VERSION="${VERSION:-1.0.0}"

"$ROOT_DIR/scripts/build.sh"

rm -rf "$DIST_DIR"
mkdir -p "$DIST_DIR"

ZIP_PATH="$DIST_DIR/ClaudeCodeFinder-${VERSION}-universal.zip"
DMG_PATH="$DIST_DIR/ClaudeCodeFinder-${VERSION}-universal.dmg"
DMG_STAGING="$ROOT_DIR/build/dmg_staging"

echo "ZIP 패키지 생성 중..."
ditto -c -k --keepParent "$APP_BUNDLE" "$ZIP_PATH"

echo "DMG 이미지 생성 중..."
mkdir -p "$DMG_STAGING"
cp -R "$APP_BUNDLE" "$DMG_STAGING/"
ln -s /Applications "$DMG_STAGING/Applications"
hdiutil create -volname "Claude Code Finder" \
    -srcfolder "$DMG_STAGING" \
    -ov -format UDZO \
    "$DMG_PATH" >/dev/null

echo "SHA256 체크섬 생성 중..."
(cd "$DIST_DIR" && shasum -a 256 "$(basename "$ZIP_PATH")" "$(basename "$DMG_PATH")" > SHA256SUMS.txt)

echo "패키징 완료:"
ls -lh "$DIST_DIR"
cat "$DIST_DIR/SHA256SUMS.txt"
