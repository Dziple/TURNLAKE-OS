Epoch:          1
Name:           turnlakeos-logos
Version:        100.5
Release:        1%{?dist}
Summary:        TurnLakeOS PNG icons, boot logos, and Plymouth watermark

License:        MIT
URL:            https://turnlakeos.org/
BuildArch:      noarch

Source0:        turnlakeos-logo-master.png
Source1:        turnlakeos-logo.svg

Provides:       redhat-logos = 1:%{version}-%{release}
Provides:       rocky-logos = 1:%{version}-%{release}
Provides:       rocky-logos(x86-64) = 1:%{version}-%{release}
Provides:       system-logos = 1:%{version}-%{release}

Obsoletes:      rocky-logos < 1:999
Conflicts:      rocky-logos
Requires(post): hicolor-icon-theme

%description
TurnLakeOS high-resolution PNG logos for desktop icons, system branding,
bootloader splash, and Plymouth boot watermark.

%install
rm -rf %{buildroot}
mkdir -p %{buildroot}%{_datadir}/pixmaps/bootloader \
         %{buildroot}%{_datadir}/plymouth/themes/spinner \
         %{buildroot}%{_datadir}/icons/hicolor/scalable/apps \
         %{buildroot}%{_sysconfdir}

install -p -m 0644 %{SOURCE1} %{buildroot}%{_datadir}/icons/hicolor/scalable/apps/turnlakeos-logo.svg

python3 - "%{SOURCE0}" "%{buildroot}" << 'PYEOF'
import os
import sys
from PIL import Image

src = sys.argv[1]
root = sys.argv[2]

img = Image.open(src).convert("RGBA")

def save_resized(size, out_path):
    os.makedirs(os.path.dirname(out_path), exist_ok=True)
    resized = img.resize((size, size), Image.Resampling.LANCZOS)
    resized.save(out_path, format="PNG")

for size in (512, 256, 128, 64, 48, 32):
    save_resized(size, os.path.join(root, f"usr/share/icons/hicolor/{size}x{size}/apps/turnlakeos-logo.png"))

for size in (256, 128, 64, 48, 32):
    save_resized(size, os.path.join(root, f"usr/share/icons/hicolor/{size}x{size}/apps/system-logo-icon.png"))

save_resized(256, os.path.join(root, "usr/share/pixmaps/turnlakeos-logo.png"))
save_resized(256, os.path.join(root, "usr/share/pixmaps/system-logo-white.png"))
save_resized(256, os.path.join(root, "usr/share/pixmaps/bootloader/bootlogo_256.png"))
save_resized(128, os.path.join(root, "usr/share/pixmaps/bootloader/bootlogo_128.png"))
save_resized(128, os.path.join(root, "usr/share/plymouth/themes/spinner/watermark.png"))
save_resized(32, os.path.join(root, "etc/favicon.png"))
PYEOF

%post
gtk-update-icon-cache -f -t %{_datadir}/icons/hicolor >/dev/null 2>&1 || :

%postun
gtk-update-icon-cache -f -t %{_datadir}/icons/hicolor >/dev/null 2>&1 || :

%files
%{_sysconfdir}/favicon.png
%{_datadir}/icons/hicolor/scalable/apps/turnlakeos-logo.svg
%{_datadir}/icons/hicolor/*/apps/turnlakeos-logo.png
%{_datadir}/icons/hicolor/*/apps/system-logo-icon.png
%{_datadir}/pixmaps/turnlakeos-logo.png
%{_datadir}/pixmaps/system-logo-white.png
%{_datadir}/pixmaps/bootloader/bootlogo_128.png
%{_datadir}/pixmaps/bootloader/bootlogo_256.png
%{_datadir}/plymouth/themes/spinner/watermark.png
