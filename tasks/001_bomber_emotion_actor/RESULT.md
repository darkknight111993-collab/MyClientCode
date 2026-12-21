# RESULT — `001_bomber_emotion_actor`

- **Trạng thái:** XONG (chưa chạy test)
- **File đã sửa / tạo (đúng 6 file theo TASK.md):**
  1. `Client/sim/bomber/go_emotion_actor.gd` (tạo mới — `class_name GOEmotionActor extends GameObject`, `# @orig_class: CGOEmotionActor`)
  2. `Client/sim/bomber/go_bomber.gd` (sửa — nhúng `emotion_actor`, `emotion_block_flag`, `play_emotion`/`stop_emotion`/`is_emotion_active`, đồng bộ trong `set_char_id_and_avatar`, cancel triggers, thứ tự `step_anim` ngay trước `ship`, các khóa `emotion_*` trong `get_render_state`)
  3. `Client/view/bomber/go_bomber_view.gd` (sửa — thêm `_emotion_static_sprite` / `_emotion_adjust_sprite` ở Layer 4 `z_index = 0`, vẽ đè 13 slot `GOAvatar`, fallback ẩn emotion khi thiếu texture, tự hủy khi `is_mounted_ship`)
  4. `Client/tests/bomber/test_go_emotion_actor.gd` (tạo mới — `class_name TestGOEmotionActor extends RefCounted`)
  5. `Client/tests/run_tests.gd` (sửa — CHỈ thêm `TestGOEmotionActor.new()` vào `_bomber_suites()`)
  6. `tasks/001_bomber_emotion_actor/RESULT.md` (tạo mới)

## Dò tay `cases.json`
- `remap_char_id` (`0x00970B60`):
  - `-1, 0, 1, 6, 7, 16, 17, 39, 41, 42` -> `-1`
  - `8 -> 8`, `9 -> 9`, `10 -> 4`, `11 -> 7`, `12 -> 6`, `13 -> 0`, `14 -> 5`, `15 -> 8`
- `format_paths` (`0x00971E0B`, `0x005ABF0D`, `0x009718F2`):
  - `c00_h046`: `eff=0`, `Character/C00_EmotionH046`, `Wave/EmotionH046`
  - `c12_remaps_to_c06`: `eff=6`, `Character/C06_EmotionA001`, `Wave/EmotionA001`
  - `c13_remaps_to_c00`: `eff=0`, `Character/C00_EmotionC005`, `Wave/EmotionC005`
  - `c10_no_remap_in_sub_5ABF0D`: `eff=10`, `Character/C10_EmotionB002`, `Wave/EmotionB002`
- `lifecycle`:
  - `repeat_count_1_survives_first_finish`: tick 1 trả `2`, `is_active() == true`, `repeat_count == 0`; tick 2 trả `2`, `is_active() == false`, `repeat_count == 0`.
  - `step_return_0_or_1_stops_immediately`: `repeat_count = 3`, trả `0` hoặc `1` -> `is_active() == false` ngay lập tức.
  - `duplicate_play_is_noop`: gọi lần 2 với cùng `(char_id, team_color, cat, anim_id)` trả `true`, không tăng `play_count`, không reset state.
  - `bomber_rejects_when_mounted_or_dead_or_trapped_or_flag`: trả `false` với cả 4 điều kiện.
  - `bomber_cancels_on_move_jump_ship_trap_death`: dịch > 0 px hủy, dịch 0 px giữ nguyên; `start_spring_jump`, `start_ship_mount`, `start_ship_dismount`, `finalize_ship_dismount`, `is_trapped`, `is_dead`, `ghost_flag` (khi `step_anim`) và `reset_attrs` đều hủy.
  - `draw_priority_replaces_avatar_unless_mounted`: chưa cưỡi tàu + có texture -> hiện emotion, ẩn 13 slot avatar; đang cưỡi tàu -> gọi `stop_emotion()`, `emotion_active = false`, hiện avatar bình thường; thiếu texture -> ẩn emotion, fallback avatar.

