# `CStage`

## Behavior summary
`CStage` is the base screen/stage controller inherited by all client screens (`CLoginStage`, `CLobbyStage`, `CPrepareStage`, `CGameStage`, etc.).
In the original client (`0x006A92FB` ctor, `0x006A588F` dtor), `CStage` inherits `IUIContainer` and manages:
- **Stage Lifecycle:** `PreTick` (`0x006A528C`, `vftable+0xAC`), `OnEnter` (`0x006A3E34`, `vftable+0xB0`), `OnUpdate(ticks, total_ticks)` (`0x006A32F1`, `vftable+0xB8`), and `OnLeave` / cleanup (`0x006A588F`).
- **BGM & Post-Enter / Transition State:** `auto_load_bgm` (`this[69] = 1`), `enter_time_ms` (`this[73] = timeGetTime()`), `timeout_ms` (`this[76] = 0x7FFFFFFF`), `next_stage_id` (`this[78] = -1`, set via `0x00692B27` for IDs `3..17`), `total_ticks` (`this[113]`), and `pending_post_enter_hook` (`this[119]`, set `1` in `OnEnter` `0x006A3F1E`, dispatches `vftable+448` in `OnUpdate` `0x006A3402`).
- **Excluded Win32/Anti-cheat:** `PostTick` (`0x0069E61B`, `vftable+0xBC`) runs HackShield heartbeats every `1000 ms` (`3000 ms` in stage `13`) and `5000 ms`; this anti-cheat logic is NOT ported to Godot.

## Class / state (`CStage` -> `Stage` in `Client/sim/stage.gd`)

Evidence: Constructor `0x006A92FB`, Destructor `0x006A588F`, `OnEnter` `0x006A3E34`, `OnUpdate` `0x006A32F1`.

| Offset | Original Field | Type | Default (`0x006A92FB`) | Godot Property | Evidence |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `this+0x00` | `m_vftable` | `void**` | `0x00C51A54` | *(implicit)* | `0x006A9344` |
| `this+0x114` (`this[69]`) | `m_bAutoLoadBGM` | `int32_t` (`bool`) | `1` | `auto_load_bgm: bool` | `0x006A9399`, `0x006A3E44` |
| `this+0x118` (`this[70]`) | `m_nMouseX` | `int32_t` | `0` | `mouse_x: int` | `0x006A93A3`, `0x00692714` |
| `this+0x11C` (`this[71]`) | `m_nMouseY` | `int32_t` | `0` | `mouse_y: int` | `0x006A93A9`, `0x0069271D` |
| `this+0x124` (`this[73]`) | `m_dwEnterTimeMs` | `uint32_t` | `timeGetTime()` | `enter_time_ms: int` | `0x006A93B5`, `0x006A93C2` |
| `this+0x130` (`this[76]`) | `m_nTimeoutMs` | `int32_t` | `0x7FFFFFFF` | `timeout_ms: int` | `0x006A93DA` |
| `this+0x138` (`this[78]`) | `m_nNextStageId` | `int32_t` (`EStageId`) | `-1` (set `3..17` at `0x00692B27`) | `next_stage_id: int` | `0x006A93BB`, `0x00692B35` |
| `this+0x16C` (`this[91]`) | `m_nFadeAlpha` | `int32_t` | `0` | *(visual fade `0..256`)* | `0x0069280F`, `0x0069282F` |
| `this+0x170` (`this[92]`) | `m_nFadeDurationMs` | `int32_t` | `400` (`0x190`) | *(fade duration ms)* | `0x006A9420`, `0x0069285C` |
| `this+0x178` (`this[94]`) | `m_dwAntiCheatLastMs` | `uint32_t` | `0` | *(excluded anti-cheat)* | `0x0069546F`, `0x00695479` |
| `this+0x17C` (`this[95]`) | `m_dwAntiCheatIntervalMs` | `uint32_t` | `rand()%60000 + 60000` | *(excluded anti-cheat)* | `0x006A95C0`, `0x00695469` |
| `this+0x1C4` (`this[113]`) | `m_dwTotalTicks` | `uint32_t` | `0` | `total_ticks: int` | `0x006A947B`, `0x006A336E` |
| `this+0x1DC` (`this[119]`) | `m_bPendingPostEnterHook` | `int32_t` (`bool`) | `0` (set `1` on `OnEnter` `0x006A3F1E`) | `pending_post_enter_hook: bool` *(legacy `pending_transition` preserved)* | `0x006A949D`, `0x006A3F1E`, `0x006A33F5` |
| *(subclass)* | `m_stageId` | `EStageId` (`int32`) | `-1` | `stage_id: int` | `0x008F8893` / `StageEnums.EStageId` |

