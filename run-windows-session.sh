#!/usr/bin/env bash

COMPOSE_FILE_NAME="compose.windows.yaml"
CONTAINER_NAME="windows"
RDP_HOST="localhost"
RDP_PORT="3389"

echo "Checking Docker service..."

if ! systemctl is-active --quiet docker; then
    echo "Starting Docker..."
    sudo systemctl start docker
fi

echo "Checking container status..."

if ! docker ps --format '{{.Names}}' | grep -q "^${CONTAINER_NAME}$"; then
    echo "Starting container ${CONTAINER_NAME}..."
    docker compose -f "$COMPOSE_FILE_NAME" up -d
fi

echo "Connecting via RDP..."

xfreerdp3 /v:${RDP_HOST} /u:Docker /p:admin /dynamic-resolution /sound /microphone +home-drive

echo "-----------------------------------"
echo "Session ended."
echo "-----------------------------------"

read -p "Do you want to stop the container and Docker service? (1 for Yes, 0 for Exit): " USER_CHOICE

if [ "$USER_CHOICE" == "1" ]; then
    echo "Cleaning up..."
    docker stop ${CONTAINER_NAME}
    echo "Next commands need sudo privilage!"
    sudo systemctl stop docker
    sudo systemctl stop docker.socket
    echo "Services stopped. Goodbye!"
else
    echo "Exiting without stopping services."
fi