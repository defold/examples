---
tags: physics, box2d, factory
title: Rotating Boxes with multithreading
brief: Stress test Box2D with thousands of boxes inside a rotating drum.
author_ids: [defold-foundation]
scripts: rotating_box.script, hud.gui_script
thumbnail: thumbnail.webp
---

Stress test Box2D with thousands of small boxes inside four rotating walls forming a closed drum using multithreading (available since 1.14.2).

In the GUI we show the spawned box count, fallen count and average milliseconds per frame.

Press **−1000** or **+1000** with a mouse or touch to choose a target from 1,000 to 5,000 boxes. Press **Reset** or <kbd>R</kbd> to apply it and restart the simulation.

## Setup

Main collection contains:

- **controller**
  - `script` spawns boxes, rotates the container and counts fallen boxes.
  - `box_factory` creates `example/box.go`, which has a sprite and a dynamic collision object.
  - `collector` is a wide trigger below the container.
- **container**
  - `collisionobject` contains four kinematic wall shapes.
  - `top`, `bottom`, `left` and `right` are the wall sprites.
- **info**
  - `gui` contains the count controls, Reset button and text nodes. `hud.gui_script` handles input and measures frame time.

![Editor Outline showing the controller, container and GUI](setup.png)

In `game.project`, **Native Extensions → App Manifest** points to `box2d_v3.appmanifest`. In the App Manifest we select **Physics 2D** to **Box2D Version 3**, which supports physics worker threads. Defold's default legacy Box2D backend does not support them.

![App Manifest](appmanifest.png)

To enable multithreading for Box2D in the `game.project` set **Box2D → Worker Count** to `3`, so physics uses three background workers alongside the main thread on supported platforms. See the [Box2D worker thread documentation](https://defold.com/manuals/physics/#box2d-worker-threads).

![Game Project Box2D settings](gameproject.png)

## How It Works

The main `rotating_box.script` spawns the boxes in a grid and turns the container continuously. When a box enters the collector trigger, the script counts it once as "fallen", deletes it and sends the updated fallen count to the GUI.

The GUI stores the target count. When clicking Reset we remove all existing boxes, reset the container and spawn the new selected target amoun of boxes. The GUI then updates the spawned count and clears the measurements.

The `hud.gui_script` measures elapsed time between updates with `socket.gettime()` and refreshes the average every half second.
