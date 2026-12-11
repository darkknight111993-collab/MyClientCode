# `CGOSnowBomb`

## Behavior summary
`CGOSnowBomb` (`sizeof = 704` bytes / `0x2C0` per pool allocators `0x00443F2D` and `0x007CD616`, primary vtable `0x00C367D4`, `IEffectRegister` sub-vtable `0x00C367C8`, ctor `0x005BD6AF`, deleting dtor `0x005BD7CE`, RTTI `0x00E30308`) is the Snowball Fight mode projectile/bomb subclass of **`CGOGameBomb`**.
- **Inheritance (`0x005BD6AF`):** Calls `CGOGameBomb::CGOGameBomb()` (`0x0043E79D`, which inherits `CGOBomb`) and embeds an `88`-byte Catmull-Rom trajectory helper (`sub_57E265(this + 138)` at `this+552`, shared with `CGOSpecialThrowBomb`), plus two snowball textures `"Bomb/SnowBallEx1"` and `"Bomb/SnowBallEx2"` (`0x005BD766..78`).
- **Trajectory & Snowball Types (`0x005BDA2A`, `0x005BD91C`, `0x005BDC1D`):**
  - Builds a 15-point Catmull-Rom spline (`sub_57E51F`) with midpoint lift `10.0` (`dbl_C121B0`) using `0.125 * 3.0 = 0.375` span factor (`dbl_C300B0 = 0.125`, `dbl_C14050 = 3.0`).
  - `sub_5BD828` compares the bomb's `owner_slot` team (`sub_8E9BB8(dword_E60884, owner_slot)`) against local player `0`'s team (`sub_8E9A6B`) and stores `is_friendly_team` at `this[170]` (`+680`).
  - `Render` (`0x005BD91C`) selects `"Bomb/SnowBallEx2"` when `bomb_type == 10` (`sub_59119D(this) == 10`), else `"Bomb/SnowBallEx1"`, and draws at `(this[162], this[163])` unless covered by a non-transparent tile.
  - `RenderShadow` / `DrawFrame` (`0x005BDC1D`) draws the sprite frame with `(-5, +5)` or `(-5, pos_y)` offsets depending on spline direction (`sub_57D6FE(this+138)`).
  - `SnapToGrid` (`0x005BDBA3`, vtable `+0x8C`) registers `CSensorTrigger` on map, moves to `(40*col, 40*row)`, sets `slide_state = 4`, and `slide_blocked = 1`.

## Class / state (`CGOSnowBomb` -> `GOSnowBomb` in `Client/sim/bomb/go_snow_bomb.gd`)

Extends `GOGameBomb` (`Client/sim/bomb/go_game_bomb.gd`). Composes the `88`-byte spline trajectory state (`this+552..+639`) inline or via an inner helper.
Evidence: `0x005BD6AF` (ctor), `0x005BD828` (`UpdateFriendlyTeam`), `0x005BD91C` (`Render`), `0x005BDC1D` (`DrawSnowballOverlay`), `0x005BDBA3` (`SnapToGrid`), `0x005BD3C7` (`InterpolateTrajectory`), `0x005BDA2A` (`StepSpline`), `0x00443EEF` / `0x007CD5D8` (pool allocators `sizeof = 0x2C0`), `0x00C367D4` (vtable).

| Offset | Original Field | Type | Default (`0x005BD6AF`) | Godot Property | Evidence |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `this+0x00..0x227` | `CGOGameBomb` | base (`552B`) | `sub_43E79D(this)` | *(inherited)* | `0x005BD6C0` |
| `this+0x228..0x27F` (`+138..+159`) | `CSplineArc88` | struct (`88B`) | `sub_57E265(this+138)` | `spline_points: Array[Vector2]`, `spline_dir: int = -1`, `spline_count: int = 15` | `0x005BD6E7`, `0x0057E265` |
| `this+0x280, +0x284` (`+160, +161`) | `m_nSnowCurX, Y` | `int32, int32` | `0, 0` | `snow_cur_x: int = 0`, `snow_cur_y: int = 0` | `0x005BD6F0..F6`, `0x005BD3D6` |
| `this+0x288, +0x28C` (`+162, +163`) | `m_nSnowDrawX, Y` | `int32, int32` | `0, 0` | `snow_draw_x: int = 0`, `snow_draw_y: int = 0` | `0x005BD6FC..702`, `0x005BD958` |
| `this+0x290, +0x294` (`+164, +165`) | `m_fSnowShadowX, Y` | `float32, float32` | `0.0, 0.0` | `snow_shadow_x: float = 0.0`, `snow_shadow_y: float = 0.0` | `0x005BD708..0E`, `0x005BDB6A` |
| `this+0x298, +0x29C` (`+166, +167`) | `m_nSnowLastX, Y` | `int32, int32` | `0, 0` | `snow_last_x: int = 0`, `snow_last_y: int = 0` | `0x005BD716..1C`, `0x005BD3D0` |
| `this+0x2A0, +0x2A4` (`+168, +169`) | `m_pTexEx1, m_pTexEx2` | `CUITexture*` x2 | `"Bomb/SnowBallEx1"`, `"Bomb/SnowBallEx2"` | `tex_ex1: String = "Bomb/SnowBallEx1"`, `tex_ex2: String = "Bomb/SnowBallEx2"` | `0x005BD766..78` |
| `this+0x2A8` (`+170`) | `m_bIsFriendlyTeam` | `int32` (`bool`) | `0` | `is_friendly_team: bool = false` | `0x005BD72E`, `0x005BD872` |
| `this+0x2AC..0x2B8` (`+171..+174`) | `m_nSnowOriginX, Y` | `int32` x4 | `0, 0, 0, 0` | `snow_origin_x: int = 0`, `snow_origin_y: int = 0` | `0x005BD734..4C`, `0x005BDAD3` |

