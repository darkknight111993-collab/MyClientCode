# `CGOBomb`

## Behavior summary
`CGOBomb` (`sizeof = 552` bytes / `0x228`, primary vtable `0x00C33944`, `IEffectRegister` sub-vtable `0x00C3393C`, `CSensorTrigger` sub-vtable `0x00C3391C`, ctor `0x0058FFBE`, dtor `0x0058FBC6`, deleting dtor `0x00590208`, RTTI `0x00E2381C`) is the core water balloon entity.
- **Multiple Inheritance (`0x0058FFBE`):** Inherits `CGameObject` at `this+0` (`sub_58D298(this)`) and embeds `CSensorTrigger` (`trigger_type = 1`) at `this+144` / `+0x90` (`sub_89FBC3(this + 36, 1)`). *(Note: bundle note `+0x50` was inaccurate; `0x0058FFE1` and `0x0058FBFA` prove `+144` / `+0x90`, and `0x0059107C` subtracts `144`.)*
- **Spawn Initialization (`0x00592609`):** Populates owner, power, row/col, bomb type, deco ID, flags, fuse, and direction from the `CBombOwner` spawn descriptor (`0x00578A16`), snaps pixel position to `(40 * col, 40 * row + 39)`, sets valid, registers `CSensorTrigger` on `CMap` (`0x0072AFC1`) unless `owner_slot == -17`, and resolves template `"Bomb/RPGMonBomb01"`, `"Bomb/SprinklerBomb"`, `"Bomb/RemoteBomb"`, `"BombDeco/Bomb%03d"` (if `deco_id > 0` and `CheckBombDecoTable`), or fallback `"Bomb/BasicBomb"`.
- **Tick & Movement (`0x00591263`):** Advances sprite frame (`StepAnim`), runs 15-step parabolic throw arc (`this[62] != 0`) or kicked/thrown slide state machine (`slide_state` at `this+464`: `0=IDLE, 1=THROW_FAR_OR_PUNCH, 2=THROW_SHORT, 3=KICK_SLIDE, 4=LANDED/IDLE`).
- **Rendering & Shadow (`0x00591CE3`, `0x00591DB0`, `0x00591C41`):** Applies parabolic throw Y-lift during throw (`0x00591CE3`), stealth/owner-alpha `128` or `8` (`0x0058DC70` / `0x0058DADD`), visibility gating (`0x00591C41`), and tile-aware shadow suppression (`0x00591DB0`).

## Class / state (`CGOBomb` -> `GOBomb` in `Client/sim/bomb/go_bomb.gd`)

Extends `GameObject` (`Client/sim/game_object.gd`) and composes `var sensor_trigger: SensorTrigger` (`Client/sim/sensor_trigger.gd` with `trigger_type = 1`, forwarding `get_grid_row()`, `get_grid_col()`, `get_power()`, and `get_effective_trigger_type()`).
Evidence: `0x0058FFBE` (ctor), `0x0058FBC6` (dtor), `0x00592609` (`SpawnInit`), `0x00591263` (`Tick`), `0x00591CE3` (`Render`), `0x00591DB0` (`RenderShadow`), `0x00C33944` (vtable).

