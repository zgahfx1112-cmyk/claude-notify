# Claude Notify Skill

A cross-platform notification skill for Claude Code that alerts you when tasks complete or pause for input.

## Features

- 🔔 **System Notifications**: Native toast notifications on Windows, macOS, and Linux
- 🔊 **Sound Alerts**: Optional sound notification when Claude Code finishes
- ✨ **Window Flashing**: Flashes the Claude Code window 3 times to attract attention (Windows)
- 🎯 **Smart Filtering**: Only notifies when Claude actually stops, not when calling tools
- 🌍 **Cross-Platform**: Works on Windows, macOS, and Linux
- 🎨 **Customizable**: Edit notification text, sounds, and behavior

## Quick Install

### Windows (PowerShell)

```powershell
irm https://raw.githubusercontent.com/zgahfx1112-cmyk/claude-notify/main/install.ps1 | iex
```

### macOS/Linux (Bash)

```bash
bash <(curl -fsSL https://raw.githubusercontent.com/zgahfx1112-cmyk/claude-notify/main/install.sh)
```

### Universal (Node.js)

```bash
git clone https://github.com/zgahfx1112-cmyk/claude-notify.git
cd claude-notify
node install.js
```

## Manual Installation

1. Clone this repository:
   ```bash
   git clone https://github.com/zgahfx1112-cmyk/claude-notify.git ~/.claude/skills/claude-notify
   ```

2. Set permissions (Linux/macOS only):
   ```bash
   chmod +x ~/.claude/skills/claude-notify/hooks/*.sh
   ```

3. Add the Stop hook to `~/.claude/settings.json`:
   ```json
   {
     "hooks": {
       "Stop": [
         {
           "type": "command",
           "command": "node ~/.claude/skills/claude-notify/hooks/claude-notify-hook.js",
           "timeout": 5
         }
       ]
     }
   }
   ```

4. Restart Claude Code or run `/hooks` to reload

## How It Works

When Claude Code completes a response, it triggers the `Stop` hook. The hook:

1. Reads session information from stdin
2. Checks if Claude is still working (calling tools) or has finished
3. If finished, extracts the project name from the session path
4. Triggers platform-specific notifications:
   - **Windows**: Plays system sound, shows toast notification, flashes window
   - **macOS**: Uses `osascript` for notifications and sound
   - **Linux**: Uses `notify-send` and `paplay` (if available)

## Configuration

### Disable Sound

Edit the platform-specific script in `~/.claude/skills/claude-notify/hooks/`:

- **Windows**: `notify.ps1` - Comment out the `PlaySound()` line
- **macOS**: `notify-mac.sh` - Comment out the `afplay` line
- **Linux**: `notify-linux.sh` - Comment out the `paplay` line

### Change Notification Text

Edit the same scripts and modify the notification message text.

### Adjust Window Flashing (Windows)

Edit `notify.ps1` and change the flash count in the `FlashWindow` loop.

## Uninstall

```bash
node ~/.claude/skills/claude-notify/install.js --uninstall
```

Or manually:

1. Remove the skill directory:
   ```bash
   rm -rf ~/.claude/skills/claude-notify
   ```

2. Remove the Stop hook from `~/.claude/settings.json`

3. Restart Claude Code

## Platform-Specific Notes

### Windows

- Uses PowerShell for notifications
- Requires Windows 10 or later for toast notifications
- Window flashing uses Win32 API

### macOS

- Uses native `osascript` (AppleScript) for notifications
- Sound uses `afplay` with system sounds from `/System/Library/Sounds/`
- No additional dependencies required

### Linux

- Requires `notify-send` (from `libnotify-bin`)
- Sound requires `paplay` (PulseAudio) or `aplay` (ALSA)
- Install dependencies:
  ```bash
  # Ubuntu/Debian
  sudo apt install libnotify-bin pulseaudio-utils
  
  # Fedora
  sudo dnf install libnotify pulseaudio-utils
  
  # Arch
  sudo pacman -S libnotify pulseaudio
  ```

## Troubleshooting

### Notifications not showing

1. Check if the hook is registered:
   ```bash
   cat ~/.claude/settings.json | grep -A 5 "Stop"
   ```

2. Test the hook manually:
   ```bash
   echo '{"stop_reason":"end_turn"}' | node ~/.claude/skills/claude-notify/hooks/claude-notify-hook.js
   ```

3. Check permissions (Linux/macOS):
   ```bash
   ls -la ~/.claude/skills/claude-notify/hooks/*.sh
   ```

### Sound not playing

- **Windows**: Check system volume and notification settings
- **macOS**: Ensure system sounds are enabled in System Preferences
- **Linux**: Verify PulseAudio/ALSA is running and `paplay`/`aplay` is installed

### Window not flashing (Windows)

- Ensure you're using Windows Terminal
- Check that window flashing is enabled in Windows settings

## Development

To modify and test locally:

1. Edit files in `~/.claude/skills/claude-notify/`
2. Test the hook:
   ```bash
   echo '{"stop_reason":"end_turn"}' | node ~/.claude/skills/claude-notify/hooks/claude-notify-hook.js
   ```
3. Restart Claude Code to apply changes

## Contributing

Contributions are welcome! Please:

1. Fork the repository
2. Create a feature branch
3. Test your changes on all platforms
4. Submit a pull request

## License

MIT License - see [LICENSE](LICENSE) file for details

## Author

Created by zgahfx1112-cmyk

## Support

For issues and questions, please open an issue on [GitHub](https://github.com/zgahfx1112-cmyk/claude-notify/issues).