## Giả định, chỗ chưa chắc, mâu thuẫn
1. **Mâu thuẫn `spec.md` vs `ca_part1.c` về `sub_58D517` và `sub_58D4EA`:**
   - `spec.md` ghi `sub_58D517(this, 0)` là tắt cờ lặp và `sub_58D4EA(this, 0)` là cờ phụ.
   - Tra `ca_part1.c:329458-329487` và `CGameObject::DebugDump` (`ca_part1.c:330323-330341`) cho thấy: `this + 13` (`sub_58D517`) là **`m_nIndex` (`anim_index`)** và `this + 16` (`sub_58D4EA`) là **`m_nCounter` (`anim_counter`)**, còn `m_nDoNotRepeatFlag` là `this + 4`.
   - Trong `stop_emotion()` đã gán `set_valid(false)`, `anim_index = 0`, `anim_counter = 0`, `loop_flag = false`.
   - Trong `play_emotion(...)`, để tránh nhảy sai frame trên sprite 1 frame và giữ đúng chữ ký `TASK.md`, đã giữ `loop_flag = p_loop` (không gán `anim_index = int(p_loop)`).
2. **Chi tiết `sub_5ABF0D` (`code.c:285, 327, 344-368`):**
   - `sub_5ABF0D` so sánh early-out theo `a2` trước khi remap (`char_id == 12` so với giá trị đã lưu `6`), sau đó kiểm tra lần 2 theo template handle đã resolve (`v25 == v12`). Đã giữ cả 2 kiểm tra trong `GOEmotionActor.play_emotion`.
   - `sub_5ABF0D` dòng 327 ép `(char)v28` khi lưu `team_color` -> đã dùng `_s8(in_team)`.
3. **Tên trường `this[2333]` (`sub_594D4A`):** Tên gốc C++ là `unknown` (map sang `emotion_block_flag: bool`).
4. **Quy ước tên thư mục `emote/Character/` vs tên logic `ObjectTable`:**
   - `sub_971E0B` tạo chuỗi `"Character/C00_EmotionH046"` (dấu `_`), nhưng trong `assets_compact.txt` hầu hết thư mục trên đĩa dùng dấu `-` (`emote/Character/C00-EmotionH046LayerStatic/`, `LayerAdjust/`), riêng `EmotionH041` trên `C00..C07` dùng dấu `_` (`emote/Character/C00_EmotionH041LayerStatic/`, `LayerAdjust/`).
   - `GOBomberView._sync_emotion_sprites` thử `CatalogDB.get_frame_visual(emo_tpl, ...)` trước, sau đó thử cả dạng `emote/Cxx-Emotion*LayerStatic` và `emote/Cxx_Emotion*LayerStatic` (kèm cặp `LayerAdjust`).

## Cần lead cung cấp
- Xác nhận lại tham số `a6` của `sub_5AC2BB` (`0x005AC2BB`) và vai trò `sub_58D517` (`m_nIndex` vs `m_nDoNotRepeatFlag`) trên IDA Pro.
- Xác nhận tên gốc C++ của `this[2333]` (`sub_594D4A`).
- Chạy Godot 4 headless (`Client/tests/run_tests.gd` — suite `TestGOEmotionActor` và các suite bomber).
- Xác nhận thực tế các folder/file `emote/` và `fx/Wave/Emotion*` trên Google Drive (sandbox không truy cập được link Drive).

## ASSETS
(Đã tra từ `assets_compact.txt`; chưa mở được Google Drive từ sandbox nên tất cả trạng thái Drive là `chưa xác nhận trên Drive` hoặc `THIẾU` nếu không có trong `assets_compact.txt`.)

