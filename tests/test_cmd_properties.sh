EBUSCTL="$SCRIPT_DIR/../ebusctl"
FIXTURES="$SCRIPT_DIR/fixtures"

# Mock dbus-send
MOCK_DIR=$(mktemp -d)
cat > "$MOCK_DIR/dbus-send" <<'MOCK'
#!/bin/bash
printf '%s\n' "$@" > "$EBUSCTL_TEST_ARGS"
# If fixture is an error file, write to stderr and exit 1
if head -1 "$EBUSCTL_TEST_FIXTURE" | grep -q '^Error '; then
    cat "$EBUSCTL_TEST_FIXTURE" >&2
    exit 1
fi
cat "$EBUSCTL_TEST_FIXTURE"
MOCK
chmod +x "$MOCK_DIR/dbus-send"

export EBUSCTL_TEST_ARGS="$MOCK_DIR/captured_args.txt"
OLD_PATH="$PATH"
export PATH="$MOCK_DIR:$PATH"

# Test: get-property returns parsed value
export EBUSCTL_TEST_FIXTURE="$FIXTURES/string_property.txt"
result=$(bash "$EBUSCTL" get-property org.mpris.MediaPlayer2.spotify \
    /org/mpris/MediaPlayer2 org.mpris.MediaPlayer2.Player PlaybackStatus)
assert_equal "get-property string" 's "Playing"' "$result"

# Test: get-property translates to Properties.Get call
args=$(cat "$EBUSCTL_TEST_ARGS")
assert_contains "get-property calls Properties.Get" "org.freedesktop.DBus.Properties.Get" "$args"
assert_contains "get-property passes interface" "org.mpris.MediaPlayer2.Player" "$args"
assert_contains "get-property passes property name" "PlaybackStatus" "$args"

# Test: get-property on missing service exits nonzero
export EBUSCTL_TEST_FIXTURE="$FIXTURES/error_not_found.txt"
bash "$EBUSCTL" get-property org.mpris.MediaPlayer2.nonexistent \
    /org/mpris/MediaPlayer2 org.mpris.MediaPlayer2.Player PlaybackStatus 2>/dev/null && _ec=$? || _ec=$?
assert_exit_code "get-property missing service fails" 1 "$_ec"

# Test: get-property with too few args exits nonzero
bash "$EBUSCTL" get-property org.mpris.MediaPlayer2.spotify 2>/dev/null && _ec=$? || _ec=$?
assert_exit_code "get-property too few args fails" 1 "$_ec"

export PATH="$OLD_PATH"
rm -rf "$MOCK_DIR"
