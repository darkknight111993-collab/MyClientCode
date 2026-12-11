# `Time` (`timeGetTime` / `CGameClock` / `CServerSyncTimer` / Fixed-Step Loop)

## Behavior summary
The original client uses Win32 millisecond monotonic timers (`dword_C0F1FC` and `dword_C0F658` / `sub_8E7360`, returning `uint32` ms akin to `winmm!timeGetTime` / `kernel32!GetTickCount`) to drive:
1. **Fixed-step simulation loop (`0x008E741D`, `0x008F2DE8`):** 30 ms per tick (`33.333 Hz`), clamping catch-up to at most `15` ticks per frame, advancing `last_tick_ms` by `30 * raw_ticks` (preventing spiral-of-death), and yielding `30 - elapsed` ms when a frame finishes under 30 ms.
2. **`CServerSyncTimer` (`0x00944419`, `0x0094448B`):** Captures `local_start_ms = timeGetTime()` on sync and computes elapsed server seconds as `u32(now_ms - local_start_ms) / 1000`.
3. **`CGameClock` (`0x006E1999`, `0x006E19D2`):** Lightweight match/stage clock object embedded in `CGameContext` (`0x006EE9C9`) and `CGOBonusStageObject` (`0x005A8F24`).

In Godot 4.7 (`Client/sim/game_clock.gd`), `time_get_time()` wraps `Time.get_ticks_msec()` masked to unsigned 32-bit (`u32()`), with an injectable clock source (`mock_time_ms` / `Callable`) so headless unit tests remain 100% deterministic.

## Class / state (`CGameClock` & `CServerSyncTimer` -> `GameClock` in `Client/sim/game_clock.gd`)

### `CServerSyncTimer` (`0x00944419`)
| Offset | Original Field | Type | Default | Godot Property | Evidence |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `this+0x00` | `m_vftable` | `void**` | `0x00C80AF0` | *(implicit)* | `0x0094443E` |
| `this+0x04` | `m_serverTimeBase` | `16 bytes` (`SYSTEMTIME`) | `0` | `server_base_sec: int` | `0x00944444`, `0x009444CB` |
| `this+0x14` | `m_dwLocalStartMs` | `uint32_t` | `timeGetTime()` | `local_start_ms: int` | `0x00944450`, `0x009443B8` |

### Fixed-Step Accumulator (`0x008E741D`)
| Offset | Original Field | Type | Default | Godot Property | Evidence |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `this+0x04` | `m_dwLastTickMs` | `SecureUInt32` | `0` | `last_tick_ms: int` | `0x008E7457`, `0x008E749E` |
| `this+0x10` | `m_dwTotalTicks` | `SecureUInt32` | `0` | `total_ticks: int` | `0x008E7476`, `0x008E747E` |
| `this+0x1C` | `m_dwDroppedTicks` | `uint32_t` | `0` | `dropped_ticks: int` | `0x008E74AB` |
| `this+0x20` | `m_bSingleStep` | `int32_t` (`bool`) | `0` | `single_step: bool` | `0x008E7469` |

