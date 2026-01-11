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

## Security Note

**Never commit `config/zai.json`** - it contains your API key!

Use `config/zai.json.example` as a template. Your actual `zai.json` is gitignored.
