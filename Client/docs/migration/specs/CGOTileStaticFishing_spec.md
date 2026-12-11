# `CGOTileStaticFishing`

## Behavior summary
`CGOTileStaticFishing` (`sizeof = 176` bytes / `0xB0` allocated at `0x0072E880`, vtable `0x00C170EC`, inherits `CGOTileStatic` -> `CGOTileFixed` -> `CGOTile` -> `CGameObject`) is a thin static-tile subclass used for fishing-zone static tiles created in `sub_72E66B` (`0x0072E890`).
It adds no new fields beyond `CGOTileStatic` and delegates `Draw` (`0x005BEF4E`) and `StepAnim` (`0x005BEF0C`) directly to `CGOTileFixed`.

## Class / state (`CGOTileStaticFishing` -> `GOTileStaticFishing` in `Client/sim/tile/go_tile_static_fishing.gd`)

Extends `GOTileStatic` (`Client/sim/tile/go_tile_static.gd`).
Evidence: Constructor `0x004529F2`, Destructor `0x00452A25`, Deleting dtor `0x00452A81`, vtable `0x00C170EC`, factory call site `0x0072E890` (`sub_72E66B`).

- No additional fields beyond `GOTileStatic` (`sizeof = 0xB0`, identical to `CGOTileStatic`).

## Formulas and constants (with addresses)
1. **Constructor (`0x004529F2`):**
   ```c
   sub_5C157A(this);                         // CGOTileStatic::CGOTileStatic
   *this = &CGOTileStaticFishing::`vftable'; // 0x00C170EC
   this[2] = &CGOTileStaticFishing::`vftable';
   return this;
   ```
2. **Destructor (`0x00452A25`):**
   ```c
   *this = &CGOTileStaticFishing::`vftable';
   this[2] = &CGOTileStaticFishing::`vftable';
   return sub_5C15B4(this); // CGOTileStatic::~CGOTileStatic
   ```
3. **Factory Condition (`sub_72E66B` at `0x0072E86C..0x0072E890`):**
   - Instantiated (`0xB0` bytes via `sub_4529F2`) when tile template name does NOT match `"Tile17_Static/"`, `"Tile22_Static/"`, `"Tile18_Static/RabbitStone"`, `"Tile19_Static/Coffee"`, `"TileSquare/SquareStaticBt"`, `"TileLobbySquare/SquareBt"`, and `!sub_40E371(name, dword_E3EC5C)`.

## Flow / state machine
- **Init / Step / Draw:** Identical to `GOTileStatic` / `GOTileFixed` (`vftable+0x1C = 0x005BEF4E`, `vftable+0x54 = 0x005BEF0C`, `vftable+0x84 = 0x005C1611`).

## Enum mappings
- `MapEnums.ETileType.TILE_STATIC` (`1`).
- No `ESwitch_*` enums require promotion.

## Test vectors (source: code-evidence)
1. **Default Constructor & Inheritance (`0x004529F2`):**
   - `var f = GOTileStaticFishing.new()` -> `f is GOTileStatic == true`, `f.tile_info.is_empty() == true`, `f.grid_row == -1`, `f.grid_col == -1`.
2. **InitStatic Compatibility (`0x005C1611`):**
   - `f.init_static_tile(null, "TileFishing/Spot01", 3, 4, 0, 0, [], {"tile_type": 1})` -> `grid_row == 3`, `grid_col == 4`, `state == 0`, `is_valid == true`.

## Functions covered (address list)
- `0x004529F2` `CGOTileStaticFishing::CGOTileStaticFishing` (ctor)
- `0x00452A25` `CGOTileStaticFishing::~CGOTileStaticFishing` (dtor), `0x00452A81` deleting dtor
- `0x00C170EC` `??_7CGOTileStaticFishing@@6B@` (vftable: `+0x1C = 0x005BEF4E`, `+0x54 = 0x005BEF0C`)
- Factory xref: `0x0072E890` (`sub_72E66B`)

## UNKNOWN
1. **UNKNOWN:** Exact runtime contents of `dword_E3EC5C` at `0x0072E712` / `0x0072E86C` distinguishing `CGOTileStaticFishing` from plain `CGOTileStatic` during map tile creation (string comparison `sub_40E371`).
2. **R2 `view/` evaluation:** Uses `CGOTileFixed::Draw` (`0x005BEF4E`); `No` dedicated `view/` adapter needed.