## Formulas and constants (with addresses)
1. **Snowball Texture Selection (`0x005BD766..78`, `0x005BD9C2..CC`):**
   - `bomb_type == 10` -> `"Bomb/SnowBallEx2"`; otherwise -> `"Bomb/SnowBallEx1"`.
2. **Sub-Tick Snowball Interpolation (`0x005BD3C7`, `0x005BD3E4..0x005BD41B`):**
   - Same 30 ms integer formula as `CGameObject`:
     `x = last_x + elapsed_ms * (cur_x - last_x) / 30` (unless `last_x == -2147483648` sentinel).
3. **Catmull-Rom Spline Parameters (`0x0057E51F`, `0x0057E387`):**
   - `num_points = 15` (`0x0057E298`), midpoint control offset `y -= 10.0` (`dbl_C121B0 = 10.0`), `0.125 * 3.0 = 0.375` (`dbl_C300B0`, `dbl_C14050`).

## Flow / state machine
- Inherits `CGOGameBomb` lifecycle (`SpawnInit`, `Tick`) while overriding render (`0x005BD91C`, `0x005BDC1D`) and snap-to-grid (`0x005BDBA3`) for Snowball Fight projectiles.

## Enum mappings
- `0x00C7B88C` cardinal direction indices (`0=LEFT, 1=UP, 2=RIGHT, 3=DOWN` via `a5` in `0x005BDA2A`).
- **R2 `view/` evaluation:** `No` separate `view/` file required in M4 (`GOBombView` handles `GOBomb` hierarchy; `SnowBallEx1`/`SnowBallEx2` asset keys are exposed as properties on `GOSnowBomb` for Snowball mode view wiring in M8/M15).

## Test vectors (source: code-evidence)
1. **Defaults & Texture Keys (`0x005BD6AF`, `0x005BD9C2`):**
   - `var s := GOSnowBomb.new()` -> `s is GOGameBomb == true`, `s.tex_ex1 == "Bomb/SnowBallEx1"`, `s.tex_ex2 == "Bomb/SnowBallEx2"`, `s.get_active_snow_texture() == "Bomb/SnowBallEx1"`.
   - `s.bomb_type = 10` -> `s.get_active_snow_texture() == "Bomb/SnowBallEx2"`.
2. **Sub-Tick Interpolation (`0x005BD3C7`):**
   - `snow_last_x = 100, snow_cur_x = 160, elapsed_ms = 15` -> `100 + 15 * 60 / 30 == 130`.

## Functions covered (address list)
- `0x005BD6AF` `CGOSnowBomb::CGOSnowBomb` (ctor), `0x005BD7CE` deleting dtor
- `0x005BD828` `UpdateFriendlyTeam`, `0x005BD90D` `EnsureFriendlyTeam`
- `0x005BD91C` `Render` (`vftable+0x1C`), `0x005BDC1D` `DrawSnowballOverlay` (`vftable+0x40`)
- `0x005BDBA3` `SnapToGrid` (`vftable+0x8C`)
- `0x005BD3C7` `InterpolateSnowPos`, `0x005BDA2A` (`0x005BDAA3`) `StepSnowSpline`
- `0x0057E265`, `0x0057E2E1`, `0x0057E51F`, `0x0057E387`, `0x0057DDF1`, `0x0057D833`, `0x0057DC78` (shared 88-byte spline helper)
- `0x00443EEF`, `0x007CD5D8` (pool allocators confirming `sizeof = 0x2C0`)

## UNKNOWN
1. **UNKNOWN:** Exact `sub_5BD59B`, `sub_57DB73`, `sub_57D981`, `sub_57DC9F` sub-helpers inside `0x005BDA2A` and exact `sub_8D9045` draw parameters in `0x005BDC1D` (Snowball shadow/sprite screen blit).
