---
title: Interactive Energy Shield with dissolve
brief: Render a procedural semi-transparent energy shield with animated impacts and a dissolve effect.
author_ids:
  - defold-foundation
scripts: energy_shield.script, shield.vp, shield.fp, energy_shield.render_script
thumbnail: thumbnail.webp
tags: material, shader, model, physics
---

This example shows how to draw a glowing energy shield on a sphere and make a ripple spread from the spot where you hit it.
Try hitting one side of the shield with mouse or touch several times. The rings will bend around the shell and the blue glow will turn red indicating the shield has taken more damage.

It also shows how to apply the dissolve effect to toggle the shield on and off.
Press <kbd>Space</kbd> to hide the shell - the shell will dissolve and vanish, and clicking it again will bring the shiled back.

| Action | Mouse and keyboard | Touch |
| --- | --- | --- |
| Hit the shield | Click the <kbd>left mouse button</kbd> on the sphere. | Tap over the sphere. |
| Hide or reveal the shield | Press <kbd>Space</kbd>. | - |

## Setup

Example collection includes:

- `shield` game object with:
  - `controller` script component that runs `energy_shield.script`, sends hits to the material and animates the shield’s life and visibility.
  - `model` component that draws Defold’s built-in sphere with `shield.material`.
  - `collisionobject` component with a static sphere in the `shield` collision group. Its center and radius match the visible shell so the script can find the point you touched.
- `camera` game object with:
  - `camera` component that provides the fixed perspective view used to draw the scene and aim the pointer ray.
- `core` game object with:
  - `model` component that draws the rotating Defold logo inside the shield.
- `floor` game object with:
  - `model` component that draws a flattened cube below the shield.
- `lighting` game object with:
  - ambient light `fill` for general ambient light
  - point light `key` that lights the scene from above, in front and to the left.

![setup](setup.png)

Select `shield.material` to see how the script and shaders connect:

- **Vertex Space** is **Local**. The shader uses positions on the sphere to place the grid and rings.
- The **shield** tag lets the render script draw the shell after the solid objects.
- The **shield_state** vertex attribute stores the reveal amount in X and remaining life in Y. Try changing **shield_color** or **damage_color** to set the colors at full and empty life.
- The **hits** fragment constant has six slots. Each stores the contact point in XYZ and its start time in seconds in W. In **hit_settings**, X changes the ring speed and Y changes its width.

![shield_material](shield_material.png)

The core and floor share the built-in `model_lit.material`. Set the **tex0** texture slot on both models to `pixel_blue.png`.

In `game.project`, **Bootstrap → Render** points to `energy_shield.render`, which selects `energy_shield.render_script`. The script groups objects by material tag using render predicates. The `model` tag selects the core and floor. The `shield` tag selects the shell. [Defold render manual](https://defold.com/manuals/render/#render-predicates)

## How It Works

The shield is a single sphere. Its shader brightens the surface where you see it edge-on, giving the sphere a glowing outline. This is called the Fresnel rim.

Additional grid of hexagons and two moving noise patterns add lines and drifting patches of light to its surface.

### Drawing the glow

The glow needs to brighten the scene behind it while keeping the logo visible. The custom render script lets the example change how Defold combines colors just for the shell. Each frame it draws the scene in two steps.

1. Draw the core and floor first. They write their colors to the screen and record how close their surfaces are to the camera in the depth buffer.
2. Draw the shell with additive blending. The GPU adds the shell’s color to the scene color already on screen. Bright parts like the rim and ripples add light. Dark parts add very little, so you can still see the logo. The shell checks the saved depth so a solid object in front can hide it, and leaves that depth intact.

The script draws only the front faces of the sphere so the grid on the far side stays hidden.

### Hits

When you release a click or tap, Lua casts a ray from the camera through that screen position. If the ray hits the sphere, the script converts the hit point into the local coordinates that the shader uses. The script saves each hit in the next of six slots. If a seventh hit arrives before the first ring fades, it replaces that ring. The shader adds the active rings to the shell color, so the renderer draws the shield mesh once per frame.

Imagine tapping the top of a globe. At first only the spot under your finger lights up. A moment later, all points a little farther down the globe light up together, forming a ring. In `shield.fp`, the shader measures that distance as an angle around the center of the sphere. As the hit gets older, the shader lights up a larger ring and fades it out.

Each hit lowers the shield’s life. In `shield.vp`, life sets the color of the whole shell, from red-orange when damaged to blue at full life. Life eases back to full over seven seconds after the last hit.

### Dissolve

Pressing <kbd>Space</kbd> animates a separate value, the reveal amount. During that transition, `shield.fp` samples a noise pattern so different patches disappear at different times. Their edges glow as the shield dissolves.

## Credits

The shaders are inspired by Christian Oritz’s [Creating an Interactive Sci-Fi Shield with React Three Fiber](https://pmnd.rs/blog/creating-flow-shield/).
