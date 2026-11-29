#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
ASSETS_DIR="$REPO_ROOT/assets"
LOGO="${LOGO:-$ASSETS_DIR/archmallowlogo.png}"
OUTPUT_DIR="${OUTPUT_DIR:-$REPO_ROOT/iso/overlay/kde/airootfs/usr/share/wallpapers/Archmallow/contents/images}"

echo "=== Generating wallpapers from logo ==="
echo "Logo: $LOGO"
echo "Output: $OUTPUT_DIR"

# Check if logo exists
if [ ! -f "$LOGO" ]; then
    echo "ERROR: Logo not found at $LOGO"
    exit 1
fi

mkdir -p "$OUTPUT_DIR"

# Analyze logo: get dimensions, sample background color
echo "Analyzing logo..."
LOGO_INFO=$(magick identify -format "%w %h %[channels]" "$LOGO")
LOGO_WIDTH=$(echo "$LOGO_INFO" | awk '{print $1}')
LOGO_HEIGHT=$(echo "$LOGO_INFO" | awk '{print $2}')
LOGO_CHANNELS=$(echo "$LOGO_INFO" | awk '{print $3}')

echo "Logo dimensions: ${LOGO_WIDTH}x${LOGO_HEIGHT}, channels: $LOGO_CHANNELS"

# Sample background color from corners (should be black)
CORNER_COLOR=$(magick "$LOGO" -crop 1x1+0+0 -format "%[pixel:u.p{0,0}]" info:)
echo "Top-left corner color: $CORNER_COLOR"

# Sample a few more corners to verify uniform background
CORNER_COLORS=(
    "$(magick "$LOGO" -crop 1x1+0+0 -format "%[pixel:u.p{0,0}]" info:)"
    "$(magick "$LOGO" -crop 1x1+$((LOGO_WIDTH-1))+0 -format "%[pixel:u.p{0,0}]" info:)"
    "$(magick "$LOGO" -crop 1x1+0+$((LOGO_HEIGHT-1)) -format "%[pixel:u.p{0,0}]" info:)"
    "$(magick "$LOGO" -crop 1x1+$((LOGO_WIDTH-1))+$((LOGO_HEIGHT-1)) -format "%[pixel:u.p{0,0}]" info:)"
)

echo "All corner colors: ${CORNER_COLORS[*]}"

# Use the most common corner color as background (should be black)
BG_COLOR="#000000"
if [[ "${CORNER_COLORS[0]}" == "${CORNER_COLORS[1]}" && "${CORNER_COLORS[0]}" == "${CORNER_COLORS[2]}" && "${CORNER_COLORS[0]}" == "${CORNER_COLORS[3]}" ]]; then
    # Convert from srgb(r,g,b) format to hex
    if [[ "${CORNER_COLORS[0]}" =~ srgb\(([0-9]+),([0-9]+),([0-9]+)\) ]]; then
        R=${BASH_REMATCH[1]}
        G=${BASH_REMATCH[2]}
        B=${BASH_REMATCH[3]}
        BG_COLOR=$(printf "#%02x%02x%02x" "$R" "$G" "$B")
    fi
fi

echo "Using background color: $BG_COLOR"

# Check if logo has alpha channel
HAS_ALPHA=false
if [[ "$LOGO_CHANNELS" == *"a"* ]] || [[ "$LOGO_CHANNELS" == *"A"* ]]; then
    HAS_ALPHA=true
    echo "Logo has alpha channel"
fi

# Generate wallpapers for each resolution
RESOLUTIONS=(
    "1920x1080"
    "2560x1440"
    "3840x2160"
    "2560x1600"
    "3440x1440"
    "1080x1920"
)

for RES in "${RESOLUTIONS[@]}"; do
    WIDTH=$(echo "$RES" | cut -d'x' -f1)
    HEIGHT=$(echo "$RES" | cut -d'x' -f2)
    OUTPUT_FILE="$OUTPUT_DIR/${RES}.png"

    echo "Generating $RES wallpaper..."

    # Calculate logo size: ~85% of canvas height, max 1.5x upscale
    TARGET_LOGO_HEIGHT=$((HEIGHT * 85 / 100))
    MAX_LOGO_HEIGHT=$((LOGO_HEIGHT * 3 / 2))  # 1.5x upscale max

    if [ "$TARGET_LOGO_HEIGHT" -gt "$MAX_LOGO_HEIGHT" ]; then
        TARGET_LOGO_HEIGHT=$MAX_LOGO_HEIGHT
        echo "  Logo too small for 85% height, capping at 1.5x upscale: ${TARGET_LOGO_HEIGHT}px"
    fi

    # Calculate width maintaining aspect ratio
    TARGET_LOGO_WIDTH=$((TARGET_LOGO_HEIGHT * LOGO_WIDTH / LOGO_HEIGHT))

    # Create canvas with background color, place logo centered
    magick -size "${WIDTH}x${HEIGHT}" "canvas:$BG_COLOR" \
        \( "$LOGO" -resize "${TARGET_LOGO_WIDTH}x${TARGET_LOGO_HEIGHT}" \) \
        -gravity center -composite \
        "$OUTPUT_FILE"

    echo "  Created: $OUTPUT_FILE"
done

# Also create the original square logo as a wallpaper
ORIGINAL_OUTPUT="$OUTPUT_DIR/${LOGO_WIDTH}x${LOGO_HEIGHT}.png"
magick "$LOGO" "$ORIGINAL_OUTPUT"
echo "Created original square: $ORIGINAL_OUTPUT"

# Create metadata.json for KDE wallpaper package
cat > "$REPO_ROOT/iso/overlay/kde/airootfs/usr/share/wallpapers/Archmallow/metadata.json" << EOF
{
    "KPlugin": {
        "Name": "Archmallow",
        "Description": "Archmallow default wallpapers",
        "Authors": [
            {
                "Name": "Archmallow Team",
                "Email": "team@archmallow.org"
            }
        ],
        "Version": "1.0",
        "Website": "https://github.com/archmallow/archmallow",
        "License": "GPL-3.0-or-later"
    },
    "X-KDE-PluginInfo-Name": "Archmallow",
    "X-KDE-PluginInfo-Category": "Wallpaper",
    "X-KDE-PluginInfo-Depends": "",
    "X-KDE-PluginInfo-License": "GPL-3.0-or-later",
    "X-KDE-PluginInfo-EnabledByDefault": true
}
EOF

echo "Created metadata.json"

# List generated wallpapers
echo "=== Generated wallpapers ==="
ls -la "$OUTPUT_DIR"/

echo "=== Wallpaper generation complete ==="