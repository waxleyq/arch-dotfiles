#!/bin/bash
SOCKET="/run/user/1000/hypr/${HYPRLAND_INSTANCE_SIGNATURE}/.socket.sock"
echo "return hl.dispatch('workspace', $1)" | socat - UNIX-CONNECT:"$SOCKET"
