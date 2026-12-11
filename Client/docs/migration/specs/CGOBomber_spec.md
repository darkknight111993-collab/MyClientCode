# `CGOBomber`

## Behavior summary
`CGOBomber` (`sizeof ~ 12,412` bytes, primary vtable `0x00C349EC`, ctors `0x005A3F7D`, dtor `0x005A2D93`) is the core gameplay bomber entity implementing:
1. **Grid Movement & Corner-Sliding (`0x0059D894`, `0x005931E3`, `0x005933A6`, `0x0059DA6F`):**
   - 4-way movement (`LEFT=0, UP=1, RIGHT=2, DOWN=3`), reversed by `(dir + 2) % 4` under Devil/Reverse curse (`sub_59979F` at `0x0059979F`).
   - 40x40 pixel tile hitbox (`[pos_x, pos_y - 39, 40, 40]` at `0x00594B68`), with auto-corner-sliding (`sub_5931E3` horizontal, `sub_5933A6` vertical; snaps around corners within `[14..26]` px offsets using `a + 30 < 40*n + 14` or `a + 30 >= 40*n + 26` / `+20` for X!) and bomb/box push or collision bounding (`sub_59DA6F`).
   - Passes through `CGOTilePassable` bushes/tunnels on cell entry (`sub_5C1175` at `0x0059D894` & `0x00864FAF`) and checks `CGOTile::vtable` water/slow flag (`sub_5BFDFE`, `sub_5BFA43`).
2. **Speed & Ship Mounting (`0x00595CB6`, `0x005A6244`):**
   - Base speed from `this[381]+56` (`CBomberAttr`/stat interface), with `+1` px/frame on 2 of every 3 frames when `char_id != 255 && sub_flag != 0 && base_speed >= 6` (`0x00595CB6`).
   - Mounted ship (`sub_599C5D` -> `this+1696`): halves speed when fuel `< 240`, sets speed to `2` if fuel `== 0`, doubles speed when `sub_5BC639` turbo active (`0x005A6509..42`).
3. **Bomb Placement, Snapshots & Item Pickup (`0x005A5F74`, `0x005A48F2`, `0x00702AA6`, `0x00704AFA`, `0x00716B75`):**
   - `CGameStage::UpdateBombers` (`0x00718CF3`) drives `sub_704AFA` (item pickup via `CGOBomber::vtable+380` `0x0059AF45` -> `sub_89BDEA`, while `vtable+492` `0x00594E78` is `nullsub_1208`), `sub_716B75` (trapped-bomber rescue/kill when intersecting `[x0..x1+39] x [y0-39..y1]` with overlap area `>= 400` px^2, sending `vtable+600` rescue or `vtable+604` pop), and `sub_702AA6` (bomb placement calling `sub_6E413C` then `vtable+484` -> `0x005A5F74`).
   - `sub_5A48F2` (`0x005A48F2`) captures a 15-field `CGOBomber` state snapshot (`sub_5C2141`, `184` bytes at `this[2629]`).
4. **Tick Timers, Trap, Jump & Shield (`0x005A6244`, `0x00598B26`, `0x00598C9F`, `0x0059A458`, `0x005A04A4`):**
   - Updates 18-frame position history ring buffer (`this[2329]`, `this[2292..2327]`), shield/invuln timers (`this[2488]`, `this[2481]`), item/curse counters (`this+433..502`, `2484`, `2489`), jump arc (`sub_598B26`), tile-center snap (`sub_598C9F`), and `CGOObject+0x64` (`sub_590236`) world-bottom wrap.

## Class / state (`CGOBomber` -> `GOBomber` in `Client/sim/bomber/go_bomber.gd`)

Extends `GOCharacter` (`Client/sim/bomber/go_character.gd` -> `GOBomberBase` -> `GameObject`).
Evidence: Constructor `0x005A3F7D`, Destructor `0x005A2D93`, `ResetAttrs` `0x005A09AB`, `StepAnim` `0x005A6244`, `Draw` `0x005A700B`, vtable `0x00C349EC`.

