# `CRPGSkillBombMissile`

## Behavior summary
`CRPGSkillBombMissile` (`sizeof = 72` bytes / `0x48` at `0x007EE4C9`, primary vtable `0x00C6BFE0`, ctor `0x007EDC4F`, copy ctor `0x007EE131`, dtor `0x007ED7FB`, deleting dtor `0x007EDC9C`, RTTI `0x00E43140` -> `CRpgSkill`) represents RPG Skill Type `5` (launches `CGOSkillBombMissile`).
- **Inheritance (`0x007EDC4F` -> `0x007ED0F2`):** Calls `CRpgSkill::CRpgSkill(this, 5)` (`skill_type = 5`, `skill_slot = -1`), embeds `16`-byte helper (`sub_5A3C3A` at `+28`), and zeroes `7` dwords at `this[11..17]` (`+44..+68`).
- **Virtual Interface (`0x00C6BFE0`):**
  - `+0x04` (`0x007EE4B3` -> `0x007EE131`): `Clone()` allocates `72` bytes and `qmemcpy`s `0x1C` (`28`) payload bytes (`this[11..17]`).
  - `+0x08` (`0x007ECBDD`): `Prepare(caster_id, agent, ...)` stores `caster_id` (`this[17]` = `+68`), `(row, col) = agent.get_grid_pos()` (`this[14], this[15]`), and `dir = agent.get_dir()` (`this[16]`), returning `1`.
  - `+0x0C` (`0x007ECC18` -> `0x009C28F8`): `Serialize(writer)` writes `caster_id` (int32), `this[11..15]` as 5 `u16`s, and `dir` (`u8` at `+64`)!
  - `+0x10` (`0x007ECC24`): `GetSkillTableParam(level, skill_table)` queries `sub_9C4399(skill_table, skill_type=5, col=2, level, &out)`.

## Class / state (`CRPGSkillBombMissile` -> `RPGSkillBombMissile` in `Client/sim/bomb/rpg_skill_bomb_missile.gd`)

Extends `RefCounted` (includes `CRpgSkill` `0x007ED0F2` base fields inline).
Evidence: `0x007EDC4F` (ctor), `0x007EE131` (copy ctor), `0x007ED7FB` (dtor), `0x007ECBDD` (`Prepare`), `0x009C28F8` (`Serialize`), `0x007ECC24` (`GetSkillTableParam`), `0x00C6BFE0` (vtable).

| Offset | Original Field | Type | Default (`0x007EDC4F`) | Godot Property | Evidence |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `this+0x00..0x1B` | `CRpgSkill` | base (`28B`) | `5, -1` | `skill_type: int = 5`, `skill_slot: int = -1` | `0x007EDC62` |
| `this+0x1C..0x2B` | `m_cooldown16` | struct (`16B`) | `sub_5A3C3A` | `cooldown_state: int = 0` | `0x007EDC75` |
| `this+0x2C..0x34` (`+11..+13`) | `m_missileId, m_ownerSlot, m_power` | `int32` x3 | `0, 0, 0` | `missile_id: int = 0`, `owner_slot: int = 0`, `power: int = 0` | `0x007B4B5A..73`, `0x009C2912..2A` |
| `this+0x38, +0x3C` (`+14, +15`) | `m_row, m_col` | `int32, int32` | `0, 0` | `grid_row: int = 0`, `grid_col: int = 0` | `0x007ECBFC..02` |
| `this+0x40` (`+16`) | `m_dir` | `uint8` / `int32` | `0` | `dir: int = 0` | `0x007ECC0C`, `0x009C2953` |
| `this+0x44` (`+17`) | `m_casterId` | `int32` | `0` | `caster_id: int = 0` | `0x007EDC8D`, `0x007ECBEF` |

## Formulas and constants (with addresses)
1. **Packet Serialization Order (`0x009C28F8`, also used by `CGOSkillBombMissile` `0x007B4B85`):**
   `write_u32(caster_id)`, `write_u16(missile_id)`, `write_u16(owner_slot)`, `write_u16(power)`, `write_u16(grid_row)`, `write_u16(grid_col)`, `write_u8(dir)`.
2. **SkillTable Query (`0x007ECC24`):**
   `sub_9C4399(skill_table, skill_type=5, param_col=2, level)`.

## Flow / state machine
- `prepare(caster_id, row, col, dir)` -> populates launch coordinates & direction; `serialize()` emits the 7-field missile packet matching `CGOSkillBombMissile::EmitSkillImpact` (`0x007B4AF6`).

## Enum mappings
- `RPG/SkillTable` `Type = 5` (`0x007EDC62`).
- **R2 `view/` evaluation:** `No` `view/` adapter needed (pure skill descriptor; visual projectile is `GOSkillBombMissile`).

## Test vectors (source: code-evidence)
1. **Defaults & Serialize (`0x007EDC4F`, `0x007ECBDD`, `0x009C28F8`):**
   - `var s := RPGSkillBombMissile.new()`; `s.prepare(9, 4, 6, 2)` -> `s.skill_type == 5`, `s.serialize() == [9, 0, 0, 0, 4, 6, 2]`.

## Functions covered (address list)
- `0x007EDC4F` `CRPGSkillBombMissile::CRPGSkillBombMissile`, `0x007EE131` copy ctor, `0x007ED7FB` dtor, `0x007EDC9C` deleting dtor
- `0x007EE4B3` `Clone` (`+0x04`), `0x007ECBDD` `Prepare` (`+0x08`), `0x007ECC18` -> `0x009C28F8` `Serialize` (`+0x0C`), `0x007ECC24` `GetSkillTableParam` (`+0x10`)

## UNKNOWN
1. **UNKNOWN:** Exact `sub_9C4399` column `2` return unit in `CSkillTable` (M11).
