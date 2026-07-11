#!/bin/bash

echo "=========================================="
echo "    OpenBlack OS 清理脚本"
echo "=========================================="

# 安全守卫：仅在 ISO 构建环境（chroot）中执行
if [ -z "$BUILD_CHROOT" ]; then
    echo "错误：此脚本仅在 ISO 构建环境（chroot）中运行。"
    echo "如需在运行系统上清理，请手动使用 apt clean 和 systemd-tmpfiles。"
    exit 1
fi

echo "[1/2] 清理临时文件..."
find /tmp -mindepth 1 -delete 2>/dev/null || true
find /var/tmp -mindepth 1 -delete 2>/dev/null || true

echo "[2/2] 清理 APT 缓存..."
apt clean

echo ""
echo "=========================================="
echo "    清理完成!"
echo "=========================================="
