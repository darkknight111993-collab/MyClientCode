# Spec: Lưới không gian & mô phỏng bom/nguy hiểm AI (`CGridMan`)

> Nguồn đối chiếu: `AnalizeVNClient/ca_unpacked.exe` & `ca_unpacked.exe.i64` (IDA MCP + disassembly), `ai_core_matrix.md`, Unicorn `traces/022_ai_grid_man_expected.json` (54/54 case pass).

## 1. Cấu trúc & Hằng số
- **`[XÁC NHẬN — IDA]`** `CGridMan` (`76 B`, vtable `0x00C61288`, ctor `sub_799BB2`, dtor `sub_799C10`):
  - Lưu `cols`, `rows`, `tile_size_px = 40`, mảng bom đang hoạt động (`BombEntry`: `x, y, owner_id, bomb_id, explode_tick, power`), tập ô nguy hiểm, tập ô liên kết (`linked_cells`), bảng hash `0x67` (103) bucket.
- **`[XÁC NHẬN — IDA]`** `CGridNode`:
  - `x`, `y`, `last_blast_tick` (`this[2]`), `block_kind` (`this[3]`: `0=ground`, `1=static`, `2=box`, `3=multi_hp_box`, `4=obstacle`), `tile_sub_flag` (`this[5]`: `2=hazard_tile`, `4=no_bomb_tile`), `item_id` (`this[6]`, `-1=none`), `box_hp` (`this[11]`, `-1=indestructible`).
  - Mảng phẳng toàn cục: `danger_tick[x + cols * y]` (`dword_EA5734`), `bomb_at[x + cols * y]` (`dword_EA5738`).
- **`[XÁC NHẬN — IDA]`** Bảng hướng `sub_794B11` (`dword_EA573C..EA5758`) & đảo hướng `sub_793D20`:
  - `DIR_LEFT = 0 -> (-1, 0)`, `DIR_UP = 1 -> (0, -1)`, `DIR_RIGHT = 2 -> (1, 0)`, `DIR_DOWN = 3 -> (0, 1)`.
  - `opposite_dir(d) = (d + 2) % 4`.
- **`[XÁC NHẬN — IDA]`** Hằng tick / bán kính:
  - `danger_tick` (`BombEntry[4]`) là **tick đặt bom** (không phải tick nổ): an toàn khi `tick <= danger_tick + 40`, nguy hiểm khi `tick > danger_tick + 40`, bom nổ tại `danger_tick + 70` (`remain = danger_tick - cur_tick + 70`).
  - `ACTIVE_FLAME_TICKS = 26` (`0x1A`), `DANGER_LEAVE_TICKS = 40` (`0x28`), `DANGER_REMAIN_TICKS = 70` (`0x46`).
  - `HAZARD_PENALTY = 1000`, `FLAME_PENALTY_MULT = 5`.
  - `SAFE_BOMB_BFS_LIMIT = 20` (`0x14`), `REACHABLE_BFS_LIMIT = 40` (`0x28`), `SURROUND_RADIUS = 2` (lưới `5×5`).
  - Ngưỡng diện tích giao hitbox nguy hiểm (`sub_798E02`): `danger_area >= int(2 * rect.w * rect.h / 3)` (`320` với `32×15`).

## 2. Hàm nguyên tử đã kiểm chứng Unicorn (`54/54` case)
- **`[XÁC NHẬN — Unicorn]`** `GetCellDangerRemainTicks(cell, cur_tick) -> int` (`sub_793DC7` @ `0x00793DC7`):
  - Nếu `cur_tick < last_blast_tick + 26` → trả `0`.
  - Nếu `cur_tick > danger_tick + 70` → trả `0`.
  - Ngược lại → trả `danger_tick - cur_tick + 70`. *(Lưu ý: C++ không kiểm `danger_tick == 0` ở hàm này: `dt=0, lb=0, cur=50 -> 20`, `cur=71 -> 0`.)*
