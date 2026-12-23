# Development

The patches are the source of truth. `src/` is disposable: `./glass fetch` resets it.

## Change the patches

Work in a separate clone of Umbriel:

```sh
git clone https://github.com/noctalia-dev/umbriel
cd umbriel
git switch -c glass "$(cat ../umbriel-glass/UPSTREAM)"
git am ../umbriel-glass/patches/*.patch
```

Commit your changes, or fold them into the patch they belong to with `git rebase -i`. Then export the series and check that it applies:

```sh
rm ../umbriel-glass/patches/*.patch
git format-patch --zero-commit -N -o ../umbriel-glass/patches "$(cat ../umbriel-glass/UPSTREAM)"
cd ../umbriel-glass
./glass build
```

Umbriel's [CONTRIBUTING.md](https://github.com/noctalia-dev/umbriel/blob/main/CONTRIBUTING.md) describes the code style and the test suite.

## Tests

The patches add:

| Test | Covers |
| --- | --- |
| `umbrielfx/tests/glass.c` | Optics, clear glass, separate bodies, rotated output, linear light, and partial repaints that must match full ones. Needs a DRM render node and is skipped without one |
| `tests/unit/glass_shape.cpp` | Outlines recovered from real Noctalia blur regions |
| `tests/harness/checks/render/glass.sh` | Rules and reloads in a running compositor |
| `tests/harness/checks/render/glass_drag.sh` | Title bar glass above an opaque client before, during and after a drag |
| `tests/harness/checks/render/glass_seam.sh` | Title bar glass and content glass refracting the same backdrop during a drag |

```sh
meson setup build-debug -Dcpp_std=c++23 -Dtests=enabled --buildtype=debug
meson compile -C build-debug umbriel unit-tests harness-clients
meson test -C build-debug
tests/harness/check.sh build-debug/umbriel render/glass
```

Some of Umbriel's own harness checks need extra programs. Compare failures with an unpatched build before blaming the patches.

## Move to a newer Umbriel

1. Rebase the `glass` branch onto the new commit.
2. Write the full commit hash to `UPSTREAM`.
3. Export the patches, run the tests, and update the Status section of the README.

Changes to `render_blur_composite` in `fx_pass.c`, `blur2.frag`, and `blur_damage.c` deserve a close look, since a mistake there shows up as stale pixels.

CI lints the scripts and checks that the patches apply to the pinned commit. It does not build Umbriel.
