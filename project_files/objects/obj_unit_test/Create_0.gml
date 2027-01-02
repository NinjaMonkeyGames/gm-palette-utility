// =============================================================================
// UNIT TESTS: CREATE EVENT
// =============================================================================
// Runs a series of unit tests on the palette's inputs. Created by rm_main when a
// CI environment is detected.
//
// 0   Setup
//     0.1 Crash handler & counters                0.2 Controller
//     0.3 Result helpers    0.4 Constructor helpers
// 1   General validation
// 2   Constructor inputs
//     2.0 Valid arguments
//     2.1 Sprites           2.2 Scales            2.3 Alphas
//     2.4 Angles            2.5 Offsets           2.6 Line break
//     2.7 Sounds            2.8 Constructor calls validate
// 3   Method inputs
//     3.1 Test palette      3.2 is_valid_id       3.3 get_button_id
//     3.4 set_state         3.5 select_button     3.6 set_hover
//     3.7 set_pressed       3.8 get_state         3.9 set_sticky
//     3.10 set_single_select
//     3.11 Remove test palette
// 4   Summary
// =============================================================================


// [0] SETUP //

// Crash handler & counters [0.1]
// Without the handler, an error outside a test opens GameMaker's error window. Nobody can
// close it in CI, so the job would hang. This logs the error and lets the game close.

exception_unhandled_handler(function(_error)
{
    show_debug_message("[FAIL] Game crashed: " + string(_error));
    return 0;
});

global.test_pass = 0;
global.test_fail = 0;

// Controller [0.2]
// rm_main creates this object before the palette controller, so create the controller
// here if needed. The one rm_main creates afterwards is then rejected by the singleton
// guard, which is harmless.

if (!instance_exists(obj_palette_controller))
{
    instance_create_layer(0, 0, "lyr_gui", obj_palette_controller);
}

// Result helpers [0.3]

/**
 @function test_result()
 @description Records and logs the result of one test.
 @param {String} _name   Test name.
 @param {Bool}   _passed Whether the test passed.
 @param {String} [_info] Extra detail, shown on failure.
 */
test_result = function(_name, _passed, _info = "")
{
    if (_passed)
    {
        global.test_pass++;
        show_debug_message("[PASS] " + _name);
    }
    else
    {
        global.test_fail++;
        show_debug_message("[FAIL] " + _name + " - " + _info);
    }
};

/**
 @function test_accepts()
 @description Passes if the function runs without an error.
 @param {String}   _name Test name.
 @param {Function} _func Function to run.
 */
test_accepts = function(_name, _func)
{
    try
    {
        _func();
        test_result(_name, true);
    }
    catch (_error)
    {
        test_result(_name, false, "unexpected error: " + string(_error));
    }
};

/**
 @function test_rejects()
 @description Passes if the function throws an error containing the expected text.
 @param {String}   _name     Test name.
 @param {Function} _func     Function to run.
 @param {String}   _expected Text the error must contain, in uppercase. Blank accepts any error.
 */
test_rejects = function(_name, _func, _expected)
{
    var _message = undefined;

    try
    {
        _func();
    }
    catch (_error)
    {
        _message = string(_error);
    }

    if (is_undefined(_message))
    {
        test_result(_name, false, "no error was thrown");
        return;
    }

    test_result(_name, _expected == "" || string_pos(_expected, _message) > 0, "wrong error: " + _message);
};

/**
 @function test_equal()
 @description Passes if the function returns the expected value.
 @param {String}   _name     Test name.
 @param {Function} _func     Function to run.
 @param {Any}      _expected Value it should return.
 */
test_equal = function(_name, _func, _expected)
{
    try
    {
        var _actual = _func();

        test_result(_name, _actual == _expected, "expected " + string(_expected) + ", got " + string(_actual));
    }
    catch (_error)
    {
        test_result(_name, false, "unexpected error: " + string(_error));
    }
};

// Constructor helpers [0.4]
// These check one constructor argument at a time, by passing a full set of valid
// arguments to validate() with that one replaced. Each module sets arg_function and
// arg_defaults before using them.

