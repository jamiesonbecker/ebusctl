EBUSCTL="$SCRIPT_DIR/../ebusctl"
FIXTURES="$SCRIPT_DIR/fixtures"

# Mock dbus-send that captures its arguments
MOCK_DIR=$(mktemp -d)
cat > "$MOCK_DIR/dbus-send" <<'MOCK'
#!/bin/bash
# Save args for verification
printf '%s\n' "$@" > "$EBUSCTL_TEST_ARGS"
cat "$EBUSCTL_TEST_FIXTURE"
MOCK
chmod +x "$MOCK_DIR/dbus-send"

export EBUSCTL_TEST_FIXTURE="$FIXTURES/call_no_return.txt"
export EBUSCTL_TEST_ARGS="$MOCK_DIR/captured_args.txt"
OLD_PATH="$PATH"
export PATH="$MOCK_DIR:$PATH"

# Test: void call (like PlayPause) produces no output
result=$(bash "$EBUSCTL" call org.mpris.MediaPlayer2.spotify \
    /org/mpris/MediaPlayer2 org.mpris.MediaPlayer2.Player PlayPause)
assert_equal "void call produces no output" "" "$result"

# Test: verify dbus-send received correct arguments
args=$(cat "$EBUSCTL_TEST_ARGS")
assert_contains "call passes --dest" "--dest=org.mpris.MediaPlayer2.spotify" "$args"
assert_contains "call passes object path" "/org/mpris/MediaPlayer2" "$args"
assert_contains "call passes interface.method" "org.mpris.MediaPlayer2.Player.PlayPause" "$args"

# Test: call with return value uses parser
export EBUSCTL_TEST_FIXTURE="$FIXTURES/string_property.txt"
result=$(bash "$EBUSCTL" call org.freedesktop.DBus /org/freedesktop/DBus \
    org.freedesktop.DBus GetNameOwner s "org.mpris.MediaPlayer2.spotify")
args=$(cat "$EBUSCTL_TEST_ARGS")
assert_contains "call with args passes string type" "string:org.mpris.MediaPlayer2.spotify" "$args"

# Test: too few args exits nonzero
bash "$EBUSCTL" call org.mpris.MediaPlayer2.spotify 2>/dev/null && _ec=$? || _ec=$?
assert_exit_code "call too few args fails" 1 $_ec

# Test: input validation rejects shell metacharacters in service name
bash "$EBUSCTL" call 'org.mpris;rm -rf /' /path iface Method 2>/dev/null && _ec=$? || _ec=$?
assert_exit_code "call rejects metacharacters in service" 1 $_ec

export PATH="$OLD_PATH"
rm -rf "$MOCK_DIR"
