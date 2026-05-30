#!/usr/bin/env node
/**
 * Claude Notify - Automated Installer
 * Cross-platform installation script for claude-notify skill
 */

const fs = require('fs');
const path = require('path');
const os = require('os');
const { execSync } = require('child_process');

const SKILL_NAME = 'claude-notify';
const CLAUDE_HOME = path.join(os.homedir(), '.claude');
const SKILLS_DIR = path.join(CLAUDE_HOME, 'skills');
const SKILL_DIR = path.join(SKILLS_DIR, SKILL_NAME);
const SETTINGS_FILE = path.join(CLAUDE_HOME, 'settings.json');
const SOURCE_DIR = __dirname;

const isUninstall = process.argv.includes('--uninstall') || process.argv.includes('-u');
const isHelp = process.argv.includes('--help') || process.argv.includes('-h');

function printHelp() {
  console.log(`
Claude Notify Installer

Usage:
  node install.js           Install the skill
  node install.js --uninstall   Uninstall the skill
  node install.js --help        Show this help

Features:
  - Cross-platform (Windows/macOS/Linux)
  - Automatically updates settings.json
  - Backs up existing configuration
  - Supports uninstallation
`);
}

function log(msg, type = 'info') {
  const colors = {
    info: '\x1b[36m',
    success: '\x1b[32m',
    error: '\x1b[31m',
    warn: '\x1b[33m',
    reset: '\x1b[0m'
  };
  const color = colors[type] || colors.info;
  console.log(`${color}${msg}${colors.reset}`);
}

function backupFile(filePath) {
  if (fs.existsSync(filePath)) {
    const backupPath = `${filePath}.bak.${Date.now()}`;
    fs.copyFileSync(filePath, backupPath);
    log(`✓ Backed up ${path.basename(filePath)} to ${path.basename(backupPath)}`, 'success');
    return backupPath;
  }
  return null;
}

function copyDir(src, dest) {
  if (!fs.existsSync(dest)) {
    fs.mkdirSync(dest, { recursive: true });
  }

  const entries = fs.readdirSync(src, { withFileTypes: true });
  for (const entry of entries) {
    const srcPath = path.join(src, entry.name);
    const destPath = path.join(dest, entry.name);

    if (entry.isDirectory()) {
      copyDir(srcPath, destPath);
    } else {
      fs.copyFileSync(srcPath, destPath);
    }
  }
}

function setPermissions() {
  const platform = os.platform();
  if (platform === 'win32') {
    return; // No need on Windows
  }

  const hookDir = path.join(SKILL_DIR, 'hooks');
  if (!fs.existsSync(hookDir)) return;

  const files = fs.readdirSync(hookDir);
  for (const file of files) {
    if (file.endsWith('.sh')) {
      const filePath = path.join(hookDir, file);
      try {
        fs.chmodSync(filePath, 0o755);
        log(`✓ Set executable permission: ${file}`, 'success');
      } catch (err) {
        log(`⚠ Failed to set permission for ${file}: ${err.message}`, 'warn');
      }
    }
  }
}

