# Task 19: Milestone M5 — `GameObject (Bomb)` Part 2: Explosions, Missiles & RPG Skills (17 Classes)

## Scope & Sequential Class Order (`R4`)
Port all 17 classes of Milestone **M5** in strict topological dependency order (disjoint from M1 `sim/tile/`, M2 `sim/entity/`, M3 `sim/bomber/`, and M4 `sim/bomb/` Part 1 files; builds on `GameObject`, `GOShipEffect`, `BombMissileCollider`, and `GOGameBomb`):

- **Batch M5a (7 classes — explosion effects, missiles, present box & hidden-catch):**
  1. `CGOEffectBombExplosion` (`0x007DCBE2`) -> `GOEffectBombExplosion` (`sim/bomb/go_effect_bomb_explosion.gd`) *(extends `GameObject`; R2 `view/` gated on `/analyst` parity proof -> `view/bomb/go_bomb_explosion_view.gd`)*
  2. `CGOBombExplosionEffect` (`0x00583A38`) -> `GOBombExplosionEffect` (`sim/bomb/go_bomb_explosion_effect.gd`) *(extends `GameObject`)*
  3. `CGOShipEffectSharkEatBomb` (`0x005BC14E`) -> `GOShipEffectSharkEatBomb` (`sim/bomb/go_ship_effect_shark_eat_bomb.gd`) *(extends `GOShipEffect` from M2)*
  4. `CGOFallingNuclearBomb` (`0x007B3D96`) -> `GOFallingNuclearBomb` (`sim/bomb/go_falling_nuclear_bomb.gd`) *(extends `GameObject`)*
  5. `CGONpcBombMissile` (`0x0075FFDD`) -> `GONpcBombMissile` (`sim/bomb/go_npc_bomb_missile.gd`) *(extends `GameObject` / composes `CGONpcBasicMon` base + `BombMissileCollider` from M4a)*
  6. `CGOSkillBombMissile` (`0x007B4279`) -> `GOSkillBombMissile` (`sim/bomb/go_skill_bomb_missile.gd`) *(extends `GameObject` + embedded collider at `+144`)*
  7. `CGORPGSkillCrossBomb` (`0x00575BEC`) -> `GORPGSkillCrossBomb` (`sim/bomb/gorpg_skill_cross_bomb.gd`) *(extends `GameObject` / `sub_488B8E` base)*

- **Batch M5b (10 classes — RPG skill controllers, PresentBombBox & HiddenCatch):**
  8. `CRpgSkillDirBomb` (`0x007ED6D4`) -> `RpgSkillDirBomb` (`sim/bomb/rpg_skill_dir_bomb.gd`) *(extends `RefCounted` with `CRpgSkill` `0x007ECE3C` base fields)*
  9. `CRpgSkillCrossBomb` (`0x007ED70F`) -> `RpgSkillCrossBomb` (`sim/bomb/rpg_skill_cross_bomb.gd`) *(uses `GORPGSkillCrossBomb`)*
  10. `CRPGSkillBombMissile` (`0x007ED7FB`) -> `RPGSkillBombMissile` (`sim/bomb/rpg_skill_bomb_missile.gd`) *(uses `GOSkillBombMissile`)*
  11. `CRPGSkillNuclearBomb` (`0x007ED74A`) -> `RPGSkillNuclearBomb` (`sim/bomb/rpg_skill_nuclear_bomb.gd`)
  12. `CRPGSkillFallingNuclearBomb` (`0x007ED785`) -> `RPGSkillFallingNuclearBomb` (`sim/bomb/rpg_skill_falling_nuclear_bomb.gd`) *(uses `GOFallingNuclearBomb`)*
  13. `CRPGSkillThrowNuclearBomb` (`0x007ED976`) -> `RPGSkillThrowNuclearBomb` (`sim/bomb/rpg_skill_throw_nuclear_bomb.gd`)
  14. `CRPGSkillRectNuclearBombBoss` (`0x007ED9B1`) -> `RPGSkillRectNuclearBombBoss` (`sim/bomb/rpg_skill_rect_nuclear_bomb_boss.gd`)
  15. `CPresentBombBox` (`0x00658B1A`) -> `PresentBombBox` (`sim/bomb/present_bomb_box.gd`) *(extends `RefCounted`)*
  16. `CHiddenCatchBomb` (`0x0043E876`) -> `HiddenCatchBomb` (`sim/bomb/hidden_catch_bomb.gd`) *(extends `GOGameBomb` from M4b)*
  17. `CHiddenCatchBombOperator` (`0x0043F160`) -> `HiddenCatchBombOperator` (`sim/bomb/hidden_catch_bomb_operator.gd`) *(manages `HiddenCatchBomb` instances)*

