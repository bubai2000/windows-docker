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
    ISO_URL="https://oemsoc.download.prss.microsoft.com/dbazure/X23-81951_26100.1742.240906-0331.ge_release_svc_refresh_CLIENT_ENTERPRISES_OEM_x64FRE_en-us.iso_640de540-87c4-427f-be87-e6d53a3a60b4?t=2c3b664b-b119-4088-9db1-ccff72c6d22e&P1=102816950270&P2=601&P3=2&P4=OC448onxqdmdUsBUApAiE8pj1FZ%2bEPTU3%2bC6Quq29MVwMyyDUtR%2fsbiy7RdVoZOHaZRndvzeOOnIwJZ2x3%2bmP6YK9cjJSP41Lvs0SulF4SVyL5C0DdDmiWqh2QW%2bcDPj2Xp%2bMrI9NOeElSBS5kkOWP8Eiyf2VkkQFM3g5vIk3HJVvu5sWo6pFKpFv4lML%2bHaIiTSuwbPMs5xwEQTfScuTKfigNlUZPdHRMp1B3uKLgIA3r0IbRpZgHYMXEwXQ%2fSLMdDNQthpqQvz1PThVkx7ObD55CXgt0GNSAWRfjdURWb8ywWk1gT7ozAgpP%2fKNm56U5nh33WZSuMZIuO1SBM2vw%3d%3d"
    EXPECTED_HASH="4f59662a96fc1da48c1b415d6c369d08af55ddd64e8f1c84e0166d9e50405d7a"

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
    echo "User '$USER_NAME' is already in the docker group."
else
    echo "Adding user '$USER_NAME' to docker group..."
    sudo usermod -aG docker "$USER_NAME"
fi

read -p "You need to log-out and re-login for the changes to take effect: (1 for logout (recommended), 0 for execute as root): " USER_CHOICE

if [ "$USER_CHOICE" == "1" ]; then
    echo "Please log-out, after re-login execute: docker compose -f $COMPOSE_FILE_NAME up -d"
else
    echo "Executing compose as root!"
    sudo docker compose -f "$COMPOSE_FILE_NAME" up -d
fi