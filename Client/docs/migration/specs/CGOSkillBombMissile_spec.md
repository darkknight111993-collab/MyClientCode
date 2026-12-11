# `CGOSkillBombMissile`

## Behavior summary
`CGOSkillBombMissile` (`sizeof = 364` bytes / `0x16C` at `0x006EBB91`, primary vtable `0x00C647EC`, `IEffectRegister` sub-vtable `0x00C647E4`, collider sub-vtable `0x00C647D0`, ctor `0x007B46A2`, dtor `0x007B4279`, deleting dtor `0x007B4809` / `0x007B5ABE`, RTTI `0x00E42B10` -> `CGameObject`) is the RPG player/boss Bomb Missile skill projectile spawned via `0x006EBB78` (`CRPGSkillBombMissile`).
- **Multiple Inheritance (`0x007B46A2`):** Inherits **`CGameObject`** (`sub_58D298(this)`) and embeds a collision/sensor component (`sub_95191B(this + 36, this, map)` at `this+144` / `+0x90`, `sizeof = 40` bytes).
- **Initialization (`0x007B46A2` + `0x007B4A08`):**
  - Stores `owner_slot` (`this+49`), `skill_level` (`this+52`), `target_x, target_y` (`this+81, 82`), `dir` (`this+68`, clamped `>= 4 -> 3`), `speed = 7` (`this+59`), `power` (`this+65`), and `duration_ms = 1000` (`0x007B4837`).
  - Binds `"Game/RPGBombMissile"` (`0x007B4AA7`), sets initial position `(40 * col, 40 * row + 39)` and state `dir`, and sets `is_valid = true`.
- **Target Tracking & Explosion (`0x007B56C3`, `0x007B505C`, `0x007B4AF6`, `0x007B489B`):**
  - `sub_7B505C`: moves `(pos_x, pos_y)` toward `(target_x, target_y)` with step budget `5 * speed / 4` split proportionally across `|dx|` and `|dy|` (clamped `>= 1` per axis).
  - `sub_7B56C3` (`vtable+0x54` Tick): checks expiration against `server_ms` (`this+120` vs `this+124`); on hit/expiry switches to explosion state `dir + 14` (`0x007B572C`) and calls `sub_7B4AF6` to emit packet `188` (`0xBC`) sub-type `5` (`CRPGSkillBombMissile`) using `sub_9C28F8`.
  - `sub_7B489B`: transitions directional flight states (`0..3` -> `dir + 5` on anim loop `2`, `14..17` active blast, `18..21` fade -> `21` -> `SetValid(0)`).
  - `Render` (`0x007B49EA` at `vtable+0x1C`): checks tile visibility (`sub_7B496A`, center offset `(+8, -10)` via `0x007B4215` / `0x007B421E`) before calling `CGameObject::Draw` (`0x0058DA94`).

## Class / state (`CGOSkillBombMissile` -> `GOSkillBombMissile` in `Client/sim/bomb/go_skill_bomb_missile.gd`)

Extends `GameObject` (`Client/sim/game_object.gd`).
Evidence: `0x007B46A2` (ctor), `0x007B4279` (dtor), `0x007B4A08` (`Spawn`), `0x007B56C3` (`Tick`), `0x007B505C` (`StepTowardTarget`), `0x007B4AF6` (`EmitSkillImpact`), `0x007B489B` (`AdvanceMissileState`), `0x007B49EA` (`Render`), `0x006EBB78` (caller `0x16C`), `0x00C647EC` (vtable).

| Offset | Original Field | Type | Default (`0x007B46A2`) | Godot Property | Evidence |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `this+0x00..0x8F` | `CGameObject` | base (`144B`) | `sub_58D298(this)` | *(inherited)* | `0x007B46B3` |
| `this+0x90..0xB7` (`+36..+45`) | `CCollider40` | embedded (`40B`) | `sub_95191B(this+36, this, map)` | `map_ref: RefCounted = null` | `0x007B46D7`, `0x007B4972` |
| `this+0xB8..0xD0` (`+46, +49, +52`) | `m_nMissileId, m_nOwnerSlot, m_nSkillLevel` | `SecureInt, SecureInt, int32` | `-1, a2, a3` | `missile_id: int = -1`, `owner_slot: int = 0`, `skill_level: int = 0` | `0x007B46FF..27` |
| `this+0xD4..0x10C` (`+53..+67`) | `m_bIsLocalOwner, m_nSpeed, m_nPower` | `SecureInt` | `1, ..., 7, ..., 0` | `is_local_owner: bool = true`, `speed: int = 7`, `power: int = 0` | `0x007B472D..6D`, `0x007B4A49..7D` |
| `this+0x110` (`+68`) | `m_nDir` | `int32` | `3` (clamped `< 4`) | `dir: int = 3` | `0x007B477D`, `0x007B4A87..96` |
| `this+0x114..0x138` (`+69..+78`) | `m_bDetonated, m_dwStartMs, m_dwDurationMs, m_bExpired` | `obf/SecureInt` | `0, 0, 1000, 0` | `detonated: bool = false`, `start_ms: int = 0`, `duration_ms: int = 1000`, `expired: bool = false` | `0x007B4787..B7`, `0x007B56EE..575C` |
| `this+0x144, +0x148` (`+81, +82`) | `m_nTargetPxX, Y` | `int32, int32` | `0, 0` | `target_px_x: int = 0`, `target_px_y: int = 0` | `0x007B47C0..C6`, `0x007B4A57..6A` |
| `this+0x14C..0x16B` (`+83..+90`) | `m_nSubState83, m_nAux86..90` | `SecureInt, int32` | `0, -1, 0, 0, 0, 1` | `sub_state_83: int = 0` | `0x007B47D3..F5` |

