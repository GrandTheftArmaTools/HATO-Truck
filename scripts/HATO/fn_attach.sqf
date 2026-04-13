// ============================================================
// HATO_fnc_attach
// Purpose : Attach a towed vehicle to the HATO truck using
//           Arma 3's native tow + rope system.
//
// Mechanics:
//   1. setTowParent  — tells the engine the target is being
//      towed. This releases the parking brake, steers the
//      wheels toward the towing vehicle, and prevents the
//      towed vehicle from flipping when pulled. This is the
//      critical call; ropes alone cause vehicles to flip.
//
//   2. enableRopeAttach — marks the target so ropeCreate can
//      attach to it.
//
//   3. ropeCreate (x2) — two ropes from the crane hook
//      positions (elevated rear of HATO truck) down to the
//      left and right front corners of the towed vehicle.
//      The height difference between attachment points
//      (crane hook ~1.8 m, bumper ~0.4 m) creates the
//      natural front-axle lift as the rope tightens.
//
// Tier rope lengths:
//   Tier 1 (< 3000 kg) — 3 m  — tight, clean lift
//   Tier 2 (3-8000 kg) — 4 m  — moderate slack, heavier feel
//   Tier 3 (> 8000 kg) — 5 m  — longer, weight physics apply
//
// Params  : [_hatoTruck, _targetVehicle]
// Returns : Nothing
// ============================================================
params ["_hatoTruck", "_targetVehicle"];

// Determine tier and select rope length.
private _tier       = [_targetVehicle] call HATO_fnc_getTier;
private _ropeLength = [3, 4, 5] select (_tier - 1);

// ---- Physics: set tow relationship ----------------------------
// Must be called before ropeCreate for correct ground behaviour.
_targetVehicle setTowParent _hatoTruck;

// Allow the target to be a rope endpoint.
_targetVehicle enableRopeAttach true;

// ---- Dynamic rope attachment points via boundingBox -----------
// boundingBox returns [[minX,minY,minZ],[maxX,maxY,maxZ]] in
// the target vehicle's model space.
//
// We use this to place ropes precisely regardless of vehicle size:
//   frontY   = 90% of the max Y extent  (just inside the front bumper)
//   bumperZ  = min Z (ground contact) + 0.3 m  (low on the bodywork)
//   spreadX  = 60% of the half-width   (inset from the outer edge)
//
// Examples of what this produces automatically:
//   C_Quadbike   (~0.7 m front, ~0.5 m wide) → Y≈0.63, X≈±0.19
//   C_Hatchback  (~1.4 m front, ~1.0 m wide) → Y≈1.26, X≈±0.38
//   B_MRAP_01    (~2.6 m front, ~1.5 m wide) → Y≈2.34, X≈±0.56
//
// Crane hook offsets on HATO truck (fixed — tied to crane arm tip):
//   Y = -2.2 m  (rear of cab, over bed)
//   Z =  1.8 m  (crane hook height above truck origin)

private _bb      = boundingBox _targetVehicle;
private _bbMin   = _bb select 0;
private _bbMax   = _bb select 1;

private _frontY  = (_bbMax select 1) * 0.9;           // 90% of front extent
private _bumperZ = (_bbMin select 2) + 0.3;           // just above ground contact
private _spreadX = (_bbMax select 0) * 0.6;           // 60% of half-width

private _rope1 = ropeCreate [
    _hatoTruck,     [-0.4,    -2.2, 1.8],             // left crane hook
    _targetVehicle, [-_spreadX, _frontY, _bumperZ],   // left front corner
    _ropeLength
];

private _rope2 = ropeCreate [
    _hatoTruck,     [ 0.4,    -2.2, 1.8],             // right crane hook
    _targetVehicle, [ _spreadX, _frontY, _bumperZ],   // right front corner
    _ropeLength
];

diag_log format ["[HATO] boundingBox offsets — frontY: %1  bumperZ: %2  spreadX: ±%3",
    _frontY, _bumperZ, _spreadX];

// ---- Store tow state on the truck ----------------------------
// Format: [towedVehicle, [rope1, rope2]]
_hatoTruck setVariable ["HATO_activeTow", [_targetVehicle, [_rope1, _rope2]], false];

// Also mark the towed vehicle so findTarget skips it.
_targetVehicle setVariable ["HATO_activeTow", [_hatoTruck], false];

// ---- Player feedback -----------------------------------------
private _hints = [
    "Tow secured.",                        // Tier 1
    "Heavy load. Drive carefully.",        // Tier 2
    "Maximum load. Adhere to weight limits." // Tier 3
];
hint (_hints select (_tier - 1));

diag_log format ["[HATO] Attached tier %1 vehicle %2 to truck %3 (rope length: %4 m)",
    _tier, _targetVehicle, _hatoTruck, _ropeLength];
