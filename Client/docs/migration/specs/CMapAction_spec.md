# `CMapAction`

## Behavior summary
`CMapAction` (`sizeof = 28` bytes / `7 * DWORD`, vtable `0x00C6B2E4`) is the abstract base class for all scripted map-level actions (`CMapActionTileControl`, `CMapActionBomb`, `CMapActionAttack`, etc.).
It holds a pointer to the active `CMap` (`this[4]`), an optional action/trigger ID (`this[3]`, default `-1`), and cached map grid dimensions (`cols` at `this[5] = 15`, `rows` at `this[6] = 13`), populated via `CMapAction::BindMap` (`0x007DF557`, vftable `+0x0C`).

## Class / state (`CMapAction` -> `MapAction` in `Client/sim/system/map_action.gd`)

Evidence: Constructor `0x007DF4EE`, Destructor `0x007DF533`, Deleting dtor `0x007DF5DF`, `BindMap` (`vftable+0x0C`) `0x007DF557`, vftable `0x00C6B2E4`.

| Offset | Original Field | Type | Default (`0x007DF4EE`) | Godot Property | Evidence |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `this+0x00` (`this[0]`) | `m_vftable` | `void**` | `0x00C6B2E4` | *(implicit)* | `0x007DF50D` |
| `this+0x08` (`this[2]`) | `m_field_0x08` | `int32_t` | `0` | `is_bound_state: int` (`0`) | `0x007DF513` |
| `this+0x0C` (`this[3]`) | `m_nActionId` | `int32_t` | `-1` | `action_id: int` | `0x007DF509` |
| `this+0x10` (`this[4]`) | `m_pMap` | `CMap*` | `0` | `tile_grid: TileGrid` | `0x007DF516`, `0x007DF560` |
| `this+0x14` (`this[5]`) | `m_nMapCols` | `int32_t` | `15` | `map_cols: int` | `0x007DF519`, `0x007DF56F` |
| `this+0x18` (`this[6]`) | `m_nMapRows` | `int32_t` | `13` | `map_rows: int` | `0x007DF520`, `0x007DF577` |

## Formulas and constants (with addresses)
1. **Constructor Defaults (`0x007DF4EE`):**
   ```c
   this[3] = -1;     // 0x7df509
   *this = &CMapAction::`vftable'; // 0x7df50d (0x00C6B2E4)
   this[2] = 0;      // 0x7df513
   this[4] = 0;      // 0x7df516 (CMap*)
   this[5] = 15;     // 0x7df519 (default cols)
   this[6] = 13;     // 0x7df520 (default rows)
   ```
2. **BindMap (`0x007DF557`, `vftable+0x0C`):**
   ```c
   this[4] = a2; // CMap*
   if (a2) {
       this[5] = CMap::GetCols(a2); // 0x00726BA7
       this[6] = CMap::GetRows(a2); // 0x00726BB2
   }
   return 1;
   ```

## Flow / state machine
- **Init (`MapAction.new()`):** `action_id = -1`, `tile_grid = null`, `map_cols = 15`, `map_rows = 13`.
- **Bind (`bind_map(p_grid, _ctx)`):** Stores `tile_grid = p_grid`; if `p_grid != null`, caches `map_cols = p_grid.get_cols()`, `map_rows = p_grid.get_rows()`. Returns `true` (`1`).

## Enum mappings
- None in base `CMapAction`.
- No `ESwitch_*` enums require promotion.

## Test vectors (source: code-evidence)
1. **Default Constructor (`0x007DF4EE`):**
   - `MapAction.new()` -> `action_id == -1`, `tile_grid == null`, `map_cols == 15`, `map_rows == 13`.
2. **Bind Non-Null `TileGrid` (`0x007DF557`):**
   - `grid := TileGrid.new(17, 15)` -> `action.bind_map(grid)` returns `true`, `action.map_cols == 17`, `action.map_rows == 15`.
3. **Bind Null `TileGrid` (`0x007DF565`):**
   - `action.bind_map(null)` returns `true`, preserves prior `map_cols`/`map_rows` (`15`/`13`), `tile_grid == null`.

## Functions covered (address list)
- `0x007DF4EE` `CMapAction::CMapAction` (ctor)
- `0x007DF533` `CMapAction::~CMapAction` (dtor)
- `0x007DF5DF` `CMapAction::scalar_deleting_dtor` (`vftable+0x00`)
- `0x007DF557` `CMapAction::BindMap` (`vftable+0x0C`)
- `0x00C6B2E4` `??_7CMapAction@@6B@` (vftable)

## UNKNOWN
1. `a3` parameter passed to `CMapAction::BindMap` (`0x007DF557`) is unreferenced in base `CMapAction`; subclass overrides (`CMapActionTileControl`, `CMapActionBomb`, etc.) in M1b/M12–M14 will reveal its role (`XML node` / `action context`).
2. `this[2]` (`+0x08`) is zero-initialized at `0x007DF513` and unread in base `CMapAction` methods.
3. **R2 `view/` evaluation:** Pure map-script model; `No` `view/` adapter needed.
