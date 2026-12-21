# TASK 001: Port `CGOEmotionActor` & tích hợp `emote/` vào `GOBomber` / `GOBomberView`

## Mục tiêu
Port lớp `CGOEmotionActor` (`0x005AB9A5`) và tích hợp vào `GOBomber` + `GOBomberView` đúng theo `bomber_tree_matrix.md` §2.3 và `spec.md`.

## Class sẵn có (BẮT BUỘC tái sử dụng, KHÔNG tạo trùng)
- `GameObject` (`Client/sim/game_object.gd`)
- `GOAvatar` (`Client/sim/meta/avatar/go_avatar.gd`)
- `GOBomberBase` (`Client/sim/bomber/go_bomber_base.gd`), `GOCharacter` (`Client/sim/bomber/go_character.gd`), `GOBomber` (`Client/sim/bomber/go_bomber.gd`)
- `BomberAttr` (`Client/sim/bomber/bomber_attr.gd`)
- `EmotionMan` (`Client/sim/system/emotion_man.gd`)
- `CharacterCatalog` (đã dùng sẵn trong `GOBomber`)
- `GOBomberView` (`Client/view/bomber/go_bomber_view.gd`), `CatalogDB` (`Client/view/catalog_db.gd` — đã có `"emote"` trong `TABLE_GROUPS`)

## Class MỚI cần tạo theo matrix
- `Client/sim/bomber/go_emotion_actor.gd` (`class_name GOEmotionActor extends GameObject`, `# @orig_class: CGOEmotionActor`)

## Phạm vi file ĐƯỢC phép tạo/sửa (CẤM sửa file khác)
1. `Client/sim/bomber/go_emotion_actor.gd` (tạo mới)
2. `Client/sim/bomber/go_bomber.gd`
3. `Client/view/bomber/go_bomber_view.gd`
4. `Client/tests/bomber/test_go_emotion_actor.gd` (tạo mới)
5. `Client/tests/run_tests.gd` (CHỈ thêm `TestGOEmotionActor.new()` vào `_bomber_suites()`)
6. `tasks/001_bomber_emotion_actor/RESULT.md` (tạo mới)

## Chữ ký hàm GDScript bắt buộc

### 1. `Client/sim/bomber/go_emotion_actor.gd` (`class_name GOEmotionActor extends GameObject`)
Thuần sim (không dùng `Node`, `Sprite2D` hay `delta` thời gian thực).
- Thuộc tính: `char_id: int = 0`, `team_color: int = 0`, `category: int = 0`, `anim_id: int = 0`, `repeat_count: int = 0`, `sound_handle: int = -1`, `sound_path: String = ""`, `loop_flag: bool = false`, `play_count: int = 0` (tăng mỗi lần thực sự bind mới / restart để test early-out).
- `static func remap_char_id(p_char_id: int) -> int` (`@orig_method: 0x00970B60`)
- `static func is_cat2_char_id(p_char_id: int, cat2_start: int = 10, cat2_count: int = 6) -> bool` (`@orig_method: 0x009718F2`)
- `static func format_template_name(emotion_path: String, cat: int, anim_id: int) -> String` (`@orig_method: 0x00971E0B`)
- `static func format_sound_path(tpl_name: String) -> String` (`@orig_method: 0x005ABF0D`)
- `func set_char_id(p_char_id: int) -> void` (`@orig_method: 0x005ABA45`)
- `func set_team_color(p_team_color: int) -> void` (`@orig_method: 0x005ABA54`)
- `func is_active() -> bool` (`@orig_method: 0x005ABA84`)
- `func stop_emotion() -> void` (`@orig_method: 0x005AB892`)
- `func play_emotion(p_char_id: int, p_team_color: int, p_cat: int, p_anim_id: int, p_loop: bool = false, template_validator: Callable = Callable()) -> bool` (`@orig_method: 0x005ABF0D`, `0x005AC2BB`)
  - Lưu ý: nếu `template_validator.is_valid()` thì gọi `bool(template_validator.call(tpl_name))` để kiểm tra template tồn tại; nếu trả `false` thì gọi `stop_emotion()` và trả `false`.
  - Lấy `emotion_path`: ưu tiên `"Character/%s_Emotion" % CharacterCatalog.get_char_code(effective_char_id)`.
  - Early-out: nếu đang `is_active()` và `(p_char_id, p_team_color, p_cat, p_anim_id)` đều khớp giá trị đã lưu → trả `true` mà KHÔNG tăng `play_count` / KHÔNG reset state. (Lưu ý `sub_5ABF0D` so sánh `p_char_id` đầu vào; giữ hành vi rõ ràng theo `code.c`).
