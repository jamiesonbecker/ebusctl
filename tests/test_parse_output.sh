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
