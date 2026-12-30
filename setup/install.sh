#!/bin/bash

# Usage: curl -sSL https://raw.githubusercontent.com/Daniel-Gia/raspberry-pi-chromium-kiosk/main/setup/install.sh | sudo bash

set -euo pipefail

REPO_OWNER="Daniel-Gia"
REPO_NAME="raspberry-pi-chromium-kiosk"

# A release tag also becomes the Docker image tag.
REQUESTED_TAG=""
if (( $# > 0 )); then
    if [[ $# != 2 || $1 != --version || ! ${2:-} =~ ^[a-zA-Z0-9_][a-zA-Z0-9_.-]{0,127}$ ]]; then
        echo "Usage: install.sh [--version <release-tag>]" >&2
        exit 2
    fi
    REQUESTED_TAG=$2
fi

# Determine install directory
if [ -n "${SUDO_USER:-}" ]; then
    USER_HOME=$(getent passwd "$SUDO_USER" | cut -d: -f6)
    INSTALL_DIR="$USER_HOME/$REPO_NAME"
else
    INSTALL_DIR="/opt/$REPO_NAME"
fi

echo "Installing to: $INSTALL_DIR"

if [ "$(id -u)" -ne 0 ]; then
    echo "This script must be run as root. Please use sudo."
    exit 1
fi

echo "== Raspberry Pi Chromium Kiosk =="

echo "Installing dependencies..."
apt-get update
apt-get install -y curl tar jq

RELEASES_API="https://api.github.com/repos/$REPO_OWNER/$REPO_NAME/releases"
if [[ -n "$REQUESTED_TAG" ]]; then
    echo "Fetching release $REQUESTED_TAG..."
    RELEASE_DATA=$(curl -fsSL "$RELEASES_API/tags/$REQUESTED_TAG")
else
    echo "Fetching latest release info..."
    RELEASE_DATA=$(curl -fsSL "$RELEASES_API/latest")
fi

DOWNLOAD_URL=$(jq -r '.tarball_url // empty' <<< "$RELEASE_DATA")
RELEASE_TAG=$(jq -r '.tag_name // empty' <<< "$RELEASE_DATA")

if [[ -n "$REQUESTED_TAG" && ( "$RELEASE_TAG" != "$REQUESTED_TAG" || -z "$DOWNLOAD_URL" ) ]]; then
    echo "Could not resolve release $REQUESTED_TAG." >&2
    exit 1
fi

if [ -z "$DOWNLOAD_URL" ]; then
    echo "Warning: Could not find the latest release. Downloading the 'main' branch."
    DOWNLOAD_URL="https://github.com/$REPO_OWNER/$REPO_NAME/archive/refs/heads/main.tar.gz"
    RELEASE_TAG="latest"
fi

echo "Downloading from: $DOWNLOAD_URL"

if [ -d "$INSTALL_DIR" ]; then
    echo "Updating existing installation in $INSTALL_DIR; preserving data and configuration."
fi
mkdir -p "$INSTALL_DIR"

echo "Downloading and extracting..."
curl -fL "$DOWNLOAD_URL" | tar -xz -C "$INSTALL_DIR" --strip-components=1

echo "Configuring Docker image version in env..."
touch "$INSTALL_DIR/.env"
sed -i '/^IMAGE_TAG=/d' "$INSTALL_DIR/.env"
if [ -n "$RELEASE_TAG" ] && [ "$RELEASE_TAG" != "null" ]; then
    echo "IMAGE_TAG=$RELEASE_TAG" >> "$INSTALL_DIR/.env"
    echo "Pinned Docker image to: $RELEASE_TAG"
else
    echo "IMAGE_TAG=latest" >> "$INSTALL_DIR/.env"
    echo "Pinned Docker image to: latest"
fi

echo "Running setup script..."
cd "$INSTALL_DIR"
chmod +x setup/setup.sh
./setup/setup.sh

echo ""
echo "Install completed."
echo "The project is installed in: $INSTALL_DIR"
echo "After reboot, open http://<pi-ip> and create your admin login."
echo "run \"sudo reboot\" to start the kiosk browser."
