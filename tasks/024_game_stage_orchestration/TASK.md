# TASK 024: Để `GameStage` Thực Sự Điều Hành Màn Hình Game Theo `game_screen_matrix.md`

## Mục tiêu
Chuyển `GameStage` (`Client/sim/game_stage.gd`) từ vai trò giữ trạng thái/đồng hồ thụ động thành **class điều hành chính** đúng cây kiến trúc trong `game_screen_matrix.md` (§2, §3.1, §4, §4.1, §4.3) và 50/50 case Unicorn trong `cases.json`:
`StageRouter -> GameStage -> (GameContext -> PlayMap, GameStrategy, active_components, rpg_wnds[3], result dialogs, MatchController) -> GameStageView`.
Đồng thời sửa 2 lỗi hiện hữu:
1. Bỏ lời gọi lặp `game_stage.step_screen_shake()` trong `MatchController.step_tick()`.
2. Xả `GameStage.drain_emitted_sounds()` sang `ctx.emit_sound(sid)` trong `StageRouter.step_tick()`.

## Class sẵn có (BẮT BUỘC tái sử dụng, KHÔNG tạo class mới trùng)
- `GameStage` (`Client/sim/game_stage.gd`)
- `Stage` (`Client/sim/stage.gd`)
- `GameClock` (`Client/sim/game_clock.gd`)
- `GameContext` (`Client/sim/hud/game_context.gd`)
- `PlayMap` (`Client/sim/stage/play_map.gd`)
- `GamePlayMap` (`Client/sim/hud/game_play_map.gd`)
- `GameStrategy` (`Client/sim/hud/game_strategy.gd`)
- `NormalGameStrategy` (`Client/sim/hud/normal_game_strategy.gd`)
- `RPGGameStrategy` (`Client/sim/hud/rpg_game_strategy.gd`)
- `MonSeason2GameStrategy` (`Client/sim/monster/mon_season2_game_strategy.gd`)
- `ConfusedFightGameStrategy` (`Client/sim/modes/confused_fight_game_strategy.gd`)
- `GameComponent` (`Client/sim/mode/game_component.gd`, dùng `create_for_case`)
- `GameWnd` (`Client/sim/hud/game_wnd.gd`)
- `GameQuestWnd` (`Client/sim/meta/quest/game_quest_wnd.gd`)
- `GameMiniMapWnd` (`Client/sim/hud/game_minimap_wnd.gd`)
- `GamePartyWnd` (`Client/sim/meta/social/game_party_wnd.gd`)
- `GameResultDocument` (`Client/sim/hud/game_result_document.gd`)
- `GameResultRewardDlg` (`Client/sim/hud/game_result_reward_dlg.gd`)
- `MonSeason2ResultDlg` (`Client/sim/monster/mon2_ui/mon_season2_result_dlg.gd`)
- `RPGGameResultDlg` (`Client/sim/hud/rpg_game_result_dlg.gd`)
- `LuckyCardSelectDlg` (`Client/sim/hud/lucky_card_select_dlg.gd`)
- `MatchController` (`Client/sim/runtime/match_controller.gd`)
- `StageRouter` (`Client/sim/runtime/stage_router.gd`)
- `GameStageView` (`Client/view/runtime/game_stage_view.gd`)
- `MainRuntime` (`Client/view/runtime/main.gd`)
- `HiddenCatchGameStage` (`Client/sim/stage/hidden_catch_game_stage.gd` — chỉ đảm bảo tương thích, KHÔNG sửa file)

## Phạm vi file ĐƯỢC phép tạo/sửa (CHỈ 9 file, CẤM sửa file khác)
1. `Client/sim/game_stage.gd`
2. `Client/sim/hud/game_context.gd`
3. `Client/sim/hud/normal_game_strategy.gd`
4. `Client/sim/runtime/stage_router.gd`
5. `Client/sim/runtime/match_controller.gd`
6. `Client/view/runtime/game_stage_view.gd`
7. `Client/view/runtime/main.gd`
8. `Client/tests/test_game_stage.gd`
9. `tasks/024_game_stage_orchestration/RESULT.md` (tạo mới)

## Yêu cầu chi tiết từng file

### 1. `Client/sim/hud/normal_game_strategy.gd` (`NormalGameStrategy`)
- Thêm `var super_fighter_variant: int = 0`.
- Cập nhật `_init(p_variant: int = 0) -> void`:
  - Gọi `super._init()`.
  - `super_fighter_variant = p_variant`
  - `strategy_name = "SuperFighter" if p_variant == 1 else "Normal"`
  - Tương thích ngược hoàn toàn với `NormalGameStrategy.new()`.

