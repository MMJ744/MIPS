#!/bin/bash
# Builds self-contained downloads (Java bundled) into dist/:
#   MIPS-Windows.zip, MIPS-Mac-AppleSilicon.zip, MIPS-Mac-Intel.zip, MIPS-Linux.tar.gz
# Requires: a Java 8 JDK with JavaFX in JAVA_HOME, curl, zip, ImageMagick (convert), python3 + Pillow.
# Windows .exe is made with Launch4j (downloaded automatically; Linux x64 host only).
set -euo pipefail
cd "$(dirname "$0")/.."
ROOT="$PWD"
CACHE="$ROOT/packaging/.cache"
DIST="$ROOT/dist"
WORK="$ROOT/build/package"
ZULU="zulu8.98.0.201-ca-fx-jre8.0.514"
VERSION="${VERSION:-1.0}"
mkdir -p "$CACHE"
rm -rf "$DIST" "$WORK" && mkdir -p "$DIST" "$WORK"

fetch() { [ -f "$CACHE/$1" ] || curl -fL --progress-bar -o "$CACHE/$1" "$2"; }

./gradlew -q fatJar
JAR="$ROOT/build/libs/MIPS.jar"
RES="$ROOT/src/main/resources"

# ---------- Windows ----------
fetch "$ZULU-win_x64.zip" "https://cdn.azul.com/zulu/bin/$ZULU-win_x64.zip"
fetch launch4j.tgz "https://sourceforge.net/projects/launch4j/files/launch4j-3/3.50/launch4j-3.50-linux-x64.tgz/download"
[ -d "$CACHE/launch4j" ] || tar -xzf "$CACHE/launch4j.tgz" -C "$CACHE"
W="$WORK/windows/MIPS"
mkdir -p "$W/src/main"
unzip -q "$CACHE/$ZULU-win_x64.zip" -d "$WORK/windows"
mv "$WORK/windows/$ZULU-win_x64" "$W/jre"
cp -r "$RES" "$W/src/main/resources"
cp "$JAR" "$W/MIPS.jar"
convert "$RES/icon.png" -background none -gravity center -extent 156x156 -define icon:auto-resize=256,64,48,32,16 "$WORK/MIPS.ico"
cat > "$WORK/launch4j.xml" <<XML
<launch4jConfig>
  <headerType>gui</headerType>
  <jar>MIPS.jar</jar>
  <dontWrapJar>true</dontWrapJar>
  <outfile>$W/MIPS.exe</outfile>
  <errTitle>M.I.P.S.</errTitle>
  <chdir>.</chdir>
  <icon>$WORK/MIPS.ico</icon>
  <jre>
    <path>jre</path>
    <requires64Bit>true</requires64Bit>
    <minVersion>1.8.0</minVersion>
    <opt>-Djava.net.preferIPv4Stack=true</opt>
  </jre>
  <versionInfo>
    <fileVersion>$VERSION.0.0</fileVersion>
    <txtFileVersion>$VERSION</txtFileVersion>
    <fileDescription>M.I.P.S.</fileDescription>
    <copyright>Lords of Midnight</copyright>
    <productVersion>$VERSION.0.0</productVersion>
    <txtProductVersion>$VERSION</txtProductVersion>
    <productName>M.I.P.S.</productName>
    <internalName>MIPS</internalName>
    <originalFilename>MIPS.exe</originalFilename>
  </versionInfo>
</launch4jConfig>
XML
"$JAVA_HOME/bin/java" -jar "$CACHE/launch4j/launch4j.jar" "$WORK/launch4j.xml"
(cd "$WORK/windows" && zip -qr -9 "$DIST/MIPS-Windows.zip" MIPS)

