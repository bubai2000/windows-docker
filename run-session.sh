#!/usr/bin/env bash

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
    docker start ${CONTAINER_NAME} >/dev/null
    echo "Gracefully waiting 30 seconds"
    sleep 30
fi

echo "Waiting for RDP to become available..."

while ! nc -z ${RDP_HOST} ${RDP_PORT}; do   
  echo "RDP is not ready yet... retrying in 2 seconds"
  sleep 2
done

echo "Connecting via RDP..."

xfreerdp3 /v:${RDP_HOST} /u:Docker /p:admin /f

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