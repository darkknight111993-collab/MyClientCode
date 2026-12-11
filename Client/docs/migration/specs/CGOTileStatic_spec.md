# `CGOTileStatic`

## Behavior summary
`CGOTileStatic` (`sizeof = 176` bytes / `0xB0` allocated at `0x0072E89D`, vtable `0x00C3726C`, inherits `CGOTileFixed` -> `CGOTile` -> `CGameObject`) is the indestructible static obstacle tile class (`TileInfo` type `1`).
It adds a `TileInfo*` pointer at `this[43]` (`+0xAC`), binds `TileInfo` data (`v9 + 56`) during `InitStatic` (`0x005C1611`), and resets animation state to `0`.

## Class / state (`CGOTileStatic` -> `GOTileStatic` in `Client/sim/tile/go_tile_static.gd`)

Extends `GOTileFixed` (`Client/sim/tile/go_tile_fixed.gd`).
Evidence: Constructor `0x005C157A`, Destructor `0x005C15B4`, Deleting dtor `0x005C15F2`, `InitStatic` `0x005C1611`, vtable `0x00C3726C`.

| Offset | Original Field | Type | Default (`0x005C157A`) | Godot Property | Evidence |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `this+0xAC` (`this[43]`) | `m_pTileInfo` | `TileInfo*` | `0` (`v9 + 56` in `Init`) | `tile_info: Dictionary` | `0x005C1594`, `0x005C1677` |

## Formulas and constants (with addresses)
1. **Constructor (`0x005C157A`):**
   ```c
   CGOTileFixed::CGOTileFixed(this);   // 0x5c158b
   this[43] = 0;                       // 0x5c1594
   *this = &CGOTileStatic::`vftable';  // 0x5c159b (0x00C3726C)
   this[2] = &CGOTileStatic::`vftable';// 0x5c15a1
   ```
2. **InitStatic (`0x005C1611`):**
   ```c
   CGOTileFixed::InitFixed(this, ctx, tpl_name, row, col, param_b, param_a); // 0x5c1631
   // RTTI cast CGameObjectTemplate -> CGOTTile (0x5c165e)
   if (tile_tpl) this[43] = tile_tpl + 56; // 0x5c1677 (TileInfo pointer)
   return SetStateAndReset(0);             // 0x5c1686
   ```

## Flow / state machine
- **Init (`GOTileStatic.new()`):** Calls `GOTileFixed._init()`, sets `tile_info = {}`.
- **Setup (`init_static_tile(ctx, tpl_name, row, col, param_b, param_a, states, p_tile_info)`):** Calls `init_fixed_tile(...)`, stores `tile_info = p_tile_info`, calls `set_state_and_reset(0)`.

## Enum mappings
- `MapEnums.ETileType.TILE_STATIC` (`1`).
- No `ESwitch_*` enums require promotion.

## Test vectors (source: code-evidence)
1. **Default Constructor (`0x005C157A`):**
   - `GOTileStatic.new()` -> `tile_info.is_empty() == true`, `grid_row == -1`, `grid_col == -1`.
2. **InitStatic (`0x005C1611`):**
   - `s.init_static_tile(null, "Tile00_Static/Tree", 2, 5, 0, 0, [], {"tile_type": 1, "width_tiles": 1, "height_tiles": 1})` -> `grid_row == 2`, `grid_col == 5`, `state == 0`, `tile_info["tile_type"] == 1`, `is_valid == true`.

## Functions covered (address list)
- `0x005C157A` `CGOTileStatic::CGOTileStatic` (ctor)
- `0x005C15B4` `CGOTileStatic::~CGOTileStatic` (dtor), `0x005C15F2` `scalar_deleting_dtor`
- `0x005C1611` `CGOTileStatic::InitStatic`
- `0x00C3726C` `??_7CGOTileStatic@@6B@` (vftable — uses `CGOTileFixed::Draw` `0x005BEF4E` and `CGameObject::StepAnim` `0x0058DF45`)

## UNKNOWN
1. None for `CGOTileStatic` itself (all slots beyond `InitStatic` inherit `CGOTileFixed` / `CGameObject`).
2. **R2 `view/` evaluation:** Uses `CGOTileFixed::Draw` (`0x005BEF4E`); `No` dedicated `view/` adapter needed.
