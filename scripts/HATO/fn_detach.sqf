// ============================================================
// HATO_fnc_detach
// Purpose : Release the towed vehicle from the HATO truck.
//
// Params  : [_hatoTruck]
// Returns : Nothing
// ============================================================
params ["_hatoTruck"];

private _towState = _hatoTruck getVariable ["HATO_activeTow", []];

if (_towState isEqualTo []) exitWith {
    hint "No vehicle attached.";
};

_towState params ["_towedVehicle", "_ropes"];

// ---- Destroy ropes -------------------------------------------
{ if (!isNull _x) then { ropeDestroy _x }; } forEach _ropes;

// ---- Release tow physics -------------------------------------
if (alive _towedVehicle) then {
    _towedVehicle setTowParent objNull;
    _towedVehicle enableRopeAttach false;
    _towedVehicle setVariable ["HATO_activeTow", [], false];
};

_hatoTruck setVariable ["HATO_activeTow", [], false];

hint "Vehicle released.";

diag_log format ["[HATO] Detached vehicle %1 from truck %2", _towedVehicle, _hatoTruck];
