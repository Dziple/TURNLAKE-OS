# ==============================================================================
# TURNLAKE · OS // AUTOMATED KICKSTART BUILD BLUEPRINT (ROCKY LINUX 10.3)
# DOCUMENT ID: TL-OS-882-INIT
# REPOSITORY: https://github.com/Dziple/TURNLAKE-OS.git
# ==============================================================================

lang en_US.UTF-8
keyboard us
timezone UTC --utc
rootpw --lock
user --name=operator --groups=wheel --plaintext --password=turnlake
selinux --enforcing
firewall --enabled --service=mdns
network --bootproto=dhcp --device=link --activate
zerombr
clearpart --all --initlabel
part / --fstype="ext4" --size=16384
bootloader --location=mbr --append="rhgb quiet nvidia-drm.modeset=1"
xconfig --startxonboot

# Core Rocky 10.3 & Third-Party Workstation Repositories
url --mirrorlist="https://mirrors.rockylinux.org/mirrorlist?arch=$basearch&repo=BaseOS-10"
repo --name="appstream" --mirrorlist="https://mirrors.rockylinux.org/mirrorlist?arch=$basearch&repo=AppStream-10"
repo --name="extras" --mirrorlist="https://mirrors.rockylinux.org/mirrorlist?arch=$basearch&repo=extras-10"
repo --name="crb" --mirrorlist="https://mirrors.rockylinux.org/mirrorlist?arch=$basearch&repo=CRB-10"
repo --name="epel" --mirrorlist="https://mirrors.fedoraproject.org/metalink?repo=epel-10&arch=$basearch"
repo --name="rpmfusion-free" --mirrorlist="https://mirrors.rpmfusion.org/mirrorlist?repo=free-el-10&arch=$basearch"
repo --name="rpmfusion-nonfree" --mirrorlist="https://mirrors.rpmfusion.org/mirrorlist?repo=nonfree-el-10&arch=$basearch"
repo --name="elrepo-kernel" --mirrorlist="http://mirrors.elrepo.org/mirrors-elrepo-kernel.el10"
repo --name="cisco-openh264" --baseurl="https://codecs.fedoraproject.org/openh264/epel/10/$basearch/"
repo --name="brave-browser" --baseurl="https://brave-browser-rpm-release.s3.brave.com/$basearch"

%packages --ignoremissing
@^kde-desktop-environment
dracut-live
@multimedia
@sound-and-video

# Hybrid UEFI & BIOS Live ISO Bootloaders (Required by Lorax x86.tmpl)
grub2-efi-x64
grub2-efi-x64-cdboot
shim-x64
syslinux
grub2-pc
grub2-pc-modules

# Kernels & Build Infrastructure
kernel
kernel-devel-matched
kernel-ml
kernel-ml-devel
akmods
dkms
pciutils
python3-dnf-plugin-versionlock

# GUI Toolkit & Plasma Scripting Dependencies (Required by TurnLake Kernel Manager & Init)
python3-pyqt6
kdialog
qt6-qttools
qt6-qtsvg

# Live ISO & Installer
livesys-scripts
calamares
calamares-libs

# Core Workstation Applications & Codecs
brave-browser
flatpak
zram-generator
zram-generator-defaults
fwupd
tuned-ppd
kvantum
vlc
ffmpeg
gstreamer1-plugins-bad-*
gstreamer1-plugins-good-*
gstreamer1-plugin-openh264
gstreamer1-libav
curl
git
@Development Tools
cups
sane-backends
sane-backends-drivers-scanners
ark
kwrite
samba
samba-client
dragon
okular
spectacle
qbittorrent

# Strip Enterprise Server Bloat & Upstream Brand Wallpapers
-rocky-release-sap
-rocky-backgrounds
-libvirt
-libvirt-daemon
-virt-manager
-virt-install
-libreoffice*
-firefox
-firefox-*
%end

# Stage local repository assets directly into target rootfs (no fragile GitHub curls)
%post --nochroot --erroronfail
set -euo pipefail
STAGE="/var/tmp/turnlake-repo-stage"
if [ ! -d "$STAGE" ]; then
    echo "ERROR: Repo staging directory $STAGE not found!"
    exit 1
