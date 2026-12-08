#!/usr/bin/env bash
set -euo pipefail

REPO_DIR="$(dirname "$(dirname "$(readlink -f "$0")")")"
OUT_DIR="${1:-$REPO_DIR/build/rpms}"
TOPDIR="$(mktemp -d /tmp/turnlake-rpmbuild.XXXXXX)"
trap 'rm -rf "$TOPDIR"' EXIT

mkdir -p "$TOPDIR"/{BUILD,BUILDROOT,RPMS,SOURCES,SPECS,SRPMS,TMP} "$OUT_DIR"

# Stage sources for turnlakeos-release (keep system and user presets distinct)
cp -f "$REPO_DIR/MANIFESTO.md" "$TOPDIR/SOURCES/"
cp -f "$REPO_DIR/packaging/rocky-base/macros.dist" "$TOPDIR/SOURCES/"
cp -f "$REPO_DIR/packaging/rocky-base/50-redhat.conf" "$TOPDIR/SOURCES/"
cp -f "$REPO_DIR/packaging/rocky-base/system-preset/85-display-manager.preset" "$TOPDIR/SOURCES/"
cp -f "$REPO_DIR/packaging/rocky-base/system-preset/90-default.preset" "$TOPDIR/SOURCES/"
cp -f "$REPO_DIR/packaging/rocky-base/system-preset/99-default-disable.preset" "$TOPDIR/SOURCES/"
cp -f "$REPO_DIR/packaging/rocky-base/user-preset/90-default-user.preset" "$TOPDIR/SOURCES/"
cp -f "$REPO_DIR/packaging/rocky-base/user-preset/99-default-disable.preset" "$TOPDIR/SOURCES/99-default-user-disable.preset"

# Stage high-res PNG master logo for turnlakeos-logos
if [ -s "$REPO_DIR/assets/wallpapers/turnlakeos-logo.png" ]; then
    cp -f "$REPO_DIR/assets/wallpapers/turnlakeos-logo.png" "$TOPDIR/SOURCES/turnlakeos-logo-master.png"
else
    cp -f "$REPO_DIR/assets/icons/turnlakeos-logo.png" "$TOPDIR/SOURCES/turnlakeos-logo-master.png"
fi
    cp -f "$REPO_DIR/assets/icons/turnlakeos-logo.svg" "$TOPDIR/SOURCES/turnlakeos-logo.svg"

# Stage vendored OFL fonts for turnlakeos-fonts
cp -f "$REPO_DIR/assets/fonts/SpaceGrotesk.ttf" \
      "$REPO_DIR/assets/fonts/ShareTechMono-Regular.ttf" \
      "$REPO_DIR/assets/fonts/ShareTech-Regular.ttf" \
      "$REPO_DIR/assets/fonts/OFL.txt" "$TOPDIR/SOURCES/"

# Stage assets & configs for turnlakeos-branding
cp -f "$REPO_DIR/assets/wallpapers/hero.jpg" \
      "$REPO_DIR/assets/wallpapers/recon.jpg" \
      "$REPO_DIR/assets/wallpapers/monolith.jpg" \
      "$REPO_DIR/configs/kde/TurnLakeTactical.colors" \
      "$REPO_DIR/configs/kde/kdeglobals" \
      "$REPO_DIR/configs/kde/plasmarc" \
      "$REPO_DIR/configs/kde/breezerc" \
      "$REPO_DIR/configs/kde/kwinrc" \
      "$REPO_DIR/configs/kde/mimeapps.list" \
      "$REPO_DIR/scripts/turnlake-banner.sh" \
      "$REPO_DIR/scripts/turnlake-gpu-detect" \
      "$REPO_DIR/scripts/turnlake-kernel" \
      "$REPO_DIR/scripts/turnlake-kernel-gui" \
      "$REPO_DIR/scripts/turnlake-plasma-init" \
      "$REPO_DIR/configs/systemd/turnlake-gpu-detect.service" \
      "$REPO_DIR/configs/polkit/org.turnlakeos.kernel.policy" \
      "$REPO_DIR/configs/desktop/turnlake-kernel.desktop" \
      "$REPO_DIR/configs/desktop/turnlake-plasma-init.desktop" \
      "$TOPDIR/SOURCES/"

for spec in \
    "$REPO_DIR/packaging/turnlakeos-release.spec" \
    "$REPO_DIR/packaging/turnlakeos-logos.spec" \
    "$REPO_DIR/packaging/turnlakeos-fonts.spec" \
    "$REPO_DIR/packaging/turnlakeos-branding.spec"; do
    rpmbuild --define "_topdir $TOPDIR" --define "_tmppath $TOPDIR/TMP" --define "source_date_epoch_from_changelog 0" --define "dist .tl10" -bb "$spec"
done

find "$TOPDIR/RPMS" -name "*.rpm" -exec cp -f {} "$OUT_DIR/" \;
echo "==> Built TurnLakeOS RPMs in $OUT_DIR:"
ls -lh "$OUT_DIR"/*.rpm