### 2. `Client/sim/hud/game_context.gd` (`GameContext`)
- Thêm các trường sở hữu đúng `CGameContext`:
  - `var play_map: PlayMap = null` (`0x006E206E`)
  - `var match_clock: GameClock = null` (`0x006E204D`)
  - `var bombers: Array[GOBomber] = []` (`0x006E1F05`)
  - `var match_finished: bool = false` (`0x006E2007`)
  - `var is_bonus_context: bool = false` (`0x006E1FF9`)
- Thêm các hàm:
  - `# @orig_method: 0x006E206E CGameContext::GetPlayMap` -> `func get_play_map() -> PlayMap`
  - `func bind_play_map(p_map: PlayMap) -> void`
  - `func bind_clock(p_clock: GameClock) -> void`
- Giữ nguyên toàn bộ field và method hiện có (reset `match_finished = false`, `is_bonus_context = false`, `bombers.clear()` trong `reset()`).

### 3. `Client/sim/game_stage.gd` (`GameStage`)
Thêm đầy đủ cây sở hữu và phương thức điều hành kèm `# @orig_method: 0x...`:
- Thuộc tính:
  - `var exit_flag: bool = false` (`this[5343]`)
  - `var cpp_exit_stage_id: int = -1`
  - `var result_document: GameResultDocument = null` (`this[5394]`)
  - `var result_reward_dlg: GameResultRewardDlg = null` (`this[5395]`)
  - `var mode_result_dlg: RefCounted = null` (`this[5396]`)
  - `var bonus_swap_state: int = 0` (`this[5402]`)
  - `var saved_context_index: int = -1` (`this[5403]`)
  - `var bonus_flag_active: bool = false`
  - `var backup_components: Array[GameComponent] = []` (`this[5404]`)
  - `var game_context: GameContext = null` (`this[5407]`)
  - `var active_context_index: int = 0` (`this[5408]`)
  - `var game_contexts: Array[GameContext] = []` (`this[5409..5410]`)
  - `var active_components: Array[GameComponent] = []` (`this[5413]`)
  - `var game_strategy: GameStrategy = null` (`this[5417]`)
  - `var rpg_wnds: Array = [null, null, null]` (`this[5418..5420]`: `[GameQuestWnd, GameMiniMapWnd, GamePartyWnd]`)
  - `var lucky_card_dlg: LuckyCardSelectDlg = null` (`this[5561]`)
  - `var chat_rect: Rect2i = Rect2i(25, 463, 442, 66)`
  - `var chat_input_rect: Rect2i = Rect2i(25, 539, 438, 12)`
  - `var notice_rect: Rect2i = Rect2i(647, 38, 140, 12)`
  - `var chat_bg_asset: String = ""`
  - `var pending_map_id: int = -1`
  - `var stage_advance_count: int = 0`
  - `var _result_tick_callback: Callable = Callable()`
  - `var _match_controller: MatchController = null`
