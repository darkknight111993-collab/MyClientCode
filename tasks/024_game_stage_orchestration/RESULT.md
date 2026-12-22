# RESULT — Task 024: Điều Hành Màn Hình Game (`GameStage`)

- **Trạng thái:** `XONG (chưa chạy test)`

## File đã sửa / tạo (9/9 file đúng phạm vi `TASK.md`)
1. `Client/sim/game_stage.gd` — nâng cấp `GameStage` thành class điều hành trung tâm (`exit_flag`, `cpp_exit_stage_id`, `result_document`, `result_reward_dlg`, `mode_result_dlg`, `bonus_swap_state`, `saved_context_index`, `bonus_flag_active`, `backup_components`, `game_context`, `active_context_index`, `game_contexts`, `active_components`, `game_strategy`, `rpg_wnds[3]`, `lucky_card_dlg`, `chat_rect`, `chat_input_rect`, `notice_rect`, `chat_bg_asset`, `pending_map_id`, `stage_advance_count`, `_result_tick_callback`, `_match_controller`) cùng đầy đủ hàm C++ kèm `# @orig_method: 0x...` (`0x006FFFDB`, `0x00704E16`, `0x006FFFF5`, `0x00704EA8`, `0x00988CCC`, `0x00700F05`, `0x0070139A`, `0x0070C5DC`, `0x0070EEF3`, `0x00708BF6`, `0x006FFE5A`, `0x0070B57D`, `0x00708FFE`, `0x0071AD24`, `0x00718AC8`, `0x0071BF9A`, `0x0070572A`, `0x00718C5A`). Giữ tương thích ngược với `HiddenCatchGameStage` và 4 test cũ.
2. `Client/sim/hud/game_context.gd` — thêm `play_map`, `match_clock`, `bombers`, `match_finished`, `is_bonus_context`, `get_play_map()` (`0x006E206E`), `bind_play_map()`, `bind_clock()`, và cập nhật `reset()`.
3. `Client/sim/hud/normal_game_strategy.gd` — thêm `super_fighter_variant: int = 0` và `_init(p_variant: int = 0)` (`0x007E6DBD`), giữ tương thích ngược với `NormalGameStrategy.new()`.
4. `Client/sim/runtime/stage_router.gd` — gắn `bind_match_controller`, `_on_stage_sub_tick`, `_on_stage_result_tick` trong `start_quick_match()`; bỏ lời gọi tách rời `active_match.step_tick()` và xả `drain_emitted_sounds()` sang `ctx.emit_sound(sid)` trong `step_tick()`.
5. `Client/sim/runtime/match_controller.gd` — gắn `game_stage.bind_match_controller(self)` & `game_context = game_stage.ensure_game_context()` trong `_init()`, dọn `_result_tick_callback` & `bind_match_controller(null)` trong `_clear_callback_cycles()`, gọi `game_stage.init_stage_for_match(...)` và đồng bộ `game_strategy` / `game_context.bombers` trong `load_map()`, xóa lời gọi lặp `game_stage.step_screen_shake()` trong `step_tick()`, thêm `_on_stage_sub_tick` & `_on_stage_result_tick`, cập nhật `game_context.match_finished`, `game_stage.result_reward_dlg` và `game_stage.result_document.populate_result(...)` trong `_finalize_match()`.
6. `Client/view/runtime/game_stage_view.gd` — thêm `var game_stage: GameStage = null` và `bind_game_stage(p_stage, p_catalog)` áp dụng `chat_rect`/`notice_rect` lên `_chat_log_label`/`_notice_ticker_label`; `bind_match(...)` chuyển tiếp qua `bind_game_stage(...)` khi có `game_stage`, giữ fallback an toàn khi null.
7. `Client/view/runtime/main.gd` — gọi `game_view.bind_game_stage(router.current_stage as GameStage, catalog)` trong `_start_selected_match()` và định tuyến `KEY_ESCAPE` trong `STAGE_GAME` qua `request_exit_stage(false)`.
8. `Client/tests/test_game_stage.gd` — giữ nguyên 4 test cũ, bổ sung 50/50 case Unicorn trong `cases.json`, test `resolve_map_bgm_c`, `advance_next_stage`, `check_alive_teams_end`, test end-to-end `StageRouter -> GameStage -> MatchController` (shake giảm đúng 1 tick/frame, xả SFX `165`, `exit_flag` ngắt `_sub_tick_callback`, `rpg_wnds` Normal vs RPG), và test tương thích ngược `MatchController` độc lập & `HiddenCatchGameStage`.
9. `tasks/024_game_stage_orchestration/RESULT.md` — file này.

## Dò tay / Kiểm tra logic cục bộ (sandbox không có Godot)
- Đã kiểm chứng logic bằng Python trên toàn bộ **50 case Unicorn** trong `tasks/024_game_stage_orchestration/cases.json`: `50/50` khớp (`fails=0`), gồm `is_mon_season2_theme` (7), `select_context` (5), `is_bonus_active` (8), `step_screen_shake` (14), `create_strategy_c` (9), `swap_bonus_state` (5), `request_exit_stage` (2).
- Chưa chạy được Godot headless trong sandbox -> nhờ Lead chạy `Client/tests/run_tests.gd` trên máy thật.

