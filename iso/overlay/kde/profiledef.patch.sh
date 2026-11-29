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

# NOTE: file_permissions patching removed - archiso handles overlay permissions automatically
# Our custom files in airootfs/ will get sensible defaults

echo "profiledef.sh patched successfully (minimal)"
diff -u "$PROFILEDEF.bak" "$PROFILEDEF" || true