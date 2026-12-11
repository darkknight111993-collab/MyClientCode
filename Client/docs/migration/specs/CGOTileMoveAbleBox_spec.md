# `CGOTileMoveAbleBox`

## Behavior summary
`CGOTileMoveAbleBox` (`sizeof = 236` bytes / `0xEC` inferred from ctor `0x005C07F0` initializing up to `[esi+0E8h]`, primary vtable `0x00C370FC`, secondary vtable `0x00C370F0`, RTTI `.?AVCGOTileMoveAbleBox@@` base class array `0x00CBB0A0` -> **`CGOTile`** -> `CGameObject`) is the pushable/movable destructible box tile in `ca_unpacked.exe.i64`.
Notice that in binary RTTI (`0x00CBB0A0`), `CGOTileMoveAbleBox` inherits `CGOTile` directly (unlike `CGOTileFixedBox` which inherits `CGOTileFixed`). In Godot 4 (`SPEC.md` §5 M1), `GOTileMoveAbleBox` extends `GOTileBoxMovable` (`CGOTileBoxMovable_spec.md`).
It adds grid target coordinates `(target_row, target_col)`, `box_id`, `"TurnBox"` flag, smooth pixel sliding (`+/- 4` px/tick toward `(40 * target_col, 40 * target_row + 39)`), `CGOTilePassable` occlusion checks in `Draw` (`0x005C0C2E`) and `Update` (`0x005C06C2`), hidden-item + x-ray peek (`0x005C0634`), and break/drop handling (`0x005C0D09`).

## Class / state (`CGOTileMoveAbleBox` -> `GOTileMoveAbleBox` in `Client/sim/tile/go_tile_move_able_box.gd`)

Extends `GOTileBoxMovable` (`Client/sim/tile/go_tile_box_movable.gd`; binary RTTI `0x00CBB0A0` extends `CGOTile` directly).
Evidence: Constructor `0x005C07F0` (inside `sub_5C07E8`), Destructor `0x005C0798`, Deleting dtor `0x005C07E8` (`loc_5C0875`), `Init` `0x005C0894`, `SetHiddenItem` `0x005C0985`, `StepAnim` `0x005C0A24`, `SnapOnArrive` `0x005C0B81`, `Draw` `0x005C0C2E`, `IsMaxDamage` `0x005C0CF1`, `Hit` `0x005C0D09`, `SetItemPeek` `0x005C0634`, `ClearItem` `0x005C071D`, `CheckOcclusionAndUpdate` `0x005C06C2`, vtable `0x00C370FC`.