| Offset | Original Field | Type | Default (`0x0058FFBE`) | Godot Property | Evidence |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `this+0x00..0x8F` | `CGameObject` | base (`144B`) | `sub_58D298(this)` | *(inherited)* | `0x0058FFCF` |
| `this+0x90..0x9B` (`+36..+38`) | `CSensorTrigger` | mixin (`12B`) | `sub_89FBC3(this+36, 1)` | `sensor_trigger: SensorTrigger` | `0x0058FFE1`, `0x0059107C` |
| `this+0x9C` (`+39`) | `m_nAux39` | `obf_u8` (`12B`) | `-1` | `aux_39: int = -1` | `0x0059000B`, `0x0059028D` |
| `this+0xA8` (`+42`) | `m_nFuseState42` | `obf_u8` (`12B`) | `-1` (`255`) | `fuse_state_42: int = -1` | `0x0059001B`, `0x00592659` |
| `this+0xB4` (`+45`) | `m_nPower` | `SecureInt` | `0` | `power: int = 0` | `0x0059002B`, `0x00591092` |
| `this+0xC0` (`+48`) | `m_nSubPower48` | `SecureInt` | `0` | `sub_power_48: int = 0` | `0x0059003B`, `0x005926BD` |
| `this+0xCC` (`+51`) | `m_nKickFlag51` | `SecureInt` | `0` | `kick_flag: int = 0` | `0x0059004B`, `0x0059041A`, `0x005910CA` |
| `this+0xD8` (`+54`) | `m_nFlags` | `SecureInt` (`u8`) | `0` | `bomb_flags: int = 0` | `0x0059005B`, `0x005910FB` |
| `this+0xE4` (`+57`) | `m_bLandedFlag` | `SecureInt` | `0` | `landed_flag: int = 0` | `0x0059006B`, `0x0059029C` |
| `this+0xF0, +0xF4` (`+60, +61`) | `m_nThrowStartX, Y` | `int32, int32` | `-1, -1` | `throw_start_x: int = -1`, `throw_start_y: int = -1` | `0x0059007B..81`, `0x0059129E..E0` |
| `this+0xF8` (`+62`) | `m_bIsThrownArc` | `SecureInt` | `0` | `is_thrown_arc: int = 0` | `0x00590087`, `0x00591279` |
| `this+0x104, +0x108` (`+65, +66`) | `m_nThrowStep, m_nAux66` | `int32, int32` | `0, 0` | `throw_step: int = 0` | `0x00590097..9D`, `0x00591300` |
| `this+0x10C` (`+67`) | `m_nAux67` | `SecureInt` | `-1` | `aux_67: int = -1` | `0x005900A3`, `0x005902FE` |
| `this+0x118` (`+70`) | `m_nOwnerSlot` | `obf_u8` (`16B`) | `-1` | `owner_slot: int = -1` | `0x005900B3`, `0x00592645` |
| `this+0x124` (`+73`) | `m_bSlideBlocked` | `int32` (`bool`) | `0` | `slide_blocked: bool = false` | `0x005905A7`, `0x00591640`, `0x00591713` |
| `this+0x128` (`+74`) | `m_nReserved74` | `int32` | `0` | `reserved_74: int = 0` | `0x005900C3`, `0x0059277C` |
| `this+0x12C` (`+75`) | `m_nDecoId` | `SecureInt` | `-1` | `deco_id: int = -1` | `0x005900C9`, `0x005910A9` |
| `this+0x138` (`+78`) | `m_nSubId78` | `SecureInt` | `0` | `sub_id_78: int = 0` | `0x005900D9`, `0x005902CD` |
| `this+0x148..0x16C` (`+82..+91`) | `m_nFuse82..91` | `SecureInt` x4 | `0, 0, -1, 0` | `param_82..91: int` | `0x005900E9..19`, `0x005926EF..731` |
| `this+0x178` (`+94`) | `m_nBombType` | `obf_u8` (`16B`) | `0` | `bomb_type: int = 0` | `0x00590129`, `0x0059119D` |
| `this+0x188, +0x18C` (`+98, +99`) | `m_nItemTimeLo, Hi` | `uint32, uint32` | `0, 0` | `spawn_time_lo: int = 0`, `spawn_time_hi: int = 0` | `0x0059013A..40`, `0x0059274E..60` |
| `this+0x190` (`+100`) | `m_nDominoNumOrMode` | `SecureInt` | `1` | `mode_flag_100: int = 1` | `0x00590146`, `0x005902EF` |
| `this+0x1A4` (`+105`) | `m_bSnowFlag` | `int32` | `0` | `snow_flag: int = 0` | `0x0059015C`, `0x0058FADD` |
| `this+0x1A8` (`+106`) | `m_pStage` | `CGameStage*` | `0` | `stage: RefCounted = null` | `0x00590162`, `0x0058FA55` |
| `this+0x1AC, +0x1B8` (`+107, +110`) | `m_nRow, m_nCol` | `SecureInt` x2 | `0, 0` | `grid_row: int = 0`, `grid_col: int = 0` | `0x00591045`, `0x00591050` |
| `this+0x1C4` (`+113`) | `m_nKickDir` | `SecureInt` | `0` | `kick_dir: int = 0` | `0x00590449`, `0x005915AC` |
| `this+0x1D0` (`+116`) | `m_nSlideState` | `SecureInt` | `0` | `slide_state: int = 0` | `0x00590227`, `0x005905B6` |
| `this+0x1DC, +0x1E8` (`+119, +122`) | `m_nThrowPhase, m_nThrowTicks` | `SecureInt` x2 | `0, 0` | `throw_phase: int = 0`, `throw_ticks: int = 0` | `0x005905E1`, `0x005905CC` |
| `this+0x1F4, +0x200` (`+125, +128`) | `m_nThrowX, m_nThrowY` | `SecureInt` x2 | `0, 0` | `throw_x: int = 0`, `throw_y: int = 0` | `0x0059078D..9B` |
| `this+0x20C` (`+131`) | `m_nThrowZOffset` | `SecureInt` | `0` | `throw_z_offset: int = 0` | `0x005906A9` |
| `this+0x218` (`+134`) | `m_nThrowDir` | `SecureInt` | `0` | `throw_dir: int = 0` | `0x00590515`, `0x0059079E` |
| `this+0x224` (`+137`) | `m_nLastZBias` | `int32` | `0` | `last_z_bias: int = 0` | `0x00590526`, `0x00590876` |

