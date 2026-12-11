# `CRPGSkillThrowNuclearBomb`

## Behavior summary
`CRPGSkillThrowNuclearBomb` (`sizeof = 68` bytes / `0x44`, primary vtable `0x00C6C070`, ctor `0x007EDEA8`, copy ctor `0x007EE30F`, dtor `0x007ED976`, deleting dtor `0x007EDEF6`, RTTI `0x00E431BC` -> `CRpgSkill`) represents RPG Skill Type `11` (Thrown Nuclear Bomb targeting a cell/entity).
- **Inheritance (`0x007EDEA8` -> `0x007ED0F2`):** Calls `CRpgSkill::CRpgSkill(this, 11)` (`skill_type = 11`, `skill_slot = -1`), embeds `16`-byte helper (`sub_5A3C3A` at `+28`), initializes `this[11..15] = 0`, `this[16] = -1`.
- **Virtual Interface (`0x00C6C070`):**
  - `+0x04` (`0x007EE5EB` -> `0x007EE30F`): `Clone()`.
  - `+0x08` (`0x007ED005`): `Prepare(caster_id, agent, ...)` stores `caster_id` (`this[15]`), `(target_col, target_row)` from `agent.vtable+36` (`this[11], this[12]`), zeroes `this[13], this[14]`, and invokes `agent.vtable+64(this+11, this+13)` (`ResolveThrowTarget`), returning `1`.
  - `+0x0C` (`0x007ECD60` -> `0x009C2BB5`): `Serialize(writer)` writes `this[15]` (caster_id), `this[11..14]` (4 int32s), and `u8` at `+64` (`this[16]` low byte).
  - `+0x10` (`0x007ECD6C`): `GetSkillTableParam(level, skill_table)` queries `sub_9C4399(skill_table, skill_type=11, col=2, level, &out)`.

## Class / state (`CRPGSkillThrowNuclearBomb` -> `RPGSkillThrowNuclearBomb` in `Client/sim/bomb/rpg_skill_throw_nuclear_bomb.gd`)

Extends `RefCounted` (includes `CRpgSkill` `0x007ED0F2` base fields inline).
Evidence: `0x007EDEA8` (ctor), `0x007ED976` (dtor), `0x007ED005` (`Prepare`), `0x009C2BB5` (`Serialize`), `0x007ECD6C` (`GetSkillTableParam`), `0x00C6C070` (vtable).

| Offset | Original Field | Type | Default (`0x007EDEA8`) | Godot Property | Evidence |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `this+0x00..0x1B` | `CRpgSkill` | base (`28B`) | `11, -1` | `skill_type: int = 11`, `skill_slot: int = -1` | `0x007EDEBB` |
| `this+0x1C..0x2B` | `m_cooldown16` | struct (`16B`) | `sub_5A3C3A` | `cooldown_state: int = 0` | `0x007EDECE` |
| `this+0x2C, +0x30` (`+11, +12`) | `m_originX, Y` | `int32, int32` | `0, 0` | `origin_x: int = 0`, `origin_y: int = 0` | `0x007ED027..2C` |
| `this+0x34, +0x38` (`+13, +14`) | `m_targetX, Y` | `int32, int32` | `0, 0` | `target_x: int = 0`, `target_y: int = 0` | `0x007ED032..35` |
| `this+0x3C` (`+15`) | `m_casterId` | `int32` | `0` | `caster_id: int = 0` | `0x007ED017`, `0x009C2BC4` |
| `this+0x40` (`+16`) | `m_flag16` | `int32` (`u8`) | `-1` | `throw_flag: int = -1` | `0x007EDEE3`, `0x009C2BFC` |

## Formulas and constants (with addresses)
1. **Packet Serialization Order (`0x009C2BB5`):**
   `write_u32(caster_id)`, `write_u32(origin_x)`, `write_u32(origin_y)`, `write_u32(target_x)`, `write_u32(target_y)`, `write_u8(throw_flag & 0xFF)`.
2. **SkillTable Query (`0x007ECD6C`):**
   `sub_9C4399(skill_table, skill_type=11, param_col=2, level)`.

## Flow / state machine
- `prepare(caster_id, origin_x, origin_y, target_x, target_y)` -> `serialize()` emits `[caster_id, origin_x, origin_y, target_x, target_y, u8(throw_flag)]`.

## Enum mappings
- `RPG/SkillTable` `Type = 11` (`0x007EDEBB`).
- **R2 `view/` evaluation:** `No` `view/` adapter needed.

## Test vectors (source: code-evidence)
1. **Defaults & Serialize (`0x007EDEA8`, `0x009C2BB5`):**
   - `var s := RPGSkillThrowNuclearBomb.new()` -> `s.skill_type == 11`, `s.throw_flag == -1`.
   - `s.prepare(3, 1, 2, 4, 5)` -> `s.serialize() == [3, 1, 2, 4, 5, 255]`.

## Functions covered (address list)
- `0x007EDEA8` `CRPGSkillThrowNuclearBomb::CRPGSkillThrowNuclearBomb`, `0x007EE30F` copy ctor, `0x007ED976` dtor, `0x007EDEF6` deleting dtor
- `0x007EE5EB` `Clone` (`+0x04`), `0x007ED005` `Prepare` (`+0x08`), `0x007ECD60` -> `0x009C2BB5` `Serialize` (`+0x0C`), `0x007ECD6C` `GetSkillTableParam` (`+0x10`)

## UNKNOWN
1. **UNKNOWN:** Exact `agent.vtable+64` target-resolution callback inside `0x007ED03F` (owned by RPG Boss/Bomber caster class in M7/M9).
