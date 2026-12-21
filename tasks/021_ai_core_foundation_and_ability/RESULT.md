# RESULT: TASK 021 — Lõi nền AI & Bảng khả năng

## Trạng thái
`XONG (chưa chạy test)`

## File đã sửa / tạo (11/11 file đúng phạm vi `TASK.md`)
1. `Client/sim/ai/i_ai_able_object.gd`
   - Giữ nguyên 3 hằng `game_unknown_11`, 5 hằng `ACTION_*`, `decode_ai_action_bits`, `get_ai_tile`, `is_ai_targetable`.
   - Thêm 6 hằng vtable (`0x00C33AEC`, `0x00C34834`, `0x00C60254`, `0x00C613AC`, `0x00C5B0B4`, `0x00C65EA4`), `TICK_DURATION_MS = 33.33333206176758`, `TILE_WIDTH_PX = 40.0`.
   - Thêm `calc_ticks_per_tile(speed: int) -> int` (`# @orig_method: 0x00594E2C`) mô phỏng cắt `float32` qua `PackedFloat32Array`, trả `0` nếu `speed <= 0`.
   - Thêm các stub ảo cho đầy đủ 44 slot vtable (`vt+0..+172`, `can_pick_item` trả `true`).
2. `Client/sim/ai/ai_battle_ability.gd`
   - Sửa `# @orig_method`: `_init = 0x0078831C`, `dispose = 0x00788261`, `has_ability = 0x00788215`, `get_ability = 0x00788366`, `set_ability = 0x0078839F`, `configure_for_level = 0x007883DA`, `add_event_npc_provocation = 0x00788816`, `calc_many_bombs_threshold` / `is_many_bombs = 0x00789105`.
   - Port bảng 7 cấp (`0..6`) × ability ID `0..11`, `add_event_npc_provocation()` (`12 -> (1, -1, 800)`), `set_ability` chỉ chèn khi key chưa tồn tại đúng `sub_78839F`.
   - Port `calc_many_bombs_threshold` & `is_many_bombs` dùng mask `& 0xFFFFFFFF` và `PackedFloat32Array` cho `ratio_f32`.
   - Giữ nguyên 12 trường legacy shim kèm `# shortcut: legacy shim, remove after tasks 022..024` qua `_update_legacy_shim(p_level)`.
3. `Client/sim/ai/ai_goal.gd`
   - Sửa `STATUS_FAILED = 2`, `STATUS_COMPLETED = 3` và đầy đủ 15 hằng `GOAL_*` (`0..14, 16`; không có `15`).
   - Sửa `# @orig_method`: `_init = 0x007888EE`, `dispose = 0x00788914`, `activate = 0x0078891B`, `get_goal_type = 0x007889AE`, `is_failed = 0x007889D2`, `is_completed = 0x007889DC`, `activate_if_inactive = 0x00788A3C`.
   - Thêm `dispose()`, `handle_message()`, `reset()`, `process_c()`; giữ legacy `process() -> int`.
4. `Client/sim/ai/ai_goal_composite.gd`
   - Sửa `# @orig_method`: `_init = 0x00789C68`, `dispose = 0x00789E9E`, `remove_all_subgoals = 0x00789CAC`, `process_subgoals` / `process_subgoals_c = 0x00789CE3`, `remove_subgoal_by_type = 0x00789EDE`.
   - Thêm `continue_on_fail: bool = false`, sửa nhánh `front.is_failed()` khi `not continue_on_fail` -> `remove_all_subgoals()` và trả `STATUS_FAILED`.
   - Thêm `remove_subgoal_by_type(p_type: int) -> bool`.
5. `Client/sim/ai/ai_goal_wait.gd`
   - Thêm `duration_ticks`, `start_tick`, `dispose()` (`0x0079170D`), `activate_at()` (`0x00791750`), `process_c()` (`0x0079176A`, so sánh chặt `cur_tick > start_tick + duration_ticks`).
   - Giữ legacy `wait_ticks` và `process() -> int`.
6. `Client/sim/ai/ai_goal_provocation.gd`
   - Thêm `duration_ticks = 26`, `start_tick`, `dispose()` (`0x0078EB96`), `activate_at()` (`0x0078EBD9`), `process_c()` (`0x0078EBF3`, gán `action_state["mask"] = 0x1000` bằng phép `=`, không sửa mask khi đã hoàn tất).
   - Giữ nguyên tham số thứ 2 `p_emote_id` của `_init` và legacy `emote_ticks` / `process() -> int`.
7. `Client/sim/ai/ai_goal_move_one_dir.gd`
   - Đổi `extends AIGoal` thành `extends AIGoalComposite`.
   - Thêm `dispose()` (`0x0078EA7D`) và `process_c()` (`0x0078EAA9`, `mask |= (move_dir + 1) | 0x2000`).
   - Giữ legacy `remaining_ticks` và `process() -> int`.
