# `CGOItem`

## Behavior summary
`CGOItem` (vtable `0x00C35F64`, secondary vtable `0x00C35F58`, RTTI `.?AVCGOItem@@` at `0x00CBA504` -> `CGameObject`) represents pickup items spawned on map tiles (`sub_5B6578`) or dropped from broken boxes (`CGOTileFixedBox` / `CGOTileMoveAbleBox`).
It supports parabolic arc drop-in (`sub_5B5D09` bounce phases `0..4`, state `-1`), expire countdown with blink-rate thresholds (`sub_5B61F3`: alpha `255` -> `170` -> `50/170` -> `0`), grid-wrap boundary hooks (`vtable+116/+120/+124`), icon/template resolution (`sub_5B6436` / `sub_5B63DE`), and idle animation cycling (`sub_5B6282`).

## Class / state (`CGOItem` -> `GOItem` in `Client/sim/entity/go_item.gd`)

Extends `GameObject` (`Client/sim/game_object.gd`).
Evidence: Constructor `0x005B6003`, Destructor `0x005B60E7`, `Init` `0x005B5C2A`, `Spawn` `0x005B6578`, `BindTemplate` `0x005B6436`, `BindIcon` `0x005B63DE`, `Draw` `0x005B5940`, `StepAnim` `0x005B6282`, `StepBounce` `0x005B5D09`, `UpdateExpireBlink` `0x005B61F3`, `IsExpired` `0x005B61D3`, `CanSpawnItem` `0x005B617B`, vtable `0x00C35F64`.

| Offset | Original Field | Type | Default (`0x005B6003`) | Godot Property | Evidence |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `this+0x90` (`[36]`) | `m_nAlpha` | `int` (`0..255`) | `255` | `alpha: int = 255` | `0x005B6033`, `0x005B61F3` |
| `this+0x94` (`[37]`) | `m_nSpawnDelayTicks` | `int` | `0` (`a5` in `Init`) | `spawn_delay_ticks: int` | `0x005B603D`, `0x005B5CB2` |
| `this+0x98..0xA0` (`+38`) | `m_nSlotId` | obf `int` | `-1` | `slot_id: int = -1` | `0x005B6043`, `0x005B5C4F` |
| `this+0xA4..0xAC` (`+41`) | `m_nItemCode` | obf `int` | `-1` | `item_code: int = -1` | `0x005B6054`, `0x005B5C5D` |
| `this+0xB0` (`[44]`) | `m_nSrcPosX` | `int` | `a6` / `pos_x` | `src_pos_x: int` | `0x005B5CC5`, `0x005B5CE0` |
| `this+0xB4` (`[45]`) | `m_nSrcPosY` | `int` | `a7` / `pos_y` | `src_pos_y: int` | `0x005B5CF5` |
| `this+0xB8` (`[46]`) | `m_nArcDuration` | `int` | `5` or `15` | `arc_duration: int` | `0x005B5CEB`, `0x005B5CCB` |
| `this+0xBC` (`[47]`) | `m_pSprite` | `void*` | `0` | `has_sprite: bool` | `0x005B605F`, `0x005B6401` |
| `this+0xC0` (`[48]`) | `m_nSpriteAnimCount` | `int` | `0` | `sprite_anim_count: int` | `0x005B6065`, `0x005B6543` |
| `this+0xC4..` (`+49`) | `m_strTemplateName` | `std::string` | `""` | `template_name: String` | `0x005B606C..78`, `0x005B6422` |
| `this+0xE0` (`[56]`) | `m_bIsAnimatedTemplate` | `int` | `0` (`sub_89F9E0`) | `is_animated_template: bool` | `0x005B6089`, `0x005B65A0` |
| `this+0xE4` (`[57]`) | `m_nBounceTick` | `int` | `0` | `bounce_tick: int` | `0x005B5D13` |
| `this+0xE8` (`[58]`) | `m_nBouncePhase` | `int` (`0..4`) | `0` | `bounce_phase: int` | `0x005B5D19` |
| `this+0xEC` (`[59]`) | `m_bIsBouncing` | `uint8` | `0` | `is_bouncing: bool` | `0x005B608F`, `0x005B62ED` |
| `this+0xF0` (`[60]`) | `m_nMoveDir` | `int` (`0..3`) | `0` | `move_dir: int` | `0x005B5E3F` |
| `this+0xF4` (`[61]`) | `m_nBouncePosX` | `int` | `0` | `bounce_pos_x: int` | `0x005B5E2D` |
| `this+0xF8` (`[62]`) | `m_nBouncePosY` | `int` | `0` | `bounce_pos_y: int` | `0x005B5E3C` |
| `this+0xFC` (`[63]`) | `m_nBounceHeightOffset` | `int` | `0` | `bounce_height_offset: int` | `0x005B5DAA..E0B` |
| `this+0x100` (`[64]`) | `m_nDestRow` | `int` | `0` | `dest_row: int` | `0x005B5F1F` |
| `this+0x104` (`[65]`) | `m_nDestCol` | `int` | `0` | `dest_col: int` | `0x005B5F1F` |
| `this+0x108` (`[66]`) | `m_nDropParam` | `int` | `-1` (`a8` in `Init`) | `drop_param: int = -1` | `0x005B6082`, `0x005B5CFE` |
| `this+0x10C` (`[67]`) | `m_pStageOrMap` | `void*` | `0` (`a2` in `Init`) | *(stage ref)* | `0x005B5C33` |
| `this+0x12C..` (`+75/+78`) | `m_nExpireTimer` | obf timer | `0` (`sub_4A3C82`) | `expire_timer: int` (`-1` disabled) | `0x005B60B2..C2`, `0x005B65D0..E7` |

