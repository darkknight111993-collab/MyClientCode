# `CGONpcBombMissile`

## Behavior summary
`CGONpcBombMissile` (`primary vtable 0x00C5BE1C`, `IEffectRegister` `0x00C5BE10`, `0x00C5BDAC`, `0x00C5BD98`, ctor `0x0076056E`, dtor `0x0075FFDD`, deleting dtor `0x00760460`, RTTI `0x00E410EC` -> `CGONpcBasicMon` -> `CGONpc` -> `CGameObject`) is a homing/moving NPC bomb missile spawned by monsters (`sub_888B94`) that collaborates with `CBombMissileCollider` (`0x0073F4F3`, M4a).
- **Inheritance (`0x0076056E` -> `0x0075F186`):** Inherits **`CGONpcBasicMon`** (`sub_75F186` ctor, `sub_75ED92` dtor; `"Decompile Scan"` / M9 NPC base extending `CGameObject`), which embeds a collider slot at `this+46` (`+184`) and AI/collision state at `this+159` (`+636`).
- **Lifetime & Arming (`0x0076056E`, `0x007604DE`):**
  - Ctor sets `expire_ms = server_time_ms + 200` (`this[350]`, `0x007605CB`), `warn_window_ms = 66` (`this[353]`), `warn_triggered = 0` (`this[351]`), `has_detonated = 0` (`this[352]`), and resets `this+150` (`0x007605DB`).
  - `Tick` (`0x007604DE`, `vtable+0x54`):
    - When `expire_ms - now_ms < 66` and `!warn_triggered`: transitions state to `cur_dir + 11` (`0x00760519`) and sets `warn_triggered = 1`.
    - When `state != 1 && now_ms > expire_ms && !sub_7E0A68` and `CanDetonate()` (`0x0076001C`): calls `OnImpact()` (`0x0075C793`) and clears collider (`sub_7E0A6C`).
    - Delegates movement/animation to `CGONpcBasicMon::Tick` (`0x0075E5E5`).
- **Collision / Detonation Latch (`0x0076001C`, `0x0075C793` — called by `CBombMissileCollider` `0x0073F521`):**
  - `CanDetonate()` (`0x0076001C`): atomic one-shot latch (`if (!has_detonated) { has_detonated = 1; return 1; } return 0;`).
  - `OnImpact()` (`0x0075C793`): encodes `sub_980DE6(11, -1, 0)` and invokes `vtable+340` (`TriggerMissileExplosion(1, -1, ...)`).

## Class / state (`CGONpcBombMissile` -> `GONpcBombMissile` in `Client/sim/bomb/go_npc_bomb_missile.gd`)

Extends `GameObject` (`Client/sim/game_object.gd`) with `CGONpcBasicMon` movement/collider hooks inline and binds `BombMissileCollider` (`Client/sim/bomb/bomb_missile_collider.gd`).
Evidence: `0x0076056E` (ctor), `0x0075FFDD` (dtor), `0x00760460` (deleting dtor), `0x0076001C` (`CanDetonate`), `0x0075C793` (`OnImpact`), `0x007604DE` (`Tick`), `0x0075D0AF` (`Render`), `0x0075C6EF` (`IsActiveState`), `0x00C5BE1C` (vtable).

| Offset | Original Field | Type | Default (`0x0076056E`) | Godot Property | Evidence |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `this+0x00..0x257` | `CGONpcBasicMon` (`CGameObject` + collider) | base | `sub_75F186(this, a2)` | *(inherited `GameObject` + `collider`)* | `0x00760582` |
| `this+0x258` (`+150`) | `m_nMissileFlag150` | `SecureInt` | `0` | `missile_flag_150: int = 0` | `0x007605DB` |
| `this+0x578` (`+350`) | `m_dwExpireMs` | `uint32` | `server_ms + 200` | `expire_ms: int = 200` | `0x007605CB` |
| `this+0x57C` (`+351`) | `m_bWarnTriggered` | `int32` (`bool`) | `0` | `warn_triggered: bool = false` | `0x0076058B`, `0x0076051C` |
| `this+0x580` (`+352`) | `m_bHasDetonated` | `int32` (`bool`) | `0` | `has_detonated: bool = false` | `0x007605E0`, `0x0076001E` |
| `this+0x584` (`+353`) | `m_nWarnWindowMs` | `int32` | `66` | `warn_window_ms: int = 66` | `0x007605D1`, `0x007604FE` |

