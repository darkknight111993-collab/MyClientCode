# TASK 023: Port `CAIGoalEvaluator`, 5 Evaluator & `CGridMan::FindReachableItems`

## Mục tiêu
Port chính xác 1:1 tầng đánh giá mục tiêu (`CAIGoalEvaluator`, 5 evaluator con trả điểm `int` qua `rand_range_c`) và `CGridMan::FindReachableItems` (`sub_79AEEC`) theo `spec.md`, `code.c`, `types.h`, và `cases.json` (69/69 case sinh từ Unicorn).

## Class sẵn có (BẮT BUỘC tái sử dụng, KHÔNG tạo class mới trùng)
- `GridMan` (`Client/sim/system/grid_man.gd`)
- `AIGoal` (`Client/sim/ai/ai_goal.gd`)
- `AIBattleAbility` (`Client/sim/ai/ai_battle_ability.gd`)
- `AIGoalEvaluator` (`Client/sim/ai/ai_goal_evaluator.gd`)
- `AIGoalFightEvaluator` (`Client/sim/ai/ai_goal_fight_evaluator.gd`)
- `AIGoalBlockBreakEvaluator` (`Client/sim/ai/ai_goal_block_break_evaluator.gd`)
- `AIGoalGetItemEvaluator` (`Client/sim/ai/ai_goal_get_item_evaluator.gd`)
- `AIGoalMoveAsideEvaluator` (`Client/sim/ai/ai_goal_move_aside_evaluator.gd`)
- `AIGoalPushBlockEvaluator` (`Client/sim/ai/ai_goal_push_block_evaluator.gd`)

## Phạm vi file ĐƯỢC phép tạo/sửa (CHỈ 10 file, CẤM sửa file khác)
1. `Client/sim/system/grid_man.gd` (CHỈ thêm `find_reachable_items` + helper `0x00793DF6` / `0x007980A2` / `0x0079AEEC`; KHÔNG sửa các hàm Task `022`)
2. `Client/sim/ai/ai_goal_evaluator.gd`
3. `Client/sim/ai/ai_goal_fight_evaluator.gd`
4. `Client/sim/ai/ai_goal_block_break_evaluator.gd`
5. `Client/sim/ai/ai_goal_get_item_evaluator.gd`
6. `Client/sim/ai/ai_goal_move_aside_evaluator.gd`
7. `Client/sim/ai/ai_goal_push_block_evaluator.gd`
8. `Client/tests/ai/test_ai_goal_evaluators.gd` (tạo mới)
9. `Client/tests/run_tests.gd` (CHỈ thêm `TestAIGoalEvaluators.new()` vào `_system_suites()`)
10. `tasks/023_ai_goal_evaluators/RESULT.md` (tạo mới)

## Chữ ký hàm GDScript bắt buộc & tương thích ngược

> **QUAN TRỌNG:** Giữ nguyên các hàm legacy (`character_bias`, `calculate_desirability(player) -> float`, `set_goal(player)`) với comment `# shortcut: legacy shim, remove after task 024` để `AIGoalThink` hiện tại không vỡ cho tới Task `024`.

### 1. `Client/sim/system/grid_man.gd` (`GridMan`)
- `# @orig_method: 0x00793DF6 CGridMan::ItemCandidateLess`: helper so sánh `cost` tăng dần, hòa thì `steps` tăng dần.
- `# @orig_method: 0x0079AEEC CGridMan::FindReachableItems` (dùng `# @orig_method: 0x007980A2`):
  ```gdscript
  func find_reachable_items(
      start: Vector2i,
      cur_tick: int,
      ticks_per_tile: int,
      avoid_cells: Array[Vector2i] = [],
      pickup_disabled: bool = false
  ) -> Array[Dictionary]
  ```
  - Giới hạn BFS `MAX_ITEM_BFS_NODES = 100` (`0x64`).
  - Mỗi phần tử trả về: `{"cell": Vector2i, "item_id": int, "path": Array[Vector2i], "steps": int, "cost": int}`.
  - Bỏ qua `is_enclosed_or_cornered(cell, avoid_cells)`.

### 2. `Client/sim/ai/ai_goal_evaluator.gd` (`AIGoalEvaluator`)
- Sửa `# @orig_method`: `_init = 0x0078CBD1`, `dispose = 0x0078CC22`, `copy_cached_path = 0x0078D448`, `rand_range_c = 0x0078BB75`, `remaining_bomb_slots = 0x0078883B`.
- Thuộc tính C++:
  - `var goal_id: int = AIGoal.GOAL_NONE`
  - `var grid_man: GridMan = null`
  - `var ability: AIBattleAbility = null`
  - `var cached_path: Array[Vector2i] = []`
- Phương thức C++:
  - `func init_c(p_grid: GridMan, p_ability: AIBattleAbility, p_goal_id: int = goal_id) -> void`
  - `func dispose() -> void`
  - `func get_goal_id() -> int`
  - `func get_cached_path() -> Array[Vector2i]`
  - `func clear_cached_path() -> void`
  - `func copy_cached_path() -> Array[Vector2i]`
  - `static func rand_range_c(min_val: int, max_val: int, raw_rand: int) -> int` (nếu `min_val < max_val` trả `min_val + (raw_rand % (max_val - min_val))`, else `min_val`)
  - `static func remaining_bomb_slots(bomb_limit: int, active_bombs: int) -> int` (trả `bomb_limit - active_bombs`)
  - `func calculate_desirability_c(_ctx: Dictionary) -> int` (default `0`)

