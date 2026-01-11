# Claude Code Mode Switcher Implementation Plan

> **For Claude:** REQUIRED SUB-SKILL: Use superpowers:executing-plans to implement this plan task-by-task.

**Goal:** Build a simple, safe CLI tool to quickly switch between Anthropic Pro and z.ai fallback modes for Claude Code on macOS.

**Architecture:** A shell script that safely symlinks different settings.json configurations. Uses separate config files for each mode, validates before switching, and provides clear feedback. The script lives in ~/bin/ for easy PATH access.

**Tech Stack:** POSIX shell (sh/bash), macOS-standard utilities (ln, rm, cat), git for version control

---

## Task 1: Create Project Structure and Config Files

**Files:**
- Create: `config/anthropic.json`
- Create: `config/zai.json`
- Create: `bin/claude-switch`
- Create: `tests/test-switch.sh`

**Step 1: Create config directory**

```bash
mkdir -p config bin tests
```

**Step 2: Write Anthropic mode config (no env overrides)**

Create `config/anthropic.json`:
```json
{
  "permissions": {
    "allow": [
      "Bash",
      "Skill(superpowers:using-superpowers)"
    ],
    "defaultMode": "default"
  },
  "enabledPlugins": {
    "perplexity@perplexity-mcp-server": true,
    "superpowers@superpowers-marketplace": true,
    "episodic-memory@superpowers-marketplace": true,
    "dev-browser@dev-browser-marketplace": false,
    "context7@claude-plugins-official": true
  }
}
```

**Step 3: Write z.ai mode config (with env overrides)**

Create `config/zai.json`:
```json
{
  "env": {
    "ANTHROPIC_AUTH_TOKEN": "YOUR_ZAI_API_KEY_HERE",
    "ANTHROPIC_BASE_URL": "https://api.z.ai/api/anthropic",
    "API_TIMEOUT_MS": "3000000"
  },
  "permissions": {
    "allow": [
      "Bash",
      "Skill(superpowers:using-superpowers)"
    ],
    "defaultMode": "default"
  },
  "enabledPlugins": {
    "perplexity@perplexity-mcp-server": true,
    "superpowers@superpowers-marketplace": true,
    "episodic-memory@superpowers-marketplace": true,
    "dev-browser@dev-browser-marketplace": false,
    "context7@claude-plugins-official": true
  }
}
```

**Step 4: Document setup requirements**

Create `README.md`:
```markdown
# Claude Code Mode Switcher

Quick CLI tool to switch between Anthropic Pro and z.ai fallback modes.

## Setup

1. Edit `config/zai.json` and replace `YOUR_ZAI_API_KEY_HERE` with your actual z.ai API key
2. Run `./install.sh` to install the switcher to `~/bin/claude-switch`
3. Restart Claude Code after switching modes

## Usage

\`\`\`bash
claude-switch anthropic  # Switch to Anthropic Pro mode
claude-switch zai        # Switch to z.ai fallback mode
claude-switch status     # Show current mode
\`\`\`
```

**Step 5: Commit**

```bash
git add config/ README.md
git commit -m "feat: add config files and documentation"
```

---

## Task 2: Write the Main Switcher Script

**Files:**
- Create: `bin/claude-switch`
- Test: `tests/test-switch.sh`

**Step 1: Write failing test for current mode detection**

Create `tests/test-switch.sh`:
```bash
#!/bin/bash

# Test: detect_current_mode should identify anthropic mode
test_detect_anthropic_mode() {
    # Setup: create temporary settings without env
    local test_dir=$(mktemp -d)
    local settings="$test_dir/settings.json"
    cat > "$settings" << 'EOF'
{
  "permissions": {
    "allow": ["Bash"]
  }
}
EOF

    # Execute
    source ../bin/claude-switch
    local mode=$(detect_current_mode "$settings")

    # Assert
    if [ "$mode" != "anthropic" ]; then
        echo "FAIL: Expected 'anthropic', got '$mode'"
        exit 1
    fi
    echo "PASS: Detected anthropic mode"

    # Cleanup
    rm -rf "$test_dir"
}

# Run test
test_detect_anthropic_mode
```

**Step 2: Run test to verify it fails**

```bash
chmod +x tests/test-switch.sh
cd tests
./test-switch.sh
```

Expected: FAIL with "detect_current_mode: command not found"

**Step 3: Implement detect_current_mode function**

