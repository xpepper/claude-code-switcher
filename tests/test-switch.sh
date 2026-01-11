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

# Test: switch_mode should fail on invalid JSON
test_invalid_json_rejection() {
    # Setup: create invalid JSON config in the actual config directory
    local config_dir="../config"
    local invalid_config="$config_dir/invalid-test.json"
    local test_dir=$(mktemp -d)
    local settings="$test_dir/settings.json"

    # Create invalid JSON file
    echo "{ invalid json" > "$invalid_config"
    echo '{"test": true}' > "$settings"

    # Execute (should fail gracefully, but currently succeeds)
    output=$(
        CLAUDE_DIR="$test_dir" \
        SETTINGS_FILE="$settings" \
        bash -c "source ../bin/claude-switch && switch_mode invalid-test" 2>&1
    )
    exit_code=$?

    # Currently this will succeed (exit 0) because there's no JSON validation
    # After we add validation, this should fail (exit != 0)
    if [ $exit_code -eq 0 ]; then
        echo "FAIL (TDD): Currently allows invalid JSON - needs implementation"
        rm -f "$invalid_config"
        rm -rf "$test_dir"
        exit 1
    fi

    echo "PASS: Invalid JSON rejected"

    # Cleanup
    rm -f "$invalid_config"
    rm -rf "$test_dir"
}

# Test: switch_mode should create backup
test_backup_creation() {
    # Setup
    local config_dir="../config"
    local test_config="$config_dir/backup-test.json"
    local claude_dir="$HOME/.claude"
    local settings="$claude_dir/settings.json"
    local backup="$claude_dir/settings.json.backup"

    # Backup current settings if they exist
    if [ -f "$settings" ]; then
        cp "$settings" "$settings.test-backup"
    fi

    # Create test settings
    echo '{"test": true}' > "$settings"
    echo '{"new": true}' > "$test_config"

    # Execute
    bash -c "source ../bin/claude-switch && switch_mode backup-test" 2>&1

    # Assert backup exists
    if [ ! -f "$backup" ]; then
        echo "FAIL: Backup not created at $backup"
        rm -f "$test_config"
        rm -f "$backup"
        [ -f "$settings.test-backup" ] && mv "$settings.test-backup" "$settings"
        exit 1
    fi

    # Verify backup contains original content
    if ! grep -q '"test": true' "$backup"; then
        echo "FAIL: Backup doesn't contain original content"
        rm -f "$test_config"
        rm -f "$backup"
        [ -f "$settings.test-backup" ] && mv "$settings.test-backup" "$settings"
        exit 1
    fi

    echo "PASS: Backup created"

    # Cleanup
    rm -f "$test_config"
    rm -f "$backup"
    [ -f "$settings.test-backup" ] && mv "$settings.test-backup" "$settings"
}

# Run tests
test_detect_anthropic_mode
test_detect_zai_mode
test_invalid_json_rejection
test_backup_creation