| Offset | Original Field | Type | Default (`0x005A3F7D` / `0x005A09AB`) | Godot Property | Evidence |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `this+1288` (`+322`) | `m_bombOwner` | `CBombOwner` | `sub_579BFF(..., stage)` | `bomb_owner: RefCounted` | `0x005A3F7D` |
| `this+1524..1536` (`+381..+384`) | `IBomberInfo` / `IAbilityObject` | vtable ifaces | bomber vtables | *(methods on `GOBomber`)* | `0x005A3F7D` |
| `this+1552` (`+388`) | `m_bIsDead` | `obf_int` | `0` | `is_dead: bool = false` | `0x0059C54A`, `0x005A0AD1` |
| `this+1576` (`+394`) | `m_nTrapBubbleState` | `obf_int` | `-1` (`>= 0` when trapped in bubble) | `trap_bubble_state: int = -1` | `0x005A0AE9`, `0x0059C5CF`, `0x0059B51B`, `0x0059E58F`, `0x0059E8A7` |
| `this+1588` (`+397`) | `m_bIsPopped` | `obf_int` | `0` (`!= 0` when popped/out of play) | `is_popped: bool = false` | `0x0059C61B`, `0x005A0ADD`, `0x0059C5CF`, `0x0059E5A6` |
| `this+1696` (`+424`) | `m_bMountedShip` | `obf_int` | `0` | `is_mounted_ship: bool = false` | `0x00599C5D`, `0x005A0B3D` |
| `this+1732..1888` (`+433..+470`) | curse/shield/buff timers | `obf_int` | `0` | `buff_timers: Dictionary` (curse `+439/+442`, shield `+436`, etc.) | `0x005A09C2..A46`, `0x0059979F`, `0x005A6B65..D3D` |
| `this+1904` (`+476`) | `m_bInSlowTile` | `obf_int` | `0` | `in_slow_tile: bool = false` | `0x005A0AAD`, `0x005A6661..9D` |
| `this+1940` (`+485`) | `m_bTrapProtected` | `obf_int` | `0` | `trap_protected: bool = false` | `0x0059C878` |
| `this+2032, 2044, 2080` (`+508, +511, +520`) | `m_nSnapTargetX, Y, m_bSnapping` | `obf_int` | `(pos_x, pos_y, 0)` | `snap_target_x: int`, `snap_target_y: int`, `is_snapping: bool` | `0x005A0B68..9F`, `0x00598C9F` |
| `this+2104` (`+526`) | `m_ship` | `CGOShip` | `sub_5BC4E0` | `ship: RefCounted` (`GOShip`) | `0x005A3F7D`, `0x005A6534` |
| `this+2776..3208` (`+694..+802`) | `m_shieldFx[4]` | `CGameObject[4]` | `"Item/ShieldOn"`, `ShieldFlash`, `TeamShieldOn`, `TeamShieldFlash` | `shield_fx: Array[GameObject]` | `0x005A0D6F..E17` |
| `this+5408..6128` (`+1352..+1532`) | `m_blurFx[6]` | `CGameObject[6]` | `"MotionBlur/Rainbow*"`, `"Stripe*"` | `motion_blur_fx: Array[GameObject]` | `0x005A0E2A..7F` |
| `this+7104..7212` (`+1776..+1806`) | jump arc (`target_row/col`, `t`, `dur`, `vy`) | `obf_int` | `-1 / 0` | `jump_row: int`, `jump_col: int`, `jump_step: int`, `jump_duration: int` | `0x005A0BF4..67`, `0x00598B26` |
| `this+7236, 7240` (`+1809, +1810`) | `m_nPrevCellX, m_nPrevCellY` | `int` | `-1, -1` | `prev_cell_x: int = -1`, `prev_cell_y: int = -1` | `0x005A6DA8` |
| `this+9168..9316` (`+2292..+2329`) | `m_posHistory[18][2], idx` | `int[36], int` | `0` | `pos_history: Array[Vector2i]`, `pos_history_idx: int = 0` | `0x005A642D..48` |
| `this+9320, 9324, 9332` (`+2330, +2331, +2333`) | `m_nCharId, m_bCharBonus, m_bGhostOrDeadFlag` | `int` | `255, 0, 0` | `char_id: int = 255`, `char_speed_bonus: bool = false`, `ghost_flag: bool = false` | `0x00594E1E`, `0x00594E25`, `0x00594D4A` |
| `this+9864, 9876` (`+2466, +2469`) | `m_nAnimTick, m_pGameStage` | `int, CGameStage*` | `0, a2` | `anim_tick: int = 0`, `stage: RefCounted` | `0x005A6DF8`, `0x00594A06` |
| `this+9808` (`+2452`) | `m_nShipFuel` | `obf_int` | `168` | `ship_fuel: int = 168` | `0x005A0CAD`, `0x005A6509` |
| `this+9952` (`+2488`) | `m_nInvulnTimer` | `int` | `0` | `invuln_timer: int = 0` | `0x005A62A4..CE` |
| `this+10012` (`+2503`) | `m_rescueTimer` | `CRecoverTimer` | `sub_9521F2` | `rescue_timer: int = 0` | `0x00593E6F`, `0x00599B1A` |
| `this+10516` (`+2629`) | `m_pStateSnapshot` | `184B*` | `0` (`sub_5C205F`) | `state_snapshot: Dictionary` | `0x005A48F2`, `0x005C2141` |
| `this+10524` (`+2631`) | `m_bSlipOrTileEffect` | `int` (`bool`) | `0` (`sub_59529F`) | `tile_effect_flag: bool = false` | `0x0059529F`, `0x005A6FFD` |
| `this+10596..12196` | `m_floorBlur[10]` | `CMotionBlurFloorEffect[10]` | `sub_592BFA` | `floor_blur_effects: Array` | `0x005A3F7D` |

