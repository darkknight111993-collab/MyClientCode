# `CGOTileFixed`

## Behavior summary
`CGOTileFixed` (`sizeof >= 172` bytes / `43 * DWORD`, vtable `0x00C36A44`, inherits `CGOTile` -> `CGameObject`) is the intermediate base class for grid-fixed tiles (`CGOTilePassable`, `CGOTileStatic`, `CGOTileStaticLucci`, `CGOTileStaticReactive`, `CGOTileFixedBox`, etc.).
It adds grid coordinates `(m_nRow, m_nCol)` (`this[39]` at `+0x9C`, `this[40]` at `+0xA0`), `TileInfo` pointer (`this[41]` at `+0xA4`), and render-layer/flag fields (`this+0xA8` byte flag initialized `0` at `0x005BEE60`, `u16` at `this+0xAA` used by overridden `Draw` `0x005BEF4E`).

## Class / state (`CGOTileFixed` -> `GOTileFixed` in `Client/sim/tile/go_tile_fixed.gd`)

Extends `GOTile` (`Client/sim/tile/go_tile.gd`).
Evidence: Constructor `0x005BEE39`, Destructor `0x005BEE73`, `InitFixed` `0x005BEE9E`, `StepAnimAndCounter` `0x005BEF0C`, `Draw` `0x005BEF4E`, vtable `0x00C36A44`.

| Offset | Original Field | Type | Default (`0x005BEE39` / `0x005BEE9E`) | Godot Property | Evidence |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `this+0x9C` (`this[39]`) | `m_nGridRow` | `int32_t` | `a4` (`row`) | `grid_row: int` (`-1` default) | `0x005BEECD` |
| `this+0xA0` (`this[40]`) | `m_nGridCol` | `int32_t` | `a5` (`col`) | `grid_col: int` (`-1` default) | `0x005BEEC6` |
| `this+0xA4` (`this[41]`) | `m_nAnimTickOrMod` | `int32_t` | `0` | `anim_step_counter: int` | `0x005BEEBF`, `0x005BEF19`, `0x005BEF51` |
| `this+0xA8` (`+168`) | `m_bFixedFlag` | `uint8_t` | `0` | `fixed_flag: int` (`u8`) | `0x005BEE60` |
| `this+0xAA` (`+170`) | `m_wAlphaOrParam` | `uint16_t` | *(subclass/uninit)* | `draw_alpha_param: int` (`u16`) | `0x005BEF80` |

## Formulas and constants (with addresses)
1. **Constructor (`0x005BEE39`):**
   ```c
   CGOTile::CGOTile(this);          // 0x5bee4a
   *this = &CGOTileFixed::`vftable'; // 0x5bee53 (0x00C36A44)
   this[2] = &off_C36A38;           // 0x5bee59
   *((uint8_t *)this + 168) = 0;    // 0x5bee60
   ```
2. **Fixed Grid Init (`0x005BEE9E`):**
   ```c
   CGOTile::InitFromMap(this, ctx, tpl_name, row, col, param_b, param_a); // 0x5beeba
   this[41] = 0;   // 0x5beebf
   this[40] = col; // 0x5beec6
   this[39] = row; // 0x5beecd
   ```
3. **Anim Step Counter Helper (`0x005BEF0C`, called by `CGOTilePassable`, `CGOTileStaticLucci`, `CGOTileStaticReactive`):**
   ```c
   if (this[41] != 0)
       this[41] += 1; // 0x5bef19
   return CGameObject::StepAnim(this); // 0x0058DF45
   ```
4. **Draw (`0x005BEF4E`, `vftable+0x1C`):**
   ```c
   int v2 = this[41];
   if (v2 && ((v2 % 64) == 7 || (v2 % 64) == 11))
       return CGameObject::DrawWithParam(this, hdc, *(uint16_t *)((char *)this + 170)); // 0x58db28
   return CGameObject::Draw(this, hdc); // 0x58da94
   ```
   *(Periodic shimmer/overlay draw when `anim_step_counter != 0` and `anim_step_counter % 64` is `7` or `11`.)*

## Flow / state machine
- **Init (`GOTileFixed.new()`):** `grid_row = -1`, `grid_col = -1`, `anim_step_counter = 0`, `fixed_flag = 0`, `draw_alpha_param = 0`.
- **Setup (`init_fixed_tile(ctx, tpl_name, row, col, param_b, param_a, states)`):** Calls `init_tile(...)`, sets `grid_row = row`, `grid_col = col`, `anim_step_counter = 0`.
- **Step (`step_fixed_anim()`):** If `anim_step_counter != 0`, increments `anim_step_counter = s32(anim_step_counter + 1)`, then calls `step_anim()`.

## Enum mappings
- Inherits `ETileType` from `CGOTile`.
- No `ESwitch_*` enums require promotion.

## Test vectors (source: code-evidence)
1. **Default Constructor (`0x005BEE39`):**
   - `GOTileFixed.new()` -> `fixed_flag == 0`, `anim_step_counter == 0`, `grid_row == -1`, `grid_col == -1`.
2. **Init Fixed Tile (`0x005BEE9E`):**
   - `t.init_fixed_tile(null, "Tile00_Static/01", 3, 7, 0, 0)` -> `grid_row == 3`, `grid_col == 7`, `pos_x == 280`, `pos_y == 159`, `anim_step_counter == 0`.
3. **Anim Step Counter (`0x005BEF0C`) & Shimmer Check (`0x005BEF4E`):**
   - When `anim_step_counter == 0`: `step_fixed_anim()` leaves `anim_step_counter == 0`.
   - When `anim_step_counter == 6`: `step_fixed_anim()` advances `anim_step_counter == 7` (`uses_shimmer_draw() == true` because `7 % 64 == 7`); at `11` (`11 % 64 == 11`) also `true`; at `12` `false`.

## Functions covered (address list)
- `0x005BEE39` `CGOTileFixed::CGOTileFixed` (ctor)
- `0x005BEE73` `CGOTileFixed::~CGOTileFixed` (dtor)
- `0x005BEE9E` `CGOTileFixed::InitFixed`
- `0x005BEF0C` `CGOTileFixed::StepAnimWithCounter`
- `0x005BEF4E` `CGOTileFixed::Draw` (`vftable+0x1C`)
- `0x00C36A44` `??_7CGOTileFixed@@6B@` (vftable)

## UNKNOWN
1. Exact visual effect inside `sub_A270A0` (`0x005C3485` called by `sub_58DB28`) when `anim_step_counter % 64` is `7` or `11` and what sets `this[41] = 1` initially in unported tile subclasses.
2. **R2 `view/` evaluation:** Inherits `GameObjectView`; `uses_shimmer_draw()` is purely informational unless `sub_A270A0` is later proven to alter sprite alpha/tint. `No` separate `view/` file needed.
