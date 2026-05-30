#!/bin/bash
# Claude Code Notification - Linux
PROJECT_NAME="${1:-unknown}"

# 1. Play system sound
if command -v paplay &> /dev/null; then
    paplay /usr/share/sounds/freedesktop/stereo/message.oga 2>/dev/null &
elif command -v aplay &> /dev/null; then
    aplay /usr/share/sounds/alsa/Front_Center.wav 2>/dev/null &
fi

# 2. Show desktop notification
if command -v notify-send &> /dev/null; then
    notify-send "Claude Code [$PROJECT_NAME]" "✅ 任务已完成，等待你的下一步指令" -i dialog-information -u normal 2>/dev/null
fi

# 3. Activate terminal window (if xdotool or wmctrl available)
if command -v wmctrl &> /dev/null; then
    WID=$(wmctrl -l 2>/dev/null | grep -i "claude" | head -n 1 | awk '{print $1}')
    if [ -n "$WID" ]; then
        wmctrl -i -a "$WID" 2>/dev/null
    fi
elif command -v xdotool &> /dev/null; then
    xdotool search --name "claude" windowactivate 2>/dev/null
fi
