#!/bin/bash

set -e

echo "=========================================="
echo "    OpenBlack OS ISO 构建脚本"
echo "=========================================="

OPENBLACK_DIR=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
WORK_DIR=$(mktemp -d)
ISO_DIR="$WORK_DIR/iso"
BOOT_DIR="$ISO_DIR/boot"
EFI_DIR="$ISO_DIR/EFI"

echo "[1/5] 创建ISO目录结构..."
mkdir -p "$BOOT/grub" "$EFI/boot" "$ISO_DIR/live"

echo "[2/5] 准备系统文件..."
cp -r "$OPENBLACK_DIR" "$ISO_DIR/openblack-os"

echo "[3/5] 创建GRUB配置..."
cat > "$BOOT_DIR/grub/grub.cfg" <<EOF
set default="0"
set timeout="5"

menuentry "OpenBlack OS Live" {
    linux /live/vmlinuz boot=live components quiet splash
    initrd /live/initrd.img
}

menuentry "OpenBlack OS Live (Safe Mode)" {
    linux /live/vmlinuz boot=live components nomodeset
    initrd /live/initrd.img
}

menuentry "OpenBlack OS Installer" {
    linux /live/vmlinuz boot=live components quiet splash installer
    initrd /live/initrd.img
}
EOF

cat > "$EFI_DIR/boot/grub.cfg" <<EOF
set default="0"
set timeout="5"

menuentry "OpenBlack OS Live" {
    linux /live/vmlinuz boot=live components quiet splash
    initrd /live/initrd.img
}

menuentry "OpenBlack OS Installer" {
    linux /live/vmlinuz boot=live components quiet splash installer
    initrd /live/initrd.img
}
EOF

echo "[4/5] 创建ISO文件..."
if command -v xorriso &> /dev/null; then
    xorriso -as mkisofs \
        -o "$OPENBLACK_DIR/openblack-os.iso" \
        -isohybrid-mbr /usr/lib/grub/i386-pc/boot_hybrid.img \
        -c boot/boot.cat \
        -b boot/grub/i386-pc/core.img \
        -no-emul-boot \
        -boot-load-size 4 \
        -boot-info-table \
        -eltorito-alt-boot \
        -e EFI/boot/grubx64.efi \
        -no-emul-boot \
        "$ISO_DIR"
else
    echo "xorriso not found, using genisoimage..."
    genisoimage -o "$OPENBLACK_DIR/openblack-os.iso" \
        -b boot/grub/i386-pc/core.img \
        -no-emul-boot \
        -boot-load-size 4 \
        -boot-info-table \
        -R -J -V "OPENBLACK_OS" \
        "$ISO_DIR"
fi

echo "[5/5] 清理临时文件..."
rm -rf "$WORK_DIR"

echo ""
echo "=========================================="
echo "    ISO 构建完成!"
echo "    文件位置: $OPENBLACK_DIR/openblack-os.iso"
echo "=========================================="
