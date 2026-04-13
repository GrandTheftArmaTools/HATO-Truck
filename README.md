# HATO Truck

**Arma 3 tow truck system — vanilla assets only.**

The HATO Truck is a `C_Offroad_01_repair_F` (yellow repair offroad) with a `Land_EngineCrane_01_F` (portable engine crane) welded to its bed. Together they form a realistic tow truck that can hook vehicles with ropes, lift their front axle, and haul them away — all using native Arma 3 physics. No mods required.

---

## How to Test in Eden Editor

1. Copy the `HATO_Truck_Test.Altis` folder to:
   ```
   Documents\Arma 3\missions\HATO_Truck_Test.Altis\
   ```
2. Open **Eden Editor** → **Open** → select `HATO_Truck_Test`.
3. Place a `C_Offroad_01_repair_F` (Civilian > Cars > Offroad (Services)) on the map.
4. Place 3–4 test vehicles of different weights nearby (hatchback, van, MRAP).
5. Place a **playable unit** and assign yourself as player.
6. Click **Preview**.

---

## Controls

| Key | Action |
|-----|--------|
| **B** | While driving the HATO truck — back up to a vehicle and press B to **attach tow**. Press B again to **release**. |

The truck must be within ~6 m of the target vehicle (rear of HATO truck to front of target).

---

## Tow Tiers

Tiers are calculated automatically from the target vehicle's real mass (`getMass`).

| Tier | Mass | Examples | Rope length |
|------|------|----------|-------------|
| **1 — Light** | < 3 000 kg | Hatchback, SUV, Quad, Offroad, Kart, LSV | 3 m |
| **2 — Medium** | 3 000–8 000 kg | Van, light truck | 4 m |
| **3 — Heavy** | > 8 000 kg | MRAP, military truck | 5 m |

A hint message confirms the tier on attach. Tier 3 vehicles will exhibit realistic mass resistance — drive slow and be deliberate.

---

## File Structure

```
HATO_Truck_Test.Altis/
├── description.ext          — CfgFunctions registration
├── init.sqf                 — Mission init: sets up all HATO trucks
├── initPlayerLocal.sqf      — Per-player: registers B key handler
├── CHANGELOG.md             — Version history
├── README.md                — This file
└── scripts/
    └── HATO/
        ├── fn_init.sqf      — Attach crane, enable rope, register truck
        ├── fn_getTier.sqf   — Classify vehicle by mass into tier 1/2/3
        ├── fn_findTarget.sqf— Scan behind truck for towable vehicle
        ├── fn_attach.sqf    — setTowParent + ropeCreate (attach tow)
        ├── fn_detach.sqf    — ropeDestroy + clearTowParent (release)
        └── fn_keyHandler.sqf— Display 46 B key toggle handler
```

---

## Crane Offset Fine-Tuning

The crane attachment offset `[0, -1.6, 0.35]` is a starting estimate for the truck bed position. To fine-tune visually in Eden:

1. Open the [AttachTo Finder](https://forums.bohemia.net/forums/topic/204041-attachto-finder/) mission.
2. Attach `Land_EngineCrane_01_F` to `C_Offroad_01_repair_F`.
3. Adjust X/Y/Z until the crane sits naturally on the bed.
4. Update the offset in `fn_init.sqf` line with `attachTo`.

---

## Multiplayer Notes

- `fn_init.sqf` runs **server-side only** — crane and rope logic is authoritative on the server.
- `fn_keyHandler.sqf` runs **per client** via `initPlayerLocal.sqf`.
- For full multiplayer sync, attach/detach calls should be wrapped in `remoteExec` to the server if needed (future version).

---

## RPT Filtering

All log messages use the `[HATO]` prefix. Filter your RPT log with:
```
[HATO]
```

---

## Credits

Built by [GrandTheftArmaTools](https://github.com/GrandTheftArmaTools).
Vanilla Arma 3 assets — no mods required.
