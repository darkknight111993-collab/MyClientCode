# Task 20: Milestone M6 — `GameObject (Bomb)` Part 3: Timebomb, HiddenCatch, Zombie & Boss Bombers (17 Classes)

## Scope & Sequential Class Order (`R4`)
Port all 17 classes of Milestone **M6** in strict topological dependency order (disjoint from M1–M5 files; builds on `GameObject`, `SensorTrigger`, `GOGameBomber`, and `GOBomberEffect`):

- **Batch M6a (9 classes — Timebomb state machine, roulette, component, display & bomber):**
  1. `CTimebombState` (`0x0074F033`) -> `TimebombState` (`sim/bomb/timebomb_state.gd`) *(extends `RefCounted`)*
  2. `CTimebombNondetermined` (`0x0074F5F9`) -> `TimebombNondetermined` (`sim/bomb/timebomb_nondetermined.gd`) *(extends `TimebombState`)*
  3. `CTimebombDetermining` (`0x0074F420`) -> `TimebombDetermining` (`sim/bomb/timebomb_determining.gd`) *(extends `TimebombState`)*
  4. `CTimebombDetermined` (`0x0074F0C2`) -> `TimebombDetermined` (`sim/bomb/timebomb_determined.gd`) *(extends `TimebombState`; loads `"Game/Kill_ImageNo-Revive"`)*
  5. `CTimebombRouletteStopping` (`0x0074F7A0`) -> `TimebombRouletteStopping` (`sim/bomb/timebomb_roulette_stopping.gd`) *(extends `TimebombState`)*
  6. `CTimebombRoulette` (`0x0074D977`) -> `TimebombRoulette` (`sim/bomb/timebomb_roulette.gd`) *(extends `RefCounted`; holds `"Game/Kill_Crown"` + `"Game/TimebombSlot"` `GameObject`)*
  7. `CTimebombComponent` (`0x0074D6DA`) -> `TimebombComponent` (`sim/bomb/timebomb_component.gd`) *(extends `RefCounted`; embeds `CComponent` `0x0073D26E` fields + 4 `TimebombState` slots + `TimebombRoulette`)*
  8. `CGOTimebombDisplay` (`0x0074EEB5`) -> `GOTimebombDisplay` (`sim/bomb/go_timebomb_display.gd`) *(extends `GameObject` with `CGODisplay` `0x0073E8C2` base fields inline)*
  9. `CGOTimebombBomber` (`0x0074DD71`) -> `GOTimebombBomber` (`sim/bomb/go_timebomb_bomber.gd`) *(extends `GOGameBomber`; composes `SensorTrigger` `trigger_type=2` at `+12600` and owns `GOTimebombDisplay`)*

- **Batch M6b (8 classes — HiddenCatch, Zombie, IamBoss & Survival mode bombers/effects):**
  10. `CGOHiddenCatchBombExplodeEffect` (`0x004407B7`) -> `GOHiddenCatchBombExplodeEffect` (`sim/bomb/go_hidden_catch_bomb_explode_effect.gd`) *(extends `GameObject`)*
  11. `CGOHiddenCatchBombPointEffect` (`0x00575DB7`) -> `GOHiddenCatchBombPointEffect` (`sim/bomb/go_hidden_catch_bomb_point_effect.gd`) *(extends `GOBomberEffect` per `sub_488B8E`)*
  12. `CGOHiddenCatchBomber` (`0x0048A3B3`) -> `GOHiddenCatchBomber` (`sim/bomb/go_hidden_catch_bomber.gd`) *(extends `GOGameBomber`)*
  13. `CZombieBomberState` (`0x007A7A1A`) -> `ZombieBomberState` (`sim/bomb/zombie_bomber_state.gd`) *(extends `RefCounted`)*
  14. `CGOZombieBomber` (`0x007AB5DA`) -> `GOZombieBomber` (`sim/bomb/go_zombie_bomber.gd`) *(extends `GOGameBomber`; composes 4 `ZombieBomberState` slots)*
  15. `CIamBossBomberState` (`0x004A6C11`) -> `IamBossBomberState` (`sim/bomb/iam_boss_bomber_state.gd`) *(extends `RefCounted`)*
  16. `CGOIamBossBomber` (`0x004A2DB0`) -> `GOIamBossBomber` (`sim/bomb/go_iam_boss_bomber.gd`) *(extends `GOGameBomber`; composes 4 `IamBossBomberState` slots)*
  17. `CGOSurvivalBomber` (`0x0074C9D3`) -> `GOSurvivalBomber` (`sim/bomb/go_survival_bomber.gd`) *(extends `GOGameBomber`)*

