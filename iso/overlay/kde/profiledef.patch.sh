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

# Patch file_permissions - replace the entire array declaration
# Find the line with "declare -A file_permissions" and replace from there to the closing )
# Simpler: append new entries using declare -A file_permissions=(...) format
# But we need to merge with existing. Let's use a sed approach to insert before the closing )

# First, let's add our custom file_permissions by inserting before the last )
# We'll add a comment and the new entries

# Create a temporary patch file with our additions
cat > /tmp/archmallow_permissions.txt << 'EOF'

# Archmallow custom file_permissions (appended by make-profile.sh)
file_permissions["/etc/sddm.conf.d/autologin.conf"]="0:0:644"
file_permissions["/etc/os-release"]="0:0:644"
file_permissions["/etc/hostname"]="0:0:644"
file_permissions["/usr/local/bin/archmallow-setup-gpu"]="0:0:755"
file_permissions["/usr/local/bin/archmallow-update"]="0:0:755"
file_permissions["/usr/local/bin/archmallow-welcome"]="0:0:755"
file_permissions["/usr/local/bin/archmallow-control-center"]="0:0:755"
file_permissions["/usr/share/sddm/themes/archmallow/theme.conf"]="0:0:644"
file_permissions["/usr/share/plymouth/themes/archmallow/archmallow.plymouth"]="0:0:644"
file_permissions["/usr/share/grub/themes/archmallow/theme.txt"]="0:0:644"
EOF

# Insert our entries before the closing parenthesis of file_permissions array
# Find the line with the closing ) of the file_permissions declaration
# and insert our content before it
awk '
    /^declare -A file_permissions=\(/ { in_array=1 }
    in_array && /^\)/ { 
        system("cat /tmp/archmallow_permissions.txt")
        in_array=0
    }
    { print }
' "$PROFILEDEF" > "$PROFILEDEF.new" && mv "$PROFILEDEF.new" "$PROFILEDEF"

echo "profiledef.sh patched successfully"
diff -u "$PROFILEDEF.bak" "$PROFILEDEF" || true