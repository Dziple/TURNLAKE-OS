#!/bin/bash
set -e

KS_FILE="$(dirname "$(readlink -f "$0")")/kickstart/turnlakeos.ks"
OUT_DIR="/var/tmp/turnlake-iso"

echo "Validating Kickstart blueprint: $KS_FILE"
ksvalidator "$KS_FILE"

echo "Cleaning previous build directory: $OUT_DIR"
sudo rm -rf "$OUT_DIR"

echo "Building TurnLakeOS 10.3 ISO..."
sudo livemedia-creator --make-iso --no-virt \
  --resultdir="$OUT_DIR" \
  --project="TurnLakeOS" \
  --releasever="10.3" \
  --volid="TurnLakeOS-10.3-x86_64" \
  --ks="$KS_FILE"

echo "Build complete. ISO located in $OUT_DIR/images/"
