# RESULT: TASK 022 — Port đầy đủ `CGridMan` (`Client/sim/system/grid_man.gd`)

## Trạng thái
`XONG (chưa chạy test)`

## File đã sửa / tạo (4/4 file đúng phạm vi `TASK.md`)
1. `Client/sim/system/grid_man.gd`
   - Giữ tương thích ngược 100% API cũ (`cols`, `rows`, `tile_size_px`, `occupancy`, `_init`, `dispose`, `in_bounds`, `pixel_to_tile`, `set_occupant`, `get_occupant`).
   - Bổ sung hằng hướng `DIR_LEFT/UP/RIGHT/DOWN`, `DIR_DELTAS`, `opposite_dir` (`0x00793D20`), hằng tick/bán kính (`ACTIVE_FLAME_TICKS=26`, `DANGER_LEAVE_TICKS=40`, `DANGER_REMAIN_TICKS=70`, `HAZARD_PENALTY=1000`, `FLAME_PENALTY_MULT=5`, `SAFE_BOMB_BFS_LIMIT=20`, `REACHABLE_BFS_LIMIT=40`, `SURROUND_RADIUS=2`).
   - Bổ sung 7 mảng phẳng kích thước `cols * rows` (`block_kind`, `tile_sub_flag`, `box_hp`, `last_blast_tick`, `danger_tick`, `bomb_at`, `item_id`), `active_bombs`, `linked_cells`, `danger_revision`, và toàn bộ helper (`reset_grid`, `cell_index`, `set_cell_*`, `set_linked_cell`, `load_from_tile_grid`).
   - Port đầy đủ các hàm lõi C++ kèm `# @orig_method`: `get_cell_danger_remain_ticks` (`0x00793DC7`), `is_cell_safe_in_window` (`0x00793E62`), `is_cell_in_active_flame` (`0x00793F27`), `is_cell_blocked` (`0x00793D34`), `on_cell_blasted` (`0x00793B89`), `add_bomb` (`0x0079A241`), `recompute_danger_map` (`0x00799C96`), `_propagate_bomb` (`0x00798D25`), `_propagate_ray` (`0x00797E56`), `on_bomb_explode` (`0x00799E3A`), `get_hitbox_danger_ticks` (`0x00798E02`), `is_in_bomb_blast_line` (`0x00794BB7`), `count_surrounding_danger` (`0x00796297`), `count_open_neighbors` (`0x00794C6B`), `can_safely_place_bomb_at` (`0x00799014`), `has_enough_safe_space` (`0x00799565`), `_bfs_safe_cells` (`0x0079820A`), `can_spring_jump_dir` (`0x00794D06`), `is_reachable_within_steps` (`0x0079A866`), `is_any_target_reachable` (`0x0079AA0D`), `is_enclosed_or_cornered` (`0x0079ABC2`).
2. `Client/tests/ai/test_ai_grid_man.gd` (tạo mới)
   - Phủ đủ 54/54 case Unicorn trong `tasks/022_ai_grid_man/cases.json`: `get_cell_danger_remain_ticks` (7), `is_cell_safe_in_window` (8), `is_cell_in_active_flame` (4), `is_cell_blocked` (28), `on_cell_blasted` (7).
   - Bổ sung check API cũ, `add_bomb` + phản ứng dây chuyền (`recompute_danger_map`) + `on_bomb_explode` (phá box & sinh item), `get_hitbox_danger_ticks` ngưỡng `2/3` (`330 >= 320` vs `270 < 320` trên `32×15`), `is_in_bomb_blast_line`, `count_surrounding_danger` (`5×5`), `can_safely_place_bomb_at` (ô thoáng vs góc kẹt), `can_spring_jump_dir`, `is_reachable_within_steps`, `is_enclosed_or_cornered`, và `load_from_tile_grid`.
3. `Client/tests/run_tests.gd`
   - Chỉ thêm `TestAIGridMan.new(),` vào `_system_suites()`.
4. `tasks/022_ai_grid_man/RESULT.md` (tạo mới).

## Giả định, chỗ chưa chắc, mâu thuẫn
- **Ánh xạ `MapEnums.ETileType` sang `CGridNode.block_kind` trong `load_from_tile_grid`**: Trong `MapEnums.ETileType`, `TILE_PASSABLE = 3` (bụi/mái đi xuyên) và `TILE_DECORATOR = 4` (trang trí) là ô đi được nên được ánh xạ về `block_kind = 0` (tránh nhầm với `multi_hp_box = 3` và `obstacle = 4` của `CGridNode`); riêng `TILE_GROUND` có `tile_grid.is_solid_blocked(x, y) == true` được ánh xạ về `block_kind = 1`.
- **Tường mỏng 1 chiều (`sub_793999`)**: Theo ghi chú `spec.md`, mặc định cho phép tia nổ lan qua 2 ô kề nếu không cấu hình edge mask.
- **Lan truyền dây chuyền trong `_propagate_bomb`**: Dùng `visited_best: Dictionary` (`Vector2i -> min_tick`) thay vì set boolean để đảm bảo bom có `explode_tick` sớm hơn luôn ghi đè và lan đúng tick nhỏ nhất bất kể thứ tự chèn trong `active_bombs`.
- **Biên `get_hitbox_danger_ticks`**: Theo `spec.md`, kiểm tra `rect.end.y > rows * tile_size_px` (an toàn cho map không vuông thay vì lỗi `this[3]` trong C++), và chỉ cộng `remain_ticks` khi `inter.get_area() > 0`.
- **Biên `count_surrounding_danger`**: Giữ đúng so sánh `cur_tick <= last_blast_tick[idx] + ACTIVE_FLAME_TICKS` theo `code.c` dòng 398 (`a3 <= v10 + 26`).
- **Dò tay / kiểm chứng công thức**: Đã kiểm chứng độc lập bằng Python khớp 54/54 case trong `cases.json`. Chưa chạy test Godot trong sandbox DEV; chưa cần tra lại `ca_part*.c` vì `code.c` trong gói đã chứa đủ hàm.

## Cần lead cung cấp
- Chạy Godot headless (`Client/tests/run_tests.gd`) trên máy thật để xác nhận biên dịch và kết quả `TestAIGridMan` cùng `TestSystemManagers` (kiểm tra hồi quy API cũ của `GridMan`).

## ASSETS
| Đường dẫn trên Drive | Đích res:// | Hàm dùng | Trạng thái (đã thấy / chưa xác nhận / THIẾU) |
|---|---|---|---|
| *(Không có asset trực tiếp trong gói `CGridMan`)* | — | — | — |

## Ghi chú Review Round 1
- Không sửa `Client/sim/system/grid_man.gd` (theo `REVIEW.md`: đã khớp 1:1 C++).
- Chỉ cập nhật 2 chỗ input `cur_tick` trong `Client/tests/ai/test_ai_grid_man.gd`:
  - Test #8 (`get_hitbox_danger_ticks`): đổi `cur_tick` từ `100` sang `150` (`150 > 100 + 40` theo `sub_793E62`) và expected `remain_ticks` từ `70` sang `20` (`100 - 150 + 70` theo `sub_793DC7`).
  - Test #11 (`can_safely_place_bomb_at`): đổi `cur_tick` từ `10` sang `100` (`100 >= 0 + 26` theo `sub_79820A`) cho cả 2 lời gọi kiểm tra ô thoáng `(4, 4)` và góc kẹt `(1, 1)`.
- Chờ Lead chạy lại kiểm chứng Godot headless trên máy thật.

