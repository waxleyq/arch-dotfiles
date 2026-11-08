#!/bin/sh

STATE=/tmp/waybar_cava_mode
mode=$(cat "$STATE" 2>/dev/null || printf '1')

# Показывать только в режиме 2
[ "$mode" = "2" ] || { printf '\n'; exit 0; }

# Находим активный плеер (приоритет — Playing)
player=""
for p in $(playerctl -l 2>/dev/null); do
    [ "$p" = "playerctld" ] && continue
    s=$(playerctl -p "$p" status 2>/dev/null || true)
    if [ "$s" = "Playing" ]; then
        player="$p"
        break
    fi
    [ -z "$player" ] && [ -n "$s" ] && player="$p"
done

# Fallback — любой доступный плеер
[ -z "$player" ] && player=$(playerctl -l 2>/dev/null | grep -v '^playerctld$' | head -n 1)

if [ -n "$player" ]; then
    artist=$(playerctl -p "$player" metadata --format '{{artist}}' 2>/dev/null | head -c 40)
    title=$(playerctl -p "$player" metadata --format '{{title}}' 2>/dev/null | head -c 40)

    [ "$(playerctl -p "$player" status 2>/dev/null)" = "Playing" ] && icon="⏸" || icon="▶"

    if [ -n "$artist" ] && [ -n "$title" ]; then
        text="${artist} — ${title}"
    elif [ -n "$title" ]; then
        text="$title"
    elif [ -n "$artist" ]; then
        text="$artist"
    else
        printf '%s\n' "$icon"
        exit 0
    fi

    # Обрезаем под фиксированную ширину пилюли (85px ≈ 8 символов при 13px шрифте)
    if [ "${#text}" -gt 8 ]; then
        text="${text:0:5}..."
    fi

    printf '%s  %s\n' "$icon" "$text"
else
    printf '⏸\n'
fi