| Offset | Original Field | Type | Default (`0x005C07F0`) | Godot Property | Evidence |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `this+0x9C` (`[39]`) | `m_nBoxId` | `int` | `a8` in `Init` (`-1` pre-init) | `box_id: int` | `0x005C0894`, `0x005C0E6F` |
| `this+0xA0` (`[40]`) | `m_nTargetRow` | `int` | `row` (`a4` in `Init`) | `target_row: int` | `0x005C0894`, `0x005C0ADB` |
| `this+0xA4` (`[41]`) | `m_nTargetCol` | `int` | `col` (`a5` in `Init`) | `target_col: int` | `0x005C0894`, `0x005C0AD8` |
| `this+0xA8` (`[42]`) | `m_bIsTurnBox` | `int` (`bool`) | `0` (`1` if `"TurnBox"`) | `is_turn_box: bool` | `0x005C081F`, `0x005C096C` |
| `this+0xAC` (`[43]`) | `m_nJustSnapped` | `int` | `0` (`1` while moving/snapping, `0` when `dist <= 0`) | `just_snapped: int` | `0x005C0894`, `0x005C0B78`, `0x005C0B87`, `0x005C0B93` |
| `this+0xB0` (`[44]`) | `m_nPrevSnapped` | `int` | `0` (`= [43]` each tick) | `prev_snapped: int` | `0x005C0894`, `0x005C0AAB` |
| `this+0xB4..0xBF` (`+45`) | `m_bTemplateFlag68` | 12-byte obfuscated `SecureBool`/`SecureByte` (`sub_58FDF8` / `sub_414059` / `sub_413F04`) | `0` (`*(uint8*)(tpl + 68)` in `Init`) | `template_flag_68: int` | `0x005C0825`, `0x005C092B`, `0x005C07D2`, `0x0058FDF8`, `0x00414059` |
| `this+0xC0` (`[48]`) | `m_nItemDropSlotId` | `int` | `-1` | `item_drop_slot_id: int` | `0x005C082E`, `0x005C09D0`, `0x005C0743` |
| `this+0xC4` (`[49]`) | `m_nItemTypeId` | `int` | `-1` | `item_type_id: int` | `0x005C0835`, `0x005C09CA`, `0x005C074A` |
| `this+0xC8` (`[50]`) | `m_bPeekVisible` | `int` (`bool`) | `0` | `peek_visible: bool` | `0x005C0842`, `0x005C065E` |
| `this+0xCC` (`[51]`) | `m_bBroken` | `int` (`bool`) | `0` | `broken: bool` | `0x005C0848`, `0x005C0D6C` |
| `this+0xD0` (`[52]`) | `m_nPeekAlphaStep` | `int` (`0..16`) | `0` | `peek_alpha_step: int` | `0x005C084E`, `0x005C0BA5` |
| `this+0xD4` (`[53]`) | `m_nPeekPhase` | `int` (`0/1/2`) | `0` | `peek_phase: int` | `0x005C0854`, `0x005C0664` |
| `this+0xD8..0xE4` (`+54`) | `m_nDamageCount` | obf `int` | `0` (`>= 1` in `Init`) | `damage_count: int` | `0x005C085A`, `0x005C0894` |
| `this+0xE4` (`[57]`) | `m_nBreakTimer` | `int` | `-1` | `break_timer: int` | `0x005C0894`, `0x005C0A36` |
| `this+0xE8` (`[58]`) | `m_pItemPreviewIcon` | `int` / sprite | `0` | `item_preview_icon_id: int` | `0x005C0863`, `0x005C0A06` |

## Formulas and constants (with addresses)
1. **Init (`0x005C0894(this, ctx, tpl_name, row, col, param_b, param_a, box_id)`):**
   - Calls `CGOTile::InitFromMap` (`0x005BED20`), sets `break_timer = -1`, `box_id = a8`, `target_row = row`, `target_col = col`, `just_snapped = 0`, `prev_snapped = 0`.
   - Reads `CGOTTile`: copies `*(uint8*)(tpl + 68)` into 12-byte obfuscated `SecureBool`/`SecureByte` at `this+45` (`sub_414059(this + 45, v10[68])` at `0x005C092B`; initialized by `sub_58FDF8(this + 45, 0)` at `0x005C0825` and destroyed by `sub_413F04(this + 45)` at `0x005C07D2`), and `*(DWORD*)(tpl + 60)` -> `damage_count` (defaults to `1` if `0`).
   - Calls `SetStateAndReset(1)`. If `strstr(tpl_name, "TurnBox")`, sets `is_turn_box = true` (`0x005C096C`).