Create `bin/claude-switch`:
```bash
#!/bin/bash

# ABOUTME: Claude Code mode switcher
# ABOUTME: Switches between Anthropic Pro and z.ai fallback modes

CLAUDE_DIR="$HOME/.claude"
SETTINGS_FILE="$CLAUDE_DIR/settings.json"
CONFIG_DIR="$(dirname "$0")/../config"

detect_current_mode() {
    local settings="$1"

    if grep -q '"ANTHROPIC_BASE_URL"' "$settings" 2>/dev/null; then
        echo "zai"
    else
        echo "anthropic"
    fi
}

show_status() {
    if [ ! -f "$SETTINGS_FILE" ]; then
        echo "Error: $SETTINGS_FILE not found"
        exit 1
    fi

    local mode=$(detect_current_mode "$SETTINGS_FILE")
    echo "Current mode: $mode"
}

switch_mode() {
    local target_mode="$1"
    local source_config="$CONFIG_DIR/${target_mode}.json"

    # Validate source config exists
    if [ ! -f "$source_config" ]; then
        echo "Error: Config file not found: $source_config"
        exit 1
    fi

    # Validate settings.json exists
    if [ ! -f "$SETTINGS_FILE" ]; then
        echo "Error: $SETTINGS_FILE not found"
        exit 1
    fi

    # Backup current settings
    local backup="$CLAUDE_DIR/settings.json.backup"
    cp "$SETTINGS_FILE" "$backup"

    # Switch configs
    cp "$source_config" "$SETTINGS_FILE"

    echo "Switched to $target_mode mode"
    echo "Backup saved to: $backup"
    echo "Restart Claude Code to apply changes"
}

# Main CLI
case "${1:-}" in
    anthropic|zai)
        switch_mode "$1"
        ;;
    status)
        show_status
        ;;
    *)
        echo "Usage: $0 {anthropic|zai|status}"
        exit 1
        ;;
esac
```

**Step 4: Run test to verify it passes**

```bash
cd tests
./test-switch.sh
```

Expected: PASS

**Step 5: Write additional failing test for zai mode detection**

Add to `tests/test-switch.sh`:
```bash
# Test: detect_current_mode should identify zai mode
test_detect_zai_mode() {
    # Setup: create temporary settings with env
    local test_dir=$(mktemp -d)
    local settings="$test_dir/settings.json"
    cat > "$settings" << 'EOF'
{
  "env": {
    "ANTHROPIC_BASE_URL": "https://api.z.ai/api/anthropic"
  }
}
EOF

    # Execute
    source ../bin/claude-switch
    local mode=$(detect_current_mode "$settings")

    # Assert
    if [ "$mode" != "zai" ]; then
        echo "FAIL: Expected 'zai', got '$mode'"
        exit 1
    fi
    echo "PASS: Detected zai mode"

    # Cleanup
    rm -rf "$test_dir"
}

test_detect_zai_mode
```

**Step 6: Run test to verify it passes**

```bash
cd tests
./test-switch.sh
```

Expected: PASS

**Step 7: Commit**

```bash
git add bin/ tests/
git commit -m "feat: implement mode detection and switching logic"
```

---

## Task 3: Add Installation Script

**Files:**
- Create: `install.sh`
- Test: Manual verification

**Step 1: Write install.sh**

```bash
#!/bin/bash

# ABOUTME: Installation script for Claude Code mode switcher
# ABOUTME: Installs claude-switch to ~/bin/

set -e

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
BIN_DIR="$HOME/bin"
TARGET="$BIN_DIR/claude-switch"
SOURCE="$SCRIPT_DIR/bin/claude-switch"

# Create bin directory if it doesn't exist
if [ ! -d "$BIN_DIR" ]; then
    echo "Creating $BIN_DIR..."
    mkdir -p "$BIN_DIR"
fi

# Copy script
echo "Installing claude-switch to $TARGET..."
cp "$SOURCE" "$TARGET"
chmod +x "$TARGET"

# Check if ~/bin is in PATH
if echo ":$PATH:" | grep -q ":$BIN_DIR:"; then
    echo "✓ Installation complete!"
    echo "  Run 'claude-switch status' to verify"
else
    echo "✓ Installation complete!"
    echo "  WARNING: $BIN_DIR is not in your PATH"
    echo "  Add this to your shell profile (~/.zshrc or ~/.bashrc):"
    echo "    export PATH=\"\$HOME/bin:\$PATH\""
fi
```

**Step 2: Test installation script**

```bash
chmod +x install.sh
./install.sh
```