## Giả định, chỗ chưa chắc, mâu thuẫn
- `GameStage.to_cpp_component_case(e_game_mode)`: ánh xạ các mode lệch giữa `GameplayEnums.to_cpp_game_type()` và `GameComponent.create_for_case()` (`sub_73D4B0`) gồm `MODE_MONSTER_SEASON2 -> 22` (`MonSeason2Component`), `MODE_CONFUSED_FIGHT -> 23` (`ConfusedFightComponent`), `MODE_ZOMBIE -> 6` (`ZombieComponent`), `MODE_GOLD_FLAG -> 7` (`GoldFlagComponent`). Các mode khác khớp trực tiếp `sub_73D4B0` (`0, 10, 11, 12, 13, 14, 15, 16, 17, 20, 27, 32`).
- `GameStage.init_stage_for_match(...)` được gọi trong `MatchController.load_map()` ngay sau `tile_grid.load_from_map_dict()` / `_init_special_tiles_from_grid()` (trước `_spawn_bombers()`), rồi gán `game_context.bombers = bombers` sau `_spawn_bombers()` để giữ nguyên toàn bộ `session_slots` đã đăng ký.
- `GameStage.create_strategy_for_godot_mode(...)` bật cờ `is_bonus_stage` khi `e_game_mode == MODE_BONUS`.
- Luật phía server quyết định phát gói `571`/`572` để tự qua màn trong `advance_next_stage` vẫn giữ `[UNKNOWN]` (theo `spec.md` §6).
- Trong `Client/view/runtime/game_stage_view.gd`, hiện mới cập nhật `chat_rect` và `notice_rect`; `chat_bg_asset` (`"RPG/RPG_ChatBg"`) được lưu sẵn trên `GameStage.chat_bg_asset` nhưng chưa gắn sprite riêng trong `GameStageView` do không có asset gắn cục bộ trong sandbox.
- Không có mâu thuẫn giữa `TASK.md`, `spec.md`, `code.c`, và `cases.json`.

## Cần lead cung cấp
- Chạy Godot headless (`Client/tests/run_tests.gd`) để xác nhận `TestGameStage`, `TestRuntimeVerticalSlice`, `TestThreePhasesE2E`, và toàn bộ suite liên quan trên máy thật.
- Xác nhận file `fx/RPG/RPG_ChatBg` trên Drive nếu cần hiển thị nền chat RPG trong `GameStageView`.

## ASSETS

| Đường dẫn trên Drive | Đích res:// | Hàm dùng | Trạng thái (đã thấy / chưa xác nhận / THIẾU) |
|---|---|---|---|
| `fx/RPG/RPG_ChatBg` | `res://Assets/fx/RPG/RPG_ChatBg` | `GameStage.create_strategy_c` (`0x00700F05`, `chat_bg_asset = "RPG/RPG_ChatBg"`) | chưa xác nhận (có dòng `22598:fx/RPG/RPG_ChatBg/ [FIMST]` trong `assets_compact.txt`, chưa mở Drive) |

## Cập nhật Round 1 (theo `tasks/024_game_stage_orchestration/REVIEW.md`)
- **Trạng thái:** `XONG (chưa chạy test)`
- **Phạm vi sửa Round 1 (chỉ 4 file được phép, KHÔNG sửa `Client/sim/ui/ui_dialog.gd`):**
  1. `Client/sim/runtime/match_controller.gd` — giữ nguyên `_clear_callback_cycles()`, bind lại đủ 4 lệnh ở cuối `load_map()` (`bind_match_controller(self)`, `set_sub_tick_callback`, `set_result_tick_callback`, `set_match_end_callback`).
  2. `Client/sim/game_stage.gd` — sửa `on_update()`: khi `!match_clock.clock_active`, nếu `round_state == ROUND_RESULT` thì gọi `_result_tick_callback` (ngược lại gọi `on_intro_wait()`); ở nhánh đang chạy (`rem_ms > 0 and match_clock.clock_running`) bỏ lời gọi `_result_tick_callback` dư trong cùng frame.
  3. `Client/tests/test_game_stage.gd` — bổ sung 2 assertion trong `_test_end_to_end_stage_orchestration()`: `mc.sim_tick_index` tăng đúng `+1` khi `router.step_tick(1030)` đang chơi (`e2e.mc_advances_one_tick_active`) và tăng đúng `+1` khi `router.step_tick(1090)` sau `gs.finish_match(RESULT_WIN)` (`e2e.mc_advances_one_tick_result`).
  4. `tasks/024_game_stage_orchestration/RESULT.md` — cập nhật ghi chú Round 1.
- Ghi nhận: `Client/sim/ui/ui_dialog.gd` đã được LEAD sửa riêng ngoài phạm vi task, DEV không đụng tới.

