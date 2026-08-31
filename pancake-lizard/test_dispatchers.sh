#!/bin/bash

set -e

echo "=== Pancake-Lizard Dispatcher Tests ==="

# Test directory
TEST_HOME="/tmp/pancake-lizard-test-$$"
TEST_CONFIG="$TEST_HOME/.config/pancake-lizard"

# Cleanup function
cleanup() {
    rm -rf "$TEST_HOME"
}
trap cleanup EXIT

# Create test home and config structure
mkdir -p "$TEST_CONFIG/sryup"
mkdir -p "$TEST_CONFIG/batter"
mkdir -p "$TEST_CONFIG/blueberry"
mkdir -p "$TEST_CONFIG/eggy"
mkdir -p "$TEST_CONFIG/eggshell"
mkdir -p "$TEST_CONFIG/pancake"
mkdir -p "$TEST_CONFIG/pancake-lizard"

# Create test scripts that echo their arguments
cat > "$TEST_CONFIG/sryup/sryup.lua" << 'EOF'
#!/usr/bin/env luajit
print("SRYUP_SCRIPT_RUNNING")
for i, v in ipairs(arg) do
    print("ARG[" .. i .. "]=" .. v)
end
os.exit(0)
EOF

cat > "$TEST_CONFIG/batter/batter.lua" << 'EOF'
#!/usr/bin/env luajit
print("BATTER_SCRIPT_RUNNING")
for i, v in ipairs(arg) do
    print("ARG[" .. i .. "]=" .. v)
end
os.exit(0)
EOF

cat > "$TEST_CONFIG/blueberry/blueberry.lua" << 'EOF'
#!/usr/bin/env luajit
print("BLUEBERRY_SCRIPT_RUNNING")
for i, v in ipairs(arg) do
    print("ARG[" .. i .. "]=" .. v)
end
os.exit(0)
EOF

cat > "$TEST_CONFIG/eggy/eggy.lua" << 'EOF'
#!/usr/bin/env luajit
print("EGGY_SCRIPT_RUNNING")
for i, v in ipairs(arg) do
    print("ARG[" .. i .. "]=" .. v)
end
os.exit(0)
EOF

cat > "$TEST_CONFIG/eggshell/eggshell.lua" << 'EOF'
#!/usr/bin/env luajit
print("EGGSHELL_SCRIPT_RUNNING")
for i, v in ipairs(arg) do
    print("ARG[" .. i .. "]=" .. v)
end
os.exit(0)
EOF

cat > "$TEST_CONFIG/pancake/pancake.lua" << 'EOF'
#!/usr/bin/env luajit
print("PANCAKE_SCRIPT_RUNNING")
for i, v in ipairs(arg) do
    print("ARG[" .. i .. "]=" .. v)
end
os.exit(0)
EOF

cat > "$TEST_CONFIG/pancake-lizard/pancake-lizard.lua" << 'EOF'
#!/usr/bin/env luajit
print("PANCAKE_LIZARD_SCRIPT_RUNNING")
for i, v in ipairs(arg) do
    print("ARG[" .. i .. "]=" .. v)
end
os.exit(0)
EOF

