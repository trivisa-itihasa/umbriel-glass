# Glass on Noctalia

Noctalia tells the compositor which part of each surface to blur through `ext_background_effect_v1`. Glass follows that region, including rounded corners, the outward flares where a bar meets the screen edge, and panels attached to the bar. No change to Noctalia itself is needed.

Tested with Noctalia 5.8.0: bar, launcher, control center, and notifications. The dock and on-screen display use the same mechanism but were not checked.

## Umbriel

`./glass enable` installs this rule in `~/.config/umbriel/glass.toml`:

```toml
[[layer_rule]]
match.namespace = "^noctalia-(bar-[^\"]+|notification|dock|panel|attached-panel|osd)$"
glass = true
blur = false
blur_optimized = false
blur_ignore_alpha = 0.0
```

- Set `blur = true` for frosted glass.
- Keep `blur_ignore_alpha` at `0.0`. Umbriel's example configuration uses `0.4`, which removes glass from surfaces more transparent than that.
- Do not widen the pattern to `^noctalia-`. It would match `noctalia-panel-click-shield`, which covers the whole screen.

## Noctalia

Its surfaces must be translucent for the glass to show.

```sh
./glass noctalia-on
```

adds `~/.config/noctalia/umbriel-glass.toml`, which makes panels, notifications, and the dock translucent. `./glass noctalia-off` removes it.

Values saved from Noctalia's settings window take precedence over that file. Change these there if they have no effect:

| Setting | Suggested value |
| --- | --- |
| `[bar.<name>] background_opacity` | about `0.2` |
| `[osd] background_opacity` | about `0.2` |
| `[notification] background_opacity` | `0.25` |
| `[dock] background_opacity` | `0.25` |
| `[shell.panel] transparency_mode` | `"glass"` |

When you go back to the packaged Umbriel, raise these again. With `blur_ignore_alpha = 0.4`, a more transparent bar has no blur behind it.
