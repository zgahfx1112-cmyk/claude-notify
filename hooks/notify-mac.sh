#!/bin/bash
# Claude Code Notification - macOS
PROJECT_NAME="${1:-unknown}"

# 1. Play system sound
afplay /System/Library/Sounds/Glass.aiff 2>/dev/null &

# 2. Show macOS native notification
osascript -e "display notification \"✅ 任务已完成，等待你的下一步指令\" with title \"Claude Code [$PROJECT_NAME]\" sound name \"Glass\"" 2>/dev/null

# 3. Activate terminal window (bounce Dock icon)
osascript <<'EOF' 2>/dev/null
tell application "System Events"
    set appName to ""
    if exists process "iTerm2" then
        set appName to "iTerm2"
    else if exists process "Terminal" then
        set appName to "Terminal"
    else if exists process "Warp" then
        set appName to "Warp"
    end if
    if appName is not "" then
        tell application appName to activate
    end if
end tell
EOF
