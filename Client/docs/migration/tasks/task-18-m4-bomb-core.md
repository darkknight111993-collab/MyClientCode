# Task 18: Milestone M4 — `GameObject (Bomb)` Part 1: Core Bomb, Ownership & Colliders (17 Classes)

## Scope & Sequential Class Order (`R4`)
Port all 17 classes of Milestone **M4** in strict topological dependency order (disjoint from M1 `sim/tile/`, M2 `sim/entity/`, and M3 `sim/bomber/`):
- **Batch M4a (9 classes — interfaces, ownership, skin/deco & colliders):**
  1. `IGridBaseBombUseAbleObject` (`0x00577A2E`) -> `IGridBaseBombUseAbleObject` (`sim/bomb/i_grid_base_bomb_use_able_object.gd`)
  2. `CBombUseAble` (`0x00758A27`) -> `BombUseAble` (`sim/bomb/bomb_use_able.gd`)
  3. `CBombOwner` (`0x00579A67`) -> `BombOwner` (`sim/bomb/bomb_owner.gd`)
  4. `CBombOwnerNotBomber` (`0x00579E9F`) -> `BombOwnerNotBomber` (`sim/bomb/bomb_owner_not_bomber.gd`)
  5. `CBombOwnerMonster` (`0x006E390C`) -> `BombOwnerMonster` (`sim/bomb/bomb_owner_monster.gd`)
  6. `CBombOwnerDomino` (`0x008742DF`) -> `BombOwnerDomino` (`sim/bomb/bomb_owner_domino.gd`)
  7. `CBombDecoMan` (`0x0058F7B6`) -> `BombDecoMan` (`sim/bomb/bomb_deco_man.gd`)
  8. `CRPGBombDecoItem` (`0x008C8A78`) -> `RPGBombDecoItem` (`sim/bomb/rpg_bomb_deco_item.gd`)
  9. `CBombMissileCollider` (`0x0073F4F3`) -> `BombMissileCollider` (`sim/bomb/bomb_missile_collider.gd`)
- **Batch M4b (8 classes — bomb entities & AI bomb goal):**
  10. `CGOBomb` (`0x0058FBC6`) -> `GOBomb` (`sim/bomb/go_bomb.gd`)
  11. `CGOGameBomb` (`0x0043E79D`) -> `GOGameBomb` (`sim/bomb/go_game_bomb.gd`)
  12. `CGOBombSprinkler` (`0x0075244F`) -> `GOBombSprinkler` (`sim/bomb/go_bomb_sprinkler.gd`)
  13. `CGOSealBomb` (`0x00769A44`) -> `GOSealBomb` (`sim/bomb/go_seal_bomb.gd`)
  14. `CGOSnowBomb` (`0x005BD6AF`) -> `GOSnowBomb` (`sim/bomb/go_snow_bomb.gd`)
  15. `CGOBombDomino` (`0x00875FE9`) -> `GOBombDomino` (`sim/bomb/go_bomb_domino.gd`)
  16. `CGOSpecialThrowBomb` (`0x005BE4E3`) -> `GOSpecialThrowBomb` (`sim/bomb/go_special_throw_bomb.gd`)
  17. `CAIGoalBomb` (`0x0078B323`) -> `AIGoalBomb` (`sim/bomb/ai_goal_bomb.gd`)

## Multiple-Inheritance Composition Rules (GDScript Single Inheritance)
Because GDScript only supports single `extends`, C++ multiple inheritance verified in `.i64` must be modeled cleanly via typed composition + forwarding accessors (zero duplicate state):
1. **`CGOBomb` (`0x0058FBC6`):** Inherits `CGameObject` (`this+0`) and embeds `CSensorTrigger` (`this+144`, `sub_89FBF7`).
   - GDScript: `GOBomb extends GameObject`, composes `var sensor_trigger: SensorTrigger` (with `trigger_type = 1` per `0x0058FFE1`) and forwards `get_grid_row()`, `get_grid_col()`, `get_power()`, and `get_trigger_type()` gated by `ESensorSuppressFlag`.
2. **`CBombOwner` (`0x00579BFF`):** Embeds `IGridBaseBombUseAbleObject` at `this+8` (`this[2]`).
   - GDScript: `BombOwner extends IGridBaseBombUseAbleObject` (or composes `grid_bomb_iface: IGridBaseBombUseAbleObject` and delegates `can_place_bomb`, `spawn_bomb`, `get_grid_pos`, etc.), while `BombOwnerNotBomber`, `BombOwnerMonster`, and `BombOwnerDomino` extend `BombOwner`.
