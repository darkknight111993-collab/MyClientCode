# Spec: Base `CAIGoalEvaluator`, 5 Evaluator & `CGridMan::FindReachableItems`

> Nguồn đối chiếu: `AnalizeVNClient/ca_unpacked.exe` & `ca_unpacked.exe.i64` (IDA MCP + disassembly), `ai_core_matrix.md`, Unicorn `traces/023_ai_goal_evaluators_expected.json` (69/69 case pass).

## 1. `CAIGoalEvaluator` & Helper (`sub_78CBD1`, `sub_78CC22`, `sub_78D448`, `sub_78BB75`, `sub_78883B`)
- **`[XÁC NHẬN — IDA]`** Vtable 3 slot: `+0` dtor (`sub_78CC22`), `+4` `Init(grid, owner, ability, think)`, `+8` `CalculateDesirability() -> int`.
- **`[XÁC NHẬN — IDA]`** Lưu `goal_id` (`this[12]`) và `cached_path` (`this[6..11]`, copy qua `sub_78D448`).
- **`[XÁC NHẬN — Unicorn]`** `rand_range_c(min_val, max_val, raw_rand)` (`sub_78BB75` @ `0x0078BB75`):
  - Nếu `min_val < max_val`: trả `min_val + (raw_rand % (max_val - min_val))` (x86 `idiv`, với `raw_rand >= 0`).
  - Ngược lại (`min_val >= max_val`): trả `min_val`.
- **`[XÁC NHẬN — Unicorn]`** `remaining_bomb_slots(bomb_limit, active_bombs)` (`sub_78883B` @ `0x0078883B`):
  - Trả `bomb_limit - active_bombs` (`(3,1)->2`, `(3,3)->0`, `(5,0)->5`).

## 2. 5 Evaluator chính (điểm `int` qua `rand_range_c(min, max)`)

| Evaluator | Goal ID | `FindPath` type | Địa chỉ ctor / dtor / eval | Luật xác nhận **`[XÁC NHẬN — Unicorn]`** |
| :--- | :---: | :---: | :--- | :--- |
| `CAIGoalFightEvaluator` | **`2`** | `1` | `sub_78CD2B` / `sub_78CD59` / **`sub_78CD7D`** | `active_bombs == bomb_limit` → `0`; `!find_path(1)` → `0`; có ability `0` → `[25, 45)`; không → `[35, 55)`. |
| `CAIGoalBlockBreakEvaluator` | **`4`** | `4` | `sub_78CC67` / `sub_78CC95` / **`sub_78CCB9`** | `active_bombs == bomb_limit` → `0`; `!find_path(4)` → `0`; `path.size() <= 5` → `[20, 40)`; `> 5` → `[10, 30)`. |
| `CAIGoalGetItemEvaluator` | **`3`** | `FindReachableItems` | `sub_78D45B` / `sub_78D1D8` / **`sub_78D754`** | Xem mục 3 bên dưới. |
| `CAIGoalMoveAsideEvaluator` | **`7`** | `6` | `sub_78CDF7` / `sub_78CE25` / **`sub_78CE49`** | `!find_path(6)` → `0`; có ability `1` → `[5, 30)`; không → `[5, 15)`. |
| `CAIGoalPushBlockEvaluator` | **`8`** | `7` | `sub_78CE86` / `sub_78CEB4` / **`sub_78CED8`** | `!find_path(7)` → `0`; có → `[1, 10)`. |

## 3. `CAIGoalGetItemEvaluator` (`sub_78D45B`, `sub_78BBB2`, `sub_78D51A`, `sub_78D754`)
- **`[XÁC NHẬN — IDA]`** Blacklist mặc định (`this[13..15]`): `{ 7, 8, 11 }`.
- **`[XÁC NHẬN — Unicorn]`** `item_priority_cmp(a_id, a_w, b_id, b_w)` (`sub_78BBB2` @ `0x0078BBB2`):
  - Nếu `a_w == b_w`: trả `a_id > b_id`.
  - Ngược lại: trả `a_w > b_w`.
