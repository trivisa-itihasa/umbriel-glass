# Configuration

Settings go in `~/.config/umbriel/glass.toml` when you use the [session switch](installation.md), or in `config.toml` when you run a patched build directly. Umbriel applies saved changes at once.

## Lens

```toml
[appearance.glass]
refraction = 24
bezel = 24
dispersion = 0.1
highlight = 0.5
outline = 0.5
tint = "#FFFFFF0F"
```

| Key | Default | Range | Description |
| --- | --- | --- | --- |
| `refraction` | `24` | -128 to 128 | How far the edge displaces the backdrop, in logical pixels. Positive values bend toward the center; negative values pull in what lies outside |
| `bezel` | `24` | 1 to 256 | Width of the curved edge, in logical pixels |
| `dispersion` | `0.1` | 0.0 to 1.0 | How far red and blue separate; `0` turns the colored fringe off |
| `highlight` | `0.5` | 0.0 to 1.0 | Strength of the edge light |
| `outline` | `0.5` | 0.0 to 1.0 | Strength of the thin line along the edge, one logical pixel wide and equally bright all around; `0` turns it off |
| `tint` | `#FFFFFF0F` | color | Color laid over the backdrop; its alpha sets the strength |

These are the built-in defaults. The file installed by `./glass enable` uses a stronger lens: `refraction = 70`, `bezel = 44`, `dispersion = 0.08`, `highlight = 0.8`, `outline = 0.5`.

When a surface is less than two bezels thick, the whole lens scales down to fit.

## Rules

Glass is off until a rule turns it on.

| Rule | Key | Description |
| --- | --- | --- |
| `[[window_rule]]`, `[[layer_rule]]` | `glass` | Draw glass behind the surface |
| `[[layer_rule]]` | `corner_radius` | Round the blur and glass of a layer surface that does not request a blur region, 0 to 1000 logical pixels |

`blur` in the same rule selects the kind of glass:

- `blur = true` is frosted: the backdrop is blurred with the `[appearance.blur]` settings, then refracted.
- `blur = false`, or no `blur`, is clear: the sharp, live backdrop is refracted.

Rules combine in order and later values win, so an earlier rule with `blur = true` makes glass frosted unless a later one turns blur off.

`[appearance.blur] enabled` must stay `true`, with nonzero `passes` and `radius`, even for clear glass.

## Title bars

Translucent Umbriel title bars share the glass of their window. Lower the alpha of their background to see it:

```toml
[colors.title_bar]
background = "#29293338"
background_unfocused = "#1A1A1F38"
```

## Troubleshooting

**No glass at all.** Usually one of these:

- The application draws an opaque background. Lower its opacity, for example `background_opacity` in kitty. Umbriel's `opacity` rule also fades text.
- `blur_ignore_alpha` is higher than the background's alpha. The default for windows is `0.4`. Set it to `0.0` on the rule.
- Blur is disabled in `[appearance.blur]`.

**Glass covers the whole screen.** A layer rule matches a transparent fullscreen surface that requests no blur region. Narrow `match.namespace`; `umbriel layers` lists the names.

**Text is hard to read.** Use `blur = true`, raise the background opacity, or raise the alpha of `tint`.

**Glass shows the wallpaper instead of the windows behind it.** Frosted glass follows `blur_optimized`. Set it to `false` on the rule.

## Performance

Clear glass and live frosted glass redraw when something behind them changes, over an area that grows with `refraction`. `blur_optimized = true` limits frosted glass to the cached wallpaper and avoids that. GPU cost has not been measured.

## Limitations

- Window popups draw without glass. Popups of layer surfaces support it.
- Surfaces using Umbriel's shell material protocol (`umbriel_shell_material_v1`) draw without it. Noctalia 5.8.0 does not use that protocol.
- A `backdrop_effect` shader replaces glass on the same window.
- Neighboring pieces of glass do not merge, and the tint does not adapt to the backdrop.
- One surface can hold up to eight separate pieces. Further ones, and rings such as a frame around the screen, get the tint without refraction.
- Frosted glass refracts a half-resolution blur, so fine detail stays soft even at low blur settings.
