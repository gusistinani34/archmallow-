# Recovery Guide

This guide covers system recovery procedures for Archmallow, including snapshot rollback, boot repair, and disaster recovery.

## Btrfs Snapshots & Rollback

Archmallow uses **btrfs + snapper + grub-btrfs** for automatic snapshots.

### Automatic Snapshots

Snapshots are created automatically:
- **Before every pacman transaction** (via snap-pac hook)
- **Hourly** (via snapper timeline)
- **On boot** (via snapper boot snapshot)

### Manual Snapshot

```bash
# Create a manual snapshot with description
sudo snapper create --description "Pre-update snapshot" --cleanup-algorithm number

# List snapshots
sudo snapper list
```

### Rollback from GRUB Menu

1. Reboot system
2. In GRUB menu, select **"Archmallow snapshots"** (or similar)
3. Choose a snapshot to boot into (read-only)
4. Once booted, verify system works
5. To make rollback permanent:
   ```bash
   sudo snapper rollback
   sudo grub-mkconfig -o /boot/grub/grub.cfg
   sudo reboot
   ```

### Rollback from Running System

```bash
# List available snapshots
sudo snapper list

# Rollback to snapshot #N
sudo snapper rollback <snapshot_number>

# Update GRUB and reboot
sudo grub-mkconfig -o /boot/grub/grub.cfg
sudo reboot
```

### Snapshot Management

```bash
# Delete old snapshots (keep last 10)
sudo snapper delete 1-5

# Cleanup algorithms (automatic)
# - number: keep N snapshots
# - timeline: keep hourly/daily/weekly/monthly/yearly
# - empty-pre-post: delete pre/post pairs with no changes
```

## Boot Repair

### GRUB Repair (UEFI)

```bash
# Boot from Archmallow ISO (UEFI mode)
# Mount installed system
sudo mount /dev/nvme0n1p2 /mnt          # root partition
sudo mount /dev/nvme0n1p1 /mnt/boot/efi # EFI partition

# If using btrfs subvolumes
sudo mount -o subvol=@ /dev/nvme0n1p2 /mnt
sudo mount -o subvol=@home /dev/nvme0n1p2 /mnt/home
# ... mount other subvolumes

# Chroot
arch-chroot /mnt

# Reinstall GRUB
grub-install --target=x86_64-efi --efi-directory=/boot/efi --bootloader-id=Archmallow
grub-mkconfig -o /boot/grub/grub.cfg

# Update initramfs
mkinitcpio -P

exit
reboot
```

### GRUB Repair (BIOS)

```bash
# Mount root
sudo mount /dev/sda2 /mnt

# Chroot
arch-chroot /mnt

# Reinstall GRUB
grub-install --target=i386-pc /dev/sda
grub-mkconfig -o /boot/grub/grub.cfg

# Update initramfs
mkinitcpio -P

exit
reboot
```

### systemd-boot Repair

```bash
# Mount ESP
sudo mount /dev/nvme0n1p1 /mnt/boot/efi

# Chroot
arch-chroot /mnt

# Reinstall systemd-boot
bootctl install

# Update entries
kernel-install add "$(uname -r)" /boot/vmlinuz-linux

# Update initramfs
mkinitcpio -P

exit
reboot
```

## Initramfs Issues

### Rebuild Initramfs

```bash
# From chroot or booted system
sudo mkinitcpio -P

# For specific kernel
sudo mkinitcpio -p linux
sudo mkinitcpio -p linux-lts
```

### Missing Modules (NVIDIA, etc.)

If boot fails due to missing kernel modules:

1. Boot with `nomodeset` or `module_blacklist=nvidia` kernel parameter
2. Install missing packages:
   ```bash
   sudo pacman -S linux-headers linux-lts-headers nvidia-dkms nvidia-utils
   ```
3. Rebuild initramfs:
   ```bash
   sudo mkinitcpio -P
   ```

### Plymouth Issues

If Plymouth causes boot hang:

```bash
# Remove plymouth from HOOKS in /etc/mkinitcpio.conf
# HOOKS=(base udev autodetect modconf block filesystems keyboard fsck)
sudo mkinitcpio -P
```

## Package Database Issues

### Keyring Problems

```bash
# Refresh keys
sudo pacman-key --refresh-keys

# Reinitialize keyring
sudo pacman-key --init
sudo pacman-key --populate archlinux archmallow

# Update archlinux-keyring first
sudo pacman -Sy archlinux-keyring && sudo pacman -Syu
```

### Partial Upgrade Recovery

**Never do partial upgrades** (`pacman -Sy package`). If you did:

