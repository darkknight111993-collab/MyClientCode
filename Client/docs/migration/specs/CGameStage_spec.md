# `CGameStage` (Core Lifecycle & Round State)

## Behavior summary
`CGameStage` (`0x0070CBAF` ctor, `0x0070D0FC` dtor, inherits `CSessionStage` -> `CStage`) drives an active gameplay match.
In `CGameStage::OnUpdate` (`0x0070572A`), it delegates base stage updates to `CStage::OnUpdate` (`0x006A32F1`), then branches on its `CGameClock` (`this[5342]`):
1. **Intro (`ROUND_INTRO`, `!clock.active` at `0x00705752`):** Runs `OnIntroWait` (`0x007027B0`), sending the client-ready signal once (`this+19576`).
2. **Active Match (`ROUND_PLAYING` / `ROUND_SUDDEN_DEATH`, `clock.elapsed_ms > 0` at `0x0070578C`):** Runs `OnMatchTick(ticks, total_ticks - ticks + 1)` (`0x0071BF9A`), stepping simulation sub-ticks unless paused (`this+5343`). When remaining time is in `1001..9999 ms` (`0x007057DE..0x00705811`), emits countdown SFX ID `165`.
3. **Result (`ROUND_RESULT`, `0x00705797`):** Runs `OnMatchEnd` (`0x00704837`).

## Class / state (`CGameStage` -> `GameStage` in `Client/sim/game_stage.gd`)

Extends `Stage` (`Client/sim/stage.gd`) with `stage_id = StageEnums.EStageId.STAGE_GAME` (`4`).

| Offset | Original Field | Type | Default (`0x0070CBAF`) | Godot Property | Evidence |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `this+0x5378` (`this[5342]`) | `m_pMatchClock` | `CGameClock*` | `null` | `match_clock: GameClock` | `0x00705744` |
| `this+0x537C` (`this[5343]`) | `m_bMatchPaused` | `SecureInt` (`bool`) | `0` | `match_paused: bool` | `0x0071BFF0` |
| `this+0x55F0` (`this[5500]`) | `m_nMatchTickCount` | `SecureInt` (`int32`) | `0` | `match_tick_count: int` | `0x0071BFB9` |
| `this+0x4C78` (`+19576`) | `m_bIntroReadySent` | `uint8_t` (`bool`) | `0` | `intro_ready_sent: bool` | `0x007027C1`, `0x007027D3` |
| *(CGameContext+1962072)* | `m_dwTimeLimitMs` | `uint32_t` | `180000` (from mode) | `time_limit_ms: int` | `0x006E1F46` |
| *(CGameClock+0x30)* | `m_dwPausedMs` | `uint32_t` | `0` (`match_clock.get_paused_ms()`) | *(delegated to `match_clock.paused_ms`)* | `0x006E1AD0`, `0x006E1F44` |
| *(logical)* | `m_roundState` | `EGameRoundState` | `ROUND_INTRO` (`0`) | `round_state: int` | `StageEnums.EGameRoundState` |
| *(logical)* | `m_gameMode` | `EGameMode` | `MODE_NORMAL` (`0`) | `game_mode: int` | `GameplayEnums.EGameMode` |
| *(logical)* | `m_result` | `EGameResult` | `-1` (unset) | `game_result: int` | `GameplayEnums.EGameResult` |

## Formulas and constants (with addresses)
1. **Remaining Match Time (`0x006E1F27`):**
   ```c
   uint32_t v2 = sub_6E19F6(clock);      // match_clock.get_elapsed_ms()
   uint32_t elapsed = v2 - sub_6E1AD0(clock); // - match_clock.get_paused_ms() (u32)
   if (elapsed > time_limit_ms)
       elapsed = time_limit_ms;          // 0x006E1F4E..50
   return time_limit_ms - elapsed;       // 0x006E1F52
   ```
2. **Last-10-Seconds Countdown SFX Trigger (`0x007057DE..0x00705811`):**
   ```c
   uint32_t rem = get_remaining_match_ms();
   if ((uint32_t)(rem - 1001u) <= 0x2326u) { // 1001 <= rem <= 9999 ms
       emit_sound(165); // sub_6734D5(dword_E6083C, 165, 1, 0)
   }
   ```
3. **Sub-Tick Simulation Loop (`0x0071BF9A`):**
   - `start_tick = total_ticks - ticks + 1` (`0x007057C5`).
   - Increments `match_tick_count += 1` (`0x0071BFB9`).
   - Loops `i = 0 .. ticks - 1`: runs tick step; breaks early if `match_paused` (`0x0071BFF0`).

## Flow / state machine
- **Init:** `GameStage.new()` sets `stage_id = STAGE_GAME` (`4`), `round_state = ROUND_INTRO` (`0`), `time_limit_ms = 180000`, `match_paused = false`, `intro_ready_sent = false`, `match_tick_count = 0`.
- **Intro (`ROUND_INTRO`):** `on_update` marks `intro_ready_sent = true` (`0x007027D3`).
- **Start Match (`start_match(duration_ms, rtt_ms)`):** Starts `match_clock` (`ROUND_PLAYING = 1`).
- **Sudden Death (`enter_sudden_death()`):** Transitions `round_state = ROUND_SUDDEN_DEATH` (`2`).
- **Playing (`ROUND_PLAYING` / `ROUND_SUDDEN_DEATH`):** `on_update` runs `on_match_tick(ticks, start_tick)` and emits SFX `165` when `1001 <= remaining_ms <= 9999`. When `remaining_ms == 0` (or explicit `finish_match(result)`), transitions to `ROUND_RESULT` (`3`).
- **Leave (`on_leave` `0x00718C5A`):** Calls `Stage.on_leave()` and clears active match flags.

