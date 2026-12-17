#!/usr/bin/env bash
set -euo pipefail

APP_NAME="TokenBorn"
VERSION="${1:-1.0.0}"
ROOT_DIR="$(cd "$(dirname "$0")" && pwd)"
APP_PATH="$ROOT_DIR/${APP_NAME}.app"
DIST_DIR="$ROOT_DIR/dist"
SIGN_ID="${APPLE_SIGN_IDENTITY:--}"
REPO_SLUG="${GITHUB_REPO:-simonsong9955-pixel/TokenBorn}"

mkdir -p "$DIST_DIR"

echo "==> [1/5] Assembling ${APP_NAME}.app from clean source (v${VERSION})..."
rm -rf "$APP_PATH"
mkdir -p "$APP_PATH/Contents/MacOS" "$APP_PATH/Contents/Resources"
cp "$ROOT_DIR/Info.plist" "$APP_PATH/Contents/Info.plist"
cp -R "$ROOT_DIR/Resources/"* "$APP_PATH/Contents/Resources/"

# Optional standalone Python runtime (e.g. from astral-sh/python-build-standalone).
# By default TokenBorn uses macOS system /usr/bin/python3 so every build is 100% reproducible.
if [[ -n "${EMBED_PYTHON_DIR:-}" ]]; then
  if [[ ! -x "${EMBED_PYTHON_DIR}/bin/python3.12" ]]; then
    echo "ERROR: EMBED_PYTHON_DIR set but bin/python3.12 not found at ${EMBED_PYTHON_DIR}" >&2
    exit 1
  fi
  cp -R "${EMBED_PYTHON_DIR}" "$APP_PATH/Contents/Resources/runtime"
  echo "    Embedded standalone Python from EMBED_PYTHON_DIR"
fi

/usr/libexec/PlistBuddy -c "Set :CFBundleShortVersionString ${VERSION}" "$APP_PATH/Contents/Info.plist" 2>/dev/null || \
  /usr/libexec/PlistBuddy -c "Add :CFBundleShortVersionString string ${VERSION}" "$APP_PATH/Contents/Info.plist"
/usr/libexec/PlistBuddy -c "Set :TBGitHubRepo ${REPO_SLUG}" "$APP_PATH/Contents/Info.plist" 2>/dev/null || \
  /usr/libexec/PlistBuddy -c "Add :TBGitHubRepo string ${REPO_SLUG}" "$APP_PATH/Contents/Info.plist"

echo "==> [2/5] Compiling Universal HostMain.swift (arm64 + x86_64, strict)..."
BIN_OUT="$APP_PATH/Contents/MacOS/${APP_NAME}"
TMP_BIN_DIR="$(mktemp -d)"
STAGE=""
trap 'rm -rf "$TMP_BIN_DIR" ${STAGE:+"$STAGE"}' EXIT

swiftc -O -target arm64-apple-macos13.0 "$ROOT_DIR/HostMain.swift" -framework Cocoa -framework WebKit -framework UserNotifications -o "$TMP_BIN_DIR/bin_arm64"
swiftc -O -target x86_64-apple-macos13.0 "$ROOT_DIR/HostMain.swift" -framework Cocoa -framework WebKit -framework UserNotifications -o "$TMP_BIN_DIR/bin_x86_64"
lipo -create "$TMP_BIN_DIR/bin_arm64" "$TMP_BIN_DIR/bin_x86_64" -output "$BIN_OUT"
echo "    Built Universal binary (arm64 + x86_64)"

echo "==> [3/5] Code signing (${SIGN_ID})..."
if [[ "$SIGN_ID" == "-" ]]; then
  codesign --force --deep --sign - "$APP_PATH"
  echo "    NOTE: Ad-hoc signed (not Apple notarized). Users may need: xattr -cr /Applications/TokenBorn.app"
else
  codesign --force --deep --options runtime --timestamp --sign "$SIGN_ID" "$APP_PATH"
fi

echo "==> [4/5] Packaging ZIP & DMG..."
ZIP_OUT="$DIST_DIR/${APP_NAME}-v${VERSION}-macOS.zip"
DMG_OUT="$DIST_DIR/${APP_NAME}-v${VERSION}-macOS.dmg"
rm -f "$ZIP_OUT" "$DMG_OUT"

ditto -c -k --sequesterRsrc --keepParent "$APP_PATH" "$ZIP_OUT"

STAGE="$(mktemp -d)"
cp -R "$APP_PATH" "$STAGE/${APP_NAME}.app"
ln -s /Applications "$STAGE/Applications"
hdiutil create -volname "${APP_NAME} ${VERSION}" -srcfolder "$STAGE" -ov -format UDZO "$DMG_OUT" >/dev/null

if [[ -n "${NOTARY_PROFILE:-}" && "$SIGN_ID" != "-" ]]; then
  echo "==> [4.5/5] Submitting DMG for Apple Notarization..."
  xcrun notarytool submit "$DMG_OUT" --keychain-profile "$NOTARY_PROFILE" --wait
  xcrun stapler staple "$DMG_OUT"
fi

echo "==> [5/5] Generating SHA-256 checksums..."
(cd "$DIST_DIR" && shasum -a 256 "${APP_NAME}-v${VERSION}-macOS.dmg" "${APP_NAME}-v${VERSION}-macOS.zip" > "SHA256SUMS.txt")
ls -lh "$DIST_DIR"
