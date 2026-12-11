# `CGOTileStaticReactive`

## Behavior summary
`CGOTileStaticReactive` (`sizeof = 248` bytes / `0xF8` allocated at `0x0072E8BF` for `"Tile18_Static/RabbitStone"` and `"Tile19_Static/Coffee"`, vtable `off_C37464`, inherits `CGOTileStatic` -> `CGOTileFixed` -> `CGOTile` -> `CGameObject`) is a cosmetic reactive static tile.
It maintains a 16-slot proximity tracking array (`this[44..59]` for up to 16 players), an idle random timer (`last_trigger_ms` at `this[61]`, `idle_interval_ms` at `this[60] = rand() % 66 + 200`), and overrides `StepAnim` (`0x005C1DC6`) to switch between states `0` (idle), `2` (random idle animation), and `3` (player-proximity reactive animation).

*Note on bundle address `0x005F2B61`:* IDA proves `0x005F2B61` is inside `sub_5F2B08` (an unrelated UI dialog method), NOT `CGOTileStaticReactive`. The real reactive state machine is at `0x005C1DC6` (`vftable+0x54` at `0x00C374B8`).

## Class / state (`CGOTileStaticReactive` -> `GOTileStaticReactive` in `Client/sim/tile/go_tile_static_reactive.gd`)

Extends `GOTileStatic` (`Client/sim/tile/go_tile_static.gd`).
Evidence: Constructor `0x005C1D0A`, Destructor `0x005C1D6F`, Deleting dtor `0x005C1D95`, `RandomIdleInterval` `0x005C1C36`, `CheckPlayerProximity` `0x005C1C6A`, `StepAnim` `0x005C1DC6`, vtable `0x00C37464`.

| Offset | Original Field | Type | Default (`0x005C1D0A`) | Godot Property | Evidence |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `this+0xB0..0xEC` (`this[44..59]`) | `m_bPlayerNear[16]` | `int32_t[16]` | `0` | `player_near: Array[int]` (size `16`) | `0x005C1D31..47`, `0x005C1C8F..0x005C1CF9` |
| `this+0xF0` (`this[60]`) | `m_dwIdleIntervalMs` | `uint32_t` | `rand() % 66 + 200` (`200..265`) | `idle_interval_ms: int` | `0x005C1D50`, `0x005C1C4A` |
| `this+0xF4` (`this[61]`) | `m_dwLastTriggerMs` | `uint32_t` | `sub_8F2ADB()` (current ms) | `last_trigger_ms: int` | `0x005C1D5D`, `0x005C1DEB` |

## Formulas and constants (with addresses)
1. **Random Idle Interval (`0x005C1C36`):**
   ```c
   return (int)rand() % 66 + 200; // range [200, 265]
   ```
2. **Player Proximity Edge Trigger (`0x005C1C6A`):**
   - Tile grid coords via `0x0058D585` (`GetGridRow` = `m_nY / 40`) and `0x0058D594` (`GetGridCol` = `m_nX / 40`).
   - Initializes `newly_entered = 0` (`v13 = 0` at `0x005C1C84`), then loops ALL 16 player slots (`v14 = 0..15`, `v14 < 0x10` at `0x005C1D00`) **without early return**:
     - Let `dy = abs(tile_row - player_row)`, `dx = abs(tile_col - player_col)` (`0x005C1CC7..D6`).
     - If `dx > 1 || dy > 1`: `player_near[i] = 0` (`*v2 = 0` at `0x005C1CF3`).
     - Else if `player_near[i] == 0` (`0x005C1CE7`): `newly_entered = 1` (`v13 = 1` at `0x005C1CEC`), `player_near[i] = 1` (`*v2 = 1` at `0x005C1CEF`), and continues looping remaining slots.
   - Returns `newly_entered` (`v13` at `0x005C1D05`) after updating both newly-entering and leaving players across all 16 slots on the same tick.
