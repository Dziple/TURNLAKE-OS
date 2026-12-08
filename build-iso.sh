#!/usr/bin/env bash
set -euo pipefail

REPO_DIR="$(dirname "$(readlink -f "$0")")"
KS_FILE="$REPO_DIR/kickstart/turnlakeos.ks"
STAGE_DIR="/var/tmp/turnlake-repo-stage"
OUT_DIR="/var/tmp/turnlake-iso/official-out"
RELEASE_DIR="$(dirname "$REPO_DIR")/releases"
ISO_NAME="TurnLakeOS-10.3-NightAction-x86_64.iso"

if [ "$EUID" -ne 0 ]; then
    echo "Please run with sudo: sudo ./build-iso.sh"
    exit 1
fi

for REQUIRED_ASSET in \
    "$REPO_DIR/assets/wallpapers/hero.jpg" \
    "$REPO_DIR/assets/wallpapers/recon.jpg" \
    "$REPO_DIR/assets/wallpapers/monolith.jpg" \
    "$REPO_DIR/assets/icons/turnlakeos-logo.svg"; do
    if [ ! -s "$REQUIRED_ASSET" ]; then
        echo "FATAL: Required asset missing or empty: $REQUIRED_ASSET"
        exit 1
    fi
done

if [ ! -s "$REPO_DIR/assets/icons/turnlakeos-logo.png" ] && [ ! -s "$REPO_DIR/assets/wallpapers/turnlakeos-logo.png" ]; then
    echo "FATAL: Missing turnlakeos-logo.png in assets/icons/ or assets/wallpapers/"
    exit 1
fi

echo "==> Validating Kickstart blueprint: $KS_FILE"
ksvalidator "$KS_FILE"

echo "==> Staging local repository assets to $STAGE_DIR"
rm -rf "$STAGE_DIR" "$OUT_DIR" /var/tmp/lmc-work-*
mkdir -p "$STAGE_DIR" "$RELEASE_DIR"
cp -a "$REPO_DIR"/. "$STAGE_DIR/"
trap 'rm -rf "$STAGE_DIR"' EXIT

echo "==> Building TurnLakeOS 10.3 (Night Action) Official ISO..."
livemedia-creator \
  --ks "$KS_FILE" \
  --no-virt \
  --make-iso \
  --compression zstd \
  --project "TurnLakeOS" \
  --volid "TurnLakeOS-10-3-x86_64" \
  --iso-name "$ISO_NAME" \
  --releasever "10" \
  --resultdir "$OUT_DIR"

BUILT_ISO=$(find "$OUT_DIR" -name "*.iso" | head -n 1)
if [ -z "$BUILT_ISO" ]; then
    echo "ERROR: No ISO file produced in $OUT_DIR"
    exit 1
fi

mv -f "$BUILT_ISO" "$RELEASE_DIR/$ISO_NAME"
if [ -n "${SUDO_USER:-}" ]; then
    chown "$SUDO_USER:$SUDO_USER" "$RELEASE_DIR/$ISO_NAME"
fi

cd "$RELEASE_DIR"
sha256sum "$ISO_NAME" > "$ISO_NAME.sha256"
if [ -n "${SUDO_USER:-}" ]; then
    chown "$SUDO_USER:$SUDO_USER" "$ISO_NAME.sha256"
fi

echo "==> Build complete!"
ls -lh "$RELEASE_DIR/$ISO_NAME" "$RELEASE_DIR/$ISO_NAME.sha256"
