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

for script in "${SCRIPTS[@]}"; do
    dst="$INSTALL_DIR/$script"

    if [ ! -f "$dst" ]; then
        echo "Not installed: $dst, skipping"
        continue
    fi

    rm "$dst"
    echo "Removed: $dst"
done

echo "Done."