fi
mkdir -p "$ANA_INSTALL_PATH/tmp/turnlake-repo"
cp -a "$STAGE"/. "$ANA_INSTALL_PATH/tmp/turnlake-repo/"
%end

%post --erroronfail
set -euo pipefail
REPO="/tmp/turnlake-repo"

# 1. Full OS Identity Rebrand & Architecture Manifesto
cat << 'OSREL' > /usr/lib/os-release
NAME="TurnLakeOS"
VERSION="10.3 (Night Action)"
ID="turnlakeos"
ID_LIKE="rhel centos fedora"
VERSION_ID="10.3"
PLATFORM_ID="platform:el10"
PRETTY_NAME="TurnLakeOS 10.3 (Night Action)"
ANSI_COLOR="0;36"
LOGO="turnlakeos-logo"
CPE_NAME="cpe:/o:turnlakeos:turnlakeos:10.3:GA"
HOME_URL="https://turnlakeos.org/"
DOCUMENTATION_URL="https://turnlakeos.org/"
SUPPORT_URL="https://turnlakeos.org/"
BUG_REPORT_URL="https://github.com/Dziple/TURNLAKE-OS/issues"
REDHAT_BUGZILLA_PRODUCT="TurnLakeOS"
REDHAT_BUGZILLA_PRODUCT_VERSION=10.3
REDHAT_SUPPORT_PRODUCT="TurnLakeOS"
REDHAT_SUPPORT_PRODUCT_VERSION=10.3
OSREL
ln -sf /usr/lib/os-release /etc/os-release

echo "TurnLakeOS release 10.3 (Night Action)" > /etc/system-release
echo "TurnLakeOS release 10.3 (Night Action)" > /etc/redhat-release
printf "TurnLakeOS 10.3 (Night Action) (\\l)\n\n" > /etc/issue
printf "TurnLakeOS 10.3 (Night Action)\n" > /etc/issue.net

mkdir -p /etc/xdg
cat << 'ABOUTKDE' > /etc/xdg/kcm-about-distrorc
[General]
LogoPath=/usr/share/icons/hicolor/scalable/apps/turnlakeos-logo.svg
Website=https://turnlakeos.org
Variant=Night Action
UseOSReleaseVersion=true
ABOUTKDE

if [ -f /etc/default/grub ]; then
    sed -i 's/^GRUB_DISTRIBUTOR=.*/GRUB_DISTRIBUTOR="TurnLakeOS"/' /etc/default/grub
else
    echo 'GRUB_DISTRIBUTOR="TurnLakeOS"' > /etc/default/grub
fi

sed -i 's/^installonly_limit=.*/installonly_limit=4/' /etc/dnf/dnf.conf
cp -f "$REPO/MANIFESTO.md" /etc/manifesto

# 2. Configure Persistent Repositories & Install Verified Workstation Suites
dnf config-manager --set-enabled crb || true
dnf config-manager --set-disabled "*sap*" "*highavailability*" "*resilientstorage*" "*nfv*" "*rt*" || true

cat << 'OPENH264' > /etc/yum.repos.d/cisco-openh264.repo
[cisco-openh264]
name=Cisco OpenH264 Repository for EL10
baseurl=https://codecs.fedoraproject.org/openh264/epel/10/$basearch/
enabled=1
gpgcheck=0
OPENH264

rpm --import https://brave-browser-rpm-release.s3.brave.com/brave-core.asc
cat << 'BRAVEREPO' > /etc/yum.repos.d/brave-browser.repo
[brave-browser]
name=Brave Browser
baseurl=https://brave-browser-rpm-release.s3.brave.com/$basearch
enabled=1
gpgcheck=1
gpgkey=https://brave-browser-rpm-release.s3.brave.com/brave-core.asc
BRAVEREPO

dnf install -y --nogpgcheck \
  https://download.onlyoffice.com/install/desktop/editors/linux/onlyoffice-desktopeditors.x86_64.rpm

