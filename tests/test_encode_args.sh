EBUSCTL="$SCRIPT_DIR/../ebusctl"

# Test: encode a single string argument
result=$(bash "$EBUSCTL" _encode_args s "hello world")
assert_equal "encode string" 'string:"hello world"' "$result"

# Test: encode a boolean
result=$(bash "$EBUSCTL" _encode_args b true)
assert_equal "encode boolean" 'boolean:true' "$result"

# Test: encode an int32
result=$(bash "$EBUSCTL" _encode_args i 42)
assert_equal "encode int32" 'int32:42' "$result"

# Test: encode two strings (as used by Properties.Get)
result=$(bash "$EBUSCTL" _encode_args ss "org.mpris.MediaPlayer2.Player" "PlaybackStatus")
assert_equal "encode two strings" 'string:"org.mpris.MediaPlayer2.Player" string:"PlaybackStatus"' "$result"

# Test: encode with no args (void call)
result=$(bash "$EBUSCTL" _encode_args "")
assert_equal "encode no args" '' "$result"
