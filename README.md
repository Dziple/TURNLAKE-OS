# TURNLAKE · OS (`10.3 Night Action`)

> *"Secure the perimeter."*

**TurnLakeOS** is a hardened, daily-driver workstation Linux distribution built on a **Rocky Linux 10.3** enterprise foundation and powered by **KDE Plasma 6.8 on Wayland**. Inspired by the deep-cover defense aesthetic of *The Night Agent*, it eliminates enterprise server bloat and post-install friction—delivering a tactical, zero-downtime command center for developers, creators, and power users.

## Repository Structure

```text
├── assets/
│   ├── icons/                          # Place turnlakeos-logo.jpg here
│   └── wallpapers/                     # Place hero.jpg, recon.jpg, monolith.jpg here
├── configs/
│   ├── calamares/                      # Installer zram & Minimal/Full profile selector
│   ├── desktop/                        # .desktop launcher & Plasma autostart
│   ├── kde/                            # TurnLakeTactical color scheme & /etc/skel configs
│   ├── polkit/                         # PolicyKit rule for GUI Kernel Manager
│   └── systemd/                        # First-boot NVIDIA hardware auto-detect service
├── kickstart/
│   └── turnlakeos.ks                   # Complete reproducible ISO Kickstart blueprint
├── scripts/
│   ├── turnlake-gpu-detect             # Auto-detects Pascal (580xx) vs modern NVIDIA GPUs
│   ├── turnlake-kernel                 # GUI & CLI Kernel Manager (ELRepo ML vs Rocky LTS)
│   ├── turnlake-plasma-init            # Applies default wallpaper & Start Menu logo on first login
│   └── turnlake-banner.sh              # Classified terminal ASCII greeting
├── build-iso.sh                        # One-command ISO builder using livemedia-creator
└── MANIFESTO.md                        # Official TurnLakeOS Architecture Manifesto (TL-OS-882-INIT)
```

## Quick Setup & Push to GitHub

1. Extract this archive and drop your downloaded TurnLakeOS artwork into the `assets/` folders:
   - `assets/wallpapers/hero.jpg` (TurnLake Tactical Hero Wallpaper)
   - `assets/wallpapers/recon.jpg` (TurnLake LIDAR Recon Wallpaper)
   - `assets/wallpapers/monolith.jpg` (TurnLake Night Monolith Wallpaper)
   - `assets/icons/turnlakeos-logo.jpg` (TurnLakeOS Start Menu Icon)
2. Initialize and push to your repository:
   ```bash
   git init
   git branch -M main
   git remote add origin https://github.com/Dziple/TURNLAKE-OS-.git
   git add .
   git commit -m "Initial TurnLakeOS 10.3 (Night Action) architecture & Kickstart build"
   git push -u origin main
   ```

## Build the Bootable ISO (Rocky Linux 10.3 Host)

1. Install the ISO build tools:
   ```bash
   sudo dnf install lorax lorax-lmc-novirt pykickstart -y
   ```
2. Validate and build the bootable ISO:
   ```bash
   chmod +x build-iso.sh
   ./build-iso.sh
   ```
3. The resulting bootable image will be generated at `/var/tmp/turnlake-iso/images/boot.iso`.
