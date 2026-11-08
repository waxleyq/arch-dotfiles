#!/bin/sh

# flock предотвращает параллельный запуск при быстрых многократных кликах
exec 9>/tmp/waybar_cava_mode.lock
flock 9 || exit 0

STATE=/tmp/waybar_cava_mode
PIDFILE="$HOME/.config/waybar/cava.pid"
mode=$(cat "$STATE" 2>/dev/null || printf '1')

case "$mode" in
    1) mode=2 ;;
    2) mode=3 ;;
    *) mode=1 ;;
esac

printf '%s\n' "$mode" > "$STATE"

pid=$(cat "$PIDFILE" 2>/dev/null)
[ -n "$pid" ] && kill -USR2 "$pid" 2>/dev/null || true

# Будим медиа-модули (signal 9), чтобы waybar перезапустил их exec и они
# показали/скрыли иконки в зависимости от текущего режима
pkill -RTMIN+9 -x waybar 2>/dev/null || true
