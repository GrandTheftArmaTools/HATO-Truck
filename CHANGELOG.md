# HATO Truck — Changelog

All notable changes to the HATO Truck project are documented here.
Format follows [Keep a Changelog](https://keepachangelog.com/en/1.0.0/).

---

## [v0.1] — 2026-04-13 — Initial Release

### Added
- **Base vehicle**: `C_Offroad_01_repair_F` (vanilla Arma 3 yellow repair offroad)
- **Crane attachment**: `Land_EngineCrane_01_F` attached to truck bed via `attachTo` with custom orientation — no mods required
- **Tow system** using native Arma 3 `setTowParent` + `ropeCreate` combo:
  - `setTowParent` releases parking brake and steers towed wheels — prevents flipping
  - Two ropes from elevated crane hook to front bumper of towed vehicle — creates natural front-axle lift
- **B key toggle** via `displayAddEventHandler` on Display 46 (DIK code 48):
  - Press B while driving HATO truck: scan behind and attach tow
  - Press B again: detach and release towed vehicle
- **3-tier weight system** based on `getMass`:
  - Tier 1 — Light (< 3 000 kg): cars, quads, hatchbacks, SUVs, LSVs — 3 m ropes
  - Tier 2 — Medium (3 000–8 000 kg): vans, light trucks — 4 m ropes
  - Tier 3 — Heavy (> 8 000 kg): MRAPs, military trucks — 5 m ropes, weight physics apply
- **CfgFunctions** system (6 functions under `HATO` tag) — fully Eden Editor compatible
- **Eden test mission** (`HATO_Truck_Test.Altis`) with placement instructions in README

### Technical notes
- All scripts are vanilla SQF — no mods, no CBA required
- Works in singleplayer and multiplayer (server-side init + per-client key handler)
- `diag_log` messages prefixed `[HATO]` for easy RPT filtering
