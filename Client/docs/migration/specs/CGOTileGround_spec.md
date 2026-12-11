# `CGOTileGround`

## Behavior summary
`CGOTileGround` (`sizeof = 236` bytes / `0xEC` allocated at `0x0072EA57`, vtable `0x00C36F94`, inherits **`CGOTile`** directly at `0x005C00A6`) represents walkable ground tiles (`TileInfo` type `0`), including ground trap/effect overlays (`1=BondGround`, `2=Ice/Trap2`, `3=BananaGround`, `4=PushpinGround`, `5..6=SpecialGround`).
Note an important binary detail: although registry metadata listed `CGOTileFixed` as base, `0x005C0095` (`CGOTileGround` ctor) and `0x005BFE3A` (`CGOTileGround` dtor) directly call `CGOTile` (`0x005BEC86` / `0x005BECC0`)!

## Class / state (`CGOTileGround` -> `GOTileGround` in `Client/sim/tile/go_tile_ground.gd`)

Extends `GOTile` (`Client/sim/tile/go_tile.gd`).
Evidence: Constructor `0x005C0095`, Destructor `0x005BFE3A`, Deleting dtor `0x005C0119`, `Draw` `0x005BFC2F`, `DrawOverlay` `0x005BFC38`, `ApplyItemTrap` `0x005BFE98`, `SetOverlayEffect` `0x005C0138`, `ClearOverlay` `0x005C01FD`, `InitGround` `0x005C02AA`.
*(Note: `0x005C0634`, `0x005C06C2`, and `0x005C071D` belong to `CGOTileMoveAbleBox`, NOT `CGOTileGround`.)*

| Offset | Original Field | Type | Default (`0x005C0095`) | Godot Property | Evidence |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `this+0x9C` (`this[39]`) | `m_nGridRow` | `int32_t` | `-1` | `grid_row: int` | `0x005C00BD`, `0x005C036C` |
| `this+0xA0` (`this[40]`) | `m_nGridCol` | `int32_t` | `-1` | `grid_col: int` | `0x005C00C4`, `0x005C0373` |
| `this+0xA4` (`this[41]`) | `m_nGroundFlag0` | `int32_t` | `TileInfo+0x04` (`0` if `==0`) | `tile_info_flag0: int` | `0x005C030F`, `0x005C0357` |
| `this+0xA8` (`this[42]`) | `m_nGroundFlag1` | `int32_t` | `TileInfo+0x08` (`0` if `flag0==0`) | `tile_info_flag1: int` | `0x005C0318`, `0x005C0366` |
| `this+0xAC` (`this[43]`) | `m_nGroundFlag2` | `int32_t` | `TileInfo+0x0C` (`-1` if `flag0==0`) | `tile_info_flag2: int` | `0x005C0321`, `0x005C035F` |
| `this+0xB0` (`this[44]`) | `m_bIsSingleStaticFrame` | `int32_t` (`bool`) | `0` (computed in `InitGround`) | `is_single_static_frame: bool` | `0x005C00D2`, `0x005C03B3` |
| `this+0xB4` (`this[45]`) | `m_pOverlaySprite` | `void*` | `0` (`Item/*Ground` sprite) | `overlay_sprite_name: String` | `0x005C00D8`, `0x005BFFC3` |
| `this+0xB8` (`this[46]`) | `m_bHasOverlay` | `int32_t` (`bool`) | `0` | `has_overlay: bool` | `0x005C00DE`, `0x005C0162` |
| `this+0xBC` (`this[47]`) | `m_bOverlayActive` | `int32_t` (`bool`) | `0` (`1` when `trap_type==2`) | `overlay_active: bool` | `0x005C00E4`, `0x005BFF09` |
| `this+0xC0` (`this[48]`) | `m_nOverlayType` | `int32_t` | `0` (`1..6`) | `overlay_type: int` | `0x005C00EA`, `0x005BFEAF`, `0x005C020B` |
| `this+0xC4` (`this[49]`) | `m_nOverlayOwnerSlot` | `int32_t` | `0` (`a4` in `ApplyItemTrap`) | `overlay_owner_slot: int` | `0x005C00F0`, `0x005BFEBC` |
| `this+0xC8..0xD4` (`this[50..53]`) | `m_nSubFlags0..3` | `int32_t[4]` | `0` (`TileInfo+0x14..+0x20`) | `tile_sub_flags: Array[int]` | `0x005C00F6..0x005C0102`, `0x005C032A..46` |
| `this+0xDC` (`this[55]`) | `m_wTileExtra` | `int16_t` | `TileInfo+0x2A` (`*(i16*)(v9+98)`) | `tile_extra_s16: int` | `0x005C0350` |
| `this+0xE0` (`this[56]`) | `m_extraContainer` | `12 bytes` | `sub_4A3C82(..., 0)` | `overlay_sub_state: int` | `0x005C0108`, `0x005C0168` |

## Formulas and constants (with addresses)
1. **Trap Overlay Placement (`0x005BFE98` `ApplyItemTrap(trap_type, a3, owner_slot, variant)`):**
   - Sets `overlay_type = trap_type`, `has_overlay = true`, `overlay_owner_slot = owner_slot`.
   - `trap_type == 1`: plays SFX `167`, binds `"Item/BondGround"` (`0x005BFFAA..C3`).
   - `trap_type == 2`: sets `overlay_active = true`, plays SFX `172`, spawns ground trap effect (`0x005BFCA5`/`0x005BFCD8`) at `GetPos()` (`0x005BFF09..99`).
   - `trap_type == 3`: plays SFX `166`, binds `"Item/BananaGround"` (`0x005BFEF3..FB`).
   - `trap_type == 4`: binds `"Item/PushpinGround"` (`0x005BFEDA`).