## Formulas and constants (with addresses)
1. **State Predicates & Effective Move Speed (`0x0059C5CF`, `0x00595CB6`, `0x0059EC93`, `0x005A64CE..63`):**
   - `is_normal_alive()` (`vtable+388`, `0x0059C5CF`): returns `trap_bubble_state < 0 && !is_popped` (`sub_414543(this+1576) < 0 && !sub_414543(this+1588)`, `true` at init — NOT `!is_dead()`).
   - `GetBaseSpeed(this_381, a2)` (`0x0059EC93`):
     - If curse/override active (`sub_599AD5 || sub_599AE7 || sub_59C703`): if `mounted_ship_valid && this[595] >= 0`, returns `a2 ? ship_speed(this+580) : this[571]`; else returns `this[403]` (`this_381 + 88`).
     - Else if `sub_599A12(this)` (`this+1804 != 0` at `0x0059ECD6`): returns `2` (`0x0059ECE2`).
     - Else if `mounted_ship_valid && this[595] >= 0`: returns `a2 ? ship_speed(this+580) : this[571]`.
     - Else: calls `sub_598333()` (`JUMPOUT(0x131DF8E)`), returning `sub_4AD0AA(this+9968, this[406])` if non-zero or `this[406]` (`this_381 + 100`).
   - `GetEffectiveSpeed(this, on_water_or_slow_tile)` (`0x00595CB6` `vtable+300`):
   ```c
   int speed = GetBaseSpeed(this + 381, on_water_or_slow_tile); // 0x595cd0 (0x59ec93)
   if (char_id != 255 && char_speed_bonus && speed >= 6)         // 0x595cea
       speed += ((anim_tick % 3) != 0) ? 1 : 0;                  // 0x595cfb
   if (is_mounted_ship) {                                        // 0x5a64f0
       if (ship_fuel < 240) speed /= 2;                          // 0x5a6509..13
       else if (ship_fuel == 0) speed = 2;                       // 0x5a651e..27 (unreachable when <240 ran)
       if (ship.has_turbo()) speed *= 2;                         // 0x5a6534..42
   }
   if (is_snapping)                                              // 0x5a654b
       speed = max(0, speed - SnapToTileCenter(this, speed));    // 0x5a6559..63
   ```