Expected: Success message

**Step 3: Verify script is executable**

```bash
which claude-switch
claude-switch status
```

Expected: Shows current mode

**Step 4: Commit**

```bash
git add install.sh
git commit -m "feat: add installation script"
```

---

## Task 4: Add Safety Validation and Error Handling

**Files:**
- Modify: `bin/claude-switch`
- Test: `tests/test-switch.sh`

**Step 1: Write failing test for invalid config validation**

Add to `tests/test-switch.sh`:
```bash
# Test: switch_mode should fail on invalid JSON
test_invalid_json_rejection() {
    # Setup: create invalid JSON config
    local test_dir=$(mktemp -d)
    local config="$test_dir/invalid.json"
    echo "{ invalid json" > "$config"

    # Execute (should fail gracefully)
    if source ../bin/claude-switch && switch_mode "invalid" 2>/dev/null; then
        echo "FAIL: Should have rejected invalid config"
        exit 1
    fi
    echo "PASS: Invalid JSON rejected"

    # Cleanup
    rm -rf "$test_dir"
}

test_invalid_json_rejection
```

**Step 2: Run test to verify it fails**

```bash
cd tests
./test-switch.sh
```

Expected: FAIL (currently doesn't validate JSON)

**Step 3: Add JSON validation to switch_mode**

Modify `bin/claude-switch`, add before copying:
```bash
switch_mode() {
    local target_mode="$1"
    local source_config="$CONFIG_DIR/${target_mode}.json"

    # Validate source config exists
    if [ ! -f "$source_config" ]; then
        echo "Error: Config file not found: $source_config"
        exit 1
    fi

    # Validate JSON syntax
    if ! python3 -m json.tool "$source_config" > /dev/null 2>&1; then
        echo "Error: Invalid JSON in $source_config"
        exit 1
    fi

    # Validate settings.json exists
    if [ ! -f "$SETTINGS_FILE" ]; then
        echo "Error: $SETTINGS_FILE not found"
        exit 1
    fi

    # Backup current settings
    local backup="$CLAUDE_DIR/settings.json.backup"
    cp "$SETTINGS_FILE" "$backup"

    # Switch configs
    cp "$source_config" "$SETTINGS_FILE"

    echo "Switched to $target_mode mode"
    echo "Backup saved to: $backup"
    echo "Restart Claude Code to apply changes"
}
```

**Step 4: Run test to verify it passes**

```bash
cd tests
./test-switch.sh
```

Expected: PASS

**Step 5: Write failing test for backup creation**

Add to `tests/test-switch.sh`:
```bash
# Test: switch_mode should create backup
test_backup_creation() {
    # Setup
    local test_dir=$(mktemp -d)
    local settings="$test_dir/settings.json"
    local config="$test_dir/config.json"
    echo '{"test": true}' > "$settings"
    echo '{"new": true}' > "$config"

    # Execute (mock the paths)
    CLAUDE_DIR="$test_dir" SETTINGS_FILE="$settings" CONFIG_DIR="$test_dir" \
        source ../bin/claude-switch && switch_mode "config"

    # Assert backup exists
    if [ ! -f "$test_dir/settings.json.backup" ]; then
        echo "FAIL: Backup not created"
        exit 1
    fi
    echo "PASS: Backup created"

    # Cleanup
    rm -rf "$test_dir"
}

test_backup_creation
```

**Step 6: Run test to verify it passes**

```bash
cd tests
./test-switch.sh
```

Expected: PASS

**Step 7: Commit**

```bash
git add bin/claude-switch tests/test-switch.sh
git commit -m "feat: add JSON validation and backup verification"
```

---

## Task 5: Add .gitignore and Final Polish

**Files:**
- Create: `.gitignore`
- Create: `CHANGELOG.md`

**Step 1: Create .gitignore**

```bash
# Config files with API keys
config/zai.json

# Test artifacts
tests/tmp/
*.backup

# OS files
.DS_Store
```

**Step 2: Create example config**

```bash
cp config/zai.json config/zai.json.example
```

Edit `config/zai.json.example` and replace the API key with a placeholder comment:
```json
{
  "env": {
    "ANTHROPIC_AUTH_TOKEN": "paste-your-zai-api-key-here",
    "ANTHROPIC_BASE_URL": "https://api.z.ai/api/anthropic",
    "API_TIMEOUT_MS": "3000000"
  },
  ...
}
```

**Step 3: Update README with security note**

Add to `README.md`:
```markdown
## Security Note

**Never commit `config/zai.json`** - it contains your API key!

Use `config/zai.json.example` as a template. Your actual `zai.json` is gitignored.
```

**Step 4: Create CHANGELOG.md**

```markdown
# Changelog

## [Unreleased]

### Added
- Mode switching between Anthropic Pro and z.ai
- Automatic backup before switching
- JSON validation for configs
- Status command to show current mode
- Installation script for easy setup

### Security
- API keys in config files are gitignored
```

**Step 5: Commit**

```bash
git add .gitignore config/zai.json.example CHANGELOG.md README.md
git commit -m "feat: add gitignore and example config for security"
```

---

## Task 6: Integration Testing (Manual)

**Files:**
- Test: Manual verification with real Claude Code

**Step 1: Test anthropic mode switch**

```bash
claude-switch anthropic
cat ~/.claude/settings.json | grep -q "ANTHROPIC_BASE_URL" && echo "FAIL" || echo "PASS"
```

Expected: No ANTHROPIC_BASE_URL in settings

**Step 2: Test zai mode switch**

```bash
# First, ensure your API key is in config/zai.json
claude-switch zai
cat ~/.claude/settings.json | grep "ANTHROPIC_BASE_URL"
```

Expected: Shows z.ai base URL

**Step 3: Test status command**

```bash
claude-switch status
```

Expected: Shows current mode correctly

**Step 4: Test backup creation**

```bash
claude-switch anthropic
ls -la ~/.claude/settings.json.backup
```

Expected: Backup file exists

**Step 5: Verify Claude Code works**

Restart Claude Code and verify it connects successfully in both modes.

**Step 6: Document any issues**

If any tests fail, document in `tests/notes.md` and fix before proceeding.

**Step 7: Commit**

```bash
git add .
git commit -m "test: complete manual integration testing"
```

---

## Task 7: Final Documentation

**Files:**
- Create: `docs/architecture.md`
- Update: `README.md`

**Step 1: Write architecture documentation**

Create `docs/architecture.md`:
```markdown
# Architecture

## Design Decisions

### Why symlinks/copies instead of editing?
- **Simplicity**: No need for JSON parsing libraries
- **Safety**: Complete config files, no partial edits
- **Atomic**: Switch is instant, no intermediate states
- **Reversible**: Backup created every time

### Why shell script?
- **No dependencies**: Works on any macOS system
- **Transparent**: Easy to audit and modify
- **Fast**: No runtime overhead

## File Structure

```
claude-code-switcher/
├── bin/claude-switch      # Main CLI script
├── config/
│   ├── anthropic.json     # Anthropic Pro mode config
│   └── zai.json           # z.ai fallback mode config (gitignored)
├── install.sh             # Installation script
├── tests/test-switch.sh   # Test suite
└── README.md
```

## Mode Switching Process

1. Validate source config exists and is valid JSON
2. Create backup of current settings.json
3. Copy source config to settings.json
4. User restarts Claude Code
5. New mode active

## Security Considerations

- API keys stored in user home directory (already secure)
- Config files gitignored to prevent accidental commits
- Backups created before every switch
- JSON validation prevents corrupt configs
```

**Step 2: Update README with troubleshooting section**

Add to `README.md`:
```markdown
## Troubleshooting

### Claude Code won't connect after switching
- Verify the API key in `config/zai.json` is correct
- Check that settings.json was updated: `cat ~/.claude/settings.json`
- Restart Claude Code completely

### "Command not found" error
- Ensure `~/bin` is in your PATH
- Re-run `./install.sh`
- Try full path: `~/bin/claude-switch status`

### Wrong mode detected
- Check your settings.json: `cat ~/.claude/settings.json | grep ANTHROPIC`
- Restore from backup if needed: `cp ~/.claude/settings.json.backup ~/.claude/settings.json`
```

**Step 3: Commit**

```bash
git add docs/ README.md
git commit -m "docs: complete architecture and troubleshooting docs"
```

---

## Success Criteria

✓ Switch between modes in < 5 seconds
✓ Zero third-party dependencies
✓ Safe (backups, validation, error handling)
✓ Clear feedback on current mode
✓ Works on standard macOS installation
✓ API keys never committed to git
✓ Simple shell script (easy to audit/modify)

---

## Future Enhancements (Out of Scope)

- Auto-detect rate limits and suggest switching
- Integration with Claude Code plugins
- GUI wrapper
- Windows/Linux support
- Multiple fallback providers
