# ==============================================================================
# TURNLAKE · OS // AUTOMATED KICKSTART BUILD BLUEPRINT (ROCKY LINUX 10.3)
# DOCUMENT ID: TL-OS-882-INIT
# REPOSITORY: https://github.com/Dziple/TURNLAKE-OS.git
# ==============================================================================

lang en_US.UTF-8
keyboard us
timezone UTC --utc
rootpw --lock
user --name=operator --groups=wheel,libvirt --plaintext --password=turnlake
selinux --enforcing
firewall --enabled --service=mdns
network --bootproto=dhcp --device=link --activate

zerombr
clearpart --all --initlabel
part / --fstype="ext4" --size=14336

bootloader --location=mbr --append="rhgb quiet nvidia-drm.modeset=1"
xconfig --startxonboot

# Core Rocky 10.3 Repositories (Enterprise bloat excluded)
url --mirrorlist="https://mirrors.rockylinux.org/mirrorlist?arch=$basearch&repo=BaseOS-10"
repo --name="appstream" --mirrorlist="https://mirrors.rockylinux.org/mirrorlist?arch=$basearch&repo=AppStream-10"
repo --name="extras" --mirrorlist="https://mirrors.rockylinux.org/mirrorlist?arch=$basearch&repo=extras-10"
repo --name="crb" --mirrorlist="https://mirrors.rockylinux.org/mirrorlist?arch=$basearch&repo=CRB-10"
repo --name="epel" --mirrorlist="https://mirrors.fedoraproject.org/metalink?repo=epel-10&arch=$basearch"
repo --name="rpmfusion-free" --mirrorlist="https://mirrors.rpmfusion.org/mirrorlist?repo=free-el-10&arch=$basearch"
repo --name="rpmfusion-nonfree" --mirrorlist="https://mirrors.rpmfusion.org/mirrorlist?repo=nonfree-el-10&arch=$basearch"
repo --name="elrepo-kernel" --mirrorlist="http://mirrors.elrepo.org/mirrors-elrepo-kernel.el10"

# Third-Party Multimedia, OpenH264 & Workstation Repos (EL10)
repo --name="epel" --mirrorlist="https://mirrors.fedoraproject.org/mirrorlist?repo=epel-10&arch=$basearch"
repo --name="cisco-openh264" --baseurl="https://codecs.fedoraproject.org/openh264/epel/10/$basearch/"
repo --name="rpmfusion-free" --mirrorlist="https://mirrors.rpmfusion.org/mirrorlist?repo=free-el-10&arch=$basearch"
repo --name="rpmfusion-nonfree" --mirrorlist="https://mirrors.rpmfusion.org/mirrorlist?repo=nonfree-el-10&arch=$basearch"

%packages --ignoremissing
@^kde-desktop-environment
dracut-live
@multimedia
@sound-and-video

# Kernels & Build Infrastructure
kernel
kernel-devel-matched
kernel-ml
kernel-ml-devel
akmods
dkms
pciutils
python3-dnf-plugin-versionlock

# Live ISO & Installer
livesys-scripts
calamares
calamares-libs

# Core Workstation Utilities & Codecs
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

# Strip Enterprise Server Bloat
-rocky-release-sap
# TurnLakeOS Workstation Tools & Media
-libvirt-daemon
# TurnLakeOS Workstation Tools & Media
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
-libvirt
-libvirt-daemon
-virt-manager
-virt-install
-libreoffice*
-firefox
-firefox-*
%end

%post --erroronfail
REPO_RAW="https://raw.githubusercontent.com/Dziple/TURNLAKE-OS/main"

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
LogoPath=/usr/share/icons/hicolor/256x256/apps/turnlakeos-logo.png
Website=https://turnlakeos.org
Variant=Night Action
UseOSReleaseVersion=true
ABOUTKDE

if [ -f /etc/default/grub ]; then
    sed -i 's/^GRUB_DISTRIBUTOR=.*/GRUB_DISTRIBUTOR="TurnLakeOS"/' /etc/default/grub
else
    echo 'GRUB_DISTRIBUTOR="TurnLakeOS"' > /etc/default/grub
fi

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
LogoPath=/usr/share/icons/hicolor/256x256/apps/turnlakeos-logo.png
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
curl -fsSL "$REPO_RAW/MANIFESTO.md" -o /etc/manifesto
curl -fsSL "$REPO_RAW/scripts/configure-apps.sh" | bash

# 2. Disable Enterprise Repositories Permanently
dnf config-manager --set-disabled "*sap*" "*highavailability*" "*resilientstorage*" "*nfv*" "*rt*" || true

# 3. Enable Flathub & Core Services
flatpak remote-add --if-not-exists flathub https://dl.flathub.org/repo/flathub.flatpakrepo || true
systemctl enable power-profiles-daemon

