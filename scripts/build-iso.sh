#!/usr/bin/env bash
set -Eeuo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"
mkdir -p build logs
export LB_BOOTSTRAP_CONFIG=""

# Use a clean build directory so stale binary artifacts cannot leak into releases.
rm -rf config
mkdir -p config/package-lists config/archives config/hooks/normal config/includes.chroot/usr/share/color-schemes config/includes.chroot/etc/skel/.config
cp -a distro/config/. config/\nfind config/hooks -type f -name "*.hook.chroot" -exec chmod 0755 {} +

lb clean --purge || true
lb config \
  --mode debian \
  --distribution trixie \
  --architectures amd64 \
  --archive-areas "main contrib non-free non-free-firmware" \
  --binary-images iso-hybrid \
  --debian-installer none \
  --bootappend-live "boot=live components username=pslive hostname=ps-geo" \
  --apt-recommends false \
  --iso-application "Ps-◇ Live" \
  --iso-volume "PS_GEO_LIVE" \
  --iso-publisher "Ps-◇ Project" \
  --iso-preparer "live-build"

lb build 2>&1 | tee "logs/live-build.log"
ISO="$(find . -maxdepth 1 -type f -name '*.iso' -print -quit)"
if [[ -z "$ISO" ]]; then
  echo "ERROR: live-build completed without producing an ISO" >&2
  exit 1
fi
cp "$ISO" build/ps-geo-amd64.iso
sha256sum build/ps-geo-amd64.iso > build/SHA256SUMS
printf 'Built: %s\n' "$ROOT/build/ps-geo-amd64.iso"