2. **Special Overlay (`0x005C0138` `SetOverlayEffect(type, sub_state, variant)`):**
   - Clears `overlay_owner_slot = 0`, sets `overlay_type = type`, `has_overlay = true`, `overlay_sub_state = sub_state`.
   - For `type in [5, 6]`, spawns effect (`0x005BFD47` if `variant == 1` else `0x005BFD7A`) at `GetPos()`.
3. **Clear Overlay (`0x005C01FD(force_clear)`):**
   - If `overlay_type == 1`: spawns cleanup effect (`0x0057ECF6`) at `GetPos()`, clears `this[45]` (`overlay_sprite_name`), `this[46]` (`has_overlay`), `this[47]` (`overlay_active`), `this[49]` (`overlay_owner_slot`), and `this+56` (`overlay_sub_state`, `sub_44AD23`).
   - Otherwise, clears those same fields (`this[45..47]`, `this[49]`, `this+56`) unless `(overlay_type == 5 || overlay_type == 6) && force_clear != 0`.
   - **Important:** `ClearOverlay` (`0x005C027C..9D`) leaves `this[48]` (`overlay_type`) untouched!
4. **InitGround (`0x005C02AA`):**
   - Calls `CGOTile::InitFromMap`, copies `TileInfo` fields (`+0x04..+0x2A`), sets `grid_row = -1`, `grid_col = -1`, `SetStateAndReset(0)`, computes `is_single_static_frame = (state_count == 1 && frame_count(0) <= 1)` (`0x005C03B3`), and calls `SetValid(1)` (`0x005C03C6`).

## Flow / state machine
- **Init:** Calls `GOTile._init()`, resets `grid_row = -1`, `grid_col = -1`, `has_overlay = false`, `overlay_active = false`, `overlay_type = 0`.
- **Trap Lifecycle:** `apply_item_trap(...)` -> `has_overlay = true`, emits sound ID (`167`/`172`/`166`) & overlay asset name (`Item/BondGround`, `Item/BananaGround`, `Item/PushpinGround`) -> `clear_overlay(force)` resets state.

## Enum mappings
- `MapEnums.ETileType.TILE_GROUND` (`0`).
- Sound IDs `166`, `167`, `172` (emitted as raw `SoundTable` IDs; `AssetEnums.ESoundId` only covers `0..142`).
- No `ESwitch_*` enums require promotion.

## Test vectors (source: code-evidence)
1. **Default Constructor (`0x005C0095`):**
   - `GOTileGround.new()` -> `grid_row == -1`, `grid_col == -1`, `has_overlay == false`, `overlay_type == 0`.
2. **Apply Trap Types (`0x005BFE98`):**
   - `g.apply_item_trap(1, 0, 2, 0)` -> `has_overlay == true`, `overlay_type == 1`, `overlay_owner_slot == 2`, `overlay_sprite_name == "Item/BondGround"`, emitted SFX includes `167`.
   - `g.apply_item_trap(3, 0, 1, 0)` -> `overlay_sprite_name == "Item/BananaGround"`, emitted SFX includes `166`.
   - `g.apply_item_trap(2, 0, 0, 1)` -> `overlay_active == true`, emitted SFX includes `172`.
3. **Clear Overlay Guard (`0x005C01FD`):**
   - `g.set_overlay_effect(5, 3, 1); g.clear_overlay(true)` -> `has_overlay == true`, `overlay_type == 5` (preserved when `type in [5,6]` and `force_clear` is true).
   - `g.clear_overlay(false)` -> `has_overlay == false`, `overlay_active == false`, `overlay_owner_slot == 0`, and `overlay_type` remains `5` (untouched by `0x005C01FD`).

## Functions covered (address list)
- `0x005C0095` `CGOTileGround::CGOTileGround` (ctor)
- `0x005BFE3A` `CGOTileGround::~CGOTileGround` (dtor), `0x005C0119` `scalar_deleting_dtor`
- `0x005BFC2F` `CGOTileGround::Draw` (`vftable+0x1C` -> `0x0058DA94`)
- `0x005BFC38` `CGOTileGround::DrawOverlay`
- `0x005BFE98` `CGOTileGround::ApplyItemTrap`
- `0x005C0138` `CGOTileGround::SetOverlayEffect`
- `0x005C01FD` `CGOTileGround::ClearOverlay`
- `0x005C02AA` `CGOTileGround::InitGround`

## UNKNOWN
1. `sub_5C02AA` resets `this[39] = -1, this[40] = -1` (`0x005C036C..73`) after `sub_5BED20`; callers (`CMap`) appear to assign grid coords directly or via helper not in `0x005BFC2F..0x005C0420`.
2. Exact semantics of `this[56]` (`sub_4A3C82` / `sub_44AD23` 12-byte wrapper, likely a `SecureInt`) and `trap_type` `5`/`6` names (`sub_5BFD47` / `sub_5BFD7A` uninspected FX classes).
3. **R2 `view/` evaluation:** `0x005BFC2F` delegates straight to `CGameObject::Draw` (`0x0058DA94`), and trap sprites are standard `ObjectTable` entries (`Item/BondGround`, etc.) rendered via `GameObjectView`. `No` dedicated `view/` adapter needed.