3. **Reactive State Machine (`0x005C1DC6`, `vftable+0x54` `StepAnim`):**
   ```c
   int ret = CGOTileFixed::StepAnimWithCounter(this); // 0x5c1dd4
   int st = GetState();                               // 0x5c1de4
   uint32_t now_ms = GetSyncTimeMs();                 // 0x5c1deb (sub_8F2ADB)
   if (st != 0) {
       if (st > 0 && st <= 3 && ret == 2) // looped back
           SetStateAndReset(0);           // 0x5c1e00
   } else if (CheckPlayerProximity(this)) {
       last_trigger_ms = now_ms;          // 0x5c1e0d
       SetStateAndReset(3);               // 0x5c1e15 (reactive trigger)
   } else if ((uint32_t)(now_ms - last_trigger_ms) > idle_interval_ms) {
       last_trigger_ms = now_ms;          // 0x5c1e29
       idle_interval_ms = RandomIdleInterval(); // 0x5c1e34
       SetStateAndReset(2);               // 0x5c1e40 (idle animation)
   }
   return ret;
   ```

## Flow / state machine
- **Init (`0x005C1D0A`):** Calls `GOTileStatic._init()`, zeros `player_near[0..15]`, sets `idle_interval_ms` in `200..265` and `last_trigger_ms = now_ms`.
- **States:** `0` (idle) -> `3` (when a player enters Chebyshev distance `<= 1`) or `2` (when `u32(now_ms - last_trigger_ms) > idle_interval_ms`); states `1..3` reset to `0` when `StepAnim` returns `2` (looped).

## Enum mappings
- `MapEnums.ETileType.TILE_STATIC` (`1`).
- No `ESwitch_*` enums require promotion.

## Test vectors (source: code-evidence)
1. **Default Constructor (`0x005C1D0A`):**
   - `GOTileStaticReactive.new(1000)` -> `player_near.size() == 16` (all `0`), `idle_interval_ms >= 200 and <= 265`, `last_trigger_ms == 1000`.
2. **Proximity Edge Trigger (`0x005C1C6A`, `0x005C1E15`):**
   - Tile at `(5, 5)`, player `0` moves from `(7, 5)` (`dx=2`) to `(6, 5)` (`dx=1, dy=0`): `step_reactive(1050, [Vector2i(6, 5)])` transitions `state` from `0` to `3`, `player_near[0] == 1`, `last_trigger_ms == 1050`.
   - After `step_anim()` loops (`ret == 2`), `state` returns to `0`; while player `0` stays at `(6, 5)` (`player_near[0] == 1`), `check_player_proximity` does NOT re-trigger until player moves outside `> 1` and re-enters.
   - **Multi-slot same-tick update (`0x005C1CEC..D05`):** With `player_near[0] == 0` (player `0` enters `(6, 5)`) and `player_near[1] == 1` (player `1` moves away to `(8, 5)`), a single `check_player_proximity` call updates BOTH `player_near[0] == 1` and `player_near[1] == 0` on the same tick and returns `true` (`1`).
3. **Idle Timer Trigger (`0x005C1E25..40`):**
   - With `state == 0`, `last_trigger_ms = 1000`, `idle_interval_ms = 220`, no nearby players: at `now_ms = 1220` (`220 > 220` false), remains `state == 0`; at `now_ms = 1221` (`221 > 220` true), transitions `state` to `2` and refreshes `idle_interval_ms` in `200..265`.

## Functions covered (address list)
- `0x005C1D0A` `CGOTileStaticReactive::CGOTileStaticReactive` (ctor)
- `0x005C1D6F` `CGOTileStaticReactive::~CGOTileStaticReactive` (dtor), `0x005C1D95` `scalar_deleting_dtor`
- `0x005C1C36` `CGOTileStaticReactive::RandomIdleInterval`
- `0x005C1C6A` `CGOTileStaticReactive::CheckPlayerProximity`
- `0x005C1DC6` `CGOTileStaticReactive::StepAnim` (`vftable+0x54` at `0x00C374B8`)
- `0x00C37464` `off_C37464` (vtable)

## UNKNOWN
1. None for `CGOTileStaticReactive`'s reactive state machine; `sub_8F2ADB` (`time` source, `u32` ms) is injectable in `GOTileStaticReactive` just like `GameClock`.
2. **R2 `view/` evaluation (`No` adapter needed):** `0x00C37464` vtable slot `+0x1C` (`Draw`) is `CGOTileFixed::Draw` (`0x005BEF4E`) — no custom visual drawing logic exists on `CGOTileStaticReactive`. All reactive visuals are driven purely by `state` (`0/2/3`) transitions in `sim/`, which `GameObjectView` already renders. `view/tile/go_tile_static_reactive_view.gd` is **not needed**.
