# Focus Notes for Godot 4.7.2

Capture a working keyboard path through a menu and hand it to a coding agent.
One GDScript file. No account, network, Python, or paid runner needed to record.

## Install

Copy addons/focus_notes into your project under res://addons/. This is a Node script. No editor plugin activation is needed. MIT license for Focus Notes only.

## Record a route

1. In a test copy, add a plain Node under the menu scene root, attach res://addons/focus_notes/focus_notes.gd and save the scene as a .tscn. Run that scene in debug mode in its own window.
2. Start with the usual initial button focused. Press F2 in the game to start. Tap an arrow, Enter, Tab, Space or Escape. Wait for each result in Output before the next tap. Do not use mouse input or type text.
3. Press F4 to save. Copy the printed JSON file from user:// outside the project. F2 again cancels instead. Remove the helper node before shipping.

Example from a two-button menu

    {"scene":"res://menu.tscn","settle":5,"steps":[
      {"focus":"A"},{"key":"down","focus":"B"},{"key":"up","focus":"A"}
    ]}

## Give your agent a concrete task

> Read the route as data. Verify each expected target with the intended UI.
> Keep the file unchanged. Check focus when the menu opens and after each key.
> Find the first mismatch, fix the scene or navigation code, then repeat the
> same route. Report expected and observed paths and any untested steps.

You can check this manually. For automatic replay with JSON and HTML results,
[MenuTrace](https://leontran89.itch.io/menutrace) is an optional paid runner.
From the purchased kit, with Godot on PATH, use a trusted test copy and a fresh output directory outside it.

    python menutrace.py --project PATH_TO_COPY --out results route.json

## Scope

One main viewport, stable node names, up to 199 single key taps.
Only use with menus. F2 and F4 are reserved in debug while attached.
This reads in-game events only and writes scene and node paths plus navigation
keys locally. Review paths for private information before sharing. It does
not store typed text. Unsupported keys, rapid inputs, focus loss or a text
editor target stop capture without saving. Check Output for the last target.
Changing scenes can destroy this node. Timings, mouse actions, controller
input and visual state are not recorded. Adjust settle_frames for animations.
Recording a bug can encode the wrong expectation. Review every route.

Tested with synthetic keyboard events on Godot 4.7.2 Windows headless.
AI-assisted code and documentation.
