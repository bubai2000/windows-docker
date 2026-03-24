#!/usr/bin/env bash

COMPOSE_FILE_NAME="compose.windows.yaml"
CONTAINER_NAME="windows"
RDP_HOST="localhost"

echo "Checking Docker service..."

if ! systemctl is-active --quiet docker; then
    echo "Starting Docker..."
    sudo systemctl start docker
fi

echo "Checking container status..."

if ! docker ps --format '{{.Names}}' | grep -q "^${CONTAINER_NAME}$"; then
    echo "Starting container ${CONTAINER_NAME}..."
    docker compose -f "$COMPOSE_FILE_NAME" up -d
    echo "Waiting 10 seconds for system bootup"
    sleep 10
fi

echo "Connecting via RDP..."

xfreerdp3 /v:${RDP_HOST} /u:Docker /p:admin /dynamic-resolution /sound /microphone /clipboard /scale:140 /drive:hotplug,/run/media/${USER} +home-drive

echo "-----------------------------------"
echo "Session ended."
echo "-----------------------------------"

echo "Do you want to stop the container and Docker service?"
echo
echo "1: Stop Windows container only"
echo "2: Stop Windows container and Docker"
echo "Any other key: Exit"

read -p "=>" USER_CHOICE

case "$USER_CHOICE" in
    1)
        echo "Stopping container..."
        docker stop "${CONTAINER_NAME}"
        echo "Container stopped. Goodbye!"
        ;;
    2)
        echo "Stopping container..."
        docker stop "${CONTAINER_NAME}"

        echo "Next commands need sudo privilege!"
        sudo systemctl stop docker
        sudo systemctl stop docker.socket

        echo "Docker and container stopped. Goodbye!"
        ;;
    *)
        echo "Exiting without stopping services."
        ;;
esac