# 4. Install Space Grotesk & Share Tech Typography
mkdir -p /usr/local/share/fonts/turnlakeos
curl -sL "https://raw.githubusercontent.com/google/fonts/main/ofl/spacegrotesk/SpaceGrotesk%5Bwght%5D.ttf" -o /usr/local/share/fonts/turnlakeos/SpaceGrotesk.ttf || true
curl -sL "https://raw.githubusercontent.com/google/fonts/main/ofl/sharetechmono/ShareTechMono-Regular.ttf" -o /usr/local/share/fonts/turnlakeos/ShareTechMono-Regular.ttf || true
curl -sL "https://raw.githubusercontent.com/google/fonts/main/ofl/sharetech/ShareTech-Regular.ttf" -o /usr/local/share/fonts/turnlakeos/ShareTech-Regular.ttf || true
chmod 644 /usr/local/share/fonts/turnlakeos/*.ttf || true
fc-cache -fv || true

# 5. Pull Wallpapers & Start Menu Logo from GitHub Repo
mkdir -p /usr/share/wallpapers/TurnLakeOS/contents/images
mkdir -p /usr/share/wallpapers/TurnLakeRecon/contents/images
mkdir -p /usr/share/wallpapers/TurnLakeMonolith/contents/images
mkdir -p /usr/share/icons/hicolor/256x256/apps
mkdir -p /usr/share/color-schemes

curl -fsSL "$REPO_RAW/assets/wallpapers/hero.jpg" -o /usr/share/wallpapers/TurnLakeOS/contents/images/3840x2160.jpg || true
curl -fsSL "$REPO_RAW/assets/wallpapers/recon.jpg" -o /usr/share/wallpapers/TurnLakeRecon/contents/images/3840x2160.jpg || true
curl -fsSL "$REPO_RAW/assets/wallpapers/monolith.jpg" -o /usr/share/wallpapers/TurnLakeMonolith/contents/images/3840x2160.jpg || true
curl -fsSL "$REPO_RAW/assets/icons/turnlakeos-logo.png" -o /usr/share/icons/hicolor/256x256/apps/turnlakeos-logo.png || true
gtk-update-icon-cache -f -t /usr/share/icons/hicolor || true

cat << 'M1' > /usr/share/wallpapers/TurnLakeOS/metadata.json
{"KPlugin": {"Id": "TurnLakeOS", "Name": "TurnLake Tactical"}}
M1
cat << 'M2' > /usr/share/wallpapers/TurnLakeRecon/metadata.json
{"KPlugin": {"Id": "TurnLakeRecon", "Name": "TurnLake LIDAR Recon"}}
M2
cat << 'M3' > /usr/share/wallpapers/TurnLakeMonolith/metadata.json
{"KPlugin": {"Id": "TurnLakeMonolith", "Name": "TurnLake Night Monolith"}}
M3

# 6. Install Theme, Skeleton Defaults, Scripts, Services & Calamares Configs
mkdir -p /etc/skel/.config/autostart /etc/skel/.local/share/konsole /etc/calamares/modules /usr/share/polkit-1/actions

curl -sL "$REPO_RAW/configs/kde/TurnLakeTactical.colors" -o /usr/share/color-schemes/TurnLakeTactical.colors
curl -sL "$REPO_RAW/configs/kde/kdeglobals" -o /etc/skel/.config/kdeglobals
curl -sL "$REPO_RAW/scripts/turnlake-banner.sh" -o /etc/profile.d/turnlake-banner.sh
chmod 644 /etc/profile.d/turnlake-banner.sh

curl -sL "$REPO_RAW/scripts/turnlake-gpu-detect" -o /usr/local/bin/turnlake-gpu-detect
curl -sL "$REPO_RAW/scripts/turnlake-kernel" -o /usr/local/bin/turnlake-kernel
curl -sL "$REPO_RAW/scripts/turnlake-plasma-init" -o /usr/local/bin/turnlake-plasma-init
chmod +x /usr/local/bin/turnlake-gpu-detect /usr/local/bin/turnlake-kernel /usr/local/bin/turnlake-plasma-init

curl -sL "$REPO_RAW/configs/systemd/turnlake-gpu-detect.service" -o /etc/systemd/system/turnlake-gpu-detect.service
systemctl enable turnlake-gpu-detect.service

curl -sL "$REPO_RAW/configs/polkit/org.turnlakeos.kernel.policy" -o /usr/share/polkit-1/actions/org.turnlakeos.kernel.policy
curl -sL "$REPO_RAW/configs/desktop/turnlake-kernel.desktop" -o /usr/share/applications/turnlake-kernel.desktop
curl -sL "$REPO_RAW/configs/desktop/turnlake-plasma-init.desktop" -o /etc/skel/.config/autostart/turnlake-plasma-init.desktop

curl -sL "$REPO_RAW/configs/calamares/partition.conf" -o /etc/calamares/modules/partition.conf
curl -sL "$REPO_RAW/configs/calamares/packagechooser.conf" -o /etc/calamares/modules/packagechooser.conf

ML_KERNEL=$(ls /boot/vmlinuz-7.* 2>/dev/null | head -n 1)
if [ -n "$ML_KERNEL" ]; then
    grubby --set-default="$ML_KERNEL"
fi
%end
