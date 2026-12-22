# Spec: Điều Hành Màn Hình Game (`CGameStage` theo `game_screen_matrix.md`)

> Nguồn đối chiếu: `AnalizeVNClient/ca_unpacked.exe` & `ca_unpacked.exe.i64` (IDA MCP + disassembly), `game_screen_matrix.md` (§2, §3.1, §4, §4.1, §4.3), Unicorn `traces/024_game_stage_orchestration_expected.json` (50/50 case pass).

## 1. Cây Sở Hữu Cốt Lõi (`CGameStage` — `0x0070CBAF`, `0x0071A9EC`, `0x00718AC8`)
- **`[XÁC NHẬN — IDA]`** `CGameStage` là trung tâm điều hành màn trận (`stage_id = 4` trong Godot `STAGE_GAME`, C++ `18`):
  - `this[5342]` `match_clock: GameClock` (cache từ `game_context.match_clock` qua `sub_6E204D`).
  - `this[5343]` `exit_flag: bool` (bật `true` khi rời màn tại `sub_708FFE`, ngắt vòng tick sớm tại `sub_71BF9A`).
  - `this[5394]` `result_document: GameResultDocument` (tạo mới khi nạp map tại `sub_718AC8`).
  - `this[5395]` `result_reward_dlg: GameResultRewardDlg`.
  - `this[5396]` `mode_result_dlg: RefCounted` (`MonSeason2ResultDlg` hoặc `RPGGameResultDlg`).
  - `this[5402]` `bonus_swap_state: int` (mặc định `0`, giá trị hợp lệ `0..3`).
  - `this[5403]` `saved_context_index: int` (mặc định `-1`).
  - `this[5404]` `backup_components: Array[GameComponent]`.
  - `this[5407]` `game_context: GameContext` (getter `sub_6FFFDB` @ `0x006FFFDB`).
  - `this[5408]` `active_context_index: int` (`select_context` `sub_704E16` @ `0x00704E16`).
  - `this[5409..5410]` `game_contexts: Array[GameContext]`.
  - `this[5413]` `active_components: Array[GameComponent]`.
  - `this[5417]` `game_strategy: GameStrategy` (factory `sub_700F05` @ `0x00700F05`).
  - `this[5418..5420]` `rpg_wnds: Array` (tối đa 3 cửa sổ phụ RPG: `[GameQuestWnd, GameMiniMapWnd, GamePartyWnd]`, tạo tại `sub_70139A` @ `0x0070139A`).
  - `this[5561]` `lucky_card_dlg: LuckyCardSelectDlg`.
- **`[XÁC NHẬN — IDA]`** `CGameContext` (`0x006EE9C9`, `0x006E206E`, `0x006E204D`, `0x006E1F05`, `0x006E2007`, `0x006E1FF9`) sở hữu:
  - `play_map: PlayMap` (`0x006E206E`, offset `+0x1DF040`)
  - `match_clock: GameClock` (`0x006E204D`)
  - `bombers: Array[GOBomber]` (`0x006E1F05`)
  - `match_finished: bool` (`0x006E2007`)
  - `is_bonus_context: bool` (`0x006E1FF9`, offset `+0x1DF0D8`)

## 2. Strategy Factory & Bố Cục HUD (`0x00700F05`, `0x00988CCC`, `0x007E6DBD..E90`)
- **`[XÁC NHẬN — Unicorn]`** `is_mon_season2_theme(map_theme_id: int) -> bool` (`sub_988CCC` @ `0x00988CCC`):
  - Trả `true` khi `map_theme_id == 113 || map_theme_id == 115`, ngược lại `false`.