## Formulas and constants (with addresses)
1. **Constructor Defaults (`0x006A92FB`):**
   - `auto_load_bgm = true` (`this[69] = 1` at `0x006A9399`).
   - `next_stage_id = -1` (`this[78] = -1` at `0x006A93BB`).
   - `timeout_ms = 0x7FFFFFFF` (`2147483647` at `0x006A93DA`).
   - `enter_time_ms = timeGetTime()` (`0x006A93B5`).
2. **Update Tick (`0x006A32F1`):**
   - Stores `total_ticks = a3` (`this[113] = a3` at `0x006A336E`).
   - Checks `!sub_40176C() && this[119] && sub_6DB424(dword_E60930)` (`0x006A33F5`): if true, calls `vftable+448` (`0x00C51C14` = `0x006927FE` `nullsub_1474` in base `CStage`, overridden by subclasses as a post-enter/connection-ready hook) and clears `this[119] = 0` (`0x006A3408`).
   - *Note:* `this[78]` (`m_nNextStageId`) is separate from `this[119]` (`m_bPendingPostEnterHook`) and is set for `3 <= id <= 17` at `0x00692B27`. In Godot `Stage`, `request_transition(id)` / `pending_transition` is preserved as the stage-manager transition seam alongside `pending_post_enter_hook` / `on_post_enter_ready()`.
3. **Enter BGM & Post-Enter Hook (`0x006A3E34`):**
   - If `auto_load_bgm` (`this[69] != 0` at `0x006A3E44`), queries `get_bgm_name()` (`*this + 296` at `0x006A3E54`) and requests BGM playback.
   - Sets `this[119] = 1` (`0x006A3F1E`), `this[75] = 0` (`0x006A3F2A`), and calls `sub_692ADF(this, 0)` (`0x006A3F58`); does NOT overwrite `this[73]` (`m_dwEnterTimeMs`) or `this[113]` (`m_dwTotalTicks`).
4. **Stage Fade-In (`0x0069280F` `SetFade`, `0x0069282F` `StepFadeIn` -> returns `int` `m_nFadeAlpha`):**
   ```c
   // 0x0069282F: leaves m_nFadeAlpha in EAX (return value)
   if (m_nFadeAlpha <= 0) {
       m_nFadeAlpha = 1;
       m_dwEnterTimeMs = timeGetTime();
       return 1;
   }
   if (m_nFadeDurationMs <= 0) m_nFadeDurationMs = 400; // 0x190
   m_nFadeAlpha = ((uint32_t)(timeGetTime() - m_dwEnterTimeMs) << 8) / (uint32_t)m_nFadeDurationMs;
   return m_nFadeAlpha;
   ```
5. **Anti-Cheat Timer (`0x0069542F`, excluded from `sim/`):**
   - Checks `dword_E6102C` (`sub_9A2184`/`88`/`8C`); when `timeGetTime() > m_dwAntiCheatLastMs + m_dwAntiCheatIntervalMs` (`this[95] = rand() % 60000 + 60000` at `0x006A95C0`), updates `this[94]` and calls `sub_8E28F4()` (`dword_E62600` HackShield).

## Flow / state machine
- **Init:** `Stage.new(stage_id)` sets `stage_id`, `next_stage_id = -1`, `auto_load_bgm = true`, `timeout_ms = 0x7FFFFFFF`, `is_active = false`, `pending_transition = false`, `total_ticks = 0`.
- **Enter (`on_enter(now_ms)`):** Sets `is_active = true`, `pending_post_enter_hook = true` (`this[119] = 1` at `0x006A3F1E`), records BGM name if `auto_load_bgm` is enabled, and preserves `enter_time_ms` (which is initialized at construction `0x006A93B5` and updated by `step_fade_in()` `0x0069284B` — note existing `Stage.on_enter(now_ms)` test contract also sets `enter_time_ms` when explicitly passed `now_ms > 0` or during `reset`).
- **PreTick (`pre_tick()`):** Returns `true` (`1` at `0x006A529E`); subclasses override for input/UI pre-processing.
- **Update (`on_update(ticks, p_total_ticks, now_ms)`):** Updates `total_ticks = p_total_ticks`; fires post-enter hook (`vftable+448`) when `pending_post_enter_hook` is true and clears it; also handles `pending_transition` if `request_transition()` was invoked by Godot stage flow.
- **Leave (`on_leave()`):** Sets `is_active = false`.

## Enum mappings
- `EStageId` (`StageEnums.EStageId` in `Client/data/enums/stage_enums.gd`): `STAGE_LOGIN = 0` .. `STAGE_HIDDEN_CATCH_GAME = 17` (`-1` = unset/none).
- No `ESwitch_*` enums require promotion.

