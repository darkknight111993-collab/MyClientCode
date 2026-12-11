# `CRPGSkillFallingNuclearBomb`

## Behavior summary
`CRPGSkillFallingNuclearBomb` (`sizeof = 56` bytes / `0x38` at `0x007EE461`, primary vtable `0x00C6BFB0`, ctor `0x007EDB7A`, copy ctor `0x007EE093`, dtor `0x007ED785`, deleting dtor `0x007EDBC0`, RTTI `0x00E43118` -> `CRpgSkill`) represents RPG Skill Type `3` (Falling Nuclear Bomb targeting ahead of the caster, spawning `CGOFallingNuclearBomb`).
- **Inheritance (`0x007EDB7A` -> `0x007ED0F2`):** Calls `CRpgSkill::CRpgSkill(this, 3)` (`skill_type = 3`, `skill_slot = -1`), embeds `16`-byte helper (`sub_5A3C3A` at `+28`), and stores `(target_col, target_row, caster_id)` at `+44, +48, +52`.
- **Target Offset Calculation (`0x007ECE71` at `vtable+0x08`):**
  - Reads `range = sub_7ECB48(skill_level, skill_table)` (`sub_9C4399(table, skill_type=3, col=4, level)`).
  - Offsets `(col, row)` from caster position in `dir = agent.get_dir()` (`vtable+28`): `0: col -= range, 1: row -= range, 2: col += range, 3: row += range`.
  - Bounds-checks against map `[0, map_cols) x [0, map_rows)` (`sub_726BA7` / `sub_726BB2`): returns `0` if out of bounds, else stores `(col, row, caster_id)` and returns `1`.
- **Virtual Interface (`0x00C6BFB0`):**
  - `+0x04` (`0x007EE44B` -> `0x007EE093`): `Clone()`.
  - `+0x0C` (`0x007ECE71`? No, `+0x08` is `0x007ECE71`; `+0x0C` is `0x007ECB1A` -> `0x009C27E9` `Serialize`).
  - `+0x10` (`0x007ECB26`): `GetSkillTableParam(level, skill_table)` (`col = 2`).

## Class / state (`CRPGSkillFallingNuclearBomb` -> `RPGSkillFallingNuclearBomb` in `Client/sim/bomb/rpg_skill_falling_nuclear_bomb.gd`)

Extends `RefCounted` (includes `CRpgSkill` `0x007ED0F2` base fields inline).
Evidence: `0x007EDB7A` (ctor), `0x007ED785` (dtor), `0x007ECE71` (`Prepare`), `0x007ECB48` (`GetCastRange`), `0x007ECB26` (`GetSkillTableParam`), `0x00C6BFB0` (vtable).

| Offset | Original Field | Type | Default (`0x007EDB7A`) | Godot Property | Evidence |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `this+0x00..0x1B` | `CRpgSkill` | base (`28B`) | `3, -1` | `skill_type: int = 3`, `skill_slot: int = -1` | `0x007EDB8D` |
| `this+0x1C..0x2B` | `m_cooldown16` | struct (`16B`) | `sub_5A3C3A` | `cooldown_state: int = 0` | `0x007EDB9F` |
| `this+0x2C, +0x30` (`+44, +48`) | `m_targetCol, m_targetRow` | `int32, int32` | `0, 0` | `target_col: int = 0`, `target_row: int = 0` | `0x007ECF1A..1D` |
| `this+0x34` (`+52`) | `m_casterId` | `int32` | `0` | `caster_id: int = 0` | `0x007ECF17` |

## Formulas and constants (with addresses)
1. **Directional Cast Projection (`0x007ECE71`):**
   - `range = sub_9C4399(skill_table, 3, 4, skill_level)` (`0x007ECB48`).
   - `dir 0`: `col -= range`; `dir 1`: `row -= range`; `dir 2`: `col += range`; `dir 3`: `row += range`.
   - Valid iff `0 <= col < map_cols && 0 <= row < map_rows` (`0x007ECF0F`).

## Flow / state machine
- `prepare(caster_id, col, row, dir, range, map_cols, map_rows)` -> projects target cell and validates map bounds -> returns `true`/`false`.

## Enum mappings
- `RPG/SkillTable` `Type = 3` (`0x007EDB8D`); direction uses `0=LEFT, 1=UP, 2=RIGHT, 3=DOWN` (`0x007ECEE3..F7`, matching `0x00C7B88C`).
- **R2 `view/` evaluation:** `No` `view/` adapter needed (visual projectile is `GOFallingNuclearBomb`).

## Test vectors (source: code-evidence)
1. **Directional Cast & Bounds (`0x007ECE71`):**
   - Caster at `(col=5, row=5)`, `dir=2` (`RIGHT`), `range=3`, `map=15x13`: `prepare()` returns `true`, `target_col == 8`, `target_row == 5`.
   - Caster at `(col=1, row=5)`, `dir=0` (`LEFT`), `range=3`: `col = -2 < 0`, `prepare()` returns `false`.

## Functions covered (address list)
- `0x007EDB7A` `CRPGSkillFallingNuclearBomb::CRPGSkillFallingNuclearBomb`, `0x007EE093` copy ctor, `0x007ED785` dtor, `0x007EDBC0` deleting dtor
- `0x007EE44B` `Clone` (`+0x04`), `0x007ECE71` `Prepare` (`+0x08`), `0x007ECB1A` `Serialize` (`+0x0C`), `0x007ECB26` `GetSkillTableParam` (`+0x10`)
- `0x007ECB48` `GetCastRange`

## UNKNOWN
1. **UNKNOWN:** Exact `sub_9C27E9` packet layout (`0x007ECB1A` / `CGOFallingNuclearBomb` `0x007B3FC4`) and `sub_9C4399` column `2`/`4` table values in `CSkillTable` (M11).