- **`[XÁC NHẬN — Unicorn]`** `create_strategy_c(cpp_game_type, map_theme_id, is_bonus_stage, local_player_count)` (`sub_700F05` @ `0x00700F05`), kiểm tra đúng thứ tự ưu tiên:
  1. `cpp_game_type == 17` -> `RPGGameStrategy` (`sub_7E6E28`):
     - `chat_rect = Rect2i(25, 413, 442, 66)`
     - `chat_input_rect = Rect2i(27, 481, 570, 12)`
     - `notice_rect = Rect2i(145, 7, 565, 12)`
     - `chat_bg_asset = "RPG/RPG_ChatBg"` (`aRpgRpgChatbg`)
  2. `is_bonus_stage == true` -> `NormalGameStrategy(0)` (`sub_7E6DBD`):
     - `chat_rect = Rect2i(25, 463, 442, 66)`
     - `chat_input_rect = Rect2i(25, 539, 438, 12)`
     - `notice_rect = Rect2i(647, 38, 140, 12)`
     - `chat_bg_asset = ""`
  3. `cpp_game_type in [18, 21, 25]` -> `NormalGameStrategy(1)` (`sub_7E6DF2`, `super_fighter_variant = 1`), bố cục mặc định như (2).
  4. `is_mon_season2_theme(map_theme_id)` (`113` hoặc `115`) -> `MonSeason2GameStrategy` (`sub_7E6E5C`):
     - `notice_rect = Rect2i(145, 7, 462, 12)`, `chat_bg_asset = ""`
     - Nếu `local_player_count <= 1`: `chat_rect = Rect2i(25, 457, 442, 66)`, `chat_input_rect = Rect2i(27, 525, 570, 12)`.
     - Nếu `local_player_count > 1`: `chat_rect = Rect2i(25, 442, 442, 66)`, `chat_input_rect = Rect2i(27, 500, 570, 12)`.
  5. `map_theme_id == 114` -> `ConfusedFightGameStrategy` (`sub_7E6E90`), bố cục mặc định như (2).
  6. Còn lại -> `NormalGameStrategy(0)` (`sub_7E6DBD`), bố cục mặc định như (2).

## 3. Cửa Sổ Phụ RPG (`0x0070139A`, `0x006FFE5A`)
- **`[XÁC NHẬN — IDA]`** `create_rpg_wnds(cpp_game_type: int)` (`sub_70139A` @ `0x0070139A`):
  - Chỉ tạo khi `cpp_game_type == 17`: `[GameQuestWnd.new(), GameMiniMapWnd.new(), GamePartyWnd.new()]`.
  - Chế độ khác: `[null, null, null]`.
- **`[XÁC NHẬN — IDA]`** `update_game_wnds()` (`sub_6FFE5A` @ `0x006FFE5A`): duyệt 3 slot `rpg_wnds[0..2]`, gọi method update nếu tồn tại (`has_method("step_wnd")`).

## 4. Chuyển Context & Hoán Đổi Component Bonus (`0x00704E16`, `0x006FFFF5`, `0x0070C5DC`, `0x00704EA8`)
- **`[XÁC NHẬN — Unicorn]`** `select_context(idx: int) -> bool` (`sub_704E16` @ `0x00704E16`):
  - Chỉ chấp nhận `0 <= idx < game_contexts.size()`.
  - Hợp lệ: gán `active_context_index = idx`, `game_context = game_contexts[idx]`, cập nhật `match_clock` nếu có, trả `true`.
  - Không hợp lệ (hoặc mảng rỗng): không thay đổi gì, trả `false`.
- **`[XÁC NHẬN — Unicorn]`** `is_bonus_active() -> bool` (`sub_6FFFF5` @ `0x006FFFF5`):
  - Trả `true` CHỈ khi `game_context != null and game_context.is_bonus_context and bonus_swap_state == 1`.
- **`[XÁC NHẬN — Unicorn]`** `swap_bonus_state(next_state: int, bonus_ctx_index: int = 1) -> int` (`sub_70C5DC` @ `0x0070C5DC`):
  - Nếu `bonus_swap_state == next_state`: no-op, trả `next_state`.
  - `next_state == 1`: chép `active_components` sang `backup_components`, xóa `active_components`, lưu `saved_context_index = active_context_index`, gọi `select_context(bonus_ctx_index)`, bật `bonus_flag_active = true`, gán `bonus_swap_state = 1`.
  - `next_state == 3`: xóa `active_components`, chép `backup_components` về `active_components`, xóa `backup_components`, gọi `select_context(saved_context_index)`, đặt `saved_context_index = -1`, tắt `bonus_flag_active = false`, gán `bonus_swap_state = 3`.
  - `next_state == 0` hoặc `2`: chỉ cập nhật `bonus_swap_state = next_state`.
  - Giá trị khác (vd `4`): KHÔNG thay đổi `bonus_swap_state`, trả `next_state - 3`.
- **`[XÁC NHẬN — IDA]`** `get_active_remaining_ms()` (`sub_704EA8` @ `0x00704EA8`): nếu `is_bonus_active()` thì lấy thời gian từ `game_contexts[saved_context_index]` (nếu hợp lệ), ngược lại từ `game_context`.

