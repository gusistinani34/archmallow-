# Testing Guide

This document describes how to test Archmallow ISOs and what to verify.

## Automated CI Tests

The following tests run automatically in GitHub Actions:

1. **ShellCheck** - All shell scripts must pass shellcheck
2. **Namcap** - All PKGBUILDs must pass namcap linting
3. **Package Resolution** - All packages in `iso/packages/*.txt` must exist in Arch repos
4. **ISO Build** - `mkarchiso` must complete successfully
5. **QEMU Smoke Test** (if KVM available) - ISO must boot to login screen

## Manual Testing Checklist

### Boot & Live Environment

- [ ] **UEFI Boot**: ISO boots in UEFI mode (VirtualBox, VMware, QEMU, real hardware)
- [ ] **BIOS/CSM Boot**: ISO boots in legacy BIOS mode
- [ ] **Boot Menu**: Shows "Archmallow" entries (not "Arch Linux")
- [ ] **Plymouth Splash**: Shows Archmallow logo on boot
- [ ] **SDDM Login**: Custom Archmallow theme loads, autologin works for live user
- [ ] **Plasma Desktop**: Loads correctly with Archmallow default wallpaper
- [ ] **Live User**: User `archmallow` exists, passwordless sudo works
- [ ] **Network**: NetworkManager connects to Wi-Fi/Ethernet
- [ ] **Audio**: PipeWire works, audio plays
- [ ] **GPU**: Correct drivers load (llvmpipe in VM, native on hardware)

### Installer (Calamares)

- [ ] **Language/Keyboard**: Selection works
- [ ] **Profile Selection**: All profiles (Recommended, Minimal, Gamer, Creator, Developer, Custom) work
- [ ] **Hardware Detection**: GPU detected correctly, driver preselected
- [ ] **Partitioning**: Manual and automatic partitioning works
- [ ] **Filesystems**: btrfs (with subvolumes), ext4, xfs all work
- [ ] **Bootloader**: GRUB (default) and systemd-boot options work
- [ ] **LUKS Encryption**: Full disk encryption works
- [ ] **User Creation**: First user gets sudo, root locked by default
- [ ] **Installation**: Completes without errors
- [ ] **Post-Install**: Reboot into installed system works

### Installed System

- [ ] **Boot**: GRUB shows Archmallow entries, Plymouth splash works
- [ ] **Login**: SDDM theme applied, no autologin (unless configured)
- [ ] **Desktop**: Plasma loads with Archmallow theme, wallpaper set
- [ ] **Updates**: `sudo pacman -Syu` works, keyring refresh if needed
- [ ] **Flatpak**: Flatpak works, Flathub enabled
- [ ] **AUR Helper**: paru works
- [ ] **Drivers**: NVIDIA/AMD/Intel drivers work correctly
- [ ] **Snapshots**: snapper creates snapshots, grub-btrfs shows them in boot menu
- [ ] **Rollback**: Can boot into previous snapshot

### Profiles

- [ ] **Minimal**: Base system only, no extra apps
- [ ] **Recommended**: Standard desktop apps
- [ ] **Gamer**: Steam, Lutris, Wine, Proton, gaming tools
- [ ] **Creator**: Blender, Krita, GIMP, Kdenlive, etc.
- [ ] **Developer**: VS Code, Docker, languages, build tools
- [ ] **Custom**: Package selection works

### GPU Auto-Setup

- [ ] **NVIDIA Turing+**: nvidia-dkms, nvidia-utils, egl-wayland installed
- [ ] **NVIDIA Legacy**: Correct legacy branch installed
- [ ] **AMD**: mesa, vulkan-radeon, lib32 variants
- [ ] **Intel**: mesa, vulkan-intel, intel-media-driver
- [ ] **Optimus**: PRIME render offload works
- [ ] **Kernel Params**: nvidia-drm.modeset=1, early KMS in mkinitcpio
- [ ] **Pacman Hooks**: Initramfs rebuilt on driver/kernel updates

### Stability & Recovery

- [ ] **Idle RAM**: ~6 GB or less on clean boot
- [ ] **OOM Handling**: earlyoom or systemd-oomd works
- [ ] **zram**: Active and working
- [ ] **fstrim.timer**: Enabled
- [ ] **Journal Size**: Limited
- [ ] **paccache.timer**: Enabled
- [ ] **archmallow-update**: Daily checkupdates notification works
- [ ] **Rollback**: Documented in RECOVERY.md, tested

### Edge Cases

- [ ] **Secure Boot**: Disabled by default, documented
- [ ] **VirtualBox Guest**: Shared folders, clipboard, resolution
- [ ] **VMware Guest**: Tools work
- [ ] **QEMU/KVM**: Virtio drivers, SPICE agent
- [ ] **HiDPI**: Scaling works correctly
- [ ] **Multi-monitor**: Works out of the box
- [ ] **Locale**: en_US.UTF-8 and tr_TR.UTF-8 work, keyboard switcher in panel

## Reporting Issues

When reporting test results, include:
- Hardware / VM details
- Boot mode (UEFI/BIOS)
- ISO version / commit hash
- Steps to reproduce
- Logs (journalctl, calamares, mkarchiso)

## Manual Test Items (Not Yet Automated)

The following are tracked as manual test items until automation is implemented:

- [ ] Full Calamares install with all profile combinations
- [ ] NVIDIA driver install on real hardware
- [ ] Optimus laptop testing
- [ ] Secure Boot with sbctl
- [ ] Btrfs rollback from grub menu
- [ ] Month-old ISO update scenario
- [ ] Steam + Proton game launch
- [ ] Blender GPU rendering
- [ ] Idle RAM measurement across configs

See [RECOVERY.md](RECOVERY.md) for rollback and recovery procedures.