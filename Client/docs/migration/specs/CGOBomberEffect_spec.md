# `CGOBomberEffect`

## Behavior summary
`CGOBomberEffect` (`sizeof = 180` bytes / `0xB4`, primary vtable `0x00C2F5CC`, secondary vtable `0x00C2F5C4`, RTTI `.?AVCGOBomberEffect@@` at `0x00CAA608` -> `CGameObject`) is the transient bomber-attached effect class (also inherited by M2 `CGOEffectEatItem`, `CGOEffectHPRecover`, `CGOEffectPowerUp`).
During `Init` (`0x0057565C`), it binds `effect_template` (`this+36`), validates the template (`sub_58D76E`) and RTTI-casts `owner` (`this[43]`) to `CGOBomber*`, snaps position to `(owner.pos_x, owner.pos_y)`, and activates (`valid = true`).
During `StepAnim` (`0x0057494E`), if `!persist_on_end && CGameObject::StepAnim() == 2` (`ANIM_END`), it deactivates (`valid = false`) and returns `2`; otherwise it tracks `owner` position each tick while `owner` remains valid.
During `Draw` (`0x00575295`), if valid, it pushes camera offset (`sub_6E3D50`) and delegates to `CGameObject::Draw`.

## Class / state (`CGOBomberEffect` -> `GOBomberEffect` in `Client/sim/bomber/go_bomber_effect.gd`)

Extends `GameObject` (`Client/sim/game_object.gd`).
Evidence: Constructor `0x00576189`, Destructor `0x00488B8E`, `Init` `0x0057565C`, `Draw` `0x00575295`, `StepAnim` `0x0057494E`, vtable `0x00C2F5CC`.

| Offset | Original Field | Type | Default (`0x00576189`) | Godot Property | Evidence |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `this+0x90..0xA8` (`+36`) | `m_strEffectTemplate` | `std::string` | `a3` | `effect_template: String` | `0x005761B9`, `0x00575672` |
| `this+0xAC` (`[43]`) | `m_pOwner` | `CGameObject*` | `a2` | `owner: GameObject` | `0x005761C5`, `0x0057498D` |
| `this+0xB0` (`[44]`) | `m_bPersistOnEnd` | `int` (`bool`) | `a4` | `persist_on_end: bool = false` | `0x005761CE`, `0x0057496B` |

## Formulas and constants (with addresses)
1. **Init (`0x0057565C`):**
   - Binds `effect_template` (`vtable+20`); if `!sub_58D76E` or `!owner` or `!owner.is_valid()`: sets `valid = false` (`0x00575686`, `0x005756DC`).
   - Otherwise calls `SetPos(owner.pos_x, owner.pos_y)` (`0x005756D0`) and `SetValid(1)` (`0x005756E1`).
2. **StepAnim (`0x0057494E` — vtable `+0x54`):**
   ```c
   v2 = CGameObject::StepAnim(this);          // 0x574956
   if (!this[44] && v2 == 2) {                // 0x57496b
     SetValid(this, 0);                       // 0x574972
     return 2;
   }
   if (owner && IsValid(owner))               // 0x574999..9d
     SetPos(this, owner.pos_x, owner.pos_y);  // 0x5749bc
   return v2;
   ```
3. **Draw (`0x00575295` — vtable `+0x1C`):**
   - If `IsValid(this)`: pushes stage camera offset (`sub_6E3D50`) and calls `CGameObject::Draw` (`0x005752E5`).

## Flow / state machine
- **One-Shot (`persist_on_end == false`):** `Init` -> tracks `owner` position -> `valid = false` on `ANIM_END (2)`.
- **Looping (`persist_on_end == true`):** `Init` -> tracks `owner` position indefinitely across animation loops until explicitly hidden/destroyed.

## Enum mappings
- None.

## Test vectors (source: code-evidence)
1. **Init & Tracking (`0x0057565C`, `0x0057494E`):**
   - `owner` valid at `(40, 80)`: `init_bomber_effect()` -> `pos == (40, 80)`, `is_valid == true`.
   - `owner = null`: `init_bomber_effect()` -> `is_valid == false`.
   - `persist_on_end = false` and `StepAnim` returns `2`: `is_valid == false`, returns `2`.
   - `persist_on_end = true` and `StepAnim` returns `2`: `is_valid == true`, tracks updated `(owner.pos_x, owner.pos_y)`.

## Functions covered (address list)
- `0x00576189` `CGOBomberEffect::CGOBomberEffect` (ctor), `0x00488B8E` `~CGOBomberEffect` (dtor)
- `0x0057565C` `CGOBomberEffect::Init`
- `0x00575295` `CGOBomberEffect::Draw` (`vftable+0x1C`)
- `0x0057494E` `CGOBomberEffect::StepAnim` (`vftable+0x54`)
- `0x00C2F5CC` `??_7CGOBomberEffect@@6B@` (vtable)

## UNKNOWN
1. None — all methods and vtable slots verified in `.i64`.
2. **R2 `view/` evaluation:** `No` dedicated `view/` adapter needed (`0x00575295` delegates to `CGameObject::Draw` with camera offset).