# NOTE: Upstream Sejda 7.8.4 CDN URL returns 404. Install pdfarranger fallback or replace with valid RPM URL:
dnf install -y pdfarranger || true

# 3. Enable Flathub & Core Services
flatpak remote-add --if-not-exists flathub https://dl.flathub.org/repo/flathub.flatpakrepo || true
systemctl enable power-profiles-daemon

# 4. Install Space Grotesk & Share Tech Typography (Fail-fast with -f)
mkdir -p /usr/local/share/fonts/turnlakeos
curl -fsSL "https://raw.githubusercontent.com/google/fonts/main/ofl/spacegrotesk/SpaceGrotesk%5Bwght%5D.ttf" -o /usr/local/share/fonts/turnlakeos/SpaceGrotesk.ttf
curl -fsSL "https://raw.githubusercontent.com/google/fonts/main/ofl/sharetechmono/ShareTechMono-Regular.ttf" -o /usr/local/share/fonts/turnlakeos/ShareTechMono-Regular.ttf
curl -fsSL "https://raw.githubusercontent.com/google/fonts/main/ofl/sharetech/ShareTech-Regular.ttf" -o /usr/local/share/fonts/turnlakeos/ShareTech-Regular.ttf
chmod 644 /usr/local/share/fonts/turnlakeos/*.ttf
fc-cache -fv

# 5. Purge Upstream Wallpapers & Install TurnLakeOS KPackage Wallpapers + Multi-size Icons
rm -rf /usr/share/wallpapers/Rocky* /usr/share/wallpapers/rocky* /usr/share/backgrounds/rocky*
mkdir -p /usr/share/wallpapers/TurnLakeOS/contents/images \
         /usr/share/wallpapers/TurnLakeRecon/contents/images \
         /usr/share/wallpapers/TurnLakeMonolith/contents/images \
         /usr/share/icons/hicolor/scalable/apps \
         /usr/share/icons/hicolor/256x256/apps \
         /usr/share/icons/hicolor/128x128/apps \
         /usr/share/icons/hicolor/48x48/apps \
         /usr/share/color-schemes

cp -f "$REPO/assets/wallpapers/hero.jpg" /usr/share/wallpapers/TurnLakeOS/contents/images/3840x2160.jpg
cp -f "$REPO/assets/wallpapers/recon.jpg" /usr/share/wallpapers/TurnLakeRecon/contents/images/3840x2160.jpg
cp -f "$REPO/assets/wallpapers/monolith.jpg" /usr/share/wallpapers/TurnLakeMonolith/contents/images/3840x2160.jpg

cp -f "$REPO/assets/icons/turnlakeos-logo.svg" /usr/share/icons/hicolor/scalable/apps/turnlakeos-logo.svg
SRC_LOGO=""
if [ -f "$REPO/assets/icons/turnlakeos-logo.png" ]; then
    SRC_LOGO="$REPO/assets/icons/turnlakeos-logo.png"
elif [ -f "$REPO/assets/wallpapers/turnlakeos-logo.png" ]; then
    SRC_LOGO="$REPO/assets/wallpapers/turnlakeos-logo.png"
fi

python3 - "$SRC_LOGO" << 'PYICON'
import sys
from PyQt6.QtGui import QGuiApplication, QImage, QPainter
from PyQt6.QtSvg import QSvgRenderer
from PyQt6.QtCore import Qt, QSize

app = QGuiApplication([])
svg_path = "/usr/share/icons/hicolor/scalable/apps/turnlakeos-logo.svg"
src_png = sys.argv[1] if len(sys.argv) > 1 else ""

for size in (256, 128, 48):
    out = f"/usr/share/icons/hicolor/{size}x{size}/apps/turnlakeos-logo.png"
    if src_png:
        img = QImage(src_png)
        if not img.isNull():
            scaled = img.scaled(size, size, Qt.AspectRatioMode.KeepAspectRatio, Qt.TransformationMode.SmoothTransformation)
            scaled.save(out, "PNG")
            continue
    renderer = QSvgRenderer(svg_path)
    img = QImage(QSize(size, size), QImage.Format.Format_ARGB32_Premultiplied)
    img.fill(Qt.GlobalColor.transparent)
    painter = QPainter(img)
    renderer.render(painter)
    painter.end()
    img.save(out, "PNG")
PYICON

gtk-update-icon-cache -f -t /usr/share/icons/hicolor || true

cat << 'M1' > /usr/share/wallpapers/TurnLakeOS/metadata.json
{
  "KPackageStructure": "Wallpaper/Images",
  "KPlugin": {
    "Id": "TurnLakeOS",
    "Name": "TurnLake Tactical"
  }
}
M1
cat << 'M2' > /usr/share/wallpapers/TurnLakeRecon/metadata.json
{
  "KPackageStructure": "Wallpaper/Images",
  "KPlugin": {
    "Id": "TurnLakeRecon",
    "Name": "TurnLake LIDAR Recon"
  }
}
M2
cat << 'M3' > /usr/share/wallpapers/TurnLakeMonolith/metadata.json
{
  "KPackageStructure": "Wallpaper/Images",
  "KPlugin": {
    "Id": "TurnLakeMonolith",
    "Name": "TurnLake Night Monolith"
  }
}
M3

# 6. Pre-seed SDDM Login Screen & KDE Lock Screen with TurnLake Tactical Wallpaper
mkdir -p /etc/sddm.conf.d /usr/share/sddm/themes/breeze
cat << 'SDDMCONF' > /etc/sddm.conf.d/turnlakeos.conf
[Theme]
Current=breeze
SDDMCONF

cat << 'SDDMBG' > /usr/share/sddm/themes/breeze/theme.conf.user
[General]
background=/usr/share/wallpapers/TurnLakeOS/contents/images/3840x2160.jpg
type=image
SDDMBG

# 7. Install Theme, Skeleton Defaults, Konsole Profile, Scripts, Services & Calamares
mkdir -p /etc/skel/.config/autostart \
         /etc/skel/Desktop \
         /etc/skel/.local/share/konsole \
         /etc/calamares/modules \
         /etc/calamares/branding/turnlakeos \
         /usr/share/polkit-1/actions \
         /usr/share/applications \
         /usr/local/bin

cp -f "$REPO/configs/kde/TurnLakeTactical.colors" /usr/share/color-schemes/TurnLakeTactical.colors
cp -f "$REPO/configs/kde/kdeglobals" /etc/skel/.config/kdeglobals
cp -f "$REPO/configs/kde/mimeapps.list" /etc/xdg/mimeapps.list

cat << 'LOCKRC' > /etc/skel/.config/kscreenlockerrc
[Greeter][Wallpaper][org.kde.image][General]
Image=/usr/share/wallpapers/TurnLakeOS/contents/images/3840x2160.jpg
LOCKRC

cat << 'KPROFILE' > /etc/skel/.local/share/konsole/TurnLake.profile
[Appearance]
Font=Share Tech Mono,11,-1,5,400,0,0,0,0,0,0,0,0,0,0,1

[General]
Name=TurnLake Tactical
Parent=FALLBACK/
KPROFILE

cat << 'KONSOLERC' > /etc/skel/.config/konsolerc
[Desktop Entry]
DefaultProfile=TurnLake.profile
KONSOLERC

cp -f "$REPO/scripts/turnlake-banner.sh" /etc/profile.d/turnlake-banner.sh
chmod 644 /etc/profile.d/turnlake-banner.sh

cp -f "$REPO/scripts/turnlake-gpu-detect" /usr/local/bin/turnlake-gpu-detect
cp -f "$REPO/scripts/turnlake-kernel" /usr/local/bin/turnlake-kernel
cp -f "$REPO/scripts/turnlake-kernel-gui" /usr/local/bin/turnlake-kernel-gui
cp -f "$REPO/scripts/turnlake-plasma-init" /usr/local/bin/turnlake-plasma-init
chmod +x /usr/local/bin/turnlake-gpu-detect \
         /usr/local/bin/turnlake-kernel \
         /usr/local/bin/turnlake-kernel-gui \
         /usr/local/bin/turnlake-plasma-init

cp -f "$REPO/configs/systemd/turnlake-gpu-detect.service" /etc/systemd/system/turnlake-gpu-detect.service
systemctl enable turnlake-gpu-detect.service

cp -f "$REPO/configs/polkit/org.turnlakeos.kernel.policy" /usr/share/polkit-1/actions/org.turnlakeos.kernel.policy
cp -f "$REPO/configs/desktop/turnlake-kernel.desktop" /usr/share/applications/turnlake-kernel.desktop
cp -f "$REPO/configs/desktop/turnlake-plasma-init.desktop" /etc/skel/.config/autostart/turnlake-plasma-init.desktop

cp -f "$REPO/configs/calamares/settings.conf" /etc/calamares/settings.conf
cp -f "$REPO/configs/calamares/partition.conf" /etc/calamares/modules/partition.conf
cp -f "$REPO/configs/calamares/packagechooser.conf" /etc/calamares/modules/packagechooser.conf
cp -f "$REPO/configs/calamares/contextualprocess.conf" /etc/calamares/modules/contextualprocess.conf
cp -f "$REPO/configs/calamares/users.conf" /etc/calamares/modules/users.conf
cp -f "$REPO/configs/calamares/shellprocess-postinstall.conf" /etc/calamares/modules/shellprocess.conf
cp -f "$REPO/configs/calamares/branding/turnlakeos/branding.desc" /etc/calamares/branding/turnlakeos/branding.desc
cp -f /usr/share/icons/hicolor/256x256/apps/turnlakeos-logo.png /etc/calamares/branding/turnlakeos/logo.png

cat << 'DESK' > /etc/skel/Desktop/install-turnlakeos.desktop
[Desktop Entry]
Type=Application
Version=1.0
Name=Install TurnLakeOS
GenericName=System Installer
Comment=Install TurnLakeOS 10.3 (Night Action) to disk
Exec=pkexec calamares
Icon=turnlakeos-logo
Terminal=false
StartupNotify=true
Categories=System;
DESK
chmod +x /etc/skel/Desktop/install-turnlakeos.desktop

ML_KERNEL=$(ls /boot/vmlinuz-7.* 2>/dev/null | head -n 1 || true)
if [ -n "$ML_KERNEL" ]; then
    grubby --set-default="$ML_KERNEL"
fi

rm -rf /tmp/turnlake-repo

# 8. Automated Build Verification Gate
python3 -c "import PyQt6.QtWidgets" || { echo "FATAL: PyQt6 missing"; exit 1; }

for REQ_BIN in brave-browser onlyoffice-desktopeditors calamares /usr/local/bin/turnlake-kernel /usr/local/bin/turnlake-kernel-gui; do
    command -v "$REQ_BIN" >/dev/null 2>&1 || { echo "FATAL: Missing required binary $REQ_BIN"; exit 1; }
done

for REQ_FILE in \
    /etc/manifesto \
    /usr/local/share/fonts/turnlakeos/SpaceGrotesk.ttf \
    /usr/local/share/fonts/turnlakeos/ShareTechMono-Regular.ttf \
    /usr/share/icons/hicolor/scalable/apps/turnlakeos-logo.svg \
    /usr/share/icons/hicolor/256x256/apps/turnlakeos-logo.png \
    /usr/share/wallpapers/TurnLakeOS/contents/images/3840x2160.jpg \
    /usr/share/wallpapers/TurnLakeRecon/contents/images/3840x2160.jpg \
    /usr/share/wallpapers/TurnLakeMonolith/contents/images/3840x2160.jpg \
    /etc/calamares/settings.conf \
    /etc/skel/Desktop/install-turnlakeos.desktop \
    /etc/skel/.config/autostart/turnlake-plasma-init.desktop; do
    [ -s "$REQ_FILE" ] || { echo "FATAL: Missing or empty required file $REQ_FILE"; exit 1; }
done
%end
