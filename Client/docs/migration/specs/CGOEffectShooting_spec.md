# `CGOEffectShooting`

## Behavior summary
`CGOEffectShooting` (`sizeof = 152` bytes / `0x98` allocated at `0x007D3EC2` and `0x007D3ED7`, primary vtable `0x00C6A2BC`, secondary vtable `0x00C6A2B0`, RTTI `.?AVCGOEffectShooting@@` at `0x00CCC77C` -> **`CGameObject`** directly) is the directional muzzle/shooting flash effect (`"Monster2nd/Effect_Shooting_R"` / `"_L"`) spawned by a monster/boss (`this[36]`) via `sub_7D3E91`.
`Init` (`0x007DC529`) selects `"Monster2nd/Effect_Shooting_R"` when `facing_right != 0` (`this[37]`) or `"Monster2nd/Effect_Shooting_L"` when `0`, and activates the effect.
`StepAnim` (`0x007DC553`) advances `CGameObject::StepAnim` and deactivates (`valid = false`) on `ANIM_END (2)`.
`Draw` (`0x007DC8CA`) tracks the owner's interpolated position (`sub_58D66D(owner, &x, &y)`) with offset `(x + 60, y - 31)` when `facing_right != 0` or `(x - 23, y - 31)` when `0`.

## Class / state (`CGOEffectShooting` -> `GOEffectShooting` in `Client/sim/entity/go_effect_shooting.gd`)

Extends `GOEffect` (`Client/sim/entity/go_effect.gd` per `SPEC.md` §5 M2; binary RTTI `0x00CCC77C` extends `CGameObject` directly).
Evidence: Constructor `0x007DC4B7`, Deleting dtor `0x007DC8AB`, `Init` `0x007DC529`, `StepAnim` `0x007DC553`, `Draw` `0x007DC8CA`, vtable `0x00C6A2BC`, caller `0x007D3E91`.

| Offset | Original Field | Type | Default (`0x007DC4B7`) | Godot Property | Evidence |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `this+0x90` (`[36]`) | `m_pOwner` | `CGameObject*` | `a2` | `owner: GameObject` | `0x007DC4D4`, `0x007DC905` |
| `this+0x94` (`[37]`) | `m_bFacingRight` | `int` (`bool`) | `a3` | `facing_right: bool` | `0x007DC4EA`, `0x007DC52C`, `0x007DC933` |

## Formulas and constants (with addresses)
1. **Init (`0x007DC529`):**
   - If `facing_right != 0`: binds `"Monster2nd/Effect_Shooting_R"` (`0x00C6A340` at `0x007DC545`).
   - Else: binds `"Monster2nd/Effect_Shooting_L"` (`0x00C6A360` at `0x007DC53E`).
   - Sets `valid = true` (`0x007DC551`).
2. **StepAnim (`0x007DC553` — vtable `+0x54`):**
   ```c
   v2 = CGameObject::StepAnim(this); // 0x7dc55c
   if (v2 == 2) SetValid(this, 0);   // 0x7dc561..69
   return v2;
   ```
3. **Draw Offset (`0x007DC8CA` — vtable `+0x1C`):**
   - If `owner && IsValid(owner)`:
     - Reads interpolated owner pos `(ox, oy)` (`0x007DC92E`).
     - `draw_x = facing_right ? (ox + 60) : (ox - 23)` (`0x007DC93C..42`).
     - `draw_y = oy - 31` (`0x007DC946`).
     - Calls `sub_58DD54(this, a2, draw_x, draw_y)` (`0x007DC953`).

## Flow / state machine
- **Spawn (`0x007D3E91`):** Only spawns when `a2 > 0 && a3 > 0`, selecting `facing_right` from `owner->vtable+248()`.
- **Update (`0x007DC553`):** Auto-deactivates (`valid = false`) on `ANIM_END (2)`.

## Enum mappings
- None.

## Test vectors (source: code-evidence)
1. **Direction Selection & Draw Offsets (`0x007DC529`, `0x007DC8CA`):**
   - `facing_right = true`, owner at `(200, 300)` -> template `"Monster2nd/Effect_Shooting_R"`, offset `(260, 269)`.
   - `facing_right = false`, owner at `(200, 300)` -> template `"Monster2nd/Effect_Shooting_L"`, offset `(177, 269)`.
2. **Completion (`0x007DC553`):**
   - When base `step_anim()` returns `2`: `is_valid == false`.

## Functions covered (address list)
- `0x007DC4B7` `CGOEffectShooting::CGOEffectShooting` (ctor), `0x007DC8AB` deleting dtor
- `0x007DC529` `CGOEffectShooting::Init`
- `0x007DC553` `CGOEffectShooting::StepAnim` (`vftable+0x54`)
- `0x007DC8CA` `CGOEffectShooting::Draw` (`vftable+0x1C`)
- `0x00C6A2BC` `??_7CGOEffectShooting@@6B@` (vtable)
- Caller: `0x007D3E91` (`0x007D3ECF` / `0x007D3EE8`)

## UNKNOWN
1. None — all methods and draw offsets verified in `.i64`.
2. **R2 `view/` evaluation:** `No` dedicated `view/` adapter needed in `SPEC.md` §5 M2 (offset helper `get_draw_position()` cleanly exposed in `sim/`).
