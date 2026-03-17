#!/bin/bash
set -e

APP_NAME="zClarity"
VERSION="1.0.0"
BUILD_DIR="build"
DMG_NAME="${APP_NAME}-${VERSION}.dmg"

echo "🔨 Building Release..."
swift build -c release

echo "📦 Creating App Bundle..."
rm -rf "$BUILD_DIR"
mkdir -p "$BUILD_DIR/${APP_NAME}.app/Contents/MacOS"
mkdir -p "$BUILD_DIR/${APP_NAME}.app/Contents/Resources"

cp .build/release/zClarity "$BUILD_DIR/${APP_NAME}.app/Contents/MacOS/"

cat > "$BUILD_DIR/${APP_NAME}.app/Contents/Info.plist" << PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>CFBundleExecutable</key>
    <string>zClarity</string>
    <key>CFBundleIdentifier</key>
    <string>com.zclarity.app</string>
    <key>CFBundleName</key>
    <string>zClarity</string>
    <key>CFBundleVersion</key>
    <string>${VERSION}</string>
    <key>CFBundleShortVersionString</key>
    <string>${VERSION}</string>
    <key>LSMinimumSystemVersion</key>
    <string>13.0</string>
    <key>NSHighResolutionCapable</key>
    <true/>
    <key>LSUIElement</key>
    <false/>
</dict>
</plist>
PLIST

echo "🔐 Signing App..."
codesign --force --deep --sign - "$BUILD_DIR/${APP_NAME}.app" 2>/dev/null || echo "⚠️  Signing skipped"

echo "💿 Creating DMG..."
rm -f "$DMG_NAME"
hdiutil create -volname "$APP_NAME" -srcfolder "$BUILD_DIR" -ov -format UDZO "$DMG_NAME"

echo "✅ DMG created: $DMG_NAME"
ls -lh "$DMG_NAME"
