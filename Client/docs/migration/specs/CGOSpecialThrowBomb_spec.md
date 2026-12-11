# `CGOSpecialThrowBomb`

## Behavior summary
`CGOSpecialThrowBomb` (`sizeof = 672` bytes / `0x2A0` per pool allocator `0x007D348A`, primary vtable `0x00C368BC`, `IEffectRegister` sub-vtable `0x00C368B0`, `CSensorTrigger` sub-vtable `0x00C36890`, ctor `0x005BE66C`, dtor `0x005BE4E3`, deleting dtor `0x005BE6E4` / `0x005BE612`?, RTTI `0x00E30324`) is the Monster Season 2 / Special Throw bomb subclass of **`CGOGameBomb`**.
- **Inheritance (`0x005BE66C`):** Calls `CGOGameBomb::CGOGameBomb()` (`0x0043E79D`, which inherits `CGOBomb`) and embeds the same `88`-byte Catmull-Rom spline trajectory struct (`sub_57E265(this + 138)` at `this+552`) as `CGOSnowBomb`, plus `7` dwords at `this[160..166]` (`+640..+664`, `this[165] = -1`).
- **Spawn & Mode (`0x005BE721`, `vftable+0x94`):** Calls `CGOBomb::SpawnInit` (`0x00592609`), resets the spline (`sub_57E2E1`), sets `throw_dir = -1`. If `bomb_type == 15` (`0x005BE749..59`), sets `direct_drop_mode = 0` (`this[166] = 0`) and `render_hide_ticks = 10` (`this[162] = 10`); otherwise sets `spline_throw_mode = 1` (`this[166] = 1`).
- **StartThrow (`0x005BE87E`, `vftable+0x88`):**
  - Computes throw direction (`0x005BE81A`): `0=LEFT, 1=UP, 2=RIGHT, 3=DOWN` from `(grid_row, grid_col)` to `(target_row, target_col)` (`-1` if same cell, defaulting to `dir = 3` and `y -= 40` at `0x005BE8DC..E3`).
  - Chooses origin point `(this[160], this[161])`: if `this[166] == 1`, uses owner/bomb `(pos_x, pos_y - 40)` (`0x005BE775`); if `bomb_type == 15`, uses `(40*col, 40*row+39)` (`0x005BE703`); else uses `(owner_pos_x, owner_pos_y - 5)` (`0x005BE545`).
  - Delegates to `CGOBomb::StartThrow` (`0x00590450`).
- **Custom Throw Update (`0x005BEB00`, `vftable+0x9C`):**
  - Increments `throw_ticks` (`this+122`), sets `throw_phase = 1`.
  - If `throw_ticks > 4`, advances `this[163], this[164]` by `15` px/tick (`0x005BE618`: `0: (-15,0), 1: (0,-15), 2: (+15,0), 3/-1: (0,+15)`).
  - If `this[166] == 1`, computes `(x, y)` along the Catmull-Rom spline (`0x005BE96F`); else sets `(x = this[163], y = this[161])`.
  - Calls `set_pos(x, y)` until `sub_5BEA72` detects arrival past target `(40*col, 40*row+39)`, then sets `slide_state = 4`, `throw_phase = 0`, calls `sub_591209` if `!kick_flag`, and registers `CSensorTrigger` on map (`0x0072AFC1`).
- **Render Delay (`0x005BE59C`, `0x005BE5CA`, `0x005BE5F1`):**
  - `Tick` (`0x005BE59C`) calls `CGOBomb::Tick` and decrements `render_hide_ticks` (`this[162]`) while `> 0`.
  - `Render` (`0x005BE5CA`) and `RenderShadow` (`0x005BE5F1`) suppress drawing until `is_sliding_or_thrown` (`sub_591BD0`) AND `render_hide_ticks <= 0`.

## Class / state (`CGOSpecialThrowBomb` -> `GOSpecialThrowBomb` in `Client/sim/bomb/go_special_throw_bomb.gd`)

Extends `GOGameBomb` (`Client/sim/bomb/go_game_bomb.gd`). Composes the `88`-byte spline trajectory state (`this+552..+639`).
Evidence: `0x005BE66C` (ctor), `0x005BE4E3` (dtor), `0x005BE721` (`SpawnInit`), `0x005BE87E` (`StartThrow`), `0x005BEB00` (`UpdateThrowArcFar`), `0x005BE59C` (`Tick`), `0x005BE5CA` (`Render`), `0x005BE5F1` (`RenderShadow`), `0x007D3435` (pool allocator `0x2A0`), `0x00C368BC` (vtable).

