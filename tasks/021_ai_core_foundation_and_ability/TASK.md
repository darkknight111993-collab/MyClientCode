# TASK 021: Port lõi nền AI & bảng khả năng (`IAIAbleObject`, `AIBattleAbility`, `AIGoal`, `AIGoalComposite`, `AIGoalWait`, `AIGoalProvocation`, `AIGoalMoveOneDir`, `AIGoalBomb`)

## Mục tiêu
Đồng bộ 1:1 tầng nền móng lõi AI với `AnalizeVNClient/ca_unpacked.exe` theo `spec.md`, `code.c`, `types.h`, và `cases.json` (55/55 case sinh từ Unicorn):
- Bổ sung hằng 6 vtable + hàm `calc_ticks_per_tile(speed)` + hook 44 slot cho `IAIAbleObject`.
- Port bảng 7 cấp (`0..6`) × 13 ability ID (`0..12`) + Event NPC ability `12` + `calc_many_bombs_threshold` cho `AIBattleAbility`.
- Sửa đảo ngược `STATUS_FAILED = 2` / `STATUS_COMPLETED = 3` và toàn bộ 15 `GOAL_*` ID (`1..14, 16`) trong `AIGoal`.
- Sửa `AIGoalComposite` (`continue_on_fail`, `remove_subgoal_by_type`, `process_subgoals` đúng `sub_789CE3`).
- Sửa `@orig_method`, lớp cha (`AIGoalMoveOneDir extends AIGoalComposite`, `AIGoalBomb extends AIGoal`), và thêm `activate_at` / `process_c` cho 4 leaf/atomic goals.

## Class sẵn có (BẮT BUỘC tái sử dụng, KHÔNG tạo class mới trùng)
- `IAIAbleObject` (`Client/sim/ai/i_ai_able_object.gd`)
- `AIBattleAbility` (`Client/sim/ai/ai_battle_ability.gd`)
- `AIGoal` (`Client/sim/ai/ai_goal.gd`)
- `AIGoalComposite` (`Client/sim/ai/ai_goal_composite.gd`)
- `AIGoalWait` (`Client/sim/ai/ai_goal_wait.gd`)
- `AIGoalProvocation` (`Client/sim/ai/ai_goal_provocation.gd`)
- `AIGoalMoveOneDir` (`Client/sim/ai/ai_goal_move_one_dir.gd`)
- `AIGoalBomb` (`Client/sim/bomb/ai_goal_bomb.gd` — **KHÔNG** tạo bản sao trong `Client/sim/ai/`!)
- `AIPlayer`, `TileGrid`

## Phạm vi file ĐƯỢC phép tạo/sửa (CHỈ 11 file, CẤM sửa file khác)
1. `Client/sim/ai/i_ai_able_object.gd`
2. `Client/sim/ai/ai_battle_ability.gd`
3. `Client/sim/ai/ai_goal.gd`
4. `Client/sim/ai/ai_goal_composite.gd`
5. `Client/sim/ai/ai_goal_wait.gd`
6. `Client/sim/ai/ai_goal_provocation.gd`
7. `Client/sim/ai/ai_goal_move_one_dir.gd`
8. `Client/sim/bomb/ai_goal_bomb.gd`
9. `Client/tests/ai/test_ai_core_foundation.gd` (tạo mới)
10. `Client/tests/run_tests.gd` (CHỈ thêm `TestAICoreFoundation.new()` vào `_system_suites()`)
11. `tasks/021_ai_core_foundation_and_ability/RESULT.md` (tạo mới)

## Chữ ký hàm GDScript bắt buộc & tương thích ngược

> **QUAN TRỌNG:** `TestAIGoalsAndBattle`, `TestBombCoreAndSkills`, và `MatchController` hiện vẫn dùng các hàm cũ cho tới các task `022..024`. Phải giữ các shim tương thích ngược được ghi rõ bên dưới (gắn comment `# shortcut: legacy shim, remove after tasks 022..024`).

