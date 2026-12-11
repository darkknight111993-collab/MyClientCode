# `CHiddenCatchBombOperator`

## Behavior summary
`CHiddenCatchBombOperator` (`sizeof = 9040` bytes / `0x2350` at `0x0047C849`, primary vtable `0x00C1457C`, ctor `0x0043F160`, dtor `0x0043F1CE`, deleting dtor `0x0043F1FC`, RTTI `0x00E238E8`) manages the `16` Hidden Catch mode bombs (`CHiddenCatchBomb[16]`) and their fuse timers inside `CHiddenCatchGameStage` (`0x0047C85C`).
- **Construction (`0x0043F160`):** Initializes `CGameObjectRegister`-style base (`sub_6E1585`), constructs `16` `CHiddenCatchBomb` instances at `this+8` (`stride = 560`, `0x0043EDDF`, total `8960` bytes), constructs `16` fuse timestamps at `this+8968` (`this+2242`, `4` bytes each via `sub_9DF5F9` `timeGetTime()`), and zeroes `local_side` (`this[2258]`) and `selected_slot` (`this[2259]`).
- **Tick / Fuse Expiry (`0x0043F36E`):**
  - Loops `i = 0..15` across `bombs[i]` (`stride = 560`) and `timers[i]`:
  - If `bombs[i].is_active_slot()` (`0x0043E845`) and `elapsed_since(timers[i]) >= dbl_C14580` (`0x0043EA67`, double at `0x00C14580`):
    - Spawns `CGOHiddenCatchBombExplodeEffect` (`0xB0` bytes via `sub_440820`/`sub_44072F` inside `0x0043EB1B`) when `mode` / `side` matches (`mode == 0` -> `side == local_side`, `mode == 3` -> `i == selected_slot`).
    - Deactivates slot `i` (`0x0043EBEA`: `active_in_slot = 0`, `set_pos(0, 0)`, resets `timers[i]`).
    - If `i == selected_slot`, sends competition event (`sub_4EDB9A(dword_E60914, 4)` + packet `(i, pos_x, pos_y)` via `sub_482A1B`).

## Class / state (`CHiddenCatchBombOperator` -> `HiddenCatchBombOperator` in `Client/sim/bomb/hidden_catch_bomb_operator.gd`)

Extends `RefCounted`.
Evidence: `0x0043F160` (ctor), `0x0043F1CE` (dtor), `0x0043F1FC` (deleting dtor), `0x0043F36E` (`Update`), `0x0043EB1B` (`SpawnExplodeEffect`), `0x0043EBEA` (`ClearSlot`), `0x0043F51A` (`ValidateIndex`), `0x0047C726` (caller `9040` bytes), `0x00C1457C` (vtable).

| Offset | Original Field | Type | Default (`0x0043F160`) | Godot Property | Evidence |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `this+0x08..0x2307` (`+2..+2241`) | `m_bombs[16]` | `CHiddenCatchBomb[16]` | `16` x `HiddenCatchBomb.new()` | `bombs: Array[HiddenCatchBomb]` | `0x0043F184`, `0x0043EDDF` |
| `this+0x2308..0x2347` (`+2242..+2257`) | `m_fuseTimers[16]` | `uint32[16]` | `timeGetTime()` x 16 | `fuse_start_ms: Array[int]` | `0x0043F195..C2` |
| `this+0x2348` (`+2258`) | `m_nLocalSide` | `int32` | `0` | `local_side: int = 0` | `0x0043F19B`, `0x0043EB79` |
| `this+0x234C` (`+2259`) | `m_nSelectedSlot` | `int32` | `0` | `selected_slot: int = 0` | `0x0043F1A1`, `0x0043F3F6` |

## Formulas and constants (with addresses)
1. **Fixed Pool Capacity (`0x0043EDDF`, `0x0043F36E`, `0x0043F51A`):**
   - `MAX_BOMBS = 16` (`index > 15` is out-of-range in `0x0043EBF7` and `0x0043F52E`).
2. **Slot Deactivation (`0x0043EBEA`):**
   ```c
   if (idx <= 15) {
     bombs[idx].set_active_slot(false); // 0x43ec0b
     bombs[idx].set_pos(0, 0);          // 0x43ec1a
     fuse_start_ms[idx] = timeGetTime(); // 0x43ec22
   }
   ```

## Flow / state machine
- **Init (`0x0043F160`):** allocates `16` `HiddenCatchBomb` slots and `16` start timestamps.
- **Update (`0x0043F36E`):** scans `0..15`; for active slots whose elapsed timer `>= fuse_duration_ms`, emits explode effect intent, clears slot (`clear_slot`), and notifies competition event if `idx == selected_slot`.

## Enum mappings
- None.
- **R2 `view/` evaluation:** `No` `view/` adapter needed (pure bomb-slot operator).

## Test vectors (source: code-evidence)
1. **Pool Construction & Clear (`0x0043F160`, `0x0043EBEA`):**
   - `var op := HiddenCatchBombOperator.new()` -> `op.bombs.size() == 16`, `op.fuse_start_ms.size() == 16`, `op.local_side == 0`, `op.selected_slot == 0`.
   - `op.bombs[3].set_active_slot(true)`; `op.clear_slot(3, 1000)` -> `op.bombs[3].is_active_slot() == false`, `op.bombs[3].pos_x == 0`, `op.fuse_start_ms[3] == 1000`.

## Functions covered (address list)
- `0x0043F160` `CHiddenCatchBombOperator::CHiddenCatchBombOperator` (ctor), `0x0043F1CE` (dtor), `0x0043F1FC` deleting dtor
- `0x0043F36E` `Update`, `0x0043EB1B` `SpawnExplodeEffect`, `0x0043EBEA` `ClearSlot`, `0x0043F51A` `ValidateIndex`
- `0x0047C726` (`CHiddenCatchGameStage` allocating `9040` bytes)
- `0x00C1457C` (vtable, RTTI `0x00E238E8`)

## UNKNOWN
1. **UNKNOWN:** Exact double value `dbl_C14580` (fuse threshold in ms/seconds checked by `sub_43EA67` at `0x0043F3B2` — read `0x00C14580` in `.rdata` or resolve when `CHiddenCatchGameStage` M16 is ported) and `sub_43EB1B` mode-enum values (`sub_456BEF`).