## Formulas and constants (with addresses)
1. **Grid <-> Pixel Anchor (`0x005927B2`, `0x00591337..45`):**
   - `pos_x = 40 * grid_col`, `pos_y = 40 * grid_row + 39`.
2. **Cardinal Direction Table `dword_C7B88C` (`0x00C7B88C`, used at `0x005907B4`, `0x005915D9`):**
   - `dir = 0`: `(-1, 0)` (LEFT), `dir = 1`: `(0, -1)` (UP), `dir = 2`: `(+1, 0)` (RIGHT), `dir = 3`: `(0, +1)` (DOWN).
3. **15-Step Parabolic Throw Arc (`0x00591279..0x0059134B`, `0x00591CF1..0x00591D5B`):**
   ```c
   // Tick (0x0059128C..0x00591312)
   v2 = (throw_step - 15) * (throw_step - 15);
   x = 40 * grid_col + v2 * (throw_start_x - 40 * grid_col) / 225;
   y = 40 * grid_row + 39 + v2 * (throw_start_y - 40 * grid_row - 39) / 225;
   set_pos(x, y);
   if (throw_step++ == 15) {
     is_thrown_arc = 0; throw_step = 0;
     set_pos(40 * grid_col, 40 * grid_row + 39);
     set_draw_z_bias(0);
   }
   // Render Y-lift (0x00591D00..0x00591D5B, dbl_C33A00 = 7.5)
   v8 = 7.5 - (double)abs(throw_step - 7);
   render_y = pos_y - 960 * (int)(v8 * v8) / 225;
   ```
