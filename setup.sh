#!/usr/bin/env bash

echo "Starting setup..."

ISO_FILE="windows.iso"
EXPECTED_HASH="4f59662a96fc1da48c1b415d6c369d08af55ddd64e8f1c84e0166d9e50405d7a" #Please update your hash according to selected ISO
ACTUAL_HASH=$(sha256sum windows.iso | awk '{print $1}')

if [ ! -f "$ISO_FILE" ] || [ "$ACTUAL_HASH" != "$EXPECTED_HASH" ]; then
    echo "Windows ISO corrupted not found. Starting download..."
    #Please update your link according to selected ISO
    wget "https://oemsoc.download.prss.microsoft.com/dbazure/X23-81951_26100.1742.240906-0331.ge_release_svc_refresh_CLIENT_ENTERPRISES_OEM_x64FRE_en-us.iso_640de540-87c4-427f-be87-e6d53a3a60b4?t=2c3b664b-b119-4088-9db1-ccff72c6d22e&P1=102816950270&P2=601&P3=2&P4=OC448onxqdmdUsBUApAiE8pj1FZ%2bEPTU3%2bC6Quq29MVwMyyDUtR%2fsbiy7RdVoZOHaZRndvzeOOnIwJZ2x3%2bmP6YK9cjJSP41Lvs0SulF4SVyL5C0DdDmiWqh2QW%2bcDPj2Xp%2bMrI9NOeElSBS5kkOWP8Eiyf2VkkQFM3g5vIk3HJVvu5sWo6pFKpFv4lML%2bHaIiTSuwbPMs5xwEQTfScuTKfigNlUZPdHRMp1B3uKLgIA3r0IbRpZgHYMXEwXQ%2fSLMdDNQthpqQvz1PThVkx7ObD55CXgt0GNSAWRfjdURWb8ywWk1gT7ozAgpP%2fKNm56U5nh33WZSuMZIuO1SBM2vw%3d%3d" -O "$ISO_FILE"
else
    echo "Windows ISO already exists. Skipping download."
fi

echo "Installing required dependencies"

echo "Next commands need sudo privilage!"

sudo pacman -S --needed docker docker-compose freerdp

if ! systemctl is-active --quiet docker; then
    echo "Starting Docker..."
    sudo systemctl start docker
fi

docker compose up -d