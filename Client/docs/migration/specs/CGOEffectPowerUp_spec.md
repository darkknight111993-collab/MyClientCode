# `CGOEffectPowerUp`

## Behavior summary
`CGOEffectPowerUp` (primary vtable `0x00C6A7AC`, secondary vtable `0x00C6A7A4`, inherits **`CGOBomberEffect`** `0x00576189` -> `CGameObject`) is a specialized one-shot bomber effect instantiated at `0x007D3C18` (`sub_7D3BF0`) using the `"Monster2nd/Effect_PowerUp"` template (`0x00C6A8DC`).
It adds no new fields or vtable overrides beyond `CGOBomberEffect` (`Draw = 0x00575295`, `StepAnim = 0x0057494E`, `Init = 0x0057565C`).

## Class / state (`CGOEffectPowerUp` -> `GOEffectPowerUp` in `Client/sim/entity/go_effect_power_up.gd`)

Extends `GOEffect` (`Client/sim/entity/go_effect.gd`, which models `CGOBomberEffect` state in M2).
Evidence: Constructor `0x007DCE92`, Destructor `0x007DCC92`, vtable `0x00C6A7AC`, caller `0x007D3BF0` (`0x007D3C18`).

- No additional fields beyond `CGOBomberEffect` (`effect_template = "Monster2nd/Effect_PowerUp"`, `persist_on_end = false`).

## Formulas and constants (with addresses)
1. **Constructor (`0x007DCE92(this, int owner)`):**
   ```c
   CGOBomberEffect::CGOBomberEffect(this, owner, "Monster2nd/Effect_PowerUp", 0); // 0x7dcec0
   *this = &off_C6A7AC;                    // 0x00C6A7AC (0x7dced5)
   this[2] = &CGOEffectPowerUp::`vftable'; // 0x00C6A7A4 (0x7dcedb)
   ```
2. **Destructor (`0x007DCC92`):**
   - Sets vtables and delegates to `~CGOBomberEffect` (`0x00488B8E`).
3. **Vtable (`0x00C6A7AC`):**
   - `+0x1C` (`Draw`): `0x00575295` (`CGOBomberEffect::Draw`)
   - `+0x54` (`StepAnim`): `0x0057494E` (`CGOBomberEffect::StepAnim`)

## Flow / state machine
- Initialized via `CGOBomberEffect::Init` (`0x0057565C`), tracks `owner` position while playing `"Monster2nd/Effect_PowerUp"` until `ANIM_END (2)` (`0x0057494E`).

## Enum mappings
- None.

## Test vectors (source: code-evidence)
1. **Constructor & Template (`0x007DCE92`):**
   - `var e = GOEffectPowerUp.new(owner)` -> `e.effect_template == "Monster2nd/Effect_PowerUp"`, `e.persist_on_end == false`, `e.owner == owner`.

## Functions covered (address list)
- `0x007DCE92` `CGOEffectPowerUp::CGOEffectPowerUp` (ctor)
- `0x007DCC92` `CGOEffectPowerUp::~CGOEffectPowerUp` (dtor)
- `0x00C6A7AC` `??_7CGOEffectPowerUp@@6B@` (vtable: inherits `0x00575295`, `0x0057494E`)
- Caller: `0x007D3BF0` (`0x007D3C18`)

## UNKNOWN
1. None — all constructor, destructor, and inherited `CGOBomberEffect` slots verified in `.i64`.
2. **R2 `view/` evaluation:** `No` dedicated `view/` adapter needed (`0x00575295`).
