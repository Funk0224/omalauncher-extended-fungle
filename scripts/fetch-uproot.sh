#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
OUT="${OUT:-$ROOT/app/src/main/jniLibs/arm64-v8a}"
WORK="$(mktemp -d)"
trap 'rm -rf "$WORK"' EXIT

UPROOT=0.3.3
SHA256=5c048426ddabf4972d80e3b05121339c7ef7f4a9380d50c80fddf118b1db8225
NDK_VERSION=$(sed -n 's/^NDK_VERSION=//p' "$ROOT/scripts/fetch-proot.sh")

SDK="${ANDROID_HOME:-$(sed -n 's/^sdk\.dir=//p' "$ROOT/local.properties" 2>/dev/null)}"
NDK="$SDK/ndk/$NDK_VERSION"
[ -d "$NDK" ] || { echo "no NDK at $NDK; install ndk;$NDK_VERSION with sdkmanager" >&2; exit 1; }
TC="$(echo "$NDK"/toolchains/llvm/prebuilt/*/bin)"

curl -fsSL "https://github.com/wahyuzero/uproot/archive/refs/tags/v$UPROOT.tar.gz" -o "$WORK/uproot.tar.gz"
echo "$SHA256  $WORK/uproot.tar.gz" | shasum -a 256 -c --status || { echo "uproot: SHA256 mismatch" >&2; exit 1; }
tar xzf "$WORK/uproot.tar.gz" -C "$WORK"

mkdir -p "$OUT"
make -C "$WORK/uproot-$UPROOT/src" ARCH=aarch64 HOST_ARCH=x86_64 CC="$TC/clang" TARGET="$OUT/libuproot.so"
"$TC/llvm-strip" "$OUT/libuproot.so"
chmod 755 "$OUT/libuproot.so"
shasum -a 256 "$ROOT/scripts/fetch-uproot.sh" | cut -d' ' -f1 >"$OUT/.source-uproot"