# ---------- macOS ----------
# Zig cross-compiles the small native launcher (packaging/mac/launcher.c) for each Mac architecture.
fetch zig.tar.xz "https://ziglang.org/download/0.13.0/zig-linux-x86_64-0.13.0.tar.xz"
[ -d "$CACHE/zig-linux-x86_64-0.13.0" ] || tar -xJf "$CACHE/zig.tar.xz" -C "$CACHE"
ZIG="$CACHE/zig-linux-x86_64-0.13.0/zig"
# rcodesign ad-hoc signs the whole bundle; without it, Safari downloads show "MIPS is damaged".
RCS_VER=0.29.0
fetch rcodesign.tgz "https://github.com/indygreg/apple-platform-rs/releases/download/apple-codesign/$RCS_VER/apple-codesign-$RCS_VER-x86_64-unknown-linux-musl.tar.gz"
[ -d "$CACHE/apple-codesign-$RCS_VER-x86_64-unknown-linux-musl" ] || tar -xzf "$CACHE/rcodesign.tgz" -C "$CACHE"
RCODESIGN="$CACHE/apple-codesign-$RCS_VER-x86_64-unknown-linux-musl/rcodesign"
python3 - "$RES/icon.png" "$WORK/MIPS.icns" <<'PY'
import sys
from PIL import Image
im = Image.open(sys.argv[1]).convert("RGBA")
side = max(im.size)
sq = Image.new("RGBA", (side, side), (0, 0, 0, 0))
sq.paste(im, ((side - im.width) // 2, (side - im.height) // 2))
sq.resize((512, 512), Image.NEAREST).save(sys.argv[2])
PY
for arch in aarch64:AppleSilicon x64:Intel; do
  zarch="${arch%%:*}"; label="${arch##*:}"
  fetch "$ZULU-macosx_$zarch.tar.gz" "https://cdn.azul.com/zulu/bin/$ZULU-macosx_$zarch.tar.gz"
  M="$WORK/mac-$label"
  APP="$M/MIPS.app/Contents"
  mkdir -p "$APP/MacOS" "$APP/Resources/game/src/main"
  tar -xzf "$CACHE/$ZULU-macosx_$zarch.tar.gz" -C "$M"
  mv "$M/$ZULU-macosx_$zarch" "$APP/Resources/jre"
  chmod -R u+w "$APP/Resources/jre"
  cp -r "$RES" "$APP/Resources/game/src/main/resources"
  cp "$JAR" "$APP/Resources/MIPS.jar"
  cp "$WORK/MIPS.icns" "$APP/Resources/MIPS.icns"
  cat > "$APP/Info.plist" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
  <key>CFBundleName</key><string>MIPS</string>
  <key>CFBundleDisplayName</key><string>M.I.P.S.</string>
  <key>CFBundleIdentifier</key><string>com.lordsofmidnight.mips</string>
  <key>CFBundleVersion</key><string>$VERSION</string>
  <key>CFBundleShortVersionString</key><string>$VERSION</string>
  <key>CFBundlePackageType</key><string>APPL</string>
  <key>CFBundleExecutable</key><string>MIPS</string>
  <key>CFBundleIconFile</key><string>MIPS.icns</string>
  <key>NSHighResolutionCapable</key><true/>
</dict>
</plist>
PLIST
  "$ZIG" cc -O2 -Wl,-headerpad_max_install_names -target "$( [ "$zarch" = x64 ] && echo x86_64 || echo aarch64 )-macos" -o "$APP/MacOS/MIPS" "$ROOT/packaging/mac/launcher.c"
  cat > "$APP/Resources/launch.sh" <<'SH'
#!/bin/bash
# The game reads and writes files under ./src/main/resources, so run it from a
# writable copy in Application Support (the .app itself may be read-only).
CONTENTS="$(cd "$(dirname "$0")/.." && pwd)"
DATA="$HOME/Library/Application Support/MIPS"
STAMP="$(stat -f %m "$CONTENTS/Resources/MIPS.jar" 2>/dev/null || echo 0)"
if [ "$(cat "$DATA/.version" 2>/dev/null)" != "$STAMP" ]; then
  mkdir -p "$DATA"
  [ -f "$DATA/src/main/resources/settings.cfg" ] && cp "$DATA/src/main/resources/settings.cfg" "$DATA/settings.bak"
  rm -rf "$DATA/src"
  cp -R "$CONTENTS/Resources/game/src" "$DATA/src"
  [ -f "$DATA/settings.bak" ] && mv "$DATA/settings.bak" "$DATA/src/main/resources/settings.cfg"
  echo "$STAMP" > "$DATA/.version"
fi
cd "$DATA"
exec "$CONTENTS/Resources/jre/Contents/Home/bin/java" \
  -Djava.net.preferIPv4Stack=true \
  -Xdock:name="M.I.P.S." -Xdock:icon="$CONTENTS/Resources/MIPS.icns" \
  -cp "$CONTENTS/Resources/MIPS.jar:$DATA/src/main/resources/" com.lordsofmidnight.main.Client
SH
  chmod +x "$APP/MacOS/MIPS" "$APP/Resources/launch.sh"
  "$RCODESIGN" sign "$M/MIPS.app" > "$WORK/rcodesign-$label.log" 2>&1 || { tail -5 "$WORK/rcodesign-$label.log"; exit 1; }
  (cd "$M" && zip -qry -9 "$DIST/MIPS-Mac-$label.zip" MIPS.app)
done

# ---------- Linux ----------
fetch "$ZULU-linux_x64.tar.gz" "https://cdn.azul.com/zulu/bin/$ZULU-linux_x64.tar.gz"
L="$WORK/linux/MIPS"
mkdir -p "$L/src/main"
tar -xzf "$CACHE/$ZULU-linux_x64.tar.gz" -C "$WORK/linux"
mv "$WORK/linux/$ZULU-linux_x64" "$L/jre"
cp -r "$RES" "$L/src/main/resources"
cp "$JAR" "$L/MIPS.jar"
cat > "$L/MIPS.sh" <<'SH'
#!/bin/bash
cd "$(dirname "$0")"
exec ./jre/bin/java -Djava.net.preferIPv4Stack=true -jar MIPS.jar
SH
chmod +x "$L/MIPS.sh"
(cd "$WORK/linux" && tar -czf "$DIST/MIPS-Linux.tar.gz" MIPS)

ls -lh "$DIST"