2. **StepAnim & Sliding (`0x005C0A24`, `0x005C0B81` — vtable `+0x54`):**
   - Calls `v22 = CGameObject::StepAnim(this)` (`0x005C0A33`).
   - Countdown if `break_timer >= 0`:
     - `break_timer == 14`: `SetStateAndReset(sub_5C0753(GetState()))`.
     - `break_timer == 0`: `SetStateAndReset(max(1 - 2 * damage_count + GetTemplateStateCount(), 1))`.
     - Decrements `break_timer`.
   - Sets `prev_snapped = just_snapped` (`0x005C0AAB`).
   - If `GetState() < 1`: if `GetState() == 0 && v22 == 2`, calls `sub_729573(map, target_row, target_col)`, `SetValid(0)` (`0x005C0C1C..0x005C0C27`), and returns `2`; otherwise returns `v22`.
   - Else (`GetState() >= 1`), slide toward `(tx = 40 * target_col, ty = 40 * target_row + 39)`:
     - `dist = abs(tx - pos_x) + abs(ty - pos_y)` (`0x005C0AF0..0x005C0B06`).
     - If `dist > 4`:
       - If `tx != pos_x`: `pos_x += (tx < pos_x) ? -4 : +4` (`0x005C0B1A..0x005C0B3A`).
       - Else if `ty != pos_y`: `pos_y += (ty < pos_y) ? -4 : +4` (`0x005C0B4C..0x005C0B6F`).
       - Jumps (`0x005C0B78 -> 0x005C0B87`) and sets `just_snapped = 1` (`this[43] = 1`).
     - Else if `1 <= dist <= 4`: calls `SetPos(tx, ty)` (`vtable+104` at `0x005C0B84`) and sets `just_snapped = 1` (`0x005C0B87`).
     - Else (`dist <= 0`, `0x005C0B7C -> 0x005C0B93`): clears `just_snapped = 0` (`this[43] = 0`).
     - In all cases with `GetState() >= 1`, runs `0x005C0B9A..0x005C0BED`:
       - If `peek_phase == 1`: if `peek_alpha_step >= 16`, sets `peek_visible = 0, peek_phase = 2` and returns `4`; else `peek_alpha_step += 1` and returns `4`.
       - Else if `peek_phase == 2`: decrements `peek_alpha_step`; if `peek_alpha_step > 0` returns `4`; else sets `peek_phase = 0, peek_alpha_step = 0` and returns `4`.
       - Else (`peek_phase == 0`): returns `v22` (`CGameObject::StepAnim` result).
   - **SetItemPeek (`0x005C0634(show)`) & ClearItem (`0x005C071D()`):**
     - `SetItemPeek`: requires `item_preview_icon_id != 0 && GetState() != 0 && !broken`; if `show != 0` -> `peek_visible = 1, peek_phase = 1`, else `peek_visible = 0, peek_phase = 2`.
     - `ClearItem`: if `item_drop_slot_id > -1` (`this[48] > -1`), notifies item manager `sub_89B014(mgr, this[48], -1)` and resets `this[48] = -1` (`item_drop_slot_id`), `this[49] = -1` (`item_type_id`).
3. **Hit / Break (`0x005C0D09(this, int immediate_break)`):**
   - Decrements `damage_count` (or sets `0` if `immediate_break != 0`). If `damage_count != 0`, sets `break_timer = 14`, returns `0`.
   - When `damage_count == 0`: sets `peek_phase = 0`, `broken = true`, clears box block grid `sub_72991D(map, target_row, target_col, 0)`, sets `state = 0`, `break_timer = -1`, spawns hidden item (`sub_5B6578`), updates ground shading (`sub_72B498`), notifies `sub_706FC0(..., target_row, target_col, box_id)` (`0x005C0E6F`), returns `1`.
4. **Occlusion Checks (`0x005C0C2E` Draw, `0x005C06C2` vtable `+0x40`):**
   - `Draw` (`0x005C0C2E`) checks `p_pass = sub_7293B4(map, target_row, target_col)` (`CGOTilePassable*`): if `!is_turn_box && p_pass != null && p_pass.is_valid()`, suppresses drawing/rendering (`0x005C0C68`).
   - `vtable+0x40` (`0x005C06C2(this, a2)`): checks `p_pass = sub_7293B4(map, target_row, target_col)` (`this[40], this[41]`): if `!p_pass || !p_pass.is_valid()`, delegates to `sub_58DCBC(this, a2)` (`0x005C06FA`); otherwise skips (`0x005C06F3`).
5. **Push Trigger Context (`0x00702BB3`, `0x00702DE4`):**
   - Movable box at `(row, col)` is pushable when `pos_x == 40 * col && pos_y == 40 * row + 39` (`0x00702CB3..D8`); slide destination computed by `sub_72EE99`, or sends packet `115` (`0x00702EB1`) on blocked push (`sub_7299A8`).

## Flow / state machine
- **Sliding:** `ALIGNED (pos == (40*col, 40*row+39))` -> on push target change `(target_row, target_col)`, `StepAnim` steps `4 px/tick` along X then Y with `just_snapped = 1` (`0x005C0B78 -> 0x005C0B87`) while `dist > 4`, snaps via `SetPos` (`0x005C0B84`) with `just_snapped = 1` when `1 <= dist <= 4`, and clears `just_snapped = 0` only when `dist <= 0` (`0x005C0B7C -> 0x005C0B93`).
- **Breaking:** Same `damage_count` + `14`-tick `break_timer` state machine as `CGOTileFixedBox`, emitting `box_id` (`this[39]`) to `sub_706FC0` (`0x005C0E6F`).

