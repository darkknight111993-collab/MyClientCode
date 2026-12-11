# `CGOGameBomb`

## Behavior summary
`CGOGameBomb` (`sizeof = 552` bytes / `0x228`, primary vtable `0x00C1436C`, `IEffectRegister` sub-vtable `0x00C14360`, `CSensorTrigger` sub-vtable `0x00C14340`, ctor `0x0043E79D`, deleting dtor `0x0043E7F8`, `CSensorTrigger` thunk `0x0043E86B`, RTTI `0x00E23800`) is the standard match-mode bomb subclass of `CGOBomb`.
- **Inheritance (`0x0043E79D`):** Directly calls `CGOBomb::CGOBomb()` (`0x0058FFBE`) and installs its own vtable pointers (`0x00C1436C`, `0x00C14360`, `0x00C14340`).
- **Vtable Comparison (`0x00C1436C` vs `0x00C33944`):** Every virtual slot `+0x04..+0x9C` in `0x00C1436C` points to the exact same `CGOBomb` implementation (`0x0058DF92`..`0x00590A6C`). Only slot `+0x00` (`0x0043E7F8` deleting dtor) and `CSensorTrigger` slot `+0x00` (`0x0043E86B` thunk) differ.
- **Allocation (`0x005AEA95`):** Allocated (`0x228` bytes each) in the bomber bomb pool for normal/game modes and used as the direct base class for `CHiddenCatchBomb` (`0x0043E876`), `CGOSnowBomb` (`0x005BD6AF`), and `CGOSpecialThrowBomb` (`0x005BE66C`).

## Class / state (`CGOGameBomb` -> `GOGameBomb` in `Client/sim/bomb/go_game_bomb.gd`)

Extends `GOBomb` (`Client/sim/bomb/go_bomb.gd`). Zero additional fields beyond `CGOBomb` (`sizeof = 0x228`, identical to `CGOBomb`).
Evidence: Constructor `0x0043E79D`, Deleting dtor `0x0043E7F8`, SensorTrigger thunk `0x0043E86B`, Pool allocation `0x005AEA95`, Primary vtable `0x00C1436C` (RTTI `0x00E23800`).

```c
// 0x0043E79D CGOGameBomb::CGOGameBomb
_DWORD *__thiscall sub_43E79D(_DWORD *this) {
  sub_58FFBE(this);                        // 0x43e7ae: CGOBomb::CGOBomb()
  *this = &CGOGameBomb::`vftable';         // 0x43e7b7 (0x00C1436C)
  this[2] = &CGOGameBomb::`vftable';       // 0x43e7bd (0x00C14360)
  this[36] = &CGOGameBomb::`vftable';      // 0x43e7c4 (0x00C14340)
  return this;
}
```

## Formulas and constants (with addresses)
- Inherits all constants, throw-arc tables, and `40 * col` / `40 * row + 39` grid positioning directly from `CGOBomb` (`0x0058FFBE`).
- Instance byte size in pool allocator `0x005AEA95`: `0x228` (`552` bytes).

## Flow / state machine
- Identical to `CGOBomb`. Serves as the concrete runtime base class for `CHiddenCatchBomb` (`0x0043E876`), `CGOSnowBomb` (`0x005BD6AF`), and `CGOSpecialThrowBomb` (`0x005BE66C`).

## Enum mappings
- Inherits `CGOBomb` enums (`GameplayEnums.ESensorSuppressFlag`, `0x00C7B88C` direction deltas).
- **R2 `view/` evaluation:** `No` separate `view/` adapter needed (uses `GOBombView` via `GOBomb` inheritance).

## Test vectors (source: code-evidence)
1. **Inheritance & Defaults (`0x0043E79D` -> `0x0058FFBE`):**
   - `var b := GOGameBomb.new()` -> `b is GOBomb == true`, `b is GameObject == true`, `b.sensor_trigger.trigger_type == 1`, `b.pos_x == -1`, `b.pos_y == -1`, `b.owner_slot == -1`, `b.deco_id == -1`.

## Functions covered (address list)
- `0x0043E79D` `CGOGameBomb::CGOGameBomb` (ctor)
- `0x0043E7F8` `CGOGameBomb::scalar_deleting_dtor`
- `0x0043E86B` `CGOGameBomb::CSensorTrigger_thunk_dtor`
- `0x005AEA95` (pool allocator verifying `sizeof = 0x228`)
- `0x00C1436C` `??_7CGOGameBomb@@6B@`, `0x00C14360`, `0x00C14340`

## UNKNOWN
- None (class is a pure C++ RTTI/vtable specialization of `CGOBomb` with zero extra fields or non-dtor overrides in `0x00C1436C`).
