#!/usr/bin/env bash
# Package the Blood ui.android NativeActivity app into a signed arm64-v8a APK.
#
# The Blood cdylib (`tdrive_android.android_main`) compiles the ui.android C23
# host sources through its package manifest, so the resulting libtdrive.so is
# self-contained. Requires the Android SDK (build-tools + platform), a JDK and
# zip; the NDK is needed when the cdylib has to be built here.
set -euo pipefail

HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT="$(cd "$HERE/.." && pwd)"
LIB="${1:-}"
OUT="${2:-${ROOT}/android/build/arm64-v8a/tdrive-android-arm64.apk}"

find_sdk() {
  for cand in "${ANDROID_HOME:-}" "${ANDROID_SDK_ROOT:-}" /usr/local/lib/android/sdk "$HOME/Android/Sdk"; do
    if [ -n "$cand" ] && [ -d "$cand" ]; then
      echo "$cand"
      return 0
    fi
  done
  return 1
}
SDK="$(find_sdk || true)"
if [ -z "$SDK" ]; then
  echo "Android SDK not found (set ANDROID_HOME)" >&2
  exit 1
fi

BT="${ANDROID_BUILD_TOOLS:-}"
if [ -z "$BT" ]; then
  for d in "$SDK"/build-tools/*; do
    [ -d "$d" ] && BT="$d"
  done
fi
if [ -z "$BT" ] || [ ! -x "$BT/aapt2" ]; then
  echo "aapt2 not found (set ANDROID_BUILD_TOOLS to a build-tools directory)" >&2
  exit 1
fi

PLATFORM_JAR="${ANDROID_PLATFORM_JAR:-}"
if [ -z "$PLATFORM_JAR" ]; then
  for j in "$SDK"/platforms/android-*/android.jar; do
    [ -f "$j" ] && PLATFORM_JAR="$j"
  done
fi
if [ -z "$PLATFORM_JAR" ] || [ ! -f "$PLATFORM_JAR" ]; then
  echo "android.jar not found (set ANDROID_PLATFORM_JAR)" >&2
  exit 1
fi

command -v keytool >/dev/null 2>&1 || { echo "keytool not found (set JAVA_HOME)" >&2; exit 1; }

KEYSTORE="${ANDROID_DEBUG_KEYSTORE:-${HOME}/.android/debug.keystore}"
KEY_ALIAS="${ANDROID_KEY_ALIAS:-androiddebugkey}"
KEYSTORE_PASS="${ANDROID_KEYSTORE_PASSWORD:-android}"
KEY_PASS="${ANDROID_KEY_PASSWORD:-android}"
if [ -n "${ANDROID_KEYSTORE_FILE:-}" ]; then
  KEYSTORE="$ANDROID_KEYSTORE_FILE"
elif [ ! -f "$KEYSTORE" ]; then
  mkdir -p "$(dirname "$KEYSTORE")"
  keytool -genkeypair -keystore "$KEYSTORE" -storepass "$KEYSTORE_PASS" -keypass "$KEY_PASS" \
    -alias "$KEY_ALIAS" -keyalg RSA -keysize 2048 -validity 10000 \
    -dname "CN=Android Debug,O=Android,C=US" >/dev/null 2>&1
fi

WORK="$(mktemp -d)"
trap 'rm -rf "$WORK"' EXIT

if [ -z "$LIB" ] || [ ! -f "$LIB" ]; then
  LIB="$WORK/libtdrive.so"
  echo "building libtdrive.so for android-arm64 ..." >&2
  ( cd "$ROOT" && blood build tdrive_android.android_main --emit cdylib --target android-arm64 -o "$LIB" )
fi

mkdir -p "$WORK/stage/lib/arm64-v8a"
cp "$LIB" "$WORK/stage/lib/arm64-v8a/libtdrive.so"

"$BT/aapt2" link \
  -o "$WORK/unsigned.apk" \
  -I "$PLATFORM_JAR" \
  --manifest "$HERE/AndroidManifest.xml" \
  --min-sdk-version 28 \
  --target-sdk-version 34 \
  --version-code 1 \
  --version-name 0.1.0

( cd "$WORK/stage" && zip -q -0 -r "$WORK/unsigned.apk" lib )

"$BT/zipalign" -f -p 4 "$WORK/unsigned.apk" "$WORK/aligned.apk"

mkdir -p "$(dirname "$OUT")"
"$BT/apksigner" sign \
  --ks "$KEYSTORE" \
  --ks-key-alias "$KEY_ALIAS" \
  --ks-pass "pass:$KEYSTORE_PASS" \
  --key-pass "pass:$KEY_PASS" \
  --out "$OUT" \
  "$WORK/aligned.apk"

"$BT/apksigner" verify --print-certs "$OUT" >/dev/null
echo "built $OUT"
