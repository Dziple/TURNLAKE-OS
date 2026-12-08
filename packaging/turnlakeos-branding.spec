Name:           turnlakeos-branding
Version:        10.3
Release:        1%{?dist}
Summary:        TurnLakeOS tactical dark theme, wallpapers, and workstation utilities

License:        GPL-3.0-or-later
URL:            https://turnlakeos.org/
BuildArch:      noarch

Source0:        hero.jpg
Source1:        recon.jpg
Source2:        monolith.jpg
Source3:        TurnLakeTactical.colors
Source4:        kdeglobals
Source5:        plasmarc
Source6:        breezerc
Source7:        kwinrc
Source8:        mimeapps.list
Source9:        turnlake-banner.sh
Source10:       turnlake-gpu-detect
Source11:       turnlake-kernel
Source12:       turnlake-kernel-gui
Source13:       turnlake-plasma-init
Source14:       turnlake-gpu-detect.service
Source15:       org.turnlakeos.kernel.policy
Source16:       turnlake-kernel.desktop
Source17:       turnlake-plasma-init.desktop

Requires:       turnlakeos-release
Requires:       turnlakeos-logos
Requires:       turnlakeos-fonts
Requires:       python3-pyqt6

%description
TurnLakeOS KDE Plasma 6 dark tactical theme, wallpapers, SDDM styling,
Konsole defaults, kernel manager, and NVIDIA first-boot auto-detection.

%install
rm -rf %{buildroot}
mkdir -p %{buildroot}%{_datadir}/wallpapers/TurnLakeOS/contents/images \
         %{buildroot}%{_datadir}/wallpapers/TurnLakeRecon/contents/images \
         %{buildroot}%{_datadir}/wallpapers/TurnLakeMonolith/contents/images \
         %{buildroot}%{_datadir}/color-schemes \
         %{buildroot}%{_datadir}/sddm/themes/breeze \
         %{buildroot}%{_datadir}/polkit-1/actions \
         %{buildroot}%{_datadir}/applications \
         %{buildroot}%{_sysconfdir}/sddm.conf.d \
         %{buildroot}%{_sysconfdir}/xdg \
         %{buildroot}%{_sysconfdir}/profile.d \
         %{buildroot}%{_sysconfdir}/systemd/system \
         %{buildroot}%{_sysconfdir}/skel/.config/autostart \
         %{buildroot}%{_sysconfdir}/skel/.local/share/konsole \
         %{buildroot}%{_prefix}/local/bin

# Wallpapers at their true 2688x1512 resolution
install -p -m 0644 %{SOURCE0} %{buildroot}%{_datadir}/wallpapers/TurnLakeOS/contents/images/2688x1512.jpg
install -p -m 0644 %{SOURCE1} %{buildroot}%{_datadir}/wallpapers/TurnLakeRecon/contents/images/2688x1512.jpg
install -p -m 0644 %{SOURCE2} %{buildroot}%{_datadir}/wallpapers/TurnLakeMonolith/contents/images/2688x1512.jpg

cat << 'M1' > %{buildroot}%{_datadir}/wallpapers/TurnLakeOS/metadata.json
{
  "KPackageStructure": "Wallpaper/Images",
  "KPlugin": {
    "Id": "TurnLakeOS",
    "Name": "TurnLake Tactical"
  }
}
M1
cat << 'M2' > %{buildroot}%{_datadir}/wallpapers/TurnLakeRecon/metadata.json
{
  "KPackageStructure": "Wallpaper/Images",
  "KPlugin": {
    "Id": "TurnLakeRecon",
    "Name": "TurnLake LIDAR Recon"
  }
}
M2
cat << 'M3' > %{buildroot}%{_datadir}/wallpapers/TurnLakeMonolith/metadata.json
{
  "KPackageStructure": "Wallpaper/Images",
  "KPlugin": {
    "Id": "TurnLakeMonolith",
    "Name": "TurnLake Night Monolith"
  }
}
M3

# KDE Plasma 6 dark tactical color scheme and configs (system-wide + /etc/skel)
install -p -m 0644 %{SOURCE3} %{buildroot}%{_datadir}/color-schemes/TurnLakeTactical.colors
install -p -m 0644 %{SOURCE4} %{buildroot}%{_sysconfdir}/xdg/kdeglobals
install -p -m 0644 %{SOURCE4} %{buildroot}%{_sysconfdir}/skel/.config/kdeglobals
install -p -m 0644 %{SOURCE5} %{buildroot}%{_sysconfdir}/skel/.config/plasmarc
install -p -m 0644 %{SOURCE6} %{buildroot}%{_sysconfdir}/skel/.config/breezerc
install -p -m 0644 %{SOURCE7} %{buildroot}%{_sysconfdir}/skel/.config/kwinrc
install -p -m 0644 %{SOURCE8} %{buildroot}%{_sysconfdir}/xdg/mimeapps.list