## Inheritance & Composition Rules for `/analyst` & `/porter`
1. **`CRpgSkill*` Base (`0x007ECE3C`):** `CRpgSkill` is a `"Decompile Scan"` class (not in the 304 tracked classes). `/analyst` must inspect `0x007ECE3C` and `0x005A2C79` (`this+28`) so `/porter` embeds the `CRpgSkill` base fields cleanly inside each `RpgSkill*` class (or via a shared non-scanned helper only if needed without adding an extra `# @orig_class:`).
2. **`CGONpcBombMissile` (`0x0075FFDD`):** Inherits `CGONpcBasicMon` (`0x0075ED92`, `"Decompile Scan"` / M9 `NPC` family) and binds `CBombMissileCollider` (`0x0073F4F3` from M4a). Check `0x0076001C` (`CanDetonate`) and `0x0075C793` (`OnImpact`) referenced in `CBombMissileCollider_spec.md`!
3. **`CGOEffectBombExplosion` (`0x007DCBE2`):** Evaluate R2 `view/` parity (`view/bomb/go_bomb_explosion_view.gd`) for blast stream tiles, arm/center/tip framing, alpha/blend, or rotation if not covered by `GameObjectView`.

## Allowed Files
- **Bundles (`/analyst`):**
  - `Client/docs/migration/bundles/*.md` (via `Client/.venv/Scripts/python.exe Client/tools/make_bundle.py --class <ClassName>`)
- **Specs (`/analyst`):**
  - `Client/docs/migration/specs/CGOEffectBombExplosion_spec.md`
  - `Client/docs/migration/specs/CGOBombExplosionEffect_spec.md`
  - `Client/docs/migration/specs/CGOShipEffectSharkEatBomb_spec.md`
  - `Client/docs/migration/specs/CGOFallingNuclearBomb_spec.md`
  - `Client/docs/migration/specs/CGONpcBombMissile_spec.md`
  - `Client/docs/migration/specs/CGOSkillBombMissile_spec.md`
  - `Client/docs/migration/specs/CGORPGSkillCrossBomb_spec.md`
  - `Client/docs/migration/specs/CRpgSkillDirBomb_spec.md`
  - `Client/docs/migration/specs/CRpgSkillCrossBomb_spec.md`
  - `Client/docs/migration/specs/CRPGSkillBombMissile_spec.md`
  - `Client/docs/migration/specs/CRPGSkillNuclearBomb_spec.md`
  - `Client/docs/migration/specs/CRPGSkillFallingNuclearBomb_spec.md`
  - `Client/docs/migration/specs/CRPGSkillThrowNuclearBomb_spec.md`
  - `Client/docs/migration/specs/CRPGSkillRectNuclearBombBoss_spec.md`
  - `Client/docs/migration/specs/CPresentBombBox_spec.md`
  - `Client/docs/migration/specs/CHiddenCatchBomb_spec.md`
  - `Client/docs/migration/specs/CHiddenCatchBombOperator_spec.md`