| Đường dẫn trên Drive | Đích res:// | Hàm dùng | Trạng thái (đã thấy / chưa xác nhận / THIẾU) |
|---|---|---|---|
| `emote/ObjectTable/EmoTEObjectTable/objecttable.json` | `res://Assets/emote/ObjectTable/EmoTEObjectTable/objecttable.json` | `CatalogDB.load_all` / `GOBomberView._sync_emotion_sprites` | chưa xác nhận trên Drive (có trong `assets_compact.txt`) |
| `emote/Character/C00-EmotionA000..H*LayerStatic/` & `LayerAdjust/` (168 mục `C00-*`) | `res://Assets/emote/Character/C00-Emotion...` | `GOBomberView._sync_emotion_sprites` | chưa xác nhận trên Drive (có trong `assets_compact.txt`) |
| `emote/Character/C00_EmotionH041LayerStatic/` & `LayerAdjust/` | `res://Assets/emote/Character/C00_EmotionH041LayerStatic/` | `GOBomberView._sync_emotion_sprites` | chưa xác nhận trên Drive (có trong `assets_compact.txt`) |
| `emote/Character/C00-EmotionH046LayerStatic/` & `LayerAdjust/` | `res://Assets/emote/Character/C00-EmotionH046LayerStatic/` | `GOBomberView._sync_emotion_sprites` | chưa xác nhận trên Drive (có trong `assets_compact.txt`) |
| `emote/Character/C00-EmotionC005LayerStatic/` & `LayerAdjust/` | `res://Assets/emote/Character/C00-EmotionC005LayerStatic/` | `GOBomberView._sync_emotion_sprites` | chưa xác nhận trên Drive (có trong `assets_compact.txt`) |
| `emote/Character/C01-Emotion*` (154 mục) & `C01_EmotionH041LayerStatic/Adjust/` | `res://Assets/emote/Character/C01-...` | `GOBomberView._sync_emotion_sprites` | chưa xác nhận trên Drive (có trong `assets_compact.txt`) |
| `emote/Character/C02-Emotion*` (164 mục) & `C02_EmotionH041LayerStatic/Adjust/` | `res://Assets/emote/Character/C02-...` | `GOBomberView._sync_emotion_sprites` | chưa xác nhận trên Drive (có trong `assets_compact.txt`) |
| `emote/Character/C03-Emotion*` (158 mục) & `C03_EmotionH041LayerStatic/Adjust/` | `res://Assets/emote/Character/C03-...` | `GOBomberView._sync_emotion_sprites` | chưa xác nhận trên Drive (có trong `assets_compact.txt`) |
| `emote/Character/C04-Emotion*` (162 mục) & `C04_EmotionH041LayerStatic/Adjust/` | `res://Assets/emote/Character/C04-...` | `GOBomberView._sync_emotion_sprites` | chưa xác nhận trên Drive (có trong `assets_compact.txt`) |
| `emote/Character/C05-Emotion*` (154 mục) & `C05_EmotionH041LayerStatic/Adjust/` | `res://Assets/emote/Character/C05-...` | `GOBomberView._sync_emotion_sprites` | chưa xác nhận trên Drive (có trong `assets_compact.txt`) |
| `emote/Character/C06-Emotion*` (170 mục, gồm `C06-EmotionA001`) & `C06_EmotionH041LayerStatic/Adjust/` | `res://Assets/emote/Character/C06-...` | `GOBomberView._sync_emotion_sprites` | chưa xác nhận trên Drive (có trong `assets_compact.txt`) |
| `emote/Character/C07-Emotion*` (152 mục) & `C07_EmotionH041LayerStatic/Adjust/` | `res://Assets/emote/Character/C07-...` | `GOBomberView._sync_emotion_sprites` | chưa xác nhận trên Drive (có trong `assets_compact.txt`) |
| `emote/Character/C08-Emotion*` (20 mục: A..H) | `res://Assets/emote/Character/C08-...` | `GOBomberView._sync_emotion_sprites` | chưa xác nhận trên Drive (có trong `assets_compact.txt`) |
| `emote/Character/C09-Emotion*` (16 mục: A..H) | `res://Assets/emote/Character/C09-...` | `GOBomberView._sync_emotion_sprites` | chưa xác nhận trên Drive (có trong `assets_compact.txt`) |
| `emote/Character/C10-Emotion*` (20 mục: A000..H555) | `res://Assets/emote/Character/C10-...` | `GOBomberView._sync_emotion_sprites` | chưa xác nhận trên Drive (có trong `assets_compact.txt`) |
| `emote/Character/C10-EmotionB002*` | `res://Assets/emote/Character/C10-EmotionB002...` | case test `c10_no_remap_in_sub_5ABF0D` | THIẾU (không thấy trong `assets_compact.txt`) |
| `emote/Character/C11-Emotion*` (16 mục: A..H) | `res://Assets/emote/Character/C11-...` | `GOBomberView._sync_emotion_sprites` | chưa xác nhận trên Drive (có trong `assets_compact.txt`) |
| `fx/Wave/EmotionH046/sound.ogg` | `res://Assets/fx/Wave/EmotionH046/sound.ogg` | `GOEmotionActor.format_sound_path` (`0x005ABF0D`) | chưa xác nhận trên Drive (có trong `assets_compact.txt`) |
| `fx/Wave/EmotionH047/sound.ogg` | `res://Assets/fx/Wave/EmotionH047/sound.ogg` | `GOEmotionActor.format_sound_path` | THIẾU (không thấy trong `assets_compact.txt`) |
| `fx/Wave/EmotionH048/sound.ogg` | `res://Assets/fx/Wave/EmotionH048/sound.ogg` | `GOEmotionActor.format_sound_path` | THIẾU (không thấy trong `assets_compact.txt`) |
| `fx/Wave/EmotionH049/sound.ogg` | `res://Assets/fx/Wave/EmotionH049/sound.ogg` | `GOEmotionActor.format_sound_path` | chưa xác nhận trên Drive (có trong `assets_compact.txt`) |
| `fx/Wave/EmotionH050/sound.ogg` | `res://Assets/fx/Wave/EmotionH050/sound.ogg` | `GOEmotionActor.format_sound_path` | chưa xác nhận trên Drive (có trong `assets_compact.txt`) |
| `fx/Wave/EmotionH051/sound.ogg` | `res://Assets/fx/Wave/EmotionH051/sound.ogg` | `GOEmotionActor.format_sound_path` | chưa xác nhận trên Drive (có trong `assets_compact.txt`) |
| `fx/Wave/EmotionH052/sound.ogg` | `res://Assets/fx/Wave/EmotionH052/sound.ogg` | `GOEmotionActor.format_sound_path` | THIẾU (không thấy trong `assets_compact.txt`) |
| `fx/Wave/EmotionH053/sound.ogg` | `res://Assets/fx/Wave/EmotionH053/sound.ogg` | `GOEmotionActor.format_sound_path` | chưa xác nhận trên Drive (có trong `assets_compact.txt`) |
| `fx/Wave/EmotionH054/sound.ogg` | `res://Assets/fx/Wave/EmotionH054/sound.ogg` | `GOEmotionActor.format_sound_path` | THIẾU (không thấy trong `assets_compact.txt`) |
| `fx/Wave/EmotionH055/sound.ogg` | `res://Assets/fx/Wave/EmotionH055/sound.ogg` | `GOEmotionActor.format_sound_path` | chưa xác nhận trên Drive (có trong `assets_compact.txt`) |
| `fx/Wave/EmotionH056/sound.ogg` | `res://Assets/fx/Wave/EmotionH056/sound.ogg` | `GOEmotionActor.format_sound_path` | chưa xác nhận trên Drive (có trong `assets_compact.txt`) |
| `fx/Wave/EmotionH057/sound.ogg` | `res://Assets/fx/Wave/EmotionH057/sound.ogg` | `GOEmotionActor.format_sound_path` | chưa xác nhận trên Drive (có trong `assets_compact.txt`) |
| `fx/Wave/EmotionH058/sound.ogg` | `res://Assets/fx/Wave/EmotionH058/sound.ogg` | `GOEmotionActor.format_sound_path` | chưa xác nhận trên Drive (có trong `assets_compact.txt`) |
| `fx/Wave/EmotionH059/sound.ogg` | `res://Assets/fx/Wave/EmotionH059/sound.ogg` | `GOEmotionActor.format_sound_path` | chưa xác nhận trên Drive (có trong `assets_compact.txt`) |