## Formulas and constants (with addresses)
1. **CanSpawnItem (`0x005B617B(this, int item_code)`):**
   - Checks if this item slot is already valid (`is_valid == 1` via `sub_414543(this + 28) == 1` at `0x005B618C`):
     - If `is_valid == 1`: returns `this->item_code != 209` (`sub_414543(this + 164) != 209` at `0x005B61A0`).
     - Otherwise (`is_valid != 1`): returns `true` (`1`, `0x005B61A2`). (No `restricted_mode` field exists.)
2. **Spawn (`0x005B6578(this, stage, slot_id, item_code, delay, src_x, src_y, param8)`):**
   - Checks `CanSpawnItem`; sets `is_animated_template = sub_89F9E0(item_db, item_code)` (`0x005B65A0`), calls `Init` (`0x005B5C2A`: `arc_duration = (src_x == -1 || src_y == -1) ? 5 : 15`), calls `BindTemplate` (`0x005B6436`), initializes `expire_timer` (`0x005B65DC` or `-1` at `0x005B65E7`).
3. **UpdateExpireBlink (`0x005B61F3`):**
   - If `has_expire` (`sub_5B61BF`) and not expired: decrements `expire_timer` (`sub_4A44AD`):
     - `expire_timer > 0xA6` (`166`): `alpha = 255` (`0x005B622D`)
     - `0x42 < expire_timer <= 0xA6` (`67..166`) or `(expire_timer & 3) < 2`: `alpha = 170` (`0x005B6244`)
     - `expire_timer <= 0x42` (`<= 66`) and `(expire_timer & 3) >= 2`: `alpha = 50` (`0x005B625B`)
   - `IsExpired` (`0x005B61D3`): returns `has_expire && expire_timer == 0`.
4. **StepAnim (`0x005B6282` — vtable `+0x54`):**
   - Calls `UpdateExpireBlink` (`0x005B6286`); if `IsExpired()` (`0x005B628D`), sets `valid = false` (`vtable+12(0)` at `0x005B629D`).
   - If `sprite_anim_count == 0` (`this[48] == 0`), returns `0` (`0x005B62AA`).
   - If `!IsValid()` (`!sub_58D4DA(this)` at `0x005B62B1`), calls `SetStateAndReset(0)` (`vtable+92(0)` at `0x005B62BF`).
   - If `spawn_delay_ticks != 0` (`this[37]` at `0x005B62C2`): decrements `spawn_delay_ticks`; if still `!= 0` (`0x005B62D5`), returns `4` immediately (`0x005B63A5`); when it reaches `0`, plays SFX `69` (`0x005B62E6`) and continues.
   - If `is_bouncing != 0` (`0x005B62ED`), runs `StepBounce` (`0x005B5D09`) and returns `4` (`0x005B62FA`).
   - If `state == -1` (drop-in arc, `0x005B6307`): when `anim_frame == arc_duration` (`0x005B6316`), calls `SetStateAndReset(0)` (and if `is_animated_template != 0`, sets `anim_frame = rand() % (10 * sprite_anim_count)` at `0x005B6340`), returns `4` (`0x005B6341`).
   - If `!is_animated_template` (`this[56] == 0` at `0x005B634E`): if `anim_counter < 0` (`sub_445516(this + 16) < 0` at `0x005B6398`), resets `anim_counter = 0` (`0x005B639E`) and returns `4`.
   - Else (`is_animated_template != 0`): steps `CGameObject::StepAnim` (`0x0058DF45` at `0x005B6358`); on `2` (`ANIM_END`), toggles `state != 0 -> 0`, or `state == 0 -> 1` with `30%` chance (`rand() % 100 < 30` at `0x005B637B`), returning `v6`.
