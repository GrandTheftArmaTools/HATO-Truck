// ============================================================
// initPlayerLocal.sqf — Per-Player (Client) Initialisation
// Runs on each client when the player joins.
// Registers the B key handler so the player can attach/
// detach the tow while driving any HATO truck.
// ============================================================

// Skip headless clients — they have no display.
if (!hasInterface) exitWith {};

// Wait until HATO functions are compiled.
waitUntil { !isNil "HATO_fnc_keyHandler" };

// Wait for display 46 (in-game display) to be available.
waitUntil { !(isNull (findDisplay 46)) };

// Register the B key handler for this player.
[] call HATO_fnc_keyHandler;
