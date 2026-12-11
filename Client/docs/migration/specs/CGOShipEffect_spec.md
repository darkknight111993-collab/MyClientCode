# `CGOShipEffect`

## Behavior summary
`CGOShipEffect` (`sizeof = 148` bytes / `0x94` allocated for derived `CGOShipEffectSharkEatBomb` at `0x005BCA1D`, primary vtable `0x00C364D4`, secondary vtable `0x00C364CC`, RTTI `.?AVCGOShipEffect@@` at `0x00CBA904` -> `CGameObject`) is the base class for rideable mount visual effects (`CGOShipEffectSharkEatBomb`, M5) attached to a `CGOShip*` (`this[36]`).
It adds a single `CGOShip*` owner pointer at `this+0x90` (`this[36]`) and inherits `CGameObject::Draw` (`0x0058DA94`) and `CGameObject::StepAnim` (`0x0058DF45`) unchanged.

## Class / state (`CGOShipEffect` -> `GOShipEffect` in `Client/sim/entity/go_ship_effect.gd`)

Extends `GameObject` (`Client/sim/game_object.gd`).
Evidence: Constructor `0x005BC0DC`, Destructor `0x005BC11A`, Derived ctor `0x005BC14E` (`CGOShipEffectSharkEatBomb`), vtable `0x00C364D4`.

| Offset | Original Field | Type | Default (`0x005BC0DC`) | Godot Property | Evidence |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `this+0x90` (`[36]`) | `m_pOwnerShip` | `CGOShip*` | `a2` (`null` if omitted) | `owner_ship: GOShip` | `0x005BC106` |

## Formulas and constants (with addresses)
1. **Constructor (`0x005BC0DC(this, int a2)`):**
   ```c
   sub_58D298(this);                      // CGameObject::CGameObject (0x5bc0ed)
   *this = &CGOShipEffect::`vftable';     // 0x00C364D4 (0x5bc0f9)
   this[2] = &off_C364CC;                 // 0x5bc0ff
   this[36] = a2;                         // 0x5bc106
   ```
2. **Vtable (`0x00C364D4`):**
   - `+0x1C` (`Draw`): `0x0058DA94` (`CGameObject::Draw`)
   - `+0x54` (`StepAnim`): `0x0058DF45` (`CGameObject::StepAnim`)

## Flow / state machine
- Base effect wrapper owned by `GOShip`; concrete activation and animation transitions are implemented in derived `CGOShipEffectSharkEatBomb` (M5).

## Enum mappings
- `AssetEnums.EShipId` (owner ship reference).

## Test vectors (source: code-evidence)
1. **Constructor (`0x005BC0DC`):**
   - `var se = GOShipEffect.new(ship)` -> `se.owner_ship == ship`, `se is GameObject == true`.

## Functions covered (address list)
- `0x005BC0DC` `CGOShipEffect::CGOShipEffect` (ctor)
- `0x005BC11A` `CGOShipEffect::~CGOShipEffect` (dtor)
- `0x00C364D4` `??_7CGOShipEffect@@6B@` (vtable)
- Derived caller: `0x005BC14E` (`CGOShipEffectSharkEatBomb::CGOShipEffectSharkEatBomb`)

## UNKNOWN
1. None — all fields and vtable slots verified in `.i64`.
2. **R2 `view/` evaluation:** `No` dedicated `view/` adapter needed (`0x0058DA94` `CGameObject::Draw`).