### 1. `Client/sim/ai/i_ai_able_object.gd` (`IAIAbleObject`)
- Giữ nguyên 3 hằng `game_unknown_11`, 5 hằng `ACTION_*`, `decode_ai_action_bits`, `get_ai_tile`, `is_ai_targetable`.
- Thêm 6 hằng địa chỉ vtable:
  - `VTABLE_PURE_ADDR: int = 0x00C33AEC`
  - `VTABLE_BOMBER_ADDR: int = 0x00C34834`
  - `VTABLE_AI_BATTLE_BOMBER_ADDR: int = 0x00C60254`
  - `VTABLE_TUTORIAL_BOMBER_ADDR: int = 0x00C613AC`
  - `VTABLE_AI_NPC_BASIC_MON_ADDR: int = 0x00C5B0B4`
  - `VTABLE_ZZOLMAN_AI_MONSTER_ADDR: int = 0x00C65EA4`
- Thêm 2 hằng `.rdata`:
  - `TICK_DURATION_MS: float = 33.33333206176758` (`dbl_C33EF8`)
  - `TILE_WIDTH_PX: float = 40.0` (`dbl_C25DE0`)
- Thêm `static func calc_ticks_per_tile(speed: int) -> int` (`@orig_method: 0x00594E2C` / `0x007578CE`):
  - Nếu `speed <= 0`: trả `0`.
  - Mô phỏng đúng float32 truncation ở `sub_594E2C`: dùng `PackedFloat32Array([float(speed) / TICK_DURATION_MS])[0]` làm `v2`, rồi `return int(TILE_WIDTH_PX / v2)`.
- Thêm các virtual method stub tương ứng vtable `vt+4..+172` (trả giá trị mặc định an toàn: `void` / `0` / `-1` / `false` / `Vector2i.ZERO` / `Rect2i()`, riêng `can_pick_item` trả `true`).

### 2. `Client/sim/ai/ai_battle_ability.gd` (`AIBattleAbility`)
- Sửa `@orig_method`: `_init` = `0x0078831C`, `dispose` = `0x00788261`, `configure_for_level` = `0x007883DA`, `add_event_npc_provocation` = `0x00788816`, `has_ability` = `0x00788215`, `get_ability` = `0x00788366`, `set_ability` = `0x0078839F`.
- Thuộc tính C++:
  - `var ai_level: int = 2` (`0..6`)
  - `var abilities: Dictionary = {}` (key `int` `0..12`, value `Vector3i(p0, p1, p2)`)
- Phương thức C++:
  - `func configure_for_level(p_level: int) -> void`: xóa `abilities`, đặt `ai_level = p_level`, nạp đúng bảng `0..6` trong `spec.md` §2 (`sub_7883DA`). Sau đó gọi helper cập nhật legacy shim (clamp `difficulty_level = clampi(p_level, 1, 5)`).
  - `func clear_abilities() -> void`
  - `func set_ability(id: int, p0: int, p1: int, p2: int) -> void`
  - `func has_ability(id: int) -> bool`
  - `func get_ability(id: int) -> Vector3i` (không có -> `Vector3i(-1, -1, -1)`)
  - `func add_event_npc_provocation() -> void` (`set_ability(12, 1, -1, 800)`)
  - `static func calc_many_bombs_threshold(p0: int, p1: int, p2: int, elapsed_ticks: int) -> int` (`@orig_method: 0x00789105`):
    - Tính `num = (30 * elapsed_ticks) & 0xFFFFFFFF`, `den = (1000 * p2) & 0xFFFFFFFF`.
    - Nếu `num >= den`: `ratio_f32 = 1.0`, else `ratio_f32 = PackedFloat32Array([float(num) / float(den)])[0]`.
    - Trả `int(float(p0) - float(p0 - p1) * float(ratio_f32))` (trunc toward zero).
  - `func is_many_bombs(elapsed_ticks: int, bomb_count: int) -> bool`: nếu `!has_ability(5)` trả `false`, else lấy `t = get_ability(5)` và trả `bomb_count >= calc_many_bombs_threshold(t.x, t.y, t.z, elapsed_ticks)`.
