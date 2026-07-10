#!/bin/bash

echo "=========================================="
echo "    OpenBlack OS 主题安装器"
echo "=========================================="

OPENBLACK_DIR=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)

echo "[1/3] 安装 GTK 主题..."
mkdir -p /usr/share/themes
cp -r "$OPENBLACK_DIR/themes/OpenBlack-Dark" /usr/share/themes/

echo "[2/3] 安装图标主题..."
if [ ! -d "/usr/share/icons/Papirus-Dark" ]; then
    echo "Installing Papirus-Dark icon theme..."
    apt install -y papirus-icon-theme
fi

echo "[3/3] 安装光标主题..."
if [ ! -d "/usr/share/icons/Breeze" ]; then
    echo "Installing Breeze cursor theme..."
    apt install -y breeze-cursor-theme
fi

echo ""
echo "=========================================="
echo "    主题安装完成!"
echo "=========================================="
