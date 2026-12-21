# TASK 022: Port đầy đủ `CGridMan` (`Client/sim/system/grid_man.gd`)

## Mục tiêu
Nâng cấp `GridMan` (`Client/sim/system/grid_man.gd`, hiện chỉ là stub 39 dòng) thành bản port 1:1 của `CGridMan` (`AnalizeVNClient/ca_unpacked.exe`) theo `spec.md`, `code.c`, `types.h`, và `cases.json` (54/54 case sinh từ Unicorn).

## Class sẵn có (BẮT BUỘC tái sử dụng, KHÔNG tạo class mới trùng)
- `GridMan` (`Client/sim/system/grid_man.gd`)
- `TileGrid` (`Client/sim/tile_grid.gd`)
- `MapEnums` (dùng nếu đọc từ `TileGrid` trong `load_from_tile_grid`)

## Phạm vi file ĐƯỢC phép tạo/sửa (CHỈ 4 file, CẤM sửa file khác)
1. `Client/sim/system/grid_man.gd`
2. `Client/tests/ai/test_ai_grid_man.gd` (tạo mới)
3. `Client/tests/run_tests.gd` (CHỈ thêm `TestAIGridMan.new()` vào `_system_suites()`)
4. `tasks/022_ai_grid_man/RESULT.md` (tạo mới)

## Chữ ký hàm GDScript bắt buộc

### 1. Giữ tương thích ngược 100% API cũ của `GridMan`
- `var cols: int = 15`, `var rows: int = 13`, `var tile_size_px: int = 40`, `var occupancy: Dictionary = {}`
- `func _init(p_cols: int = 15, p_rows: int = 13, p_tile_px: int = 40) -> void` (`# @orig_method: 0x00799BB2`)
- `func dispose() -> void` (`# @orig_method: 0x00799C10`)
- `func in_bounds(tile: Vector2i) -> bool`
- `func pixel_to_tile(pixel_pos: Vector2i) -> Vector2i`
- `func set_occupant(tile: Vector2i, entity_id: int) -> void`
- `func get_occupant(tile: Vector2i) -> int`

### 2. Hằng & dữ liệu `CGridMan`
- Hằng hướng (`sub_794B11`): `DIR_LEFT = 0`, `DIR_UP = 1`, `DIR_RIGHT = 2`, `DIR_DOWN = 3`, `DIR_DELTAS = [Vector2i(-1, 0), Vector2i(0, -1), Vector2i(1, 0), Vector2i(0, 1)]`
- `static func opposite_dir(dir: int) -> int` (`# @orig_method: 0x00793D20`)
- Hằng tick / bán kính:
  - `ACTIVE_FLAME_TICKS = 26`, `DANGER_LEAVE_TICKS = 40`, `DANGER_REMAIN_TICKS = 70`
  - `HAZARD_PENALTY = 1000`, `FLAME_PENALTY_MULT = 5`
  - `SAFE_BOMB_BFS_LIMIT = 20`, `REACHABLE_BFS_LIMIT = 40`, `SURROUND_RADIUS = 2`
- Mảng phẳng (kích thước `cols * rows`, index `x + cols * y`):
  - `block_kind: Array[int]`, `tile_sub_flag: Array[int]`, `box_hp: Array[int]`, `last_blast_tick: Array[int]`, `danger_tick: Array[int]`, `bomb_at: Array[int]`, `item_id: Array[int]`
- `active_bombs: Array[Dictionary]` (`{x, y, owner_id, bomb_id, explode_tick, power}`), `linked_cells: Dictionary`, `danger_revision: int`
- Helpers:
  - `func reset_grid(p_cols: int = cols, p_rows: int = rows) -> void`
  - `func cell_index(x: int, y: int) -> int`
  - `func set_cell_block(pos: Vector2i, kind: int, hp: int = 0) -> void`
  - `func set_cell_sub_flag(pos: Vector2i, flag: int) -> void`
  - `func set_cell_item(pos: Vector2i, p_item_id: int) -> void`
  - `func set_cell_last_blast_tick(pos: Vector2i, tick: int) -> void`
  - `func set_cell_danger_tick(pos: Vector2i, tick: int) -> void`
  - `func set_cell_bomb_at(pos: Vector2i, val: int) -> void`
  - `func set_linked_cell(pos: Vector2i, enabled: bool = true) -> void`
  - `func load_from_tile_grid(tile_grid: TileGrid) -> void`

