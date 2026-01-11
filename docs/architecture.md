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
