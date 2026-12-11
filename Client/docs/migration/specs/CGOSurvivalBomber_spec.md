# CGOSurvivalBomber

## Behavior summary
- Player bomber avatar specialized for **Survival mode**.
- Extends `CGOGameBomber` (`sub_5B231F` ctor, `sub_5AF829` dtor), adding `this[3150]` (`0`) and a `SecureInt` countdown field at `this[3151..3153]`.
- `StepAnim` (`0x0074CCDE`) executes `CGOGameBomber::StepAnim` (`sub_5B1472`) and, when the `SecureInt` (`this + 3151`) is `> 0`, decrements it by `1` (`sub_441CA2`).
- **R2 `view/` evaluation:** `No` — inherits `CGOGameBomber` rendering in `sim/`.

## Class / state
- **Vtable:** `0x00C5986C` (`CGOSurvivalBomber::vftable`)
- **Base class:** `CGOGameBomber` (`0x005B231F` ctor, `0x005AF829` dtor)

| Offset (DWORD index / bytes) | Field | Type | Init (`0x0074CAAC`) | Notes |
|---|---|---|---|---|
| `this[0..3149]` (`+0..+12599`) | `base` | `CGOGameBomber` | `sub_5B231F` | Base game bomber |
| `this[3150]` (`+12600`) | `m_nAux` | `int` | `0` | Initialized to `0` |
| `this[3151..3153]` (`+12604..+12615`) | `m_secSurvivalTimer` | `SecureInt` | `0` (`sub_4419FE`) | Decremented by `1` per `StepAnim` tick when `> 0` (`0x0074CCDE`) |

## Formulas and constants
- Per-tick decrement (`0x0074CCDE`): if `m_secSurvivalTimer > 0`, `m_secSurvivalTimer -= 1` (`sub_441CA2`).

## Flow / state machine
- **StepAnim (`0x0074CCDE`):**
```cpp
int __thiscall sub_74CCDE(_DWORD *this)
{
  _DWORD *v1; // esi
  int v2; // edi

  v1 = this + 3151;
  v2 = sub_5B1472(this);
  sub_414543((int)v1);
  if ( sub_414543((int)v1) > 0 )
    sub_441CA2(v1);
  return v2;
}
```

## Enum mappings
- None.

## Test vectors
- `survival_timer = 3` -> `step_anim()` 3 times -> `survival_timer = 0`; 4th `step_anim()` keeps `survival_timer = 0` (does not go negative).

## Functions covered
- `0x0074CAAC`: `CGOSurvivalBomber::CGOSurvivalBomber`
- `0x0074C9D3`: `CGOSurvivalBomber::~CGOSurvivalBomber`
- `0x0074CB3D`: `CGOSurvivalBomber::`scalar deleting destructor'
- `0x0074CCDE`: `CGOSurvivalBomber::StepAnim`

## UNKNOWN
- Exact trigger/setter that writes a positive value into `m_secSurvivalTimer` (`this+3151`) and readers of `this[3150]` / `this+3151` across other `0x00C5986C` vtable methods (if any).