2. **Bomber Bounding Box (`0x00594B68`):**
   - `Rect(x = pos_x, y = pos_y - 39, w = 40, h = 40)`.
3. **Corner-Slide Snap Thresholds (`0x005931E3` horiz & `0x005933A6` vert):**
   - Horizontal step (`dir in {0,2}`): checks `top_row = (pos_y - 39) / 40`, `bot_row = pos_y / 40`. If exactly one row is unblocked:
     - Top open, bottom blocked, `(pos_y - 39) + 30 < 40 * bot_row + 14` -> nudges `UP (1)` by `min((pos_y - 39) % 40, remaining)`.
     - Bottom open, top blocked, `(pos_y - 39) + 30 >= 40 * top_row + 26` -> nudges `DOWN (3)` by `min(40 * bot_row - (pos_y - 39), remaining)`.
   - Vertical step (`dir in {1,3}`): checks `left_col = pos_x / 40`, `right_col = (pos_x + 39) / 40`:
     - Left open, right blocked, `pos_x + 20 < 40 * right_col + 14` -> nudges `LEFT (0)` by `min(pos_x % 40, remaining)`.
     - Right open, left blocked, `pos_x + 20 >= 40 * left_col + 26` -> nudges `RIGHT (2)` by `min(40 * right_col - pos_x, remaining)`.
4. **Snap-to-Tile-Center (`0x00598C9F` / `0x00598EFB`):**
   - Guards `if (!vtable+388(this)) return 0;` (`!is_normal_alive()`, `0x00598CAA..B2`).
   - Computes `dx = abs(pos_x - snap_target_x)`, `dy = abs(pos_y - snap_target_y)`, `step_budget = 5 * speed / 4`:
   - `step_x = min(dx, dx * step_budget / (dx + dy) + 1)` (`>= 1` if `dx > 0`, `0` if `pos_x == snap_target_x`), `step_y = min(dy, dy * step_budget / (dx + dy) + 1)` (`>= 1` if `dy > 0`, `0` if `pos_y == snap_target_y`); clears `is_snapping` once `(pos_x, pos_y) == (snap_target_x, snap_target_y)`; returns **`step_x + step_y`** (`v31 + v33` at `0x00598EFB`).
5. **Trapped Rescue / Kill Overlap (`0x00716B75` at `0x00717171..D7`):**
   - Intersects other bomber's bounding rect `[min_x, min_y-39, max_x+39, max_y]` with `Rect(pos_x, pos_y - 39, 40, 40)`; triggers rescue (`vtable+600` if ally) or pop (`vtable+604` if enemy) when intersection `width * height >= 400` px^2 (`>= 25%` of a tile).
6. **Spring / Jump Arc (`0x00598B26`, `0x005A6811..0x005A691A`):**
   - `StartSpringJump` (`0x00598B26(this, tile_hops, dir, target_row, target_col)`): sets `this[1787] = target_row`, `this[1786] = target_col`, `dist = max(abs(40 * target_col - pos_x), abs(40 * target_row - pos_y + 39))`; `half_dur` (`this+1788`) `= (dist + 6) / 7 - 1`, `denom` (`this+1791`) `= max(1, half_dur^2 / (5 * (tile_hops + 6)))` (if `dir == 1` `UP`: `half_dur += 2`, `denom = max(1, half_dur^2 / (5 * (tile_hops + 7)))`), `jump_peak` (`this+1794`) `= half_dur * half_dur / denom`.
   - Per-tick trajectory (`0x005A6811..0x005A691A` in `StepAnim`): when `this[595] > 0`, decrements `this[595]` (`sub_441CA2`); if it hits `0`, calls `SetPos(this[601], this[602])` (`0x005A6836`); otherwise steps `pos_x` (`this+19`) by `+/-4` toward `this[601]` (clamped at `this[601]`) and `pos_y` (`this+22`) by `+/-4` toward `this[602]` (clamped at `this[602]`).
