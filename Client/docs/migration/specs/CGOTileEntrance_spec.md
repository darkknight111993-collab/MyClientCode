# `CGOTileEntrance`

## Behavior summary
`CGOTileEntrance` (`sizeof = 236` bytes / `0xEC` allocated at `0x0072EA76`, primary vtable `0x00C36B6C`, secondary vtable `0x00C36B64`, inherits `CGOTileGround` -> `CGOTile` -> `CGameObject`) represents RPG map entrance ground tiles (`"TileRPG_Ground/Entrance01"` and `"TileRPG_Ground/Entrance02"`).
It adds no new fields beyond `CGOTileGround`, inherits `CGOTileGround::Init` (`0x005C02AA`) and `CGOTileGround::Draw` (`0x005BFC2F`), and overrides `StepAnim` (`vtable+0x54`) directly to `CGameObject::StepAnim` (`0x0058DF45`) instead of `CGOTileGround`'s step method.

## Class / state (`CGOTileEntrance` -> `GOTileEntrance` in `Client/sim/tile/go_tile_entrance.gd`)

Extends `GOTileGround` (`Client/sim/tile/go_tile_ground.gd`).
Evidence: Constructor `0x005BF068`, Destructor `0x005BF09B`, Deleting dtor `0x005BF0DD` (`0x005BF0F0`), vtable `0x00C36B6C`, factory call site `0x0072EA83` (`sub_72E942`).

- No additional fields beyond `GOTileGround` (`sizeof = 0xEC`).

## Formulas and constants (with addresses)
1. **Constructor (`0x005BF068`):**
   ```c
   sub_5C0095(this);                    // CGOTileGround::CGOTileGround (0x5bf079)
   *this = &CGOTileEntrance::`vftable'; // 0x00C36B6C (0x5bf082)
   this[2] = &off_C36B64;               // 0x5bf088
   ```
2. **Vtable Slots (`0x00C36B6C`):**
   - `+0x00`: `0x005BF0E5` (`sub_5BF0DD`, deleting dtor)
   - `+0x1C`: `0x005BFC2F` (`CGOTileGround::Draw`)
   - `+0x54`: `0x0058DF45` (`CGameObject::StepAnim`)
   - `+0x84`: `0x005C02AA` (`CGOTileGround::Init`)
3. **Factory Selection (`sub_72E942` at `0x0072EA02..0x0072EA83`):**
   - Instantiated (`0xEC` bytes via `sub_5BF068`) when `!flag_lap && name.begins_with("TileSquare_Ground/SquareGroundGBB") == false` AND (`name.begins_with("TileRPG_Ground/Entrance01")` or `name.begins_with("TileRPG_Ground/Entrance02")`).

## Flow / state machine
- **Init / Draw / Step:** Uses `CGOTileGround::Init` (`0x005C02AA`), `CGOTileGround::Draw` (`0x005BFC2F`), and `CGameObject::StepAnim` (`0x0058DF45`).

## Enum mappings
- `MapEnums.ETileType.TILE_GROUND` (`0`).
- No `ESwitch_*` enums require promotion.

## Test vectors (source: code-evidence)
1. **Default Constructor & Inheritance (`0x005BF068`):**
   - `var e = GOTileEntrance.new()` -> `e is GOTileGround == true`, `grid_row == -1`, `grid_col == -1`.
2. **StepAnim (`0x0058DF45`):**
   - Delegates directly to base `GameObject.step_anim()`.

## Functions covered (address list)
- `0x005BF068` `CGOTileEntrance::CGOTileEntrance` (ctor)
- `0x005BF09B` `CGOTileEntrance::~CGOTileEntrance` (dtor), `0x005BF0DD` (`0x005BF0F0`) deleting dtor
- `0x00C36B6C` `??_7CGOTileEntrance@@6B@` (vtable)
- Factory xref: `0x0072EA83` (`sub_72E942`)

## UNKNOWN
1. **UNKNOWN:** Whether RPG stage portal/warp logic queries `CGOTileEntrance` specifically by RTTI outside `sub_72E942` (`xrefs_to` `0x005BF068` has only `0x0072EA83`).
2. **R2 `view/` evaluation:** Uses `CGOTileGround::Draw` (`0x005BFC2F`); `No` dedicated `view/` adapter needed.
