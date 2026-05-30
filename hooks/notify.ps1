# Claude Code Notification - Windows
param([string]$ProjectName = 'unknown')

# Flash Claude Code window 3 times
$flasherCode = @'
using System;
using System.Collections.Generic;
using System.Diagnostics;
using System.Runtime.InteropServices;
using System.Text;
using System.Threading;

public static class ClaudeFlasher {
    [DllImport("user32.dll")] static extern bool FlashWindow(IntPtr hWnd, bool bInvert);
    [DllImport("user32.dll")] static extern bool IsWindowVisible(IntPtr hWnd);
    [DllImport("user32.dll")] static extern bool IsIconic(IntPtr hWnd);
    [DllImport("user32.dll")] static extern bool ShowWindow(IntPtr hWnd, int n);
    [DllImport("user32.dll", CharSet=CharSet.Unicode)] static extern int GetWindowText(IntPtr hWnd, StringBuilder sb, int max);
    [DllImport("user32.dll", CharSet=CharSet.Unicode)] static extern int GetWindowTextLength(IntPtr hWnd);
    [DllImport("user32.dll")] static extern uint GetWindowThreadProcessId(IntPtr hWnd, out uint pid);

    delegate bool EnumWindowsProc(IntPtr hWnd, IntPtr lParam);
    [DllImport("user32.dll")] static extern bool EnumWindows(EnumWindowsProc cb, IntPtr lp);

    public static string Flash() {
        var pids = new HashSet<uint>();
        try { foreach (var p in Process.GetProcessesByName("WindowsTerminal")) pids.Add((uint)p.Id); } catch {}
        if (pids.Count == 0) return "no_wt";

        IntPtr target = IntPtr.Zero;
        string info = "";

        EnumWindows(delegate(IntPtr hwnd, IntPtr lParam) {
            uint pid2; GetWindowThreadProcessId(hwnd, out pid2);
            if (!pids.Contains(pid2) || !IsWindowVisible(hwnd)) return true;
            int len = GetWindowTextLength(hwnd);
            if (len <= 0) return true;
            var sb = new StringBuilder(len + 1);
            GetWindowText(hwnd, sb, sb.Capacity);
            string t = sb.ToString();
            if (t.ToLower().Contains("claude")) { target = hwnd; info = t; return false; }
            if (target == IntPtr.Zero && t.Length > 3) { target = hwnd; info = t; }
            return true;
        }, IntPtr.Zero);

        if (target == IntPtr.Zero) return "no_window";
        try {
            if (IsIconic(target)) ShowWindow(target, 9);
            for (int i = 0; i < 3; i++) {
                FlashWindow(target, true);
                Thread.Sleep(500);
                FlashWindow(target, false);
                Thread.Sleep(500);
            }
        } catch {}
        return "flashed:" + info;
    }
}
'@

try {
    if (-not ([System.Management.Automation.PSTypeName]'ClaudeFlasher').Type) {
        Add-Type -TypeDefinition $flasherCode -ErrorAction Stop
    }
    [ClaudeFlasher]::Flash()
} catch {}

# Play system sound
try { [System.Media.SystemSounds]::Asterisk.Play() } catch {}

# Show Windows toast notification (use hex codes for Chinese to avoid encoding issues)
try {
    Add-Type -AssemblyName System.Windows.Forms -ErrorAction Stop
    $notify = New-Object System.Windows.Forms.NotifyIcon
    $notify.Icon = [System.Drawing.SystemIcons]::Information
    $notify.Visible = $true
    $title = 'Claude Code [' + $ProjectName + ']'
    $msg = [char]0x2705 + ' ' + [char]0x4EFB + [char]0x52A1 + [char]0x5DF2 + [char]0x5B8C + [char]0x6210 + [char]0xFF0C + [char]0x7B49 + [char]0x5F85 + [char]0x4F60 + [char]0x7684 + [char]0x4E0B + [char]0x4E00 + [char]0x6B65 + [char]0x6307 + [char]0x4EE4
    $notify.ShowBalloonTip(5000, $title, $msg, [System.Windows.Forms.ToolTipIcon]::Info)
    Start-Sleep -Milliseconds 6000
    $notify.Dispose()
} catch {
    try {
        $wshell = New-Object -ComObject Wscript.Shell
        $done = [char]0x4EFB + [char]0x52A1 + [char]0x5DF2 + [char]0x5B8C + [char]0x6210
        $wshell.Popup('[' + $ProjectName + '] ' + $done, 3, 'Claude Code', 0x40)
    } catch {
        [Console]::Beep(800, 500)
    }
}