## Enum mappings
- `MapEnums.ETileType.TILE_BOX` (`2`).
- `MapEnums.EBoxMovability.BOX_MOVABLE` (`1`).

## Test vectors (source: code-evidence)
1. **Init & TurnBox Flag (`0x005C0894`):**
   - `m.init_move_able_box(null, "Tile/TurnBox01", 2, 3, 0, 0, 7)` -> `box_id == 7`, `target_row == 2`, `target_col == 3`, `is_turn_box == true`, `state == 1`, `break_timer == -1`.
2. **Slide Movement (`0x005C0A24`, `0x005C0B81`):**
   - Starting at `(px_x = 120, px_y = 119)` (`row=2, col=3`) and changing `target_col = 4` (`tx = 160, ty = 119`, `dist = 40`):
     - Tick 1: `dist = 40 > 4` -> `px_x = 124`, `just_snapped == 1` (`0x005C0B78 -> 0x005C0B87`; returns `v22` when `peek_phase == 0`).
     - After 9 ticks (`px_x = 156`, `dist = 4 <= 4`): `1 <= dist <= 4` snaps `px_x = 160, px_y = 119`, `just_snapped == 1` (`0x005C0B87`).
     - Next tick at `(160, 119)` (`dist = 0 <= 0`): `just_snapped == 0` (`0x005C0B7C -> 0x005C0B93`).
   - **Peek Phase Return Value (`0x005C0B81`):** With `state >= 1` and `peek_phase == 1` (or `2`), `step_anim()` returns `4`; when `peek_phase == 0`, returns base `CGameObject::StepAnim` result.
   - **ClearItem (`0x005C071D`):** With `item_drop_slot_id == 5, item_type_id == 3`, `clear_item()` notifies slot `5` and sets `item_drop_slot_id == -1, item_type_id == -1`.
3. **Passable Occlusion (`0x005C0C2E`):**
   - When `is_turn_box == false` and valid `GOTilePassable` occupies `(target_row, target_col)`, `is_occluded_by_passable()` returns `true`; when `is_turn_box == true`, returns `false`.

## Functions covered (address list)
- `0x005C07F0` (`0x005C07E8` chunk) `CGOTileMoveAbleBox::CGOTileMoveAbleBox` (ctor)
- `0x005C0798` `CGOTileMoveAbleBox::~CGOTileMoveAbleBox` (dtor), `0x005C07E8` (`loc_5C0875`) deleting dtor
- `0x005C0894` `CGOTileMoveAbleBox::Init` (`vftable+0x84`)
- `0x005C0985` `CGOTileMoveAbleBox::SetHiddenItem`, `0x005C0634` `SetItemPeek`, `0x005C071D` `ClearItem`, `0x005C06C2` `vftable+0x40`
- `0x005C0A24` `CGOTileMoveAbleBox::StepAnim` (`vftable+0x54`), `0x005C0B81` `SnapOnArrive`, `0x005C0753` `NextHitState`
- `0x005C0C2E` `CGOTileMoveAbleBox::Draw` (`vftable+0x1C`)
- `0x005C0CF1` `CGOTileMoveAbleBox::IsMaxDamage`, `0x005C0D09` `CGOTileMoveAbleBox::Hit`
- `0x00C370FC` `??_7CGOTileMoveAbleBox@@6B@` (vftable)
- Callers: `0x0071FBFD`, `0x00702BB3`, `0x00702DE4`, `0x00731BAF`, `0x00731CE4`, `0x00729F44`, `0x0072AC12`, `0x005A77B0`

## UNKNOWN
1. **UNKNOWN:** Direct constructor call site in map loader (binary `0x005C07F0` is inside `sub_5C07E8` and its vector/array slot `this+21667` in `CMap` is populated via a factory outside `0x0072E66B`..`0x0072EA92`).
2. **R2 `view/` evaluation:** `No` dedicated `view/` adapter needed (`Draw` `0x005C0C2E` uses standard tile sprite + peek icon overlay gated by `is_occluded_by_passable`).
