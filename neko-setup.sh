#!/usr/bin/env bash

set -e

echo "========================================"
echo " Neko Setup Script for Ubuntu"
echo "========================================"

# Ensure script is run as root or via sudo
if [ "$EUID" -ne 0 ]; then
  echo "Please run as root (use sudo)"
  exit 1
fi

echo "[1/6] Updating and upgrading system..."
apt-get update -y
apt-get upgrade -y

echo "[2/6] Installing prerequisites..."
apt-get install -y \
  ca-certificates \
  curl \
  wget \
  gnupg \
  lsb-release

echo "[3/6] Installing Docker (stable channel)..."
if ! command -v docker >/dev/null 2>&1; then
  curl -sSL https://get.docker.com/ | CHANNEL=stable bash
else
  echo "Docker already installed, skipping..."
fi

echo "[4/6] Installing Docker Compose plugin..."
if ! docker compose version >/dev/null 2>&1; then
  apt-get install -y docker-compose-plugin
else
  echo "Docker Compose plugin already installed, skipping..."
fi

echo "[5/6] Downloading Neko docker-compose.yaml..."
NEKO_DIR="/opt/neko"
mkdir -p "$NEKO_DIR"
cd "$NEKO_DIR"

if [ ! -f docker-compose.yaml ]; then
  wget https://raw.githubusercontent.com/m1k1o/neko/master/docker-compose.yaml
else
  echo "docker-compose.yaml already exists, skipping..."
fi

echo "[6/6] Starting Neko..."
docker compose up -d

echo "========================================"
echo " Neko is up and running!"
echo " Location: $NEKO_DIR"
echo " Use 'docker compose logs -f' to view logs"
echo "========================================"
