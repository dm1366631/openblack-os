#!/bin/bash

echo "=========================================="
echo "    OpenBlack OS 后安装配置"
echo "=========================================="

WALLPAPER="/usr/share/backgrounds/openblack/openblack-wallpaper.png"

# --- 壁纸 ---
xfconf-query -c xfce4-desktop -p /backdrop/screen0/monitor0/workspace0/last-image -s "$WALLPAPER" -n -t string
xfconf-query -c xfce4-desktop -p /backdrop/screen0/monitor0/workspace0/image-style -s 5 -n -t int

# --- GTK 主题 / 图标 / 字体 ---
xfconf-query -c xsettings -p /Net/ThemeName -s "OpenBlack-Dark" -n -t string
xfconf-query -c xsettings -p /Net/IconThemeName -s "Papirus-Dark" -n -t string
xfconf-query -c xsettings -p /Gtk/CursorThemeName -s "Breeze" -n -t string
xfconf-query -c xsettings -p /Gtk/FontName -s "Noto Sans CJK SC 10" -n -t string
xfconf-query -c xsettings -p /Gtk/MonospaceFontName -s "Noto Sans Mono CJK SC 10" -n -t string

# --- Thunar 文件管理器字体 ---
xfconf-query -c xfce4-settings-editor -p /last-image -s "$WALLPAPER" -n -t string 2>/dev/null || true

# --- 面板尺寸 ---
xfconf-query -c xfce4-panel -p /panels/panel-0/size -s 40 -n -t int 2>/dev/null || true

# --- IBus 输入法 ---
if command -v ibus-daemon &>/dev/null; then
    ibus write-cache --system 2>/dev/null || true
fi

echo "后安装配置完成!"
