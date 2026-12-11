# `CGOEffectHPRecover`

## Behavior summary
`CGOEffectHPRecover` (primary vtable `0x00C6A68C`, secondary vtable `0x00C6A684`, RTTI `.?AVCGOEffectHPRecover@@` at `0x00CCC984` -> **`CGOBomberEffect`** `0x00576189` -> `CGameObject`) is a specialized one-shot bomber effect instantiated at `0x007D5050` (`sub_7D5000`) and `0x007DC120` (`sub_7DBE7B`) using the `"Monster2nd/Effect_Recovery"` template (`0x00C6A8C0`).
It adds no new fields or vtable overrides beyond `CGOBomberEffect` (`Draw = 0x00575295`, `StepAnim = 0x0057494E`, `Init = 0x0057565C`).

## Class / state (`CGOEffectHPRecover` -> `GOEffectHPRecover` in `Client/sim/entity/go_effect_hp_recover.gd`)

Extends `GOEffect` (`Client/sim/entity/go_effect.gd`, which models `CGOBomberEffect` state in M2).
Evidence: Constructor `0x007DCDD6`, Destructor `0x007DCC2C`, RTTI `0x00CCC984`, vtable `0x00C6A68C`.

- No additional fields beyond `CGOBomberEffect` (`effect_template = "Monster2nd/Effect_Recovery"`, `persist_on_end = false`).

## Formulas and constants (with addresses)
1. **Constructor (`0x007DCDD6(this, int owner)`):**
   ```c
   CGOBomberEffect::CGOBomberEffect(this, owner, "Monster2nd/Effect_Recovery", 0); // 0x7dce04
   *this = &CGOEffectHPRecover::`vftable';   // 0x00C6A68C (0x7dce19)
   this[2] = &CGOEffectHPRecover::`vftable'; // 0x00C6A684 (0x7dce1f)
   ```
2. **Destructor (`0x007DCC2C`):**
   - Sets vtables and delegates to `~CGOBomberEffect` (`0x00488B8E`).
3. **Vtable (`0x00C6A68C`):**
   - `+0x1C` (`Draw`): `0x00575295` (`CGOBomberEffect::Draw`)
   - `+0x54` (`StepAnim`): `0x0057494E` (`CGOBomberEffect::StepAnim`)

## Flow / state machine
- Initialized via `CGOBomberEffect::Init` (`0x0057565C`), tracks `owner` position while playing `"Monster2nd/Effect_Recovery"` until `ANIM_END (2)` (`0x0057494E`).

## Enum mappings
- None.

## Test vectors (source: code-evidence)
1. **Constructor & Template (`0x007DCDD6`):**
   - `var e = GOEffectHPRecover.new(owner)` -> `e.effect_template == "Monster2nd/Effect_Recovery"`, `e.persist_on_end == false`, `e.owner == owner`.

## Functions covered (address list)
- `0x007DCDD6` `CGOEffectHPRecover::CGOEffectHPRecover` (ctor)
- `0x007DCC2C` `CGOEffectHPRecover::~CGOEffectHPRecover` (dtor)
- `0x00C6A68C` `??_7CGOEffectHPRecover@@6B@` (vtable: inherits `0x00575295`, `0x0057494E`)
- Callers: `0x007D5000` (`0x007D5050`), `0x007DBE7B` (`0x007DC120`)

## UNKNOWN
1. None — all constructor, destructor, and inherited `CGOBomberEffect` slots verified in `.i64`.
2. **R2 `view/` evaluation:** `No` dedicated `view/` adapter needed (`0x00575295`).