7. **Item Pickup (`0x0059AF45` `vtable+380` — `0x00594E78` `vtable+492` is `nullsub_1208`):**
   - If `trap_bubble_state >= 0` (`sub_414543(this + 394) >= 0` at `0x0059AF64`): calls `vtable+620(-1, 5, -1)` and returns `0`.
   - Otherwise calls `sub_89BDEA(item_db, item_id, this + 384, a3 + a4, 0)` (`0x0059AFA8`), which dispatches by item category `v9` onto `IAbilityObject` (`this+384`).
   - If `this[1776] == item_id`: subtracts `a3` from `this[1779]` (`sub_5069DF`); if `< 0`, calls `vtable+620(this[385], 7, -1)` and returns `0`; if `== 0`, calls `sub_5975E8` (`this[1782]=0, this[1776]=-1, this[1779]=0`). Returns `1`.
8. **Slow-Tile SFX (`0x005A6661..9D`) & `SnapshotState` (`0x005C2141`):**
   - Slow-tile change (`v13 != in_slow_tile` when `vtable+56(this+384)` true): entering (`old_slow == 0`) plays SFX `49` (`0x005A668D`); exiting (`old_slow != 0`) plays SFX `48` (`0x005A6691`).
   - `SnapshotState` (`0x005C2141`): if `bomber == null`, sets `this[43] = 1` (`is_null = true`); else sets `this[43] = 0` and captures 14 fields + rect: `this[0]` (`bomber[2471]`), `this[39..42]` (`bomber.vtable+92` rect), `this[3]` (`ghost_flag`), `this[6]` (`IBomberInfo.vtable+132(-1)`), `this[30]` (`sub_595B7E`), `this[9]` (`vtable+200`), `this[12]` (`IBomberInfo.vtable+152`), `this[15]` (`is_dead`), `this[27]` (`GetState()`), `this[18]` (`IBomberInfo.vtable+148`), `this[21]` (`vtable+520`), `this[24]` (`sub_5A5993`), `this[33]` (`this[595]`), `this[36]` (`sub_59C878` = `is_popped ? trap_protected : 0`).
9. **Wrap / Clamp (`0x00590236`):**
   - `CGameObject::ClampToBottom(a2, a3)` sets `(a2, a3)`, calls `SetPos(a2, a3)`, and `SetMaxHeight(40 * map.GetRows())` (`this+0x64` = `40 * rows`).

## Flow / state machine
- **Tick (`CGameStage::UpdateBombers` `0x00718CF3` -> `sub_704AFA`, `sub_716B75`, `sub_702AA6` -> `CGOBomber::StepAnim` `0x005A6244`):**
  1. Invuln countdown (`this[2488]` -> `vtable+652` expiry).
  2. Position history push (`18`-entry ring buffer).
  3. Speed computation (`0x00595CB6` + ship/snap modifiers).
  4. Trap/slow-tile check (`sub_5BFA43`), spring jump trajectory (`this[595] > 0` +/-4 px step toward `(this[601], this[602])`), and directional move (`MoveInDirection` `0x0059D894`).
  5. Buff/curse/item timer decrements (`+433..+502`, `+2484`, `+2489`) and `anim_tick++`.

## Enum mappings
- `GameplayEnums.EDirection` (`0..3`), `GameplayEnums.ECharacterId` (`0..42`, `255` unset), `GameplayEnums.EBomberState`, `GameplayEnums.EItemCode`, `GameplayEnums.ESoundId`.

## Test vectors (source: code-evidence)
1. **Speed Tier Bonus (`0x00595CB6`):**
   - `char_id = 0`, `char_speed_bonus = true`, `base_speed = 6`, `anim_tick = 0` -> `effective_speed == 6`; `anim_tick = 1` -> `7`; `anim_tick = 2` -> `7`.
2. **Mounted Ship Fuel Modifier (`0x005A6509..42`):**
   - `is_mounted_ship = true`, `base_speed = 6`, `ship_fuel = 100`, `has_turbo = false` -> `speed == 3`. With `has_turbo = true` -> `speed == 6`.
