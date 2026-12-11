# `CGOTileBoxFixed` (Binary `CGOTileFixedBox`)

## Behavior summary
`CGOTileBoxFixed` is the synthetic/inferred registry name in `Client/Assets/ca_class_registry_traced.json` (`0x00977FFB`, `confidence: "inferred"`) for the real binary class **`CGOTileFixedBox`** (`sizeof = 244` bytes / `0xF4` allocated at `0x007F1D23`, primary vtable `0x00C36C04`, secondary vtable `0x00C36BF8`, RTTI `.?AVCGOTileFixedBox@@` base class array `0x00CBAD78` -> `CGOTileFixed` -> `CGOTile` -> `CGameObject`).
`CGOTileFixedBox` represents destructible fixed-grid obstacle boxes: it tracks hit points (`damage_count`), an optional hidden item (`item_drop_slot_id`, `item_type_id`), an x-ray peek icon (`0x005BF104`), multi-hit break animation (`0x005BF5BD`), item spawning on destruction (`0x005BF711`), and map block/spawn-table updates.

## Class / state (`CGOTileBoxFixed` -> `GOTileBoxFixed` in `Client/sim/tile/go_tile_box_fixed.gd`)

Extends `GOTileBox` (`Client/sim/tile/go_tile_box.gd`; in binary RTTI `0x00CBAD78`, `CGOTileFixedBox` extends `CGOTileFixed` directly).
Evidence: Constructor `0x005BF25F`, Destructor `0x005BF1F8`, Deleting dtor `0x005BF2F5`, `Draw` `0x005BF314`, `Init` `0x005BF3C0`, `SetHiddenItem` `0x005BF485` / `0x005BF524`, `StepAnim` `0x005BF5BD`, `IsMaxDamage` `0x005BF6F9`, `Hit` `0x005BF711`, `SetItemPeek` `0x005BF104`, `ClearItem` `0x005BF16B`, vtable `0x00C36C04`.

| Offset | Original Field | Type | Default (`0x005BF25F`) | Godot Property | Evidence |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `this+0xAC` (`[43]`) | `m_nItemDropSlotId` | `int` | `-1` | `item_drop_slot_id: int` | `0x005BF27A`, `0x005BF4D0` |
| `this+0xB0` (`[44]`) | `m_nItemTypeId` | `int` | `-1` | `item_type_id: int` | `0x005BF281`, `0x005BF4CA` |
| `this+0xB4` (`[45]`) | `m_bPeekVisible` | `int` (`bool`) | `0` | `peek_visible: bool` | `0x005BF29C`, `0x005BF12E` |
| `this+0xB8` (`[46]`) | `m_bBroken` | `int` (`bool`) | `0` | `broken: bool` | `0x005BF2A2`, `0x005BF774` |
| `this+0xBC` (`[47]`) | `m_nPeekAlphaStep` | `int` (`0..16`) | `0` | `peek_alpha_step: int` | `0x005BF2A8`, `0x005BF6B4` |
| `this+0xC0` (`[48]`) | `m_nPeekPhase` | `int` (`0=idle,1=show,2=hide`) | `0` | `peek_phase: int` | `0x005BF2AE`, `0x005BF134` |
| `this+0xC4..0xD0` (`+49`) | `m_nDamageCount` | obf `int` | `0` (`>= 1` after `0x005BF3C0`) | `damage_count: int` | `0x005BF2B4`, `0x005BF46F` |
| `this+0xD0` (`[52]`) | `m_nBreakTimer` | `int` | `-1` | `break_timer: int` | `0x005BF3E5`, `0x005BF5CE` |
| `this+0xD4..0xDF` (`+53`) | `m_bTemplateFlag68` | 12-byte obfuscated `SecureBool`/`SecureByte` (`sub_58FDF8` / `sub_414059` / `sub_413F04`) | `0` (`*(uint8*)(tpl + 68)` in `0x005BF3C0`) | `template_flag_68: int` | `0x005BF2C4`, `0x005BF445`, `0x005BF232`, `0x0058FDF8`, `0x00414059` |
| `this+0xE0..0xEC` (`+56`) | `m_nDropTriggerFlag` | obf `int` | `0` (`tpl[69]` in `0x005BF3C0`) | `drop_trigger_flag: int` | `0x005BF2D4`, `0x005BF435` |
| `this+0xEC` (`[59]`) | `m_pItemPreviewIcon` | `int` / sprite | `0` | `item_preview_icon_id: int` | `0x005BF2DD`, `0x005BF506` |
| `this+0xF0` (`[60]`) | `m_nReserved` | `int` | `0` | *(unused)* | `0x005BF2E3` |

