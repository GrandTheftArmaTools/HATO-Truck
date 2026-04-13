// ============================================================
// HATO_fnc_getTier
// Purpose : Classify a vehicle into one of three tow tiers
//           based on its mass (getMass, in kg).
//
// Tier 1 — Light   (< 3000 kg)
//   Civilian cars, quads, hatchbacks, SUVs, karts, light offroads,
//   LSVs, military quads. Full tow, clean rope lift.
//   Examples: C_Offroad, C_Hatchback, C_Quadbike, C_SUV, C_Kart,
//             B_T_LSV, B_Quadbike, O_LSV_02, B/O/I_G_Offroad, etc.
//
// Tier 2 — Medium  (3000 – 8000 kg)
//   Vans and light trucks. Tow is possible, recommend slow speeds.
//   Examples: C_Van_01, C_Van_02, C_Truck_02, B_G_Van_01/02,
//             O_G_Van_01, etc.
//
// Tier 3 — Heavy   (> 8000 kg)
//   MRAPs and military trucks. True Arma 3 mass physics apply —
//   tow is harder and the truck feels the strain.
//   Examples: B_MRAP_01, B_Truck_01, B_T_Truck_01,
//             O_MRAP_02, O_Truck_02, etc.
//
// Params  : [_vehicle] — vehicle object to classify
// Returns : Number — 1, 2, or 3
// ============================================================
params ["_vehicle"];

private _mass = getMass _vehicle;

if (_mass < 3000) exitWith { 1 };
if (_mass < 8000) exitWith { 2 };
3
