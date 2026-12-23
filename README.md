# umbriel-glass

Refractive "liquid glass" for the [Umbriel](https://github.com/noctalia-dev/umbriel) Wayland compositor, as a patch set.

![Two transparent terminals and the Noctalia bar bending a colorful wallpaper along their edges](docs/images/demo.webp)

Glass bends the backdrop along the edges of a surface, separates its colors slightly, and lights the rim. It runs inside umbrielfx, Umbriel's renderer, as a variant of the native blur pass, so it can read past a surface's edges and repaints only what changed.

It works on:

- windows with a translucent background, such as terminals
- Umbriel's own title bars
- layer surfaces, including the bar, panels, notifications, dock, and on-screen display of [Noctalia](https://github.com/noctalia-dev/noctalia)

This is an unofficial patch set. It is not affiliated with or endorsed by the Umbriel project; please do not report problems with a patched build upstream.

## Status

Experimental.

- The patches target one Umbriel commit, recorded in [`UPSTREAM`](UPSTREAM). It is 70 commits past v1.1.0. They do not apply to the v1.1.0 release.
- Tested nested in another session and headless, on one NVIDIA GPU. Running as the login session, HDR output, and suspend and resume have not been tested.
- Noctalia 5.8.0 was tested. See [limitations](docs/configuration.md#limitations).

## Quick start

You need Umbriel's [build dependencies](https://github.com/noctalia-dev/umbriel/blob/main/docs/user/building.md), including wlroots 0.20. The demo also needs [kitty](https://sw.kovidgoyal.net/kitty/).

```sh
git clone https://github.com/trivisa-itihasa/umbriel-glass
cd umbriel-glass
./glass build   # download the pinned Umbriel commit, patch it, and build it
./glass demo    # open a nested window with a clear glass terminal
```

To use it as your session, see [Installation](docs/installation.md). The switch leaves the packaged Umbriel and your `config.toml` unchanged and can be undone with one command.

To apply the patches to your own checkout of the pinned commit:

```sh
git am /path/to/umbriel-glass/patches/*.patch
```

## A minimal configuration

```toml
[[window_rule]]
match.app_id = "^kitty$"
glass = true
blur = false              # true for frosted glass
blur_ignore_alpha = 0.0
```

The application has to draw a translucent background, or it hides the glass. In kitty, set `background_opacity`.

## Documentation

- [Installation](docs/installation.md): build, enable, undo, and recover
- [Configuration](docs/configuration.md): every setting, title bars, troubleshooting, and limitations
- [Noctalia](docs/noctalia.md): glass on the bar, panels, and notifications
- [How it works](docs/how-it-works.md): rendering, damage tracking, and shape recovery
- [Development](docs/development.md): changing the patches, tests, and moving to a newer Umbriel

## License

[MIT](LICENSE), the same as Umbriel. The changes to umbrielfx, a fork of SceneFX and wlroots, fall under [its own MIT notice](LICENSE.umbrielfx).
