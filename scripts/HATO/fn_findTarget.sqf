// ============================================================
// HATO_fnc_findTarget
// Purpose : Scan the area directly behind the HATO truck for
//           the nearest towable vehicle.
//
// Logic   : Calculates a world position ~5 m behind the truck
//           using modelToWorld, then uses nearestObjects to find
//           vehicles within a 6 m radius of that point.
//           Returns the closest valid candidate.
//
// Valid   : Vehicle must be —
//           - Not the HATO truck itself
//           - Not already being towed (HATO_activeTow set)
//           - Alive (not destroyed)
//           - Not the player character standing nearby
//
// Params  : [_hatoTruck] — the HATO truck object
// Returns : Object — nearest towable vehicle, or objNull if none found
// ============================================================
params ["_hatoTruck"];

// Point 5 m behind the truck in model space (negative Y = rear).
private _scanOrigin = _hatoTruck modelToWorld [0, -5, 0];

// Search radius around that point.
private _scanRadius = 6;

// All vehicle types we consider towable.
// This covers virtually every driveable vehicle in vanilla Arma 3.
private _towableTypes = ["Car", "Truck", "Tank", "Motorcycle", "Ship"];

private _candidates = nearestObjects [_scanOrigin, _towableTypes, _scanRadius];

// Filter: remove HATO truck itself, already-towed, and dead vehicles.
_candidates = _candidates select {
    _x != _hatoTruck &&
    {alive _x} &&
    {(_x getVariable ["HATO_activeTow", []]) isEqualTo []}
};

// nearestObjects already sorts by distance; return first valid candidate.
if (count _candidates > 0) then {
    _candidates select 0
} else {
    objNull
};
