// =============================================================================
// PALETTE CONTROLLER: DRAW EVENT [Phase 6]
// =============================================================================

// Run each palette's draw [6.1]

for (var _i = 0; _i < array_length(global.palette_list); ++_i)
{
    var _palette = global.palette_list[_i];

    if (!_palette.is_destroyed) then _palette.draw();
}