arg_function = "";           // Name the constructor's schema is registered under.
arg_defaults = [];           // One valid value per argument, in order.
arg_index    = 0;
arg_value    = undefined;

run_arg = function()
{
    var _args = [arg_function];

    for (var _i = 0; _i < array_length(arg_defaults); ++_i)
    {
        array_push(_args, (_i == arg_index) ? arg_value : arg_defaults[_i]);
    }

    script_execute_ext(validate, _args);
};

/**
 @function accepts_arg()
 @description Passes if the constructor's schema accepts a value for one argument.
 @param {Real}   _index Argument number, from 0.
 @param {Any}    _value Value to try.
 @param {String} _name  Test name.
 */
accepts_arg = function(_index, _value, _name)
{
    arg_index = _index;
    arg_value = _value;
    test_accepts(arg_function + " arg " + string(_index) + " accepts " + _name, run_arg);
};

/**
 @function rejects_arg()
 @description Passes if the constructor's schema rejects a value for one argument.
 @param {Real}   _index  Argument number, from 0.
 @param {Any}    _value  Value to try.
 @param {String} _name   Test name.
 @param {String} _reason Text the error must contain.
 */
rejects_arg = function(_index, _value, _name, _reason)
{
    arg_index = _index;
    arg_value = _value;
    test_rejects(arg_function + " arg " + string(_index) + " rejects " + _name, run_arg, _reason);
};


// [1] GENERAL VALIDATION //

test_rejects("validate rejects an unknown function name", function()
{
    validate("no_such_function", 0);
}, "NO SCHEMA REGISTERED");

test_rejects("validate rejects too many arguments", function()
{
    schema_register("unit_test", [{ type: "bool" }]);
    validate("unit_test", true, 1);
}, "GOT 2 ARGUMENTS");


// [2] CONSTRUCTOR INPUTS //

// Valid arguments [2.0]

arg_function = "palette";

arg_defaults =
[
    spr_enabled, spr_disabled, spr_inset,       // Args 0 to 2
    0.5, 0.4, 0.45,                             // Args 3 to 5
    1, 1, 1,                                    // Args 6 to 8
    0, 0, 0,                                    // Args 9 to 11
    128, 128,                                   // Args 12 and 13
    10,                                         // Arg 14
    snd_click, snd_hover, snd_inset, snd_disabled    // Args 15 to 18
];

// Sprites [2.1]
// The wrong kind of asset only has to cause an error, as the wording can come from
// GameMaker itself.

for (var _i = 0; _i <= 2; ++_i)
{
    accepts_arg(_i, spr_enabled, "a sprite");
    rejects_arg(_i, "sprite", "a string", "ARG " + string(_i) + ": EXPECTED AN ASSET");
    rejects_arg(_i, undefined, "undefined", "ARG " + string(_i) + ": EXPECTED AN ASSET");
    rejects_arg(_i, snd_click, "a sound", "");
}

// Scales [2.2]

for (var _i = 3; _i <= 5; ++_i)
{
    accepts_arg(_i, PALETTE_LIMIT_SCALE_MIN, "the minimum");
    accepts_arg(_i, 2, "a large scale");
    rejects_arg(_i, PALETTE_LIMIT_SCALE_MIN / 2, "a value below the minimum", "BELOW MIN");
    rejects_arg(_i, 0, "zero", "BELOW MIN");
    rejects_arg(_i, -1, "a negative", "BELOW MIN");
    rejects_arg(_i, "1", "a string", "ARG " + string(_i) + ": EXPECTED A REAL");
    rejects_arg(_i, undefined, "undefined", "ARG " + string(_i) + ": EXPECTED A REAL");
}

// Alphas [2.3]

for (var _i = 6; _i <= 8; ++_i)
{
    accepts_arg(_i, 0, "0");
    accepts_arg(_i, 0.5, "0.5");
    accepts_arg(_i, 1, "1");
    rejects_arg(_i, -0.5, "a value below 0", "BELOW MIN");
    rejects_arg(_i, 1.5, "a value above 1", "ABOVE MAX");
    rejects_arg(_i, "1", "a string", "ARG " + string(_i) + ": EXPECTED A REAL");
}

