# RESULT — Task 023: Port `CAIGoalEvaluator`, 5 Evaluator & `CGridMan::FindReachableItems`

- **Trạng thái:** `XONG (chưa chạy test)`

## File đã sửa / tạo (10/10 file đúng phạm vi `TASK.md`)
1. `Client/sim/system/grid_man.gd` — thêm `MAX_ITEM_BFS_NODES = 100`, `item_candidate_less` (`0x00793DF6`), và `find_reachable_items` (`0x0079AEEC` / `0x007980A2`) ở cuối file; giữ nguyên toàn bộ hàm Task 022.
2. `Client/sim/ai/ai_goal_evaluator.gd` — cập nhật `# @orig_method` (`_init=0x0078CBD1`, `dispose=0x0078CC22`, `copy_cached_path=0x0078D448`, `rand_range_c=0x0078BB75`, `remaining_bomb_slots=0x0078883B`), thêm thuộc tính/hàm C++ (`goal_id`, `grid_man`, `ability`, `cached_path`, `init_c`, `get_goal_id`, `get_cached_path`, `clear_cached_path`, `copy_cached_path`, `rand_range_c`, `remaining_bomb_slots`, `calculate_desirability_c`), giữ legacy float shim.
3. `Client/sim/ai/ai_goal_fight_evaluator.gd` — cập nhật `# @orig_method` (`_init=0x0078CD2B`, `dispose=0x0078CD59`, `calculate_desirability_c=0x0078CD7D`), giữ legacy float shim.
4. `Client/sim/ai/ai_goal_block_break_evaluator.gd` — cập nhật `# @orig_method` (`_init=0x0078CC67`, `dispose=0x0078CC95`, `calculate_desirability_c=0x0078CCB9`), giữ legacy float shim.
5. `Client/sim/ai/ai_goal_get_item_evaluator.gd` — cập nhật `# @orig_method` (`_init=0x0078D45B`, `dispose=0x0078D1D8`, `item_priority_cmp=0x0078BBB2`, `build_item_priority_list=0x0078D51A`, `calculate_desirability_c=0x0078D754`), thêm `BLACKLIST_ITEM_IDS = [7, 8, 11]` và `_set_cached_path_from`, giữ legacy float shim.
6. `Client/sim/ai/ai_goal_move_aside_evaluator.gd` — cập nhật `# @orig_method` (`_init=0x0078CDF7`, `dispose=0x0078CE25`, `calculate_desirability_c=0x0078CE49`), giữ legacy float shim.
7. `Client/sim/ai/ai_goal_push_block_evaluator.gd` — cập nhật `# @orig_method` (`_init=0x0078CE86`, `dispose=0x0078CEB4`, `calculate_desirability_c=0x0078CED8`), giữ legacy float shim.
8. `Client/tests/ai/test_ai_goal_evaluators.gd` — tạo mới `TestAIGoalEvaluators` phủ 69/69 case trong `cases.json` + các check bổ sung cho `AIGoalGetItemEvaluator.calculate_desirability_c`, `GridMan.item_candidate_less`, `GridMan.find_reachable_items`, và tương thích legacy.
9. `Client/tests/run_tests.gd` — chỉ thêm `TestAIGoalEvaluators.new(),` ngay sau `TestAIGridMan.new(),` trong `_system_suites()`.
10. `tasks/023_ai_goal_evaluators/RESULT.md` — file này.

## Dò tay / Kiểm tra logic cục bộ (sandbox không có Godot)
- Đã đối chiếu bằng script Python trên toàn bộ **69 case** trong `tasks/023_ai_goal_evaluators/cases.json`: `69/69` khớp (`fails=0`), gồm `rand_range_c` (40), `item_priority_cmp` (6), `remaining_bomb_slots` (3), `fight_evaluator` (4), `block_break_evaluator` (4), `move_aside_evaluator` (4), `push_block_evaluator` (3), `build_item_priority_list` (5).
- Chưa chạy được Godot headless trong sandbox -> nhờ Lead chạy `run_tests.gd` trên máy thật.

## Giả định, chỗ chưa chắc, mâu thuẫn
- `GridMan.find_reachable_items` (`0x0079AEEC` / `0x007980A2`):
  - Dùng chi phí bước đơn vị `next_cost = cur_cost + 1` do hàm con `sub_794CD1` (tính trọng số chi phí từng ô nếu có) không nằm trong `code.c`.
  - Tường mỏng 1 chiều `sub_793999` mặc định cho phép đi qua khi chưa cấu hình edge mask (khớp ghi chú `spec.md` §4).
  - Trong `TestAIGoalEvaluators`, truyền `cur_tick = 100` (>= `0 + 26`) để tránh nhánh đầu `is_cell_in_active_flame(start, cur_tick)` trả `true` khi `last_blast_tick == 0`.
- `AIGoalEvaluator._init(p_bias = 1.0, p_goal_id = AIGoal.GOAL_NONE)` giữ tương thích lời gọi 1 tham số `super._init(p_bias)`.
- Đã chỉnh lại các nhãn `# @orig_method` của dtor/eval bị hoán đổi trước đó ở cả 6 file evaluator theo đúng `spec.md` (`0x0078CC22`, `0x0078CD59`, `0x0078CC95`, `0x0078CE25`, `0x0078CEB4`, `0x0078D1D8`).
- `allowed_item_ids` trong `AIGoalGetItemEvaluator.calculate_desirability_c`: không truyền hoặc rỗng được hiểu là cho phép mọi item (theo `TASK.md`).
- Giữ nguyên legacy float shim (`character_bias`, `calculate_desirability(player) -> float`, `set_goal(player)`) với comment `# shortcut: legacy shim, remove after task 024` để không làm vỡ `AIGoalThink` cho tới Task 024.
- Không có mâu thuẫn giữa `spec.md`, `code.c`, và `cases.json`.
- Môi trường sandbox không phải repo Git nên không chạy được `git status`/`git diff`.

## Cần lead cung cấp
- Nếu cần độ chính xác trọng số phi đơn vị trong `GridMan.find_reachable_items`, cung cấp thân hàm `sub_794CD1` (và `sub_793999` nếu cần kiểm tường mỏng 1 chiều).
- Chạy Godot headless (`Client/tests/run_tests.gd`) để xác nhận `TestAIGoalEvaluators` và các suite liên quan trên máy thật.

## ASSETS
Không có asset trực tiếp trong task này.

| Đường dẫn trên Drive | Đích res:// | Hàm dùng | Trạng thái (đã thấy / chưa xác nhận / THIẾU) |
|---|---|---|---|
