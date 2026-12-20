#!/bin/bash
# Double-click to install (first run only) and start M.I.P.S. on macOS.
set -e
cd "$(dirname "$0")"

JDK_DIR=".jdk"
VERSION="zulu8.98.0.201-ca-fx-jdk8.0.514"
case "$(uname -m)" in
  arm64) ARCH="macosx_aarch64" ;;
  *)     ARCH="macosx_x64" ;;
esac

if [ ! -d "$JDK_DIR/$VERSION-$ARCH" ]; then
  echo "Downloading Java 8 with JavaFX (one-time, ~100MB)..."
  mkdir -p "$JDK_DIR"
  curl -fL --progress-bar -o "$JDK_DIR/jdk.tar.gz" "https://cdn.azul.com/zulu/bin/$VERSION-$ARCH.tar.gz"
  tar -xzf "$JDK_DIR/jdk.tar.gz" -C "$JDK_DIR"
  rm "$JDK_DIR/jdk.tar.gz"
fi

JAVA_HOME="$(dirname "$(dirname "$(find "$PWD/$JDK_DIR/$VERSION-$ARCH" -path '*/bin/java' -not -path '*/jre/*' -type f | head -n 1)")")"
export JAVA_HOME
unset JDK_JAVA_OPTIONS JAVA_TOOL_OPTIONS

chmod +x gradlew
echo "Starting M.I.P.S. (first run also downloads Gradle and libraries)..."
./gradlew run
