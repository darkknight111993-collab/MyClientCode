# `CGOTileDecorator`

## Behavior summary
`CGOTileDecorator` (vtable `0x00C36ADC` & `off_C36AD0`) represents cosmetic map decorator objects (`TileInfo` type `4`, no collision).
Note an important binary detail: although registry metadata listed `CGOTileFixed`, IDA proves `0x005BEF8F` (`CGOTileDecorator` ctor) and `0x005BF014` (`CGOTileDecorator` dtor) inherit **`CGameObject`** directly (`0x0058D298` / `0x0058D1C9`), storing 4 `int32` metadata/placement fields (`this[36..39]`) and a `std::string` template/decorator name (`this+40`) and binding via `CGameObject::SetTemplate(a2, -1)`.

## Class / state (`CGOTileDecorator` -> `GOTileDecorator` in `Client/sim/tile/go_tile_decorator.gd`)

Extends `GameObject` (`Client/sim/game_object.gd`).
Evidence: Constructor `0x005BEF8F`, Destructor `0x005BF014`, Deleting dtor `0x005BF049`, Copy-ctor `0x0072BC53`, vtable `0x00C36ADC`.

| Offset | Original Field | Type | Default (`0x005BEF8F`) | Godot Property | Evidence |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `this+0x90` (`this[36]`) | `m_decoParamA` | `int32_t` | `a5` | `deco_param_a: int` | `0x005BEFAF`, `0x0072BC84` |
| `this+0x94` (`this[37]`) | `m_decoParamB` | `int32_t` | `a6` | `deco_param_b: int` | `0x005BEFB8`, `0x0072BC90` |
| `this+0x98` (`this[38]`) | `m_decoParamC` | `int32_t` | `a3` | `deco_param_c: int` | `0x005BEFC1`, `0x0072BC9C` |
| `this+0x9C` (`this[39]`) | `m_decoParamD` | `int32_t` | `a4` | `deco_param_d: int` | `0x005BEFDD`, `0x0072BCB5` |
| `this+0xA0` (`this+40`) | `m_strDecoName` | `std::string` | `a2` | `deco_name: String` | `0x005BEFE3`, `0x0072BCBB` |

## Formulas and constants (with addresses)
1. **Constructor (`0x005BEF8F` `sub_5BEF8F(tpl_name, a3, a4, a5, a6)`):**
   ```c
   CGameObject::CGameObject(this); // 0x5befa0
   this[36] = a5;
   this[37] = a6;
   this[38] = a3;
   *this = &CGOTileDecorator::`vftable'; // 0x00C36ADC
   this[2] = &off_C36AD0;
   this[39] = a4;
   m_strDecoName = tpl_name;
   if (tpl_name)
       CGameObject::SetTemplate(this, tpl_name, -1); // 0x5beff9
   ```
2. **Copy Constructor (`0x0072BC53`):**
   - Calls `CGameObject::operator=` (`0x00419E08`), then copies `this[36..39]` and `m_strDecoName` (`this+40`).

## Flow / state machine
- **Init (`GOTileDecorator.new(tpl_name, p_c, p_d, p_a, p_b, states)`):** Stores `deco_param_a..d`, `deco_name = tpl_name`, and if `not tpl_name.is_empty()` binds template via `bind_template(tpl_name, -1, states)`.
- **Copy (`clone_decorator()`):** Copies base `GameObject` fields plus `deco_param_a..d` and `deco_name`.

## Enum mappings
- `MapEnums.ETileType.TILE_DECORATOR` (`4`).
- No `ESwitch_*` enums require promotion.

## Test vectors (source: code-evidence)
1. **Constructor with Template Name (`0x005BEF8F`):**
   - `GOTileDecorator.new("Tile00_Deco/Bush01", 1, 2, 3, 4)` -> `deco_param_c == 1`, `deco_param_d == 2`, `deco_param_a == 3`, `deco_param_b == 4`, `deco_name == "Tile00_Deco/Bush01"`, `template_name == "Tile00_Deco/Bush01"`.
2. **Constructor without Template Name (`0x005BEFF0`):**
   - `GOTileDecorator.new("", 10, 20, 30, 40)` -> `has_template() == false`, `deco_name == ""`, `deco_param_a == 30`.
3. **Copy (`0x0072BC53`):**
   - `d2 := d.clone_decorator()` -> preserves `pos_x`, `pos_y`, `deco_param_a..d`, `deco_name`, `template_name`.

## Functions covered (address list)
- `0x005BEF8F` `CGOTileDecorator::CGOTileDecorator` (ctor)
- `0x005BF014` `CGOTileDecorator::~CGOTileDecorator` (dtor), `0x005BF049` `scalar_deleting_dtor`
- `0x0072BC53` `CGOTileDecorator::CGOTileDecorator(copy)`
- `0x00C36ADC` `??_7CGOTileDecorator@@6B@` (vtable — inherits all `CGameObject` slots `+0x04..+0x50`)

## UNKNOWN
1. Exact callers of `CGOTileDecorator::CGOTileDecorator` (`0x005BEF8F`) and semantic names of `a3..a6` (`deco_param_a..d` — likely grid/offset/z-order or map-decor script tags) were not traced further; `CGOTileDecorator` only stores and copies them.
2. **R2 `view/` evaluation:** Uses `CGameObject` rendering slots (`0x00C36AE0..0x00C36B2C`), 100% covered by `GameObjectView`. `No` dedicated `view/` adapter needed.