// Angles [2.4]

for (var _i = 9; _i <= 11; ++_i)
{
    accepts_arg(_i, 45.5, "a decimal");
    accepts_arg(_i, -90, "a negative");
    accepts_arg(_i, 720, "more than a full turn");
    rejects_arg(_i, "90", "a string", "ARG " + string(_i) + ": EXPECTED A REAL");
}

// Offsets [2.5]

for (var _i = 12; _i <= 13; ++_i)
{
    accepts_arg(_i, 0, "0");
    accepts_arg(_i, -64, "a negative");
    accepts_arg(_i, 10000, "a position beyond the window");
    rejects_arg(_i, "128", "a string", "ARG " + string(_i) + ": EXPECTED A REAL");
    rejects_arg(_i, NaN, "NaN", "ARG " + string(_i) + ": EXPECTED A REAL");
}

// Line break [2.6]

accepts_arg(14, PALETTE_LIMIT_LINE_BREAK_MIN, "the minimum");
accepts_arg(14, 1000, "a large number");
rejects_arg(14, 0, "zero", "BELOW MIN");
rejects_arg(14, -1, "a negative", "BELOW MIN");
rejects_arg(14, 2.5, "a decimal", "EXPECTED A WHOLE NUMBER");
rejects_arg(14, 2147483648, "a number too big for int32", "DOES NOT FIT");
rejects_arg(14, "10", "a string", "ARG 14: EXPECTED AN INT32");

// Sounds [2.7]

for (var _i = 15; _i <= 18; ++_i)
{
    accepts_arg(_i, snd_click, "a sound");
    rejects_arg(_i, -1, "-1", "ARG " + string(_i) + ": EXPECTED AN ASSET");
    rejects_arg(_i, "sound", "a string", "ARG " + string(_i) + ": EXPECTED AN ASSET");
    rejects_arg(_i, spr_enabled, "a sprite", "");
}

// Constructor calls validate [2.8]
// The tests above check the schema. These check that the constructor uses it, and passes
// its first and last arguments in the right order.

test_rejects("palette constructor checks its first argument", function()
{
    var _palette = new obj_palette_controller.palette("sprite");
}, "PALETTE ARG 0:");

test_rejects("palette constructor checks its last argument", function()
{
    var _palette = new obj_palette_controller.palette(,,,,,,,,,,,,,,,,,,"sound");
}, "PALETTE ARG 18:");


// [3] METHOD INPUTS //

// Test palette [3.1]
// Uses the constructor defaults. If this fails, the methods cannot be tested. Sounds are
// silenced, as they are not part of these tests.

test_palette = undefined;

test_accepts("palette constructor accepts its defaults", function()
{
    test_palette = new obj_palette_controller.palette();
});

