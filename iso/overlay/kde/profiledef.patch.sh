#!/usr/bin/env bash
set -euo pipefail

PROFILEDEF="$1"
if [ ! -f "$PROFILEDEF" ]; then
    echo "ERROR: profiledef.sh not found at $PROFILEDEF"
    exit 1
fi

echo "Patching $PROFILEDEF"

# Backup original
cp "$PROFILEDEF" "$PROFILEDEF.bak"

# Patch iso_name, iso_label, iso_publisher, iso_application
sed -i 's/^iso_name=.*/iso_name="archmallow-kde"/' "$PROFILEDEF"
sed -i 's/^iso_label=.*/iso_label="ARCHMALLOW"/' "$PROFILEDEF"
sed -i 's/^iso_publisher=.*/iso_publisher="Archmallow <https:\/\/github.com\/archmallow>"/' "$PROFILEDEF"
sed -i 's/^iso_application=.*/iso_application="Archmallow Live\/Install"/' "$PROFILEDEF"

# Patch file_permissions to include our scripts
# We need to add entries for our custom scripts and configs
# First, let's see the current file_permissions array
# We'll append to it using a more sophisticated approach

# Create a temporary file with our additions
cat >> "$PROFILEDEF" << 'EOF'

# Archmallow custom file_permissions (appended by make-profile.sh)
file_permissions+=(
  ["/etc/sddm.conf.d/autologin.conf"]="0:0:644"
  ["/etc/os-release"]="0:0:644"
  ["/etc/hostname"]="0:0:644"
  ["/usr/local/bin/archmallow-setup-gpu"]="0:0:755"
  ["/usr/local/bin/archmallow-update"]="0:0:755"
  ["/usr/local/bin/archmallow-welcome"]="0:0:755"
  ["/usr/local/bin/archmallow-control-center"]="0:0:755"
  ["/usr/share/sddm/themes/archmallow/theme.conf"]="0:0:644"
  ["/usr/share/plymouth/themes/archmallow/archmallow.plymouth"]="0:0:644"
  ["/usr/share/grub/themes/archmallow/theme.txt"]="0:0:644"
)
EOF

echo "profiledef.sh patched successfully"
diff -u "$PROFILEDEF.bak" "$PROFILEDEF" || true