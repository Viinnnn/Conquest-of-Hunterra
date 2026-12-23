s S-LGS
#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd -- "$( dirname -- "${BASH_SOURCE[0]}" )" &> /dev/null && pwd)"
PACK_DIR="$ROOT/Client"
BUILD_DIR="$ROOT/build"

PACK_NAME="Conquest-repo-test-instance"
INSTANCE_ID="Conquest-repo-test-instance"

MRPACK="$BUILD_DIR/$PACK_NAME.mrpack"

# Detect Prism installation
if command -v prismlauncher >/dev/null 2>&1; then
    PRISM=(prismlauncher)
elif command -v flatpak >/dev/null 2>&1; then
    PRISM=(flatpak run org.prismlauncher.PrismLauncher)
else
    echo "ERROR: Prism Launcher not found."
    exit 1
fi

# Make sure the pack is valid
if [[ ! -f "$PACK_DIR/modrinth.index.json" ]]; then
    echo "ERROR: Missing modrinth.index.json"
    exit 1
fi

if [[ ! -d "$PACK_DIR/overrides" ]]; then
    echo "ERROR: Missing overrides directory"
    exit 1
fi

# Make sure the development instance exists
PRISM_DIR="$HOME/.local/share/PrismLauncher/instances/$INSTANCE_ID"

if [[ ! -d "$PRISM_DIR" ]]; then
    PRISM_DIR="$HOME/.var/app/org.prismlauncher.PrismLauncher/data/PrismLauncher/instances/$INSTANCE_ID"
fi

if [[ ! -d "$PRISM_DIR" ]]; then
    echo "ERROR: Development instance not found."
    echo "Create it in Prism and check INSTANCE_ID."
    exit 1
fi

# Build modpack
mkdir -p "$BUILD_DIR"

ZIP_CONTENTS=(modrinth.index.json)

for dir in overrides client-overrides server-overrides; do
    if [[ -d "$PACK_DIR/$dir" ]]; then
        ZIP_CONTENTS+=("$dir")
    fi
done

echo "Building $MRPACK..."

(
    cd "$PACK_DIR"
    zip -qr "$MRPACK" "${ZIP_CONTENTS[@]}"
)

echo "Build complete!"

# Open the existing instance in Prism
echo "Opening development instance..."

"${PRISM[@]}" --show "$INSTANCE_ID"

echo
echo "=================================="
echo "Modpack built successfully!"
echo "File: $MRPACK"
echo "=================================="
echo
echo "In Prism:"
echo "1. Right-click the development instance."
echo "2. Select Edit."
echo "3. Open the Modrinth tab."
echo "4. Select Update From File."
echo "5. Select the generated MRPACK."
echo "6. Wait for the update, then launch."

