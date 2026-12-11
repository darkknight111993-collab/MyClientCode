# `CGOSquareBomber`

## Behavior summary
`CGOSquareBomber` (primary vtable `0x00C747BC`, ctor `0x008651F6`, dtor `0x00865314`, RTTI `0x00E26B48` -> `CGOBomber`) is the plaza/square-lobby bomber subclass extending `CGOBomber`.
It overrides movement stepping (`StepAnim` `0x00864AEA`, `vtable+0x54`) and overhead chat-bubble rendering (`Draw` `0x008653AA`, `vtable+0x1C`):
- **`StepAnim` (`0x00864AEA` -> `vtable+716` `0x00865598`):** Simplifies `CGOBomber::StepAnim` for lobby square movement (returns `-1` immediately if `CGameObject::StepAnim` returns `-1` at `0x008655D4`, records 18-frame position history, evaluates slow-tile/ship/snap speed, runs simplified state branches `1..3`, `12..15`, `20..23` calling `sub_864E0D` square-move helper, and `24`, increments `anim_tick`), then ticks `0x00864956` using `CGameClock` ms (`sub_6E2096`) and `dword_E479BC = [10000, 30000]` to rotate chat-bubble visibility across channels `0` and `1` with `1000` ms minimum hold (`+12480`).
- **`Draw` (`0x008653AA` -> `sub_864FCA`):** Renders base bomber (`CGOBomber::Draw`) plus plaza chat bubble / status bubble (`sub_864FCA`).
- **`sub_864E0D` (`0x00864E0D`):** Plaza grid-aligned step helper (reverse-curse swap, `IsAlignedToMoveAxis`, `CGOTilePassable` `sub_5C1175` trigger on cell change, `vtable+688` callback).

## Class / state (`CGOSquareBomber` -> `GOSquareBomber` in `Client/sim/bomber/go_square_bomber.gd`)

Extends `GOBomber` (`Client/sim/bomber/go_bomber.gd`).
Evidence: Constructor `0x008651F6`, Destructor `0x00865314`, `Draw` `0x008653AA`, `ChatDraw` `0x00864FCA`, `StepAnim` `0x00864AEA`, `SquareStep` `0x00865598`, `SquareMove` `0x00864E0D`, `UpdateChatBubble` `0x00864956`, `IsBubbleFlag` `0x00864751`, vtable `0x00C747BC`.

| Offset | Original Field | Type | Default (`0x008651F6`) | Godot Property | Evidence |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `this+12412` (`+3103`) | `m_nActiveChatChannel` | `int` (`-1`, `0`, `1`) | `-1` | `active_chat_channel: int = -1` | `0x00864973`, `0x00864A20..37` |
| `this+12472, 12476` (`+3118, +3119`) | `m_nChatBubbleStartMs[2]` | `uint32[2]` | `0, 0` | `chat_bubble_timer_a: int = 0`, `chat_bubble_timer_b: int = 0` | `0x008649D7..ED` |
| `this+12480` (`+3120`) | `m_nChatSwitchMs` | `uint32` | `0` | `chat_switch_ms: int = 0` | `0x00864975..80`, `0x00864A26..3E` |
| `this+12492` (`+3123`) | `m_bSquareBubbleFlag` | `int` (`bool`) | `0` (`sub_864751`) | `square_bubble_flag: bool = false` | `0x00864751`, `0x008657A2` |
| `this+12708` (`+3177`) | `m_nChatStateA` | `int` | `0` | `chat_state_a: int = 0` | `0x008649D0`, `0x008649F4` |
| `this+12720` (`+3180`) | `m_nChatStateB` | `int` | `0` | `chat_state_b: int = 0` | `0x008649B1..C2`, `0x00864A01` |

## Formulas and constants (with addresses)
1. **Square Move (`0x00864E0D`):**
   - If `IsReverseControlCurse()`: `dir = (dir + 2) % 4` (`0x00864E36..51`).
   - Loops while `px_remaining > 0`: calls `vtable+580` (`0x0059DA6F`), checks `IsAlignedToMoveAxis(dir)` (`0x00592D0A`), checks `map.IsInBounds(row + dy, col + dx)`, calls `vtable+576` (odd `dir`) or `vtable+572` (even `dir`).
   - On cell change: if tile type `!= 100` or `is_mounted_ship`, calls `CGOTilePassable::OnEnter` (`sub_5C1175`); calls `vtable+688`. Returns moved pixels `orig_px - px_remaining`.
2. **Square `StepAnim` (`0x00864AEA` -> `0x00865598` -> `0x00864956`):**
   - Calls `v32 = CGameObject::StepAnim` (`0x0058DF45` at `0x008655C9`): if `v32 == -1` (`0x008655D4`), returns `-1` immediately; pushes `(pos_x, pos_y)` into `18`-slot `pos_history`; if `map == null` or cell null, returns `-1` (`0x00865640`); evaluates `vtable+300` speed (`- SnapToTileCenter` if `is_snapping`).
   - State machine (`vtable+88` = `GetState()`):
     - `1..3` or `12..15` when `result == 2` (`ANIM_END`) & `!sub_5ABA84(this+605)`: resets sprite overlay (`sub_5AA153`), sets anim `346` (`1..3`) or `333` (`12..15`).
     - `20..23`: moves by `SquareMove(state - 20, speed)` (`0x00864E0D`).
     - `24`: rotates direction `(3 - (frame % 4))` when `frame <= 20`, sets anim `(15, 309)` on `ANIM_END`.
   - If `IsBubbleFlag()` (`0x00864751`) & moving (`vtable+220(-1)`): triggers `vtable+260`.
   - Checks `CGOTile::IsSlowTile` (`sub_5BFA43`): if `v18 != in_slow_tile` (`0x00865861`), when `vtable+56(this+384)` true, entering (`old_slow == 0`) plays SFX `49` (`0x0086588D`) and exiting (`old_slow != 0`) plays SFX `48` (`0x00865891`), then sets `in_slow_tile = v18` (`0x0086589D`).
   - Checks `is_snapping` reversal condition -> triggers `SnapToTileCenter` (`0x00598C9F`).
   - Increments `anim_tick` (`this[2466]`), then `0x00864AEA` runs `UpdateChatBubble` (`0x00864956`).