- Giữ legacy shim (`difficulty_level`, `think_interval_ticks`, `fight_bias`, `item_bias`, `block_break_bias`, `push_block_bias`, `move_aside_bias`, `bomb_aggression`, `stupid_chance_pct`, `reaction_delay_ticks`, `bomb_cooldown_ticks`, `can_use_needle`) để `TestAIGoalsAndBattle` & `MatchController` không vỡ. (Lưu ý `lv1_ab.bomb_cooldown_ticks > lv5_ab.bomb_cooldown_ticks`, `lv1_ab.think_interval_ticks > lv5_ab.think_interval_ticks`, `not lv1_ab.can_use_needle`, `lv5_ab.can_use_needle`.)

### 3. `Client/sim/ai/ai_goal.gd` (`AIGoal`)
- Sửa hằng trạng thái (`sub_7889D2`, `sub_7889DC`, `sub_789CE3`):
  - `const STATUS_INACTIVE: int = 0`
  - `const STATUS_ACTIVE: int = 1`
  - `const STATUS_FAILED: int = 2`
  - `const STATUS_COMPLETED: int = 3`
- Sửa đúng 15 `GOAL_*` ID (bỏ qua 15):
  - `GOAL_NONE=0, GOAL_THINK=1, GOAL_FIGHT=2, GOAL_GET_ITEM=3, GOAL_BLOCK_BREAK=4, GOAL_ESCAPE=5, GOAL_SAVE=6, GOAL_MOVE_ASIDE=7, GOAL_PUSH_BLOCK=8, GOAL_STUPID=9, GOAL_AVOID_STALKER=10, GOAL_MOVE_ONE_DIR=11, GOAL_MOVE=12, GOAL_WAIT=13, GOAL_BOMB=14, GOAL_PROVOCATION=16`.
- Sửa `@orig_method`: `_init` = `0x007888EE`, `dispose` = `0x00788914`, `activate` = `0x0078891B`, `get_goal_type` = `0x007889AE`, `is_failed` = `0x007889D2`, `is_completed` = `0x007889DC`, `activate_if_inactive` = `0x00788A3C`.
- Thêm hook C++: `func handle_message(_event_id: int, _param: Variant = null) -> bool`, `func reset() -> void`, `func process_c(_action_state: Dictionary, _cur_tick: int = 0) -> int`.

### 4. `Client/sim/ai/ai_goal_composite.gd` (`AIGoalComposite`)
- Sửa `@orig_method`: `_init` = `0x00789C68`, `dispose` = `0x00789E9E`, `remove_all_subgoals` = `0x00789CAC`, `process_subgoals` = `0x00789CE3`, `remove_subgoal_by_type` = `0x00789EDE`.
- Thêm `var continue_on_fail: bool = false` (`this[12]`).
- `process_subgoals() -> int` và `process_subgoals_c(action_state: Dictionary, cur_tick: int = 0) -> int`: thực thi đúng `sub_789CE3` trong `spec.md` §4 (nhất là nhánh `front.is_failed()` khi `not continue_on_fail` -> `remove_all_subgoals(); return STATUS_FAILED`).
- Thêm `func remove_subgoal_by_type(p_type: int) -> bool`.

### 5. `Client/sim/ai/ai_goal_wait.gd` (`AIGoalWait extends AIGoal`)
- `@orig_method`: `_init=0x007916D4`, `dispose=0x0079170D`, `activate_at=0x00791750`, `process_c=0x0079176A`.
- Thêm `var duration_ticks: int = 12`, `var start_tick: int = 0`.
- `func activate_at(cur_tick: int) -> void`: `start_tick = cur_tick; status = STATUS_ACTIVE`.
- `func process_c(_action_state: Dictionary, cur_tick: int = 0) -> int`: nếu `status == STATUS_INACTIVE`: `activate_at(cur_tick)`. Nếu `cur_tick > start_tick + duration_ticks`: `status = STATUS_COMPLETED`. Trả `status`.
- Giữ legacy `func process() -> int` cho `TestAIGoalsAndBattle`.

