#!/bin/bash

gsettings set org.gnome.desktop.input-sources sources "[('ibus', 'libpinyin')]"
gsettings set org.gnome.desktop.input-sources xkb-options "['grp:alt_shift_toggle', 'grp_led:scroll']"

ibus-daemon -drx

mkdir -p ~/.config/ibus
cat > ~/.config/ibus/bus <<EOF
[Bus]
Address=unix:abstract=/tmp/dbus-XXXXXX
Socket=/tmp/dbus-XXXXXX
EOF

echo "IBus configuration completed!"
