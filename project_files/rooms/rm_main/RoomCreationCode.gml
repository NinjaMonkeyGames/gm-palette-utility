// =============================================================================
// INITIALISE PROJECT SCRIPT
// =============================================================================
// 0. Set window caption.
// 1. Unit testing setup.
// 2. Load palette controller and generate example palettes.
// =============================================================================

// [0] SET WINDOW CAPTION //

window_set_caption("Palette Utility v" + GM_version); // Set window caption text. [0.1]


// [1] UNIT TESTING //

/**
 * @description Runs unit tests if it detects a CI environment.
 */

global.debug_enabled = environment_get_variable("CI") != "";
if (global.debug_enabled == true)
{
    global.unit_test = instance_create_layer(0, 0, "lyr_gui", obj_unit_test); // [1.1]
}


// [2] LOAD PALETTE CONTROLLER //

/**
 * @description Loads the palette controller object. Its Create event stores the
 * instance in global.palette_controller, so do not assign that global here: a
 * rejected duplicate would overwrite the original controller's reference.
 */
instance_create_layer(0, 0, "lyr_gui", obj_palette_controller); // Generate instance of palette controller object. [2.1]

// Generate example palette instances [2.2]
// Buttons come from the frames of the enabled sprite, so no tile data is needed.

// Generate example palette instance (uses constructor defaults).
example_palette = new obj_palette_controller.palette();

// Generate secondary palette instance with custom offset.
//example_palette_0 = new obj_palette_controller.palette(,,,,,,,,,,,,128, 400);

// Example button states [2.3]

//example_palette.set_state(0, PALETTE_STATE.ACTIVE);   // Start with the first button toggled on.
//example_palette.set_state(1, PALETTE_STATE.DISABLED); // Disable the second button.
//example_palette.set_sticky(2, false);                 // Make the third button click only.
//example_palette.set_single_select(true);              // Allow only one active button at a time.
