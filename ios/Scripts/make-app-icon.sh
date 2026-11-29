#!/usr/bin/env bash
# Makes a 1024x1024 app icon for the iOS build out of img/icon.png.
# Runs in GitHub Actions before xcodebuild; missing sources are not an error.
set -euo pipefail

SOURCE="${1:-img/icon.png}"
TARGET="ios/Nitros/Assets.xcassets/AppIcon.appiconset"

if [ ! -f "$SOURCE" ]; then
  echo "No icon source at $SOURCE — building without an app icon."
  exit 0
fi

mkdir -p "$TARGET"
sips -s format png --resampleHeightWidth 1024 1024 "$SOURCE" --out "$TARGET/AppIcon-1024.png" >/dev/null

cat > "$TARGET/Contents.json" <<'JSON'
{
  "images" : [
    {
      "filename" : "AppIcon-1024.png",
      "idiom" : "universal",
      "platform" : "ios",
      "size" : "1024x1024"
    }
  ],
  "info" : {
    "author" : "xcode",
    "version" : 1
  }
}
JSON

echo "App icon written to $TARGET/AppIcon-1024.png"
