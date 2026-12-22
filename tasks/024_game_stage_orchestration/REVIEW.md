# REVIEW Round 1 — `024_game_stage_orchestration`

## Phạm vi được phép sửa trong vòng này
Chỉ sửa đúng 4 file sau:
1. `Client/sim/runtime/match_controller.gd`
2. `Client/sim/game_stage.gd`
3. `Client/tests/test_game_stage.gd`
4. `tasks/024_game_stage_orchestration/RESULT.md`

> Ghi chú từ LEAD: Đã tự sửa lỗi nền có sẵn ngoài phạm vi Task 024 tại `Client/sim/ui/ui_dialog.gd` (bổ sung `func open() -> void:` set `is_open = true; visible = true`) để gỡ lỗi compile cho `GameResultDocument`, `RPGGameResultDlg`, `AutoMatchingWnd`, `GuildPopUpMenuDlg` và `test_game_stage.gd`. DEV **không** sửa `Client/sim/ui/ui_dialog.gd`.

---

## Lỗi 1 — `MatchController.load_map()` xóa mất binding vừa gắn từ `StageRouter.start_quick_match()`

- **File:** `Client/sim/runtime/match_controller.gd` (`load_map()`, dòng 331 & dòng 531)
- **Tham chiếu C++:** `CGameStage::InitStageForMatch` (`0x00718AC8`)
- **Input:**
  `StageRouter.start_quick_match(...)` gọi theo thứ tự:
  1. `active_match = MatchController.new(ctx, gs)`
  2. `gs.bind_match_controller(active_match)`
  3. `gs.set_sub_tick_callback(Callable(active_match, "_on_stage_sub_tick"))`
  4. `gs.set_result_tick_callback(Callable(active_match, "_on_stage_result_tick"))`
  5. `active_match.load_map(map_data, id_to_name, p_map_name, bot_count, p_seed)`
- **Actual:**
  Dòng đầu tiên của `load_map()` (dòng 331) gọi `_clear_callback_cycles()`, bên trong reset `_sub_tick_callback = Callable()`, `_result_tick_callback = Callable()`, và gọi `game_stage.bind_match_controller(null)`. Ở cuối `load_map()` (dòng 531) chỉ bind lại `set_match_end_callback(...)`.
  Hậu quả khi chạy Godot headless:
  - `[FAIL] e2e.gs_binds_mc: expected=true actual=false`
  - `StageRouter.step_tick()` không còn gọi được `MatchController.step_tick()`, gây fail dây chuyền trên `TestRuntimeVerticalSlice`, `TestThreePhasesE2E`, `TestSpecialTiles`, `TestShipMechanics`, `TestHudAndBattleFx`, `TestAIGoalsAndBattle`, `TestGOBomber`, `TestGOAvatarCParity`.
- **Expected / Cách sửa:**
  Giữ nguyên `_clear_callback_cycles()` để tránh leak khi dispose/reload map, nhưng ở cuối `MatchController.load_map()` (ngay cạnh `game_stage.set_match_end_callback(...)` quanh dòng 531), bind lại đủ cả 4:
  ```gdscript
  game_stage.bind_match_controller(self)
  game_stage.set_sub_tick_callback(Callable(self, "_on_stage_sub_tick"))
  game_stage.set_result_tick_callback(Callable(self, "_on_stage_result_tick"))
  game_stage.set_match_end_callback(Callable(self, "_on_stage_timeout"))
  ```

---

## Lỗi 2 — `GameStage.on_update()` double-tick khi trận vừa kết thúc và đóng băng animation khi ở `ROUND_RESULT`

- **File:** `Client/sim/game_stage.gd` (`on_update()`, quanh dòng 489–505)
- **Tham chiếu C++:** `CGameStage::OnUpdate` (`0x0070572A`)
- **Đoạn logic C gốc (`code.c`):**
  - Khi trận chưa active (`!clock_active`): chỉ gọi `OnIntroWait` nếu chưa vào `ROUND_RESULT`.
  - Khi trận đang chạy (`rem_ms > 0 && clock_running`): chỉ gọi `OnMatchTick` (và SFX 165 nếu trong ngưỡng `1001..9999 ms`), không gọi thêm result tick cùng frame.
  - Khi trận đã kết thúc (`else` hoặc `round_state == ROUND_RESULT`): gọi `OnMatchEnd` (khi clock còn active) và tick result đúng 1 lần mỗi frame.
- **Input:**
  - (a) Trong một tick đang chạy, `_sub_tick_callback` kết thúc trận (`finish_match()` đặt `round_state = ROUND_RESULT`, `match_clock.clock_active = false`).
  - (b) Các lần gọi `router.step_tick()` tiếp theo khi đang ở `ROUND_RESULT` (`match_clock.clock_active == false`).
- **Actual:**
  - (a) Ngay sau `on_match_tick(...)`, `on_update()` gọi tiếp `_result_tick_callback.call()` ngay trong cùng frame → `MatchController.step_tick()` bị gọi **2 lần** trong 1 tick.
  - (b) Ở các frame tiếp theo, `if not match_clock.clock_active:` gọi `on_intro_wait(); return` → `_result_tick_callback` không bao giờ chạy trong `ROUND_RESULT` (đóng băng animation chết/thắng/lửa).
- **Expected / Cách sửa:**
  Sửa `GameStage.on_update()` thành:
  ```gdscript
  func on_update(ticks: int, p_total_ticks: int, now_ms: int = 0) -> void:
  	super.on_update(ticks, p_total_ticks, now_ms)
  	if not match_clock.clock_active:
  		if round_state == StageEnums.EGameRoundState.ROUND_RESULT:
  			if _result_tick_callback.is_valid():
  				_result_tick_callback.call()
  		else:
  			on_intro_wait()
  		return
  	var rem_ms: int = get_remaining_match_ms()
  	if rem_ms > 0 and match_clock.clock_running:
  		on_match_tick(ticks, p_total_ticks - ticks + 1)
  		var off: int = GameClock.u32(rem_ms - COUNTDOWN_MIN_MS)
  		if off <= COUNTDOWN_MAX_OFFSET:
  			emitted_sounds.append(COUNTDOWN_SFX_ID)
  	else:
  		on_match_end()
  		if _result_tick_callback.is_valid():
  			_result_tick_callback.call()
  ```

---

## Kiểm tra bổ sung trong `Client/tests/test_game_stage.gd`
Trong `_test_end_to_end_stage_orchestration()`:
1. Kiểm tra `mc.sim_tick_index` tăng đúng **+1** khi gọi `router.step_tick(1030)` (xác nhận binding `GameStage -> MatchController` còn nguyên sau `load_map()`).
2. Sau `gs.finish_match(GameplayEnums.EGameResult.RESULT_WIN)`, kiểm tra lần gọi `router.step_tick(...)` tiếp theo làm `mc.sim_tick_index` tăng đúng **+1** (không phải 0 và không phải 2).

## Yêu cầu kết thúc vòng 1
- Cập nhật `tasks/024_game_stage_orchestration/RESULT.md`, giữ nguyên trạng thái `XONG (chưa chạy test)` (vì sandbox không có Godot).
- Không sửa file ngoài 4 file được phép nêu trên.
