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

# Run tests
test_detect_anthropic_mode
test_detect_zai_mode