```bash
# Full system upgrade
sudo pacman -Syu

# If file conflicts
sudo pacman -Syu --overwrite '*'

# If dependency hell
sudo pacman -Syu --assume-installed <package>
```

### Corrupted Package Database

```bash
# Remove lock file if stuck
sudo rm /var/lib/pacman/db.lck

# Rebuild database
sudo pacman -Dk
sudo pacman -Sy
```

## Filesystem Issues

### btrfs Corruption

```bash
# Check filesystem (unmounted)
sudo btrfs check /dev/nvme0n1p2

# Repair (use with caution!)
sudo btrfs check --repair /dev/nvme0n1p2

# If root is corrupted, boot from ISO and run check
```

### Disk Space Full

```bash
# Clean pacman cache
sudo paccache -r
sudo paccache -ruk0

# Clean journal
sudo journalctl --vacuum-size=100M

# Clean snapper snapshots
sudo snapper delete 1-10

# Remove orphans
sudo pacman -Rns $(pacman -Qtdq)

# Check largest directories
sudo du -h / | sort -hr | head -20
```

## Network Recovery

### No Network After Install

```bash
# Enable NetworkManager
sudo systemctl enable --now NetworkManager

# Check status
nmcli device status
nmcli connection show

# Connect to Wi-Fi
nmcli device wifi connect "SSID" password "PASSWORD"

# Wired DHCP
nmcli connection add type ethernet ifname eth0 con-name wired
```

### DNS Issues

```bash
# Check resolv.conf
cat /etc/resolv.conf

# Use systemd-resolved
sudo systemctl enable --now systemd-resolved
sudo ln -sf /run/systemd/resolve/stub-resolv.conf /etc/resolv.conf
```

## GPU Driver Recovery

### NVIDIA Driver Issues

```bash
# Check installed packages
pacman -Qs nvidia

# Reinstall drivers
sudo pacman -S nvidia-dkms nvidia-utils lib32-nvidia-utils nvidia-settings egl-wayland libva-nvidia-driver

# Rebuild initramfs
sudo mkinitcpio -P

# Check kernel parameters
cat /proc/cmdline
# Should include: nvidia-drm.modeset=1 nvidia-drm.fbdev=1
```

### Switch to Open Source Drivers

```bash
# Remove NVIDIA proprietary
sudo pacman -Rns nvidia-dkms nvidia-utils lib32-nvidia-utils

# Install mesa
sudo pacman -S mesa vulkan-radeon lib32-mesa lib32-vulkan-radeon
# or for Intel
sudo pacman -S mesa vulkan-intel intel-media-driver lib32-mesa lib32-vulkan-intel

# Rebuild initramfs
sudo mkinitcpio -P
```

## Emergency Shell

If you reach emergency shell:

```bash
# Remount root as read-write
mount -o remount,rw /

# Check logs
journalctl -xb

# Common fixes:
# - Run fsck on root partition
# - Rebuild initramfs
# - Fix fstab
# - Reinstall kernel
```

## Live ISO Recovery

Boot Archmallow ISO and use it as rescue environment:

```bash
# Mount installed system
sudo mount /dev/nvme0n1p2 /mnt
# Mount subvolumes if btrfs
sudo mount -o subvol=@ /dev/nvme0n1p2 /mnt
sudo mount -o subvol=@home /dev/nvme0n1p2 /mnt/home

# Chroot
arch-chroot /mnt

# Now you have full access to installed system
```

## Useful Commands Reference

| Task | Command |
|------|---------|
| List snapshots | `sudo snapper list` |
| Rollback to snapshot | `sudo snapper rollback <num>` |
| Rebuild GRUB | `sudo grub-mkconfig -o /boot/grub/grub.cfg` |
| Rebuild initramfs | `sudo mkinitcpio -P` |
| Reinstall GRUB (UEFI) | `grub-install --target=x86_64-efi --efi-directory=/boot/efi --bootloader-id=Archmallow` |
| Reinstall GRUB (BIOS) | `grub-install --target=i386-pc /dev/sdX` |
| Refresh keys | `sudo pacman-key --refresh-keys` |
| Full upgrade | `sudo pacman -Syu` |
| Clean cache | `sudo paccache -r` |
| Check filesystem | `sudo btrfs check /dev/sdX` |
| Disk usage | `sudo du -h / --max-depth=1 | sort -hr` |

## Getting Help

- Check logs: `journalctl -xb`, `journalctl -u <service>`
- Arch Wiki: https://wiki.archlinux.org/
- Archmallow Issues: https://github.com/archmallow/archmallow/issues
- Community: https://github.com/archmallow/archmallow/discussions