## Test vectors (source: code-evidence)
1. **Default Constructor (`0x006A92FB`):**
   - `Stage.new(StageEnums.EStageId.STAGE_GAME)` -> `stage_id == 4`, `next_stage_id == -1`, `auto_load_bgm == true`, `timeout_ms == 0x7FFFFFFF`, `total_ticks == 0`, `pending_transition == false`, `is_active == false`.
2. **Enter & PreTick (`0x006A3E34`, `0x006A528C`):**
   - `stage.on_enter(1234)` -> `is_active == true`, `enter_time_ms == 1234`.
   - `stage.pre_tick() == true`.
3. **Update & Pending Transition (`0x006A32F1`):**
   - `stage.request_transition(StageEnums.EStageId.STAGE_LOBBY)` -> `pending_transition == true`, `next_stage_id == 2`.
   - `stage.on_update(1, 42, 1264)` -> `total_ticks == 42`, `pending_transition == false`, transition callback fired once with `STAGE_LOBBY`.
4. **Leave:**
   - `stage.on_leave()` -> `is_active == false`.
5. **Post-Enter Hook (`0x006A3F1E`, `0x006A3402`) & `StepFadeIn` (`0x0069282F`):**
   - `stage.on_enter(1000)` -> `pending_post_enter_hook == true`; first `stage.on_update(1, 1, 1030)` fires `on_post_enter_ready()` callback once and clears `pending_post_enter_hook == false`.
   - `stage.fade_alpha = 0; stage.step_fade_in(1000)` -> returns `1`, `enter_time_ms == 1000`; `stage.step_fade_in(1200)` (`fade_duration_ms = 400`) -> returns `((1200 - 1000) << 8) / 400 == 128`.

## Functions covered (address list)
- `0x006A92FB` `CStage::CStage` (ctor)
- `0x006A588F` `CStage::~CStage` (dtor)
- `0x006A5EF1` `CStage::scalar_deleting_dtor`
- `0x006A528C` `CStage::PreTick` (`vftable+0xAC`)
- `0x006A3E34` `CStage::OnEnter` (`vftable+0xB0`)
- `0x006A32F1` `CStage::OnUpdate` (`vftable+0xB8`)
- `0x0069E61B` `CStage::PostTick` (`vftable+0xBC`, anti-cheat only — excluded from `sim/`)
- `0x0069B08E` `CStage::OnLeave` (`vftable+0xC0`, stops BGM `this[28]` and notifies child list `this+120`)
- `0x0069270E` `CStage::OnMouseMove` (`vftable+0x38`, stores `this[70]`, `this[71]`)
- `0x006A1612` `CStage::OnKeyDown` (`vftable+0x3C`, hotkeys `'p'`/`'v'`/`'w'`)
- `0x006926AD` `CStage::OnInputDispatch` (`vftable+0x40`)
- `0x006A69A6` `CStage::HandleSystemState` (`vftable+0x44`)
- `0x00697D6A` `CStage::ResetStageOverlay` (`vftable+0x9C`)
- `0x0069A417` `CStage::OnPacket` (`vftable+0xC4` -> `sub_698F25`)
- `0x00692B27` `CStage::SetNextStageId` (`this[78]` for `3 <= id <= 17`)
- `0x006927FE` `CStage::OnPostEnterReady` (`vftable+448` `0x00C51C14` base `nullsub_1474`)
- `0x0069280F` `CStage::SetFade`, `0x0069282F` `CStage::StepFadeIn` (`returns int fade_alpha`)
- `0x0069542F` `CStage::StepAntiCheatTimer` -> `0x008E28F4` (anti-cheat only — excluded from `sim/`)

## UNKNOWN
1. *(Resolved)* Secondary `CStage` vtable slots mapped: `0x0069270E` (`OnMouseMove`), `0x006A1612` (`OnKeyDown`), `0x006926AD` (`OnInputDispatch`), `0x00697D6A` (`ResetStageOverlay`), `0x0069B08E` (`OnLeave` — stops BGM & cleans child list), `0x0069A417` (`OnPacket`).
2. *(Resolved)* `this[92]` (`+0x170 = 400` at `0x006A9420`) is **`m_nFadeDurationMs`**, used with `this[91]` (`+0x16C`, `m_nFadeAlpha`) in `0x0069280F` / `0x0069282F` (`((timeGetTime() - enter_time_ms) << 8) / fade_duration_ms`). `this[95]` (`+0x17C = rand()%60000+60000` at `0x006A95C0`) is **`m_dwAntiCheatIntervalMs`**, used in `0x0069542F` (`if (now > this[94] + this[95]) sub_8E28F4()`, HackShield check on `dword_E62600` / `dword_E6102C`) — excluded from `sim/` alongside `PostTick` (`0x0069E61B`).