## Formulas and constants (with addresses)
1. **Init (`0x005BF3C0(this, a2..a7)` — vtable `+0x84`):**
   - Calls `CGOTileFixed::InitFixed` (`0x005BEE9E`), sets `this[52] = -1`.
   - RTTI casts template to `CGOTTile`; copies `*(uint8*)(tpl + 69)` -> `this+56` (`sub_413F32`), `*(uint8*)(tpl + 68)` -> `this+53` (12-byte obfuscated `SecureBool`/`SecureByte` initialized via `sub_58FDF8(this + 53, 0)` in ctor `0x005BF2C4`, written via `sub_414059(this + 53, v9[68])` at `0x005BF445`, destroyed via `sub_413F04(this + 53)` at `0x005BF232`), `*(DWORD*)(tpl + 60)` -> `this+49` (`damage_count`); if `damage_count == 0`, defaults to `1` (`0x005BF46F`).
   - Calls `SetStateAndReset(1)` (`0x005BF47D`).
2. **Hit / Break (`0x005BF711(this, int immediate_break)`):**
   - If `immediate_break != 0`: sets `damage_count = 0` (`0x005BF72D`).
   - Else if `!IsMaxDamage(this)` (`damage_count < 255` at `0x005BF6F9`): decrements `damage_count` (`sub_441CA2(this + 49)` at `0x005BF743`).
   - If `damage_count != 0`: sets `break_timer = 14` (`0x005BF757`) and returns `0` (box damaged, not destroyed).
   - If `damage_count == 0`:
     - Sets `this[48] = 0`, `this[46] = 1` (`broken = true`), clears box block grid `sub_72991D(map, row, col, 0)` (`0x005BF795`), sets state `0` (`0x005BF79F`), sets `break_timer = -1` (`0x005BF7B4`).
     - If item manager valid for `item_drop_slot_id` (`sub_89AF95`) and `item_type_id` spawnable (`sub_5B617B`), spawns item via `sub_5B6578(tile_cell, stage, item_drop_slot_id, item_type_id, sub_5C55E2(tpl, state), -1, -1, -1)` (`0x005BF828`).
     - Updates ground/tile shading `sub_72B498(map, row, col)` and triggers `sub_706FC0` (`0x005BF867`), returns `1`.
3. **StepAnim (`0x005BF5BD` — vtable `+0x54`):**
   - Calls `v12 = CGOTileFixed::StepAnimWithCounter(this)` (`0x005BF5CB`).
   - If `break_timer >= 0`:
     - `break_timer == 14`: `SetStateAndReset(sub_5BF1B3(GetState()))`.
     - `break_timer == 0`: `SetStateAndReset(max(1 - 2 * damage_count + GetTemplateStateCount(), 1))`.
     - Decrements `break_timer`.
   - If `GetState() == 0 && v12 == 2`: calls `sub_729573(map, row, col)`, sets `valid = false` (`vtable+0x0C(0)` at `0x005BF67C`), if `drop_trigger_flag != 0` calls `sub_7322B5(map, row, col, 0, -1)` (`0x005BF6A0`), returns `2`.
   - Else updates x-ray peek phase (`phase 1`: `step++` up to `16` -> `this[45]=0, phase=2`; `phase 2`: `step--` down to `0` -> `phase=0`), returns `4`.
