#!/bin/bash

set -e

echo "=========================================="
echo "    OpenBlack OS 安装程序"
echo "    版本: 1.0.0"
echo "    代号: Midnight"
echo "=========================================="

OPENBLACK_DIR=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)

echo ""
echo "[1/6] 配置系统源..."
cp "$OPENBLACK_DIR/config/sources.list" /etc/apt/sources.list
apt update

echo ""
echo "[2/6] 安装核心系统组件..."
apt install -y \
    xfce4 xfce4-goodies \
    lightdm lightdm-gtk-greeter \
    network-manager network-manager-gnome \
    alsa-utils pulseaudio \
    gvfs gvfs-backends \
    xdg-user-dirs \
    xorg \
    sudo

echo ""
echo "[3/6] 安装本土化组件..."
apt install -y \
    locales \
    ttf-wqy-microhei \
    ttf-wqy-zenhei \
    fonts-noto-cjk \
    fonts-noto-color-emoji \
    ibus ibus-pinyin \
    ibus-libpinyin

echo ""
echo "[4/6] 安装应用程序..."
apt install -y \
    firefox-esr \
    thunderbird \
    libreoffice \
    gimp \
    vlc \
    file-roller \
    evince \
    simple-scan \
    gnome-calculator \
    gnome-calendar

echo ""
echo "[5/6] 安装星火应用商店..."
apt install -y wget apt-transport-https
wget -qO - 'https://keyserver.ubuntu.com/pks/lookup?op=get&search=0x6B75A9DB65934936' | gpg --dearmor -o /etc/apt/trusted.gpg.d/spark-store.gpg
cp "$OPENBLACK_DIR/config/spark-store-pin" /etc/apt/preferences.d/spark-store-pin
apt update
apt install -y spark-store

mkdir -p /etc/skel/.config/spark-store
cp "$OPENBLACK_DIR/config/spark-store.conf" /etc/skel/.config/spark-store/config.conf

echo ""
echo "[6/6] 配置系统环境..."

sed -i 's/^# zh_CN.UTF-8 UTF-8$/zh_CN.UTF-8 UTF-8/' /etc/locale.gen
locale-gen
update-locale LANG=zh_CN.UTF-8

cp "$OPENBLACK_DIR/locale/locale.conf" /etc/locale.conf

ln -sf /usr/share/zoneinfo/Asia/Shanghai /etc/localtime

echo "openblack" > /etc/hostname

mkdir -p /etc/fonts/conf.d
cp "$OPENBLACK_DIR/locale/fonts.conf" /etc/fonts/conf.d/60-openblack-fonts.conf

mkdir -p /etc/skel/.fonts
mkdir -p /etc/skel/.config/ibus
cp "$OPENBLACK_DIR/locale/ibus-setup.sh" /etc/skel/.config/ibus/setup.sh
chmod +x /etc/skel/.config/ibus/setup.sh

useradd -m -s /bin/bash openblack || true
usermod -aG sudo openblack

echo ""
echo "请为 openblack 用户设置密码："
while ! passwd openblack; do
    echo "密码设置失败，请重试："
done

groupadd -r autologin 2>/dev/null || true
usermod -aG autologin openblack

mkdir -p /usr/share/backgrounds/openblack
if [ -f "$OPENBLACK_DIR/assets/wallpaper.png" ]; then
    cp "$OPENBLACK_DIR/assets/wallpaper.png" /usr/share/backgrounds/openblack/openblack-wallpaper.png
else
    cp "$OPENBLACK_DIR/assets/wallpaper.svg" /usr/share/backgrounds/openblack/openblack-wallpaper.svg
    ln -sf /usr/share/backgrounds/openblack/openblack-wallpaper.svg /usr/share/backgrounds/openblack/openblack-wallpaper.png
fi

cp "$OPENBLACK_DIR/config/lightdm.conf" /etc/lightdm/lightdm.conf

mkdir -p /etc/skel/.config/xfce4/xfconf/xfce-perchannel-xml
cp "$OPENBLACK_DIR/config/xfce4-settings.xml" /etc/skel/.config/xfce4/xfconf/xfce-perchannel-xml/xfce4-desktop.xml

mkdir -p /etc/skel/.config/xfce4/panel
cp "$OPENBLACK_DIR/config/xfce4-panel.xml" /etc/skel/.config/xfce4/panel/whiskermenu-1.rc

bash "$OPENBLACK_DIR/scripts/theme-installer.sh"

echo ""
echo "=========================================="
echo "    OpenBlack OS 安装完成!"
echo "    重启系统以应用所有更改"
echo "=========================================="
