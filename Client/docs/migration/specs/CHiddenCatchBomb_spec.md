# `CHiddenCatchBomb`

## Behavior summary
`CHiddenCatchBomb` (`sizeof = 560` bytes / `0x230` per array allocator `0x0043EDDF`, primary vtable `0x00C14454`, `IEffectRegister` sub-vtable `0x00C14448`, `CSensorTrigger` sub-vtable `0x00C14428`, ctor `0x0043E876`, dtor `0x0043E8BA`, deleting dtor `0x0043E8EB`, RTTI `0x00E2384C` -> `CGOGameBomb` -> `CGOBomb` -> `CGameObject` + `CSensorTrigger`) is the Hidden Catch mode bomb subclass stored in `CHiddenCatchBombOperator`'s 16-slot fixed array.
- **Inheritance (`0x0043E876`):** Calls `CGOGameBomb::CGOGameBomb(this)` (`0x0043E79D`), installs `CHiddenCatchBomb` vtables (`0x00C14454`, `0x00C14448`, `0x00C14428`), and appends 2 fields beyond `CGOGameBomb` (`552` bytes):
  - `this+552` (`byte`): `m_bActiveInSlot` (`0` default at `0x0043E8A7`, read by `0x0043E845`, set by `0x0043E835`).
  - `this+556` (`int32`, `this[139]`): `m_nSideOrTargetType` (read by `0x0043E85C`: `0` = left board, `1` = right board).
- **Vtable (`0x00C14454` vs `0x00C1436C`):** Overrides only deleting dtors (`0x0043E8EB`) and `StepAnim` thunk (`0x0043E829` -> `0x0058DF45`); all other bomb simulation/render slots match `CGOGameBomb` / `CGOBomb`.

## Class / state (`CHiddenCatchBomb` -> `HiddenCatchBomb` in `Client/sim/bomb/hidden_catch_bomb.gd`)

Extends `GOGameBomb` (`Client/sim/bomb/go_game_bomb.gd`).
Evidence: `0x0043E876` (ctor), `0x0043E8EB` (deleting dtor), `0x0043E845` (`IsActiveSlot`), `0x0043E85C` (`GetSideIndex`), `0x0043EDDF` (array stride `560` bytes), `0x00C14454` (vtable).

| Offset | Original Field | Type | Default (`0x0043E876`) | Godot Property | Evidence |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `this+0x00..0x227` | `CGOGameBomb` | base (`552B`) | `sub_43E79D(this)` | *(inherited)* | `0x0043E887` |
| `this+0x228` (`+552`) | `m_bActiveInSlot` | `uint8` (`bool`) | `0` | `active_in_slot: bool = false` | `0x0043E8A7`, `0x0043E845` |
| `this+0x22C` (`+139`) | `m_nSideIndex` | `int32` | `0` | `side_index: int = 0` | `0x0043E85C` |

## Formulas and constants (with addresses)
- Instance stride in `CHiddenCatchBombOperator` array (`0x0043EDDF`): `560` bytes (`552` `CGOGameBomb` + `8` bytes `CHiddenCatchBomb`).
- Slot accessors: `is_active_slot()` (`0x0043E845`) reads `+552`; `get_side_index()` (`0x0043E85C`) reads `+556`.

## Flow / state machine
- Inherits `GOGameBomb` lifecycle (`SpawnInit`, `Tick`, `StartThrow`, `StartKickSlide`), gated by `CHiddenCatchBombOperator` (`active_in_slot == true` while pending detonation).

## Enum mappings
- Inherits `GOGameBomb` / `GOBomb` enums.
- **R2 `view/` evaluation:** `No` separate `view/` file needed (inherits `GOBomb` / `GOBombView`).

## Test vectors (source: code-evidence)
1. **Defaults & Slot Accessors (`0x0043E876`, `0x0043E845`, `0x0043E85C`):**
   - `var b := HiddenCatchBomb.new()` -> `b is GOGameBomb == true`, `b.active_in_slot == false`, `b.side_index == 0`.
   - `b.set_active_slot(true)` -> `b.is_active_slot() == true`.

## Functions covered (address list)
- `0x0043E876` `CHiddenCatchBomb::CHiddenCatchBomb` (ctor), `0x0043E8EB` deleting dtor
- `0x0043E845` `IsActiveSlot`, `0x0043E85C` `GetSideIndex`, `0x0043E829` `StepAnim` thunk
- `0x0043EDDF` (16-element array constructor confirming `sizeof = 560`)
- `0x00C14454`, `0x00C14448`, `0x00C14428` (vtables)

## UNKNOWN
- None (constructor, stride, fields, and vtable verified in `.i64`).