3. **Corner-Slide Threshold (`0x005931E3`):**
   - Bomber at `(pos_x=40, pos_y=79)` (`row=0` if `pos_y-39=40`, wait: `pos_y=90 -> pos_y-39=51`, `top_row=1`, `bot_row=2`). If `dir=2` (`RIGHT`), `row=1` open and `row=2` blocked: `51 + 30 = 81 < 40*2 + 14 (94)` -> nudges `UP` by `min(51 % 40 = 11, budget)`.
4. **Trap Overlap Area (`0x007171BC`):**
   - Overlapping area `20 x 20 = 400 >= 400` -> triggers rescue/pop; `19 x 20 = 380 < 400` -> no trigger.
5. **`is_normal_alive` (`0x0059C5CF`), `SnapToTileCenter` (`0x00598EFB`) & Slow-Tile SFX (`0x005A6678..91`):**
   - `trap_bubble_state == -1, is_popped == false` -> `is_normal_alive() == true`; `trap_bubble_state == 0` -> `is_normal_alive() == false` (even when `is_dead == false`).
   - `snap_to_tile_center(speed)` moving `step_x = 3, step_y = 2` returns `5` (`step_x + step_y`).
   - Slow-tile enter (`in_slow_tile` `false -> true`) emits SFX `49`; exit (`true -> false`) emits SFX `48`.

## Functions covered (address list)
- `0x005A3F7D` `CGOBomber::CGOBomber` (ctor), `0x005A2D93` `~CGOBomber` (dtor), `0x005A09AB` `ResetAttrs`
- `0x005A6244` `CGOBomber::StepAnim` (`vftable+0x54`), `0x005A700B` `CGOBomber::Draw` (`vftable+0x1C`)
- `0x0059D894` `MoveInDirection`, `0x005931E3` `CornerSlideHoriz`, `0x005933A6` `CornerSlideVert`, `0x0059DA6F` `CollideAndPush`
- `0x00595CB6` `GetEffectiveSpeed`, `0x0059EC93` `GetBaseSpeed`, `0x00598C9F`/`0x00598EFB` `SnapToTileCenter`, `0x00598B26` `StartSpringJump`, `0x00594B68` `GetTileHitbox`
- `0x0059C54A` `IsDead`, `0x0059C5CF` `IsNormalAlive` (`vtable+388`), `0x0059C61B` `IsPopped`, `0x0059AF45` `OnItemPickup` (`vtable+380`), `0x0089BDEA` `ApplyItemEffect`
- `0x005A5F74` `TriggerBombOrAction`, `0x005A48F2`/`0x005C2141` `SnapshotState`, `0x0059A458` `TrySpringJump`
- `0x00718CF3` `CGameStage::UpdateBombers`, `0x00716B75` `CheckTrapOverlap`, `0x00704AFA` `CheckItemPickup`, `0x00702AA6` `ProcessBombInput`
- `0x00590236` `CGameObject::ClampPosAndSetBound` (`this+0x64`), `0x00C349EC` `??_7CGOBomber@@6B@`

## UNKNOWN
1. **UNKNOWN:** `sub_59CA18` (called in `StepAnim` `0x005A63CF`), `sub_5A5423`/`sub_5A54B9` exact global input checks (`sub_5A494C`), `sub_59ED72` (mounted ship step inside `StepAnim` `0x005A64AF`), and `sub_598333` inside `0x0059EC93` (uses `JUMPOUT(0x131DF8E)` VM branch). Also `0x005A6E83` has a `JUMPOUT(0x1334B7C)` obfuscated/anti-tamper jump in `.i64` (skipped `1%` cosmetic idle branch). Full `sub_89BDEA` item-table vtable (`this+384` slots `+4..+128`) and `vtable+620` pickup-fail callback are unported beyond `0x0059AF45` / `0x0089BDEA` dispatch.
2. **R2 `view/` evaluation:** **YES — `view/bomber/go_bomber_view.gd`** (shared with `CGOBomberBase` for `0x005A700B` bomber + shield + motion-blur rendering; excluded from `sim/bomber/`).