- **Simulation (`/porter`):**
  - `Client/sim/bomb/go_effect_bomb_explosion.gd`
  - `Client/sim/bomb/go_bomb_explosion_effect.gd`
  - `Client/sim/bomb/go_ship_effect_shark_eat_bomb.gd`
  - `Client/sim/bomb/go_falling_nuclear_bomb.gd`
  - `Client/sim/bomb/go_npc_bomb_missile.gd`
  - `Client/sim/bomb/go_skill_bomb_missile.gd`
  - `Client/sim/bomb/gorpg_skill_cross_bomb.gd`
  - `Client/sim/bomb/rpg_skill_dir_bomb.gd`
  - `Client/sim/bomb/rpg_skill_cross_bomb.gd`
  - `Client/sim/bomb/rpg_skill_bomb_missile.gd`
  - `Client/sim/bomb/rpg_skill_nuclear_bomb.gd`
  - `Client/sim/bomb/rpg_skill_falling_nuclear_bomb.gd`
  - `Client/sim/bomb/rpg_skill_throw_nuclear_bomb.gd`
  - `Client/sim/bomb/rpg_skill_rect_nuclear_bomb_boss.gd`
  - `Client/sim/bomb/present_bomb_box.gd`
  - `Client/sim/bomb/hidden_catch_bomb.gd`
  - `Client/sim/bomb/hidden_catch_bomb_operator.gd`
  - `Client/sim/sim_enums.gd` (only if an IDA-proved bomb/skill enum is needed)
- **View Adapters (Gated on `/analyst` R2 parity proof):**
  - `Client/view/bomb/go_bomb_explosion_view.gd` (gated on `CGOEffectBombExplosion_spec.md` R2 parity proof)
- **Tests (`/qa-parity`):**
  - `Client/tests/bomb/test_go_effect_bomb_explosion.gd`
  - `Client/tests/bomb/test_go_bomb_explosion_effect.gd`
  - `Client/tests/bomb/test_go_ship_effect_shark_eat_bomb.gd`
  - `Client/tests/bomb/test_go_falling_nuclear_bomb.gd`
  - `Client/tests/bomb/test_go_npc_bomb_missile.gd`
  - `Client/tests/bomb/test_go_skill_bomb_missile.gd`
  - `Client/tests/bomb/test_gorpg_skill_cross_bomb.gd`
  - `Client/tests/bomb/test_rpg_skill_dir_bomb.gd`
  - `Client/tests/bomb/test_rpg_skill_cross_bomb.gd`
  - `Client/tests/bomb/test_rpg_skill_bomb_missile.gd`
  - `Client/tests/bomb/test_rpg_skill_nuclear_bomb.gd`
  - `Client/tests/bomb/test_rpg_skill_falling_nuclear_bomb.gd`
  - `Client/tests/bomb/test_rpg_skill_throw_nuclear_bomb.gd`
  - `Client/tests/bomb/test_rpg_skill_rect_nuclear_bomb_boss.gd`
  - `Client/tests/bomb/test_present_bomb_box.gd`
  - `Client/tests/bomb/test_hidden_catch_bomb.gd`
  - `Client/tests/bomb/test_hidden_catch_bomb_operator.gd`
  - `Client/tests/run_tests.gd` (register all M5 suites)

## Acceptance Criteria
1. Every spec in `Client/docs/migration/specs/` follows `.agent/skills/analyst/SKILL.md`, cites exact `.i64` (`session_id: "9a95e716"`) primary addresses (`< 0x00C00000`) + pseudocode excerpts, evaluates R2 `view/` gating (`CGOEffectBombExplosion`), resolves `CGONpcBombMissile` `0x0076001C`/`0x0075C793`, and explicitly marks unverified details as `UNKNOWN`.
2. Each `sim/bomb/*.gd` class extends `RefCounted` (`GameObject` / `GOShipEffect` / `GOGameBomb` hierarchy), carries a single `# @orig_class:` header matching `SPEC.md` §5 M5, uses `u8`/`s16`/`s32`/`u32` where bit-width matters, and has zero `Node`/`SceneTree` dependencies.
3. `Client/.venv/Scripts/python.exe Client/tools/sync_port_status.py` reports all 17 M5 classes `done` (or IDA-proved `skipped`) with `missing: []`.
4. `Godot_v4.7.2-stable_win64_console.exe --headless --path Client --script res://tests/run_tests.gd` exits `0` with all suites passing.
5. `/review` against IDA + `git diff` passes with zero Critical or Major findings.
