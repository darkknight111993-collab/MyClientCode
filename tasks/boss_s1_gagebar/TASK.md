# TASK: Boss & Monster Season 1 Overhead Gagebar (`boss_s1_gagebar`)

## Mục tiêu
Thay thanh máu HUD đỉnh màn hình của Season 2 đang hiển thị nhầm ở Boss Season 1 (`Monster03`, ...) bằng thanh máu trên đầu chuẩn `ca_unpacked.exe`: `Monster/BM00_gagebar` (`82px`, `gagebarpos="19,181"`) và `Monster/mon_gagebar` (`38px`) cho quái có `gageBar=1`.

## Các class sẵn có cần tận dụng (không tạo trùng)
- `Client/sim/monster/go_npc_basic_mon.gd`: đã có `gage_bar`, `gage_bar_pos`, `gage_bar_width = 38`, `gage_bar_sprite = "Monster/mon_gagebar"`.
- `Client/sim/monster/go_npc_attack_mon.gd`: đã có `ATTACK_GAGE_BAR_WIDTH = 82`, `ATTACK_GAGE_BAR_SPRITE = "Monster/BM00_gagebar"`.
- `Client/sim/monster/monster_component.gd`: `bind_map_script_stage_clear()` hiện đang tự tạo `MonSeasonBossHP` cho Boss Season 1 -> chỉ tạo `MonSeasonBossHP` cho Season 2 (hoặc giữ `boss_hp_bar = null` khi là Season 1).
- `Client/view/runtime/game_stage_view.gd`: vẽ overhead gagebar trên `_board_root` (hoặc drawer riêng ngay trên layer quái).

## File được sửa
- `Client/sim/monster/go_npc_basic_mon.gd` (thêm helper tính draw spec `get_gage_bar_draw_spec() -> Dictionary` khớp `0x0075E08A` & `0x0075DD0D`).
- `Client/sim/monster/monster_component.gd` (chỉ bind `MonSeasonBossHP` khi là Season 2).
- `Client/view/runtime/game_stage_view.gd` (vẽ `Monster/BM00_gagebar` / `Monster/mon_gagebar` từ `get_gage_bar_draw_spec()`).

## Chữ ký hàm GDScript gợi ý
```gdscript
# Trong GONpcBasicMon:
func should_draw_gage_bar() -> bool
func get_gage_bar_draw_spec() -> Dictionary
# Trả về: {} nếu ẩn; hoặc
# {
#   "sprite": String,
#   "bg_x": int,
#   "bg_y": int,
#   "fill_x": int,
#   "fill_y": int,
#   "fill_px": int,
#   "fill_frame": int, # 1 = anger (hp <= anger_hp), 2 = normal (hp > anger_hp)
# }
```

## Điều kiện xong
1. Pass toàn bộ case trong `cases.json`.
2. Trên `Monster03`, không còn thanh máu lớn ở đỉnh màn hình; thanh máu `BM00_gagebar` hiện ngay trên đầu Boss, chuyển từ frame `2` sang frame `1` khi `hp <= 6` (`anger_hp = 6`), ẩn ngay khi Boss chết (`state == 1`).
3. Không sửa vùng cấm (`AnalizeVNClient/`, `reference/`).
