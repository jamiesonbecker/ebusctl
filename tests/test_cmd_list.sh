EBUSCTL="$SCRIPT_DIR/../ebusctl"
FIXTURES="$SCRIPT_DIR/fixtures"

# We need to mock dbus-send. Create a fake dbus-send that returns our fixture.
MOCK_DIR=$(mktemp -d)
cat > "$MOCK_DIR/dbus-send" <<'MOCK'
#!/bin/bash
cat "$EBUSCTL_TEST_FIXTURE"
MOCK
chmod +x "$MOCK_DIR/dbus-send"

export EBUSCTL_TEST_FIXTURE="$FIXTURES/list_names.txt"
OLD_PATH="$PATH"
export PATH="$MOCK_DIR:$PATH"

# Test: list --acquired shows non-unique names only
result=$(bash "$EBUSCTL" list --acquired)
assert_contains "list acquired has spotify" "org.mpris.MediaPlayer2.spotify" "$result"
assert_contains "list acquired has firefox" "org.mpris.MediaPlayer2.firefox" "$result"
assert_contains "list acquired has dbus" "org.freedesktop.DBus" "$result"

# Unique names should NOT appear in --acquired
if [[ "$result" == *":1.1"* ]]; then
    assert_equal "list acquired excludes unique names" "should not contain :1.1" "but it does"
else
    assert_equal "list acquired excludes unique names" "ok" "ok"
fi

# Test: list --unique shows only unique names
result=$(bash "$EBUSCTL" list --unique)
assert_contains "list unique has :1.1" ":1.1" "$result"
assert_contains "list unique has :1.23" ":1.23" "$result"

# Acquired names should NOT appear in --unique
if [[ "$result" == *"org.freedesktop.DBus"* ]]; then
    assert_equal "list unique excludes acquired names" "should not contain acquired" "but it does"
else
    assert_equal "list unique excludes acquired names" "ok" "ok"
fi

# Test: list with no flags shows all
result=$(bash "$EBUSCTL" list)
assert_contains "list all has spotify" "org.mpris.MediaPlayer2.spotify" "$result"
assert_contains "list all has unique" ":1.1" "$result"

export PATH="$OLD_PATH"
rm -rf "$MOCK_DIR"
