#!/bin/bash

# 配置 IBus 拼音输入法
if command -v ibus-daemon &>/dev/null; then
    ibus-daemon -drx
    ibus write-cache --system 2>/dev/null || true
fi

echo "IBus configuration completed!"
