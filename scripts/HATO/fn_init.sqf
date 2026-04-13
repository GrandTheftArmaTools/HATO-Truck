// ============================================================
// HATO_fnc_init
// Purpose : Set up a vehicle as a HATO tow truck.
//           - Attaches the Land_EngineCrane_01_F to the truck bed.
//           - Enables rope attachment on the truck.
//           - Registers the truck in the global HATO_trucks array.
//
// Params  : [_hatoTruck] — the C_Offroad_01_repair_F object
// Returns : Nothing
// Called  : init.sqf (on mission start for all qualifying vehicles)
// ============================================================
params ["_hatoTruck"];

// Guard: only run server-side or in singleplayer to avoid duplicate cranes.
if (!isServer && !(!isMultiplayer)) exitWith {};

// ---- Attach the engine crane to the truck bed ------------------
// The crane is a static object; we create it locally and weld it
// to the rear bed of the truck using attachTo.
// Offsets (model space): X = left/right, Y = forward/back, Z = up/down
// Y negative = toward rear of vehicle.
// These values are tuned for C_Offroad_01_repair_F bed dimensions.
// Fine-tune in Eden with the AttachTo Finder tool if needed.
private _crane = createVehicle ["Land_EngineCrane_01_F", [0,0,0], [], 0, "NONE"];
_crane attachTo [_hatoTruck, [0, -1.6, 0.35]];

// Orient crane arm to face rearward over the truck bed.
// vectorDir = pointing forwards (+Y) so crane arm faces rearward over the bed.
_crane setVectorDirAndUp [[0, 1, 0], [0, 0, 1]];

// Disable simulation on the crane so it doesn't collide or slide.
_crane enableSimulation false;

// Store crane reference on the truck for later cleanup if needed.
_hatoTruck setVariable ["HATO_crane", _crane, false];

// ---- Enable rope attachment on the truck -----------------------
// This allows ropeCreate to use the truck as a rope anchor.
_hatoTruck enableRopeAttach true;

// ---- Register truck -------------------------------------------
// HATO_trucks is initialised in init.sqf.
// Each truck also carries its own tow state variable.
HATO_trucks pushBackUnique _hatoTruck;
_hatoTruck setVariable ["HATO_activeTow", [], false];

// ---- Add scroll-wheel action to toggle tow -------------------
_hatoTruck addAction [
    "<t color='#FFFF00'>Attach Tow</t>",
    {
        params ["_target", "_caller"];
        if (driver _target != _caller) exitWith { hint "You must be the driver to use the tow."; };
        private _towState = _target getVariable ["HATO_activeTow", []];
        if (_towState isEqualTo []) then {
            private _tgtVeh = [_target] call HATO_fnc_findTarget;
            if (isNull _tgtVeh) then {
                hint "No vehicle in range behind the truck.";
            } else {
                [_target, _tgtVeh] call HATO_fnc_attach;
            };
        } else {
            [_target] call HATO_fnc_detach;
        };
    },
    nil, 1.5, true, true, "", "driver _target == _caller"
];

diag_log format ["[HATO] Truck initialised: %1", _hatoTruck];