4. **SetItemPeek (`0x005BF104`) & ClearItem (`0x005BF16B`):**
   - `SetItemPeek(show)`: requires `item_preview_icon_id != 0 && GetState() != 0 && !broken`; if `show` -> `peek_visible = 1, peek_phase = 1`, else `peek_visible = 0, peek_phase = 2`.
   - `ClearItem()`: if `item_drop_slot_id > -1`, notifies item table `sub_89B014(mgr, slot_id, -1)` and resets `slot_id = -1, item_type_id = -1`.

## Flow / state machine
- **Damage lifecycle:** `INTACT (state = 1, damage_count >= 1)` -> `Hit(false)` decrements `damage_count`:
  - `damage_count > 0` -> `break_timer = 14` -> intermediate cracked states via `StepAnim` (`break_timer 14 -> 0`).
  - `damage_count == 0` -> `BROKEN` (`broken = true`, `state = 0`, block cleared, item spawned) -> `StepAnim` waits `v12 == 2` (`ANIM_END`) -> `sub_729573` + `valid = false`.

## Enum mappings
- `MapEnums.ETileType.TILE_BOX` (`2`).
- `MapEnums.EBoxMovability.BOX_FIXED` (`0`).

## Test vectors (source: code-evidence)
1. **Init & Hit (`0x005BF3C0`, `0x005BF711`):**
   - `hp = 2`: `hit(false)` -> `damage_count == 1`, `break_timer == 14`, returns `0` (`broken == false`).
   - Second `hit(false)` -> `damage_count == 0`, `broken == true`, `state == 0`, `break_timer == -1`, returns `1`.
2. **Immediate Break (`0x005BF72D`):**
   - `hp = 3`: `hit(true)` -> `damage_count == 0`, `broken == true`, returns `1`.
3. **Peek Visibility (`0x005BF104`, `0x005BF6A9`):**
   - With `item_preview_icon_id != 0, state == 1, broken == false`: `set_item_peek(true)` -> `peek_visible == true, peek_phase == 1`; after 16 `step_anim()` ticks `peek_alpha_step == 16`, then flips `peek_visible == false, peek_phase == 2`; after 16 more ticks `peek_alpha_step == 0, peek_phase == 0`.

## Functions covered (address list)
- `0x005BF25F` `CGOTileFixedBox::CGOTileFixedBox` (ctor)
- `0x005BF1F8` `CGOTileFixedBox::~CGOTileFixedBox` (dtor), `0x005BF2F5` deleting dtor
- `0x005BF314` `CGOTileFixedBox::Draw` (`vftable+0x1C`)
- `0x005BF3C0` `CGOTileFixedBox::Init` (`vftable+0x84`)
- `0x005BF485` / `0x005BF524` `CGOTileFixedBox::SetHiddenItem`
- `0x005BF5BD` `CGOTileFixedBox::StepAnim` (`vftable+0x54`)
- `0x005BF6F9` `CGOTileFixedBox::IsMaxDamage`, `0x005BF711` `CGOTileFixedBox::Hit`
- `0x005BF104` `CGOTileFixedBox::SetItemPeek`, `0x005BF16B` `CGOTileFixedBox::ClearItem`, `0x005BF1B3` `NextHitState`
- `0x007F1C8B` Dynamic box/static spawner, `0x00702688` / `0x0072AC12` / `0x0073190D` / `0x00731CE4` callers

## UNKNOWN
1. **UNKNOWN:** Exact item-type mapping/semantics inside `sub_5C55E2(tpl, state)` (`0x005BF80D`) and `sub_7322B5(map, row, col, 0, -1)` (`0x005BF6A0`) triggered when `drop_trigger_flag != 0` on break completion (`0x005BF685`).
2. **R2 `view/` evaluation:** `No` dedicated `view/` adapter needed (`0x005BF314` draws base tile sprite + peek icon alpha `min(peek_alpha_step, 16)`).