### `CGameClock` (`0x006E1999`, `Start` `0x006E1AF7`, `GetElapsedMs` `0x006E19F6`, `Pause` `0x006E1B3D`, `Resume` `0x006E1A86`)
| Offset | Original Field | Type | Default (`0x006E1999`) | Godot Property | Evidence |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `this+0x00` | `m_vftable` | `void**` | `0x00C54444` | *(implicit)* | `0x006E19B4` |
| `this+0x08` (`this[2]`) | `m_bActive` | `int32_t` (`bool`) | `0` (set `1` on `Start`, `0` on `Stop`) | `clock_active: bool` | `0x006E19BA`, `0x006E1AB7`, `0x006E1AA1` |
| `this+0x0C` (`this[3]`) | `m_bRunning` | `int32_t` (`bool`) | `0` (set `1` on `Start`) | `clock_running: bool` | `0x006E19BD`, `0x006E1B21` |
| `this+0x10` (`this[4]`) | `m_dwStartMs` | `uint32_t` | `timeGetTime() - (rtt >> 1)` on `Start` | `clock_start_ms: int` | `0x006E1B15`, `0x006E1A2B`, `0x006E1ABB` |
| `this+0x14` (`this[5]`) | `m_dwDurationMs` | `int32_t` | `a2` on `Start` | `clock_duration_ms: int` | `0x006E1B1B`, `0x006E1AC8` |
| `this+0x18` (`this[6]`) | `m_bFrozen` | `int32_t` (`bool`) | `0` (`1` on `Freeze`, `0` on `Unfreeze`/expire) | `clock_frozen: bool` | `0x006E19F6`, `0x006E1A38`, `0x006E1A64` |
| `this+0x1C` (`this[7]`) | `m_dwFrozenElapsedMs` | `uint32_t` | `0` (`a3` on `Freeze`) | `frozen_elapsed_ms: int` | `0x006E1A16`, `0x006E1A4C` |
| `this+0x20` (`this[8]`) | `m_dwFreezeDurationMs` | `uint32_t` | `0` (`a2` on `Freeze`) | `freeze_duration_ms: int` | `0x006E1A11`, `0x006E1A4F` |
| `this+0x24` (`this[9]`) | `m_dwFreezeStartMs` | `uint32_t` | `0` (`timeGetTime()` on `Freeze`) | `freeze_start_ms: int` | `0x006E1A0E`, `0x006E1A5C` |
| `this+0x28` (`this[10]`) | `m_dwPauseStartMs` | `uint32_t` | `0` (`timeGetTime()` on `Pause`, `0` on `Resume`) | `pause_start_ms: int` | `0x006E19C0`, `0x006E1B53`, `0x006E1A9B` |
| `this+0x2C` (`this[11]`) | `m_dwPausedElapsedMs` | `uint32_t` | `0` (`GetElapsedMs()` on `Pause`) | `paused_elapsed_ms: int` | `0x006E1B5B` |
| `this+0x30` (`this[12]`) | `m_dwPausedMs` | `uint32_t` | `0` (accumulates `now - pause_start_ms` on `Resume`) | `paused_ms: int` | `0x006E19C3`, `0x006E1A98`, `0x006E1AD0` |

## Formulas and constants (with addresses)
1. **32-bit Unsigned Millisecond Timer (`timeGetTime`):**
   - Returns `u32(ms)` (`0..0xFFFFFFFF`, wraps every ~49.7 days).
   - Unsigned delta: `elapsed_ms = u32(now_ms - prev_ms)` (`(v4 - prev) & 0xFFFFFFFF`).
2. **Fixed-Step Tick Calculation (`0x008E741D`):**
   - `TICK_MS = 30` (`0x1E` at `0x008E7457`, `0x008E749E`, `0x008F2EDE`, `0x008F2EF0`).
   - `MAX_TICKS_PER_FRAME = 15` (`0x0F` at `0x008E745E`).
   ```c
   uint32_t raw_ticks = (uint32_t)(now_ms - last_tick_ms) / 30u; // 0x008E7457
   uint32_t ticks = raw_ticks;
   if (ticks > 15u) ticks = 15u;                                 // 0x008E745E
   if (ticks > 1u && single_step) ticks = 1u;                    // 0x008E7469
   total_ticks += ticks;                                         // 0x008E7476
   if (ticks > 0u) {
       last_tick_ms = u32(last_tick_ms + 30u * raw_ticks);       // 0x008E749E
       if (ticks > 1u) dropped_ticks += (ticks - 1u);            // 0x008E74AB
   }
   ```
3. **Frame Cap / Sleep Remaining (`0x008F2ED8..0x008F2EF0`):**
   ```c
   uint32_t frame_elapsed = (uint32_t)(time_get_time() - frame_start_ms);
   if (frame_elapsed < 30u) {
       // sleep/pump for (30u - frame_elapsed) ms
   }
   ```
4. **Server Sync Elapsed Seconds (`0x009444BD`):**
   ```c
   uint32_t elapsed_sec = (uint32_t)(time_get_time() - local_start_ms) / 1000u; // 0x3E8u
   ```