- **`[XÁC NHẬN — Unicorn]`** `IsCellSafeInWindow(cell, enter_tick, leave_tick) -> {safe, penalty}` (`sub_793E62` @ `0x00793E62`):
  1. Nếu `last_blast_tick != 0 && enter_tick < last_blast_tick + 26`: `safe = false`, `penalty = 5 * (last_blast_tick - enter_tick + 26)`.
  2. Ngược lại nếu `danger_tick != 0 && leave_tick > danger_tick + 40`: `safe = false`, `penalty = leave_tick - danger_tick - 40`.
  3. Ngược lại nếu `tile_sub_flag == 2`: `safe = false`, `penalty = 1000`.
  4. Ngược lại: `safe = true`, `penalty = 0`.
  - Biên xác nhận: `enter == last+26` → `safe=1`, `leave == danger+40` → `safe=1`, `leave == danger+41` → `safe=0, penalty=1`.
- **`[XÁC NHẬN — Unicorn]`** `IsCellInActiveFlame(cell, cur_tick) -> bool` (`sub_793F27` @ `0x00793F27`):
  - Trả `cur_tick < last_blast_tick + 26` (biên: `lb=100, cur=125 -> 1`, `cur=126 -> 0`).
- **`[XÁC NHẬN — Unicorn]`** `IsCellBlocked(x, y, block_on_bomb, block_on_box) -> bool` (`sub_793D34` @ `0x00793D34`):
  - Ngoài biên → `true`.
  - `block_kind == 1` hoặc `4` → `true`.
  - `block_kind == 2` hoặc `3`: nếu `block_on_box` → `true`; ngược lại trả `block_on_bomb && bomb_at != 0`.
  - `block_kind <= 0` hoặc `> 4`: trả `block_on_bomb && bomb_at != 0`.
- **`[XÁC NHẬN — Unicorn]`** `OnCellBlasted(cell, cur_tick)` (`sub_793B89` @ `0x00793B89`):
  - Xóa `bomb_at = 0`, `danger_tick = 0` (`sub_79394A`).
  - Gán `last_blast_tick = cur_tick`.
  - Nếu `block_kind == 0`: `item_id = -1` (`sub_7939C8`); nếu `tile_sub_flag != 2` → `tile_sub_flag = 0`.
  - Nếu `block_kind == 2`: `block_kind = 0`.
  - Nếu `block_kind == 3`: nếu `box_hp != -1`, giảm `box_hp -= 1`; nếu `box_hp == 0` → `block_kind = 0`.

## 3. Mô phỏng bom, lửa dây chuyền & kiểm tra không gian
- **`[XÁC NHẬN — IDA]`** `AddBomb` (`sub_79A241`) & `RecomputeDangerMap` (`sub_799C96`, `sub_798D25`, `sub_797E56`):
  - Đặt bom mới (hoặc thay thế nếu `owner_id != -1`), gọi `recompute_danger_map()`:
    - Xóa toàn bộ `danger_tick = 0`.
    - Với từng bom: gán `danger_tick = min(current_nonzero, explode_tick)` và lan theo 4 hướng tối đa `power` bước, dừng khi gặp ô chặn (`is_cell_blocked(x, y, false, true)`).
    - Nếu tia nổ chạm ô khác có bom (`bomb_at != 0`): lan dây chuyền đệ quy từ bom đó với `explode_tick` hiện tại (nếu sớm hơn).
    - Với các ô thuộc `linked_cells` có trong tập bị đe dọa: lan thêm 1 vòng với `min_linked_tick` (`sub_799C96`).
  - *Ghi chú tường mỏng 1 chiều*: C++ kiểm tra thêm `sub_793999(cell, 256, dir)` khi lan giữa 2 ô kề; trong GDScript mặc định cho phép đi qua nếu không cấu hình edge mask tùy chọn.
  - Nếu ô `(x, y)` đã có bom khi `AddBomb`: gọi `on_bomb_explode` (`sub_799E3A`).
- **`[XÁC NHẬN — IDA]`** `OnBombExplode` (`sub_799E3A`): gỡ bom tại `pos`, thu thập các ô bị tia nổ (dừng tại box/wall, vẫn nổ chính box đầu tiên), gọi `on_cell_blasted(c, cur_tick)`, cập nhật `item_id` nếu có trong `spawned_items`, rồi `recompute_danger_map()`.
- **`[XÁC NHẬN — IDA]`** `GetHitboxDangerTicks(rect, cur_tick)` (`sub_798E02`):
  - Nếu `rect.position.x < 0 || rect.position.y < 0 || rect.end.x > cols*40 || rect.end.y > cols*40` (dùng `rows*40` an toàn khi map không vuông): bỏ qua (`in_danger=false, remain_ticks=0, danger_area=0`).
  - Thu thập tối đa 4 ô góc giao với `rect` (`(x/40, y/40)`).
  - Với mỗi ô tồn tại mà `!is_cell_safe_in_window(cell, cur_tick, cur_tick).safe`: cộng diện tích giao `cell_rect.intersection(rect).get_area()` vào `danger_area`, thu `get_cell_danger_remain_ticks(cell, cur_tick)`.
  - Nếu `danger_area >= int(2 * rect.size.x * rect.size.y / 3)`: `in_danger = true`, `remain_ticks = min(remain_list)` (theo `sub_79478B`).
