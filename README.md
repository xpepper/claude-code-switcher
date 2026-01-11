# Claude Code Mode Switcher

Quick CLI tool to switch between Anthropic Pro and z.ai fallback modes.

## Setup

1. Copy `config/zai.json.example` to `config/zai.json` and replace `paste-your-zai-api-key-here` with your actual z.ai API key
2. Run `./install.sh` to install the switcher to `~/bin/claude-switch`
3. Restart Claude Code after switching modes

## Usage

\`\`\`bash
claude-switch anthropic  # Switch to Anthropic Pro mode
claude-switch zai        # Switch to z.ai fallback mode
claude-switch status     # Show current mode
\`\`\`

## Security Note

**Never commit `config/zai.json`** - it contains your API key!

Use `config/zai.json.example` as a template. Your actual `zai.json` is gitignored.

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
