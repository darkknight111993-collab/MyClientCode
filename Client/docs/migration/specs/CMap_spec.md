# `CMap` (`TileGrid`)

## Behavior summary
`CMap` manages the 2D tile grid (`cols x rows`, typically `15 x 13` in `map.json`, backed by fixed `101`-column row-major arrays in the original binary), `40 x 40` pixel cell coordinate conversions, `TileInfo` 52-byte tile classification (`TILE_GROUND=0`, `TILE_STATIC=1`, `TILE_BOX=2`, `TILE_PASSABLE=3`, `TILE_DECORATOR=4`), and walkability / collision / box queries.

## Class / state (`CMap` -> `TileGrid` in `Client/sim/tile_grid.gd`)

Evidence: `0x00726BBD` (`IsInBounds`), `0x00726BFB` (`ClampGridCoord`), `0x00726BA7` (`GetCols`), `0x00726BB2` (`GetRows`), `0x00729890` (`IsStaticBlocked`), `0x00729B30` (`IsBoxBlocked`), `0x007293B4` (`GetPassableTile`), `0x0072C18E` (`IsBlocked`).

| Offset / Stride | Original Layer | Type | Godot Property | Evidence |
| :--- | :--- | :--- | :--- | :--- |
| `this + dword_8F4800` | `m_nCols` | `SecureInt` (`int32`) | `cols: int` | `0x00726BA7` (`GetCols`) |
| `this + dword_8F480C` | `m_nRows` | `SecureInt` (`int32`) | `rows: int` | `0x00726BB2` (`GetRows`) |
| `1212 * row + 12 * col` (`+dword_8F4944`) | `m_staticBlockGrid` | `SecureInt[101]` | `tile_types` (`TILE_STATIC`) | `0x00729890` |
| `1212 * row + 12 * col` (`+sub_93059C`) | `m_boxBlockGrid` | `SecureInt[101]` | `tile_types` (`TILE_BOX`) | `0x00729B30` |
| `101 * row + col + 11466` | `m_tileObjGrid` | `CGOTileFixed*[101]` | `object_ids` / `ground_ids` | `0x007293B4`, `0x007292F3` |

### `TileInfo` 52-byte Hex Record (`Client/Assets/fx/TileInfo/TileInfoList/data.xml`)
- `u32@0`: `tile_type` (`MapEnums.ETileType`: `0=TILE_GROUND`, `1=TILE_STATIC`, `2=TILE_BOX`, `3=TILE_PASSABLE`, `4=TILE_DECORATOR`)
- `u32@4`: `width_tiles` (used when `TILE_STATIC`, e.g. `1` or `3`)
- `u32@8`: `height_tiles` (for `TILE_STATIC`) or `movable` (`1` = `BOX_MOVABLE`, `0` = `BOX_FIXED` for `TILE_BOX`, e.g. `Tile00_Box/BoxGray`)

## Formulas and constants (with addresses)
1. **Grid Bounds (`0x00726BBD`, note C++ param order is `(row=a2, col=a3)`):**
   ```c
   // 0x00726BA7 GetCols -> sub_414543(dword_8F4800 + this)
   // 0x00726BB2 GetRows -> sub_414543(dword_8F480C + this)
   // Confirmed by 0x007258BD (row stride = 404 = 101*4, col stride = 4, index = col + row * cols)
   // and 0x0072AFC1 (passes row=GetGridRow(), col=GetGridCol() to sub_726BBD).
   bool is_in_bounds(int row, int col) {
       return row >= 0 && row < GetRows() && col >= 0 && col < GetCols();
   }
   ```
   *(In Godot `TileGrid`, public methods use `(col, row)` order per GDScript `Vector2i(col, row)` convention.)*
2. **Grid Clamp (`0x00726BFB`):**
   - Clamps `row` (`*a2`) to `[0, GetRows() - 1]` and `col` (`*a3`) to `[0, GetCols() - 1]`.
3. **Pixel <-> Grid Conversion (`0x0057B12E..0x0057B156`, `0x00591337..0x0059133A`):**
   - `TILE_SIZE = 40`
   - `pixel_to_grid(px, py)` -> `Vector2i(int(px / 40), int(py / 40))` (C integer division toward zero)
   - `grid_to_pixel_anchor(col, row)` -> `Vector2i(40 * col, 40 * row + 39)` (bottom-left cell anchor)
