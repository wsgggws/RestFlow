#!/bin/bash
set -euo pipefail
PROJECT_ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$PROJECT_ROOT"
APP_PATH="$PROJECT_ROOT/dist/RestFlow.app"
codesign --verify --deep --strict "$APP_PATH"
VERSION=$(/usr/libexec/PlistBuddy -c 'Print CFBundleShortVersionString' "$APP_PATH/Contents/Info.plist")
ARCHS=$(lipo -archs "$APP_PATH/Contents/MacOS/RestFlow")
case "$ARCHS" in
    "arm64 x86_64"|"x86_64 arm64")
        ARCH=universal
        ./scripts/verify-architectures.sh "$APP_PATH/Contents/Frameworks/Lottie.framework/Lottie" arm64 x86_64
        ;;
    arm64|x86_64) ARCH="$ARCHS" ;;
    *) echo "Unsupported app architectures: $ARCHS" >&2; exit 1 ;;
esac
ARCHIVE="RestFlow-$VERSION-$ARCH.app.zip"
ditto -c -k --sequesterRsrc --keepParent "$APP_PATH" "$PROJECT_ROOT/dist/$ARCHIVE"
cd "$PROJECT_ROOT/dist"
shasum -a 256 "$ARCHIVE" > "$ARCHIVE.sha256"
echo "$PROJECT_ROOT/dist/$ARCHIVE"