if (!is_undefined(test_palette))
{
    test_palette.sound_click    = -1;
    test_palette.sound_hover    = -1;
    test_palette.sound_inset    = -1;
    test_palette.sound_disabled = -1;

    too_high_id = test_palette.model.button_qty; // One above the last button ID.

    // is_valid_id [3.2]

    test_equal("is_valid_id accepts the first button",
        function() { return test_palette.is_valid_id(0); }, true);
    test_equal("is_valid_id accepts the last button",
        function() { return test_palette.is_valid_id(too_high_id - 1); }, true);
    test_equal("is_valid_id returns false for -1",
        function() { return test_palette.is_valid_id(-1); }, false);
    test_equal("is_valid_id returns false for an ID that is too high",
        function() { return test_palette.is_valid_id(too_high_id); }, false);
    test_rejects("is_valid_id rejects a decimal", function() { test_palette.is_valid_id(0.5); }, "IS_VALID_ID ARG 0:");
    test_rejects("is_valid_id rejects a string", function() { test_palette.is_valid_id("0"); }, "IS_VALID_ID ARG 0:");

    // get_button_id [3.3]

    test_equal("get_button_id finds the first button", function()
    {
        return test_palette.get_button_id(test_palette.model.x_offset + 1, test_palette.model.y_offset + 1);
    }, 0);

    test_equal("get_button_id returns -1 outside the palette", function()
    {
        return test_palette.get_button_id(test_palette.model.x_offset - 1, test_palette.model.y_offset);
    }, -1);

    test_accepts("get_button_id accepts no arguments", function() { test_palette.get_button_id(); });
    test_rejects("get_button_id rejects a string x", function() { test_palette.get_button_id("0", 0); },
        "GET_BUTTON_ID ARG 0:");
    test_rejects("get_button_id rejects a string y", function() { test_palette.get_button_id(0, "0"); },
        "GET_BUTTON_ID ARG 1:");

    // set_state [3.4]

    test_equal("set_state accepts ACTIVE", function()
    {
        test_palette.set_state(0, PALETTE_STATE.ACTIVE);
        return test_palette.get_state(0);
    }, PALETTE_STATE.ACTIVE);

    test_equal("set_state accepts DISABLED", function()
    {
        test_palette.set_state(0, PALETTE_STATE.DISABLED);
        return test_palette.get_state(0);
    }, PALETTE_STATE.DISABLED);

    test_equal("set_state accepts NORMAL", function()
    {
        test_palette.set_state(0, PALETTE_STATE.NORMAL);
        return test_palette.get_state(0);
    }, PALETTE_STATE.NORMAL);

    test_rejects("set_state rejects an unknown state", function() { test_palette.set_state(0, 99); },
        "SET_STATE ARG 1:");
    test_rejects("set_state rejects a missing state", function() { test_palette.set_state(0); }, "SET_STATE ARG 1:");

    test_accepts("set_state accepts a valid ID", function() { test_palette.set_state(0, PALETTE_STATE.NORMAL); });
    test_accepts("set_state accepts -1", function() { test_palette.set_state(-1, PALETTE_STATE.NORMAL); });
    test_accepts("set_state accepts an ID that is too high",
        function() { test_palette.set_state(too_high_id, PALETTE_STATE.NORMAL); });
    test_rejects("set_state rejects an ID below -1", function() { test_palette.set_state(-2, PALETTE_STATE.NORMAL); },
        "SET_STATE ARG 0:");
    test_rejects("set_state rejects a decimal ID", function() { test_palette.set_state(0.5, PALETTE_STATE.NORMAL); },
        "SET_STATE ARG 0:");
    test_rejects("set_state rejects a string ID", function() { test_palette.set_state("0", PALETTE_STATE.NORMAL); },
        "SET_STATE ARG 0:");

    // select_button [3.5]

    test_accepts("select_button accepts a valid ID", function() { test_palette.select_button(0); });
    test_accepts("select_button accepts -1", function() { test_palette.select_button(-1); });
    test_accepts("select_button accepts an ID that is too high",
        function() { test_palette.select_button(too_high_id); });
    test_rejects("select_button rejects an ID below -1", function() { test_palette.select_button(-2); },
        "SELECT_BUTTON ARG 0:");
    test_rejects("select_button rejects a decimal ID", function() { test_palette.select_button(0.5); },
        "SELECT_BUTTON ARG 0:");
    test_rejects("select_button rejects a string ID", function() { test_palette.select_button("0"); },
        "SELECT_BUTTON ARG 0:");

    // set_hover [3.6]

    test_accepts("set_hover accepts a valid ID", function() { test_palette.set_hover(0); });
    test_accepts("set_hover accepts -1", function() { test_palette.set_hover(-1); });
    test_accepts("set_hover accepts an ID that is too high", function() { test_palette.set_hover(too_high_id); });
    test_rejects("set_hover rejects an ID below -1", function() { test_palette.set_hover(-2); }, "SET_HOVER ARG 0:");
    test_rejects("set_hover rejects a decimal ID", function() { test_palette.set_hover(0.5); }, "SET_HOVER ARG 0:");
    test_rejects("set_hover rejects a string ID", function() { test_palette.set_hover("0"); }, "SET_HOVER ARG 0:");

    // set_pressed [3.7]

    test_accepts("set_pressed accepts a valid ID", function() { test_palette.set_pressed(0); });
    test_accepts("set_pressed accepts -1", function() { test_palette.set_pressed(-1); });
    test_accepts("set_pressed accepts an ID that is too high", function() { test_palette.set_pressed(too_high_id); });
    test_rejects("set_pressed rejects an ID below -1", function() { test_palette.set_pressed(-2); },
        "SET_PRESSED ARG 0:");
    test_rejects("set_pressed rejects a decimal ID", function() { test_palette.set_pressed(0.5); },
        "SET_PRESSED ARG 0:");
    test_rejects("set_pressed rejects a string ID", function() { test_palette.set_pressed("0"); },
        "SET_PRESSED ARG 0:");

    // get_state [3.8]

    test_equal("get_state returns undefined for -1",
        function() { return test_palette.get_state(-1); }, undefined);
    test_equal("get_state returns undefined for an ID that is too high",
        function() { return test_palette.get_state(too_high_id); }, undefined);
    test_accepts("get_state accepts a valid ID", function() { test_palette.get_state(0); });
    test_accepts("get_state accepts -1", function() { test_palette.get_state(-1); });
    test_accepts("get_state accepts an ID that is too high", function() { test_palette.get_state(too_high_id); });
    test_rejects("get_state rejects an ID below -1", function() { test_palette.get_state(-2); }, "GET_STATE ARG 0:");
    test_rejects("get_state rejects a decimal ID", function() { test_palette.get_state(0.5); }, "GET_STATE ARG 0:");
    test_rejects("get_state rejects a string ID", function() { test_palette.get_state("0"); }, "GET_STATE ARG 0:");

    // set_sticky [3.9]

    test_accepts("set_sticky accepts false", function() { test_palette.set_sticky(0, false); });
    test_accepts("set_sticky accepts true", function() { test_palette.set_sticky(0, true); });
    test_rejects("set_sticky rejects 1", function() { test_palette.set_sticky(0, 1); }, "SET_STICKY ARG 1:");
    test_rejects("set_sticky rejects a missing value", function() { test_palette.set_sticky(0); }, "SET_STICKY ARG 1:");
    test_accepts("set_sticky accepts a valid ID", function() { test_palette.set_sticky(0, true); });
    test_accepts("set_sticky accepts -1", function() { test_palette.set_sticky(-1, true); });
    test_accepts("set_sticky accepts an ID that is too high",
        function() { test_palette.set_sticky(too_high_id, true); });
    test_rejects("set_sticky rejects an ID below -1", function() { test_palette.set_sticky(-2, true); },
        "SET_STICKY ARG 0:");
    test_rejects("set_sticky rejects a decimal ID", function() { test_palette.set_sticky(0.5, true); },
        "SET_STICKY ARG 0:");
    test_rejects("set_sticky rejects a string ID", function() { test_palette.set_sticky("0", true); },
        "SET_STICKY ARG 0:");

    // set_single_select [3.10]

    test_accepts("set_single_select accepts true", function() { test_palette.set_single_select(true); });
    test_accepts("set_single_select accepts false", function() { test_palette.set_single_select(false); });
    test_rejects("set_single_select rejects 1", function() { test_palette.set_single_select(1); },
        "SET_SINGLE_SELECT ARG 0:");
    test_rejects("set_single_select rejects a missing value", function() { test_palette.set_single_select(); },
        "SET_SINGLE_SELECT ARG 0:");

    // Remove test palette [3.11]

    test_palette.destroy();
}


// [4] SUMMARY //

show_debug_message("==============================================");
show_debug_message("UNIT TESTS COMPLETE: " + string(global.test_pass) + " passed, "
    + string(global.test_fail) + " failed.");
show_debug_message("==============================================");

// The exit code is always 0. CI reads the result from the summary and [FAIL] lines above, so
// don't change their wording.

game_end(0);
