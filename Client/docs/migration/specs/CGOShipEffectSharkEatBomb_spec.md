# `CGOShipEffectSharkEatBomb`

## Behavior summary
`CGOShipEffectSharkEatBomb` (`sizeof = 148` bytes / `0x94` at `0x005BCA1D`, primary vtable `0x00C3656C`, `IEffectRegister` sub-vtable `0x00C36560`, ctor `0x005BC14E`, dtor `0x005BC186`, deleting dtor `0x005BC2A9`, RTTI `0x00E301F0` -> `CGOShipEffect` -> `CGameObject`) plays the Shark mount's bomb-eating overlay animation (`"Effect/ShipEffect_EatBomb01"`).
- **Inheritance (`0x005BC14E`):** Calls `CGOShipEffect::CGOShipEffect(this, a2)` (`0x005BC0DC`, M2 `GOShipEffect`), storing `owner_ship` at `this+144` (`this[36]`).
- **Trigger (`0x005BC3BD` at `vtable+0x84`):** If `owner_ship == null`, deactivates (`SetValid(0)`). Otherwise binds `"Effect/ShipEffect_EatBomb01"` (`0x00C365F4`), activates (`SetValid(1)`), snaps position to `(ship_interp_x + 20, ship_interp_y + 35)` (`0x005BC1B1`), and sets state to `ship.state % 4` (`0x005BC1F2`).
- **Tick (`0x005BC2F0` at `vtable+0x54`):** If `owner_ship == null`, deactivates and returns `0`. Otherwise updates position and direction state to match `owner_ship`, advances `CGameObject::StepAnim` (`0x0058DF45`), and deactivates (`SetValid(0)`) when `StepAnim() == 2` (`ANIM_END`).
- **Render (`0x00C3656C+0x1C`):** Uses `CGameObject::Draw` (`0x0058DA94`) unchanged (and `+0x18` `0x005BC145` wraps `sub_58DD54`).

## Class / state (`CGOShipEffectSharkEatBomb` -> `GOShipEffectSharkEatBomb` in `Client/sim/bomb/go_ship_effect_shark_eat_bomb.gd`)

Extends `GOShipEffect` (`Client/sim/entity/go_ship_effect.gd`).
Evidence: `0x005BC14E` (ctor), `0x005BC186` (dtor), `0x005BC2A9` (deleting dtor), `0x005BC3BD` (`Trigger`), `0x005BC2F0` (`StepAnim`), `0x005BC1B1` (`SyncShipPos`), `0x005BC2C8` / `0x005BC1F2` (`SyncShipDir`), `0x005BC88E` (caller `ship_type == 16`), `0x00C3656C` (vtable).

| Offset | Original Field | Type | Default (`0x005BC14E`) | Godot Property | Evidence |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `this+0x00..0x93` | `CGOShipEffect` (`CGameObject` + `owner_ship`) | base (`148B`) | `sub_5BC0DC(this, a2)` | *(inherited `owner_ship`)* | `0x005BC162` |

## Formulas and constants (with addresses)
1. **Asset & Position Offset (`0x005BC3BD`, `0x005BC1B1`):**
   - Template: `"Effect/ShipEffect_EatBomb01"` (`0x00C365F4`).
   - Anchor offset relative to `owner_ship` interpolated pos: `(+20, +35)` (`0x005BC1EF`).
2. **Ship State -> 4-Way Direction (`0x005BC1F2`):**
   - `ship_dir = ship_state % 4` (`{0,4,8,12} -> 0`, `{1,5,9,13} -> 1`, `{2,6,10,14} -> 2`, `else -> 3`; applied via `SetState(this, ship_dir)` at `0x005BC2DD`, `vtable+0x60`).
3. **One-Shot Deactivation (`0x005BC2F0`):**
   - Deactivates when `owner_ship == null` or `CGameObject::StepAnim() == 2` (`0x005BC320..28`).

## Flow / state machine
- **Trigger (`0x005BC3BD`):** bind `"Effect/ShipEffect_EatBomb01"` -> `is_valid = true` -> sync pos `(+20, +35)` & dir (`ship.state % 4`).
- **Tick (`0x005BC2F0`):** sync pos & dir -> `step_anim()` -> on `2` (`ANIM_END`), `is_valid = false`.

## Enum mappings
- `AssetEnums.EShipId` (`ship_type == 16` Shark ship in `0x005BCA16`).
- **R2 `view/` evaluation:** `No` `view/` adapter needed (`0x00C3656C+0x1C` is `0x0058DA94` `CGameObject::Draw`).

## Test vectors (source: code-evidence)
1. **Trigger & Tracking (`0x005BC3BD`, `0x005BC1B1`, `0x005BC1F2`):**
   - `ship` at `(100, 120)` with `state = 5`: `trigger()` sets `template_name == "Effect/ShipEffect_EatBomb01"`, `is_valid == true`, `pos == Vector2i(120, 155)`, `state == 1`.
2. **Anim Completion (`0x005BC2F0`):**
   - When `CGameObject::StepAnim()` returns `2`, `step_anim()` sets `is_valid == false`.

## Functions covered (address list)
- `0x005BC14E` `CGOShipEffectSharkEatBomb::CGOShipEffectSharkEatBomb` (ctor), `0x005BC186` (dtor), `0x005BC2A9` deleting dtor
- `0x005BC3BD` `Trigger` (`vftable+0x84`)
- `0x005BC2F0` `StepAnim` (`vftable+0x54`)
- `0x005BC1B1` `SyncShipPos`, `0x005BC2C8` `SyncShipDir`, `0x005BC1F2` `GetShipDir`
- `0x005BC145` `DrawAt` (`vftable+0x18`)
- `0x005BC88E` (caller allocating `0x94` bytes for ship type `16`)

## UNKNOWN
- None (all fields, offsets, and vtable behavior verified in `.i64`).