4. **Glove / Punch Throw Arcs (`0x005905C1` Normal, `0x00590A6C` Far):**
   - Phase durations (`0x005905EC..0x00590639`): `phase 0` (`>= 3` -> `1`), `phase 1` (`> 14` -> `3` in `0x005905C1`; `> 9` -> `3` in `0x00590A6C`), `phase 2` (`> 11` -> `3`), `phase 3` (`> 11` -> `4`), `phase 4` (`> 3` -> `0`).
   - Normal speed/z tables (`0x00E2E470..0x00E2E5B8`):
     - `p1_spd = [16]*15`, `p1_z = [-33,-33,-33,-33,-33,-33,-33,-33,-33,-33,-32,-30,-27,-23,-18]`
     - `p2_spd = [10]*12`, `p2_z = [-35,-55,-70,-80,-85,-80,-75,-70,-60,-45,-30,-18]`
     - `p3_spd = [10]*12`, `p3_z = [-12,-17,-20,-17]*3`
     - `p4_spd = [10]*4`, `p4_z = [-12,-17,-20,-17]`
   - Far speed/z tables (`0x00E2E5C8..0x00E2E6E8`): `p1_spd = [16]*10`, `p1_z = [-33,-33,-33,-33,-33,-32,-30,-27,-23,-18]`; `p2/p3/p4` match Normal.
   - Wraparound at map edge `[0, 40*cols)` / `[0, 40*rows)` invokes `vftable+120`/`+124` (`0x005907EF..873`).
   - When `throw_phase == 1` and map cell `(row, col)` is passable (`sub_729B30`), snaps to `(40*col, 40*row+39)`, sets `last_update_y = throw_y - 30`, transitions to `throw_phase = 2` (`0x00590A10..62`).
5. **Bomb Flags (`this+0xD8`, `0x005910FB`, `0x00591BB0..0x00591BC0`):**
   - `0x04`: remote bomb (`"Bomb/RemoteBomb"` at `0x00592521`).
   - `0x08`: stealth/hidden bomb (`sub_591BB0`).
   - `0x10`: owner translucent (`sub_591BC0`, renders with alpha `128` at `0x00591D92`; else alpha `8` at `0x00591D9C`).
6. **Kick Slide (`0x005913AF`):**
   - Advances `pos_x`/`pos_y` toward `(40*grid_col, 40*grid_row+39)` using `sub_951748` step clamping; on arrival checks next tile in `kick_dir` via `sub_7299A8` (`0x00591630`) to set `slide_blocked` (`this[73]`).
7. **Sensor & Visibility Gating (`0x00591B38`, `0x00591C41`, `0x00591DB0`):**
   - `GetEffectiveTriggerType()` (`0x00591B38`): returns `0` if `suppress_flag == 1 || suppress_flag == 2`, else `sensor_trigger.trigger_type` (`1`).
   - `CanDraw()` (`0x00591C41`): returns `false` if sliding/thrown (`sub_591BD0`) with `throw_phase == 0`, or stationary on a tile that suppresses bomb drawing (`!*(tile+43)+17`).
   - `GetRenderLayerType()` (`0x00591BEE`): returns `10012` if `sub_591BD0`, else `10010`.

## Flow / state machine
- **Spawn (`0x00592609`):** set fields -> `set_pos(40*col, 40*row+39)` -> `set_valid(true)` -> `map.register_bomb_sensor()` (unless `owner_slot == -17`) -> bind template (`RPGMonBomb01` -> `SprinklerBomb` -> `RemoteBomb` -> `BombDeco/Bomb%03d` -> `BasicBomb`).
- **Tick (`0x00591263`):** `step_anim()` -> if `is_thrown_arc`: interpolate 15-step parabola -> else if `slide_state in {0,3,4}`: `update_slide()` (`+0xA0`), then dispatch by `slide_state`: `1 -> update_throw_normal()`, `2 -> update_throw_far()`, `3 -> update_kick_slide()`.

