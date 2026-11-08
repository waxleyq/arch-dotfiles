#!/bin/sh

STATE=/tmp/waybar_cava_mode
mode=$(cat "$STATE" 2>/dev/null || printf '1')

# Показывать медиа-кнопки только в режиме 2
[ "$mode" = "2" ] || { printf '\n'; exit 0; }

# Определяем статус воспроизведения
playing=0
for p in $(playerctl -l 2>/dev/null); do
    [ "$p" = "playerctld" ] && continue
    s=$(playerctl -p "$p" status 2>/dev/null || true)
    if [ "$s" = "Playing" ]; then
        playing=1
        break
    fi
done

if [ "$playing" -eq 1 ]; then
    play_icon="⏸"   # пауза
else
    play_icon="▶"   # воспроизведение
fi

# Три иконки в одной строке: prev | play/pause | next
printf '⏮  %s  ⏭\n' "$play_icon"
