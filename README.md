# Archmallow

Archmallow is a premium, stable, and fully customizable Arch Linux-based distribution featuring KDE Plasma 6 as its flagship desktop environment.

## Features

- **KDE Plasma 6** with Wayland as default (X11 session available)
- **Calamares installer** with CachyOS-style profile choices (Recommended, Minimal, Gamer, Creator, Developer, Custom)
- **Automatic GPU detection** and driver setup (NVIDIA, AMD, Intel)
- **Btrfs + snapper + grub-btrfs** for automatic snapshots and rollback
- **Archmallow branding**: custom wallpapers, SDDM theme, Plymouth boot splash, GRUB theme, Plasma global theme
- **Pre-installed**: Firefox, LibreOffice, KDE apps, Flatpak, development tools, gaming stack
- **Stability focused**: conservative defaults, both linux and linux-lts kernels, no experimental options

## Quick Start

### Download

Download the latest ISO from the [GitHub Releases](https://github.com/archmallow/archmallow/releases) or from the GitHub Actions artifacts.

### Verify

```bash
sha256sum archmallow-kde-*.iso
# Compare with the provided sha256sums.txt
```

### Install

1. Boot the ISO (UEFI recommended)
2. Log in as `archmallow` (no password)
3. Run the installer from the desktop or via `sudo calamares`
4. Follow the guided installation

## Documentation

- [Testing Guide](docs/TESTING.md)
- [Recovery Guide](docs/RECOVERY.md)
- [Changelog](CHANGELOG.md)

## Building from Source

Requirements:
- GitHub Actions (public repo, free)
- `archlinux:latest` container with `--privileged`

```bash
# The ISO is built automatically on push to main
# Or trigger manually via GitHub Actions UI
```

## License

GPL-3.0-or-later

## Contributing

See [CONTRIBUTING.md](CONTRIBUTING.md) for guidelines.

## Links

- [GitHub Repository](https://github.com/archmallow/archmallow)
- [Issues](https://github.com/archmallow/archmallow/issues)
- [Discussions](https://github.com/archmallow/archmallow/discussions)