5. **StepBounce (`0x005B5D09`):**
   - Increments `bounce_tick` (`++this[57]` at `0x005B5D13`) and updates `bounce_phase` (`this[58]`, `0..4`):
     - Phase `0`: if `bounce_tick >= 3` (`0x005B5D6F`), sets `bounce_phase = 1`, `bounce_tick = 0`, calls `vtable+116` (`0x005B5D85`).
     - Phase `1`: if `bounce_tick > 14` (`0x005B5D55`, indices `0..14`), sets `bounce_phase = 3`, `bounce_tick = 0`.
     - Phase `2` (wall-rebound): if `bounce_tick > 11` (`0x005B5D50`, indices `0..11`), sets `bounce_phase = 3`, `bounce_tick = 0`.
     - Phase `3`: if `bounce_tick > 11` (`0x005B5D42`, indices `0..11`), sets `bounce_phase = 4`, `bounce_tick = 0`.
     - Phase `4`: if `bounce_tick > 3` (`0x005B5D3B`, indices `0..3`), resets `bounce_tick = 0` (`0x005B5D64`, stays in phase `4` until landing).
   - Lookup tables (`0x00E2FE4C..0x00E2FFA0` -> `bounce_height_offset = this[63]`, `speed = v4`):
     - Phase `1` (`len=15`): `h = [-33,-33,-33,-33,-33,-33,-33,-33,-33,-33,-32,-30,-27,-23,-18]` (`dword_E2FE4C`), `v4 = [16]*15` (`dword_E2FE88`).
     - Phase `2` (`len=12`): `h = [-35,-55,-70,-80,-85,-80,-75,-70,-60,-45,-30,-18]` (`dword_E2FEC4`), `v4 = [10]*12` (`dword_E2FEF4`).
     - Phase `3` (`len=12`): `h = [-12,-17,-20,-17,-12,-17,-20,-17,-12,-17,-20,-17]` (`dword_E2FF24`), `v4 = [10]*12` (`dword_E2FF54`).
     - Phase `4` (`len=4`): `h = [-12,-17,-20,-17]` (`dword_E2FF84`), `v4 = [10]*4` (`dword_E2FF94`).
   - Horizontal step with map wrap (`0x005B5E22..0x005B5EC1`, direction table `dword_C7B88C` / `dword_C7B890` = `[(-1,0), (0,-1), (1,0), (0,1)]` for `move_dir = 0..3`):
     - `bounce_pos_x += v4 * dir_x`, `bounce_pos_y += v4 * dir_y`; wraps across `[0, 40*cols)` / `[0, 40*rows)` and fires `vtable+120` (X wrap) / `vtable+124` (Y wrap).
     - Calls `SetPos(bounce_pos_x, bounce_pos_y + bounce_height_offset)` (`0x005B5EC4`).
   - **Landing / Wall-stop (`0x005B5EDE..0x005B5FBB`):**
     - Phase `4` completion (`0x005B5EE5..0x005B5F3A`): when `(bounce_pos_y - 39) % 40 == 0 && bounce_pos_x % 40 == 0 && bounce_pos_y / 40 == dest_row && bounce_pos_x / 40 == dest_col`, snaps `SetPos(40 * dest_col, 40 * dest_row + 39)`, sets `spawn_delay_ticks = 0`, `is_bouncing = false`.
     - Phase `1` wall/tile stop (`0x005B5F43..0x005B5FB1`): when `0 <= bounce_pos_x < 40 * map_cols && 0 <= bounce_pos_y < 40 * map_rows`, computes `row = bounce_pos_y / 40`, `col = bounce_pos_x / 40`; if `sub_729B30(map, row, col) != 0` (blocked cell), snaps `bounce_pos_x = 40 * col`, `bounce_pos_y = 40 * row + 39`, sets `pos_y = 40 * row + 9` (`sub_413F32(this + 22, v30 - 30)` at `0x005B5FA5`), and transitions to `bounce_tick = 0`, `bounce_phase = 2` (`0x005B5FAA..B1`).
6. **Parabolic Arc in `Draw` (`0x005B5940`, state == -1, `0x005B599D..0x005B5AD3`):**
   - Uses 32-bit signed integer division (`cdq; idiv` / `cdq; sub eax, edx; sar eax, 1`, truncating toward zero) with `d = arc_duration`, `d2 = d * d`, `half_d = int(d / 2)`, `u = anim_frame - d`, `v4 = u * u`:
     - `x = pos_x + int(v4 * (src_x - pos_x) / d2)`
     - `y = pos_y + int(v4 * (src_y - pos_y) / d2)`
     - `w = int(tpl_w * anim_frame / d)`, `h = int(tpl_h * anim_frame / d)`
     - If `src_x != pos_x || src_y != pos_y`: `y += 4 * int(70 * (anim_frame - half_d) * (anim_frame - half_d) / d2) - 40` (`0x005B5A76..B1`).
     - Draws at `(x - int(w / 2) + 20, y, w, h)` (`0x005B5AC7..D3`).

