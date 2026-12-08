#!/usr/bin/env bash
set -euo pipefail

REPO_RAW="https://raw.githubusercontent.com/Dziple/TURNLAKE-OS/main"

# Enable EPEL 10, Cisco OpenH264, and RPM Fusion Free/Nonfree on the installed system
dnf config-manager --set-enabled crb || true
dnf install -y epel-release || true
dnf install -y --nogpgcheck \
  https://mirrors.rpmfusion.org/free/el/rpmfusion-free-release-10.noarch.rpm \
  https://mirrors.rpmfusion.org/nonfree/el/rpmfusion-nonfree-release-10.noarch.rpm || true

cat << 'OPENH264' > /etc/yum.repos.d/cisco-openh264.repo
[cisco-openh264]
name=Cisco OpenH264 Repository for EL10
baseurl=https://codecs.fedoraproject.org/openh264/epel/10/$basearch/
enabled=1
gpgcheck=0
OPENH264

dnf install -y gstreamer1-plugin-openh264 gstreamer1-plugins-ugly gstreamer1-plugins-bad-freeworld ffmpeg || true

# Install Brave Browser
rpm --import https://brave-browser-rpm-release.s3.brave.com/brave-core.asc
cat << 'REPO' > /etc/yum.repos.d/brave-browser.repo
[brave-browser]
name=Brave Browser
baseurl=https://brave-browser-rpm-release.s3.brave.com/$basearch
enabled=1
gpgcheck=1
gpgkey=https://brave-browser-rpm-release.s3.brave.com/brave-core.asc
REPO
dnf install -y brave-browser

# Install ONLYOFFICE Desktop Editors
dnf install -y https://download.onlyoffice.com/install/desktop/editors/linux/onlyoffice-desktopeditors.x86_64.rpm

# Install Sejda PDF Desktop
dnf install -y https://downloads.sejda-cdn.com/sejda-desktop_7.8.4_amd64.rpm || true

# Apply system-wide MIME associations
mkdir -p /etc/xdg
curl -fsSL "$REPO_RAW/configs/kde/mimeapps.list" -o /etc/xdg/mimeapps.list