- `func step_anim() -> int` (`@orig_method: 0x005ABBA5`)

### 2. `Client/sim/bomber/go_bomber.gd`
- Thêm `var emotion_actor: GOEmotionActor = null` (khởi tạo trong `_init`, reset/stop trong `reset_attrs()`).
- Thêm `var emotion_block_flag: bool = false` (tương ứng `this[2333]` trong `sub_594D4A`).
- `func play_emotion(p_cat: int, p_anim_id: int, p_loop: bool = false, p_char_id: int = -1, template_validator: Callable = Callable()) -> bool` (`@orig_method: 0x00595D7A`)
  - Nếu `p_char_id < 0`, dùng `char_id if char_id != 255 else avatar_char_id`.
- `func stop_emotion() -> void` (`@orig_method: 0x00594CB4`)
- `func is_emotion_active() -> bool` (`@orig_method: 0x00594CA9`)
- Trong `set_char_id_and_avatar(...)`: đồng bộ `emotion_actor.set_char_id(char_id)` và `emotion_actor.set_team_color(team_color)`.
- Trong `step_anim()`: nếu `emotion_actor != null and emotion_actor.is_active()`, gọi `emotion_actor.step_anim()` ngay TRƯỚC khi step `ship`.
- Gọi `stop_emotion()` khi:
  - `move_in_direction(...)` thực sự dịch chuyển `> 0` px.
  - `start_spring_jump(...)`.
  - `start_ship_mount(...)`, `start_ship_dismount(...)`, `finalize_ship_dismount()`.
  - `is_trapped` hoặc `is_dead` hoặc kích hoạt ghost cloak trong `step_anim()` / `reset_attrs()`.
- Trong `get_render_state()`: bổ sung các khóa:
  - `"emotion_active": bool` (nếu `is_mounted_ship` và đang active → gọi `stop_emotion()` trước? hoặc đảm bảo `false` và stop trong view; tốt nhất nếu `is_mounted_ship` thì không báo active)
  - `"emotion_template": String`
  - `"emotion_anim_index": int`
  - `"emotion_sound_path": String`

### 3. `Client/view/bomber/go_bomber_view.gd`
- Thêm `_emotion_static_sprite: Sprite2D` và `_emotion_adjust_sprite: Sprite2D` ngay tại Layer 4 (cùng `z_index = 0` với 13 slot `GOAvatar`).
- Khi `emotion_active` là `true` và `not _cur_is_mounted`:
  - Tra template bằng `catalog` (nhóm `emote` đã có sẵn trong `CatalogDB.TABLE_GROUPS`).
  - Nếu resolve được texture: hiển thị `_emotion_static_sprite` / `_emotion_adjust_sprite` (áp dụng `team_mat` cho adjust) và ẩn toàn bộ 13 slot `GOAvatar`.
  - Nếu không resolve được texture: ẩn sprite emotion và fallback vẽ 13 slot `GOAvatar`.
- Khi `emotion_active` là `false` hoặc `_cur_is_mounted`: ẩn 2 sprite emotion; nếu `_cur_is_mounted` thì đảm bảo gọi `bomber.stop_emotion()`.

### 4. `Client/tests/bomber/test_go_emotion_actor.gd` (`class_name TestGOEmotionActor extends RefCounted`)
- Phủ toàn bộ trường hợp trong `cases.json` (`remap_char_id`, `format_paths`, `repeat_count`, `step_return_0_or_1`, duplicate `play_emotion`, guard của `GOBomber.play_emotion`, cancel triggers, `get_render_state`, kiểm tra `GOBomberView` Layer 4).
- Đăng ký `TestGOEmotionActor.new()` vào `_bomber_suites()` trong `Client/tests/run_tests.gd`.

## Điều kiện xong
- Khớp mọi ví dụ trong `tasks/001_bomber_emotion_actor/cases.json`.
- Ghi địa chỉ hàm gốc phía trên mỗi hàm (`# @orig_method: 0x...`).
- Tra `assets_compact.txt` cho `emote/Character/C00..C11-Emotion*` và `fx/Wave/EmotionH046..H059`, điền đầy đủ bảng `ASSETS` trong `tasks/001_bomber_emotion_actor/RESULT.md`.
- Chỉ sửa đúng 6 file liệt kê ở trên. Không ghi "test đã qua".