| Offset | Original Field | Type | Default (`0x005BE66C`) | Godot Property | Evidence |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `this+0x00..0x227` | `CGOGameBomb` | base (`552B`) | `sub_43E79D(this)` | *(inherited)* | `0x005BE67D` |
| `this+0x228..0x27F` (`+138..+159`) | `CSplineArc88` | struct (`88B`) | `sub_57E265(this+138)` | `spline_points: Array[Vector2]`, `spline_dir: int = -1` | `0x005BE6A4`, `0x0057E265` |
| `this+0x280, +0x284` (`+160, +161`) | `m_nOriginX, Y` | `int32, int32` | `0, 0` | `origin_x: int = 0`, `origin_y: int = 0` | `0x005BE6AD..B3`, `0x005BE94C..5D` |
| `this+0x288` (`+162`) | `m_nRenderHideTicks` | `int32` | `0` (`10` if `bomb_type==15`) | `render_hide_ticks: int = 0` | `0x005BE6B9`, `0x005BE759` |
| `this+0x28C, +0x290` (`+163, +164`) | `m_nTargetPxX, Y` | `int32, int32` | `0, 0` | `target_px_x: int = 0`, `target_px_y: int = 0` | `0x005BE6BF..C5`, `0x005BE8CB..D4` |
| `this+0x294` (`+165`) | `m_nSpecialThrowDir` | `int32` | `-1` | `special_throw_dir: int = -1` | `0x005BE6CB`, `0x005BE89A` |
| `this+0x298` (`+166`) | `m_nThrowMode` | `int32` | `0` (`0` if `type==15`, else `1`) | `throw_mode: int = 0` | `0x005BE6D2`, `0x005BE752..65` |

## Formulas and constants (with addresses)
1. **Direction Computation (`0x005BE81A`):**
   - If `grid_row != target_row`: returns `2 * (grid_row < target_row) + 1` -> `1` (`UP`, `row > target_row`) or `3` (`DOWN`, `row < target_row`).
   - Else if `grid_col != target_col`: returns `0` (`LEFT`, `col >= target_col`) or `2` (`RIGHT`, `col < target_col`).
   - Else: `-1` (same tile; `StartThrow` sets `target_px_y -= 40` and `special_throw_dir = 3` at `0x005BE8DC..E3`).
2. **15 px/tick Linear Step (`0x005BE618`, called when `throw_ticks > 4`):**
   - `dir 0`: `target_px_x -= 15`; `dir 1`: `target_px_y -= 15`; `dir 2`: `target_px_x += 15`; `dir 3 or -1`: `target_px_y += 15`.
3. **Arrival Predicate (`0x005BEA72`):**
   - `dir 0`: `target_px_x <= 40 * grid_col`; `dir 1`: `target_px_y <= 40 * grid_row + 39`; `dir 2`: `target_px_x >= 40 * grid_col`; `dir 3 or -1`: `target_px_y >= 40 * grid_row + 39`.

## Flow / state machine
- **Spawn (`0x005BE721`):** `CGOBomb::SpawnInit` -> reset spline -> if `bomb_type == 15`: `throw_mode = 0, render_hide_ticks = 10`, else `throw_mode = 1`.
- **Tick (`0x005BE59C` -> `0x005BEB00`):** decrements `render_hide_ticks`; advances spline/linear drop until `0x005BEA72` lands and registers `CSensorTrigger` on map.

## Enum mappings
- Uses `0=LEFT, 1=UP, 2=RIGHT, 3=DOWN` (`0x005BE81A` / `0x005BE618`, matching `0x00C7B88C`, NOT `GameplayEnums.EDirection`).
- **R2 `view/` evaluation:** `No` separate `view/` file required in M4 (`GOBombView` can honor `is_visible_in_throw()` / `can_draw()` from `GOSpecialThrowBomb` when `render_hide_ticks > 0`).

## Test vectors (source: code-evidence)
1. **Direction Computation (`0x005BE81A`):**
   - `(grid_row=5, grid_col=5)` -> `(target_row=3, target_col=5)`: `special_throw_dir == 1` (`UP`).
   - `(grid_row=5, grid_col=5)` -> `(target_row=5, target_col=8)`: `special_throw_dir == 2` (`RIGHT`).
   - `(grid_row=5, grid_col=5)` -> `(target_row=5, target_col=5)`: returns `-1`, `StartThrow` sets `special_throw_dir == 3` and `target_px_y = 40*5 + 39 - 40 = 199`.
2. **Spawn Mode (`0x005BE721`):**
   - `bomb_type == 15` -> `throw_mode == 0, render_hide_ticks == 10`.
   - `bomb_type == 0` -> `throw_mode == 1, render_hide_ticks == 0`.

## Functions covered (address list)
- `0x005BE66C` `CGOSpecialThrowBomb::CGOSpecialThrowBomb` (ctor), `0x005BE4E3` `~CGOSpecialThrowBomb` (dtor), `0x005BE6E4` deleting dtor
- `0x005BE59C` `Tick` (`vftable+0x54`), `0x005BE5CA` `Render` (`vftable+0x1C`), `0x005BE5F1` `RenderShadow` (`vftable+0x40`)
- `0x005BE52B` `StartKickSlide` (`vftable+0x84` -> delegates to `StartThrow` with `a5=0`)
- `0x005BE87E` `StartThrow` (`vftable+0x88`), `0x005BE721` `SpawnInit` (`vftable+0x94`), `0x005BEB00` `UpdateThrowArcFar` (`vftable+0x9C`)
- `0x005BE81A` `ComputeThrowDir`, `0x005BE703` `GridToPixel`, `0x005BE775` / `0x005BE545` `ResolveThrowOrigin`, `0x005BE618` `StepTarget15Px`, `0x005BE96F` `EvalSplineOrOrigin`, `0x005BEA72` `HasReachedTarget`
- `0x007D3435` (pool allocator confirming `sizeof = 0x2A0`)

## UNKNOWN
1. **UNKNOWN:** Exact `sub_57DB73` / `sub_57D981` / `sub_57DC9F` sub-helpers inside `CSplineArc88` (`this+552`) and `this[166]` caller setup in Monster Season 2 (`sub_7D3435`).
