# CGOHiddenCatchBomber

## Behavior summary
- Player bomber avatar specialized for **HiddenCatch** mode.
- Extends `CGOGameBomber` (`sub_5B231F` ctor, `sub_5AF829` dtor) and owns an optional `CGOHiddenCatchBombPointEffect*` (`this[3151]`) plus `this[3150]` (`0`).
- On item acquisition (`0x0048A8A4`), calls `CGOGameBomber::AcquireItem` (`sub_597F30`); if the item is `"Item/ItemHCHint"`, transmits packet opcode `222` (`sub_88851B(222)`). If the bomber passes local/active check (`vtable+56` on `+1536`), allocates `CGOHiddenCatchBombPointEffect(this, 1)` (`0x00576D04`), configures `(0, 30, 0)` (`sub_57565C`), and sets it valid (`vtable+12(1)`).
- On `StepAnim` (`0x0048A4E0`), if `point_effect` (`this[3151]`) is valid (`sub_58D4DA`), steps its animation (`vtable+84`) and repositions it to `(bomber_x - 19, bomber_y - 38)` (`vtable+104`) before calling `CGOGameBomber::StepAnim` (`sub_5B1472`).
- On `Render` (`0x0048A532`), renders `point_effect` (`vtable+28`) before calling `CGOGameBomber::Render` (`sub_5A700B`).
- **R2 `view/` evaluation:** `No` for `sim/` (`GOHiddenCatchBomber` tracks `point_effect` at `(x - 19, y - 38)` and `"Item/ItemHCHint"` -> opcode `222`); `view/` can optionally render `point_effect` above the bomber sprite.

## Class / state
- **Vtable:** `0x00C1CE64` (`CGOHiddenCatchBomber::vftable`)
- **Base class:** `CGOGameBomber` (`0x005B231F` ctor, `0x005AF829` dtor)

| Offset (DWORD index / bytes) | Field | Type | Init (`0x0048A3B3`) | Notes |
|---|---|---|---|---|
| `this[0..3149]` (`+0..+12599`) | `base` | `CGOGameBomber` | `sub_5B231F` | Base game bomber |
| `this[3150]` (`+12600`) | `m_nAuxState` | `int` | `0` | Unused/pad field |
| `this[3151]` (`+12604`) | `m_pPointEffect` | `CGOHiddenCatchBombPointEffect*` | `0` (created in `0x0048A8A4`, freed in `0x0048A43E`) | Overhead `"HiddenCatch/HC_BomberPoint"` effect |

## Formulas and constants
- Point effect offset from bomber position (`0x0048A4E0`):
  - `effect_x = bomber_x - 19`
  - `effect_y = bomber_y - 38`
- Hint item trigger (`0x0048A8A4`): item name `"Item/ItemHCHint"` -> sends packet opcode `222` (`sub_88851B(222)`).
- Point effect init call (`0x0048A8A4`): `sub_57565C(point_effect, 0, 30, 0)`.

## Flow / state machine
- **StepAnim (`0x0048A4E0`):**
```cpp
  v2 = (void *)this[3151];
  if ( v2 && sub_58D4DA(v2) )
  {
    (*(void (__thiscall **)(_DWORD))(*(_DWORD *)this[3151] + 84))(this[3151]);
    v3 = *(_DWORD *)this[3151];
    v6 = sub_59C500(this) - 38;
    v4 = sub_59C4F4(this);
    (*(void (__thiscall **)(_DWORD, int, int))(v3 + 104))(this[3151], v4 - 19, v6);
  }
  return sub_5B1472(this);
```
- **Render (`0x0048A532`):** renders `this[3151]` (`vtable+28`) then `sub_5A700B(this, a2)`.

## Enum mappings
- None.

## Test vectors
- `bomber.x = 200, bomber.y = 300` with valid `point_effect`: `step_anim()` updates `point_effect.pos` to `(181, 262)`.
- `acquire_item("Item/ItemHCHint")`: emits packet opcode `222`.

## Functions covered
- `0x0048A3B3`: `CGOHiddenCatchBomber::CGOHiddenCatchBomber`
- `0x0048A43E`: `CGOHiddenCatchBomber::~CGOHiddenCatchBomber`
- `0x0048A678`: `CGOHiddenCatchBomber::`scalar deleting destructor'
- `0x0048A4E0`: `CGOHiddenCatchBomber::StepAnim`
- `0x0048A532`: `CGOHiddenCatchBomber::Render`
- `0x0048A8A4`: `CGOHiddenCatchBomber::OnAcquireItem` (`"Item/ItemHCHint"`, `point_effect` creation)

## UNKNOWN
- Exact meaning of `this[3150]` (initialized to `0` in `0x0048A3B3`, not referenced in the inspected functions) and `sub_57565C(0, 30, 0)` parameters on `CGOHiddenCatchBombPointEffect`.
