# `CGOEffectEatItem`

## Behavior summary
`CGOEffectEatItem` (`sizeof = 180` bytes / `0xB4` allocated at `0x007D3CFE`, primary vtable `0x00C6A71C`, secondary vtable `0x00C6A714`, inherits **`CGOBomberEffect`** `0x00576189` -> `CGameObject`) is a specialized one-shot bomber effect instantiated in `sub_7D3CDE` (`0x007D3D11`) using the `"Item/DarkHeroRewardEffect"` template (`0x00C330D4`).
It adds no new fields or vtable overrides beyond `CGOBomberEffect` (`Draw = 0x00575295`, `StepAnim = 0x0057494E`, `Init = 0x0057565C`).

## Class / state (`CGOEffectEatItem` -> `GOEffectEatItem` in `Client/sim/entity/go_effect_eat_item.gd`)

Extends `GOEffect` (`Client/sim/entity/go_effect.gd`, which models `CGOBomberEffect` state in M2).
Evidence: Constructor `0x007DCE34`, Destructor `0x007DCC5F`, vtable `0x00C6A71C`, caller `0x007D3CDE` (`0x007D3D11`).

- No additional fields beyond `CGOBomberEffect` (`effect_template = "Item/DarkHeroRewardEffect"`, `persist_on_end = false`).

## Formulas and constants (with addresses)
1. **Constructor (`0x007DCE34(this, int owner)`):**
   ```c
   CGOBomberEffect::CGOBomberEffect(this, owner, "Item/DarkHeroRewardEffect", 0); // 0x7dce62
   *this = &CGOEffectEatItem::`vftable';   // 0x00C6A71C (0x7dce77)
   this[2] = &CGOEffectEatItem::`vftable'; // 0x00C6A714 (0x7dce7d)
   ```
2. **Destructor (`0x007DCC5F`):**
   - Sets vtables and delegates to `~CGOBomberEffect` (`0x00488B8E`).
3. **Vtable (`0x00C6A71C`):**
   - `+0x1C` (`Draw`): `0x00575295` (`CGOBomberEffect::Draw`)
   - `+0x54` (`StepAnim`): `0x0057494E` (`CGOBomberEffect::StepAnim`)

## Flow / state machine
- Spawned at `0x007D3D11` (`sub_7D3CDE`) when `a2 != 0`, initialized via `CGOBomberEffect::Init` (`0x0057565C`), tracks owner until `ANIM_END (2)` (`0x0057494E`).

## Enum mappings
- None.

## Test vectors (source: code-evidence)
1. **Constructor & Template (`0x007DCE34`):**
   - `var e = GOEffectEatItem.new(owner)` -> `e.effect_template == "Item/DarkHeroRewardEffect"`, `e.persist_on_end == false`, `e.owner == owner`.

## Functions covered (address list)
- `0x007DCE34` `CGOEffectEatItem::CGOEffectEatItem` (ctor)
- `0x007DCC5F` `CGOEffectEatItem::~CGOEffectEatItem` (dtor)
- `0x00C6A71C` `??_7CGOEffectEatItem@@6B@` (vtable: inherits `0x00575295`, `0x0057494E`)
- Caller: `0x007D3CDE` (`0x007D3D11`)

## UNKNOWN
1. None — all constructor, destructor, and inherited `CGOBomberEffect` slots verified in `.i64`.
2. **R2 `view/` evaluation:** `No` dedicated `view/` adapter needed (`0x00575295`).
