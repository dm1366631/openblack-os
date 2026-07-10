#!/bin/bash

echo "=========================================="
echo "    OpenBlack OS 后安装配置"
echo "=========================================="

gsettings set org.xfce.desktop.background picture-uri file:///usr/share/backgrounds/openblack/openblack-wallpaper.png
gsettings set org.xfce.desktop.background picture-options 'zoom'

gsettings set org.xfce.desktop.interface gtk-theme 'OpenBlack-Dark'
gsettings set org.xfce.desktop.interface icon-theme 'Papirus-Dark'
gsettings set org.xfce.desktop.interface cursor-theme 'Breeze'
gsettings set org.xfce.desktop.interface font-name 'Noto Sans CJK SC 11'

gsettings set org.xfce.mousepad.preferences.view font-name 'Noto Sans CJK SC 12'

gsettings set org.xfce.thunar.preferences default-font 'Noto Sans CJK SC 11'

gsettings set org.xfce.xfce4-panel.panel:0 size 40
gsettings set org.xfce.xfce4-panel.panel:0 position 'p=8;x=0;y=0'

gsettings set org.gnome.desktop.input-sources sources "[('ibus', 'libpinyin')]"

echo "后安装配置完成!"
