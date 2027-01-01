// =============================================================================
// PALETTE CONTROLLER: CREATE EVENT [Phases 0-4]
// =============================================================================
//
// CREATE EVENT
//   0   Constants, soft limits & states
//       0.1 Line break   0.2 Scale   0.3 Layout   0.4 Button states
//   1   Controller initialisation
//       1.1 Singleton guard (paired with Clean Up 7.1)   1.2 Globals
//   2   Constructor setup
//       2.1 Constructor   2.2 Core variables   2.3 Arguments
//   3   Palette API
//       3.1a model            3.1b view
//       3.1c sync_view
//       3.2a guard_alive      3.2b is_valid_id
//       3.2c play_sound       3.2d get_button_id
//       3.2e set_state        3.2f select_button
//       3.2g set_hover        3.2h set_pressed
//       3.2i set_cursor       3.2j get_state
//       3.2k get_active_ids   3.2l set_sticky
//       3.2m set_single_select
//       3.3a step             3.3b draw
//       3.3c destroy
//   4   Finalise: initial build & registration
//
// OTHER EVENTS
//   5   Step:     5.1 run each palette's step
//   6   Draw:     6.1 run each palette's draw
//   7   Clean Up: 7.1 singleton guard (ignore rejected duplicates)
//                 7.2 destroy palettes (reverse order)
//                 7.3 release the controller reference
// =============================================================================

// Line break limit [0.1]

#macro PALETTE_LIMIT_LINE_BREAK_MIN 1

// Scale limit [0.2]

#macro PALETTE_LIMIT_SCALE_MIN 0.05

// Layout [0.3]

#macro PALETTE_X_GAP 8
#macro PALETTE_Y_GAP 8
#macro PALETTE_HOVER_SHRINK 0.1    // Subtracted from the enabled scale on hover.

// Button states [0.4]

enum PALETTE_STATE
{
    NORMAL,
    ACTIVE,    // Toggled on (drawn inset).
    DISABLED
}

// Singleton guard [1.1]
// Uses its own global, so it can share a room with other singleton controllers.
// A rejected duplicate still fires its Clean Up event, which is why Clean Up
// opens with its own guard [7.1].

if (variable_global_exists("palette_controller") && instance_exists(global.palette_controller))
{
    show_debug_message("Palette controller already exists. Duplicate instance destroyed.");
    instance_destroy();
    exit;
}

// Globals [1.2]

global.palette_controller = id;    // Required by the singleton guard.
global.palette_list       = [];    // Active palette structs.
global.palette_next_id    = 0;     // Next unique palette ID.

// Constructor [2.1]

/**
 @function palette
 @description Creates a 2D palette of buttons with sound effects and cursor swapping.
 One button is made per frame of the enabled sprite.
 @param {Asset.GMSprite} [_sprite_enabled]  Sprite when enabled.
 @param {Asset.GMSprite} [_sprite_disabled] Sprite when disabled.
 @param {Asset.GMSprite} [_sprite_inset]    Sprite when inset.
 @param {Real}           [_scale_enabled]   Scale when enabled. Also sets the button size.
 @param {Real}           [_scale_disabled]  Scale when disabled.
 @param {Real}           [_scale_inset]     Scale when inset.
 @param {Real}           [_alpha_enabled]   Alpha when enabled.
 @param {Real}           [_alpha_disabled]  Alpha when disabled.
 @param {Real}           [_alpha_inset]     Alpha when inset.
 @param {Real}           [_angle_enabled]   Angle when enabled.
 @param {Real}           [_angle_disabled]  Angle when disabled.
 @param {Real}           [_angle_inset]     Angle when inset.
 @param {Real}           [_x_offset]        Horizontal draw position.
 @param {Real}           [_y_offset]        Vertical draw position.
 @param {Real}           [_line_break_qty]  Buttons per row before wrapping.
 @param {Asset.GMSound}  [_sound_click]     Played when a button is toggled off, or a non-sticky button is clicked.
 @param {Asset.GMSound}  [_sound_hover]     Played when a button is hovered.
 @param {Asset.GMSound}  [_sound_inset]     Played when a button is toggled on.
 @param {Asset.GMSound}  [_sound_disabled]  Played when a disabled button is clicked.
 @returns {Struct.palette}
 */

