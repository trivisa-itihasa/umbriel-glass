# How it works

## Why a patch and not a shader

Umbriel already accepts custom `backdrop` shaders. They run as one pass, cannot sample outside the window's rectangle, replace the native blur instead of building on it, and do not apply to layer surfaces. Glass needs all four, so it extends the native blur node.

## Rendering

The native blur shrinks and enlarges the backdrop in several passes. Its last pass draws the half-resolution result straight into the target. Glass is a variant of that last pass, in `umbrielfx/render/fx_renderer/shaders/blur2.frag`. For each pixel it:

1. finds the distance to the nearest edge and the edge's outward normal
2. turns the depth inside the bezel into a slope: `s = 1 - depth / bezel`
3. displaces the sample along the normal, up to `refraction` at the edge
4. samples red and blue at slightly different displacements
5. blends the tint, the edge light and the outline

The bezel's cross section is a squircle, `height = (1 - s⁴)^(1/4)`, which flattens before it meets the interior and so leaves no visible seam. Its slope and Snell's law, with a refractive index of 1.5, give the angle by which a ray from straight above bends. The displacement is proportional to the tangent of that angle and scaled to equal `refraction` at the edge, where the surface is vertical. The changing thickness of the glass is ignored.

Lines of equal depth start as the exact outline, so the lens meets the corner of the window whatever the bezel. Their corner radius grows with depth, which avoids a crease where two edges meet. Tint and light blend in encoded color, so output composed in linear light keeps the same look.

Clear glass skips the blur passes and samples a full-resolution copy of the backdrop.

## Damage tracking

A lens makes a pixel depend on others far away. Repainting only the damaged pixels would leave stale ones behind. The largest displacement is known from the settings, so it is stored as `reach` in `struct blur_data` and added to the blur kernel's size. Damage growth, the area blurred, and the visibility of windows hidden beneath others all derive from that size.

## Recovering shapes

A blur region arrives as a stack of rectangles, one pixel tall along every curve. `src/scene/glass_shape.cpp` recovers the outline:

- Connected rectangles form one body, so two notifications become two pieces of glass.
- The most common row and column extents give the body's straight edges.
- The inset `i` of the first row gives the corner radius: `r = i + sqrt(i) + 0.5`. A row wider than the body means an outward flare.
- Edges with a flare, square corners opposite round ones, or square corners on the output's boundary are where the body joins something else. They get no bezel.

A region that covers less than 60% of its body, such as a frame, is drawn flat.

## Patches

| Patch | Adds |
| --- | --- |
| `0001` | Frosted glass, settings, rules, and damage tracking |
| `0002` | Clear glass |
| `0003` | Shapes recovered from blur regions, for shell surfaces |
| `0004` | The thin line along the edge |