### 3. Các hàm lõi C++ (bắt buộc `# @orig_method: 0x...` phía trên mỗi hàm)
- `func get_cell_danger_remain_ticks(pos: Vector2i, cur_tick: int) -> int` (`0x00793DC7`)
- `func is_cell_safe_in_window(pos: Vector2i, enter_tick: int, leave_tick: int) -> Dictionary` (`{"safe": bool, "penalty": int}`, `0x00793E62`)
- `func is_cell_in_active_flame(pos: Vector2i, cur_tick: int) -> bool` (`0x00793F27`)
- `func is_cell_blocked(x: int, y: int, block_on_bomb: bool, block_on_box: bool) -> bool` (`0x00793D34`)
- `func on_cell_blasted(pos: Vector2i, cur_tick: int) -> void` (`0x00793B89`)
- `func add_bomb(owner_id: int, bomb_id: int, pos: Vector2i, power: int, explode_tick: int) -> Array[Vector2i]` (`0x0079A241`)
- `func recompute_danger_map() -> void` (`0x00799C96`, `0x00798D25`, `0x00797E56`)
- `func on_bomb_explode(owner_id: int, pos: Vector2i, cur_tick: int, spawned_items: Dictionary = {}) -> void` (`0x00799E3A`)
- `func get_hitbox_danger_ticks(rect: Rect2i, cur_tick: int) -> Dictionary` (`{"in_danger": bool, "remain_ticks": int, "danger_area": int}`, `0x00798E02`)
- `func is_in_bomb_blast_line(bomb_pos: Vector2i, target_pos: Vector2i, power: int) -> bool` (`0x00794BB7`)
- `func count_surrounding_danger(center: Vector2i, cur_tick: int) -> Dictionary` (`{"safe_count": int, "danger_count": int, "bomb_count": int}`, `0x00796297`)
- `func count_open_neighbors(pos: Vector2i) -> int` (`0x00794C6B`)
- `func can_safely_place_bomb_at(pos: Vector2i, cur_tick: int, bomb_power: int) -> bool` (`0x00799014`, `0x0079942D`, `0x0079820A`)
- `func has_enough_safe_space(pos: Vector2i, cur_tick: int, min_cells: int) -> bool` (`0x00799565`)
- `func can_spring_jump_dir(pos: Vector2i, cur_tick: int, dir: int, max_dist: int) -> bool` (`0x00794D06`)
- `func is_reachable_within_steps(start: Vector2i, target: Vector2i, max_steps: int) -> bool` (`0x0079A866`)
- `func is_any_target_reachable(pos: Vector2i, max_dist: int, target_cells: Array[Vector2i]) -> bool` (`0x0079AA0D`)
- `func is_enclosed_or_cornered(pos: Vector2i, target_cells: Array[Vector2i]) -> bool` (`0x0079ABC2`, `0x0079AC4A`)

### 4. `Client/tests/ai/test_ai_grid_man.gd` (`TestAIGridMan`)
- Phủ đủ **54/54 case Unicorn** trong `tasks/022_ai_grid_man/cases.json`:
  - `get_cell_danger_remain_ticks` (7), `is_cell_safe_in_window` (8), `is_cell_in_active_flame` (4), `is_cell_blocked` (28), `on_cell_blasted` (7).
- Kiểm tra bổ sung:
  - API tương thích cũ (`in_bounds`, `pixel_to_tile`, `set_occupant`, `get_occupant`).
  - `add_bomb` + phản ứng dây chuyền (`recompute_danger_map`) + `on_bomb_explode`.
  - `get_hitbox_danger_ticks` đúng ngưỡng `2/3` (`320 px^2` vs `270 px^2` trên hitbox `32×15`).
  - `is_in_bomb_blast_line` khi bị box chặn và khi không bị chặn.
  - `count_surrounding_danger` (lưới `5×5`).
  - `can_safely_place_bomb_at` (ô thoáng `true`, góc kẹt không đường thoát `false`).
  - `can_spring_jump_dir` nhảy qua 1 tường sang ô trống an toàn.
  - `is_reachable_within_steps` và `is_enclosed_or_cornered`.
- Đăng ký `TestAIGridMan.new()` vào `_system_suites()` trong `Client/tests/run_tests.gd`.

## Điều kiện xong
- Khớp 100% 54/54 case Unicorn trong `cases.json` + các check bổ sung.
- Không phá tương thích `GridMan` cũ.
- Chỉ sửa đúng 4 file liệt kê ở trên. Không ghi "test đã qua" trong `RESULT.md`.
- Không có asset trong task này -> ghi bảng `ASSETS` trống.