function updateSettings(action = 'add') {
  let settings = {};

  // Read existing settings
  if (fs.existsSync(SETTINGS_FILE)) {
    try {
      const content = fs.readFileSync(SETTINGS_FILE, 'utf8');
      settings = JSON.parse(content);
    } catch (err) {
      log(`⚠ Failed to parse settings.json: ${err.message}`, 'warn');
    }
  }

  // Initialize hooks if not exists
  if (!settings.hooks) {
    settings.hooks = {};
  }

  // Initialize Stop hook array if not exists
  if (!settings.hooks.Stop) {
    settings.hooks.Stop = [];
  }

  // Use forward slashes for cross-platform compatibility
  const hookCommand = `node "${path.join(SKILL_DIR, 'hooks', 'claude-notify-hook.js').replace(/\\/g, '/')}"`;

  const hookGroup = {
    hooks: [{
      command: hookCommand,
      statusMessage: 'Sending notification...',
      timeout: 10,
      type: 'command',
      async: true
    }]
  };

  // Check if hook already exists (search inside nested hooks arrays)
  let existingGroupIndex = -1;
  for (let i = 0; i < settings.hooks.Stop.length; i++) {
    const group = settings.hooks.Stop[i];
    if (group.hooks && group.hooks.some(h => h.command && h.command.includes(SKILL_NAME))) {
      existingGroupIndex = i;
      break;
    }
    // Also check flat format (legacy)
    if (group.command && group.command.includes(SKILL_NAME)) {
      existingGroupIndex = i;
      break;
    }
  }

  if (action === 'add') {
    if (existingGroupIndex === -1) {
      settings.hooks.Stop.push(hookGroup);
      log('✓ Added Stop hook to settings.json', 'success');
    } else {
      settings.hooks.Stop[existingGroupIndex] = hookGroup;
      log('✓ Updated existing Stop hook in settings.json', 'success');
    }
  } else if (action === 'remove') {
    if (existingGroupIndex !== -1) {
      settings.hooks.Stop.splice(existingGroupIndex, 1);
      log('✓ Removed Stop hook from settings.json', 'success');
    } else {
      log('ℹ Stop hook not found in settings.json', 'info');
    }
  }

  // Write settings
  try {
    const content = JSON.stringify(settings, null, 2);
    fs.writeFileSync(SETTINGS_FILE, content, 'utf8');
    log('✓ Saved settings.json', 'success');
  } catch (err) {
    log(`✗ Failed to write settings.json: ${err.message}`, 'error');
    throw err;
  }
}

function install() {
  log('Installing claude-notify skill...', 'info');

  // Check if source files exist
  const hooksSource = path.join(SOURCE_DIR, 'hooks');
  if (!fs.existsSync(hooksSource)) {
    log('✗ Source hooks directory not found', 'error');
    process.exit(1);
  }

  // Create directories
  if (!fs.existsSync(SKILLS_DIR)) {
    fs.mkdirSync(SKILLS_DIR, { recursive: true });
  }

  // Backup existing installation
  if (fs.existsSync(SKILL_DIR)) {
    log('ℹ Existing installation found, backing up...', 'info');
    const backupDir = `${SKILL_DIR}.bak.${Date.now()}`;
    fs.renameSync(SKILL_DIR, backupDir);
    log(`✓ Backed up to ${path.basename(backupDir)}`, 'success');
  }

  // Copy files
  try {
    copyDir(SOURCE_DIR, SKILL_DIR);
    log('✓ Copied skill files', 'success');
  } catch (err) {
    log(`✗ Failed to copy files: ${err.message}`, 'error');
    process.exit(1);
  }

  // Set permissions
  setPermissions();

  // Backup and update settings
  backupFile(SETTINGS_FILE);
  try {
    updateSettings('add');
  } catch (err) {
    log('✗ Failed to update settings', 'error');
    process.exit(1);
  }

  log('\n✅ Installation complete!\n', 'success');
  log('Restart Claude Code or run /hooks to reload configuration.', 'info');
  log(`Skill installed to: ${SKILL_DIR}`, 'info');
}

function uninstall() {
  log('Uninstalling claude-notify skill...', 'info');

  // Remove skill directory
  if (fs.existsSync(SKILL_DIR)) {
    try {
      fs.rmSync(SKILL_DIR, { recursive: true, force: true });
      log('✓ Removed skill directory', 'success');
    } catch (err) {
      log(`✗ Failed to remove skill directory: ${err.message}`, 'error');
    }
  } else {
    log('ℹ Skill directory not found', 'info');
  }

  // Update settings
  if (fs.existsSync(SETTINGS_FILE)) {
    backupFile(SETTINGS_FILE);
    try {
      updateSettings('remove');
    } catch (err) {
      log(`✗ Failed to update settings: ${err.message}`, 'error');
    }
  }

  log('\n✅ Uninstallation complete!\n', 'success');
  log('Restart Claude Code to apply changes.', 'info');
}

// Main
if (isHelp) {
  printHelp();
  process.exit(0);
}

try {
  if (isUninstall) {
    uninstall();
  } else {
    install();
  }
} catch (err) {
  log(`\n✗ ${err.message}`, 'error');
  process.exit(1);
}
