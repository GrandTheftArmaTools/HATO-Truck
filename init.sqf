// ============================================================
// init.sqf — Mission Initialisation
// Runs on all machines (server + clients) at mission start.
// Finds every C_Offroad_01_repair_F and sets it up as a
// HATO tow truck (crane attached, rope enabled, registered).
// ============================================================

// Global: array of all active HATO trucks on this machine.
// Each entry: the truck object.
HATO_trucks = [];

// Wait until functions are compiled before calling them.
waitUntil { !isNil "HATO_fnc_init" };

// Initialise every HATO truck already present in the mission.
{
    if (typeOf _x == "C_Offroad_01_repair_F") then {
        [_x] call HATO_fnc_init;
    };
} forEach vehicles;
