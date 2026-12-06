---
title: GUI material constant
brief: Animate a damage flash and highlight with GUI material constants.
author_ids:
  - defold-foundation
tags: gui, material, shader
scripts: material_color.gui_script, tint.fp
thumbnail: thumbnail.webp
---

This example shows how to interact with materials of GUI nodes.
In it, a simple highlight is animated across the box all the time.
Click or tap the box to make it flash red, as if it took damage.

## Setup

The collection contains:

- **gui**: A game object with a GUI component referencing `material_color.gui` with:
  - **box**: An untextured blue box node. Its **Material** is **tint**.
  - **hint**: A text node using the vector `example.font`.

![setup](setup.png)

The GUI uses `material_color.gui_script` for the code handling and a `tint.material`.
This material resource is set up for GUI rendering:

![material](material.png)

- **Tags** includes `gui`, so the default render script draws it with the GUI.
- **Vertex Program** uses the default `/builtins/materials/gui.vp` and its **view_proj** vertex constant.
- **Fragment Program** uses the custom `tint.fp`, which draws the highlight and damage flash.
- **Fragment Constants** contains two **User** constants, `highlight` and `damage_flash`, both initially `(0, 0, 0, 0)`. Their names match the constants in `tint.fp` so the script can set them.

## How It Works

A material constant lets a script pass a value to a shader. This example uses two constants to control the highlight and damage flash independently.

The GUI script uses `gui.set()` to move the highlight across the box. The shader uses that position to brighten a narrow part of the box.

When you click or tap the box, the script sets the damage flash to full strength, then fades it out. The shader uses that strength to blend the box's color toward red. You could e.g. start the flash when a character takes damage.

See the [GUI API](https://defold.com/ref/gui/#gui.set:node-property-value-options) for material constants and the [materials manual](https://defold.com/manuals/material/) for material setup.