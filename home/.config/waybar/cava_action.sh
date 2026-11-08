#!/bin/sh

STATE=/tmp/waybar_cava_mode
PIDFILE="$HOME/.config/waybar/cava.pid"
mode=$(cat "$STATE" 2>/dev/null || printf '1')

if [ "$mode" = "1" ]; then
    # В режиме эквалайзера — пауза/продолжение самой cava
    pid=$(cat "$PIDFILE" 2>/dev/null)
    [ -n "$pid" ] && kill -USR1 "$pid" 2>/dev/null || true
elif [ "$mode" = "2" ]; then
    # В режиме мультимедиа клики обрабатываются отдельными кнопками prev/play/next
    :
else
    # Режим 3 — скрыто, ничего не делаем
    :
fi