- Phương thức bắt buộc:
  - `func ensure_game_context() -> GameContext` (tạo nếu null, đưa vào `game_contexts` nếu rỗng, bind `match_clock`)
  - `# @orig_method: 0x006FFFDB` `func get_active_context() -> GameContext`
  - `# @orig_method: 0x00704E16` `func select_context(idx: int) -> bool`
  - `# @orig_method: 0x006FFFF5` `func is_bonus_active() -> bool`
  - `# @orig_method: 0x00704EA8` `func get_active_remaining_ms() -> int`
  - `# @orig_method: 0x00988CCC` `static func is_mon_season2_theme(map_theme_id: int) -> bool`
  - `# @orig_method: 0x00700F05` `func create_strategy_c(cpp_game_type: int, map_theme_id: int = -1, is_bonus_stage: bool = false, local_player_count: int = 1) -> GameStrategy`
  - `static func to_cpp_component_case(e_game_mode: int) -> int` (ánh xạ `GameplayEnums.EGameMode` -> case `sub_73D4B0`, mặc định `0`)
  - `func create_strategy_for_godot_mode(e_game_mode: int, map_theme_id: int = -1, is_bonus_stage: bool = false, local_player_count: int = 1) -> GameStrategy`
  - `# @orig_method: 0x0070139A` `func create_rpg_wnds(cpp_game_type: int) -> Array`
  - `# @orig_method: 0x0070C5DC` `func swap_bonus_state(next_state: int, bonus_ctx_index: int = 1) -> int`
  - `# @orig_method: 0x0070EEF3` `static func resolve_map_bgm_c(dynamic_map_idx: int, map_name: String, dynamic_bgm_name: String, rand_val: int = 0) -> String`
  - `# @orig_method: 0x00708BF6` `func update_components(delta_ms: int) -> void`
  - `# @orig_method: 0x006FFE5A` `func update_game_wnds() -> void`
  - `# @orig_method: 0x0070B57D` `func check_alive_teams_end(alive_team_ids: Array[int], suppress_auto_end: bool = false) -> bool`
  - `# @orig_method: 0x00708FFE` `func request_exit_stage(return_to_lobby: bool = false) -> void`
  - `# @orig_method: 0x0071AD24` `func advance_next_stage(next_map_id: int) -> void`
  - `func init_stage_for_match(p_mode: int, p_map_name: String, p_cols: int, p_rows: int, p_spawns: Array[Vector2i], p_map_theme_id: int = -1, p_is_bonus: bool = false, p_local_players: int = 1, p_time_limit_ms: int = 180000) -> void`:
    - Cập nhật `game_mode = p_mode`, `exit_flag = false`, `bonus_swap_state = 0`, `saved_context_index = -1`, `bonus_flag_active = false`.
    - `ensure_game_context()`, tạo/gắn `PlayMap.new(p_cols, p_rows)` + `set_starting_points(p_spawns)` vào `game_context`.
    - Gọi `create_strategy_for_godot_mode(...)` và `create_rpg_wnds(GameplayEnums.to_cpp_game_type(p_mode))`.
    - Tạo component qua `GameComponent.create_for_case(to_cpp_component_case(p_mode))` vào `active_components` (gọi `on_start()` nếu là `GameComponent`).
    - Tạo mới `result_document = GameResultDocument.new()`.
  - `func bind_match_controller(ctrl: MatchController) -> void`
  - `func get_match_controller() -> MatchController`
  - `func set_result_tick_callback(cb: Callable) -> void`
  - `func drain_emitted_sounds() -> Array[int]`
  - `on_match_tick(ticks, start_tick)` (`0x0071BF9A`):
    - Lặp `i in range(ticks)`:
      1. `step_screen_shake()` (1 lần/tick!)
      2. Nếu `exit_flag or match_paused`: `break`
      3. Gọi `_sub_tick_callback.call(start_tick + i)` nếu valid
      4. `update_components(GameObject.TICK_MS)`
      5. `update_game_wnds()`
  - `on_update(ticks, p_total_ticks, now_ms)` (`0x0070572A`):
    - Chưa active: `on_intro_wait()`.
    - Đang chạy (`rem_ms > 0 and match_clock.clock_running`): gọi `on_match_tick(...)`, gọi `_result_tick_callback` nếu valid, kiểm `u32(rem_ms - COUNTDOWN_MIN_MS) <= COUNTDOWN_MAX_OFFSET` -> append `165`.
    - Hết giờ / kết thúc: gọi `on_match_end()`, gọi `_result_tick_callback` nếu valid.
  - `on_leave()` (`0x00718C5A`): dừng đồng hồ, dọn `exit_flag`, xóa callback & `_match_controller = null`, gọi `on_end()` trên `active_components`.
- **Giữ tương thích ngược 100%** với `HiddenCatchGameStage` và 4 test cũ trong `TestGameStage`.

### 4. `Client/sim/runtime/match_controller.gd` (`MatchController`)
- Trong `_init(p_ctx, p_stage)`:
  - `game_stage = p_stage if p_stage != null else GameStage.new()`
  - `game_stage.bind_match_controller(self)`
  - `game_context = game_stage.ensure_game_context()`
- Trong `_clear_callback_cycles()`: thêm `game_stage.set_result_tick_callback(Callable())` và `game_stage.bind_match_controller(null)`.
- Trong `load_map(...)`:
  - Gọi `game_stage.init_stage_for_match(ctx.selected_game_mode, map_name, tile_grid.cols, tile_grid.rows, tile_grid.spawns, -1, false, 2 if ctx.is_two_player_mode() else 1, 180000)`.
  - Đồng bộ `game_strategy = game_stage.game_strategy` và `game_context.bombers = bombers`.
- Trong `step_tick()`:
  - **XÓA dòng gọi lặp `game_stage.step_screen_shake()`** (trước đây ở dòng 1222).
  - Giữ `step_tick()` có thể gọi trực tiếp từ unit test độc lập (`MatchController.new(ctx)` không qua `StageRouter`).
- Thêm 2 adapter callback nhỏ cho `GameStage`:
  - `func _on_stage_sub_tick(_tick_id: int) -> void`: gọi `step_tick()` nếu `game_stage == null or game_stage.round_state != StageEnums.EGameRoundState.ROUND_RESULT`.
  - `func _on_stage_result_tick() -> void`: gọi `step_tick()` nếu `game_stage != null and game_stage.round_state == StageEnums.EGameRoundState.ROUND_RESULT`.
