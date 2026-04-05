#!/bin/bash

INSTALL_DIR="/usr/local/bin"
SCRIPTS=(
    openvpn-check
    openvpn-killswitch
    openvpn-nord-connect
)

if [ "$EUID" -ne 0 ]; then
    echo "Error: run as root (use sudo)"
    exit 1
fi

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"

for script in "${SCRIPTS[@]}"; do
    src="$SCRIPT_DIR/$script"
    dst="$INSTALL_DIR/$script"

    if [ ! -f "$src" ]; then
        echo "Warning: $src not found, skipping"
        continue
    fi

    install -m 755 "$src" "$dst"
    echo "Installed: $dst"
done

echo "Done."
