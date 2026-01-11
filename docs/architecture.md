# Architecture

## Design Decisions

### Why configs in ~/.claude/ instead of the project repo?
- **Separation of concerns**: The tool is code; configs are data
- **Safety**: Developing the tool won't risk breaking your Claude Code setup
- **Simplicity**: One place for all Claude Code settings
- **Privacy**: API keys live in your home directory, never in git

### Why file copies instead of JSON editing?
- **Simplicity**: No need for JSON parsing libraries
- **Safety**: Complete config files, no partial edits
- **Atomic**: Switch is instant, no intermediate states
- **Reversible**: Backup created every time

### Why shell script?
- **No dependencies**: Works on any macOS system
- **Transparent**: Easy to audit and modify
- **Fast**: No runtime overhead

## File Structure

### Project Repository
```
claude-code-switcher/
├── bin/claude-switch      # Main CLI script
├── install.sh             # Installation script
├── tests/test-switch.sh   # Test suite
└── README.md              # Documentation
```

### Your Claude Code Directory (~/.claude/)
```
~/.claude/
├── settings.json                    # Active config (what Claude Code uses)
├── settings-anthropic.json          # Anthropic Pro mode
├── settings-zai.json                # z.ai fallback mode
└── settings.json.backup             # Auto-created backup before each switch
```

## Mode Switching Process

1. Validate source config exists in ~/.claude/
2. Validate JSON syntax
3. Create backup of current ~/.claude/settings.json
4. Copy source config to ~/.claude/settings.json
5. User restarts Claude Code
6. New mode active

## Security Considerations

- API keys stored in user home directory (~/.claude/) - already secure
- Config files never in project repository - can't accidentally commit
- Backups created before every switch - easy rollback
- JSON validation prevents corrupt configs
- Tests use temporary directories - never touch real configs during development
