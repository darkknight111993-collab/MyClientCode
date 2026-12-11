# `CGOTileLap`

## Behavior summary
`CGOTileLap` (`sizeof = 252` bytes / `0xFC` allocated at `0x0072E997`, vtable `off_C37064`, inherits `CGOTileGround` -> `CGOTile` -> `CGameObject`) is the racing/checkpoint lap tile spawned when `TileInfo+0x28` (`u8@40`) is non-zero (`0x0072E987`).
It tracks a 2-slot bitmask (`lap_mask` at `this[61]` bits `0..1`), two trigger counts (`slot_counts[0..1]` at `this[59..60]`), and a checkpoint mode flag (`lap_mode` at `this[62]`, default `-2` and loaded from `TileInfo` `*(i16*)(v9+98)` in `InitLap` `0x005C05BF`).

## Class / state (`CGOTileLap` -> `GOTileLap` in `Client/sim/tile/go_tile_lap.gd`)

Extends `GOTileGround` (`Client/sim/tile/go_tile_ground.gd`).
Evidence: Constructor `0x005C0424`, Destructor `0x005C0474`, Deleting dtor `0x005C0547`, `StepAnim` `0x005C049F`, `TriggerSlot` `0x005C04D9`, `ResetSlot` `0x005C056E`, `InitLap` `0x005C05BF`, vtable `0x00C37064`.

| Offset | Original Field | Type | Default (`0x005C0424`) | Godot Property | Evidence |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `this+0xEC` (`this[59]`) | `m_nSlotCount0` | `int32_t` | `0` | `slot_count_0: int` | `0x005C045C`, `0x005C04EB` |
| `this+0xF0` (`this[60]`) | `m_nSlotCount1` | `int32_t` | `0` | `slot_count_1: int` | `0x005C0462`, `0x005C04EB` |
| `this+0xF4` (`this[61]`) | `m_nLapBitmask` | `int32_t` | `0` (`0..3`) | `lap_mask: int` | `0x005C044C`, `0x005C04F2` |
| `this+0xF8` (`this[62]`) | `m_nLapMode` | `int32_t` | `-2` (`i16` at `v9+98` in `InitLap`) | `lap_mode: int` | `0x005C0452`, `0x005C0626` |

## Formulas and constants (with addresses)
1. **Trigger Slot (`0x005C04D9` `TriggerSlot(uint32_t slot)`):**
   ```c
   if (slot <= 1) {
       lap_mask |= (1 << slot); // 0x5c04f2
       int count = ++slot_counts[slot];
       if (count <= 1 || lap_mode != 0)
           SetStateAndReset(lap_mask);     // 0x5c051e
       else
           SetStateAndReset(lap_mask + 5); // 0x5c0512 (states 5..8 when repeated & lap_mode == 0)
   }
   ```
2. **Reset Slot (`0x005C056E` `ResetSlot(uint8_t slot)`):**
   ```c
   lap_mask &= ~(1 << slot); // 0x5c0580
   int st = GetState();      // vftable+88
   if (st < 6 || st > 8)
       SetStateAndReset(4);  // 0x5c05a6
   else
       SetStateAndReset(9);  // 0x5c059e
   PlaySound(125);           // 0x5c05b5 (SFX 125)
   ```
3. **Animation Loop Transition (`0x005C049F`, `vftable+0x54` `StepAnim`):**
   ```c
   int ret = CGameObject::StepAnim(this); // 0x5c04a8
   if (ret == 2) { // looped
       int st = GetState();
       if (st == 4 || st == 9)
           SetStateAndReset(lap_mask); // 0x5c04cb: return to active mask state 0..3
   }
   return ret;
   ```

## Flow / state machine
- **Init (`0x005C0424`):** Calls `GOTileGround._init()`, sets `slot_count_0 = 0`, `slot_count_1 = 0`, `lap_mask = 0`, `lap_mode = -2`.
- **Trigger (`trigger_slot(slot)`):** For `slot` in `{0, 1}`, sets bit `1 << slot`, increments `slot_counts[slot]`, transitions to state `lap_mask` (first pass or `lap_mode != 0`) or `lap_mask + 5` (repeat pass when `lap_mode == 0`).
- **Reset (`reset_slot(slot)`):** Clears bit `1 << slot`, transitions to state `9` if current state in `6..8` else `4`, emits SFX `125`.
- **Step (`step_anim()`):** After base `StepAnim` returns `2` (loop), if `state` is `4` or `9`, switches back to `lap_mask`.

## Enum mappings
- `AssetEnums.ESoundId`: emits SFX ID `125` on `reset_slot`.
- No `ESwitch_*` enums require promotion.

## Test vectors (source: code-evidence)
1. **Default Constructor (`0x005C0424`):**
   - `GOTileLap.new()` -> `lap_mask == 0`, `lap_mode == -2`, `slot_count_0 == 0`, `slot_count_1 == 0`.
2. **Trigger & Repeat Pass (`0x005C04D9`):**
   - `lap.lap_mode = 0`
   - `lap.trigger_slot(0)` -> `lap_mask == 1`, `slot_count_0 == 1`, `state == 1`.
   - `lap.trigger_slot(0)` (second time) -> `slot_count_0 == 2`, `state == 6` (`1 + 5`).
   - `lap.trigger_slot(1)` -> `lap_mask == 3`, `slot_count_1 == 1`, `state == 3`.
3. **Reset Slot & Step Return (`0x005C056E`, `0x005C049F`):**
   - With `state == 6`, `lap_mask == 1`: `lap.reset_slot(0)` -> `lap_mask == 0`, `state == 9`, emitted SFX includes `125`.
   - When `step_anim()` loops (`ret == 2`) from `state == 9`: `state` returns to `lap_mask` (`0`).

## Functions covered (address list)
- `0x005C0424` `CGOTileLap::CGOTileLap` (ctor)
- `0x005C0474` `CGOTileLap::~CGOTileLap` (dtor), `0x005C0547` `scalar_deleting_dtor`
- `0x005C049F` `CGOTileLap::StepAnim` (`vftable+0x54`)
- `0x005C04D9` `CGOTileLap::TriggerSlot`
- `0x005C056E` `CGOTileLap::ResetSlot`
- `0x005C05BF` `CGOTileLap::InitLap`
- `0x00C37064` `off_C37064` (vtable)

## UNKNOWN
1. `this[62]` (`lap_mode`) exact game-mode meaning when `*(i16*)(v9 + 98)` is loaded in `InitLap` (`0x005C0626`), though branching behavior (`lap_mode == 0` vs `!= 0`) is 100% proved in `0x005C04FF`.
2. **R2 `view/` evaluation:** Uses `CGOTileGround::Draw` (`0x005BFC2F` -> `0x0058DA94`) and `ObjectTable` states `0..9`; `No` dedicated `view/` adapter needed.
