# `CGOTile`

## Behavior summary
`CGOTile` (`sizeof >= 156` bytes / `39 * DWORD`, vtables `0x00C369AC` & `off_C369A0`, inherits `CGameObject`) is the root tile entity class on the 40×40 pixel map grid.
It extends `CGameObject` with a pointer to the owning `CGameContext` / stage context (`this[36]` at `+0x90`), tile animation/variant IDs (`this[37]` at `+0x94`, `this[38]` at `+0x98`), and `InitFromMap` (`0x005BED20`) which binds the `ObjectTable` template, sets pixel coordinates `(40 * col, 40 * row + 39)`, and marks the object valid (`SetValid(true)`).

## Class / state (`CGOTile` -> `GOTile` in `Client/sim/tile/go_tile.gd`)

Extends `GameObject` (`Client/sim/game_object.gd`).
Evidence: Constructor `0x005BEC86`, Destructor `0x005BECC0`, Secondary dtor `0x005BECF9`, `InitFromMap` `0x005BED20`, `GetTemplateTileType` `0x005BEDDF`, vtable `0x00C369AC`.

| Offset | Original Field | Type | Default (`0x005BEC86` / `0x005BED20`) | Godot Property | Evidence |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `this+0x00`..`0x88` | *(CGameObject base)* | `CGameObject` | `pos=(-1,-1)` | *(inherited)* | `0x005BEC97` |
| `this+0x90` (`this[36]`) | `m_pGameContext` | `CGameContext*` | `0` (set `a2` in `Init`) | `context_ref: Variant` | `0x005BECA0`, `0x005BED2E` |
| `this+0x94` (`this[37]`) | `m_nTileParamA` | `int32_t` | `a7` in `Init` | `tile_param_a: int` | `0x005BED5D` |
| `this+0x98` (`this[38]`) | `m_nTileParamB` | `int32_t` | `a6` in `Init` | `tile_param_b: int` | `0x005BED66` |

## Formulas and constants (with addresses)
1. **Constructor (`0x005BEC86`):**
   ```c
   CGameObject::CGameObject(this); // 0x5bec97
   this[36] = 0;                   // 0x5beca0
   *this = &CGOTile::`vftable';    // 0x5beca7 (0x00C369AC)
   this[2] = &off_C369A0;          // 0x5becad
   ```
2. **Grid Initialization (`0x005BED20` `sub_5BED20(ctx, tpl_name, row, col, param_b, param_a)`):**
   ```c
   this[36] = ctx;                                  // 0x5bed2e
   vftable->SetTemplate(this, tpl_name, -1);        // 0x5bed36 (+0x14 = 0x0058D9BA)
   m_nX = 40 * (int)(char)col;                      // 0x5bed43 (this+19)
   m_nY = 40 * (int)(char)row + 39;                 // 0x5bed55 (this+22)
   this[37] = param_a;                              // 0x5bed5d
   this[38] = param_b;                              // 0x5bed66
   return vftable->SetValid(this, 1);               // 0x5bed75 (+0x0C = 0x0058D3BA)
   ```
   *(Note: `a4`/`a5` are `char` in Hex-Rays; signed byte `s8` or grid index `row`/`col` — in maps `cols`/`rows <= 101 < 127`.)*
3. **Template Tile Type Lookup (`0x005BEDDF`):**
   - Queries `GetTemplate()` (`0x0058D719`), RTTI-casts `CGameObjectTemplate*` to `CGOTTile*` (`0x005BEE11`), and returns `sub_5CA20D(tile_tpl)` (`ETileType` `0..4`), or `-1` if not a tile template.

## Flow / state machine
- **Init:** Calls `GameObject._init()`, initializes `context_ref = null`, `tile_param_a = 0`, `tile_param_b = 0`.
- **Setup (`init_tile(ctx, tpl_name, row, col, param_b, param_a, states)`):** Binds template (`bind_template(tpl_name, -1, states)`), computes pixel anchor `set_pos(40 * col, 40 * row + 39)`, stores `tile_param_a`/`tile_param_b`, and calls `set_valid(true)` (which also resets `last_update_x = 0`, `last_update_y = 0`).

## Enum mappings
- `MapEnums.ETileType` (`0=TILE_GROUND`, `1=TILE_STATIC`, `2=TILE_BOX`, `3=TILE_PASSABLE`, `4=TILE_DECORATOR`), returned by template query `0x005BEDDF`.
- `MapEnums.EMapTheme` for map tileset themes.
- No `ESwitch_*` enums require promotion.

## Test vectors (source: code-evidence)
1. **Default Constructor (`0x005BEC86`):**
   - `GOTile.new()` -> `pos_x == -1`, `pos_y == -1`, `is_valid == false`, `context_ref == null`.
2. **Grid Anchor Setup (`0x005BED20`):**
   - `tile.init_tile(null, "Tile00_Ground/00", 5, 4, 10, 20)` -> `pos_x == 160`, `pos_y == 239`, `tile_param_b == 10`, `tile_param_a == 20`, `is_valid == true`, `last_update_x == 0`, `last_update_y == 0`, `template_name == "Tile00_Ground/00"`.

## Functions covered (address list)
- `0x005BEC86` `CGOTile::CGOTile` (ctor)
- `0x005BECC0` `CGOTile::~CGOTile` (dtor)
- `0x005BECF9` `CGOTile::scalar_deleting_dtor_effect` (`off_C369A0`)
- `0x005BED20` `CGOTile::InitFromMap`
- `0x005BEDDF` `CGOTile::GetTemplateTileType`
- `0x00C369AC` `??_7CGOTile@@6B@` (vftable — inherits all `CGameObject` slots `+0x04..+0x74`)

## UNKNOWN
1. Exact semantic roles of `this[37]` (`a7`) and `this[38]` (`a6`) beyond storage in `sub_5BED20` (`0x005BED5D..66`); `CGOTile` passes them through untouched.
2. **R2 `view/` evaluation:** Renders directly via `GameObjectView` (`view/game_object_view.gd`); `No` dedicated `view/` adapter needed.
