# Claude Code Mode Switcher

Quick CLI tool to switch between Anthropic Pro and z.ai fallback modes.

## Setup

1. Run `./install.sh` to install the switcher to `~/bin/claude-switch`
2. The tool will create config files in `~/.claude/` on first use:
   - `~/.claude/settings-anthropic.json` - Anthropic Pro mode (no env overrides)
   - `~/.claude/settings-zai.json` - z.ai fallback mode (with your API key)
3. Edit `~/.claude/settings-zai.json` and add your z.ai API key if needed
4. Restart Claude Code after switching modes

## Usage

```bash
claude-switch anthropic  # Switch to Anthropic Pro mode
claude-switch zai        # Switch to z.ai fallback mode
claude-switch status     # Show current mode
```

## How It Works

The tool switches between two configuration files in your `~/.claude/` directory:

- **Anthropic Pro mode**: Uses Anthropic's official API with no custom overrides
- **z.ai fallback mode**: Routes through z.ai's API endpoint when you hit rate limits

When you switch modes:
1. Your current config is backed up to `~/.claude/settings.json.backup`
2. The selected mode's config is copied to `~/.claude/settings.json`
3. Restart Claude Code to apply the changes

## Security Note

The `~/.claude/settings-zai.json` file contains your API key and lives in your home directory.
This file is **not** in the project repository and will never be committed to git.

## Troubleshooting

### Claude Code won't connect after switching
- Verify the API key in `~/.claude/settings-zai.json` is correct
- Check that settings.json was updated: `cat ~/.claude/settings.json`
- Restart Claude Code completely

### "Command not found" error
- Ensure `~/bin` is in your PATH
- Re-run `./install.sh`
- Try full path: `~/bin/claude-switch status`

### Wrong mode detected
- Check your settings: `cat ~/.claude/settings.json | grep ANTHROPIC`
- Restore from backup if needed: `cp ~/.claude/settings.json.backup ~/.claude/settings.json`
