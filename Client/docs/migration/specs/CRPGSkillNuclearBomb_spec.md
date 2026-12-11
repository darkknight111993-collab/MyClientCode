# `CRPGSkillNuclearBomb`

## Behavior summary
`CRPGSkillNuclearBomb` (`sizeof = 56` bytes / `0x38` at `0x007EE42D`, primary vtable `0x00C6BF98`, ctor `0x007EDB15`, copy ctor `0x007EE045`, dtor `0x007ED74A`, deleting dtor `0x007EDB5B`, RTTI `0x00E430F4` -> `CRpgSkill`) represents RPG Skill Type `2` (Nuclear Bomb blast).
- **Inheritance (`0x007EDB15` -> `0x007ED0F2`):** Calls `CRpgSkill::CRpgSkill(this, 2)` (`skill_type = 2`, `skill_slot = -1`), embeds `16`-byte helper (`sub_5A3C3A` at `+28`), and stores `(grid_row, grid_col, caster_id)` at `+44, +48, +52`.
- **Virtual Interface (`0x00C6BF98`):**
  - `+0x04` (`0x007EE417` -> `0x007EE045`): `Clone()` allocates `56` bytes and copies all fields.
  - `+0x08` (`0x007ECABF`): `Prepare(caster_id, agent, ...)` stores `caster_id` (`+52`) and `(row, col) = agent.get_grid_pos()` (`+44, +48`), returning `1`.
  - `+0x0C` (`0x007ECAEC` -> `0x009C2789`): `Serialize(writer)` writes `(caster_id, row, col)`.
  - `+0x10` (`0x007ECAF8`): `GetSkillTableParam(level, skill_table)` queries `sub_9C4399(skill_table, skill_type=2, col=3, level, &out)` (note `col = 3` at `0x007ECB0A`!).

## Class / state (`CRPGSkillNuclearBomb` -> `RPGSkillNuclearBomb` in `Client/sim/bomb/rpg_skill_nuclear_bomb.gd`)

Extends `RefCounted` (includes `CRpgSkill` `0x007ED0F2` base fields inline).
Evidence: `0x007EDB15` (ctor), `0x007ED74A` (dtor), `0x007ECABF` (`Prepare`), `0x007ECAF8` (`GetSkillTableParam`), `0x00C6BF98` (vtable).

| Offset | Original Field | Type | Default (`0x007EDB15`) | Godot Property | Evidence |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `this+0x00..0x1B` | `CRpgSkill` | base (`28B`) | `2, -1` | `skill_type: int = 2`, `skill_slot: int = -1` | `0x007EDB28` |
| `this+0x1C..0x2B` | `m_cooldown16` | struct (`16B`) | `sub_5A3C3A` | `cooldown_state: int = 0` | `0x007EDB3A` |
| `this+0x2C, +0x30` (`+44, +48`) | `m_row, m_col` | `int32, int32` | `0, 0` | `grid_row: int = 0`, `grid_col: int = 0` | `0x007ECADB..E1` |
| `this+0x34` (`+52`) | `m_casterId` | `int32` | `0` | `caster_id: int = 0` | `0x007ECAD0` |

## Formulas and constants (with addresses)
1. **SkillTable Query (`0x007ECAF8`):**
   `sub_9C4399(skill_table, skill_type=2, param_col=3, level)` (`0x007ECB0A`).

## Flow / state machine
- `prepare(caster_id, row, col)` -> records cast target tile and caster ID.

## Enum mappings
- `RPG/SkillTable` `Type = 2` (`0x007EDB28`).
- **R2 `view/` evaluation:** `No` `view/` adapter needed.

## Test vectors (source: code-evidence)
1. **Defaults & Prepare (`0x007EDB15`, `0x007ECABF`):**
   - `var s := RPGSkillNuclearBomb.new()`; `s.prepare(1, 3, 9)` -> `s.skill_type == 2`, `s.caster_id == 1`, `s.grid_row == 3`, `s.grid_col == 9`.

## Functions covered (address list)
- `0x007EDB15` `CRPGSkillNuclearBomb::CRPGSkillNuclearBomb`, `0x007EE045` copy ctor, `0x007ED74A` dtor, `0x007EDB5B` deleting dtor
- `0x007EE417` `Clone` (`+0x04`), `0x007ECABF` `Prepare` (`+0x08`), `0x007ECAEC` `Serialize` (`+0x0C`), `0x007ECAF8` `GetSkillTableParam` (`+0x10`)

## UNKNOWN
1. **UNKNOWN:** Exact `loc_9C2789` packet layout (`0x007ECAEC`) and `sub_9C4399` column `3` unit in `CSkillTable` (M11).
