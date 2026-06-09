# Claude Notify Skill

Claude Code 跨平台任务完成通知技能 —— 当任务完成或暂停等待输入时，自动发送系统通知、播放提示音并闪烁终端窗口。

## 特性

- 🔔 **系统通知**：Windows / macOS / Linux 原生 Toast 通知
- 🔊 **提示音**：任务完成时播放系统提示音
- ✨ **窗口闪烁**：Claude Code 窗口标题栏闪烁 3 次吸引注意力（Windows）
- 🎯 **智能过滤**：仅在 Claude 真正停止时触发，调用工具期间不会误触发
- 🌍 **跨平台**：支持 Windows、macOS 和 Linux
- 🎨 **可自定义**：通知文案、声音、行为均可修改

## 一键安装

### Windows（PowerShell）

```powershell
irm https://raw.githubusercontent.com/zgahfx1112-cmyk/claude-notify/main/install.ps1 | iex
```

### macOS / Linux（Bash）

```bash
bash <(curl -fsSL https://raw.githubusercontent.com/zgahfx1112-cmyk/claude-notify/main/install.sh)
```

### 通用安装（Node.js）

```bash
git clone https://github.com/zgahfx1112-cmyk/claude-notify.git
cd claude-notify
node install.js
```

## 手动安装

1. 克隆仓库：
   ```bash
   git clone https://github.com/zgahfx1112-cmyk/claude-notify.git ~/.claude/skills/claude-notify
   ```

2. 设置权限（仅 Linux / macOS）：
   ```bash
   chmod +x ~/.claude/skills/claude-notify/hooks/*.sh
   ```

3. 在 `~/.claude/settings.json` 中注册 Stop Hook：
   ```json
   {
     "hooks": {
       "Stop": [
         {
           "hooks": [
             {
               "type": "command",
               "command": "node ~/.claude/skills/claude-notify/hooks/claude-notify-hook.js",
               "statusMessage": "Sending notification...",
               "timeout": 10,
               "async": true
             }
           ]
         }
       ]
     }
   }
   ```

   > **Windows 用户**注意：`command` 路径需使用正斜杠，并替换为你的实际用户名：
   > `"command": "node C:/Users/你的用户名/.claude/skills/claude-notify/hooks/claude-notify-hook.js"`

   > 如果已有其他 Hook（如 SessionStart），只需把 `Stop` 数组**追加**到现有的 `hooks` 对象中，不要覆盖已有配置。

4. 重启 Claude Code 或执行 `/hooks` 重新加载配置

## 工作原理

当 Claude Code 完成回复时，会触发 `Stop` Hook。Hook 的执行流程如下：

1. 从 stdin 读取会话信息
2. 检查 Claude 是仍在工作（调用工具）还是已完成
3. 如果已完成，从会话路径中提取项目名称
4. 根据平台分发通知：
   - **Windows**：播放系统声音 → 弹出 Toast 通知 → 闪烁窗口 3 次
   - **macOS**：通过 `osascript` 发送通知和声音
   - **Linux**：通过 `notify-send` 和 `paplay` 发送通知和声音

## 配置

### 关闭声音

编辑 `~/.claude/skills/claude-notify/hooks/` 下对应平台的脚本：

- **Windows**：`notify.ps1` — 注释掉声音播放代码
- **macOS**：`notify-mac.sh` — 注释掉 `afplay` 行
- **Linux**：`notify-linux.sh` — 注释掉 `paplay` 行

### 修改通知文案

编辑对应平台的脚本，修改通知消息文本即可。

### 调整窗口闪烁次数（Windows）

编辑 `notify.ps1`，修改 `FlashWindow` 循环中的闪烁次数。

## 卸载

```bash
node ~/.claude/skills/claude-notify/install.js --uninstall
```

或手动卸载：

1. 删除 Skill 目录：
   ```bash
   rm -rf ~/.claude/skills/claude-notify
   ```

2. 从 `~/.claude/settings.json` 中移除 Stop Hook 配置

3. 重启 Claude Code

## 各平台说明

### Windows

- 使用 PowerShell 实现通知
- 需要 Windows 10 及以上版本才能使用 Toast 通知
- 窗口闪烁使用 Win32 API（`FlashWindow`）

### macOS

- 使用系统自带的 `osascript`（AppleScript）发送通知
- 声音使用 `afplay` 播放 `/System/Library/Sounds/` 下的系统音效
- 无需额外依赖

### Linux

- 需要 `notify-send`（来自 `libnotify-bin`）
- 声音需要 `paplay`（PulseAudio）或 `aplay`（ALSA）
- 安装依赖：
  ```bash
  # Ubuntu / Debian
  sudo apt install libnotify-bin pulseaudio-utils

  # Fedora
  sudo dnf install libnotify pulseaudio-utils

  # Arch
  sudo pacman -S libnotify pulseaudio
  ```

## 常见问题

### 通知不弹出

1. 检查 Hook 是否已注册：
   ```bash
   cat ~/.claude/settings.json | grep -A 5 "Stop"
   ```

2. 手动测试 Hook：
   ```bash
   echo '{"stop_reason":"end_turn"}' | node ~/.claude/skills/claude-notify/hooks/claude-notify-hook.js
   ```

3. 检查脚本权限（Linux / macOS）：
   ```bash
   ls -la ~/.claude/skills/claude-notify/hooks/*.sh
   ```

### 没有声音

- **Windows**：检查系统音量和通知设置
- **macOS**：确保「系统偏好设置」中已启用系统声音
- **Linux**：确认 PulseAudio / ALSA 正在运行，且已安装 `paplay` / `aplay`

### 窗口不闪烁（Windows）

- 确保使用的是 Windows Terminal
- 检查 Windows 设置中是否启用了窗口闪烁

## 开发调试

修改和本地测试：

1. 编辑 `~/.claude/skills/claude-notify/` 中的文件
2. 测试 Hook：
   ```bash
   echo '{"stop_reason":"end_turn"}' | node ~/.claude/skills/claude-notify/hooks/claude-notify-hook.js
   ```
3. 重启 Claude Code 使修改生效

## 贡献

欢迎贡献代码！请遵循以下流程：

1. Fork 本仓库
2. 创建功能分支
3. 在所有平台上测试你的修改
4. 提交 Pull Request

## 许可证

MIT License — 详见 [LICENSE](LICENSE) 文件

## 作者

由 zgahfx1112-cmyk 创建

## 支持

如有问题，请在 [GitHub](https://github.com/zgahfx1112-cmyk/claude-notify/issues) 上提交 Issue。
