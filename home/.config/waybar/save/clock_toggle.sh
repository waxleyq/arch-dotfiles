#!/bin/bash

# Файл для хранения состояния
STATE_FILE="/tmp/waybar_clock_state"

# Проверяем состояние
if [ -f "$STATE_FILE" ]; then
    # Если файл существует - показываем дату
    echo "{\"text\":\"$(date '+%d.%m.%Y')\", \"alt\":\"date\", \"tooltip\":\"$(date '+%A, %d %B %Y %H:%M:%S')\"}"
else
    # Если файла нет - показываем время
    echo "{\"text\":\"$(date '+%H:%M:%S')\", \"alt\":\"time\", \"tooltip\":\"$(date '+%A, %d %B %Y %H:%M:%S')\"}"
fi
