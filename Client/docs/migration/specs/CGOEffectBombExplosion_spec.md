# `CGOEffectBombExplosion`

## Behavior summary
`CGOEffectBombExplosion` (`sizeof = 172` bytes / `0xAC` at `0x0057CAFE`, primary vtable `0x00C6A5FC`, `IEffectRegister` sub-vtable `0x00C6A5F4`, ctor `0x007DCD93`, dtor `0x007DCBE2`, deleting dtor `0x007DCCF8` -> `0x007DCD17`, thunk `0x007DCC57`, RTTI `0x00E462C0` -> `CGameObject`) is a one-shot explosion effect spawned at a screen/world position with a caller-supplied `ObjectTable` template path (e.g., `"Monster2nd/Effect_Explosion_L"`, `"Monster2nd/Effect_Explosion_R"`, `"Monster2nd/Effect_MonExplosion00..03"` in `0x0057CA5E` / `0x0057CCDD`).
- **Initialization (`0x007DCB7E`):** Reads stage camera offset (`sub_6E3D50`), adds `(x, y)` to form `(cam_x + x, cam_y + y)`, binds `effect_template` (`this+36` `std::string`), sets position, and activates (`SetValid(1)`).
- **Tick (`0x007DC499` at `vtable+0x54`):** Advances animation via `CGameObject::StepAnim` (`0x0058DF45`); when `StepAnim() == 2` (`ANIM_END`), calls `SetValid(0)`.
- **Render (`0x00C6A5FC+0x1C`):** Uses `CGameObject::Draw` (`0x0058DA94`) unchanged.

## Class / state (`CGOEffectBombExplosion` -> `GOEffectBombExplosion` in `Client/sim/bomb/go_effect_bomb_explosion.gd`)

Extends `GameObject` (`Client/sim/game_object.gd`).
Evidence: `0x007DCD93` (ctor), `0x007DCBE2` (dtor), `0x007DCCF8` / `0x007DCD17` (deleting dtor), `0x007DCB7E` (`Init`), `0x007DC499` (`StepAnim`), `0x0057CA5E` / `0x0057CCDD` (callers `0xAC` bytes), `0x00C6A5FC` (vtable).

| Offset | Original Field | Type | Default (`0x007DCD93`) | Godot Property | Evidence |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `this+0x00..0x8F` | `CGameObject` | base (`144B`) | `sub_58D298(this)` | *(inherited)* | `0x007DCDA4` |
| `this+0x90..0xAB` (`+36..+42`) | `m_strTemplate` | `std::string` (`28B`) | `a2` | `effect_template: String = ""` | `0x007DCDC3`, `0x007DCB7E` |

## Formulas and constants (with addresses)
1. **Init With Camera Offset (`0x007DCB7E`):**
   ```c
   sub_6E3D50(stage_ctx, &cam_pos);              // 0x7dcb99
   SetTemplate(this, effect_template, -1);       // 0x7dcbbf
   SetPos(this, cam_pos[0] + x, cam_pos[1] + y); // 0x7dcbcf
   SetValid(this, 1);                            // 0x7dcbdb
   ```
2. **One-Shot Animation End (`0x007DC499`):**
   ```c
   int r = CGameObject::StepAnim(this); // 0x7dc4a2
   if (r == 2)                          // 0x7dc4a7: ANIM_END
     SetValid(this, 0);                 // 0x7dc4af
   return r;
   ```

## Flow / state machine
- **Spawn:** `GOEffectBombExplosion.new(tpl)` -> `init_at(x, y, cam_offset)` -> binds template, sets `pos = (cam_x + x, cam_y + y)`, `is_valid = true`.
- **Tick:** `step_anim()` delegates to `GameObject.step_anim()`; on return `2` (`ANIM_END`), sets `is_valid = false`.

## Enum mappings
- None.
- **R2 `view/` evaluation (`view/bomb/go_bomb_explosion_view.gd`):** **`No` (keep gated OFF).** Vtable `0x00C6A5FC` slot `+0x1C` (`Draw`) is `0x0058DA94` (`CGameObject::Draw`) unchanged, so `GameObjectView` already provides exact render parity.

## Test vectors (source: code-evidence)
1. **Init & Position (`0x007DCD93`, `0x007DCB7E`):**
   - `var e := GOEffectBombExplosion.new("Monster2nd/Effect_Explosion_L")`; `e.init_at(100, 80, Vector2i(10, 20))` -> `e.template_name == "Monster2nd/Effect_Explosion_L"`, `e.pos_x == 110`, `e.pos_y == 100`, `e.is_valid == true`.
2. **One-Shot Deactivation (`0x007DC499`):**
   - With a 1-frame template (`delay = 1`), `step_anim()` returns `2` and sets `e.is_valid == false`.

## Functions covered (address list)
- `0x007DCD93` `CGOEffectBombExplosion::CGOEffectBombExplosion` (ctor)
- `0x007DCBE2` `~CGOEffectBombExplosion` (dtor), `0x007DCCF8` / `0x007DCD17` / `0x007DCC57` deleting dtors
- `0x007DCB7E` `Init`
- `0x007DC499` `StepAnim` (`vftable+0x54`)
- `0x0057CA5E`, `0x0057CCDD` (Monster 2nd callers allocating `0xAC` bytes)
- `0x00C6A5FC`, `0x00C6A5F4` (vtables)

## UNKNOWN
- None (all vtable slots and runtime behavior verified in `.i64`).
