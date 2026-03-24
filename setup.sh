#!/usr/bin/env bash

echo "Starting setup..."

USER_NAME="${USER}"

echo "Select setup type:"
echo "1) Windows"
echo "2) macOS"
read -p "Enter your choice (1 or 2): " SETUP_CHOICE

if [ "$SETUP_CHOICE" == "1" ]; then
    echo "Windows setup selected"

    ISO_FILE="windows.iso"
    # Please update your link and hash according to selected ISO
    ISO_URL="https://excellmedia.dl.sourceforge.net/project/tiny-11-releases/Tiny11-Pro-25H2/Tiny11-25H2-English-Pro-2026-03-15.iso?viasf=1"
    EXPECTED_HASH="b2a96f743fc541f76973c4bd9e7e073be7dd681335544129bea379d3a202911c"

    ACTUAL_HASH=""
    if [ -f "$ISO_FILE" ]; then
        ACTUAL_HASH=$(sha256sum "$ISO_FILE" | awk '{print $1}')
    fi

    if [ ! -f "$ISO_FILE" ] || [ "$ACTUAL_HASH" != "$EXPECTED_HASH" ]; then
        echo "Windows ISO missing or corrupted. Starting download..."
        wget "$ISO_URL" -O "$ISO_FILE"
    else
        echo "Windows ISO already exists and is valid. Skipping download."
    fi

    COMPOSE_FILE_NAME="compose.windows.yaml"

elif [ "$SETUP_CHOICE" == "2" ]; then
    echo "macOS setup selected"

    # macOS specific setup can go here (if needed)
    COMPOSE_FILE_NAME="compose.macos.yaml"

else
    echo "Invalid choice. Exiting..."
    exit 1
fi

echo "Installing required dependencies"
echo "Next commands need sudo privilege!"

sudo pacman -S --needed docker docker-compose freerdp

if ! systemctl is-active --quiet docker; then
    echo "Starting Docker..."
    sudo systemctl start docker
fi

if id -nG "$USER_NAME" | grep -qw "docker"; then
    echo "User '$USER_NAME' is already in the docker group. Proceeding with installation."
    docker compose -f "$COMPOSE_FILE_NAME" up -d
else
    echo "Adding user '$USER_NAME' to docker group..."
    sudo usermod -aG docker "$USER_NAME"
    read -p "You need to log-out (or preferably reboot) and re-login for the changes to take effect: (1 for logout (recommended), 0 for execute as root): " USER_CHOICE
    if [ "$USER_CHOICE" == "1" ]; then
        echo "Please log-out, after re-login execute: docker compose -f $COMPOSE_FILE_NAME up -d"
    else
        echo "Executing compose as root!"
        sudo docker compose -f "$COMPOSE_FILE_NAME" up -d
    fi
fi