3. **`CGOBombSprinkler` (`0x0075244F`):** Inherits BOTH `CGameObject` (`sub_58D298(this)`) AND `CBombOwner` (`sub_579BFF(this + 36, a2)`), NOT `CGOBomb`!
   - GDScript: `GOBombSprinkler extends GameObject` and composes `var bomb_owner: BombOwner`, exposing `get_bomb_owner() -> BombOwner` and forwarding pool/drop methods to `bomb_owner`. (Exact inheritance of `CGOSealBomb`, `CGOSnowBomb`, `CGOBombDomino`, `CGOSpecialThrowBomb`, and `CGOGameBomb` must be verified in Batch M4b specs before coding.)
4. **`CBombUseAble` (`0x00758A27`):** Implements `IGridBaseBombUseAbleObject` and delegates grid queries through host back-pointer (`this[1] + 8` -> `this[1]` + `shared_ptr` ref at `this[2]`).

## Allowed Files
- **Specs (`/analyst`):**
  - `Client/docs/migration/specs/IGridBaseBombUseAbleObject_spec.md`
  - `Client/docs/migration/specs/CBombUseAble_spec.md`
  - `Client/docs/migration/specs/CBombOwner_spec.md`
  - `Client/docs/migration/specs/CBombOwnerNotBomber_spec.md`
  - `Client/docs/migration/specs/CBombOwnerMonster_spec.md`
  - `Client/docs/migration/specs/CBombOwnerDomino_spec.md`
  - `Client/docs/migration/specs/CBombDecoMan_spec.md`
  - `Client/docs/migration/specs/CRPGBombDecoItem_spec.md`
  - `Client/docs/migration/specs/CBombMissileCollider_spec.md`
  - `Client/docs/migration/specs/CGOBomb_spec.md`
  - `Client/docs/migration/specs/CGOGameBomb_spec.md`
  - `Client/docs/migration/specs/CGOBombSprinkler_spec.md`
  - `Client/docs/migration/specs/CGOSealBomb_spec.md`
  - `Client/docs/migration/specs/CGOSnowBomb_spec.md`
  - `Client/docs/migration/specs/CGOBombDomino_spec.md`
  - `Client/docs/migration/specs/CGOSpecialThrowBomb_spec.md`
  - `Client/docs/migration/specs/CAIGoalBomb_spec.md`
- **Simulation (`/porter`):**
  - `Client/sim/bomb/*.gd` (one `# @orig_class:` per file as listed above)
  - `Client/sim/sim_enums.gd` (only if an IDA-proved bomb/owner enum is needed)
- **View Adapters (Gated on `/analyst` R2 parity proof):**
  - `Client/view/bomb/go_bomb_view.gd` (gated on `CGOBomb_spec.md` R2 parity proof)
- **Tests (`/qa-parity`):**
  - `Client/tests/bomb/test_*.gd` (one per ported bomb class)
  - `Client/tests/run_tests.gd` (register all M4 suites)

## Acceptance Criteria
1. Every spec in `Client/docs/migration/specs/` follows `.agent/skills/analyst/SKILL.md`, cites exact `.i64` (`9a95e716`) primary addresses (`< 0x00C00000`) + pseudocode excerpts, evaluates R2 `view/` gating (`CGOBomb`), and explicitly marks unverified details as `UNKNOWN`.
2. Each `sim/bomb/*.gd` class extends `RefCounted` (`GameObject` / `IGridBaseBombUseAbleObject` / `BombOwner` / `GOBomb` hierarchy), uses composition per the rules above, uses `u8`/`s16`/`s32`/`u32` where bit-width matters, and has zero `Node`/`SceneTree` dependencies.
3. `Client/.venv/Scripts/python.exe Client/tools/sync_port_status.py` reports all 17 M4 classes `done` (or IDA-proved `skipped` if non-existent) with `missing: []`.
4. `Godot_v4.7.2-stable_win64_console.exe --headless --path Client --script res://tests/run_tests.gd` exits `0` with all suites passing.
5. `/review` against IDA + `git diff` passes with zero Critical or Major findings.
