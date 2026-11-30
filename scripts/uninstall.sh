#!/bin/zsh
set -euo pipefail

INSTALL_PATH="/Applications/ClaudeCodeFinder.app"
EXT_ID="io.github.code2child.ClaudeCodeFinder.FinderSync"

echo "Finder 확장 비활성화 및 제거 중..."
pluginkit -e ignore -i "$EXT_ID" >/dev/null 2>&1 || true
if [[ -d "$INSTALL_PATH" ]]; then
    pluginkit -r "$INSTALL_PATH/Contents/PlugIns/ClaudeCodeFinderExtension.appex" >/dev/null 2>&1 || true
    rm -rf "$INSTALL_PATH"
fi

killall Finder >/dev/null 2>&1 || true
echo "제거 완료: $INSTALL_PATH"