cat << 'ABOUTKDE' > %{buildroot}%{_sysconfdir}/xdg/kcm-about-distrorc
[General]
LogoPath=/usr/share/icons/hicolor/256x256/apps/turnlakeos-logo.png
Website=https://turnlakeos.org
Variant=Night Action
UseOSReleaseVersion=true
ABOUTKDE

cat << 'LOCKRC' > %{buildroot}%{_sysconfdir}/skel/.config/kscreenlockerrc
[Greeter][Wallpaper][org.kde.image][General]
Image=/usr/share/wallpapers/TurnLakeOS/contents/images/2688x1512.jpg
LOCKRC

cat << 'KPROFILE' > %{buildroot}%{_sysconfdir}/skel/.local/share/konsole/TurnLake.profile
[Appearance]
Font=Share Tech Mono,11,-1,5,400,0,0,0,0,0,0,0,0,0,0,1

[General]
Name=TurnLake Tactical
Parent=FALLBACK/
KPROFILE

cat << 'KONSOLERC' > %{buildroot}%{_sysconfdir}/skel/.config/konsolerc
[Desktop Entry]
DefaultProfile=TurnLake.profile
KONSOLERC

cat << 'SDDMCONF' > %{buildroot}%{_sysconfdir}/sddm.conf.d/turnlakeos.conf
[Theme]
Current=breeze
SDDMCONF

cat << 'SDDMBG' > %{buildroot}%{_datadir}/sddm/themes/breeze/theme.conf.user
[General]
background=/usr/share/wallpapers/TurnLakeOS/contents/images/2688x1512.jpg
type=image
color=#0B0C10
font=Space Grotesk
SDDMBG

install -p -m 0644 %{SOURCE9}  %{buildroot}%{_sysconfdir}/profile.d/turnlake-banner.sh
install -p -m 0755 %{SOURCE10} %{buildroot}%{_prefix}/local/bin/turnlake-gpu-detect
install -p -m 0755 %{SOURCE11} %{buildroot}%{_prefix}/local/bin/turnlake-kernel
install -p -m 0755 %{SOURCE12} %{buildroot}%{_prefix}/local/bin/turnlake-kernel-gui
install -p -m 0755 %{SOURCE13} %{buildroot}%{_prefix}/local/bin/turnlake-plasma-init
install -p -m 0644 %{SOURCE14} %{buildroot}%{_sysconfdir}/systemd/system/turnlake-gpu-detect.service
install -p -m 0644 %{SOURCE15} %{buildroot}%{_datadir}/polkit-1/actions/org.turnlakeos.kernel.policy
install -p -m 0644 %{SOURCE16} %{buildroot}%{_datadir}/applications/turnlake-kernel.desktop
install -p -m 0644 %{SOURCE17} %{buildroot}%{_sysconfdir}/skel/.config/autostart/turnlake-plasma-init.desktop

%files
%{_datadir}/wallpapers/TurnLakeOS
%{_datadir}/wallpapers/TurnLakeRecon
%{_datadir}/wallpapers/TurnLakeMonolith
%{_datadir}/color-schemes/TurnLakeTactical.colors
%config(noreplace) %{_sysconfdir}/xdg/kdeglobals
%config(noreplace) %{_sysconfdir}/xdg/kcm-about-distrorc
%config(noreplace) %{_sysconfdir}/xdg/mimeapps.list
%config(noreplace) %{_sysconfdir}/sddm.conf.d/turnlakeos.conf
%{_datadir}/sddm/themes/breeze/theme.conf.user
%{_sysconfdir}/skel/.config/kdeglobals
%{_sysconfdir}/skel/.config/plasmarc
%{_sysconfdir}/skel/.config/breezerc
%{_sysconfdir}/skel/.config/kwinrc
%{_sysconfdir}/skel/.config/kscreenlockerrc
%{_sysconfdir}/skel/.config/konsolerc
%{_sysconfdir}/skel/.config/autostart/turnlake-plasma-init.desktop
%{_sysconfdir}/skel/.local/share/konsole/TurnLake.profile
%{_sysconfdir}/profile.d/turnlake-banner.sh
%{_prefix}/local/bin/turnlake-gpu-detect
%{_prefix}/local/bin/turnlake-kernel
%{_prefix}/local/bin/turnlake-kernel-gui
%{_prefix}/local/bin/turnlake-plasma-init
%{_sysconfdir}/systemd/system/turnlake-gpu-detect.service
%{_datadir}/polkit-1/actions/org.turnlakeos.kernel.policy
%{_datadir}/applications/turnlake-kernel.desktop
