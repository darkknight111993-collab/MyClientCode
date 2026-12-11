# Task 14: Milestone M0 — Resolve `done`-Class `UNKNOWN`s (`/architect`, `/analyst`, `/porter`, `/qa-parity`, `/review`)

## Scope
- **Milestone:** `M0` (7 `done` classes in `Client/specs/PORT_STATUS.md`: `CGameObject`, `CSensorTrigger`, `CGameClock`, `CServerSyncTimer`, `CStage`, `CGameStage`, `CMap`)
- **IDB:** `AnalizeVNClient/ca_unpacked.exe.i64` (`session_id: "9a95e716"`, `imagebase=0x400000`)

## Target Investigations (`/analyst`)
1. `Time_spec.md` (`CGameClock` / `CServerSyncTimer`):
   - Document `CGameClock` methods `0x006E1999..0x006E1B5F` (`GetElapsedMs` `0x006E19F6`, `AdvanceStartMs` `0x006E1A2B`, `Freeze` `0x006E1A38`, `Unfreeze` `0x006E1A64`, `Resume` `0x006E1A86`, `Stop` `0x006E1AA1`, `IsActive` `0x006E1AB7`, `SetStartMs` `0x006E1ABB`, `GetDurationMs` `0x006E1AC8`, `GetPausedMs` `0x006E1AD0`, `Start` `0x006E1AF7`, `Pause` `0x006E1B3D`) and `CGameStage::SyncMatchClockWithServer` (`0x0070271C`).
   - Add test vectors for `GetElapsedMs` with freeze active and `Pause`/`Resume` accumulation (`+0x28..+0x30`).
2. `CSensorTrigger_spec.md` (`CSensorTrigger`):
   - Document `0x005926A9` (`sub_592609`), `0x00591092`, and `0x0072AFC1` (`0x0072B007..0x0072B161`) proving vtable slot `+0x14` (`CGOBomb+180`) is `GetPower()` (`m_nPower`).
3. `CMap_spec.md` (`CMap` / `TileGrid`):
   - Document `0x0072C076`, `0x0071F9DF`, `0x00725941`, and `0x0072A83C` inside `CMap::IsBlocked` (`0x0072C18E`).
4. `CStage_spec.md`, `CGameObject_spec.md`, `CGameStage_spec.md`:
   - Document `CStage` `this[91]/this[92]` (`0x0069280F`, `0x0069282F` stage fade-in `400 ms`) and `this[94]/this[95]` (`0x0069542F`, `0x008E28F4` randomized 60–120s anti-cheat timer, excluded from `sim/`).
   - Confirm `CGameObject+0x64` (`0x0058D000..0x0058E100` unused in base, re-check in M3/M4) and `CGameStage` entity update deferrals (M1/M3/M4).

## Allowed Files
- **Specs (`/analyst`):**
  - `Client/docs/migration/specs/Time_spec.md`
  - `Client/docs/migration/specs/CSensorTrigger_spec.md`
  - `Client/docs/migration/specs/CMap_spec.md`
  - `Client/docs/migration/specs/CStage_spec.md`
  - `Client/docs/migration/specs/CGameObject_spec.md`
  - `Client/docs/migration/specs/CGameStage_spec.md`
- **Simulation & Tests (`/porter` + `/qa-parity`, only after `/analyst` specs are complete):**
  - `Client/sim/game_clock.gd` (add `CGameClock` freeze/pause/resume/elapsed parity methods + clear freeze/pause on `start_clock`; **NEVER** add `# @orig_class: CServerSyncTimer`)
  - `Client/sim/sensor_trigger.gd` (add `get_power()` while **preserving `get_sensor_sub_state()`** as a compatibility alias)
  - `Client/sim/stage.gd` (separate `pending_post_enter_hook` `this[119]` / `on_post_enter_ready()` from `request_transition()`, add `step_fade_in() -> int`; preserve `enter_time_ms`/`total_ticks` `OnEnter` semantics & existing `request_transition()` seam; anti-cheat `this[95]` excluded)
  - `Client/sim/game_stage.gd` (`get_remaining_match_ms()` delegates to `match_clock.get_elapsed_ms() - match_clock.get_paused_ms()`)
  - `Client/sim/tile_grid.gd` (fix `is_blocked()` `a4`/`a5` box/aux check semantics if needed while preserving `(col, row)` GDScript interface)
  - `Client/tests/test_game_clock.gd`
  - `Client/tests/test_sensor_trigger.gd`
  - `Client/tests/test_stage.gd`
  - `Client/tests/test_game_stage.gd`
  - `Client/tests/test_tile_grid.gd`

## Acceptance Criteria
1. Every resolved item in the 6 specs cites exact `.i64` addresses and short pseudocode excerpts; remaining cross-milestone items explicitly state their owning milestone (no guessing).
2. `SensorTrigger.get_sensor_sub_state()` remains functional alongside `get_power()`.
3. `Client/sim/game_clock.gd` keeps a single `# @orig_class: CGameClock` tag.
4. `Client/.venv/Scripts/python.exe Client/tools/sync_port_status.py` reports all 7 M0 classes `done` with `missing: []`.
5. `Godot_v4.7.2-stable_win64_console.exe --headless --path Client --script res://tests/run_tests.gd` exits `0` with all suites passing.
6. `/review` finds zero Critical or Major issues.
