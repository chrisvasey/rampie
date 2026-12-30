#!/bin/sh
# Builds build/Rampie.app.
set -eu
cd "$(dirname "$0")/.."
PATH="$HOME/.blood/bin:$PATH"
app=build/Rampie.app/Contents
mkdir -p build
blood build -o build/rampie
rm -rf build/Rampie.app
mkdir -p "$app/MacOS" "$app/Resources"
cp build/rampie "$app/MacOS/rampie"
cp -R themes "$app/Resources/themes"
cat > "$app/Info.plist" <<'P'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
  <key>CFBundleName</key><string>Rampie</string>
  <key>CFBundleIdentifier</key><string>dev.rampie.overlay</string>
  <key>CFBundleExecutable</key><string>rampie</string>
  <key>CFBundlePackageType</key><string>APPL</string>
  <key>CFBundleShortVersionString</key><string>0.1.0</string>
  <key>LSMinimumSystemVersion</key><string>15.0</string>
  <key>LSUIElement</key><true/>
  <key>NSHighResolutionCapable</key><true/>
</dict></plist>
P
codesign --force --sign - build/Rampie.app
echo "built build/Rampie.app"
