---
tags: model, material, 3d
title: Decals
brief: Shows how to attach a decal to the surface of an animated 3D model
author_ids:
  - defold-foundation
scripts: main.script, decal.vp, decal.fp
thumbnail: thumbnail.webp
---

This example shows how to attach a decal to an animated 3D model so it sticks to the surface as the character moves. This is useful for a sticker or a painting applied to a 3D surface.

With a mouse, place the logo on the character and release. As the character walks, the logo follows the moving surface. Rotate the character before placing the logo to reach another side.

| Action | Mouse | Touch |
| --- | --- | --- |
| Rotate the model | Move while holding <kbd>left mouse button</kbd>. | <kbd>Drag</kbd> with one finger. |
| Move the decal | Move while holding <kbd>right mouse button</kbd>. | - |
| Zoom | <kbd>Scroll</kbd> the mouse wheel. | - |

## Setup

- **character** holds the model and its script.
  - **model** draws `character-medium.glb` with `decal.material` and plays the animations from `walk.glb`. Its Y offset is deliberately chosen to place the rotation pivot near the torso.
  - **script** rotates the character, positions the stamp and switches between the walking animation and the placement pose.
- **camera** holds the perspective camera.
- **info** holds the GUI with the mouse controls.

![Character model and script in the collection Outline](setup.png)

In `decal.material`, use the `model` tag and set **Vertex Space** to **Local**. Add the vertex constants `view_proj` (ViewProj) and `model_to_projector` (User Matrix4). On the model, assign the Skater Masculine skin to `skin_texture` and the Defold logo to `logo_texture`.

![Decal material with its vertex constants and two texture samplers](material.png)

## How It Works

Think of the logo as a stamp. The shader draws the character’s skin and adds the logo wherever the stamp touches the surface. Both colors belong to the same triangles, so they cannot flicker from competing for the same depth.

When you hold the right mouse button, the character switches to Kenney’s still `0.Targeting Pose`. Dragging moves a small box along with the pointer. The vertex shader locates each point of the original mesh relative to that box. Inside the box, the fragment shader reads the logo on surfaces that face the stamp. The transparent parts let the skin show through.

When you release the button, the character resumes `Walk`. The logo keeps its coordinates on the original mesh while the bones move the vertices. Try placing the logo on an arm to see it follow the arm through the walk.

## Credits

Kenney's [Animated Characters Protagonists](https://kenney.nl/assets/animated-characters-protagonists) under CC0 1.0.