function palette
(
    _sprite_enabled = spr_enabled, _sprite_disabled = spr_disabled, _sprite_inset = spr_inset,
    _scale_enabled = 0.5, _scale_disabled = 0.4, _scale_inset = 0.45,
    _alpha_enabled = 1, _alpha_disabled = 1, _alpha_inset = 1,
    _angle_enabled = 0, _angle_disabled = 0, _angle_inset = 0,
    _x_offset = 128, _y_offset = 128,
    _line_break_qty = 10,
    _sound_click = snd_click, _sound_hover = snd_hover,
    _sound_inset = snd_inset, _sound_disabled = snd_disabled
)
constructor
{
    validate("palette",
        _sprite_enabled, _sprite_disabled, _sprite_inset,
        _scale_enabled, _scale_disabled, _scale_inset,
        _alpha_enabled, _alpha_disabled, _alpha_inset,
        _angle_enabled, _angle_disabled, _angle_inset,
        _x_offset, _y_offset,
        _line_break_qty,
        _sound_click, _sound_hover,
        _sound_inset, _sound_disabled);

    // Core variables [2.2]

    is_destroyed     = false;
    palette_id       = global.palette_next_id++;
    cache_cursor     = window_get_cursor();
    is_cursor_active = false;    // True while this palette is showing the hand pointer.

    // Arguments [2.3]

    sprite_enabled  = _sprite_enabled;
    sprite_disabled = _sprite_disabled;
    sprite_inset    = _sprite_inset;
    scale_enabled   = _scale_enabled;
    scale_disabled  = _scale_disabled;
    scale_inset     = _scale_inset;
    alpha_enabled   = _alpha_enabled;
    alpha_disabled  = _alpha_disabled;
    alpha_inset     = _alpha_inset;
    angle_enabled   = _angle_enabled;
    angle_disabled  = _angle_disabled;
    angle_inset     = _angle_inset;
    x_offset        = _x_offset;
    y_offset        = _y_offset;
    line_break_qty  = _line_break_qty;
    sound_click     = _sound_click;
    sound_hover     = _sound_hover;
    sound_inset     = _sound_inset;
    sound_disabled  = _sound_disabled;

    // Model: palette state [3.1a]

    model =
    {
        x_offset         : x_offset,
        y_offset         : y_offset,
        x_gap            : PALETTE_X_GAP,
        y_gap            : PALETTE_Y_GAP,
        button_width     : sprite_get_width(sprite_enabled)  * scale_enabled,
        button_height    : sprite_get_height(sprite_enabled) * scale_enabled,
        button_qty       : sprite_get_number(sprite_enabled),
        line_break_qty   : line_break_qty,
        buttons          : [],    // State of each button, indexed by button ID.
        hovered_id       : -1,    // Button under the pointer, or -1.
        pressed_id       : -1,    // Button the current press started on, or -1.
        is_single_select : false, // True = only one button can be active at a time.
        is_dirty         : true,
    };

    for (var _id = 0; _id < model.button_qty; ++_id)
    {
        array_push(model.buttons,
        {
            state  : PALETTE_STATE.NORMAL,
            sticky : false,					// True = toggles, false = click only.
        });
    }

    // View: appearance & rendering data [3.1b]

    view =
    {
        button_positions : [],    // Cached draw data for each button.
        sprite_enabled   : sprite_enabled,
        sprite_disabled  : sprite_disabled,
        sprite_inset     : sprite_inset,
        scale_enabled    : scale_enabled,
        scale_disabled   : scale_disabled,
        scale_inset      : scale_inset,
        scale_hover      : max(PALETTE_LIMIT_SCALE_MIN, scale_enabled - PALETTE_HOVER_SHRINK),
        alpha_enabled    : alpha_enabled,
        alpha_disabled   : alpha_disabled,
        alpha_inset      : alpha_inset,
        angle_enabled    : angle_enabled,
        angle_disabled   : angle_disabled,
        angle_inset      : angle_inset,
    };

    // sync_view [3.1c]

    /**
     @function sync_view()
     @description Rebuilds the button draw data if the model is dirty.
     */
    static sync_view = function()
    {
        guard_alive();

        if (!model.is_dirty) then return;

        // Reset previous build

        view.button_positions = [];

        // Button draw data

        for (var _id = 0; _id < model.button_qty; ++_id)
        {
            var _column     = _id mod model.line_break_qty;
            var _row        = _id div model.line_break_qty;
            var _is_hovered = (_id == model.hovered_id);

            // Only looks pressed while the pointer is still over the button.
            var _is_pressed = _is_hovered && (_id == model.pressed_id);

            // Default look: enabled
            var _sprite = view.sprite_enabled;
            var _scale  = view.scale_enabled;
            var _alpha  = view.alpha_enabled;
            var _angle  = view.angle_enabled;

            switch (model.buttons[_id].state)
            {
                case PALETTE_STATE.DISABLED:

                    _sprite = view.sprite_disabled;
                    _scale  = view.scale_disabled;
                    _alpha  = view.alpha_disabled;
                    _angle  = view.angle_disabled;

                break;

                case PALETTE_STATE.ACTIVE:

                    // Pressing an active button previews it popping back out.
                    if (!_is_pressed)
                    {
                        _sprite = view.sprite_inset;
                        _scale  = view.scale_inset;
                    }

                    _alpha = view.alpha_inset;
                    _angle = view.angle_inset;

                break;

                default: // PALETTE_STATE.NORMAL

                    if (_is_pressed)
                    {
                        _sprite = view.sprite_inset;
                        _scale  = view.scale_inset;
                    }
                    else if (_is_hovered)
                    {
                        _scale = view.scale_hover;
                    }

                break;
            }

            array_push(view.button_positions,
            {
                x      : model.x_offset + (_column * (model.button_width  + model.x_gap)),
                y      : model.y_offset + (_row    * (model.button_height + model.y_gap)),
                sprite : _sprite,
                index  : _id,
                scale  : _scale,
                alpha  : _alpha,
                angle  : _angle,
            });
        }

        model.is_dirty = false;
    }

    // guard_alive [3.2a]

    /**
     @function guard_alive()
     @description Throws if this palette has been destroyed.
     */
    static guard_alive = function()
    {
        if (is_destroyed) then throw "PALETTE INSTANCE HAS BEEN DESTROYED";
    }

    // is_valid_id [3.2b]

    /**
     @function is_valid_id()
     @description Checks that a button ID exists in this palette.
     @param {Real} _id Button ID.
     @returns {Bool}
     */
    static is_valid_id = function(_id)
    {
        validate("is_valid_id", _id);

        return (_id >= 0 && _id < model.button_qty);
    }

    // play_sound [3.2c]

    /**
     @function play_sound()
     @description Plays a sound once, if it exists.
     @param {Asset.GMSound} _sound Sound to play.
     */
    static play_sound = function(_sound)
    {
        if (audio_exists(_sound)) then audio_play_sound(_sound, 0, false);
    }

    // get_button_id [3.2d]

    /**
     @function get_button_id()
     @description Gets the button at a point. Gaps between buttons do not count.
     @param {Real} [_x] X coordinate (default: mouse).
     @param {Real} [_y] Y coordinate (default: mouse).
     @returns {Real} Button ID, or -1 if there is none.
     */
    static get_button_id = function(_x = mouse_x, _y = mouse_y)
    {
        guard_alive();
        validate("get_button_id", _x, _y);

        var _pitch_x = model.button_width  + model.x_gap;
        var _pitch_y = model.button_height + model.y_gap;
        var _local_x = _x - model.x_offset;
        var _local_y = _y - model.y_offset;
        var _column  = floor(_local_x / _pitch_x);
        var _row     = floor(_local_y / _pitch_y);

        // Outside the palette
        if (_column < 0 || _column >= model.line_break_qty || _row < 0) then return -1;

        // In the gap after a button
        if (_local_x - (_column * _pitch_x) > model.button_width)  then return -1;
        if (_local_y - (_row    * _pitch_y) > model.button_height) then return -1;

        var _id = (_row * model.line_break_qty) + _column;

        // The last row may be part filled.
        return is_valid_id(_id) ? _id : -1;
    }

    // set_state [3.2e]

    /**
     @function set_state()
     @description Sets the state of a button. In single select mode, activating a
     button returns any other active button to normal.
     @param {Real} _id    Button ID.
     @param {Real} _state PALETTE_STATE value.
     */
    static set_state = function(_id, _state)
    {
        guard_alive();
        validate("set_state", _id, _state);

        if (!is_valid_id(_id)) then return;

        if (model.is_single_select && _state == PALETTE_STATE.ACTIVE)
        {
            for (var _i = 0; _i < model.button_qty; ++_i)
            {
                var _button = model.buttons[_i];

                if (_button.state == PALETTE_STATE.ACTIVE) then _button.state = PALETTE_STATE.NORMAL;
            }
        }

        model.buttons[_id].state = _state;
        model.is_dirty = true;
    }

    // select_button [3.2f]

    /**
     @function select_button()
     @description Clicks a button: toggles it if sticky, and plays the matching sound.
     Works with any input device.
     @param {Real} _id Button ID.
     */
    static select_button = function(_id)
    {
        guard_alive();
        validate("select_button", _id);

        if (!is_valid_id(_id)) then return;

        var _button = model.buttons[_id];

        if (_button.state == PALETTE_STATE.DISABLED)
        {
            play_sound(sound_disabled);
            return;
        }

        if (_button.sticky && _button.state == PALETTE_STATE.NORMAL)
        {
            set_state(_id, PALETTE_STATE.ACTIVE);
            play_sound(sound_inset);
            return;
        }

        if (_button.sticky) then set_state(_id, PALETTE_STATE.NORMAL);

        play_sound(sound_click);
    }

    // set_hover [3.2g]

    /**
     @function set_hover()
     @description Sets the hovered button and plays the hover sound when it changes.
     @param {Real} _id Button ID, or -1 for none.
     */
    static set_hover = function(_id)
    {
        guard_alive();
        validate("set_hover", _id);

        if (_id == model.hovered_id) then return;

        model.hovered_id = _id;
        model.is_dirty = true;

        if (is_valid_id(_id) && model.buttons[_id].state != PALETTE_STATE.DISABLED)
        {
            play_sound(sound_hover);
        }
    }

    // set_pressed [3.2h]

    /**
     @function set_pressed()
     @description Sets the button being held down.
     @param {Real} _id Button ID, or -1 for none.
     */
    static set_pressed = function(_id)
    {
        guard_alive();
        validate("set_pressed", _id);

        if (_id == model.pressed_id) then return;

        model.pressed_id = _id;
        model.is_dirty = true;
    }

    // set_cursor [3.2i]

    /**
     @function set_cursor()
     @description Shows the hand pointer while a usable button is hovered.
     The cursor is only touched when that changes.
     */
    static set_cursor = function()
    {
        guard_alive();

        var _id = model.hovered_id;
        var _is_usable = is_valid_id(_id) && model.buttons[_id].state != PALETTE_STATE.DISABLED;

        if (_is_usable == is_cursor_active) then return;

        if (_is_usable)
        {
            if (window_get_cursor() != cr_handpoint) then cache_cursor = window_get_cursor();

            window_set_cursor(cr_handpoint);
        }
        else
        {
            window_set_cursor(cache_cursor);
        }

        is_cursor_active = _is_usable;
    }

    // get_state [3.2j]

    /**
     @function get_state()
     @description Gets the state of a button.
     @param {Real} _id Button ID.
     @returns {Real} PALETTE_STATE value, or undefined if the button does not exist.
     */
    static get_state = function(_id)
    {
        guard_alive();
        validate("get_state", _id);

        return is_valid_id(_id) ? model.buttons[_id].state : undefined;
    }

    // get_active_ids [3.2k]

    /**
     @function get_active_ids()
     @description Gets the IDs of all active buttons, lowest first.
     @returns {Array<Real>} Empty if none are active.
     */
    static get_active_ids = function()
    {
        guard_alive();

        var _active_ids = [];

        for (var _id = 0; _id < model.button_qty; ++_id)
        {
            if (model.buttons[_id].state == PALETTE_STATE.ACTIVE) then array_push(_active_ids, _id);
        }

        return _active_ids;
    }

    // set_sticky [3.2l]

    /**
     @function set_sticky()
     @description Sets whether a button toggles when selected. Its state is not changed.
     @param {Real} _id     Button ID.
     @param {Bool} _sticky True = toggles, false = click only.
     */
    static set_sticky = function(_id, _sticky)
    {
        guard_alive();
        validate("set_sticky", _id, _sticky);

        if (!is_valid_id(_id)) then return;

        model.buttons[_id].sticky = _sticky;
    }

    // set_single_select [3.2m]

    /**
     @function set_single_select()
     @description Sets whether only one button can be active at a time.
     If several are active when this is turned on, only the lowest ID stays active.
     @param {Bool} _enabled True = one at a time, false = any number.
     */
    static set_single_select = function(_enabled)
    {
        guard_alive();
        validate("set_single_select", _enabled);

        model.is_single_select = _enabled;

        if (!_enabled) then return;

        var _active_ids = get_active_ids();

        for (var _i = 1; _i < array_length(_active_ids); ++_i)
        {
            set_state(_active_ids[_i], PALETTE_STATE.NORMAL);
        }
    }

    // step [3.3a]

    /**
     @function step()
     @description Mouse input: hover, press, and select on release.
     */
    static step = function()
    {
        guard_alive();

        set_hover(get_button_id(mouse_x, mouse_y));

        if (mouse_check_button_pressed(mb_left)) then set_pressed(model.hovered_id);

        if (mouse_check_button_released(mb_left))
        {
            // Only counts if released over the button it was pressed on.
            if (model.pressed_id != -1 && model.pressed_id == model.hovered_id)
            {
                select_button(model.pressed_id);
            }

            set_pressed(-1);
        }

        set_cursor();
    }

    // draw [3.3b]

    /**
     @function draw()
     @description Draws the buttons.
     */
    static draw = function()
    {
        if (is_destroyed) then return;

        sync_view();

        var _button_count = array_length(view.button_positions);

        for (var _i = 0; _i < _button_count; ++_i)
        {
            var _button = view.button_positions[_i];

            draw_sprite_ext
            (
                _button.sprite, _button.index,
                _button.x, _button.y,
                _button.scale, _button.scale, _button.angle, c_white, _button.alpha
            );
        }
    }

    // destroy [3.3c]

    /**
     @function destroy()
     @description Unregisters the palette, restores the cursor and clears its data.
     */
    static destroy = function()
    {
        if (is_destroyed) then return;

        var _index = array_get_index(global.palette_list, self);

        if (_index != -1) then array_delete(global.palette_list, _index, 1);

        if (is_cursor_active) then window_set_cursor(cache_cursor);

        is_destroyed = true;

        var _names = variable_struct_get_names(self);

        for (var _i = 0; _i < array_length(_names); ++_i)
        {
            var _name = _names[_i];

            if (_name == "is_destroyed") then continue;
            if (is_method(variable_struct_get(self, _name))) then continue;

            variable_struct_set(self, _name, undefined);
        }
    }

    // Finalise [4]

    sync_view(); // Must follow all static method definitions.

    array_push(global.palette_list, self);
}
