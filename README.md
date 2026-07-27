# ebusctl

A `busctl`-compatible command-line tool for D-Bus, implemented as a
bash wrapper around `dbus-send`. Designed for non-systemd systems
(Devuan, Artix, Void, Chimera, etc.) that don't ship `busctl`.

Follows the `elogind`/`eudev` naming convention — the `e` prefix
signals "extracted from the systemd monolith, same interface,
standalone packaging."

Useful with [`polybar-player`](https://github.com/jamiesonbecker/polybar-player)

## Dependencies

- `bash` (>= 4.0)
- `dbus-send` (from the `dbus` package)
- `awk` (POSIX awk or gawk)

## Installation

```bash
make install            # installs to /usr/local/bin
make PREFIX=~/.local install  # installs to ~/.local/bin
```

## Usage

```bash
# List all acquired bus names
ebusctl list --acquired

# Get a property
ebusctl get-property org.mpris.MediaPlayer2.spotify \
  /org/mpris/MediaPlayer2 \
  org.mpris.MediaPlayer2.Player \
  PlaybackStatus

# Call a method (no arguments)
ebusctl call org.mpris.MediaPlayer2.spotify \
  /org/mpris/MediaPlayer2 \
  org.mpris.MediaPlayer2.Player \
  PlayPause

# Call a method with arguments
ebusctl call org.freedesktop.DBus \
  /org/freedesktop/DBus \
  org.freedesktop.DBus \
  GetNameOwner s "org.mpris.MediaPlayer2.spotify"

# Use the system bus
ebusctl --system list --acquired
```

## Supported Commands

| Command | Description |
|---------|-------------|
| `list [--acquired] [--unique]` | List bus names |
| `call SERVICE OBJECT INTERFACE METHOD [SIG ARGS]` | Call a D-Bus method |
| `get-property SERVICE OBJECT INTERFACE PROPERTY` | Get a property value |
| `set-property SERVICE OBJECT INTERFACE PROPERTY SIG VALUE` | Set a property value |

## Supported D-Bus Types

| Signature | Type |
|-----------|------|
| `s` | string |
| `b` | boolean |
| `i` / `u` / `x` / `t` / `n` / `q` | integer types |
| `d` | double |
| `o` | object path |
| `y` | byte |
| `as` | array of strings |
| `a{sv}` | dict (string keys, variant values) |

## Running Tests

```bash
make test
```

## License

MIT
