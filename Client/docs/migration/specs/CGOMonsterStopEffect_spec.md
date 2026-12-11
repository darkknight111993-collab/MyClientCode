# `CGOMonsterStopEffect`

## Behavior summary
`CGOMonsterStopEffect` (`sizeof = 148` bytes / `0x94` allocated at `0x007B002C` and `0x0089B5C6`, primary vtable `0x00C3151C`, secondary vtable `0x00C31510`, RTTI `.?AVCGOMonsterStopEffect@@` at `0x00CB87C8` -> **`CGameObject`**, NOT `CGOMonster`) is the transient `"Item/MonsterStopEffect"` freeze-clock/stop effect spawned over a target monster/NPC (`this[36]`) when the monster-stop item triggers (`sub_7B0013` / `sub_89B587`, playing SFX `196`).
During `Init` (`0x00580CB5`), it binds `"Item/MonsterStopEffect"`, verifies template & owner validity, positions itself at `(owner.pos_x + 20, owner.pos_y + 40)`, calls `SetStateAndReset(0)` (`0x00580D0B`), and marks `valid = true`.
During `StepAnim` (`0x00580D28`), it tracks `owner.pos` `(owner.pos_x, owner.pos_y)` each tick and deactivates itself (`valid = false`) when `CGameObject::StepAnim` returns `2` (`ANIM_END`).
During `Draw` (`0x00587EBC`), it pushes camera offset `(v7[0], v7[1])` and calls `CGameObject::Draw`.

## Class / state (`CGOMonsterStopEffect` -> `GOMonsterStopEffect` in `Client/sim/entity/go_monster_stop_effect.gd`)

Extends `GOMonster` (`Client/sim/entity/go_monster.gd` per `SPEC.md` §5 M2 dependency order; in binary RTTI `0x00CB87C8`, `CGOMonsterStopEffect` extends `CGameObject` directly).
Evidence: Constructor `0x00580C4C`, Destructor `0x00580C8A`, `Init` `0x00580CB5`, `Draw` `0x00587EBC`, `StepAnim` `0x00580D28`, vtable `0x00C3151C`.

| Offset | Original Field | Type | Default (`0x00580C4C`) | Godot Property | Evidence |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `this+0x90` (`[36]`) | `m_pTargetObject` | `CGameObject*` | `a2` | `target_object: GameObject` | `0x00580C76`, `0x00580D41` |

## Formulas and constants (with addresses)
1. **Init (`0x00580CB5(this, a2, a3)`):**
   - Binds template `"Item/MonsterStopEffect"` (`0x00C315A0` at `0x00580CC1`).
   - If `!sub_58D76E(this)` or `target_object == null`: sets `valid = false` and returns (`0x00580CD5`, `0x00580D20`).
   - Positions at `(target.pos_x + 20, target.pos_y + 40)` (`0x00580CF1..0x00580D02`).
   - Calls `SetStateAndReset(0)` (`vtable+92` = `0x0058D3E9` at `0x00580D0B`, setting `state = 0`, `anim_frame = 0`, `anim_counter = 0`) and `SetValid(1)` (`0x00580D24`).
2. **StepAnim (`0x00580D28` — vtable `+0x54`):**
   ```c
   v2 = CGameObject::StepAnim(this);        // 0x580d31
   if (v2 == 2) SetValid(this, 0);          // 0x580d36..e
   if (this[36] && IsValid(this[36]))       // 0x580d41..b
     SetPos(this, target.x, target.y);      // 0x580d66..73
   return v2;
   ```
3. **Draw (`0x00587EBC` — vtable `+0x1C`):**
   - Pushes stage camera offset `sub_6E3D50(stage)` (`0x00587EE5`) and calls `CGameObject::Draw` (`0x00587EFA`).

## Flow / state machine
- **Init (`0x00580CB5`):** `(target.x + 20, target.y + 40)`, `SetStateAndReset(0)`, `valid = true`.
- **Step (`0x00580D28`):** Follows `(target.x, target.y)` if `target` is valid; ends (`valid = false`) on `ANIM_END (2)`.

## Enum mappings
- None.

## Test vectors (source: code-evidence)
1. **Init Placement (`0x00580CB5`):**
   - Target at `(100, 120)`: `init_stop_effect()` sets `pos_x == 120`, `pos_y == 160`, `state == 0`, `anim_frame == 0`, `anim_counter == 0`, `is_valid == true`.
   - `target == null`: `init_stop_effect()` sets `is_valid == false`.
2. **Step Tracking & End (`0x00580D28`):**
   - Target moves to `(160, 200)` while anim continues: `step_anim()` updates `pos_x == 160, pos_y == 200`.
   - When base `step_anim()` returns `2` (`ANIM_END`): `is_valid` becomes `false`.

## Functions covered (address list)
- `0x00580C4C` `CGOMonsterStopEffect::CGOMonsterStopEffect` (ctor)
- `0x00580C8A` `CGOMonsterStopEffect::~CGOMonsterStopEffect` (dtor)
- `0x00580CB5` `CGOMonsterStopEffect::Init`
- `0x00580D28` `CGOMonsterStopEffect::StepAnim` (`vftable+0x54`)
- `0x00587EBC` `CGOMonsterStopEffect::Draw` (`vftable+0x1C`)
- `0x00C3151C` `??_7CGOMonsterStopEffect@@6B@` (vtable)
- Callers: `0x007B0013` (`0x007B0046`), `0x0089B587` (`0x0089B5DA`)

## UNKNOWN
1. None — all constructor, destructor, init, step, draw, and caller behavior verified in `.i64`.
2. **R2 `view/` evaluation:** `No` dedicated `view/` adapter needed (`0x00587EBC` delegates directly to `CGameObject::Draw` with camera offset).
