---
name: claude-notify
description: 当 Claude Code 完成任务时，自动发送系统通知、播放提示音并闪烁终端窗口（跨平台支持）
---

# Claude Code 任务完成通知（跨平台）

当 Claude Code 完成任务或暂停等待输入时，自动发送系统通知、播放提示音并闪烁终端窗口。

## 特性

- 🔔 **Toast 通知**：显示项目名，一目了然
- 🔊 **系统提示音**：任务完成即响铃
- ✨ **窗口闪烁**：Claude Code 窗口标题栏闪烁 3 次
- 🎯 **智能过滤**：自动识别 `stop_reason`，Claude 还在调用工具时**不会**误触发
- 🌍 **跨平台**：Windows / macOS / Linux 均支持

## 文件结构

```
claude-notify/
├── skill.md                      # 本文档
└── hooks/
    ├── claude-notify-hook.js     # Node.js 跨平台调度器（核心）
    ├── notify.ps1                # Windows 通知脚本
    ├── notify-mac.sh             # macOS 通知脚本
    └── notify-linux.sh           # Linux 通知脚本
```

## 安装步骤（3 步完成）

### 第 1 步：复制 Skill 到全局目录

**Windows（PowerShell）：**
```powershell
Copy-Item -Recurse "D:\skill\claude-notify" "$env:USERPROFILE\.claude\skills\claude-notify"
```

**macOS / Linux：**
```bash
cp -r /path/to/claude-notify ~/.claude/skills/claude-notify
chmod +x ~/.claude/skills/claude-notify/hooks/notify-mac.sh
chmod +x ~/.claude/skills/claude-notify/hooks/notify-linux.sh
```

### 第 2 步：在 settings.json 中注册 Stop Hook

编辑 `~/.claude/settings.json`，在 `hooks` 中添加 `Stop` 配置：

```json
{
  "hooks": {
    "Stop": [
      {
        "hooks": [
          {
            "type": "command",
            "command": "node \"C:/Users/你的用户名/.claude/skills/claude-notify/hooks/claude-notify-hook.js\"",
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

> **注意**：`command` 路径中的用户名替换为你的实际用户名。  
> **macOS/Linux 用户**使用：`"command": "node ~/.claude/skills/claude-notify/hooks/claude-notify-hook.js"`

如果你已有其他 Hook（如 SessionStart），只需把 `Stop` 数组**追加**到现有的 `hooks` 对象中，不要覆盖已有配置。

### 第 3 步：重新加载配置

在 Claude Code 中输入 `/hooks` 打开 Hook 管理菜单，或直接重启 Claude Code。

## 验证安装

手动测试通知是否正常：

```bash
echo '{"stop_reason":"end_turn","transcript_path":"C:/Users/你的用户名/.claude/projects/test-project/sessions/test.jsonl"}' | node ~/.claude/skills/claude-notify/hooks/claude-notify-hook.js
```

如果一切正常，你应该能听到提示音、看到窗口闪烁 3 次、以及右下角弹出通知。

## 工作原理

```
Claude Code 完成回复
       ↓
触发 Stop Hook
       ↓
claude-notify-hook.js 读取 stdin JSON
       ↓
stop_reason == "tool_use" ? → 跳过（还在工作中）
stop_reason == "end_turn" ? → 继续
       ↓
从 transcript_path 提取项目名
       ↓
分发到平台脚本（notify.ps1 / notify-mac.sh / notify-linux.sh）
       ↓
🔊 播放提示音 + ✨ 闪烁窗口 + 🔔 弹出通知
```

## 各平台依赖

| 平台 | 依赖 | 说明 |
|------|------|------|
| **Windows** | PowerShell 5.1+ | Windows 10/11 自带，无需额外安装 |
| **macOS** | osascript | 系统自带，零依赖 |
| **Linux** | `notify-send` + `paplay` | 大部分桌面发行版已预装 |

**Linux 用户**如未安装：
```bash
# Ubuntu/Debian
sudo apt install libnotify-bin pulseaudio-utils

# Fedora
sudo dnf install libnotify pulseaudio-utils

# Arch
sudo pacman -S libnotify pulseaudio
```

## 自定义

### 修改通知文案

编辑对应平台的脚本：
- **Windows**: `hooks/notify.ps1` 中的 `$msg` 变量
- **macOS**: `hooks/notify-mac.sh` 中的 `display notification` 文本
- **Linux**: `hooks/notify-linux.sh` 中的 `notify-send` 文本

### 修改闪烁次数

编辑 `hooks/notify.ps1`（Windows）或对应平台脚本中的循环次数。

### 关闭声音

注释掉对应脚本中的声音播放代码行即可。

## 卸载

1. 从 `~/.claude/settings.json` 的 `hooks.Stop` 中删除 claude-notify 相关配置
2. 删除 Skill 目录：
   ```bash
   # Windows
   Remove-Item -Recurse "$env:USERPROFILE\.claude\skills\claude-notify"
   
   # macOS/Linux
   rm -rf ~/.claude/skills/claude-notify
   ```

## 常见问题

**Q: 通知一直显示 "unknown" 项目名？**  
A: 确保 `transcript_path` 格式正确，或者检查 `~/.claude/projects/` 目录下是否有对应的项目文件夹。

**Q: 窗口没有闪烁？**  
A: Windows 下需要 Claude Code 窗口标题中包含 "claude" 关键词（默认就有）。

**Q: 还在调用工具时也弹通知？**  
A: 检查 `settings.json` 中的 Hook 配置是否正确，确保 `claude-notify-hook.js` 能读取 stdin。

**Q: Linux 下没有通知？**  
A: 确认已安装 `notify-send`：`which notify-send`，如未安装请参考上方依赖表。