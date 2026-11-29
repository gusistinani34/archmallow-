#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
BUILD_DIR="$REPO_ROOT/build"
PROFILE_DIR="$BUILD_DIR/kde-profile"
RELENG_SRC="/usr/share/archiso/configs/releng"

echo "=== Creating KDE profile from releng ==="
echo "Source: $RELENG_SRC"
echo "Target: $PROFILE_DIR"

# Clean and copy releng
rm -rf "$PROFILE_DIR"
mkdir -p "$BUILD_DIR"
cp -r "$RELENG_SRC" "$PROFILE_DIR"

# 1. Append package lists to packages.x86_64 (deduplicated)
echo "=== Appending package lists ==="
PACKAGES_FILE="$PROFILE_DIR/packages.x86_64"
{
    cat "$PACKAGES_FILE"
    echo ""
    echo "# Archmallow base packages"
    cat "$REPO_ROOT/iso/packages/base.txt"
    echo ""
    echo "# Archmallow KDE packages"
    cat "$REPO_ROOT/iso/packages/kde.txt"
} | sort -u > "$PACKAGES_FILE.new"
mv "$PACKAGES_FILE.new" "$PACKAGES_FILE"

# DEBUG: show original profiledef.sh from releng
echo "=== ORIGINAL profiledef.sh (from releng) ==="
cat "$PROFILE_DIR/profiledef.sh"

# 2. Copy overlay airootfs
echo "=== Copying overlay airootfs ==="
OVERLAY_SRC="$REPO_ROOT/iso/overlay/kde/airootfs"
if [ -d "$OVERLAY_SRC" ]; then
    cp -r "$OVERLAY_SRC"/* "$PROFILE_DIR/airootfs/"
fi

# 3. Patch profiledef.sh
echo "=== Patching profiledef.sh ==="
PROFILEDEF="$PROFILE_DIR/profiledef.sh"
PATCH_SCRIPT="$REPO_ROOT/iso/overlay/kde/profiledef.patch.sh"
if [ -f "$PATCH_SCRIPT" ]; then
    echo "=== profiledef.sh BEFORE patch ==="
    cat "$PROFILEDEF"
    bash "$PATCH_SCRIPT" "$PROFILEDEF"
    echo "=== profiledef.sh AFTER patch ==="
    cat "$PROFILEDEF"
else
    echo "ERROR: profiledef.patch.sh not found at $PATCH_SCRIPT"
    exit 1
fi

# 4. Rename boot entries from "Arch Linux" to "Archmallow"
echo "=== Renaming boot entries ==="
# syslinux
SYSLINUX_CFG="$PROFILE_DIR/airootfs/boot/syslinux/archiso_sys.cfg"
if [ -f "$SYSLINUX_CFG" ]; then
    sed -i 's/Arch Linux/Archmallow/g' "$SYSLINUX_CFG"
fi

# systemd-boot
LOADER_ENTRIES="$PROFILE_DIR/airootfs/boot/loader/entries"
if [ -d "$LOADER_ENTRIES" ]; then
    find "$LOADER_ENTRIES" -name "*.conf" -exec sed -i 's/Arch Linux/Archmallow/g' {} \;
fi

# GRUB
GRUB_CFG="$PROFILE_DIR/airootfs/boot/grub/grub.cfg"
if [ -f "$GRUB_CFG" ]; then
    sed -i 's/Arch Linux/Archmallow/g' "$GRUB_CFG"
fi

# 5. Set hostname and os-release
echo "=== Setting hostname and os-release ==="
echo "archmallow" > "$PROFILE_DIR/airootfs/etc/hostname"

cat > "$PROFILE_DIR/airootfs/etc/os-release" << 'EOF'
NAME="Archmallow"
PRETTY_NAME="Archmallow"
ID=archmallow
ID_LIKE=arch
BUILD_ID=rolling
ANSI_COLOR="38;2;23;147;209"
HOME_URL="https://github.com/archmallow/archmallow"
DOCUMENTATION_URL="https://github.com/archmallow/archmallow/wiki"
SUPPORT_URL="https://github.com/archmallow/archmallow/issues"
BUG_REPORT_URL="https://github.com/archmallow/archmallow/issues"
LOGO=archmallow
EOF

# 6. Ensure live user with passwordless sudo
echo "=== Configuring live user ==="
# The live user is created by archiso's airootfs/etc/passwd and shadow
# We ensure sudoers.d has passwordless for wheel group
mkdir -p "$PROFILE_DIR/airootfs/etc/sudoers.d"
cat > "$PROFILE_DIR/airootfs/etc/sudoers.d/10-archmallow-live" << 'EOF'
# Passwordless sudo for wheel group in live ISO only
%wheel ALL=(ALL) NOPASSWD: ALL
EOF
chmod 440 "$PROFILE_DIR/airootfs/etc/sudoers.d/10-archmallow-live"

# 7. Set up autologin for live user (SDDM)
echo "=== Configuring SDDM autologin ==="
# The overlay already provides /etc/sddm.conf.d/archmallow.conf with correct Session=plasma
# No need to create duplicate autologin.conf

# 8. Ensure live user exists in passwd/shadow (archiso does this but we verify)
# archiso's releng profile creates 'arch' user, we need 'archmallow'
# We'll override the user setup in the overlay
mkdir -p "$PROFILE_DIR/airootfs/etc/skel"
# The actual user creation happens via profiledef.sh file_permissions

echo "=== Profile creation complete ==="
echo "Profile directory: $PROFILE_DIR"
ls -la "$PROFILE_DIR/"