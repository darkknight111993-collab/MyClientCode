# `CGOMonster` (Inferred Registry Placeholder)

## Behavior summary
**Binary Disambiguation Finding:** `CGOMonster` in `Client/Assets/ca_class_registry_traced.json` has `confidence: "inferred"` and `addr: null` ("Prefix-inferred class for Monster2nd/* and RPG/* enemy entities").
IDA Pro query against `ca_unpacked.exe.i64` (`entity_query` on `names` matching `\\?AV.*Monster` and `\\?AVCGO(Npc|Boss|Mon)`) confirms:
1. There is **no** `.?AVCGOMonster@@` RTTI type descriptor or vtable in `ca_unpacked.exe.i64`.
2. In the original binary, `"Monster2nd/*"` and `"RPG/*"` monsters are implemented by **`CGONpcObject`**, **`CGONpc*`** subclasses (e.g., `CGONpcZzolmanMon`, `CGONpcBasicMon`, `CGONpcAttackMon`, `CGONpcBlueMon`, `CGONpcIceMon`, `CGONpcSnowBearMon`, `CGONpcStarFishMon`, `CGONpcBombMissile`, etc. in **M9/M10**), plus `CNpcCollideStrategyFactory` (`0x00C576FC..`), **`CComponentAddOnMonster`**, and **`CMonsterComponent`**.
3. `CGOMonsterStopEffect` (`0x00580C4C`) extends **`CGameObject`** directly (RTTI `0x00CB87C8 -> 0x00CA5ACC`), NOT `CGOMonster`.

## Class / state (`CGOMonster` -> `GOMonster` in `Client/sim/entity/go_monster.gd`)

Extends `GameObject` (`Client/sim/game_object.gd`).
Evidence: `ca_class_registry_traced.json` (`confidence: "inferred"`), `ca_unpacked.exe.i64` RTTI absence (`entity_query` `0x00CB87C8`, `0x00C576FC`).

Per `SPEC.md` §5 M2 & `task-16-m2-entity.md`, `GOMonster` (`sim/entity/go_monster.gd`) is a lightweight `GameObject` placeholder/contract carrying common monster state (`hp`, `max_hp`, `ai_state`, `move_speed`) if needed by M2 tests/imports, while actual monster implementations reside in M9 (`CGONpcObject` / `CGONpc*`). *(Note: `/porter` may mark `CGOMonster` `done` as a thin `GameObject` base stub or `skipped` only if approved by `SPEC.md`; keeping a thin `GOMonster extends GameObject` stub satisfies `SPEC.md` §5 M2.)*

| Placeholder Field | Type | Default | Evidence |
| :--- | :--- | :--- | :--- |
| `hp` | `int` | `0` | Inferred (`CGOMonster.md`; actual HP/AI lives in M9 `CGONpc*`) |
| `max_hp` | `int` | `0` | Inferred (`CGOMonster.md`) |
| `ai_state` | `int` | `0` | Inferred (`CGOMonster.md`) |
| `move_speed` | `float` | `0.0` | Inferred (`CGOMonster.md`) |

## Formulas and constants (with addresses)
- No formulas exist for `CGOMonster` in `ca_unpacked.exe.i64` (no `.?AVCGOMonster@@` symbol or vtable).
- **Y-Sort Depth Bias (`CGameObject+0x64` verified at `0x0058D298`, `0x0058D464`, `0x0058D57D`, `0x0071FAFF`):**
  - `sub_71FAFF` sorts all `CGameObject*` entities (including monsters/items/bombers) for rendering by `GetPosY(obj) + GetField_0x64(obj)` (`sub_58D575 + sub_58D57D`).

## Flow / state machine
- Delegates to `GameObject`; actual monster AI, collision, and boss attacks belong to M9 (`CGONpcObject` / `CGONpc*`).

## Enum mappings
- None.

## Test vectors (source: code-evidence)
1. **Base Inheritance:** `var m = GOMonster.new()` -> `m is GameObject == true`, `m.hp == 0`, `m.max_hp == 0`.
2. **Y-Sort Key (`0x0071FAFF`):** `m.pos_y = 120`, `m.draw_z_bias = 10` (`+0x64`) -> `m.get_y_sort_key() == 130`.

## Functions covered (address list)
- None (no binary class `.?AVCGOMonster@@` exists; see `0x00CB87C8` `CGOMonsterStopEffect` and `0x00C576FC` `CNpcCollideStrategyFactory`).

## UNKNOWN
1. **UNKNOWN (Binary Absence):** Concrete monster state machine, HP, damage, and speed formulas live in M9 `CGONpcObject` / `CGONpc*` classes (`not yet analyzed in M2`).
2. **R2 `view/` evaluation (`view/entity/go_monster_view.gd`):** **`No` (keep gated OFF)** — `.?AVCGOMonster@@` does not exist in `ca_unpacked.exe.i64` (`CGONpc*` in M9 owns concrete monster rendering); no `CGOMonster`-specific `Draw` parity behavior exists to justify `view/entity/go_monster_view.gd`.