### 3. 4 Evaluator tìm đường (`calculate_desirability_c(ctx: Dictionary) -> int`)
Đầu vào `ctx` (dùng key rõ ràng, giá trị mặc định an toàn):
- `"bomb_limit": int`, `"active_bombs": int`, `"has_path": bool`, `"path": Array[Vector2i]`, `"path_size": int` (fallback `path.size()`), `"raw_rand": int` (fallback `0`), `"ability": AIBattleAbility` (fallback `self.ability`).
- Nếu `has_path` (hoặc `not path.is_empty()`), gán `cached_path = path.duplicate()`; ngược lại xóa `cached_path`.
1. **`AIGoalFightEvaluator`** (`GOAL_FIGHT = 2`, `@orig_method: 0x0078CD7D`):
   - `active_bombs == bomb_limit` → `0`
   - `!has_path` → `0`
   - `ability != null and ability.has_ability(0)` → `rand_range_c(25, 45, raw_rand)`
   - else → `rand_range_c(35, 55, raw_rand)`
2. **`AIGoalBlockBreakEvaluator`** (`GOAL_BLOCK_BREAK = 4`, `@orig_method: 0x0078CCB9`):
   - `active_bombs == bomb_limit` → `0`
   - `!has_path` → `0`
   - `path_size <= 5` → `rand_range_c(20, 40, raw_rand)`
   - else → `rand_range_c(10, 30, raw_rand)`
3. **`AIGoalMoveAsideEvaluator`** (`GOAL_MOVE_ASIDE = 7`, `@orig_method: 0x0078CE49`):
   - `!has_path` → `0`
   - `ability != null and ability.has_ability(1)` → `rand_range_c(5, 30, raw_rand)`
   - else → `rand_range_c(5, 15, raw_rand)`
4. **`AIGoalPushBlockEvaluator`** (`GOAL_PUSH_BLOCK = 8`, `@orig_method: 0x0078CED8`):
   - `!has_path` → `0`
   - else → `rand_range_c(1, 10, raw_rand)`

### 4. `Client/sim/ai/ai_goal_get_item_evaluator.gd` (`AIGoalGetItemEvaluator`, `GOAL_GET_ITEM = 3`)
- `const BLACKLIST_ITEM_IDS: Array[int] = [7, 8, 11]`
- `# @orig_method: 0x0078BBB2`: `static func item_priority_cmp(a_id: int, a_w: int, b_id: int, b_w: int) -> bool`
- `# @orig_method: 0x0078D51A`: `static func build_item_priority_list(cur_speed: int, max_speed: int, cur_power: int, max_power: int, bomb_limit: int, max_bombs: int) -> Array[int]`
- `# @orig_method: 0x0078D754`: `func calculate_desirability_c(ctx: Dictionary) -> int`:
  - Key trong `ctx`: `"pickup_disabled": bool`, `"items": Array` (mỗi phần tử `{"item_id": int, "path": Array[Vector2i]}`), `"ability": AIBattleAbility`, `"raw_rand": int`, `"cur_speed": int`, `"max_speed": int`, `"cur_power": int`, `"max_power": int`, `"bomb_limit": int`, `"max_bombs": int`, `"allowed_item_ids": Array` (optional; rỗng/không truyền = mọi item đều pick được).
  - Khớp đúng thứ tự `spec.md` §3: disabled -> `0`; empty items -> `0`; `!ab(2)` & priority match -> `rand_range_c(30, 50, raw_rand)`; fallback (bỏ blacklist `{7, 8, 11}`) -> `rand_range_c(20, 40, raw_rand)`; không khớp -> `0`.

### 5. `Client/tests/ai/test_ai_goal_evaluators.gd` (`TestAIGoalEvaluators`)
- Phủ đủ **69/69 case Unicorn** trong `tasks/023_ai_goal_evaluators/cases.json`:
  - `rand_range_c` (40), `item_priority_cmp` (6), `remaining_bomb_slots` (3), `fight_evaluator` (4), `block_break_evaluator` (4), `move_aside_evaluator` (4), `push_block_evaluator` (3), `build_item_priority_list` (5).
- Kiểm tra bổ sung:
  - `AIGoalGetItemEvaluator.calculate_desirability_c`: ưu tiên stat (`[30,50)`), tắt ưu tiên khi có ability `2` (fallback `[20,40)`), bỏ qua blacklist `{7, 8, 11}`, trả `0` khi `pickup_disabled`.
  - `GridMan.find_reachable_items`: trả item an toàn sắp theo `(cost, steps)` tăng dần, bỏ qua item trong góc kẹt (`is_enclosed_or_cornered`), bỏ qua item trên ô `danger_tick != 0`.
- Đăng ký `TestAIGoalEvaluators.new()` vào `_system_suites()` trong `Client/tests/run_tests.gd`.

## Điều kiện xong
- Khớp 100% 69/69 case Unicorn trong `cases.json` + các check bổ sung.
- Không phá tương thích legacy float evaluators cho tới Task `024`.
- Ghi `# @orig_method: 0x...` phía trên mỗi hàm C++.
- Chỉ sửa đúng 10 file liệt kê ở trên. Không ghi "test đã qua" trong `RESULT.md`.
- Không có asset trong task này -> ghi bảng `ASSETS` trống.