## Enum mappings
- `GameplayEnums.ESensorSuppressFlag` (`0=SENSOR_ACTIVE`, `1=SENSOR_SUPPRESSED_1`, `2=SENSOR_SUPPRESSED_2`) at `this+328` (`0x0059114D`, `0x0059115F`).
- **Direction index mismatch warning:** `dword_C7B88C` (`0x00C7B88C`) uses `0=LEFT(-1,0), 1=UP(0,-1), 2=RIGHT(+1,0), 3=DOWN(0,+1)`, which differs from `GameplayEnums.EDirection` (`0=UP, 1=DOWN, 2=LEFT, 3=RIGHT`). Keep `SimEnums` or an explicit `BOMB_DIR_DELTAS` constant matching `0x00C7B88C`.
- **R2 `view/` evaluation (`view/bomb/go_bomb_view.gd`):** **YES (Required for parity).** `GameObjectView` only copies `get_interpolated_pos(elapsed_ms)` and ignores: (1) parabolic throw Y-lift (`0x00591CE3`: `960 * int((7.5 - abs(throw_step - 7))^2) / 225`), (2) `throw_z_offset` (`this+524`) & `draw_z_bias` (`z_index`), (3) stealth/owner alpha `128/255` and `8/255` (`0x00591D74..9C` -> `modulate.a`), (4) `can_draw()` visibility gating (`0x00591C41`), and (5) shadow sprite rendering (`0x00591DB0`).

## Test vectors (source: code-evidence)
1. **Parabolic Throw Arc (`0x00591263`, `0x00591CE3`):**
   - `throw_start=(0, 39)`, target `(col=2, row=0)` -> `(80, 39)`: at `throw_step=0`, `v2=225`, `x=0`, `render_y = 39 - 960 * int(0.5^2) / 225 = 39`; at `throw_step=7`, `v2=64`, `x = 80 + 64*(0-80)/225 = 58`, `render_y = 39 - 960 * 56 / 225 = 39 - 238 = -199`.
2. **Stealth & Remote Template Resolution (`0x00592463`):**
   - `bomb_flags = 0x04` -> template `"Bomb/RemoteBomb"`.
   - `bomb_flags = 0x18` (`0x08 | 0x10`) -> `is_stealth() == true`, `is_owner_visible() == true` (view alpha `128`).
3. **Sensor Suppression (`0x00591B38`):**
   - `suppress_flag = 0` -> `get_effective_trigger_type() == 1`; `suppress_flag = 1` -> `0`; `suppress_flag = 2` -> `0`.

## Functions covered (address list)
- `0x0058FFBE` `CGOBomb::CGOBomb` (ctor), `0x0058FBC6` `~CGOBomb` (dtor), `0x00590208` deleting dtor
- `0x0058FA55` `SetStage`, `0x0058FADD` `SetSnowFlag`, `0x0058FAC2` `SetPos` (`vftable+0x68`)
- `0x00592609` `SpawnInit`, `0x00592463` `ResolveBombTemplate`
- `0x00591263` `Tick` (`vftable+0x54`), `0x00591CE3` `Render` (`vftable+0x1C`), `0x00591DB0` `RenderShadow` (`vftable+0x40`), `0x00591C41` `CanDraw`, `0x00591BEE` `GetRenderLayerType`
- `0x005903C2` `StartKickSlide`, `0x00590450` `StartThrow`, `0x00590533` `SnapToGrid`
- `0x005905C1` `UpdateThrowArcNormal`, `0x00590A6C` `UpdateThrowArcFar`, `0x005913AF` `UpdateSlide`, `0x0059164B` `CheckLandingCollision`
- `0x0059107C`/`0x00591087`/`0x00591092` (`CSensorTrigger` overrides), `0x00591B38` `GetEffectiveTriggerType`
- `0x00591045`..`0x00591209` (field accessors & detonation trigger flags)
- *(Bundle note: `0x00442BF1`, `0x00442FF7`, `0x00443339`, `0x00443625` in the bundle are misattributed `NpcCaptain`/`std::deque` functions, not `CGOBomb` methods.)*

## UNKNOWN
1. **UNKNOWN:** Exact meaning of `CGOBomb` fields `this+39`, `this+42`, `this+48`, `this+67`, `this+78`, `this+82..91`, and `sub_7294CA` / `sub_72AFC1` / `sub_7324C0` map-layer registration side effects (owned by `CMap` / `CMapActionBomb` in M13).
2. **UNKNOWN:** Exact `sub_445516` / `sub_4454F5` / `sub_5069DF` arithmetic helpers (obfuscated `SecureInt` add/set operations; functionally plain `int += delta` / `int = val` in `sim/`).
