// ============================================================
// HATO_fnc_keyHandler
// Purpose : Register a Display 46 KeyDown event handler that
//           listens for the B key (DIK code 48) and toggles
//           the tow attach/detach while the player is driving
//           a registered HATO truck.
//
// Called  : initPlayerLocal.sqf (once per player, client-side)
//
// Key     : B  — DIK scancode 48 (DirectInput DIK_B = 0x30)
//
// Safety  : Never returns true — we never override game input.
//           All conditions checked before running any logic.
// ============================================================

// Guard: only register once per session.
if (!isNil "HATO_keyHandlerRegistered") exitWith {};
HATO_keyHandlerRegistered = true;

(findDisplay 46) displayAddEventHandler ["KeyDown",
{
    params ["_display", "_dikCode", "_shift", "_ctrl", "_alt"];

    // Only act on B key (DIK 48), no modifiers needed.
    if (_dikCode != 48) exitWith { false };

    // Player must be in a vehicle (not on foot).
    private _veh = vehicle player;
    if (_veh == player) exitWith { false };

    // Player must be the driver of that vehicle.
    if (driver _veh != player) exitWith { false };

    // That vehicle must be a registered HATO truck.
    if !(_veh in HATO_trucks) exitWith { false };

    // ---- Toggle tow ------------------------------------------
    private _towState = _veh getVariable ["HATO_activeTow", []];

    if (_towState isEqualTo []) then {
        // No active tow — scan behind and try to attach.
        private _target = [_veh] call HATO_fnc_findTarget;

        if (isNull _target) then {
            hint "No vehicle in range behind the truck.";
        } else {
            [_veh, _target] call HATO_fnc_attach;
        };
    } else {
        // Active tow — release it.
        [_veh] call HATO_fnc_detach;
    };

    // Never override game input.
    false
}];

diag_log "[HATO] Key handler registered (B = DIK 48).";
