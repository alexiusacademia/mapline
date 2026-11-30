#!/bin/bash
# Makes Mapline for Linux on this Mac, with Tessel's --linux --bundle: for
# x86-64 and ARM64 each an AppImage (runs on nearly every desktop Linux,
# glibc 2.28+; the updater swaps it for a newer one) and a .deb (Debian,
# Ubuntu, Mint: installs into /usr/bin and the menus). Into build/dist:
#
#   Mapline-<version>-x86_64.AppImage   mapline_<version>_amd64.deb
#   Mapline-<version>-aarch64.AppImage  mapline_<version>_arm64.deb
#
# Nothing is signed (Linux has no common signing for these); the feed's
# SHA-256 is what the updater checks.
#
# Author: Alexius Academia
# Date: 2026-11-30
set -euo pipefail
cd "$(dirname "$0")/.."
tessel="${TESSEL:-$HOME/.tessel/versions/v0.25.0/tessel}"

version="$(sed -n 's/^version = "\(.*\)"/\1/p' tessel.toml | head -1)"
out="build/dist"
echo "==> Mapline $version for Linux"
rm -rf build/linux
mkdir -p build/linux "$out"
for kind in x86_64 aarch64; do
    flag=$([ "$kind" = x86_64 ] && echo --linux || echo --linux-arm)
    deb=$([ "$kind" = x86_64 ] && echo amd64 || echo arm64)
    "$tessel" build . $flag --bundle -o "build/linux/$kind/mapline" | tail -2
    mv "build/linux/$kind/Mapline-$kind.AppImage" "$out/Mapline-$version-$kind.AppImage"
    mv "build/linux/$kind/mapline_${version}_$deb.deb" "$out/mapline_${version}_$deb.deb"
    file "$out/Mapline-$version-$kind.AppImage" | grep -q "ELF 64-bit" || { echo "error: not a Linux program" >&2; exit 1; }
done
ls -la "$out"/Mapline-$version-*.AppImage "$out"/mapline_${version}_*.deb
