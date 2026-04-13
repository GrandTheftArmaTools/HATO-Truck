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

// ---- Visuals + tension: create two lift ropes -----------------
// Crane hook offsets on HATO truck (model space):
//   X = ±0.4 m  (left/right of centre)
//   Y = -2.2 m  (behind cab, over bed)
//   Z =  1.8 m  (elevated to crane hook height)
//
// Front bumper offsets on towed vehicle (model space):
//   X = ±0.4 m  (left/right of centre)
//   Y =  1.5 m  (forward, front bumper area)
//   Z =  0.4 m  (bumper height)
//
// The 1.4 m difference in Z between hook and bumper is what
// causes the front to lift as the rope goes taut.

private _rope1 = ropeCreate [
    _hatoTruck,    [-0.4, -2.2, 1.8],   // left crane hook
    _targetVehicle, [-0.4,  1.5, 0.4],  // left front bumper
    _ropeLength
];

private _rope2 = ropeCreate [
    _hatoTruck,    [ 0.4, -2.2, 1.8],   // right crane hook
    _targetVehicle, [ 0.4,  1.5, 0.4],  // right front bumper
    _ropeLength
];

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
