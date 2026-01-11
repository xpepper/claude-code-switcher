#!/bin/bash

# Change to tests directory to ensure consistent paths
cd "$(dirname "$0")"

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
    # Setup: create a temp directory structure that mimics ~/.claude/
    local test_dir=$(mktemp -d)
    local claude_dir="$test_dir/.claude"
    mkdir -p "$claude_dir"

    local settings="$claude_dir/settings.json"
    local anthropic_config="$claude_dir/settings-anthropic.json"
    local zai_config="$claude_dir/settings-zai.json"

    # Create valid settings and valid zai config
    echo '{"permissions": {"allow": ["Bash"]}}' > "$settings"
    echo '{"env": {"ANTHROPIC_BASE_URL": "https://api.z.ai/api/anthropic"}}' > "$zai_config"

    # Create INVALID anthropic config
    echo "{ invalid json" > "$anthropic_config"

    # Execute (should fail gracefully due to invalid JSON)
    output=$(
        CLAUDE_DIR="$claude_dir" \
        SETTINGS_FILE="$settings" \
        ANTHROPIC_CONFIG="$anthropic_config" \
        ZAI_CONFIG="$zai_config" \
        bash -c "source ../bin/claude-switch && switch_mode anthropic" 2>&1
    )
    exit_code=$?

    # Should fail (exit != 0) because JSON validation exists
    if [ $exit_code -eq 0 ]; then
        echo "FAIL: Invalid JSON was accepted (should have been rejected)"
        rm -rf "$test_dir"
        exit 1
    fi

    # Verify error message mentions invalid JSON
    if ! echo "$output" | grep -q "Invalid JSON"; then
        echo "FAIL: Error message doesn't mention invalid JSON"
        echo "Output: $output"
        rm -rf "$test_dir"
        exit 1
    fi

    echo "PASS: Invalid JSON rejected"

    # Cleanup
    rm -rf "$test_dir"
}

# Test: switch_mode should create backup
test_backup_creation() {
    # Setup: create a temp directory structure that mimics ~/.claude/
    local test_dir=$(mktemp -d)
    local claude_dir="$test_dir/.claude"
    mkdir -p "$claude_dir"

    local settings="$claude_dir/settings.json"
    local anthropic_config="$claude_dir/settings-anthropic.json"
    local zai_config="$claude_dir/settings-zai.json"
    local backup="$claude_dir/settings.json.backup"

    # Create test settings and configs
    echo '{"permissions": {"allow": ["Bash"]}, "original": true}' > "$settings"
    echo '{"permissions": {"allow": ["Bash"]}, "anthropic": true}' > "$anthropic_config"
    echo '{"env": {"ANTHROPIC_BASE_URL": "https://api.z.ai/api/anthropic"}, "zai": true}' > "$zai_config"

    # Execute: switch to anthropic mode
    output=$(
        CLAUDE_DIR="$claude_dir" \
        SETTINGS_FILE="$settings" \
        ANTHROPIC_CONFIG="$anthropic_config" \
        ZAI_CONFIG="$zai_config" \
        bash -c "source ../bin/claude-switch && switch_mode anthropic" 2>&1
    )
    exit_code=$?

    # Should succeed
    if [ $exit_code -ne 0 ]; then
        echo "FAIL: switch_mode failed with exit code $exit_code"
        echo "Output: $output"
        rm -rf "$test_dir"
        exit 1
    fi

    # Assert backup exists
    if [ ! -f "$backup" ]; then
        echo "FAIL: Backup not created at $backup"
        rm -rf "$test_dir"
        exit 1
    fi

    # Verify backup contains original content
    if ! grep -q '"original": true' "$backup"; then
        echo "FAIL: Backup doesn't contain original content"
        echo "Expected to find: \"original\": true"
        echo "Backup contents:"
        cat "$backup"
        rm -rf "$test_dir"
        exit 1
    fi

    # Verify settings.json was updated with anthropic config
    if ! grep -q '"anthropic": true' "$settings"; then
        echo "FAIL: settings.json not updated with new config"
        echo "Settings contents:"
        cat "$settings"
        rm -rf "$test_dir"
        exit 1
    fi

    echo "PASS: Backup created and settings updated"

    # Cleanup
    rm -rf "$test_dir"
}

# Run tests
test_detect_anthropic_mode
test_detect_zai_mode
test_invalid_json_rejection
test_backup_creation