5. **`CGameClock` Elapsed, Freeze & Pause/Resume (`0x006E19F6`, `0x006E1A38`, `0x006E1A64`, `0x006E1B3D`, `0x006E1A86`, called from `0x0070271C`):**
   - **`GetElapsedMs()` (`0x006E19F6`):**
     ```c
     if (!this[2]) return 0; // !m_bActive
     if (this[6]) { // m_bFrozen
         if ((uint32_t)(timeGetTime() - this[9]) <= this[8]) // now - freeze_start_ms <= freeze_duration_ms
             return this[7]; // m_dwFrozenElapsedMs
         this[6] = 0;
     }
     return timeGetTime() - this[4]; // now - m_dwStartMs
     ```
   - **`Freeze(duration_ms, frozen_elapsed_ms)` (`0x006E1A38`):** Sets `this[6] = 1`, `this[7] = a3`, `this[8] = a2`, `this[4] += a2`, `this[9] = timeGetTime()`. Used by `CGameStage::SyncMatchClockWithServer` (`0x0070271C`) when client elapsed exceeds server elapsed by `>= 800 ms` (`0x320`).
   - **`Unfreeze()` (`0x006E1A64`):** If `this[6]`, clears `this[6] = 0`, computes `v2 = GetElapsedMs()`, and if `(int)(v2 - this[7]) < 0`, sets `this[4] += (v2 - this[7])` (clamp so elapsed never moves backward).
   - **`AdvanceStartMs(delta_ms)` (`0x006E1A2B`):** `this[4] -= delta_ms` (jumps elapsed forward when client lags server by `>= 800 ms` at `0x007027A4`).
   - **`Pause()` (`0x006E1B3D`) / `Resume()` (`0x006E1A86`):** `Pause` calls `Resume` if `this[10] != 0`, records `this[10] = timeGetTime()`, `this[11] = GetElapsedMs()`. `Resume` (if `this[10] != 0`) adds `u32(timeGetTime() - this[10])` to `this[12]` (`m_dwPausedMs`, read by `GetPausedMs` `0x006E1AD0`) and clears `this[10] = 0`.
   - **`Start(duration_ms)` (`0x006E1AF7`):** Sets `this[4] = timeGetTime() - (rtt >> 1)`, `this[5] = duration_ms`, `this[3] = 1` (`m_bRunning`), `this[2] = 1` (`m_bActive`), and clears `this[10] = 0` (`pause_start_ms`), `this[12] = 0` (`paused_ms`), `this[6] = 0` (`clock_frozen`).

## Flow / state machine
- **Initialization:** `reset(now_ms)` sets `last_tick_ms = now_ms`, `local_start_ms = now_ms`, `total_ticks = 0`, `dropped_ticks = 0`.
- **Per-Frame Step (`step_frame()`):** Reads `now_ms = time_get_time()`, computes `ticks` (`0..15`), advances `total_ticks` and `last_tick_ms`, returns `ticks` to execute.

## Enum mappings
- None (`Time` uses raw `uint32` milliseconds and `30 ms` tick constants).

## Test vectors (source: code-evidence)
1. **Live `time_get_time()` (`Time.get_ticks_msec()`):**
   - Call `clock.time_get_time()` twice -> both are `>= 0` and `<= 0xFFFFFFFF`, second call `>=` first call (within monotonic session).
2. **32-bit Unsigned Wrap-around (`0x008E7457`, `0x009444BD`):**
   - `last_tick_ms = 0xFFFFFFE0` (`4294967264`), `now_ms = 0x0000001C` (`28`) -> `elapsed = (28 - 0xFFFFFFE0) & 0xFFFFFFFF == 60` -> `ticks == 2`, `last_tick_ms == 0x0000001C`.
   - `local_start_ms = 0xFFFFFC18`, `now_ms = 0x000003E8` -> `elapsed_ms == 2000` -> `get_sync_elapsed_sec() == 2`.
3. **Catch-up Clamp & Spiral-of-Death Guard (`0x008E745E`, `0x008E749E`):**
   - `last_tick_ms = 1000`, `now_ms = 1600` (`raw_ticks = 20`) -> `step_frame()` returns `15` (clamped), `total_ticks == 15`, `dropped_ticks == 14`, and `last_tick_ms == 1000 + 30 * 20 == 1600` (uses `raw_ticks`, not clamped `15`!).
4. **Single-Step Mode (`0x008E7469`):**
   - `single_step = true`, `last_tick_ms = 1000`, `now_ms = 1090` (`raw_ticks = 3`) -> `step_frame()` returns `1`, `total_ticks == 1`, `last_tick_ms == 1090`.