## Multiple-Inheritance & Base Notes for `/analyst` & `/porter`
1. **`CGOTimebombBomber` (`0x0074DD71`):** Inherits `CGOGameBomber` (`sub_5AF829`) AND embeds `CSensorTrigger` at `+12600` (`sub_89FBF7`, `trigger_type = 2` per `0x0074E3E3` documented in `CSensorTrigger_spec.md`). Model via `extends GOGameBomber` + `var sensor_trigger: SensorTrigger` with forwarding accessors.
2. **`CGOTimebombDisplay` (`0x0074EEB5`):** Inherits `CGODisplay` (`0x0073E8C2` -> `CGameObject`), a `"Decompile Scan"` helper class. Extend `GameObject` and include `CGODisplay` fields (`+144..+207`) inline.
3. **`CGOHiddenCatchBombPointEffect` (`0x00575DB7`):** Calls `sub_488B8E` (`~CGOBomberEffect`); extend `GOBomberEffect` (verified in `CGOEffect_spec.md` / `CGOBomberEffect_spec.md`).

## Allowed Files
- **Bundles (`/analyst`):**
  - `Client/docs/migration/bundles/*.md` (via `Client/.venv/Scripts/python.exe Client/tools/make_bundle.py --class <ClassName>`)
- **Specs (`/analyst`):**
  - `Client/docs/migration/specs/CTimebombState_spec.md`
  - `Client/docs/migration/specs/CTimebombNondetermined_spec.md`
  - `Client/docs/migration/specs/CTimebombDetermining_spec.md`
  - `Client/docs/migration/specs/CTimebombDetermined_spec.md`
  - `Client/docs/migration/specs/CTimebombRoulette_spec.md`
  - `Client/docs/migration/specs/CTimebombRouletteStopping_spec.md`
  - `Client/docs/migration/specs/CTimebombComponent_spec.md`
  - `Client/docs/migration/specs/CGOTimebombBomber_spec.md`
  - `Client/docs/migration/specs/CGOTimebombDisplay_spec.md`
  - `Client/docs/migration/specs/CGOHiddenCatchBomber_spec.md`
  - `Client/docs/migration/specs/CGOHiddenCatchBombExplodeEffect_spec.md`
  - `Client/docs/migration/specs/CGOHiddenCatchBombPointEffect_spec.md`
  - `Client/docs/migration/specs/CZombieBomberState_spec.md`
  - `Client/docs/migration/specs/CGOZombieBomber_spec.md`
  - `Client/docs/migration/specs/CIamBossBomberState_spec.md`
  - `Client/docs/migration/specs/CGOIamBossBomber_spec.md`
  - `Client/docs/migration/specs/CGOSurvivalBomber_spec.md`
- **Simulation (`/porter`):**
  - `Client/sim/bomb/timebomb_state.gd`
  - `Client/sim/bomb/timebomb_nondetermined.gd`
  - `Client/sim/bomb/timebomb_determining.gd`
  - `Client/sim/bomb/timebomb_determined.gd`
  - `Client/sim/bomb/timebomb_roulette.gd`
  - `Client/sim/bomb/timebomb_roulette_stopping.gd`
  - `Client/sim/bomb/timebomb_component.gd`
  - `Client/sim/bomb/go_timebomb_bomber.gd`
  - `Client/sim/bomb/go_timebomb_display.gd`
  - `Client/sim/bomb/go_hidden_catch_bomber.gd`
  - `Client/sim/bomb/go_hidden_catch_bomb_explode_effect.gd`
  - `Client/sim/bomb/go_hidden_catch_bomb_point_effect.gd`
  - `Client/sim/bomb/zombie_bomber_state.gd`
  - `Client/sim/bomb/go_zombie_bomber.gd`
  - `Client/sim/bomb/iam_boss_bomber_state.gd`
  - `Client/sim/bomb/go_iam_boss_bomber.gd`
  - `Client/sim/bomb/go_survival_bomber.gd`
  - `Client/sim/sim_enums.gd` (only if an IDA-proved mode/state enum is needed)
- **Tests (`/qa-parity`):**
  - `Client/tests/bomb/test_*.gd` (one per ported M6 class)
  - `Client/tests/run_tests.gd` (register all M6 suites)

## Acceptance Criteria
1. Every spec in `Client/docs/migration/specs/` follows `.agent/skills/analyst/SKILL.md`, cites exact `.i64` (`session_id: "9a95e716"`) primary addresses (`< 0x00C00000`) + pseudocode excerpts, evaluates R2 `view/` gating, and explicitly marks unverified details as `UNKNOWN`.
2. Each `sim/bomb/*.gd` class extends `RefCounted` (`TimebombState` / `GameObject` / `GOBomberEffect` / `GOGameBomber` hierarchy), carries a single `# @orig_class:` header matching `SPEC.md` §5 M6, uses `u8`/`s16`/`s32`/`u32` where bit-width matters, and has zero `Node`/`SceneTree` dependencies.
3. `Client/.venv/Scripts/python.exe Client/tools/sync_port_status.py` reports all 17 M6 classes `done` (or IDA-proved `skipped`) with `missing: []`.
4. `Godot_v4.7.2-stable_win64_console.exe --headless --path Client --script res://tests/run_tests.gd` exits `0` with all suites passing.
5. `/review` against IDA + `git diff` passes with zero Critical or Major findings.
