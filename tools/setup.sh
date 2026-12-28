#!/bin/sh
# Installs what the build needs on Ubuntu/Debian x86-64: Blood, libarchive and PDFium.
# Run as root from the repository root.
set -eu

BLOOD_VERSION=0.0.25
PDFIUM_BUILD=8230
PDFIUM_SHA256=c6574db9540041abed514ec5ab51a764a281b9c36bee764b81397ac39ead63a8

root=$(cd "$(dirname "$0")/.." && pwd)
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

apt-get update -q
apt-get install -y -q clang curl ca-certificates libarchive-dev

if ! "$HOME/.blood/bin/blood" --version 2>/dev/null | grep -q "^blood $BLOOD_VERSION "; then
    curl -fsSL "https://raw.githubusercontent.com/anomalyco/blood/v$BLOOD_VERSION/tools/install/install.sh" -o "$tmp/blood.sh"
    sh "$tmp/blood.sh" --version "$BLOOD_VERSION"
fi

curl -fsSL "https://github.com/bblanchon/pdfium-binaries/releases/download/chromium%2F$PDFIUM_BUILD/pdfium-linux-x64.tgz" -o "$tmp/pdfium.tgz"
echo "$PDFIUM_SHA256  $tmp/pdfium.tgz" | sha256sum -c -
mkdir "$tmp/pdfium"
tar -xzf "$tmp/pdfium.tgz" -C "$tmp/pdfium"
mkdir -p "$root/native/vendor"
rm -rf "$root/native/vendor/include"
cp -r "$tmp/pdfium/include" "$root/native/vendor/include"
install -m 0644 "$tmp/pdfium/lib/libpdfium.so" /usr/local/lib/libpdfium.so
ldconfig
