#!/usr/bin/env node
/**
 * Claude Code Notification Hook - Cross-platform dispatcher
 * Reads Stop hook stdin, filters tool_use, dispatches to platform script
 *
 * Note: "async: true" in settings.json means Claude Code won't block on this hook.
 * No need for detached processes or "start" commands — just exec normally.
 */

const { exec } = require('child_process');
const path = require('path');
const os = require('os');

const HOOKS_DIR = __dirname;

let stdinData = '';
process.stdin.setEncoding('utf8');
process.stdin.on('data', chunk => { stdinData += chunk; });

process.stdin.on('end', () => {
    let projectName = 'unknown';

    if (stdinData.trim()) {
        try {
            const json = JSON.parse(stdinData);

            // Skip if still working (calling tools)
            if (json.stop_reason === 'tool_use') {
                process.exit(0);
            }

            // Extract project name from transcript_path
            if (json.transcript_path) {
                const match = json.transcript_path.match(/projects[/\\]([^/\\]+)[/\\]sessions/);
                if (match) {
                    const sanitized = match[1];
                    const segments = sanitized.split('-').filter(Boolean);
                    if (segments.length > 0) {
                        projectName = segments[segments.length - 1];
                    }
                }
            }
        } catch (e) {
            // JSON parse error, fall through
        }
    }

    // Fallback: use current working directory name
    if (projectName === 'unknown') {
        projectName = path.basename(process.cwd());
    }

    // Dispatch to platform-specific script
    const platform = os.platform();

    if (platform === 'win32') {
        const ps1 = path.join(HOOKS_DIR, 'notify.ps1');
        const cmd = `powershell.exe -NoProfile -ExecutionPolicy Bypass -File "${ps1}" -ProjectName "${projectName}"`;
        exec(cmd, (err) => {
            if (err) process.stderr.write(err.message + '\n');
        });
    } else if (platform === 'darwin') {
        const sh = path.join(HOOKS_DIR, 'notify-mac.sh');
        exec(`bash "${sh}" "${projectName}"`, () => {});
    } else {
        const sh = path.join(HOOKS_DIR, 'notify-linux.sh');
        exec(`bash "${sh}" "${projectName}"`, () => {});
    }

    // Don't call process.exit() — let exec finish naturally.
    // "async: true" in settings.json handles the non-blocking behavior.
});