- **`[XÁC NHẬN — IDA]`** `IsInBombBlastLine(bomb_pos, target_pos, power)` (`sub_794BB7`):
  - Nếu `bomb_pos == target_pos` → `true`.
  - Chỉ xét cùng hàng (`y`) hoặc cùng cột (`x`); bước tối đa `power` ô theo hướng từ `bomb_pos` về `target_pos`; chạm `target_pos` → `true`; gặp ô bị chặn (`is_cell_blocked(nx, ny, false, true)`) → `false`.
- **`[XÁC NHẬN — IDA]`** `CountSurroundingDanger(center, cur_tick)` (`sub_796297`):
  - Quét `x ∈ [center.x-2 .. center.x+2]`, `y ∈ [center.y-2 .. center.y+2]`.
  - Bỏ qua ô ngoài biên hoặc `is_cell_blocked(x, y, false, true)`.
  - Nếu `danger_tick != 0 || cur_tick <= last_blast_tick + 26`: `danger_count += 1`, else `safe_count += 1`.
  - Nếu `bomb_at != 0`: `bomb_count += 1`.
- **`[XÁC NHẬN — IDA]`** `CountOpenNeighbors(pos)` (`sub_794C6B`): đếm số ô kề trong 4 hướng mà `!is_cell_blocked(nx, ny, true, true)`.
- **`[XÁC NHẬN — IDA]`** `CanSafelyPlaceBombAt(pos, cur_tick, bomb_power)` (`sub_799014`, `sub_79942D`, `sub_79820A`):
  - Nếu `is_cell_blocked(x, y, true, true) || danger_tick != 0 || tile_sub_flag == 4` → `false`.
  - BFS tối đa `20` (`0x14`) ô qua ô mở (`!blocked(true,true)`, `danger_tick==0`, `cur_tick >= last_blast_tick + 26`).
  - Trả `true` nếu tìm được ít nhất 1 ô `c` sao cho `!is_in_bomb_blast_line(pos, c, bomb_power)`.
- **`[XÁC NHẬN — IDA]`** `HasEnoughSafeSpace(pos, cur_tick, min_cells)` (`sub_799565`):
  - Điều kiện đầu tương tự (`!blocked(true,true) && danger_tick == 0`), BFS cùng luật; trả `true` ngay khi `visited.size() > min_cells`.
- **`[XÁC NHẬN — IDA]`** `CanSpringJumpDir(pos, cur_tick, dir, max_dist)` (`sub_794D06`):
  - Ô kề bước 1 phải bị chặn (`blocked(true,true)`).
  - Duyệt thêm `max_dist - 1` bước cùng hướng: nếu gặp ô `!blocked(true,true) && (count_open_neighbors > 0 || danger_tick == 0) && !is_cell_in_active_flame(next, cur_tick)` → trả `true`; ngược lại `false`.
- **`[XÁC NHẬN — IDA]`** `IsReachableWithinSteps(start, target, max_steps)` (`sub_79A866`):
  - Best-first/BFS (ưu tiên khoảng cách Manhattan tới `target`, giới hạn mở rộng `40` nút): trả `true` nếu tới `target` với `steps < max_steps`.
- **`[XÁC NHẬN — IDA]`** `IsAnyTargetReachable(pos, max_dist, target_cells)` (`sub_79AA0D`) & `IsEnclosedOrCornered(pos, target_cells)` (`sub_79ABC2`, `sub_79AC4A`):
  - `is_any_target_reachable`: trả `true` nếu có ô `t` trong `target_cells` với `manhattan(pos, t) <= max_dist && is_reachable_within_steps(pos, t, max_dist)`.
  - `is_enclosed_or_cornered`: `n = count_open_neighbors(pos)`; trả `true` nếu `n == 0 || (n <= 1 && is_any_target_reachable(pos, 4, target_cells))`.
