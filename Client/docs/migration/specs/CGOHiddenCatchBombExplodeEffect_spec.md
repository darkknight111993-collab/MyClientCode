# CGOHiddenCatchBombExplodeEffect

## Behavior summary
- Visual explosion effect object used by HiddenCatch bomb (`CHiddenCatchBomb` / HiddenCatch mode).
- Extends `CGameObject` (`sub_58D298` / `sub_58D1C9`), loading default resource `"Game/SnowExplode"` (`this[36..42]` `std::string`) unless overridden, and storing a `persist_flag` (`this[43] = a2`).
- `Init(x, y, unused)` (`0x0044072F`) attaches the configured resource string (via `vtable+20`), validates via `sub_58D76E`; if invalid, marks `SetValid(0)`; otherwise moves to `(x, y)` (`vtable+104`) and marks `SetValid(1)`.
- `StepAnim` (`0x0043F7B5`) delegates to `CGameObject::StepAnim` (`sub_58DF45`); when `!persist_flag` (`this[43] == 0`) and `StepAnim` returns `2` (animation finished), calls `SetValid(0)` and returns `2`.
- **R2 `view/` evaluation:** `No` (or trivial sprite animation hook if HiddenCatch mode uses a Godot scene; `sim/` `GOHiddenCatchBombExplodeEffect` faithfully models lifecycle + auto-invalidate at frame finish `result == 2` when `!persist_flag`).

## Class / state
- **Vtable:** `0x00C14CDC` (`CGOHiddenCatchBombExplodeEffect::vftable`, interface `+8`: `0x00C14CD0`)
- **Base class:** `CGameObject` (`0x0058D298` ctor, `0x0058D1C9` dtor)
- **Size:** `0xB0` (176 bytes / 44 DWORDs)

| Offset (DWORD index / bytes) | Field | Type | Init (`0x00440820`) | Notes |
|---|---|---|---|---|
| `this[0..35]` (`+0..+143`) | `base` | `CGameObject` | `sub_58D298` | Base game object |
| `this[36..42]` (`+144..+171`) | `m_strEffectPath` | `std::string` | `"Game/SnowExplode"` | Asset name |
| `this[43]` (`+172`) | `m_bPersist` | `bool` / `int` | `a2` | If `0`, invalidated when `StepAnim() == 2` |

## Formulas and constants
- Default sprite/effect path: `"Game/SnowExplode"` (`0x00440820`).
- Completion sentinel from `CGameObject::StepAnim` (`sub_58DF45`): `2` (`0x0043F7B5`).

## Flow / state machine
- **Init (`0x0044072F`):**
```cpp
  v5 = this + 36;
  if ( (unsigned int)this[41] >= 0x10 )
    v5 = (_DWORD *)*v5;
  (*((void (__thiscall **)(volatile signed __int32 **, _DWORD *, int))*this + 5))(this, v5, -1);
  v6 = !sub_58D76E(this);
  v7 = *this;
  if ( v6 )
    return (*((int (__stdcall **)(_DWORD))v7 + 3))(0);
  (*((void (__thiscall **)(volatile signed __int32 **, int, int))v7 + 26))(this, a2, a3);
  return (*((int (__stdcall **)(int))*this + 3))(1);
```
- **StepAnim (`0x0043F7B5`):**
```cpp
int __thiscall sub_43F7B5(volatile signed __int32 **this)
{
  int result; // eax

  result = sub_58DF45(this);
  if ( !this[43] && result == 2 )
  {
    (*((void (__thiscall **)(volatile signed __int32 **, _DWORD))*this + 3))(this, 0);
    return 2;
  }
  return result;
}
```

## Enum mappings
- None.

## Test vectors
- `new(persist=false)`: `effect_path == "Game/SnowExplode"`, `persist == false`.
- `step_anim()` when `base.step_anim()` returns `2` and `persist == false` -> sets `valid = false`, returns `2`.
- `step_anim()` when `base.step_anim()` returns `2` and `persist == true` -> remains `valid = true`, returns `2`.

## Functions covered
- `0x00440820`: `CGOHiddenCatchBombExplodeEffect::CGOHiddenCatchBombExplodeEffect`
- `0x004407B7`: `CGOHiddenCatchBombExplodeEffect::~CGOHiddenCatchBombExplodeEffect`
- `0x0044072F`: `CGOHiddenCatchBombExplodeEffect::Init`
- `0x0043F7B5`: `CGOHiddenCatchBombExplodeEffect::StepAnim`

## UNKNOWN
- None.