5. **`CGameClock::GetElapsedMs` with Freeze Active (`0x006E19F6`, `0x006E1A38`, `0x006E1A64`):**
   - `start_clock(180000, 0)` at `t = 1000` -> `clock_start_ms == 1000`, `get_elapsed_ms() == 0` at `t = 1000`, `== 5000` at `t = 6000`.
   - At `t = 6000`, `freeze(1000, 5000)`: `clock_frozen == true`, `clock_start_ms == 2000`, `freeze_start_ms == 6000`.
   - At `t = 6500` (`6500 - 6000 = 500 <= 1000`): `get_elapsed_ms() == 5000` (held frozen), `clock_frozen == true`.
   - At `t = 7000` (`7000 - 6000 = 1000 <= 1000`): `get_elapsed_ms() == 5000` (boundary `<=` inclusive at `0x006E1A14`).
   - At `t = 7001` (`7001 - 6000 = 1001 > 1000`): `clock_frozen` auto-clears to `false`, `get_elapsed_ms() == 7001 - 2000 == 5001`.
   - Early `unfreeze()` at `t = 6500`: `clock_frozen = false`, `raw = 6500 - 2000 = 4500`, `4500 - 5000 = -500 < 0` -> `clock_start_ms` adjusts by `-500` to `1500`, so `get_elapsed_ms() == 5000` (no backward jump).
6. **`CGameClock::Pause` & `Resume` (`0x006E1B3D`, `0x006E1A86`, `0x006E1AD0`):**
   - `start_clock(180000, 0)` at `t = 1000`; `pause()` at `t = 4000` -> `pause_start_ms == 4000`, `paused_elapsed_ms == 3000`, `paused_ms == 0`.
   - `resume()` at `t = 5200` -> `paused_ms == 1200`, `pause_start_ms == 0`.
7. **`CGameClock::Start` Resets Prior Freeze/Pause State (`0x006E1AF7`):**
   - After `freeze(1000, 5000)` and `pause()`/`resume()` (so `clock_frozen == true`, `pause_start_ms != 0`, `paused_ms > 0`), calling `start_clock(60000, 0)` clears `clock_frozen == false`, `pause_start_ms == 0`, `paused_ms == 0`, `clock_active == true`, `clock_running == true`.

## Functions covered (address list)
- `0x008E7360` `GetTimeMsThunk` (`dword_C0F658`)
- `0x008E741D` `FixedStepClock::StepFrame`
- `0x008F2DE8` `MainLoop::TickFrame` (30 ms frame cap `0x008F2ED8..0x008F2EF0`)
- `0x00944419` `CServerSyncTimer::CServerSyncTimer`
- `0x0094439E` `CServerSyncTimer::SetServerTime`
- `0x0094448B` `CServerSyncTimer::GetSyncedTime` (`0x009444BD`)
- `0x0096476E` `IdleWaitMs` (`0x00964774`)
- `0x006E1999` `CGameClock::CGameClock`, `0x006E19D2` `CGameClock::~CGameClock`, `0x006E1AD8` `CGameClock::scalar_deleting_dtor`
- `0x006E19F6` `CGameClock::GetElapsedMs`, `0x006E1A2B` `CGameClock::AdvanceStartMs`, `0x006E1A38` `CGameClock::Freeze`, `0x006E1A64` `CGameClock::Unfreeze`
- `0x006E1A86` `CGameClock::Resume`, `0x006E1AA1` `CGameClock::Stop`, `0x006E1AB7` `CGameClock::IsActive`, `0x006E1ABB` `CGameClock::SetStartMs`
- `0x006E1AC8` `CGameClock::GetDurationMs`, `0x006E1AD0` `CGameClock::GetPausedMs`, `0x006E1AF7` `CGameClock::Start`, `0x006E1B3D` `CGameClock::Pause`

## UNKNOWN
1. *(Resolved)* All `CGameClock` offsets (`+0x08..+0x30`) and methods (`0x006E1999..0x006E1B5F`) are fully mapped via IDA (`0x006E19F6`, `0x006E1A38`, `0x006E1A64`, `0x006E1A86`, `0x006E1AD0`, `0x006E1B3D`, `0x0070271C`).
2. `dword_C0F1FC` and `dword_C0F658` IAT DLL names (`winmm!timeGetTime` vs `kernel32!GetTickCount`) are stripped in `ca_unpacked.exe` IAT; behaviorally both return `uint32` milliseconds (`Time.get_ticks_msec()` in Godot).
