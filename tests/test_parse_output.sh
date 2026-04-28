EBUSCTL="$SCRIPT_DIR/../ebusctl"
FIXTURES="$SCRIPT_DIR/fixtures"

# Test: parse a string variant
result=$(bash "$EBUSCTL" _parse_output < "$FIXTURES/string_property.txt")
assert_equal "parse string variant" 's "Playing"' "$result"

# Test: parse a boolean variant
result=$(bash "$EBUSCTL" _parse_output < "$FIXTURES/boolean_property.txt")
assert_equal "parse boolean variant" 'b true' "$result"

# Test: parse an int64 variant
result=$(bash "$EBUSCTL" _parse_output < "$FIXTURES/int_property.txt")
assert_equal "parse int64 variant" 'x 1714300000000' "$result"

# Test: parse array of strings
result=$(bash "$EBUSCTL" _parse_output < "$FIXTURES/array_strings.txt")
assert_equal "parse array of strings" 'as 2 "Artist One" "Artist Two"' "$result"

# Test: parse double variant
result=$(bash "$EBUSCTL" _parse_output < "$FIXTURES/double_property.txt")
assert_equal "parse double variant" 'd 0.750000' "$result"

# Test: parse object path variant
result=$(bash "$EBUSCTL" _parse_output < "$FIXTURES/objpath_property.txt")
assert_equal "parse object path variant" 'o "/org/mpris/MediaPlayer2"' "$result"

# Test: parse a{sv} dict — extract title
result=$(bash "$EBUSCTL" _parse_output < "$FIXTURES/dict_sv.txt")
assert_contains "dict contains title" '"xesam:title"' "$result"
assert_contains "dict contains title value" '"My Song Title"' "$result"
assert_contains "dict contains artist" '"xesam:artist"' "$result"
assert_contains "dict contains length" '"mpris:length"' "$result"
