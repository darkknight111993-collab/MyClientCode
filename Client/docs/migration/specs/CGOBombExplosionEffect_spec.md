# `CGOBombExplosionEffect`

## Behavior summary
`CGOBombExplosionEffect` (`sizeof = 144` bytes / `0x90` at `0x007311F5`, primary vtable `0x00C3288C`, `IEffectRegister` sub-vtable `0x00C32884`, ctor `0x0058AE54`, dtor `0x00583A38` / `0x00583ABB`, deleting dtor `0x005894B2` / `0x005894D1` / `0x005845EE`, RTTI `0x00E2E184` -> `CGameObject`) is the custom-skin bomb explosion overlay spawned when bombs with an explosion deco ID (`this+312` > 0) detonate (`0x00731176`).
- **Template Formatting (`0x0058AE54` -> `0x005921EF` -> `0x005921A9`):** Formats `"BombExplosion/BombExplosion%03d"` from `exp_deco_id` and binds it via `CGameObject::SetTemplate`.
- **Activation (`0x00583A63`, called at `0x0073122B`):** Checks `HasTemplate()`; if missing, calls `SetValid(0)`. Otherwise calls `SetValid(1)`, `SetPos(x, y)`, and sets `do_not_repeat_flag = 1` (`sub_58D3AE(this, 1)`).
- **Tick (`0x00583A9D` at `vtable+0x54`):** Advances `CGameObject::StepAnim`; when it returns `3` (clamped at last frame because `do_not_repeat_flag == 1`), calls `SetValid(0)`.
- **Render (`0x00C3288C+0x1C`):** Uses `CGameObject::Draw` (`0x0058DA94`) unchanged.

## Class / state (`CGOBombExplosionEffect` -> `GOBombExplosionEffect` in `Client/sim/bomb/go_bomb_explosion_effect.gd`)

Extends `GameObject` (`Client/sim/game_object.gd`). Zero extra fields beyond `CGameObject` (`sizeof = 144` bytes / `0x90`).
Evidence: `0x0058AE54` (ctor), `0x00583A38` / `0x00583ABB` (dtor), `0x00583A63` (`ActivateAt`), `0x00583A9D` (`StepAnim`), `0x005921EF` / `0x005921A9` (format), `0x00731176` (caller), `0x00C3288C` (vtable).

| Offset | Original Field | Type | Default (`0x0058AE54`) | Godot Property | Evidence |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `this+0x00..0x8F` | `CGameObject` | base (`144B`) | `sub_58D298(this)` + `"BombExplosion/BombExplosion%03d"` | *(inherited)* | `0x0058AE68..9F` |

## Formulas and constants (with addresses)
1. **Explosion Deco Template Path (`0x005921A9`, `0x005921EF`):**
   - `format("BombExplosion/BombExplosion%03d", exp_deco_id)` (e.g., `1 -> "BombExplosion/BombExplosion001"`).
2. **Activation & One-Shot Clamp (`0x00583A63`, `0x00583A9D`):**
   ```c
   // 0x00583A63 ActivateAt(x, y)
   if (!HasTemplate(this)) return SetValid(this, 0);
   SetValid(this, 1);
   SetPos(this, x, y);
   sub_58D3AE(this, 1); // do_not_repeat_flag = 1
   // 0x00583A9D StepAnim (vtable+0x54)
   int r = CGameObject::StepAnim(this);
   if (r == 3) SetValid(this, 0); // clamped final frame -> deactivate
   return r;
   ```
3. **Associated Audio (`0x00731255`):** Caller formats `"Wave/BombExplosion%03d"` for `exp_deco_id`.

## Flow / state machine
- **Spawn:** `GOBombExplosionEffect.new(exp_deco_id)` -> `activate_at(x, y)` -> sets `do_not_repeat_flag = 1`, `is_valid = true`, `pos = (x, y)` -> `step_anim()` deactivates on return `3`.

## Enum mappings
- None.
- **R2 `view/` evaluation:** `No` `view/` adapter needed (`0x00C3288C+0x1C` is `0x0058DA94` `CGameObject::Draw`).

## Test vectors (source: code-evidence)
1. **Template Path (`0x005921EF`):**
   - `GOBombExplosionEffect.format_template(7)` == `"BombExplosion/BombExplosion007"`.
2. **One-Shot Lifecycle (`0x00583A63`, `0x00583A9D`):**
   - With valid 1-frame template (`delay = 1`): `activate_at(80, 119)` -> `do_not_repeat_flag == 1, is_valid == true`; `step_anim()` returns `3` and sets `is_valid == false`.

## Functions covered (address list)
- `0x0058AE54` `CGOBombExplosionEffect::CGOBombExplosionEffect` (ctor)
- `0x00583A38` / `0x00583ABB` `~CGOBombExplosionEffect` (dtor), `0x005894B2` / `0x005894D1` / `0x005845EE` deleting dtors
- `0x00583A63` `ActivateAt`, `0x00583A9D` `StepAnim` (`vftable+0x54`)
- `0x005921A9`, `0x005921EF` (`"BombExplosion/BombExplosion%03d"`)
- `0x00731176` (caller allocating `0x90` bytes)
- `0x00C3288C`, `0x00C32884` (vtables)

## UNKNOWN
- None (all fields, formatting, and vtable behavior verified in `.i64`).