- Trong `_finalize_match(...)`:
  - Gán `game_context.match_finished = true`.
  - Gán `game_stage.result_reward_dlg = result_reward_dlg`.
  - Nếu `game_stage.result_document != null`: gọi `game_stage.result_document.populate_result(rows, winning_team)` (với danh sách tóm tắt người chơi tối thiểu).

### 5. `Client/sim/runtime/stage_router.gd` (`StageRouter`)
- Trong `start_quick_match(...)`:
  - `active_match = MatchController.new(ctx, gs)`
  - `if gs != null`: gắn `gs.bind_match_controller(active_match)`, `gs.set_sub_tick_callback(Callable(active_match, "_on_stage_sub_tick"))`, `gs.set_result_tick_callback(Callable(active_match, "_on_stage_result_tick"))`.
  - Gọi `active_match.load_map(...)`.
- Trong `step_tick(now_ms)`:
  - **CHỈ gọi `current_stage.on_update(1, total_ticks, now_ms)`** (XÓA lời gọi tách rời `active_match.step_tick()`).
  - Nếu `current_stage is GameStage`: xả `for sid in (current_stage as GameStage).drain_emitted_sounds(): ctx.emit_sound(sid)`.

### 6. `Client/view/runtime/game_stage_view.gd` (`GameStageView`)
- Thêm `var game_stage: GameStage = null`.
- Thêm `func bind_game_stage(p_stage: GameStage, p_catalog: CatalogDB) -> void`:
  - Lưu `game_stage = p_stage`.
  - Áp dụng `p_stage.chat_rect` và `p_stage.notice_rect` lên `_chat_log_label` và `_notice_ticker_label` (khi node đã tạo và `p_stage != null`).
  - Gọi logic bind trận hiện có với `p_stage.get_match_controller() if p_stage != null else null`.
- `func bind_match(p_match: MatchController, p_catalog: CatalogDB) -> void`: chuyển tiếp qua `bind_game_stage(p_match.game_stage, p_catalog)` nếu `p_match != null and p_match.game_stage != null`, ngược lại giữ fallback an toàn khi `p_match == null`.

### 7. `Client/view/runtime/main.gd` (`MainRuntime`)
- Trong `_start_selected_match()`: gọi `game_view.bind_game_stage(router.current_stage as GameStage, catalog)` thay cho `game_view.bind_match(match_ctrl, catalog)`.
- Trong `_unhandled_key_input` nhánh `KEY_ESCAPE` khi đang ở `STAGE_GAME`: gọi `(router.current_stage as GameStage).request_exit_stage(false)` (nếu `router.current_stage is GameStage`, fallback `router.enter_stage(...)`).

### 8. `Client/tests/test_game_stage.gd` (`TestGameStage`)
- Giữ nguyên 4 test cũ.
- Thêm test kiểm chứng toàn bộ **50/50 case Unicorn** trong `cases.json` (`is_mon_season2_theme`, `select_context`, `is_bonus_active`, `step_screen_shake`, `create_strategy_c`, `swap_bonus_state`, `request_exit_stage`).
- Thêm test điều hành end-to-end qua `StageRouter -> GameStage -> MatchController`:
  - `step_screen_shake()` chỉ giảm đúng **1 tick** mỗi `router.step_tick()`.
  - `emitted_sounds` (`165`) được xả sang `ctx` (không tích tụ trong `GameStage.emitted_sounds`).
  - `exit_flag = true` ngắt sớm `_sub_tick_callback`.
  - `GameStage` khởi tạo đủ `game_context`, `play_map`, `game_strategy`, `active_components`, `rpg_wnds` (3 cửa sổ khi RPG, null khi thường), `result_document`.
  - `advance_next_stage` đóng/xóa dialog kết quả & tăng `stage_advance_count`.
  - `resolve_map_bgm_c` cho `Event`, `Xmas`, tên map thường.

## Điều kiện xong
- Khớp 100% 50/50 case Unicorn trong `cases.json` + test điều hành end-to-end.
- Không sửa ngoài 9 file liệt kê ở trên. Không tạo class trùng.
- Ghi `# @orig_method: 0x...` phía trên mỗi hàm C++.
- Trong `tasks/024_game_stage_orchestration/RESULT.md`: ghi `Trạng thái: XONG (chưa chạy test)` (không bao giờ ghi "test đã qua"), liệt kê file đã sửa, và điền bảng `ASSETS` (có `fx/RPG/RPG_ChatBg` nếu dùng tới, ghi đúng trạng thái kiểm tra).

<!-- sync: 024 -->