3. **`UpdateChatBubble` (`0x00864956`, `dword_E479BC = [10000, 30000]`):**
   - Reads `now_ms = sub_6E2096(stage)` (`0x00864964`).
   - If `active_chat_channel != -1` (`this+12412`) and `now_ms - chat_switch_ms <= 1000` (`0x3E8` at `0x00864980`): keeps current channel and returns immediately.
   - Otherwise probes `v9 = 1, 2` for `ch = (v9 + active_chat_channel) % 2`:
     - `ch == 0`: timeout `v5 = 10000 * chat_state_a` ms (`0x008649D0`).
     - `ch == 1`: timeout `v5 = (chat_state_b >= 5) ? 60000 * chat_state_b : 30000` ms (`0x008649A5..C2`).
     - Reads `start_ms = chat_bubble_timers[ch]` (`this + 12472 + 4 * ch`): if `start_ms != 0`:
       - If `now_ms - start_ms > v5` (`0x008649EB`): clears `chat_bubble_timers[ch] = 0` and resets `chat_state_a = 0` (for `ch == 0`) or `chat_state_b = 0` (for `ch == 1`).
       - Else: sets `active_chat_channel = ch`, `chat_switch_ms = now_ms`, and breaks (`0x00864A0C..26`).
   - If both channels empty/expired (`v9 > 2`), sets `active_chat_channel = -1`, `chat_switch_ms = now_ms` (`0x00864A32..3E`).

## Flow / state machine
- **Plaza Idle / Walk (`state in 20..23`):** steps via `SquareMove(state - 20, speed)` and updates `in_slow_tile` + chat bubble timers.
- **Plaza Spin / Emote (`state == 24`, `1..3`, `12..15`):** cycles lobby animation `346`/`333`/`309` and alternates overhead chat bubble visibility.

## Enum mappings
- `GameplayEnums.EDirection` (`0..3`), `GameplayEnums.ESoundId` (`48`, `49` slow-tile enter/exit).

## Test vectors (source: code-evidence)
1. **Default Flag State (`0x00864751`):**
   - `GOSquareBomber.new()` -> `is GOBomber`, `square_bubble_flag == false`.
2. **State `20..23` Movement (`0x00865720..37`):**
   - With `state = 22` (`dir = 2`, RIGHT) and unobstructed plaza map, `square_move(2, speed)` advances `pos_x` by `speed` px (`pos_x % 40 == 0` alignment respected).
3. **Reverse Curse in Plaza (`0x00864E36..51`):**
   - With reverse curse active and `dir = 0` (`LEFT`), `square_move(0, speed)` moves `(0 + 2) % 4 = 2` (`RIGHT`).
4. **Chat Bubble Rotation & Slow-Tile SFX (`0x00864956`, `0x008655D4`, `0x00865878..91`):**
   - `active_chat_channel = 0, chat_switch_ms = 1000, chat_bubble_timer_a = 1000, chat_state_a = 2, chat_bubble_timer_b = 1000, chat_state_b = 5`: at `now_ms = 2000` (`<= 1000` elapsed), holds channel `0`; at `now_ms = 2001`, switches to `active_chat_channel == 1, chat_switch_ms == 2001` (channel 1 timeout `60000 * 5 = 300000` ms).
   - Slow-tile enter (`in_slow_tile` `false -> true`) emits SFX `49`; exit (`true -> false`) emits SFX `48`.
   - When `CGameObject::StepAnim` returns `-1`, `square_step_logic()` returns `-1` immediately.

## Functions covered (address list)
- `0x008651F6` `CGOSquareBomber::CGOSquareBomber` (ctor), `0x00865314` `~CGOSquareBomber` (dtor)
- `0x008653AA` `CGOSquareBomber::Draw` (`vftable+0x1C`), `0x00864FCA` `DrawChatBubble`
- `0x00864AEA` `CGOSquareBomber::StepAnim` (`vftable+0x54`), `0x00865598` `SquareStepLogic` (`vftable+716`)
- `0x00864E0D` `CGOSquareBomber::SquareMove`, `0x00864956` `UpdateChatBubble`, `0x00864751` `GetSquareBubbleFlag`
- `0x00C747BC` `??_7CGOSquareBomber@@6B@` (vtable, RTTI `0x00E26B48`)

## UNKNOWN
1. None for `CGOSquareBomber` chat-bubble timers (`dword_E479BC = [10000, 30000]` and `0x00864956` verified) or `SquareStepLogic` (`0x00865598`).
2. **R2 `view/` evaluation:** **YES — share `view/bomber/go_bomber_view.gd`** for `0x008653AA` / `0x00864FCA` plaza chat bubble rendering; zero `view/` dependencies in `sim/bomber/go_square_bomber.gd`.
