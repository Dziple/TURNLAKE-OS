#!/usr/bin/env bash
set -euo pipefail

REPO_DIR="$(dirname "$(readlink -f "$0")")"
KS_FILE="$REPO_DIR/kickstart/turnlakeos.ks"
STAGE_DIR="/var/tmp/turnlake-repo-stage"
OUT_PARENT=""
OUT_DIR=""
LMC_TMP_DIR=""
RPM_OUT_DIR="$STAGE_DIR/local-rpms"
RELEASE_DIR="$(dirname "$REPO_DIR")/releases"
ISO_NAME="TurnLakeOS-10.3-NightAction-x86_64.iso"
BUILD_OK=0

cleanup() {
    [ -z "$STAGE_DIR" ] || rm -rf "$STAGE_DIR"
    [ -z "$LMC_TMP_DIR" ] || rm -rf "$LMC_TMP_DIR"
    if [ "$BUILD_OK" -eq 1 ] && [ -n "$OUT_PARENT" ]; then
        rm -rf "$OUT_PARENT"
    fi
}

if [ "$EUID" -ne 0 ]; then
    echo "Please run with sudo: sudo ./build-iso.sh"
    exit 1
fi

for REQUIRED_TOOL in ksvalidator livemedia-creator rpmbuild; do
    if ! command -v "$REQUIRED_TOOL" >/dev/null 2>&1; then
        echo "FATAL: Required build tool is missing: $REQUIRED_TOOL"
        exit 1
    fi
done

if ! python3 -c 'from PIL import Image' >/dev/null 2>&1; then
    echo "FATAL: Python Pillow is required to build the TurnLakeOS logo RPM."
    exit 1
fi

for REQUIRED_ASSET in \
    "$REPO_DIR/assets/wallpapers/hero.jpg" \
    "$REPO_DIR/assets/wallpapers/recon.jpg" \
    "$REPO_DIR/assets/wallpapers/monolith.jpg" \
    "$REPO_DIR/assets/icons/turnlakeos-logo.svg" \
    "$REPO_DIR/assets/wallpapers/turnlakeos-logo.png"; do
    if [ ! -s "$REQUIRED_ASSET" ]; then
        echo "FATAL: Required asset missing or empty: $REQUIRED_ASSET"
        exit 1
    fi
done

echo "==> Validating Kickstart blueprint: $KS_FILE"
ksvalidator "$KS_FILE"

if [ -e "$STAGE_DIR" ]; then
    echo "FATAL: Refusing to overwrite existing staging directory: $STAGE_DIR"
    exit 1
fi

echo "==> Staging local repository assets to $STAGE_DIR"
OUT_PARENT="$(mktemp -d /var/tmp/turnlake-iso-output.XXXXXX)"
OUT_DIR="$OUT_PARENT/result"
LMC_TMP_DIR="$(mktemp -d /var/tmp/turnlake-lmc-work.XXXXXX)"
trap cleanup EXIT
mkdir -p "$STAGE_DIR" "$RELEASE_DIR"
cp -a "$REPO_DIR"/. "$STAGE_DIR/"

echo "==> Building TurnLakeOS release, logo, font, and branding RPMs..."
"$STAGE_DIR/scripts/build-rpms.sh" "$RPM_OUT_DIR"

echo "==> Building TurnLakeOS 10.3 (Night Action) Official ISO..."
if [ -e "$OUT_DIR" ]; then
    echo "FATAL: Refusing to pass an existing result directory to livemedia-creator: $OUT_DIR"
    exit 1
fi

livemedia-creator \
  --ks "$KS_FILE" \
  --no-virt \
  --make-iso \
  --rootfs-type squashfs \
  --tmp "$LMC_TMP_DIR" \
  --logfile "$OUT_PARENT/livemedia.log" \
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
BUILD_OK=1
