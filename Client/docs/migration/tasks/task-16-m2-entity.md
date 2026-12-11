# Task 16: Milestone M2 — `GameObject (Entity)` (12 Classes)

## Scope & Sequential Class Order (`R4`)
Port all 12 classes of Milestone **M2** in dependency order (disjoint from M1 `sim/tile/`, `sim/system/`, and `tests/tile/`):
1. `CGOItem` (`0x005B6003` ctor / `0x005B60E7` dtor) -> `GOItem` (`sim/entity/go_item.gd`)
2. `CGOItemEffect` (`0x0058BA7C` ctor / `0x0058A62D` dtor) -> `GOItemEffect` (`sim/entity/go_item_effect.gd`)
3. `CGOPet` (`0x005BB471` ctor / `0x005BAA22` dtor) -> `GOPet` (`sim/entity/go_pet.gd`)
4. `CGOShip` (`0x005BC4E0` ctor / `0x005BC3F4` dtor) -> `GOShip` (`sim/entity/go_ship.gd`)
5. `CGOShipEffect` (`0x005BC0DC` ctor / `0x005BC11A` dtor) -> `GOShipEffect` (`sim/entity/go_ship_effect.gd`)
6. `CGOMonster` (inferred/`null` — no `.?AVCGOMonster@@` RTTI; enemy AI/bosses live in M9 `CGONpc*`) -> `GOMonster` (`sim/entity/go_monster.gd`)
7. `CGOMonsterStopEffect` (`0x00580C4C` ctor / `0x00580C8A` dtor) -> `GOMonsterStopEffect` (`sim/entity/go_monster_stop_effect.gd`)
8. `CGOEffect` (inferred/`null` — no `.?AVCGOEffect@@` RTTI; concrete effects extend `CGameObject` or `CGOBomberEffect` `0x00576189`) -> `GOEffect` (`sim/entity/go_effect.gd`)
9. `CGOEffectShooting` (`0x007DC4B7` ctor / `0x007DC8AB` dtor) -> `GOEffectShooting` (`sim/entity/go_effect_shooting.gd`)
10. `CGOEffectEatItem` (`0x007DCE34` ctor / `0x007DCC5F` dtor) -> `GOEffectEatItem` (`sim/entity/go_effect_eat_item.gd`)
11. `CGOEffectHPRecover` (`0x007DCDD6` ctor / `0x007DCC2C` dtor) -> `GOEffectHPRecover` (`sim/entity/go_effect_hp_recover.gd`)
12. `CGOEffectPowerUp` (`0x007DCE92` ctor / `0x007DCC92` dtor) -> `GOEffectPowerUp` (`sim/entity/go_effect_power_up.gd`)

## Allowed Files
- **Specs (`/analyst`):**
  - `Client/docs/migration/specs/CGOItem_spec.md`
  - `Client/docs/migration/specs/CGOItemEffect_spec.md`
  - `Client/docs/migration/specs/CGOPet_spec.md`
  - `Client/docs/migration/specs/CGOShip_spec.md`
  - `Client/docs/migration/specs/CGOShipEffect_spec.md`
  - `Client/docs/migration/specs/CGOMonster_spec.md`
  - `Client/docs/migration/specs/CGOMonsterStopEffect_spec.md`
  - `Client/docs/migration/specs/CGOEffect_spec.md`
  - `Client/docs/migration/specs/CGOEffectShooting_spec.md`
  - `Client/docs/migration/specs/CGOEffectEatItem_spec.md`
  - `Client/docs/migration/specs/CGOEffectHPRecover_spec.md`
  - `Client/docs/migration/specs/CGOEffectPowerUp_spec.md`
- **Simulation (`/porter`):**
  - `Client/sim/game_object.gd` (only if `draw_z_bias` `+0x64` / `sub_58D57D` / `sub_58D464` helper is added)
  - `Client/sim/entity/*.gd` (one `# @orig_class:` per file as listed above)
  - `Client/sim/sim_enums.gd` (only if an IDA-proved enum is needed)
- **View Adapters (Gated on `/analyst` R2 parity proof):**
  - `Client/view/entity/go_monster_view.gd` (gated: see `CGOMonster_spec.md` R2 verdict)
  - `Client/view/entity/go_effect_view.gd` (gated: see `CGOEffect_spec.md` R2 verdict)
- **Tests (`/qa-parity`):**
  - `Client/tests/entity/test_*.gd` (one per ported entity class)
  - `Client/tests/run_tests.gd` (register all M2 suites)

## Acceptance Criteria
1. Every spec in `Client/docs/migration/specs/` follows `.agent/skills/analyst/SKILL.md`, cites exact `.i64` (`session_id: "9a95e716"`) addresses + pseudocode excerpts, evaluates R2 `view/` gating (`CGOMonster`, `CGOEffect`), documents `CGameObject+0x64` (`sub_58D57D` / `sub_71FAFF`) Y-sort usage, and marks unverified behavior as `UNKNOWN`.
2. Each `sim/entity/*.gd` class extends `RefCounted` (`GameObject` / `GOEffect` / `GOShipEffect` / `GOMonster` hierarchy), uses exact bit-width helpers (`u8`, `s16`, `s32`, `u32`), and has zero `Node`/`SceneTree` dependencies.
3. `Client/.venv/Scripts/python.exe Client/tools/sync_port_status.py` reports all 12 M2 classes `done` (or IDA-proved `skipped` where binary class does not exist) with `missing: []`.
4. `Godot_v4.7.2-stable_win64_console.exe --headless --path Client --script res://tests/run_tests.gd` exits `0` with all suites passing.
5. `/review` against IDA + `git diff` passes with zero Critical or Major findings.
