# REVIEW Round 1 — TASK 022 (`ai_grid_man`)

> **Kết quả Godot 4.7.2 headless (`verify_022.gd`):**
> - `TestAICoreFoundation`: **0 fail**
> - `TestBombCoreAndSkills`: **0 fail**
> - `TestSystemManagers`: **0 fail** (tương thích ngược `GridMan` đạt 100%)
> - `TestAIGridMan`: **3 fail** (cả 54/54 case Unicorn đều PASS; cả 3 fail đều do **input `cur_tick` trong test** nằm ngoài cửa sổ tick C++, **KHÔNG phải lỗi ở `grid_man.gd`**!)

**QUAN TRỌNG:** **KHÔNG sửa `Client/sim/system/grid_man.gd`** (đã khớp 1:1 C++). CHỈ sửa 2 file:
1. `Client/tests/ai/test_ai_grid_man.gd`
2. `tasks/022_ai_grid_man/RESULT.md`

---

## Lỗi 1 & 2: Test #8 `get_hitbox_danger_ticks` (`Client/tests/ai/test_ai_grid_man.gd`)
- **Input hiện tại:** `danger_tick = 100`, `cur_tick = 100`
  - `Rect2i(138, 80, 32, 15)` (overlap `330 >= 320`)
  - `Rect2i(142, 80, 32, 15)` (overlap `270 < 320`)
- **Expected cũ:** `in_danger = true, danger_area = 330, remain_ticks = 70` và `in_danger = false, danger_area = 270`.
- **Actual:** cả 2 đều ra `in_danger = false, danger_area = 0, remain_ticks = 0`.
- **Nguyên nhân (đoạn C liên quan — `sub_793E62` & `sub_793DC7`):**
  ```c
  // sub_793E62: danger_tick (v4) la tick DAT BOM, KHONG phai tick no!
  if ( v4 && a3 > v4 + 40 ) { *a4 = a3 - v4 - 40; return 0; }
  // sub_793DC7:
  return v3 - a2 + 70;
  ```
  Với `v4 = 100` và `a3 = 100`, điều kiện `100 > 140` sai nên C++ trả `safe = 1` → không cộng `danger_area`.
- **Cách sửa trong `Client/tests/ai/test_ai_grid_man.gd`:** đổi `cur_tick` sang **`150`** (`150 > 100 + 40`), giữ `danger_tick = 100`:
  - `Rect2i(138, 80, 32, 15)` → `in_danger == true`, `danger_area == 330`, `remain_ticks == 20` (`100 - 150 + 70`).
  - `Rect2i(142, 80, 32, 15)` → `in_danger == false`, `danger_area == 270`.

## Lỗi 3: Test #11 `can_safely_place_bomb_at` (`Client/tests/ai/test_ai_grid_man.gd`)
- **Input hiện tại:** `cur_tick = 10`, `last_blast_tick = 0` (mặc định).
- **Expected:** `safe_gm.can_safely_place_bomb_at(Vector2i(4, 4), 10, 2) == true`.
- **Actual:** `false`.
- **Nguyên nhân (đoạn C liên quan — `sub_79820A`):**
  ```c
  result = (int *)(sub_793911(v9) + 26); // last_blast_tick + 26
  if ( a3 >= (unsigned int)result )      // 10 >= 0 + 26 -> FALSE!
  ```
  Trong game thật AI chỉ bắt đầu chạy sau `0x4C = 76` tick (`CAIBattleComponent::sub_784954`), nên `cur_tick = 10` chặn toàn bộ BFS mở rộng ô lân cận.
- **Cách sửa trong `Client/tests/ai/test_ai_grid_man.gd`:** đổi `cur_tick` sang **`100`** cho cả 2 lời gọi `can_safely_place_bomb_at` ở mục #11 (ô thoáng `(4, 4)` → `true`, góc kẹt `(1, 1)` → `false`).

## Yêu cầu hoàn tất
- Cập nhật `Client/tests/ai/test_ai_grid_man.gd` đúng 2 chỗ trên.
- Ghi thêm ghi chú Review Round 1 vào `tasks/022_ai_grid_man/RESULT.md` (không ghi "test đã qua").
- Không sửa bất kỳ file nào khác (đặc biệt không đụng `grid_man.gd`).
