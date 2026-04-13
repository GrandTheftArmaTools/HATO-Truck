// ============================================================
// HATO_fnc_detach
// Purpose : Release the towed vehicle from the HATO truck.
//           Destroys ropes, clears the tow parent, re-enables
//           normal vehicle physics on the towed vehicle, and
//           clears all tow state variables.
//
// Params  : [_hatoTruck]
// Returns : Nothing
// ============================================================
params ["_hatoTruck"];

private _towState = _hatoTruck getVariable ["HATO_activeTow", []];

// Guard: nothing attached.
if (_towState isEqualTo []) exitWith {
    hint "No vehicle attached.";
};

_towState params ["_towedVehicle", "_ropes"];

// ---- Destroy ropes -------------------------------------------
{
    if (!isNull _x) then { ropeDestroy _x };
} forEach _ropes;

// ---- Clear tow parent (restore normal vehicle physics) --------
// setTowParent with objNull releases the tow relationship.
if (alive _towedVehicle) then {
    _towedVehicle setTowParent objNull;
    _towedVehicle enableRopeAttach false;
    // Clear towed vehicle's own state marker.
    _towedVehicle setVariable ["HATO_activeTow", [], false];
};

// ---- Clear truck tow state -----------------------------------
_hatoTruck setVariable ["HATO_activeTow", [], false];

hint "Vehicle released.";

diag_log format ["[HATO] Detached vehicle %1 from truck %2", _towedVehicle, _hatoTruck];
