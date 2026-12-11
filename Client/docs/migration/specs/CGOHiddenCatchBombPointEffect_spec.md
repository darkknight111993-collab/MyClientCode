# CGOHiddenCatchBombPointEffect

## Behavior summary
- Overhead point/indicator effect attached to a `CGOHiddenCatchBomber` in HiddenCatch mode.
- Extends `CGOBomberEffect` (`sub_576189` ctor, `sub_488B8E` dtor), hardcoding resource path `"HiddenCatch/HC_BomberPoint"` in `0x00576D04` while forwarding `owner` (`a2`) and `persist` (`a3`) to `CGOBomberEffect`.
- Constructed by `CGOHiddenCatchBomber` (`0x0048A8A4`) as a `0xB4` (180-byte) object with `persist = 1`, positioned at `(bomber_x - 19, bomber_y - 38)` every `StepAnim` tick (`0x0048A4E0`).
- **R2 `view/` evaluation:** `No` — inherits `GOBomberEffect` lifecycle in `sim/`; optional `view/` sprite binding for `"HiddenCatch/HC_BomberPoint"` if HiddenCatch mode is rendered.

## Class / state
- **Vtable:** `0x00C2F4AC` (`CGOHiddenCatchBombPointEffect::vftable`, interface `+8`: `0x00C2F4A4`)
- **Base class:** `CGOBomberEffect` (`0x00576189` ctor, `0x00488B8E` dtor)
- **Size:** `0xB4` (180 bytes / 45 DWORDs, same as `CGOBomberEffect`)

| Offset (DWORD index / bytes) | Field | Type | Init (`0x00576D04` -> `0x00576189`) | Notes |
|---|---|---|---|---|
| `this[0..35]` (`+0..+143`) | `base` | `CGameObject` | `sub_58D298` | Base game object |
| `this[36..42]` (`+144..+171`) | `m_strEffectName` | `std::string` | `"HiddenCatch/HC_BomberPoint"` | Fixed asset path |
| `this[43]` (`+172`) | `m_pOwner` | `CGOBomber*` | `a2` | Owning bomber (`CGOHiddenCatchBomber*`) |
| `this[44]` (`+176`) | `m_bPersist` | `bool` / `int` | `a3` | `1` when spawned in `0x0048A8A4` |

## Formulas and constants
- Fixed effect asset string: `"HiddenCatch/HC_BomberPoint"` (`0x00576D04`).
- `CGOBomberEffect` (`0x00576189`) sets `this[43] = owner`, `this[44] = persist`.

## Flow / state machine
- **Constructor (`0x00576D04`):**
```cpp
void __thiscall sub_576D04(int *this, int a2, int a3)
{
  sub_4015E9(v4, (unsigned int)aHiddencatchHcB_5); // "HiddenCatch/HC_BomberPoint"
  sub_576189(this, a2, v4, a3);
  *this = (int)&CGOHiddenCatchBombPointEffect::`vftable';
  this[2] = (int)&CGOHiddenCatchBombPointEffect::`vftable';
}
```
- **Destructor (`0x00575DB7`):** restores vtables and calls `CGOBomberEffect::~CGOBomberEffect` (`sub_488B8E`).

## Enum mappings
- None.

## Test vectors
- `GOHiddenCatchBombPointEffect.new(owner, true)` -> `effect_name == "HiddenCatch/HC_BomberPoint"`, `owner_bomber == owner`, `persist == true`.

## Functions covered
- `0x00576D04`: `CGOHiddenCatchBombPointEffect::CGOHiddenCatchBombPointEffect`
- `0x00575DB7`: `CGOHiddenCatchBombPointEffect::~CGOHiddenCatchBombPointEffect`
- `0x00576189`: `CGOBomberEffect::CGOBomberEffect` (base reference)

## UNKNOWN
- Whether `CGOHiddenCatchBombPointEffect` overrides `Init`/`StepAnim`/`Render` via vtable `0x00C2F4AC` beyond `CGOBomberEffect` (`0x00575E3C` / `0x0057614B` not inspected beyond dtor; inspect vtable `0x00C2F4AC` if custom numeric/score rendering is required).