## Formulas and constants (with addresses)
1. **Fuse & Warning Window (`0x0076056E`, `0x007604DE`):**
   - `expire_ms = now_ms + 200` (`0x007605CB`), `warn_window_ms = 66` (`0x007605D1`).
   - Warning trigger (`0x007604FE..1C`): if `int(expire_ms - now_ms) < 66` and `!warn_triggered`: `set_state_and_reset(vtable+160 + 11)`, `warn_triggered = true`.
   - Timeout detonation (`0x0076054B..5F`): if `state != 1 && now_ms > expire_ms && !sub_7E0A68` and `can_detonate()`: call `on_impact()`.
2. **One-Shot Detonation Latch (`0x0076001C`):**
   ```c
   if (!this[352]) { this[352] = 1; return 1; }
   return 0;
   ```
3. **Impact Call (`0x0075C793`):**
   - Calls `sub_980DE6(11, -1, 0)` and invokes `vtable+340` (`0x0075C7B7`).

## Flow / state machine
- **Init (`0x0076056E`):** arms `expire_ms = now_ms + 200`, `warn_window_ms = 66`, `has_detonated = false`.
- **Tick (`0x007604DE`):** checks `66 ms` pre-impact warning -> checks timeout or `BombMissileCollider` collision -> `can_detonate()` returns `true` once -> `on_impact()`.

## Enum mappings
- Bomb type `11` passed to `sub_980DE6(11, -1, 0)` (`0x0075C79F`).
- **R2 `view/` evaluation:** `No` `view/` adapter required in M5 (`0x0075D0AF` renders via `CGONpc` base `sub_5B8C2E` / alpha flash `sub_58DBCF`, handled by NPC/effect views).

## Test vectors (source: code-evidence)
1. **One-Shot Detonation Latch (`0x0076001C`):**
   - `var m := GONpcBombMissile.new(0)` -> `m.can_detonate() == true` on 1st call (`has_detonated == true`), `false` on 2nd call.
2. **Warning Window & Timeout (`0x0076056E`, `0x007604DE`):**
   - Spawned at `now_ms = 1000` -> `expire_ms == 1200`.
   - At `now_ms = 1140` (`1200 - 1140 = 60 < 66`): `warn_triggered == true`.
   - At `now_ms = 1201`: `tick(1201)` calls `on_impact()` once and sets `has_detonated == true`.

## Functions covered (address list)
- `0x0076056E` `CGONpcBombMissile::CGONpcBombMissile` (ctor), `0x0075FFDD` (dtor), `0x00760460` deleting dtor
- `0x0076001C` `CanDetonate` (latch called by `CBombMissileCollider::OnCollide` `0x0073F533`)
- `0x0075C793` `OnImpact` (called by `CBombMissileCollider::OnCollide` `0x0073F53F` and `0x00760554`)
- `0x007604DE` `Tick` (`vftable+0x54`)
- `0x0075D0AF` `Render` (`vftable+0x1C`), `0x0075C6EF` `IsActiveState` (`vftable+0x9C`)
- `0x00C5BE1C`, `0x00C5BE10`, `0x00C5BDAC`, `0x00C5BD98` (vtables)

## UNKNOWN
1. **UNKNOWN:** Exact `CGONpcBasicMon` base movement/AI inside `sub_75F186` / `sub_75E5E5` and `vtable+340` (`TriggerMissileExplosion`) effect/map spawn logic (owned by M9 `CGONpc*` / M13 `CMapActionMissileAttack`).
