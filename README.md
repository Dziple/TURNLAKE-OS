# TURNLAKE · OS (`10.3 Night Action`)

> *"Secure the perimeter."*

TurnLakeOS is a Rocky Linux 10.3-based KDE Plasma workstation with a dark tactical theme, TurnLakeOS wallpapers and PNG branding, and a graphical kernel manager.

## Repository layout

- `assets/icons/`: SVG logo and 256px PNG application icon.
- `assets/wallpapers/`: three 2688×1512 wallpapers and a high-resolution PNG logo master.
- `configs/`: KDE, desktop-launcher, Polkit, and systemd configuration.
- `packaging/`: RPM specs for the TurnLakeOS release identity, logos, fonts, and desktop branding.
- `scripts/`: build helpers, kernel and GPU tools, and Plasma first-login setup.
- `kickstart/turnlakeos.ks`: ISO Kickstart blueprint.

## Build the ISO

Run on a Rocky Linux 10 build host with `livemedia-creator`, `ksvalidator`, `rpmbuild`, Python Pillow, and the required repositories enabled:

```bash
sudo dnf install lorax lorax-lmc-novirt pykickstart rpm-build python3-pillow
sudo ./build-iso.sh
```

The script validates and stages the repository, builds the local TurnLakeOS RPMs, and invokes `livemedia-creator`. The live desktop uses Rocky's native Anaconda installer (`liveinst`); the ISO and SHA-256 file are written to `../releases/`.

The kernel manager is available from the KDE application launcher as **TurnLake Kernel Manager** (and on the new user's desktop). Kernel changes require PolicyKit authorization.
