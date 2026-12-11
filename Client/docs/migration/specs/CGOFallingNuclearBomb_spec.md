# `CGOFallingNuclearBomb`

## Behavior summary
`CGOFallingNuclearBomb` (`sizeof = 184` bytes / `0xB8` at `0x007C3180`, primary vtable `0x00C64734`, `IEffectRegister` sub-vtable `0x00C64728`, ctor `0x007B3DD6`, dtor `0x007B3D96`, deleting dtor `0x007B3E67`, RTTI `0x00E42A40` -> `CGameObject`) is the RPG falling nuclear bomb projectile spawned by `CRPGSkillFallingNuclearBomb` (`0x007C3150`).
- **Spawn (`0x007B3DD6` + `0x007B3E86`):** Binds `"Game/MonSealBomb"` (`off_E42A38` -> `0x00C5E198`) in state `0`, shadow `"Shadow/Shadow"` (`off_E42A3C` -> `0x00C16888`), stores target `(col, row, power)`, sets target pixel `(40 * col, 40 * row + 25)`, starts `5` tiles above at `(40 * col, 40 * (row - 5))`, and sets `is_valid = true`.
- **Tick (`0x007B3EF5` at `vtable+0x54`):**
  - In state `0` (falling): if `pos_y < target_y`, increments `fall_speed += 1` (`++this[41]`) and advances `pos_y += fall_speed`. Once `pos_y >= target_y`: switches to state `1` (`set_state_and_reset(1)`), snaps to `(target_x, target_y)`, and if `owner_id` belongs to local player (`sub_8EA857(dword_E60884, owner_id, 0)`), sends RPG skill impact packet `188` (`0xBC`) sub-type `3` (`CRPGSkillFallingNuclearBomb`).
  - In state `1` (impact anim): when `step_anim() == 2` (`ANIM_END`), calls `set_valid(false)`.
- **Render (`0x007B4055` at `vtable+0x1C`):** Pushes stage camera offset (`sub_6E3D50`), draws `"Shadow/Shadow"` at `(pos_x, target_y)` while `state == 0`, then calls `CGameObject::Draw` (`0x0058DA94`).

## Class / state (`CGOFallingNuclearBomb` -> `GOFallingNuclearBomb` in `Client/sim/bomb/go_falling_nuclear_bomb.gd`)

Extends `GameObject` (`Client/sim/game_object.gd`).
Evidence: `0x007B3DD6` (ctor), `0x007B3D96` (dtor), `0x007B3E67` (deleting dtor), `0x007B3E86` (`InitTarget`), `0x007B3EF5` (`Tick`), `0x007B4055` (`Render`), `0x007C3150` (caller `0xB8` bytes), `0x00C64734` (vtable).

| Offset | Original Field | Type | Default (`0x007B3DD6`) | Godot Property | Evidence |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `this+0x00..0x8F` | `CGameObject` | base (`144B`) | `sub_58D298(this)` | *(inherited)* | `0x007B3DE7` |
| `this+0x90..0x98` (`+36..+38`) | `m_nCol, Row, Power` | `int32` x3 | `0, 0, 0` | `target_col: int = 0`, `target_row: int = 0`, `power: int = 0` | `0x007B3E93..A4` |
| `this+0x9C, +0xA0` (`+39, +40`) | `m_nTargetX, Y` | `int32, int32` | `-1, -1` | `target_x: int = -1`, `target_y: int = -1` | `0x007B3E13..1A`, `0x007B3EBA..C0` |
| `this+0xA4` (`+41`) | `m_nFallSpeed` | `int32` | `0` | `fall_speed: int = 0` | `0x007B3E2C`, `0x007B3F57` |
| `this+0xA8` (`+42`) | `m_pShadowTex` | `CUITexture*` | `"Shadow/Shadow"` | `shadow_template: String = "Shadow/Shadow"` | `0x007B3E32`, `0x007B3EEA` |
| `this+0xAC` (`+43`) | `m_nOwnerId` | `int32` | `a2` | `owner_id: int = 0` | `0x007B3E21`, `0x007B3FA2` |
| `this+0xB0` (`+44`) | `m_nSkillLevel` | `int32` | `a3` | `skill_level: int = 0` | `0x007B3E38`, `0x007B401C` |
| `this+0xB4` (`+45`) | `m_nAux45` | `int32` | `0` | `aux_45: int = 0` | `0x007B3E3E` |

## Formulas and constants (with addresses)
1. **Spawn Position & Target Anchor (`0x007B3E86`):**
   - `target_x = 40 * col`, `target_y = 40 * row + 25` (`0x007B3EBA..C0`).
   - Initial position: `(40 * col, 40 * (row - 5))` (`0x007B3EC9`, `225` px above `target_y`).
   - Template: `"Game/MonSealBomb"` (`0x00E42A38 -> 0x00C5E198`), Shadow: `"Shadow/Shadow"` (`0x00E42A3C -> 0x00C16888`).
2. **Gravity Free-Fall (`0x007B3EF5`):**
   - Each tick in `state == 0`: if `pos_y < target_y`, `fall_speed += 1; pos_y += fall_speed` (reaches `>= 225` drop on tick `21`: `21*22/2 = 231`).
   - On impact (`pos_y >= target_y`): `set_state_and_reset(1)`, `set_pos(target_x, target_y)`, and emit RPG skill impact intent `(packet_188, skill_type=3, owner_id, skill_level, col, row, power)`.

## Flow / state machine
- **State `0` (Falling):** falls `1 px/tick^2` from `40*(row-5)` to `40*row+25` -> emits skill impact & switches to `state = 1`.
- **State `1` (Impact):** plays impact anim until `step_anim() == 2`, then `set_valid(false)`.

## Enum mappings
- `RPG/SkillTable` skill type `3` (`ERPGSkillType` / `SkillTable` `Type=3`, sent at `0x007B3FFC`).
- **R2 `view/` evaluation:** `No` dedicated M5 `view/` file required (uses `GameObjectView` for `"Game/MonSealBomb"`; shadow + camera offset noted for RPG stage view wiring).

## Test vectors (source: code-evidence)
1. **Target & Start Position (`0x007B3E86`):**
   - `init_target(3, 6, 4)` -> `target_x == 120`, `target_y == 265`, `pos_x == 120`, `pos_y == 40`, `is_valid == true`.
2. **Free-Fall Impact (`0x007B3EF5`):**
   - After 21 ticks (`sum(1..21) = 231 >= 225`), tick 22 detects `pos_y >= 265`, sets `state == 1`, snaps `pos_y == 265`, and queues impact event `(skill_type=3, col=3, row=6, power=4)`.

## Functions covered (address list)
- `0x007B3DD6` `CGOFallingNuclearBomb::CGOFallingNuclearBomb` (ctor), `0x007B3D96` (dtor), `0x007B3E67` deleting dtor
- `0x007B3E86` `InitTarget`
- `0x007B3EF5` `Tick` (`vftable+0x54`)
- `0x007B4055` `Render` (`vftable+0x1C`)
- `0x007C3150` (caller allocating `0xB8` bytes)
- `0x00C64734`, `0x00C64728` (vtables)

## UNKNOWN
1. **UNKNOWN:** Exact network packet serialization helper `sub_9C27E9` (`CRPGSkillFallingNuclearBomb::Serialize` target) — ported with `CRPGSkillFallingNuclearBomb` / M11 `CRPGMapClientMan`.
