---
title: Skeletal animation layers
brief: How to blend two animations for 3D model - a character running and swinging hand.
author_ids:
  - defold-foundation
tags: animation, model, input
scripts: main.script
thumbnail: thumbnail.webp
---

This example uses skeletal animation layers introduced in Defold 1.14.2 to make a mannequin run in place with its upper body in a sword guard (idle) pose.

Click, tap or press <kbd>Space</kbd> to swing the hand. The animation for the bottom part of the body should still be running.

## Setup

Example collection includes:

- `camera` game object with:
  - `camera` component that shows the character at an angle.
- `character` game object with:
  - `main` script component that starts the run animation and plays the upper-body animation on input.
  - `model` component that uses `UAL1_Standard.glb` for the mesh, skeleton and animations. Both material slots use Defold's built-in `model_skinned.material`.
- `plane` game object with:
  - `model` component for the floor under the character.
- `gui` game object with:
  - `gui` component that displays the hint.

![Collection Outline with the character expanded and its model selected](setup.png)

## How It Works

We first start with `Jog_Fwd_Loop` animation for the whole character. Then we play `Sword_Idle` animation over it, starting at `spine_03` in the chest. The sword clip controls the chest, head and arms, and the lower parts of the body and both legs keep the running animation.

Note that the upper body part will inherit the tilt of the pelvis and lower spine. Starting the sword layer animation lower, e.g. at `spine_01`, makes it bend the back lower.

On input we pass the same layer handle to `model.play_anim()` to crossfade from `Sword_Idle` into `Sword_Attack`. The `Sword_Attack` animation is played once, and then its completion callback blends back to a `Sword_Idle`  pose, because a one-shot clip would otherwise hold its last pose. Both changes affect only the upper-body layer, so the run animation is continuous.

See the [model animation manual](https://defold.com/manuals/model-animation/#playing-multiple-animations) for layer weights, bone masks, playback order and more details.

## Credits

- The mannequin and animation clips come from the Universal Animation Library by Quaternius, with animation contributions by Gonzalo Furnier. [Asset pack](https://quaternius.itch.io/universal-animation-library), CC0 1.0.