## 5. `PlayMapBGM` (`0x0070EEF3`, `CGameStage::vtable+620`)
- **`[XÁC NHẬN — IDA]`** `resolve_map_bgm_c(dynamic_map_idx: int, map_name: String, dynamic_bgm_name: String, rand_val: int = 0) -> String`:
  - Nếu `dynamic_map_idx == -1`: nếu `map_name.contains("Event")` -> `"Mp3/EventBgm"`, ngược lại `""`.
  - Ngược lại: nếu `dynamic_bgm_name.contains("Xmas")` -> `"Mp3/Carol%02d" % (absi(rand_val) % 4)`, ngược lại nếu `dynamic_bgm_name` khác rỗng -> `"Mp3/%s" % dynamic_bgm_name`, ngược lại `""`.

## 6. Thứ Tự Điều Hành Mỗi Tick & Kết Thúc/Chuyển Màn (`0x0070572A`, `0x0071BF9A`, `0x0070151D`, `0x00708BF6`, `0x0070B57D`, `0x00708FFE`, `0x0071AD24`)
- **`[XÁC NHẬN — Unicorn]`** `step_screen_shake()` (`sub_70151D` @ `0x0070151D`):
  - Nếu `shake_ticks <= 0`: giữ nguyên `0` và không đổi offset.
  - Giảm `shake_ticks -= 1`. Nếu sau giảm `== 0`: `shake_offset = Vector2i.ZERO`.
  - Ngược lại: `idx = int(shake_ticks / 3) & 7`, bảng 8 hướng với biên độ `a = shake_amplitude`:
    - `0`: `(a, a)`, `1`: `(a, -a)`, `2`: `(-a, a)`, `3`: `(0, -a)`, `4`: `(-a, -a)`, `5`: `(a, 0)`, `6`: `(0, a)`, `7`: `(-a, 0)`.
- **`[XÁC NHẬN — IDA]`** `on_update(ticks, p_total_ticks, now_ms)` (`sub_70572A` @ `0x0070572A`) là **nguồn gọi tick DUY NHẤT** trong trận:
  - Khi `!match_clock.clock_active`: gọi `on_intro_wait()`.
  - Khi `rem_ms > 0 and match_clock.clock_running`:
    - Gọi `on_match_tick(ticks, p_total_ticks - ticks + 1)`: lặp `ticks` lần theo đúng thứ tự:
      1. `step_screen_shake()` **đúng 1 lần/tick** (`0x0070485C -> 0x0070151D`).
      2. Nếu `exit_flag or match_paused`: `break`.
      3. Gọi `_sub_tick_callback` (`MatchController._on_stage_sub_tick`).
      4. `update_components(GameObject.TICK_MS)` (`0x00708BF6`).
      5. `update_game_wnds()` (`0x006FFE5A`).
    - Sau vòng tick: gọi `_result_tick_callback` (nếu valid), rồi kiểm tra `u32(rem_ms - 1001) <= 0x2326` để đẩy SFX `165` vào `emitted_sounds`.
  - Ngược lại (hết giờ / `ROUND_RESULT`): gọi `on_match_end()` (`0x00704837`) và `_result_tick_callback` (nếu valid) để anim thắng/thua & dialog kết quả tiếp tục chạy.
- **`[XÁC NHẬN — IDA]`** `check_alive_teams_end(alive_team_ids: Array[int], suppress_auto_end: bool = false) -> bool` (`sub_70B57D` @ `0x0070B57D`):
  - Trả `false` nếu `round_state == ROUND_RESULT` hoặc `suppress_auto_end`.
  - Đếm số team distinct `>= 0` (hoặc số phần tử nếu `alive_team_ids` là danh sách team duy nhất); trả `true` khi count `<= 1`.
- **`[XÁC NHẬN — Unicorn]`** `request_exit_stage(return_to_lobby: bool = false) -> void` (`sub_708FFE` @ `0x00708FFE`):
  - Đặt `exit_flag = true`.
  - Lưu `cpp_exit_stage_id = 20 if return_to_lobby else 11`.
  - Gọi `request_transition(STAGE_LOBBY if return_to_lobby else STAGE_PREPARE)`.
- **`[XÁC NHẬN — IDA]`** `advance_next_stage(next_map_id: int) -> void` (`sub_71AD24` @ `0x0071AD24`):
  - Đóng/xóa `result_reward_dlg`, `mode_result_dlg`, `lucky_card_dlg`, reset `exit_flag = false`, `round_state = ROUND_INTRO`, `game_result = -1`, `pending_map_id = next_map_id`, tăng `stage_advance_count += 1`.
  - **`[UNKNOWN]`** Luật quyết định phát gói server `571` / `572` để tự qua màn nằm phía server (không có trong client binary).

<!-- sync: 024 -->
