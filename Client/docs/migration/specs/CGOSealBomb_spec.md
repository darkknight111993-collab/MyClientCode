# `CGOSealBomb`

## Behavior summary
`CGOSealBomb` (`sizeof >= 208` bytes, primary vtable `0x00C5E0EC`, `IEffectRegister` sub-vtable `0x00C5E0E4`, ctor `0x00769AE4`, dtor `0x00769A44`, deleting dtor `0x00769B56`, RTTI `0x00E415C8`) is an **aerial falling monster bomb** spawned by the Seal boss (`sub_888B94`), NOT a subclass of `CGOBomb`.
- **Inheritance (`0x00769AE4` -> `0x00888676`):** Inherits **`CSyncGameObject`** (`sub_888676(this, 9)`, which calls `CGameObject::CGameObject()` at `0x00888687`, sets `sync_type = 9` at `+152`, and sets vtable `0x00C771AC`). Does NOT inherit `CGOBomb` or `CSensorTrigger`.
- **Spawn & Free-Fall (`0x00769B75`, `0x00769BE0`):**
  - `Spawn(packet)` (`0x00769B75`) reads target pixel `(target_x, target_y)` (`a2[0]`, `a2[1]` int16), `power` (`a2+20`), and `owner_id` (`a2+4`), sets `fall_speed = 0`, spawns `"Shadow/Shadow"` (`0x00769BC2`), places the bomb `200` pixels above target `(target_x, target_y - 200)`, sets `is_valid = true`, and binds template `"Game/MonSealBomb"` in state `0` (`0x00769B3C..45`).
  - Each tick (`0x00769BE0`): in state `0` (falling), increments `fall_speed += 1` and adds `fall_speed` to `pos_y` until `pos_y >= target_y`; on impact, switches to state `1` (`set_state_and_reset(1)`), snaps to `(target_x, target_y)`, and if authoritative (`!is_remote_mirror`), triggers explosion at `(col = (target_x + 20) / 40, row = (target_y - 20) / 40)` via `sub_7033A3`.
  - In state `1` (impact/explode anim), when `step_anim() == 2` (loop finished) and `!has_pending_sync`, sends sync removal (`0x0088695D`) and calls `set_valid(false)`.

## Class / state (`CGOSealBomb` -> `GOSealBomb` in `Client/sim/bomb/go_seal_bomb.gd`)

Extends `GameObject` (`Client/sim/game_object.gd`) and includes the `CSyncGameObject` (`0x00888676`) sync header fields (`CSyncGameObject` is a `"Decompile Scan"` helper base, not a separate ported class).
Evidence: `0x00769AE4` (ctor), `0x00769A44` (dtor), `0x00888676` (`CSyncGameObject`), `0x00769B75` (`InitFromPacket`), `0x00769BE0` (`Tick`), `0x00769A7B` (`Render`), `0x00C5E0EC` (vtable).

| Offset | Original Field | Type | Default (`0x00769AE4`) | Godot Property | Evidence |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `this+0x00..0x8F` | `CGameObject` | base (`144B`) | `sub_58D298(this)` | *(inherited)* | `0x00888687` |
| `this+0x98` (`+38`) | `m_nSyncType` | `int32` | `9` | `sync_type: int = 9` | `0x00888694` |
| `this+0x9C..0xAC` | `m_syncId/Flags` | `int16/int32` | `0, -1, -1, -1, 0` | `sync_id: int = -1`, `sync_flags: int = 0` | `0x0088869C..CF` |
| `this+0xB8` (`+46`) | `m_nTargetX` | `int32` | `-1` | `target_x: int = -1` | `0x00769B0D`, `0x00769B93` |
| `this+0xBC` (`+47`) | `m_nTargetY` | `int32` | `-1` | `target_y: int = -1` | `0x00769B14`, `0x00769B86` |
| `this+0xC0` (`+48`) | `m_nFallSpeed` | `int32` | `0` | `fall_speed: int = 0` | `0x00769B1B`, `0x00769C6F` |
| `this+0xC4` (`+49`) | `m_pShadowTexture` | `CUITexture*` | `0` (`"Shadow/Shadow"`) | `shadow_template: String = "Shadow/Shadow"` | `0x00769B22`, `0x00769BC2` |
| `this+0xC8` (`+50`) | `m_nPower` | `int32` | `1` (init `a2+20` at spawn) | `power: int = 1` | `0x00769B32`, `0x00769BCB` |
| `this+0xCC` (`+51`) | `m_nOwnerId` | `int32` | `0` (init `a2+4` at spawn) | `owner_id: int = 0` | `0x00769BD1..D5` |