## Flow / state machine
- **Delay (`spawn_delay_ticks > 0`) -> Arc Drop (`state == -1` over `5` or `15` ticks) / Bounce (`is_bouncing`, phases `0..4`) -> Idle (`state = 0` or `1`) -> Expire Blink (`alpha 255 -> 170 -> 50/170`) -> `valid = false` (`expire_timer == 0`).**

## Enum mappings
- `AssetEnums.EItemCode` (`ITEM_BOMB = 0`, ..., `209` excluded when restricted).
- `GameplayEnums.EItemEffectType` (`ITEM_EFFECT_BOMB_COUNT = 0`, etc.).

## Test vectors (source: code-evidence)
1. **Default Constructor (`0x005B6003`):**
   - `GOItem.new()` -> `alpha == 255`, `slot_id == -1`, `item_code == -1`, `drop_param == -1`, `is_bouncing == false`.
2. **Expire Blink (`0x005B61F3`):**
   - `expire_timer = 170` -> after tick `169 > 166` -> `alpha == 255`.
   - `expire_timer = 100` -> after tick `99` -> `alpha == 170`.
   - `expire_timer = 67` -> after tick `66` (`66 & 3 == 2`) -> `alpha == 50`; next tick `65` (`65 & 3 == 1`) -> `alpha == 170`.
   - `expire_timer = 1` -> after tick `0` -> `is_expired() == true`, `step_anim()` sets `is_valid = false`.
3. **CanSpawnItem (`0x005B617B`):**
   - `is_valid == false` -> returns `true` (even if `item_code == 209`).
   - `is_valid == true, item_code == 209` -> returns `false`.
   - `is_valid == true, item_code == 10` -> returns `true`.
4. **StepAnim Guards (`0x005B6282`):**
   - `!is_valid` with `state == 1`: resets `state == 0`.
   - `spawn_delay_ticks == 3`: tick 1 decrements to `2` and returns `4` immediately (does NOT advance `StepBounce` or arc); tick 3 hits `0` and emits SFX `69`.
   - `is_animated_template == false`: `step_anim()` clamps `anim_counter < 0` to `0` and returns `4`.
5. **StepBounce Phases & Wall Stop (`0x005B5D09`, `0x00E2FE4C..0x00E2FF94`):**
   - Phase `0` for ticks `1, 2`; tick `3` enters phase `1` (`tick=0`, `h=-33`, `speed=16`). After `15` ticks in phase `1` (`tick > 14`), transitions to phase `3`; after `12` ticks in phase `3`, transitions to phase `4` (`len=4`); lands only when `(bounce_pos_x, bounce_pos_y) == (40 * dest_col, 40 * dest_row + 39)` in phase `4`.
   - If `sub_729B30` blocks during phase `1` at `(row=2, col=3)`, snaps `bounce_pos = (120, 119)`, `pos_y = 89`, `bounce_phase = 2`, `bounce_tick = 0`.
6. **Draw Parabolic Arc Integer Truncation (`0x005B5940`):**
   - `pos = (80, 119)`, `src = (120, 159)`, `arc_duration = 5`, `anim_frame = 2`: `u = -3`, `v4 = 9`, `d2 = 25`, `dx_off = int(9 * 40 / 25) = 14`, `dy_off = 14`, `half_d = 2`, `z_arc = 4 * int(70 * 0 / 25) - 40 = -40` -> `y = 119 + 14 - 40 = 93`.

## Functions covered (address list)
- `0x005B6003` `CGOItem::CGOItem` (ctor), `0x005B60E7` `~CGOItem` (dtor)
- `0x005B5C2A` `Init`, `0x005B6578` `Spawn`, `0x005B6436` `BindTemplate`, `0x005B63DE` `BindIcon`, `0x005B617B` `CanSpawnItem`
- `0x005B5940` `Draw` (`vftable+0x1C`), `0x005B6282` `StepAnim` (`vftable+0x54`), `0x005B5D09` `StepBounce`, `0x005B61F3` `UpdateExpireBlink`, `0x005B61D3` `IsExpired`, `0x00729B30` wall check
- `0x00E2FE4C..0x00E2FF94` bounce lookup tables, `0x00C7B88C`/`0x00C7B890` direction vectors
- `0x00C35F64` `??_7CGOItem@@6B@` (vtable)

## UNKNOWN
1. None — `dword_E2FE4C..dword_E2FF94` bounce tables and `dword_C7B88C..dword_C7B890` direction vectors resolved from `.i64`.
2. **R2 `view/` evaluation:** `No` dedicated `view/` adapter required in `SPEC.md` §5 M2 (renders via `GameObjectView` / sprite alpha & scale).
