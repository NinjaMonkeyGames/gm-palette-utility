# DEVELOPER

- [DEVELOPER](#developer)
	- [Developer Documentation](#developer-documentation)
	- [BASIC STRUCTURE AND DESIGN PHILOSOPHY](#basic-structure-and-design-philosophy)
		- [Requirements](#requirements)
		- [MVC overview](#mvc-overview)
		- [Index tags](#index-tags)
	- [API](#api)
		- [Constructor](#constructor)
		- [Methods](#methods)
		- [Button states](#button-states)
		- [Selection modes](#selection-modes)
		- [Input validation](#input-validation)
		- [Usage examples](#usage-examples)
	- [CODE SECTIONS](#code-sections)
		- [RM\_MAIN - CREATE](#rm_main---create)
			- [Set window caption text](#set-window-caption-text)
			- [Unit testing](#unit-testing)
			- [Load palette controller](#load-palette-controller)
		- [OBJ\_PALETTE\_CONTROLLER - CREATE](#obj_palette_controller---create)
			- [Constants and soft limits](#constants-and-soft-limits)
			- [Singleton guard](#singleton-guard)
			- [Declare globals](#declare-globals)
			- [Initialise constructor](#initialise-constructor)
			- [Set core variables](#set-core-variables)
			- [Build model](#build-model)
			- [Build view](#build-view)
			- [Synchronise view](#synchronise-view)
			- [Execute step code](#execute-step-code)
			- [Execute draw code](#execute-draw-code)
			- [Destroy palette](#destroy-palette)
			- [Push data to array](#push-data-to-array)
		- [OBJ\_PALETTE\_CONTROLLER - STEP](#obj_palette_controller---step)
		- [OBJ\_PALETTE\_CONTROLLER - DRAW](#obj_palette_controller---draw)
		- [OBJ\_PALETTE\_CONTROLLER - CLEAN UP](#obj_palette_controller---clean-up)
		- [OBJ\_UNIT\_TEST - CREATE](#obj_unit_test---create)
		- [INPUT VALIDATION SCRIPT](#input-validation-script)
	- [KNOWN LIMITATIONS](#known-limitations)
	- [TROUBLESHOOTING](#troubleshooting)
	- [EXTENDING THE PALETTE](#extending-the-palette)
	- [CONTACT INFORMATION](#contact-information)
	- [COPYRIGHT](#copyright)

## Developer Documentation

This document serves as the **technical blueprint for this project**. While `CONTRIBUTING.md` outlines the *how-to* for
processes and standards, this guide focuses on the *why* and *what* of the system architecture, internal logic, and
codebase organisation.

*Note: Please refer to the **[CONTRIBUTING.md](CONTRIBUTING.md)** for information regarding coding style, pull request
processes, and commit message conventions.*

## BASIC STRUCTURE AND DESIGN PHILOSOPHY

As stated in `CONTRIBUTING.md`, this project follows MVC design principles.

A **palette** is a set of buttons laid out in rows. One button is made for each frame of the enabled sprite, and its
**button ID** is the number of that frame, starting at 0.

The GameMaker object `obj_palette_controller` has singleton protection built in, because a single instance of it can
generate and run any number of palettes.

ℹ️ *GameMaker has a high overhead for native objects. Generating palettes from a constructor is more efficient than
using one object instance per button.*

ℹ️ *For performance reasons, the draw data for each button is cached and only rebuilt when something changes.*

### Requirements

- A version of GameMaker that supports struct constructors and `array_get_index()`.
- An `obj_palette_controller` object with Create, Step, Draw and Clean Up events.
- The input validation script, which provides `validate()`.
- An instance layer named `lyr_gui` in the first room.
- These assets, which are the constructor's defaults:

| Type     | Assets                                                |
| :------- | :---------------------------------------------------- |
| `Sprite` | `spr_enabled`, `spr_disabled`, `spr_inset`            |
| `Sound`  | `snd_click`, `snd_hover`, `snd_inset`, `snd_disabled` |

### MVC overview

| Part       | Where                                  | Responsibility                                               |
| :--------- | :------------------------------------- | :----------------------------------------------------------- |
| Model      | `model` struct                         | Layout, button states, and the hovered and pressed buttons.  |
| View       | `view` struct, `sync_view()`, `draw()` | Sprites and other appearance settings, and cached draw data. |
| Controller | API methods, `step()`                  | Turns input into changes to the model.                       |

Data flows in one direction:

1. An API method changes the model and sets `model.is_dirty` to `true`.
2. `draw()` calls `sync_view()`, which rebuilds the cached draw data if the model is dirty.
3. `draw()` draws the cached data. It makes no decisions about button states.

### Index tags

The overview at the top of the Create event lists every section of code. Each section has a matching tag, such as
`[3.2d]`, so searching for a tag takes you straight to its code. Numbering continues across events:

| Phase | Event    | Contents                                      |
| :---- | :------- | :-------------------------------------------- |
| `0`   | Create   | Constants, soft limits and states             |
| `1`   | Create   | Controller initialisation                     |
| `2`   | Create   | Constructor setup                             |
| `3`   | Create   | Palette API                                   |
| `4`   | Create   | Initial build and registration                |
| `5`   | Step     | Runs each palette's step                      |
| `6`   | Draw     | Runs each palette's draw                      |
| `7`   | Clean Up | Destroys palettes and releases the controller |

The project initialisation code in `rm_main` and the input validation script each have their own
numbering, which also starts at 0.

## API

The constructor is made up of static methods which are used to build and manipulate a palette. The data is not intended
to be changed directly from outside the palette. Changing `model` directly skips the checks and does not set
`is_dirty`, so the change may not appear on screen.

### Constructor

| Type     | Parameter          | Description                                                      |
| :------- | :----------------- | :--------------------------------------------------------------- |
| `Sprite` | `_sprite_enabled`  | Sprite when enabled. One button is made per frame.               |
| `Sprite` | `_sprite_disabled` | Sprite when disabled.                                            |
| `Sprite` | `_sprite_inset`    | Sprite when inset (pressed or toggled on).                       |
| `Real`   | `_scale_enabled`   | Scale when enabled. Also sets the button size (minimum 0.05).    |
| `Real`   | `_scale_disabled`  | Scale when disabled (minimum 0.05).                              |
| `Real`   | `_scale_inset`     | Scale when inset (minimum 0.05).                                 |
| `Real`   | `_alpha_enabled`   | Alpha when enabled, from 0 (transparent) to 1 (opaque).          |
| `Real`   | `_alpha_disabled`  | Alpha when disabled.                                             |
| `Real`   | `_alpha_inset`     | Alpha when toggled on.                                           |
| `Real`   | `_angle_enabled`   | Angle when enabled, in degrees.                                  |
| `Real`   | `_angle_disabled`  | Angle when disabled, in degrees.                                 |
| `Real`   | `_angle_inset`     | Angle when toggled on, in degrees.                               |
| `Real`   | `_x_offset`        | Draw position (horizontal).                                      |
| `Real`   | `_y_offset`        | Draw position (vertical).                                        |
| `Real`   | `_line_break_qty`  | Buttons per row before wrapping (minimum 1).                     |
| `Sound`  | `_sound_click`     | Played when toggled off, or when a non-sticky button is clicked. |
| `Sound`  | `_sound_hover`     | Played when the pointer moves onto a button that isn't disabled. |
| `Sound`  | `_sound_inset`     | Played when toggled on.                                          |
| `Sound`  | `_sound_disabled`  | Played when a disabled button is clicked.                        |

All parameters are optional. Any left blank use the defaults set in the constructor.

Sprite requirements:

- The three sprites should have the same number of frames, because each button uses its ID as the frame number in all of
  them.
- Sprites should have a top-left origin. The clickable area starts at the button's draw position, so any other origin
  puts the image out of line with it.
- The clickable area is always an unrotated rectangle the size of the enabled sprite. Angles only affect drawing.

### Methods

Methods intended for use outside the palette:

| Method                        | Returns | Description                                                            |
| :---------------------------- | :------ | :--------------------------------------------------------------------- |
| `get_button_id([_x, _y])`     | `Real`  | Button ID at a point (default: mouse), or -1 for none or a gap.        |
| `is_valid_id(_id)`            | `Bool`  | Whether a button ID exists in this palette.                            |
| `get_state(_id)`              | `Real`  | A button's `PALETTE_STATE`, or `undefined` if it does not exist.       |
| `get_active_ids()`            | `Array` | IDs of all active buttons, lowest first. Empty if there are none.      |
| `set_state(_id, _state)`      | -       | Sets a button's state without playing a sound.                         |
| `set_sticky(_id, _sticky)`    | -       | Sets whether a button toggles (true) or is click only (false).         |
| `set_single_select(_enabled)` | -       | Sets whether only one button can be active at a time (default: false). |
| `select_button(_id)`          | -       | Clicks a button: toggles it if sticky, and plays the matching sound.   |
| `set_hover(_id)`              | -       | Sets the hovered button, or -1 for none. Plays the hover sound.        |
| `set_pressed(_id)`            | -       | Sets the button being held down, or -1 for none.                       |
| `set_cursor()`                | -       | Shows the hand pointer while a usable button is hovered.               |
| `step()`                      | -       | Runs the example mouse input. Called by the Step event.                |
| `draw()`                      | -       | Draws the palette. Called by the Draw event.                           |
| `destroy()`                   | -       | Unregisters the palette and clears its data.                           |

Internal methods:

| Method               | Description                                          |
| :------------------- | :--------------------------------------------------- |
| `sync_view()`        | Rebuilds the cached draw data if the model is dirty. |
| `guard_alive()`      | Throws an error if the palette has been destroyed.   |
| `play_sound(_sound)` | Plays a sound once, if it exists.                    |

`set_state()`, `set_sticky()` and `select_button()` ignore button IDs that do not exist, including -1. The result of
`get_button_id()` can therefore be passed straight to them.

### Button states

Each button has one of three states from the `PALETTE_STATE` enum:

| State      | Meaning                     | When selected                                         |
| :--------- | :-------------------------- | :---------------------------------------------------- |
| `NORMAL`   | Enabled and not toggled on. | Becomes `ACTIVE` if sticky, otherwise stays `NORMAL`. |
| `ACTIVE`   | Toggled on.                 | Becomes `NORMAL` if sticky, otherwise stays `ACTIVE`. |
| `DISABLED` | Cannot be used.             | Stays `DISABLED` and plays the disabled sound.        |

Every button is sticky by default, meaning that it toggles. A non-sticky button only plays the click sound.
Use `set_sticky()` to change this. It does not change the button's current state.

Hovered and pressed are not states. They are stored separately in the model and only change how a button looks:

| State      | Idle     | Hovered                   | Pressed                  |
| :--------- | :------- | :------------------------ | :----------------------- |
| `NORMAL`   | Enabled  | Enabled, slightly smaller | Inset sprite and scale   |
| `ACTIVE`   | Inset    | Inset                     | Enabled sprite and scale |
| `DISABLED` | Disabled | Disabled                  | Disabled                 |

Pressing a button therefore previews the state it will change to. A button only looks pressed while the pointer is over
it.

### Selection modes

By default, any number of buttons can be active at once. For a picker, such as a tile or colour palette, call
`set_single_select(true)` so that activating one button returns the others to `NORMAL`.

- The active button can still be toggled off, leaving nothing selected.
- The rule also applies to `set_state()`, not only to clicks.
- If several buttons are active when the mode is turned on, only the one with the lowest ID stays active.

### Input validation

The constructor, and every public method that takes an argument, checks its arguments with `validate()` before using
them. An invalid argument throws an error in uppercase that names the function and the argument, counting from 0.

- Values are rejected, not corrected. A scale below the minimum throws an error.
- Assets must be of the right kind, such as a sprite for `_sprite_enabled`.
- States must be a `PALETTE_STATE` value, and true or false arguments must be real booleans, not 1 or 0.
- Button IDs must be whole numbers of -1 or above. An ID that is too high is ignored, not rejected.

The constructor only accepts sounds that exist. To silence a sound, set it to -1 afterwards:

```gml
example_palette.sound_hover = -1;
```

### Usage examples

Generate a palette using the defaults:

```gml
example_palette = new obj_palette_controller.palette();
```

Generate a palette with a custom position, leaving the first 12 parameters blank:

```gml
example_palette = new obj_palette_controller.palette(,,,,,,,,,,,,128, 400);
```

Toggle the first button on and disable the second:

```gml
example_palette.set_state(0, PALETTE_STATE.ACTIVE);
example_palette.set_state(1, PALETTE_STATE.DISABLED);
```

Use the palette as a picker and read the selection:

```gml
example_palette.set_single_select(true);

// Later, such as in a Step event:
var _active_ids = example_palette.get_active_ids();

if (array_length(_active_ids) > 0)
{
    var _selected_id = _active_ids[0];
}
```

Select a button without a mouse, such as from a key press:

```gml
if (keyboard_check_pressed(ord("1"))) then example_palette.select_button(0);
```

Remove a palette:

```gml
example_palette.destroy();
example_palette = undefined;
```

## CODE SECTIONS

This section covers each section of code:

- `rm_main` - Create
- `obj_palette_controller` - Create
- `obj_palette_controller` - Step
- `obj_palette_controller` - Draw
- `obj_palette_controller` - Clean Up
- `obj_unit_test` - Create
- Input validation script

### RM_MAIN - CREATE

Code for initialising the project.

#### Set window caption text

Displays caption text and the version number in the title bar.

```gml
window_set_caption("Palette Utility v" + GM_version);
```

#### Unit testing

1. Stores a value to determine if the code is running in a CI environment.
2. Executes unit tests if a CI environment is detected.

```gml
global.debug_enabled = environment_get_variable("CI") != "";
if (global.debug_enabled == true)
{
    global.unit_test = instance_create_layer(0, 0, "lyr_gui", obj_unit_test);
}
```

#### Load palette controller

Creates the controller, then generates an example palette.

```gml
instance_create_layer(0, 0, "lyr_gui", obj_palette_controller);

example_palette = new obj_palette_controller.palette();
```

⚠️ *Do not assign the new instance to `global.palette_controller`. The Create event sets it. If a duplicate controller
were rejected, the assignment would overwrite the original's reference and Clean Up would skip its palettes.*

ℹ️ *Unless the controller is marked as persistent, leaving the room destroys it and all of its palettes. If it is
persistent, run this code only once, otherwise returning to the room generates another example palette.*

### OBJ_PALETTE_CONTROLLER - CREATE

1. Define constants, soft limits and states.
2. Singleton guard.
3. Declare globals.
4. Initialise constructor.

Each time a palette is generated, the constructor then:

1. Validates the arguments.
2. Sets core variables and imports the arguments.
3. Builds the model.
4. Builds the view.
5. Synchronises the view for the first time.
6. Pushes the palette to the global array.

#### Constants and soft limits

| Macro                          | Value  | Description                                            |
| :----------------------------- | :----- | :----------------------------------------------------- |
| `PALETTE_LIMIT_LINE_BREAK_MIN` | `1`    | Fewest buttons allowed per row.                        |
| `PALETTE_LIMIT_SCALE_MIN`      | `0.05` | Smallest scale allowed.                                |
| `PALETTE_X_GAP`                | `8`    | Horizontal gap between buttons, in pixels.             |
| `PALETTE_Y_GAP`                | `8`    | Vertical gap between buttons, in pixels.               |
| `PALETTE_HOVER_SHRINK`         | `0.1`  | Amount subtracted from the enabled scale when hovered. |

Arguments below a limit are rejected. See [Input validation](#input-validation). The `PALETTE_` prefix avoids name
clashes, as macros are shared by the whole project.

#### Singleton guard

This prevents multiple instances of the palette controller from being created. The constructor contains the logic; the
object itself is just a container. If a controller already exists, the new instance writes a debug message and destroys
itself.

#### Declare globals

| Variable                    | Value | Description                                      |
| :-------------------------- | :---- | :----------------------------------------------- |
| `global.palette_controller` | `id`  | Without this, the guard above can never trigger. |
| `global.palette_list`       | `[]`  | Stores array of palette structs.                 |
| `global.palette_next_id`    | `0`   | The ID that the next palette will be given.      |

#### Initialise constructor

Defines the `palette` constructor. See [Constructor](#constructor) for its parameters.

#### Set core variables

| Variable           | Value                      | Description                                          |
| :----------------- | :------------------------- | :--------------------------------------------------- |
| `is_destroyed`     | `false`                    | Set true by `destroy()`.                             |
| `palette_id`       | `global.palette_next_id++` | Unique ID of this palette.                           |
| `cache_cursor`     | `window_get_cursor()`      | Cursor to restore when no usable button is hovered.  |
| `is_cursor_active` | `false`                    | True while this palette is showing the hand pointer. |

Each argument is also stored under its own name without the leading underscore. The layout
and appearance values are then copied into the model and view. Changing these variables later has no effect on the
palette, except for the four sounds, which are read each time they are played.

#### Build model

| Variable           | Value                         | Description                                        |
| :----------------- | :---------------------------- | :------------------------------------------------- |
| `x_offset`         | `x_offset`                    | Horizontal draw position, in pixels.               |
| `y_offset`         | `y_offset`                    | Vertical draw position, in pixels.                 |
| `x_gap`            | `PALETTE_X_GAP`               | Horizontal gap between buttons, in pixels.         |
| `y_gap`            | `PALETTE_Y_GAP`               | Vertical gap between buttons, in pixels.           |
| `button_width`     | Sprite width × enabled scale  | Width of each button, in pixels.                   |
| `button_height`    | Sprite height × enabled scale | Height of each button, in pixels.                  |
| `button_qty`       | Frames in the enabled sprite  | Number of buttons.                                 |
| `line_break_qty`   | `line_break_qty`              | Buttons per row.                                   |
| `buttons`          | `[]`                          | Button structs, indexed by button ID.              |
| `hovered_id`       | `-1`                          | Button under the pointer, or -1.                   |
| `pressed_id`       | `-1`                          | Button the current press started on, or -1.        |
| `is_single_select` | `false`                       | True when only one button can be active at a time. |
| `is_dirty`         | `true`                        | True when the view needs to be rebuilt.            |

Each struct in `buttons` contains:

| Variable | Value                  | Description                          |
| :------- | :--------------------- | :----------------------------------- |
| `state`  | `PALETTE_STATE.NORMAL` | Current state of the button.         |
| `sticky` | `true`                 | True to toggle, false to click only. |

#### Build view

The view holds `button_positions`, the sprite, scale, alpha and angle for each look, and `scale_hover`, which is the
enabled scale minus `PALETTE_HOVER_SHRINK`.

#### Synchronise view

`sync_view()` returns immediately if the model is not dirty. Otherwise it works out the position and look of every
button, stores them in `view.button_positions`, and sets `is_dirty` to `false`.

A button's row and column come from its ID:

```gml
var _column = _id mod model.line_break_qty;
var _row    = _id div model.line_break_qty;
```

`get_button_id()` does the reverse. It calculates the ID directly from the coordinates instead of checking every button.

#### Execute step code

The step code is not strictly required, because the logic does not depend on any one input device. For example, you can
request via the API that a button is selected. The palette does not care whether a key was pressed on a keyboard or a
button was pressed on a controller. All it cares about is performing the action.

Having said that, `step()` provides an example using the mouse:

1. Sets the hovered button from the mouse position.
2. Stores the hovered button as pressed when the left mouse button goes down.
3. Selects that button on release, but only if the pointer is still over it.
4. Updates the cursor.

It only calls other methods and does not modify the data directly.

ℹ️ *`step()` sets the hovered button from the mouse every frame. To control hovering with another device, replace its
mouse code rather than calling `set_hover()` alongside it.*

#### Execute draw code

`draw()` synchronises the view, then draws each entry in `view.button_positions` with `draw_sprite_ext()`. It does
nothing if the palette has been destroyed.

#### Destroy palette

`destroy()` does the following:

1. Removes the palette from `global.palette_list`.
2. Restores the cursor if this palette changed it.
3. Sets `is_destroyed` to `true` and every other variable to `undefined`.

Calling `destroy()` twice is safe. Most other methods throw an error once a palette has been destroyed.

#### Push data to array

Pushes the entire struct to `global.palette_list`, which the Step, Draw and Clean Up events loop through.

### OBJ_PALETTE_CONTROLLER - STEP

Calls `step()` on each palette in `global.palette_list`, skipping any that have been destroyed.

### OBJ_PALETTE_CONTROLLER - DRAW

Calls `draw()` on each palette in `global.palette_list`, skipping any that have been destroyed. Palettes are drawn in
the order they were created, so the newest appears on top.

### OBJ_PALETTE_CONTROLLER - CLEAN UP

1. **Singleton guard.** A rejected duplicate also triggers Clean Up. The event exits early so that it does not destroy
   the original controller's palettes.
2. **Destroy palettes.** The list is looped through backwards, because `destroy()` removes each palette from it.
   Looping forwards would skip every other palette.
3. **Release controller.** Sets `global.palette_controller` to `noone`.

### OBJ_UNIT_TEST - CREATE

Runs the project's unit tests. It is only created when a CI environment is detected. See [Unit testing](#unit-testing).

### INPUT VALIDATION SCRIPT

Registers one schema per function when the game starts, before the first room. A schema is an array of rules, one for
each argument, in the same order.

| Stage | Contents                                                         |
| :---- | :--------------------------------------------------------------- |
| `0`   | Storage for the schemas                                          |
| `1`   | `validate()` and the functions that check a value against a rule |
| `2`   | Checks that each schema is well formed when it is registered     |
| `3`   | The palette's schemas                                            |

Only stage 3 is specific to this project. A mistake in a schema throws an error starting with `SCHEMA ERROR` when the
game starts. The comments at the top of the script describe every rule type and option.

`play_sound()` has no schema, because it is internal and is expected to ignore sounds that do not exist.

## KNOWN LIMITATIONS

- **Room coordinates only.** `step()` uses `mouse_x` and `mouse_y`, which match the Draw event. To draw in the Draw GUI
  event instead, change `step()` to pass `device_mouse_x_to_gui(0)` and `device_mouse_y_to_gui(0)` to
  `get_button_id()`. Placing the controller on a layer named `lyr_gui` does not make it draw in GUI space.
- **Overlapping palettes.** Each palette handles input separately, so one click can select a button in both.
- **Shared cursor.** Other code that sets the cursor every step can override the hand pointer. The grid project's
  `set_cursor()` does this if both controllers share a room.
- **Frame counts are not compared.** Validation does not check that the three sprites have the same number of frames.
- **Fixed layout.** Position, gaps and sprites cannot be changed through the API after a palette is generated.
- **Selections are not saved.** To keep one between rooms or sessions, store the result of `get_active_ids()` and
  restore it with `set_state()`.

## TROUBLESHOOTING

| Problem                                         | Likely cause                                           |
| :---------------------------------------------- | :----------------------------------------------------- |
| Clicks land beside the buttons.                 | Sprite origin is not top-left, or drawing in Draw GUI. |
| A button shows the wrong image when toggled.    | The sprites have different numbers of frames.          |
| A change to `model` does not appear.            | `is_dirty` was not set. Use the API instead.           |
| `PALETTE INSTANCE HAS BEEN DESTROYED`           | Method called after `destroy()` or a room change.      |
| `NO SCHEMA REGISTERED UNDER THIS NAME`          | The function has no schema in the validation script.   |
| `Palette controller already exists` in the log. | A duplicate was rejected. The original is unaffected.  |

## EXTENDING THE PALETTE

When adding an API method that changes a palette:

1. Call `guard_alive()` first.
2. Call `validate()` next, and register a schema under the same name in stage 3 of the validation script.
3. Check any button ID with `is_valid_id()`.
4. Change the model only, never the view.
5. Set `model.is_dirty` to `true`.
6. Define the method above the Finalise section `[4]`, and add its tag to the overview at the top of the Create event.

When adding a button state, add it to `PALETTE_STATE`, give it a look in `sync_view()`, and decide how
`select_button()` should treat it.

## CONTACT INFORMATION

Author: Daniel Mallett (Monkey Knuckles)

If you have any problems with the repository or have any suggestions please contact us at <info@ninjamonkeygames.com>.

You may also contact us via our [website](https://ninjamonkeygames.com).

Any bugs should be raised as an [issue](https://github.com/NinjaMonkeyGames/project-name-here/issues) on GitHub.

---

## COPYRIGHT

*NinjaMonkeyGames™ Copyright © 2026 All rights reserved.*