chmod +x "$TEST_CONFIG"/*/*.lua

# Test dispatcher path - use installed version if available, else source
if [ -d "/tmp/pancake-test-install/bin" ]; then
    DISPATCHER_DIR="/tmp/pancake-test-install/bin"
else
    DISPATCHER_DIR="$(dirname "$0")/../tools"
fi

echo ""
echo "Test 1: Normal user (using TEST_HOME as home via --home)"
echo "--------------------------------------------------------"

for tool in sryup batter blueberry eggy eggshell pancake pancake-lizard; do
    echo "Testing $tool --home=$TEST_HOME..."
    output=$("$DISPATCHER_DIR/$tool" --home="$TEST_HOME" --foo "hello world" --bar)
    # Convert tool name to uppercase with hyphens replaced by underscores for matching
    tool_upper=$(echo "$tool" | tr 'a-z-' 'A-Z_')
    if echo "$output" | grep -q "${tool_upper}_SCRIPT_RUNNING"; then
        echo "  PASS: Script executed"
    else
        echo "  FAIL: Script not executed"
        echo "  Output: $output"
        exit 1
    fi
    if echo "$output" | grep -q 'ARG\[1\]=--foo'; then
        echo "  PASS: Arguments forwarded correctly"
    else
        echo "  FAIL: Arguments not forwarded correctly"
        echo "  Output: $output"
        exit 1
    fi
done

echo ""
echo "Test 2: Explicit --home with path"
echo "---------------------------------"

output=$("$DISPATCHER_DIR/sryup" --home="$TEST_HOME" --test arg1 "arg with spaces")
if echo "$output" | grep -q 'ARG\[1\]=--test' && echo "$output" | grep -q 'ARG\[2\]=arg1' && echo "$output" | grep -q 'ARG\[3\]=arg with spaces'; then
    echo "  PASS: Complex arguments preserved"
else
    echo "  FAIL: Complex arguments not preserved"
    echo "  Output: $output"
    exit 1
fi

echo ""
echo "Test 3: --help flag"
echo "-------------------"

for tool in sryup batter blueberry eggy eggshell pancake pancake-lizard; do
    output=$("$DISPATCHER_DIR/$tool" --help)
    if echo "$output" | grep -q "Usage: $tool"; then
        echo "  PASS: $tool --help works"
    else
        echo "  FAIL: $tool --help failed"
        echo "  Output: $output"
        exit 1
    fi
done

echo ""
echo "Test 4: Missing configuration script"
echo "------------------------------------"

mkdir -p /tmp/empty-home/.config/pancake-lizard/sryup
output=$("$DISPATCHER_DIR/sryup" --home=/tmp/empty-home 2>&1 || true)
if echo "$output" | grep -q "configuration script not found"; then
    echo "  PASS: Clear error for missing script"
else
    echo "  FAIL: Missing script error not clear"
    echo "  Output: $output"
    exit 1
fi

echo ""
echo "Test 5: Invalid --home path"
echo "---------------------------"

output=$("$DISPATCHER_DIR/sryup" --home=/nonexistent/path 2>&1 || true)
if echo "$output" | grep -q "home directory does not exist"; then
    echo "  PASS: Clear error for invalid home"
else
    echo "  FAIL: Invalid home error not clear"
    echo "  Output: $output"
    exit 1
fi

echo ""
echo "Test 6: Argument boundary preservation with spaces and quotes"
echo "--------------------------------------------------------------"

output=$("$DISPATCHER_DIR/batter" --home="$TEST_HOME" --arg "hello world" --flag)
if echo "$output" | grep -q 'ARG\[1\]=--arg' && echo "$output" | grep -q 'ARG\[2\]=hello world' && echo "$output" | grep -q 'ARG\[3\]=--flag'; then
    echo "  PASS: Argument boundaries preserved"
else
    echo "  FAIL: Argument boundaries not preserved"
    echo "  Output: $output"
    exit 1
fi

echo ""
echo "Test 7: --home with equals syntax"
echo "----------------------------------"

output=$("$DISPATCHER_DIR/blueberry" --home="$TEST_HOME" --test)
if echo "$output" | grep -q "BLUEBERRY_SCRIPT_RUNNING"; then
    echo "  PASS: --home=PATH syntax works"
else
    echo "  FAIL: --home=PATH syntax failed"
    exit 1
fi

echo ""
echo "Test 8: --home with space syntax"
echo "---------------------------------"

output=$("$DISPATCHER_DIR/eggy" --home "$TEST_HOME" --test)
if echo "$output" | grep -q "EGGY_SCRIPT_RUNNING"; then
    echo "  PASS: --home PATH syntax works"
else
    echo "  FAIL: --home PATH syntax failed"
    exit 1
fi

echo ""
echo "Test 9: Double-dash argument separator"
echo "---------------------------------------"

output=$("$DISPATCHER_DIR/eggshell" --home="$TEST_HOME" -- --dash-arg "value")
if echo "$output" | grep -q 'ARG\[1\]=--dash-arg' && echo "$output" | grep -q 'ARG\[2\]=value'; then
    echo "  PASS: Double-dash separator works"
else
    echo "  FAIL: Double-dash separator failed"
    echo "  Output: $output"
    exit 1
fi

echo ""
echo "Test 10: Environment variables set"
echo "-----------------------------------"

cat > "$TEST_CONFIG/sryup/sryup.lua" << 'EOF'
#!/usr/bin/env luajit
print("HOME=" .. (os.getenv("PANCAKE_LIZARD_HOME") or "unset"))
print("TOOL=" .. (os.getenv("PANCAKE_LIZARD_TOOL") or "unset"))
os.exit(0)
EOF

output=$("$DISPATCHER_DIR/sryup" --home="$TEST_HOME")
if echo "$output" | grep -q "HOME=$TEST_HOME" && echo "$output" | grep -q "TOOL=sryup"; then
    echo "  PASS: Environment variables set correctly"
else
    echo "  FAIL: Environment variables not set correctly"
    echo "  Output: $output"
    exit 1
fi

echo ""
echo "=== All tests passed! ==="