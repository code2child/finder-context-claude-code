#!/bin/zsh
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "$0")/.." && pwd)"
BUILD_DIR="$ROOT_DIR/build"
APP_NAME="ClaudeCodeFinder.app"
APP_BUNDLE="$BUILD_DIR/$APP_NAME"
EXT_NAME="ClaudeCodeFinderExtension.appex"
EXT_BUNDLE="$APP_BUNDLE/Contents/PlugIns/$EXT_NAME"
ICON_TMP="$BUILD_DIR/icons"

rm -rf "$BUILD_DIR"
mkdir -p "$APP_BUNDLE/Contents/MacOS"
mkdir -p "$APP_BUNDLE/Contents/Resources"
mkdir -p "$EXT_BUNDLE/Contents/MacOS"
mkdir -p "$EXT_BUNDLE/Contents/Resources"
mkdir -p "$ICON_TMP"

echo "1/5 아이콘 에셋 생성..."
swift "$ROOT_DIR/assets/generate_icon.swift" "$ICON_TMP"
iconutil -c icns "$ICON_TMP/AppIcon.iconset" -o "$APP_BUNDLE/Contents/Resources/AppIcon.icns"
cp "$ICON_TMP/claude-icon.png" "$EXT_BUNDLE/Contents/Resources/claude-icon.png"
cp "$ICON_TMP/claude-icon@2x.png" "$EXT_BUNDLE/Contents/Resources/claude-icon@2x.png"

echo "2/5 Info.plist 복사..."
cp "$ROOT_DIR/HostApp/Info.plist" "$APP_BUNDLE/Contents/Info.plist"
cp "$ROOT_DIR/FinderExtension/Info.plist" "$EXT_BUNDLE/Contents/Info.plist"

echo "3/5 HostApp Universal Binary (arm64 + x86_64) 컴파일..."
swiftc -O -target arm64-apple-macos13.0 -framework Cocoa \
    -o "$BUILD_DIR/HostApp_arm64" "$ROOT_DIR/HostApp/main.swift"
swiftc -O -target x86_64-apple-macos13.0 -framework Cocoa \
    -o "$BUILD_DIR/HostApp_x86_64" "$ROOT_DIR/HostApp/main.swift"
lipo -create -output "$APP_BUNDLE/Contents/MacOS/ClaudeCodeFinder" \
    "$BUILD_DIR/HostApp_arm64" "$BUILD_DIR/HostApp_x86_64"

echo "4/5 FinderSyncExtension Universal Binary (arm64 + x86_64) 컴파일..."
swiftc -O -target arm64-apple-macos13.0 -parse-as-library -application-extension \
    -module-name ClaudeCodeFinderExtension -framework Cocoa -framework FinderSync \
    -Xlinker -e -Xlinker _NSExtensionMain \
    -o "$BUILD_DIR/Ext_arm64" "$ROOT_DIR/FinderExtension/FinderSync.swift"
swiftc -O -target x86_64-apple-macos13.0 -parse-as-library -application-extension \
    -module-name ClaudeCodeFinderExtension -framework Cocoa -framework FinderSync \
    -Xlinker -e -Xlinker _NSExtensionMain \
    -o "$BUILD_DIR/Ext_x86_64" "$ROOT_DIR/FinderExtension/FinderSync.swift"
lipo -create -output "$EXT_BUNDLE/Contents/MacOS/ClaudeCodeFinderExtension" \
    "$BUILD_DIR/Ext_arm64" "$BUILD_DIR/Ext_x86_64"

echo "5/5 코드 서명..."
SIGN_IDENTITY="${CODESIGN_IDENTITY:--}"
codesign --force --sign "$SIGN_IDENTITY" --entitlements "$ROOT_DIR/FinderExtension/Entitlements.plist" "$EXT_BUNDLE"
codesign --force --sign "$SIGN_IDENTITY" "$APP_BUNDLE"
codesign --verify --deep --strict "$APP_BUNDLE"

echo "빌드 완료: $APP_BUNDLE"
