#!/bin/bash

STATE_FILE="/tmp/waybar_clock_state"

if [ -f "$STATE_FILE" ]; then
    rm "$STATE_FILE"
else
    touch "$STATE_FILE"
fi

# Отправляем сигнал waybar для обновления
pkill -RTMIN+1 waybar
