#!/bin/zsh
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "$0")/.." && pwd)"
APP_NAME="ClaudeCodeFinder.app"
INSTALL_PATH="/Applications/$APP_NAME"
EXT_ID="io.github.code2child.ClaudeCodeFinder.FinderSync"

"$ROOT_DIR/scripts/build.sh"

echo "/Applications에 설치 중..."
rm -rf "$INSTALL_PATH"
cp -R "$ROOT_DIR/build/$APP_NAME" "$INSTALL_PATH"

echo "Finder 확장 등록 및 활성화 중..."
/System/Library/Frameworks/CoreServices.framework/Frameworks/LaunchServices.framework/Support/lsregister -f "$INSTALL_PATH"
pluginkit -a "$INSTALL_PATH/Contents/PlugIns/ClaudeCodeFinderExtension.appex" || true
pluginkit -e use -i "$EXT_ID" || true
killall Finder >/dev/null 2>&1 || true

echo "설치 완료! Finder에서 폴더를 우클릭하면 'Add to Claude Code' 메뉴가 표시됩니다."
