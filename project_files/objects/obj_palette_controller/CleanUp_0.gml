// =============================================================================
// PALETTE CONTROLLER: CLEAN UP EVENT [Phase 7]
// =============================================================================

// Singleton guard [7.1]
// A rejected duplicate also fires Clean Up. It must not tear down the original
// controller's palettes.

if (global.palette_controller != id) then exit;

// Destroy palettes [7.2]
// destroy() removes each palette from the list, so walk it backwards.

for (var _i = array_length(global.palette_list) - 1; _i >= 0; --_i)
{
    global.palette_list[_i].destroy();
}

global.palette_list = [];

// Release controller [7.3]

global.palette_controller = noone;