## Enum mappings
- `EStageId`: `StageEnums.EStageId.STAGE_GAME` (`4`)
- `EGameRoundState`: `StageEnums.EGameRoundState` (`ROUND_INTRO=0`, `ROUND_PLAYING=1`, `ROUND_SUDDEN_DEATH=2`, `ROUND_RESULT=3`)
- `EGameMode`: `GameplayEnums.EGameMode` (`MODE_NORMAL=0`, ...)
- `EGameResult`: `GameplayEnums.EGameResult` (`RESULT_WIN=0`, `RESULT_LOSE=1`, `RESULT_DRAW=2`)
- `ESoundId`: countdown SFX ID `165` emitted as raw int / `ESoundId` event (`AssetEnums.ESoundId` only has 143 entries `0..142`; `165` is a higher `SoundTable` ID).

## Test vectors (source: code-evidence)
1. **Default Constructor:**
   - `GameStage.new()` -> `stage_id == 4`, `round_state == ROUND_INTRO` (`0`), `match_tick_count == 0`, `match_paused == false`.
2. **Intro Ready Flag (`0x00705752`, `0x007027D3`):**
   - `stage.on_enter(1000)` -> `round_state == ROUND_INTRO`, `intro_ready_sent == false`.
   - `stage.on_update(1, 1, 1030)` -> `intro_ready_sent == true`, `match_tick_count == 0`.
3. **Active Match & Countdown SFX (`0x0070578C`, `0x007057DE`, `0x006E1F27`):**
   - `time_limit_ms = 15000`, `start_match(15000, 0)` at `t = 1000` -> `round_state == ROUND_PLAYING`.
   - At `t = 6000` (`elapsed = 5000`, `remaining = 10000`): `get_remaining_match_ms() == 10000`, no SFX `165` (`10000 - 1001 = 8999 > 8998`).
   - At `t = 6001` (`elapsed = 5001`, `remaining = 9999`): `get_remaining_match_ms() == 9999`, emits SFX `165` (`9999 - 1001 = 8998 <= 0x2326`).
   - At `t = 16000` (`elapsed = 15000`, `remaining = 0`): `get_remaining_match_ms() == 0`, transitions to `ROUND_RESULT` (`3`).
4. **Pause Guard (`0x0071BFF0`):**
   - `match_paused = true`, `on_update(3, 10, t)` -> `match_tick_count` increments by 1 per `on_update` (`0x0071BFB9`), but sub-tick simulation callbacks execute `0` times.

## Functions covered (address list)
- `0x0070CBAF` `CGameStage::CGameStage` (ctor)
- `0x0070D0FC` `CGameStage::~CGameStage` (dtor)
- `0x0071B519` / `0x0071A9EC` `CGameStage::OnEnter` (`vftable+0xB0`)
- `0x0070572A` `CGameStage::OnUpdate` (`vftable+0xB8`)
- `0x0071BF9A` `CGameStage::OnMatchTick` (`vftable+0x27C`)
- `0x007027B0` `CGameStage::OnIntroWait` (`vftable+0x284`)
- `0x00704837` `CGameStage::OnMatchEnd`
- `0x00718C5A` `CGameStage::OnLeave` (`vftable+0xC0`)
- `0x0070147B` `CGameStage::OnPacket` (`vftable+0xC4`)
- `0x00704EA8` / `0x006E1F27` `GetRemainingMatchTimeMs`
- `0x006E1AB7` `CGameClock::IsActive`, `0x006E19F6` `CGameClock::GetElapsedMs`, `0x006E1AD0` `CGameClock::GetPausedMs`

- `0x0070151D` `CGameStage::StepScreenShake` (`this[5498]` ticks, `this[5499]` amplitude, 8-step pattern `(ticks / 3) & 7`)
- `0x00701646` `CGameStage::StepMap` -> `CMap::Step` (`0x006E96DC`)

## UNKNOWN
1. *(Resolved for `sub_70151D`)* `0x0070151D` is the **camera screen-shake stepper** (`shake_ticks` at `this[5498]`, amplitude at `this[5499]`, cycles 8 offsets every 3 ticks `(ticks / 3) & 7`, resets to `(0, 0)` at `0`). `ROUND_SUDDEN_DEATH` (Hurry-Up) is driven by `CMap` (`0x006E96DC`) / server packet (`0x0070147B`), so `GameStage` exposes `enter_sudden_death()` for `Map`/`Network` callers. `0x0070271C` (`SyncMatchClockWithServer`) drives `CGameClock` `Freeze`/`Unfreeze`/`AdvanceStartMs` when client-server drift `>= 800 ms` (`0x320`).
2. Entity/map update details inside `sub_718CF3` (`CGOBomber`), `sub_70B57D` (`CGOBomb`), `sub_708BF6` (`CGOTile`) — deferred to **M1** (`CGOTile`), **M3** (`CGOBomber`), and **M4** (`CGOBomb`).