4. **Tile Collision / Walkability (`0x0072C18E`, `0x00729890`, `0x00729B30`, `0x0072C076`, `0x0071F9DF`, `0x00725941`):**
   ```c
   // CMap::IsBlocked(this, row=a2, col=a3, a4_aux_only, a5_entity_and_box) @ 0x0072C18E
   if (!IsInBounds(row, col) || IsStaticBlocked(row, col)) return 1;
   if (a5) {
       if (m_boxBlockGrid[row][col]) return 1; // forces box check when a5 != 0
       return sub_72C076(this, row, col); // dynamic map entities + fallback sub_72A83C
   }
   if (a4) return sub_7297EE(this, row, col) || sub_729826(this, row, col);
   if (m_boxBlockGrid[row][col] || sub_71F9DF(this, row, col, 0)) return 1;
   return sub_725941(this, row, col, 0) != 0;
   ```
   - Out-of-bounds -> **blocked** (`true`).
   - `TILE_STATIC` (`is_static_blocked` `0x00729890`) -> **blocked** (`true`).
   - `TILE_BOX` (`is_box_blocked` `0x00729B30`) -> **blocked** whenever `a5 != 0` or `a4 == 0` (`check_boxes` true; also stops blast rays in `0x005B3EC3..0x005B3ED8`). Note: `a4 != 0 && a5 == 0` bypasses `m_boxBlockGrid` and checks auxiliary occupancy grids `sub_7297EE` (`+loc_98A020`) / `sub_729826` (`+loc_9C5C78`).
   - Dynamic helpers (`0x0072C076`, `0x0072A83C`, `0x007292F3`, `0x0071F9DF`, `0x00725941`):
     - `sub_72C076` (`0x0072C076`): scans `this[31868]` dynamic map entities (`this+21667`), checking `IsValid` (`0x0058D4DA`) and `v5[40] == row && v5[41] == col`, falling back to `sub_72A83C` (`0x0072A83C` -> `sub_7292F3` `0x007292F3` which checks `sub_5BEDDF == 2` and RTTI `CGOTileFixedBox*` at `this + 101*row + col + 11466`).
     - `sub_71F9DF` (`0x0071F9DF`): scans local bombers' active bomb lists (`this + &loc_8F47B2 + 2`), checking `IsValid` (`0x0058D4DA`), optional `sub_5910CA`, and `GetGridRow() == row && GetGridCol() == col` (`0x00591045`, `0x00591050`).
     - `sub_725941` (`0x00725941`): same active-bomb occupancy check across remote/other bombers' map (`sub_6E1F01`).
   - `TILE_GROUND` / `TILE_PASSABLE` / `TILE_DECORATOR` -> **walkable** (passable).

## Flow / state machine
- **Load from `map.json` + `TileInfo`:** Initializes `cols`, `rows`, `spawns`, `ground_ids`, `object_ids`, and resolves each cell's `ETileType` (`0..4`) and `box_movable` flag from `TileInfo` (`TILE_GROUND` when `object == -1`).
- **Queries:** `is_in_bounds(col, row)`, `clamp_grid(col, row)`, `is_static_blocked(col, row)`, `is_box_blocked(col, row)`, `is_passable_tile(col, row)`, `is_blocked(col, row, check_boxes, has_dynamic_blocker)`, `destroy_box(col, row)` (clears `object_id = -1` and sets cell to `TILE_GROUND`).

## Enum mappings
- `MapEnums.ETileType`: `TILE_GROUND=0`, `TILE_STATIC=1`, `TILE_BOX=2`, `TILE_PASSABLE=3`, `TILE_DECORATOR=4`
- `MapEnums.EBoxMovability`: `BOX_FIXED=0`, `BOX_MOVABLE=1`
- No `ESwitch_*` enums require promotion.

