#!/bin/sh

action="${1:-play-pause}"
PIDFILE="$HOME/.config/waybar/cava.pid"
players=$(playerctl -l 2>/dev/null)
[ -n "$players" ] || exit 0

player=""
for p in $players; do
    [ "$p" = "playerctld" ] && continue
    status=$(playerctl -p "$p" status 2>/dev/null || true)
    if [ "$status" = "Playing" ]; then
        player="$p"
        break
    fi
    if [ -z "$player" ] && [ -n "$status" ]; then
        player="$p"
    fi
done

[ -n "$player" ] || player=$(printf '%s\n' "$players" | head -n 1)

case "$action" in
    prev) cmd=previous ;;
    next) cmd=next ;;
    *) cmd=play-pause ;;
esac

playerctl -p "$player" "$cmd" >/dev/null 2>&1 || true

# Обновить иконку play/pause в той же пилюле cava (режим 2) без перезагрузки waybar
sleep 0.15
pid=$(cat "$PIDFILE" 2>/dev/null)
[ -n "$pid" ] && kill -USR2 "$pid" 2>/dev/null || true