- **`[XÁC NHẬN — Unicorn]`** `build_item_priority_list(cur_speed, max_speed, cur_power, max_power, bomb_limit, max_bombs)` (`sub_78D51A` @ `0x0078D51A`):
  - `spd_def = max_speed - cur_speed`
  - `pwr_def = max_power - cur_power`
  - `bmb_def = max_bombs - bomb_limit`
  - 7 ứng viên `(item_id, weight)`: `(112, spd_def + 1)`, `(2, spd_def)`, `(5, pwr_def + 1)`, `(1, pwr_def)`, `(0, bmb_def)`, `(117, 10)`, `(123, 10)`.
  - Sắp xếp giảm dần theo `item_priority_cmp` (`weight` desc, tie-break `item_id` desc).
  - **LUÔN** chèn `10` ở đầu danh sách, sau đó chỉ thêm các `item_id` có `weight > 0`.
  - Kết quả Unicorn:
    - `all_zero (10,10,10,10,5,5)` → `[10, 123, 117, 112, 5]`
    - `high_speed (2,10,10,10,5,5)` → `[10, 123, 117, 112, 2, 5]`
    - `high_power (10,10,2,10,5,5)` → `[10, 123, 117, 5, 1, 112]`
    - `high_bomb (6,8,6,8,1,9)` → `[10, 123, 117, 0, 112, 5, 2, 1]`
    - `equal_5 (5,10,5,10,5,10)` → `[10, 123, 117, 112, 5, 2, 1, 0]`
- **`[XÁC NHẬN — IDA]`** `CalculateDesirability` (`sub_78D754`):
  1. Xóa `cached_path`. Nếu `owner.is_item_pickup_disabled()` → trả `0`.
  2. Gọi `grid.find_reachable_items(...)`. Nếu rỗng → trả `0`.
  3. Gọi `prio = build_item_priority_list(...)`.
  4. Nếu `!ability.has_ability(2)` và `!prio.is_empty()`: duyệt `id` trong `prio`; nếu `owner.can_pick_item(id)` và tìm thấy ô item khớp đầu tiên trong `items` → lưu đường đi vào `cached_path`, trả **`rand_range_c(30, 50)`**.
  5. Fallback (hoặc khi có ability `2` tắt ưu tiên theo stat): duyệt `items`; chọn phần tử đầu tiên mà `owner.can_pick_item(item.item_id)` và `item.item_id` không nằm trong `BLACKLIST_ITEM_IDS` (`{7, 8, 11}`) → lưu đường đi vào `cached_path`, trả **`rand_range_c(20, 40)`**.
  6. Không khớp → trả `0`.

## 4. `CGridMan::FindReachableItems` (`sub_79AEEC`, `sub_7980A2`, `sub_793DF6`)
- **`[XÁC NHẬN — IDA]`** Điều kiện đầu: ô bắt đầu `start` phải trong biên và `!is_cell_in_active_flame(start, cur_tick)`.
- **`[XÁC NHẬN — IDA]`** Mở rộng BFS tối đa `100` (`0x64`) nút (`sub_7980A2`):
  - Bỏ qua ô `is_cell_blocked(nx, ny, true, !pickup_disabled)`.
  - Tính `leave_tick = cur_tick + int(steps * ticks_per_tile / 30)` và kiểm `is_cell_safe_in_window(next, cur_tick, leave_tick).safe`.
  - Thu thập mọi ô `next` có `item_id != -1 && danger_tick == 0`.
  - *(Ghi chú: tường mỏng 1 chiều `sub_793999` mặc định cho phép đi qua nếu không cấu hình edge mask.)*
- **`[XÁC NHẬN — IDA]`** Sắp xếp ứng viên (`sub_793DF6`): `cost` tăng dần, hòa thì `steps` tăng dần.
- **`[XÁC NHẬN — IDA]`** Lọc cuối: bỏ các ô có `is_enclosed_or_cornered(cell, avoid_list) == true`. Trả mảng các Dictionary `{"cell": Vector2i, "item_id": int, "path": Array[Vector2i], "steps": int, "cost": int}`.
