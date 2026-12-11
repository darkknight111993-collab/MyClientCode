# `CRPGSkillRectNuclearBombBoss`

## Behavior summary
`CRPGSkillRectNuclearBombBoss` (`sizeof = 68` bytes / `0x44`, primary vtable `0x00C6C088`, ctor `0x007EDF15`, copy ctor `0x007EE35F`, dtor `0x007ED9B1`, deleting dtor `0x007EDF63`, RTTI `0x00E431E4` -> `CRpgSkill`) represents RPG Skill Type `12` (Boss Rectangular Nuclear Bomb barrage).
- **Inheritance (`0x007EDF15` -> `0x007ED0F2`):** Calls `CRpgSkill::CRpgSkill(this, 12)` (`skill_type = 12`, `skill_slot = -1`), embeds `16`-byte helper (`sub_5A3C3A` at `+28`), initializes `this[11..15] = 0`, `this[16] = -1`.
- **Virtual Interface (`0x00C6C088`):**
  - `+0x04` (`0x007EE61F` -> `0x007EE35F`): `Clone()` allocates `68` bytes and `qmemcpy`s `0x18` (`24`) payload bytes (`this[11..16]`).
  - `+0x08` (`0x007ED04B`): `Prepare(caster_id, agent, ...)` stores `caster_id` (`this[15]`), `(origin_x, origin_y)` from `agent.vtable+36` (`this[11], this[12]`), `(rect_w, rect_h)` from `agent.vtable+40(0)` and `agent.vtable+40(1)` (`this[13], this[14]`), and calls `agent.vtable+72(this+11, this+13)` (`ResolveBossRectTarget`), returning `1`.
  - `+0x0C` (`0x007ECD8E` -> `0x009C2B1A`): `Serialize(writer)` writes `this[15]` (caster_id), `this[11..14]` (4 int32s), and `u8` at `+64` (`this[16]` low byte).
  - `+0x10` (`0x007ECD9A`): `GetSkillTableParam(level, skill_table)` queries `sub_9C4399(skill_table, skill_type=12, col=2, level, &out)`.

## Class / state (`CRPGSkillRectNuclearBombBoss` -> `RPGSkillRectNuclearBombBoss` in `Client/sim/bomb/rpg_skill_rect_nuclear_bomb_boss.gd`)

Extends `RefCounted` (includes `CRpgSkill` `0x007ED0F2` base fields inline).
Evidence: `0x007EDF15` (ctor), `0x007EE35F` (copy ctor), `0x007ED9B1` (dtor), `0x007ED04B` (`Prepare`), `0x009C2B1A` (`Serialize`), `0x007ECD9A` (`GetSkillTableParam`), `0x00C6C088` (vtable).

| Offset | Original Field | Type | Default (`0x007EDF15`) | Godot Property | Evidence |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `this+0x00..0x1B` | `CRpgSkill` | base (`28B`) | `12, -1` | `skill_type: int = 12`, `skill_slot: int = -1` | `0x007EDF28` |
| `this+0x1C..0x2B` | `m_cooldown16` | struct (`16B`) | `sub_5A3C3A` | `cooldown_state: int = 0` | `0x007EDF3B` |
| `this+0x2C, +0x30` (`+11, +12`) | `m_originX, Y` | `int32, int32` | `0, 0` | `origin_x: int = 0`, `origin_y: int = 0` | `0x007ED06E..73` |
| `this+0x34, +0x38` (`+13, +14`) | `m_rectParamX, Y` | `int32, int32` | `0, 0` | `rect_param_x: int = 0`, `rect_param_y: int = 0` | `0x007ED08E..94` |
| `this+0x3C` (`+15`) | `m_casterId` | `int32` | `0` | `caster_id: int = 0` | `0x007ED05E`, `0x009C2B29` |
| `this+0x40` (`+16`) | `m_flag16` | `int32` (`u8`) | `-1` | `rect_flag: int = -1` | `0x007EDF50`, `0x009C2B61` |

## Formulas and constants (with addresses)
1. **Packet Serialization Order (`0x009C2B1A`):**
   `write_u32(caster_id)`, `write_u32(origin_x)`, `write_u32(origin_y)`, `write_u32(rect_param_x)`, `write_u32(rect_param_y)`, `write_u8(rect_flag & 0xFF)`.
2. **SkillTable Query (`0x007ECD9A`):**
   `sub_9C4399(skill_table, skill_type=12, param_col=2, level)`.

## Flow / state machine
- `prepare(caster_id, origin_x, origin_y, rect_x, rect_y)` -> `serialize()` emits `[caster_id, origin_x, origin_y, rect_x, rect_y, u8(rect_flag)]`.

## Enum mappings
- `RPG/SkillTable` `Type = 12` (`0x007EDF28`, matches `validate_data.py` SkillTable types `[0..9, 12]`).
- **R2 `view/` evaluation:** `No` `view/` adapter needed.

## Test vectors (source: code-evidence)
1. **Defaults & Serialize (`0x007EDF15`, `0x009C2B1A`):**
   - `var s := RPGSkillRectNuclearBombBoss.new()` -> `s.skill_type == 12`, `s.rect_flag == -1`.
   - `s.prepare(5, 2, 3, 6, 7)` -> `s.serialize() == [5, 2, 3, 6, 7, 255]`.

## Functions covered (address list)
- `0x007EDF15` `CRPGSkillRectNuclearBombBoss::CRPGSkillRectNuclearBombBoss`, `0x007EE35F` copy ctor, `0x007ED9B1` dtor, `0x007EDF63` deleting dtor
- `0x007EE61F` `Clone` (`+0x04`), `0x007ED04B` `Prepare` (`+0x08`), `0x007ECD8E` -> `0x009C2B1A` `Serialize` (`+0x0C`), `0x007ECD9A` `GetSkillTableParam` (`+0x10`)

## UNKNOWN
1. **UNKNOWN:** Exact `agent.vtable+40` / `+72` rect-bounds computation inside `0x007ED07F..9C` (owned by Boss AI caster class in M7/M9).