### 6. `Client/sim/ai/ai_goal_provocation.gd` (`AIGoalProvocation extends AIGoal`)
- `@orig_method`: `_init=0x0078EB5D`, `dispose=0x0078EB96`, `activate_at=0x0078EBD9`, `process_c=0x0078EBF3`.
- Thêm `var duration_ticks: int = 26`, `var start_tick: int = 0`.
- `func activate_at(cur_tick: int) -> void`: `start_tick = cur_tick; status = STATUS_ACTIVE`.
- `func process_c(action_state: Dictionary, cur_tick: int = 0) -> int`: nếu `status == STATUS_INACTIVE`: `activate_at(cur_tick)`. Nếu `cur_tick > start_tick + duration_ticks`: `status = STATUS_COMPLETED` (không sửa `action_state["mask"]`). Ngược lại: `action_state["mask"] = 0x1000`. Trả `status`.
- Giữ legacy `func process() -> int` cho `TestAIGoalsAndBattle`.

### 7. `Client/sim/ai/ai_goal_move_one_dir.gd` (`AIGoalMoveOneDir extends AIGoalComposite`)
- **Đổi `extends AIGoal` thành `extends AIGoalComposite`.**
- `@orig_method`: `_init=0x0078EA44`, `dispose=0x0078EA7D`, `process_c=0x0078EAA9`.
- `func process_c(action_state: Dictionary, _cur_tick: int = 0) -> int`: `activate_if_inactive()`. `action_state["mask"] = int(action_state.get("mask", 0)) | ((move_dir + 1) | 0x2000)`. Trả `status`.
- Giữ legacy `func process() -> int` cho `TestAIGoalsAndBattle`.

### 8. `Client/sim/bomb/ai_goal_bomb.gd` (`AIGoalBomb extends AIGoal`)
- **Đổi `extends RefCounted` thành `extends AIGoal`.**
- Bỏ khai báo trùng `STATUS_INACTIVE/ACTIVE/COMPLETED` (dùng từ `AIGoal`); giữ `const GOAL_TYPE_BOMB: int = GOAL_BOMB` và `const ACTION_PLACE_BOMB: int = IAIAbleObject.ACTION_FLAG_BOMB`.
- Trong `_init(p_agent: RefCounted = null)`: gọi `super._init(p_agent if p_agent is AIPlayer else null, GOAL_BOMB)` và giữ nguyên `owner_agent: RefCounted`, `set_can_place_callback`, `activate`, `can_place_bomb`, `process(p_action_flags, p_map) -> Dictionary` tương thích 100% `TestBombCoreAndSkills`.

### 9. `Client/tests/ai/test_ai_core_foundation.gd` (`TestAICoreFoundation`)
- Phủ toàn bộ 55 case Unicorn trong `tasks/021_ai_core_foundation_and_ability/cases.json`:
  - `goal_is_failed` (4), `goal_is_completed` (4), `get_ticks_per_tile` (8), `goal_wait_process` (4), `goal_provocation_process` (3), `goal_move_one_dir_process` (8), `is_many_bombs` (24).
- Kiểm tra thêm:
  - `AIBattleAbility` bảng cấp `0..6` (đặc biệt lv 0, 1, 2, 3, 4, 5, 6) + `add_event_npc_provocation()` (`id=12 -> (1, -1, 800)`).
  - `AIGoalMoveOneDir` là `is AIGoalComposite`, `AIGoalBomb` là `is AIGoal`.
  - `AIGoalComposite.process_subgoals()` với `continue_on_fail = false` (trả `STATUS_FAILED` & xóa hết subgoal) và `true` (bỏ qua subgoal fail & chạy tiếp).
  - `AIGoalComposite.remove_subgoal_by_type()`.
- Đăng ký `TestAICoreFoundation.new()` vào `_system_suites()` trong `Client/tests/run_tests.gd`.

## Điều kiện xong
- Khớp 100% `cases.json` (55/55 case Unicorn) + các check mở rộng.
- Không phá tương thích `TestAIGoalsAndBattle`, `TestBombCoreAndSkills`, `MatchController`.
- Ghi `# @orig_method: 0x...` phía trên mỗi hàm C++ tương ứng.
- Chỉ sửa đúng 11 file liệt kê ở trên. Không ghi "test đã qua" trong `RESULT.md`.
- Không có asset mới trong task này -> ghi bảng `ASSETS` trống ("Không có asset trực tiếp trong gói lõi nền").