8. `Client/sim/bomb/ai_goal_bomb.gd` (không tạo bản sao trong `Client/sim/ai/`)
   - Đổi `extends RefCounted` thành `extends AIGoal`.
   - Bỏ khai báo trùng `STATUS_*`, `status`, `goal_type`, `activate_if_inactive`; giữ `GOAL_TYPE_BOMB = GOAL_BOMB` và `ACTION_PLACE_BOMB = IAIAbleObject.ACTION_FLAG_BOMB`.
   - Giữ `_init(p_agent: RefCounted = null)`, `owner_agent`, `set_can_place_callback`, `activate`, `can_place_bomb`.
   - Sửa xung đột chữ ký Godot 4 (xem mục dưới): thêm `process() -> int`, `process_c()`, và giữ logic trả `Dictionary` ở `process_bomb(p_action_flags, p_map) -> Dictionary`.
9. `Client/tests/ai/test_ai_core_foundation.gd` (tạo mới)
   - Phủ đủ 55 case Unicorn từ `tasks/021_ai_core_foundation_and_ability/cases.json`: `goal_is_failed` (4), `goal_is_completed` (4), `get_ticks_per_tile` (8), `goal_wait_process` (4), `goal_provocation_process` (3), `goal_move_one_dir_process` (8), `is_many_bombs` (24).
   - Bổ sung kiểm tra bảng `AIBattleAbility` cấp `0..6` (đủ ID `0..12`), `add_event_npc_provocation()` (`12 -> (1, -1, 800)`), hằng `AIGoal`/`IAIAbleObject`, phân cấp kế thừa `AIGoalMoveOneDir is AIGoalComposite` & `AIGoalBomb is AIGoal`, `AIGoalComposite.process_subgoals()` / `process_subgoals_c()` với `continue_on_fail = false/true`, và `remove_subgoal_by_type()`.
10. `Client/tests/run_tests.gd`
    - Chỉ thêm `TestAICoreFoundation.new(),` vào `_system_suites()`.
11. `tasks/021_ai_core_foundation_and_ability/RESULT.md` (tạo mới).

## Giả định, chỗ chưa chắc, mâu thuẫn
- **Mâu thuẫn chữ ký GDScript 4 ở `AIGoalBomb.process()`**: `TASK.md` yêu cầu `AIGoalBomb extends AIGoal` đồng thời giữ `process(p_action_flags, p_map) -> Dictionary`. Trong Godot 4 GDScript, override `AIGoal.process() -> int` với khác số tham số và khác kiểu trả về gây **parse error** (ngay cả khi có tham số mặc định). Đã grep toàn bộ `Client/` và xác nhận không có caller nào gọi `AIGoalBomb.process(...)` (`TestBombCoreAndSkills` chỉ kiểm tra `AIGoalBomb.new() != null`). Vì vậy đã để `func process() -> int` khớp lớp cha, `func process_c(action_state, _cur_tick) -> int` cho luồng C++, và đặt helper trả `Dictionary` ở `func process_bomb(p_action_flags: int = 0, p_map: TileGrid = null) -> Dictionary`.
- **`AIGoalProvocation._init`**: Giữ `p_emote_id: int = 0` ở vị trí tham số 2 để tương thích ngược với `TestAIGoalsAndBattle` (`AIGoalProvocation.new(ai, 2)`) và `ai_battle_player.gd` (`AIGoalProvocation.new(self, 1)`), thêm tham số tùy chọn thứ 3 `p_duration_ticks: int = 26`.
- **`AIGoalWait._init`**: `wait_ticks = maxi(p_ticks, 1)` cho legacy shim và `duration_ticks = p_ticks` theo đúng `sub_7916D4` (`this[6] = a3`).
- **`AIGoal.STATUS_FAILED` / `STATUS_COMPLETED`**: Đã grep `Client/sim/ai/`, `Client/sim/bomb/`, `Client/tests/ai/`, `Client/tests/bomb/` xác nhận không có code nào so sánh/gán số cứng `0..3` cho `status` hay số cứng cho `goal_type`.
- **Dò tay / kiểm chứng công thức**: Đã chạy script Python kiểm tra độc lập công thức số học/bitwise/float32 (IEEE-754) khớp 55/55 case trong `cases.json`. Chưa chạy Godot headless test suite trong sandbox DEV; chưa đối chiếu lại `ca_part*.c` vì `code.c` trong gói đã chứa đầy đủ hàm cần port.
- **Lưu ý khác**: Môi trường DEV không phải repo `.git`, không chạy được `git status` để đối chiếu diff.

## Cần lead cung cấp
- Chạy test headless Godot trên máy thật (`Client/tests/run_tests.gd`) để kiểm chứng biên dịch GDScript 4 và kết quả `TestAICoreFoundation`, `TestAIGoalsAndBattle`, `TestBombCoreAndSkills`, và `MatchController`.
- Xác nhận phương án giữ `AIGoalBomb.process_bomb()` (thay vì `process(p_action_flags, p_map) -> Dictionary`) có phù hợp cho các task `022..024` hay cần đổi chữ ký ở lớp cha `AIGoal`.

## ASSETS
| Đường dẫn trên Drive | Đích res:// | Hàm dùng | Trạng thái (đã thấy / chưa xác nhận / THIẾU) |
|---|---|---|---|
| *(Không có asset trực tiếp trong gói lõi nền)* | — | — | — |
