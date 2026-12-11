# `CRpgSkillCrossBomb`

## Behavior summary
`CRpgSkillCrossBomb` (`sizeof = 56` bytes / `0x38` at `0x007EE3F9`, primary vtable `0x00C6BF80`, ctor `0x007EDAB0`, copy ctor `0x007EDFF7`, dtor `0x007ED70F`, deleting dtor `0x007EDAF6`, RTTI `0x00E430D0` -> `CRpgSkill`) represents RPG Skill Type `1` (Cross-pattern bomb cast).
- **Inheritance (`0x007EDAB0` -> `0x007ED0F2`):** Calls `CRpgSkill::CRpgSkill(this, 1)` (`skill_type = 1`, `skill_slot = -1`), embeds `16`-byte helper (`sub_5A3C3A` at `+28`), and stores `(grid_row, grid_col, caster_id)` at `+44, +48, +52`.
- **Virtual Interface (`0x00C6BF80`):**
  - `+0x04` (`0x007EE3E3` -> `0x007EDFF7`): `Clone()` allocates `56` bytes and copies all fields.
  - `+0x08` (`0x007ECA64`): `Prepare(caster_id, agent, ...)` stores `caster_id` (`+52`) and `(row, col) = agent.get_grid_pos()` (`vtable+32`, `+44, +48`), returning `1`.
  - `+0x0C` (`0x007ECA91` -> `0x009C2789`): `Serialize(writer)` writes `caster_id`, `row`, `col`.
  - `+0x10` (`0x007ECA9D`): `GetSkillTableParam(level, skill_table)` queries `sub_9C4399(skill_table, skill_type=1, col=2, level, &out)`.

## Class / state (`CRpgSkillCrossBomb` -> `RpgSkillCrossBomb` in `Client/sim/bomb/rpg_skill_cross_bomb.gd`)

Extends `RefCounted` (includes `CRpgSkill` `0x007ED0F2` base fields inline).
Evidence: `0x007EDAB0` (ctor), `0x007EDFF7` (copy ctor), `0x007ED70F` (dtor), `0x007ECA64` (`Prepare`), `0x007ECA9D` (`GetSkillTableParam`), `0x00C6BF80` (vtable).

| Offset | Original Field | Type | Default (`0x007EDAB0`) | Godot Property | Evidence |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `this+0x00..0x1B` | `CRpgSkill` | base (`28B`) | `1, -1` | `skill_type: int = 1`, `skill_slot: int = -1` | `0x007EDAC3` |
| `this+0x1C..0x2B` | `m_cooldown16` | struct (`16B`) | `sub_5A3C3A` | `cooldown_state: int = 0` | `0x007EDAD5` |
| `this+0x2C, +0x30` (`+44, +48`) | `m_row, m_col` | `int32, int32` | `0, 0` | `grid_row: int = 0`, `grid_col: int = 0` | `0x007EDADE..E2`, `0x007ECA80..86` |
| `this+0x34` (`+52`) | `m_casterId` | `int32` | `0` | `caster_id: int = 0` | `0x007EDAE6`, `0x007ECA75` |

## Formulas and constants (with addresses)
1. **SkillTable Query (`0x007ECA9D`):**
   `sub_9C4399(skill_table, skill_type=1, param_col=2, level)`.

## Flow / state machine
- `prepare(caster_id, row, col)` -> stores `(caster_id, row, col)`; pairs visually with `GORPGSkillCrossBomb` (`"RPG/SkillCrossBomb"`).

## Enum mappings
- `RPG/SkillTable` `Type = 1` (`0x007EDAC3`).
- **R2 `view/` evaluation:** `No` `view/` adapter needed.

## Test vectors (source: code-evidence)
1. **Defaults & Prepare (`0x007EDAB0`, `0x007ECA64`):**
   - `var s := RpgSkillCrossBomb.new()` -> `s.skill_type == 1`, `s.skill_slot == -1`; `s.prepare(2, 6, 8)` -> `s.caster_id == 2`, `s.grid_row == 6`, `s.grid_col == 8`.

## Functions covered (address list)
- `0x007EDAB0` `CRpgSkillCrossBomb::CRpgSkillCrossBomb`, `0x007EDFF7` copy ctor, `0x007ED70F` dtor, `0x007EDAF6` deleting dtor
- `0x007EE3E3` `Clone` (`+0x04`), `0x007ECA64` `Prepare` (`+0x08`), `0x007ECA91` `Serialize` (`+0x0C`), `0x007ECA9D` `GetSkillTableParam` (`+0x10`)

## UNKNOWN
1. **UNKNOWN:** Exact wire field widths inside `loc_9C2789` (`0x007ECA91` tail jump) and `sub_9C4399` column `2` lookup in `CSkillTable` (M11).
