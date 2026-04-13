// ============================================================
// HATO_fnc_attach
// Purpose : Attach a towed vehicle to the HATO truck.
//
// Mechanics:
//   1. setTowParent  — tow physics (steering, no flip).
//   2. enableRopeAttach — marks target as rope endpoint.
//   3. ropeCreate x2  — visual ropes from crane hook to
//      front bumper corners of towed vehicle.
//   4. Animated unwind — ropes grow from near-zero to full
//      length over ~1.5 s.
//
// Params  : [_hatoTruck, _targetVehicle]
// Returns : Nothing
// ============================================================
params ["_hatoTruck", "_targetVehicle"];

private _tier = [_targetVehicle] call HATO_fnc_getTier;

// ---- Tow physics (immediate, before animation) ---------------
_targetVehicle setTowParent _hatoTruck;
_targetVehicle enableRopeAttach true;

hint "Lowering hook...";

[_hatoTruck, _targetVehicle, _tier] spawn {
    params ["_hatoTruck", "_targetVehicle", "_tier"];

    // Rope length by tier
    private _ropeLength = [3, 4, 5] select (_tier - 1);

    // Bounding box of towed vehicle for front bumper corners
    private _bb      = boundingBox _targetVehicle;
    private _bbMin   = _bb select 0;
    private _bbMax   = _bb select 1;
    private _frontY  = (_bbMax select 1) * 0.9;
    private _bumperZ = (_bbMin select 2) + 0.3;
    private _spreadX = (_bbMax select 0) * 0.6;

    diag_log format ["[HATO] Bumper offsets — frontY: %1  bumperZ: %2  spreadX: ±%3",
        _frontY, _bumperZ, _spreadX];

    // ---- Animate: unwind ropes from near-zero to full length ----
    private _rope1 = objNull;
    private _rope2 = objNull;
    private _steps  = 15;

    for "_i" from 1 to _steps do {
        if (!isNull _rope1) then { ropeDestroy _rope1; };
        if (!isNull _rope2) then { ropeDestroy _rope2; };

        private _len = _ropeLength * (_i / _steps);
        _rope1 = ropeCreate [_hatoTruck, [0, -2.5, 1.3], _targetVehicle, [-_spreadX, _frontY, _bumperZ], _len];
        _rope2 = ropeCreate [_hatoTruck, [0, -2.5, 1.3], _targetVehicle, [ _spreadX, _frontY, _bumperZ], _len];
        sleep 0.1;
    };

    // ---- Store state --------------------------------------------
    _hatoTruck setVariable ["HATO_activeTow", [_targetVehicle, [_rope1, _rope2]], false];
    _targetVehicle setVariable ["HATO_activeTow", [_hatoTruck], false];

    private _hints = [
        "Tow secured.",
        "Heavy load. Drive carefully.",
        "Maximum load. Adhere to weight limits."
    ];
    hint (_hints select (_tier - 1));

    diag_log format ["[HATO] Attached tier %1 vehicle %2 (rope: %3 m)",
        _tier, _targetVehicle, _ropeLength];
};