## Formulas and constants (with addresses)
1. **Spawn Altitude & Template (`0x00769AE4`, `0x00769B75`):**
   - Template: `"Game/MonSealBomb"` (`0x00C5E198`), initial state `0` (`0x00769B45`), shadow `"Shadow/Shadow"` (`0x00769BC2`).
   - Initial position: `(target_x, target_y - 200)` (`0x00769BA3`).
2. **Gravity Free-Fall & Impact Grid Conversion (`0x00769BE0`):**
   ```c
   if (state == 0) {
     if (pos_y >= target_y) {             // 0x769c6d
       set_state_and_reset(1);            // 0x769c94
       set_pos(target_x, target_y);       // 0x769ca7
       if (!is_remote_mirror()) {         // 0x769cac
         int col = (target_x + 20) / 40;  // 0x769ce7
         int row = (target_y - 20) / 40;  // 0x769cdc
         trigger_explosion(sync_id, col, row, power, owner_id); // 0x769cf1
       }
     } else {
       fall_speed += 1;                   // 0x769c6f
       set_pos(target_x, pos_y + fall_speed); // 0x769c8b
     }
   } else if (state == 1 && step_anim == 2 && !has_pending_sync()) {
     if (!is_remote_mirror()) send_sync_remove(sync_id, 1); // 0x769c4a
     set_valid(false);                    // 0x769c55
   }
   ```

## Flow / state machine
- **State `0` (Falling):** Starts at `target_y - 200`, `fall_speed = 0`. Each tick `fall_speed += 1; pos_y += fall_speed` (reaches `>= 200` fall distance on tick `20`: `20*21/2 = 210`). Also renders `"Shadow/Shadow"` at `(pos_x, target_y)` (`0x00769A7B`).
- **State `1` (Impact/Explosion):** Plays `"Game/MonSealBomb"` state `1` until `step_anim() == 2`, then deactivates (`set_valid(false)`).

## Enum mappings
- None (`sync_type = 9` is an internal `CSyncGameObject` packet type ID).
- **R2 `view/` evaluation:** `No` dedicated `view/` adapter required in M4 (`CGameObjectView` renders `"Game/MonSealBomb"`; shadow rendering at `target_y` is noted for stage/effect view wiring when Seal boss mode is assembled in M9/M15).

## Test vectors (source: code-evidence)
1. **Default Constructor (`0x00769AE4`):**
   - `GOSealBomb.new()` -> `template_name == "Game/MonSealBomb"`, `state == 0`, `sync_type == 9`, `target_x == -1`, `target_y == -1`, `fall_speed == 0`, `power == 1`.
2. **Free-Fall Kinematics & Impact Tile (`0x00769B75`, `0x00769BE0`):**
   - `spawn(160, 239, 3, 7)` -> `pos_x == 160, pos_y == 39, is_valid == true, power == 3, owner_id == 7`.
   - After 20 ticks (`sum(1..20) = 210 >= 200`): `pos_y == 249 >= 239`; tick 21 switches `state == 1`, snaps `pos_y == 239`, computes `col = (160 + 20) / 40 = 4`, `row = (239 - 20) / 40 = 5`.

## Functions covered (address list)
- `0x00769AE4` `CGOSealBomb::CGOSealBomb` (ctor), `0x00769A44` `~CGOSealBomb` (dtor), `0x00769B56` deleting dtor
- `0x00769B75` `SpawnFromPacket` (`vftable+0x84`)
- `0x00769BE0` `Tick` (`vftable+0x54`)
- `0x00769A7B` `Render` (`vftable+0x1C`)
- `0x00888676` `CSyncGameObject::CSyncGameObject`, `0x0088891E`, `0x0088876A` (`CSyncGameObject` base methods)
- `0x00C5E0EC`, `0x00C5E0E4` (vtables, RTTI `0x00E415C8`)

## UNKNOWN
1. **UNKNOWN:** Exact network packet serialization format inside `sub_888B94` / `sub_88695D` (`CSyncGameObject` sync manager, ported in M12 `CNetSyncMan`) and exact explosion action inside `sub_7033A3` (stage explosion dispatcher, ported in M13/M15).
