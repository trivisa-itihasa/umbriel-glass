# Installation

`./glass` builds the patched Umbriel and selects which Umbriel your login session starts. It writes only inside this checkout and your home directory, needs no root access, and never touches a running session.

## Requirements

- The packaged Umbriel at `/usr/bin/umbriel`, started through its systemd user service. Sessions managed by dinit are not supported by the switch.
- An existing `~/.config/umbriel/config.toml`.
- Umbriel's [build dependencies](https://github.com/noctalia-dev/umbriel/blob/main/docs/user/building.md), Git, and Meson.

If a dependency lives outside the default search path, set `PKG_CONFIG_PATH` before building.

## Build

```sh
./glass build
```

This downloads the commit named in `UPSTREAM` into `src/`, applies the patches, and builds `src/build-glass/umbriel`. The script owns `src/`: running it again discards edits made there.

Try the result without changing your session:

```sh
./glass demo
```

## Enable

```sh
./glass enable
./glass status
```

Log out and back in. `enable` creates:

| Path | Purpose |
| --- | --- |
| `~/.local/opt/umbriel-glass/` | The patched binary and its launcher |
| `~/.config/umbriel/glass.toml` | Glass settings; includes your `config.toml`. An existing file is kept |
| `~/.config/systemd/user/umbriel.service.d/glass.conf` | Points the session service at the launcher |

The launcher starts the packaged Umbriel instead when the patched binary does not run or `glass.toml` is invalid. It does not help with a crash after startup.

The `umbriel` command in your `PATH` stays the packaged one. It can control the patched session, but it reports `glass` keys as unknown when validating `glass.toml`. Use the patched binary for that:

```sh
~/.local/opt/umbriel-glass/umbriel config validate -c ~/.config/umbriel/glass.toml
```

## Undo

```sh
./glass disable
./glass noctalia-off   # if you ran noctalia-on
```

The packaged Umbriel starts at the next login. Restore any opacity you lowered in Noctalia or your terminal by hand.

If you cannot log in, switch to another TTY, for example with Ctrl+Alt+F3, and run:

```sh
rm ~/.config/systemd/user/umbriel.service.d/glass.conf
systemctl --user daemon-reload
```

To remove everything, disable it and delete `~/.local/opt/umbriel-glass` and `~/.config/umbriel/glass.toml`.

## Update

```sh
git pull
./glass build
./glass enable
```

Rebuild after every wlroots update, even when the old binary still starts. umbrielfx is compiled against wlroots' private structures, so a stale build can misbehave.