## Formulas and constants (with addresses)
1. **Template & Clamped Direction (`0x007B4A08`):**
   - Template: `"Game/RPGBombMissile"` (`0x00C647B8`).
   - `dir = min(a6, 3)` (`0x007B4A90..96`), default `speed = 7` (`0x007B4A7D`), `duration_ms = 1000` (`0x006EBC01`).
2. **Proportional Target Pursuit (`0x007B505C`):**
   ```c
   dx = abs(pos_x - target_px_x); dy = abs(pos_y - target_px_y);
   if (dx == 0 && dy == 0) { has_target = 0; return 0; }
   budget = 5 * step_dist / 4; // 0x7b50cc
   step_x = max(1, dx * budget / (dx + dy) + 1); // 0x7b50d8..e2
   step_y = max(1, dy * budget / (dx + dy) + 1); // 0x7b50ec..f6
   // advance pos_x toward target_px_x by min(step_x, dx), pos_y by min(step_y, dy)
   ```
3. **Center Cell Lookup (`0x007B4215`, `0x007B421E`, `0x007B45F9`):**
   - `col = (pos_x + 8) / 40`, `row = (pos_y - 10) / 40`.
4. **State Machine (`0x007B4134`, `0x007B489B`):**
   - `state in 0..3`: flight; on `step_anim == 2`, transitions to `dir + 5`.
   - `state in 5..8` or `9..12` or `14..17`: active; on expire (`0x007B572C`), transitions to `dir + 14`.
   - `state in 18..21`: fade; on `step_anim == 2`, transitions to `21`; `state == 4` deactivates (`set_valid(false)`).

## Flow / state machine
- **Spawn (`0x007B4A08`):** bind `"Game/RPGBombMissile"` -> set `(40*col, 40*row+39)` & `state = dir` -> track target until hit/timeout (`duration_ms = 1000`) -> switch to `dir + 14` & emit RPG skill `5` impact -> deactivate.

## Enum mappings
- `RPG/SkillTable` skill type `5` (`CRPGSkillBombMissile`, sent at `0x007B4BBD`).
- **R2 `view/` evaluation:** `No` dedicated `view/` file required in M5 (`0x007B49EA` gates `CGameObject::Draw` on tile visibility; `GameObjectView` renders `"Game/RPGBombMissile"`).

## Test vectors (source: code-evidence)
1. **Center Tile Formula (`0x007B45F9`):**
   - `pos_x = 80, pos_y = 119` -> `col = (80 + 8) / 40 = 2`, `row = (119 - 10) / 40 = 2`.
2. **Pursuit Step Math (`0x007B505C`):**
   - `pos = (0, 0)`, `target = (100, 0)`, `step_dist = 8` -> `budget = 10`, `dx = 100, dy = 0`, `step_x = 11` (`min(11, 100) = 11`), `pos_x` advances by `11`.

## Functions covered (address list)
- `0x007B46A2` `CGOSkillBombMissile::CGOSkillBombMissile` (ctor), `0x007B4279` (dtor), `0x007B4809` / `0x007B5ABE` deleting dtors
- `0x007B4A08` `Spawn`, `0x007B56C3` `Tick` (`vftable+0x54`), `0x007B49EA` `Render` (`vftable+0x1C`)
- `0x007B505C` `StepTowardTarget`, `0x007B4AF6` `EmitSkillImpact`, `0x007B489B` `AdvanceMissileState`
- `0x007B4134` `StateToDir`, `0x007B45F9` `GetCenterTile`, `0x007B462A` `GetCenterPos` (`vftable+0x68`), `0x007B496A` `CanDraw`
- `0x006EBB78` (caller allocating `0x16C` bytes)

## UNKNOWN
1. **UNKNOWN:** Exact sub-helpers `sub_7B546F`, `sub_7B5685`, `sub_7B4EAA`, `sub_7B4511`, `sub_7B40F8` inside `0x007B56C3` (collision & tile-hit predicates in `CGOSkillBombMissile`).
