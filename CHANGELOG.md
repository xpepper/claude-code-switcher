# Changelog

## [Unreleased]

### Added
- Mode switching between Anthropic Pro and z.ai
- Automatic backup before switching
- JSON validation for configs
- Status command to show current mode
- Installation script for easy setup
- Config files now live in ~/.claude/ (separation of concerns)

### Changed
- **BREAKING**: Config files moved from project repo to ~/.claude/
  - Old: config/anthropic.json and config/zai.json in project
  - New: ~/.claude/settings-anthropic.json and ~/.claude/settings-zai.json
  - Benefit: Safer development, clearer separation of code and data
- Tests now use temporary directories (never touch real configs)
- Updated documentation to reflect new architecture

### Security
- API keys stored in ~/.claude/ (never in project repository)
- Config files cannot be accidentally committed to git
- Tests isolated from production configs
