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

echo "[1/7] 检查构建依赖..."
for dep in xorriso grub-mkimage grub-pc-bin grub-efi-amd64-bin mksquashfs; do
    if ! dpkg -l "$dep" &>/dev/null; then
        echo "安装构建依赖: $dep"
        apt install -y "$dep"
    fi
done

echo "[2/7] 创建ISO目录结构..."
mkdir -p "$BOOT_DIR/grub/i386-pc" "$EFI_DIR/boot" "$ISO_DIR/live"

echo "[3/7] 准备系统文件..."
cp -r "$OPENBLACK_DIR" "$ISO_DIR/openblack-os"

echo "[4/7] 生成GRUB引导镜像..."
grub-mkimage -p /boot/grub \
    -o "$BOOT_DIR/grub/i386-pc/core.img" \
    -O i386-pc-eltorito \
    biosdisk iso9660 ls cat help normal configfile reboot halt search part_msdos fat ext2

cp /usr/lib/grub/i386-pc/boot.img "$BOOT_DIR/grub/i386-pc/boot.img"
cp /usr/lib/grub/i386-pc/cdboot.img "$BOOT_DIR/grub/i386-pc/cdboot.img" 2>/dev/null || true

grub-mkimage -p /EFI/boot \
    -o "$EFI_DIR/boot/grubx64.efi" \
    -O x86_64-efi \
    ls cat help normal configfile reboot halt search part_msdos fat ext2 iso9660

echo "[5/7] 创建GRUB配置..."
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

echo "[6/7] 创建ISO文件..."
if [ -f /usr/lib/grub/i386-pc/boot_hybrid.img ]; then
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
        -isohybrid-gpt-hfsplus \
        "$ISO_DIR"
else
    echo "警告: boot_hybrid.img 未找到，使用基础模式构建..."
    xorriso -as mkisofs \
        -o "$OPENBLACK_DIR/openblack-os.iso" \
        -c boot/boot.cat \
        -b boot/grub/i386-pc/core.img \
        -no-emul-boot \
        -boot-load-size 4 \
        -boot-info-table \
        -eltorito-alt-boot \
        -e EFI/boot/grubx64.efi \
        -no-emul-boot \
        "$ISO_DIR"
fi

echo "[7/7] 清理临时文件..."
rm -rf "$WORK_DIR"

echo ""
echo "=========================================="
echo "    ISO 构建完成!"
echo "    文件位置: $OPENBLACK_DIR/openblack-os.iso"
echo "=========================================="
