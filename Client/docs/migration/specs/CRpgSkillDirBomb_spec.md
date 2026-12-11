# `CRpgSkillDirBomb`

## Behavior summary
`CRpgSkillDirBomb` (`sizeof = 60` bytes / `0x3C` at `0x007EE3C5`, primary vtable `0x00C6BF68`, ctor `0x007EDA4A`, copy ctor `0x007EDFA8`, dtor `0x007ED6D4`, deleting dtor `0x007EDA91`, RTTI `0x00E430AC` -> `CRpgSkill`) represents RPG Skill Type `0` (Directional Bomb line/cast).
- **Inheritance (`0x007EDA4A` -> `0x007ED0F2`):** Calls `CRpgSkill::CRpgSkill(this, 0)` (`skill_type = 0`, `skill_slot = -1`), embeds `16`-byte timer/cooldown state at `this+28` (`sub_5A3C3A`), and initializes directional skill params (`dir = 3` at `+44` byte, `row = 0` at `+48`, `col = 0` at `+52`, `caster_id = 0` at `+56`).
- **Virtual Interface (`0x00C6BF68`):**
  - `+0x04` (`0x007EE3AF` -> `0x007EDFA8`): `Clone()` allocates `60` bytes and copy-constructs all fields.
  - `+0x08` (`0x007EC9FB`): `Prepare(caster_id, agent, ...)` stores `caster_id` (`+56`), reads `dir = agent.get_dir()` (`vtable+28`, byte `+44`), and `(row, col) = agent.get_grid_pos()` (`vtable+32`, `+48`, `+52`), returning `1`.
  - `+0x0C` (`0x007ECA36` -> `0x009C26AF`): `Serialize(writer)` writes `caster_id` (int32), `dir` (u8), `row` (u16), `col` (u16).
  - `+0x10` (`0x007ECA42`): `GetSkillTableParam(level, skill_table)` queries `sub_9C4399(skill_table, skill_type=0, col=2, level, &out)`.

## Class / state (`CRpgSkillDirBomb` -> `RpgSkillDirBomb` in `Client/sim/bomb/rpg_skill_dir_bomb.gd`)

Extends `RefCounted` (includes `CRpgSkill` `0x007ED0F2` base fields inline).
Evidence: `0x007EDA4A` (ctor), `0x007EDFA8` (copy ctor), `0x007ED6D4` (dtor), `0x007EC9FB` (`Prepare`), `0x009C26AF` (`Serialize`), `0x007ECA42` (`GetSkillTableParam`), `0x00C6BF68` (vtable).

| Offset | Original Field | Type | Default (`0x007EDA4A`) | Godot Property | Evidence |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `this+0x00..0x1B` | `CRpgSkill` (`skill_type`, `skill_slot`) | base (`28B`) | `0, -1` | `skill_type: int = 0`, `skill_slot: int = -1` | `0x007ED0F2`, `0x007EDA5E` |
| `this+0x1C..0x2B` | `m_cooldown16` | struct (`16B`) | `sub_5A3C3A` | `cooldown_state: int = 0` | `0x007EDA6F` |
| `this+0x2C` (`+44`) | `m_dir` | `uint8` | `3` | `dir: int = 3` | `0x007EDA78`, `0x007ECA17` |
| `this+0x30, +0x34` (`+48, +52`) | `m_row, m_col` | `int32, int32` | `0, 0` | `grid_row: int = 0`, `grid_col: int = 0` | `0x007EDA7C..7F`, `0x007ECA24..2A` |
| `this+0x38` (`+56`) | `m_casterId` | `int32` | `0` | `caster_id: int = 0` | `0x007EDA82`, `0x007ECA0A` |

## Formulas and constants (with addresses)
1. **Packet Serialization Order (`0x009C26AF`):**
   `write_u32(caster_id)`, `write_u8(dir)`, `write_u16(grid_row)`, `write_u16(grid_col)`.
2. **SkillTable Query (`0x007ECA42`):**
   `sub_9C4399(skill_table, skill_type=0, param_col=2, level)`.

## Flow / state machine
- `prepare(caster_id, dir, row, col)` -> `serialize()` emits `[caster_id, u8(dir), u16(row), u16(col)]`; `clone()` deep-copies all fields.

## Enum mappings
- `RPG/SkillTable` `Type = 0` (`0x007EDA5E`).
- **R2 `view/` evaluation:** `No` `view/` adapter needed (pure RPG skill command/payload).

## Test vectors (source: code-evidence)
1. **Defaults & Clone (`0x007EDA4A`, `0x007EDFA8`):**
   - `var s := RpgSkillDirBomb.new()` -> `s.skill_type == 0`, `s.dir == 3`, `s.skill_slot == -1`.
   - `s.prepare(4, 2, 5, 7)` -> `s.serialize() == [4, 2, 5, 7]`; `s.clone().serialize() == [4, 2, 5, 7]`.

## Functions covered (address list)
- `0x007EDA4A` `CRpgSkillDirBomb::CRpgSkillDirBomb`, `0x007EDFA8` copy ctor, `0x007ED6D4` dtor, `0x007EDA91` deleting dtor
- `0x007EE3AF` `Clone` (`+0x04`), `0x007EC9FB` `Prepare` (`+0x08`), `0x007ECA36` -> `0x009C26AF` `Serialize` (`+0x0C`), `0x007ECA42` `GetSkillTableParam` (`+0x10`)
- `0x007ED0F2` `CRpgSkill::CRpgSkill`

## UNKNOWN
1. **UNKNOWN:** Exact field inside `sub_5A3C3A` (`16`-byte helper at `+28`) and `sub_9C4399` column `2` semantics in `CRPGSkillTable` (M11 `CSkillTable`).