## Test vectors (source: code-evidence)
1. **Bounds & Clamp (`0x00726BBD`, `0x00726BFB`):**
   - `TileGrid.new(15, 13)`: `is_in_bounds(0, 0) == true`, `is_in_bounds(14, 12) == true`, `is_in_bounds(-1, 0) == false`, `is_in_bounds(15, 0) == false`, `is_in_bounds(0, 13) == false`.
   - `clamp_grid(-3, 20)` -> `Vector2i(0, 12)`.
2. **Pixel <-> Grid (`0x0057B12E`, `0x00591337`):**
   - `grid_to_pixel_anchor(4, 5)` -> `Vector2i(160, 239)`.
   - `pixel_to_grid(160, 239)` -> `Vector2i(4, 5)`.
3. **52-Byte `TileInfo` Hex Decode (`validate_data.py` / `MapEnums`):**
   - `"020000000000000001000000" + "00"*40` -> `tile_type == TILE_BOX` (`2`), `movable == true` (`BOX_MOVABLE`).
   - `"010000000300000001000000" + "00"*40` -> `tile_type == TILE_STATIC` (`1`), `width_tiles == 3`, `height_tiles == 1`.
4. **Blocked / Walkable / Destroy Box (`0x0072C18E`, `0x00729890`, `0x00729B30`):**
   - Static cell `(1, 1)`: `is_static_blocked(1, 1) == true`, `is_blocked(1, 1, false) == true`.
   - Box cell `(2, 2)`: `is_box_blocked(2, 2) == true`, `is_blocked(2, 2, true) == true`, `is_blocked(2, 2, false) == false`.
   - `destroy_box(2, 2)` -> returns `true`, `is_box_blocked(2, 2) == false`, `get_tile_type(2, 2) == TILE_GROUND`.
   - Passable cell `(3, 3)`: `is_passable_tile(3, 3) == true`, `is_blocked(3, 3, true) == false`.
5. **Exact `IsBlocked` `(a4, a5)` Mode Parity (`0x0072C18E`):**
   - Box cell `(2, 2)`: `a5=true, a4=true` -> `true` (`m_boxBlockGrid` checked whenever `a5 != 0`); `a5=false, a4=true` -> `false` (unless auxiliary occupancy blocker present); `a5=false, a4=false` -> `true` (`m_boxBlockGrid` + active bombs).

## Functions covered (address list)
- `0x00726BA7` `CMap::GetCols`
- `0x00726BB2` `CMap::GetRows`
- `0x0072581F` / `0x007258BD` `CMap` row-major cell lookup (`dword_8F480C` rows, `dword_8F4800` cols)
- `0x00726BBD` `CMap::IsInBounds`
- `0x00726BFB` `CMap::ClampGridCoord`
- `0x00729890` `CMap::IsStaticBlocked`
- `0x00729B30` `CMap::IsBoxBlocked`
- `0x007293B4` `CMap::GetPassableTile`
- `0x007292F3` `CMap::GetBoxTile` (`sub_5BEDDF == 2`, `CGOTileFixedBox*`)
- `0x0072C18E` `CMap::IsBlocked`
- `0x0072C076` `CMap::IsDynamicEntityBlocked`, `0x0072A83C` `CMap::IsTileObjValidAt`, `0x0071F9DF` `CMap::HasLocalBombAt`, `0x00725941` `CMap::HasRemoteBombAt`
- `0x007297EE` / `0x00729826` `CMap` auxiliary occupancy grid checks
- `0x00726B7A` `CMap::GetMapAttr`
- `0x0071FA91` `CMap::StepObjects`
- `0x007291A3` `CMap::SetScreenShakeOffset`

## UNKNOWN
1. *(Resolved)* `0x0072C076` checks dynamic map entities (`this+21667`, count `this[31868]`) + `sub_72A83C` (`sub_7292F3` tile object validity); `0x0071F9DF` and `0x00725941` check active `CGOBomb`s on local/remote bombers (`0x00591045`/`0x00591050`). Live entity/bomb list wiring in `TileGrid` occurs in **M4** (`CGOBomb`) and **M9** (`CDynamicMapMan`).
2. `CMapAction*` script execution (`script_xml`) — deferred to **M1** (`CMapAction`) and **M12–M14** (`CMapAction*`).
