#!/bin/zsh
# Baut die Mac-App und das Windows-Paket aus ../index.html.
# Aufruf im Terminal:  zsh bauen.sh
set -e
cd "$(dirname "$0")"
SRC="../index.html"
OUT="../Apps"
TMP="$(mktemp -d)"
APP="$TMP/Klausuraufsicht.app"

# --- Symbol ---
swift icon.swift "$TMP/icon1024.png"
ICONSET="$TMP/AppIcon.iconset"; mkdir -p "$ICONSET"
for s in 16 32 128 256 512; do
  sips -z $s $s "$TMP/icon1024.png" --out "$ICONSET/icon_${s}x${s}.png" >/dev/null
  sips -z $((s*2)) $((s*2)) "$TMP/icon1024.png" --out "$ICONSET/icon_${s}x${s}@2x.png" >/dev/null
done
iconutil -c icns "$ICONSET" -o "$TMP/AppIcon.icns"

# --- App-Bundle ---
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources"
swiftc -O -target arm64-apple-macos12  main.swift -o "$TMP/arm"
swiftc -O -target x86_64-apple-macos12 main.swift -o "$TMP/x86"
lipo -create "$TMP/arm" "$TMP/x86" -output "$APP/Contents/MacOS/Klausuraufsicht"
cp "$SRC" "$APP/Contents/Resources/index.html"
cp "$TMP/AppIcon.icns" "$APP/Contents/Resources/AppIcon.icns"
cat > "$APP/Contents/Info.plist" <<'PLIST'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
  <key>CFBundleName</key><string>Klausuraufsicht</string>
  <key>CFBundleDisplayName</key><string>Klausuraufsicht</string>
  <key>CFBundleIdentifier</key><string>de.schule.klausuraufsicht</string>
  <key>CFBundleExecutable</key><string>Klausuraufsicht</string>
  <key>CFBundleIconFile</key><string>AppIcon</string>
  <key>CFBundlePackageType</key><string>APPL</string>
  <key>CFBundleShortVersionString</key><string>1.0</string>
  <key>CFBundleVersion</key><string>1</string>
  <key>CFBundleDevelopmentRegion</key><string>de</string>
  <key>LSMinimumSystemVersion</key><string>12.0</string>
  <key>LSApplicationCategoryType</key><string>public.app-category.education</string>
  <key>NSHighResolutionCapable</key><true/>
</dict></plist>
PLIST
codesign --force --deep -s - "$APP"

mkdir -p "$OUT"
rm -f "$OUT/Klausuraufsicht-Mac.zip"
ditto -c -k --keepParent "$APP" "$OUT/Klausuraufsicht-Mac.zip"

# --- Windows-Paket ---
WIN="$TMP/Klausuraufsicht"
mkdir -p "$WIN"
cp "$SRC" "$WIN/index.html"
perl -pe 's/\r?\n/\r\n/' "Klausuraufsicht starten.cmd" > "$WIN/Klausuraufsicht starten.cmd"
perl -pe 's/\r?\n/\r\n/' "LIESMICH Windows.txt" > "$WIN/LIESMICH Windows.txt"
rm -f "$OUT/Klausuraufsicht-Windows.zip"
(cd "$TMP" && zip -qr - Klausuraufsicht) > "$OUT/Klausuraufsicht-Windows.zip"

echo "Fertig: $(cd "$OUT" && pwd)"
rm -rf "$TMP"
