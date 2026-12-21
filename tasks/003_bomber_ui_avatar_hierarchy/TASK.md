# TASK 003: Sửa kế thừa 3 lớp UI Bomber (`GODisplayBomber`, `GONaviBomber`, `GOCAHeroDlgBomber`)

## Mục tiêu
Chuyển 3 lớp UI Bomber từ `extends GameObject` sang **`extends GOAvatar`** đúng theo C++ gốc (`sub_44ECDE`, `sub_451FCE`, `sub_41DDFE`), nhúng `GOCharDecoratorSet` cho cả 3 lớp và nhúng `GOEmotionActor` cho `GOCAHeroDlgBomber`.

## Class sẵn có (BẮT BUỘC tái sử dụng, KHÔNG tạo class mới trùng)
- `GameObject` (`Client/sim/game_object.gd`)
- `GOAvatar` (`Client/sim/meta/avatar/go_avatar.gd`)
- `GOCharDecorator` (`Client/sim/meta/avatar/go_char_decorator.gd`)
- `GOCharDecoratorFollower` (`Client/sim/meta/avatar/go_char_decorator_follower.gd`)
- `GOCharDecoratorSet` (`Client/sim/meta/avatar/go_char_decorator_set.gd`)
- `GOEmotionActor` (`Client/sim/bomber/go_emotion_actor.gd`)
- `CharacterCatalog`, `GameplayEnums`

**KHÔNG tạo class sim mới.** Giữ tương thích ngược 100% với `TestBombModesAndBombers` (`disp.equip_decorator(1, 1001)`, `disp.decorator_ids.has(1001)`, `hero_dlg.hero_slot_index == -2`, `navi != null`, `update(delta_ms)`, `dispose()`, `play_emotion(int)`, `show_chat_balloon()`).

## Phạm vi file ĐƯỢC phép tạo/sửa (CHỈ 6 file, CẤM sửa file khác)
1. `Client/sim/bomb/go_display_bomber.gd`
2. `Client/sim/bomb/go_navi_bomber.gd`
3. `Client/sim/bomb/goca_hero_dlg_bomber.gd`
4. `Client/tests/bomber/test_bomber_ui_avatar_hierarchy.gd` (tạo mới)
5. `Client/tests/run_tests.gd` (CHỈ thêm `TestBomberUIAvatarHierarchy.new()` vào `_bomber_suites()`)
6. `tasks/003_bomber_ui_avatar_hierarchy/RESULT.md` (tạo mới)

## Chữ ký hàm GDScript bắt buộc

### 1. `Client/sim/bomb/go_display_bomber.gd` (`extends GOAvatar`)
- `var char_decorator_set: GOCharDecoratorSet = null` (khởi tạo trong `_init` cùng `super._init()`).
- `func step_anim() -> int` (`@orig_method: 0x0044ED9A`): gọi `char_decorator_set.step_all()` rồi `return super.step_anim()`.
- `func get_draw_order() -> Array[String]` (`@orig_method: 0x0044ED5A`): trả `["shadow", "deco_back", "avatar", "deco_front"]`.
- Giữ nguyên `avatar_character_id`, `avatar_color_id`, `equipped_items`, `decorator_ids`, `motion_id`, `direction`, `frame_index`, `anim_elapsed_ms`, `set_avatar()`, `equip_decorator()`, `clear_decorator()`, `set_motion()`, `update()`, `dispose()`. (Trong `set_avatar`, đồng bộ `avatar_char_id`/`avatar_color_id`.)

### 2. `Client/sim/bomb/go_navi_bomber.gd` (`extends GOAvatar`)
- `var char_decorator_set: GOCharDecoratorSet = null`
- `var nav_step_index: int = 0` (`this[803]`)
- `var nav_step_width: int = 0` (`this[804]`)
- `var navi_flag: int = 0` (`+3220`, `[UNKNOWN]`)
- `func set_pos(x: int, y: int) -> void` (`@orig_method: 0x00452076`): `super.set_pos(x, y)` rồi `char_decorator_set.set_all_pos(x, y)`.
- `func set_navi_move_state(mode: int) -> int` (`@orig_method: 0x00452137`): `0 -> 14`, `1 -> 22`, khác -> giữ `state`; cập nhật `set_state_and_reset(target)` nếu đổi; trả `target`.
- `func is_navi_walking() -> bool` (`@orig_method: 0x00452177`): trả `state == 22`.
- `func step_anim() -> int` (`@orig_method: 0x004520D8`): tính `target_x = nav_step_index * nav_step_width + 18`; nếu `pos_x < target_x` thì `set_pos(pos_x + 1, pos_y)` và `moving = 1`, ngược lại `moving = 0`; nếu `int(is_navi_walking()) != moving` thì `set_navi_move_state(moving)`; gọi `char_decorator_set.step_all()` rồi `return super.step_anim()`.
- Giữ nguyên `decorator_ids`, `navi_state`, `target_tile`, `anim_elapsed_ms`, `set_navi_target()`, `update()`, `dispose()`.

### 3. `Client/sim/bomb/goca_hero_dlg_bomber.gd` (`extends GOAvatar`)
- `var char_decorator_set: GOCharDecoratorSet = null`
- `var emotion_actor: GOEmotionActor = null` (trong `_init`, khởi tạo và gọi `emotion_actor.stop_emotion()`).
- `var chat_balloon_pos: Vector2i = Vector2i.ZERO`
- Giữ `hero_slot_index: int = DEFAULT_HERO_SLOT` (`-2`, dùng chung với `this[853]` / `get_hero_dir()`).
- `func set_pos(x: int, y: int) -> void` (`@orig_method: 0x0041E09E`): `super.set_pos(x, y)`, `char_decorator_set.set_all_pos(x, y)`, `chat_balloon_pos = Vector2i(x + 20, y - 80)`, `emotion_actor.set_pos(x, y)`, `stop_emotion()`.
- `func set_action(action: int, p_dir: int = -1) -> int` (`@orig_method: 0x0041DF68` — **DÙNG `+12 / +16 / +20 / 24`, KHÔNG dùng `+3/+4/+5`!**):
  - Nếu `p_dir != -1`: `hero_slot_index = p_dir` và `char_decorator_set.set_all_dir_state(p_dir, true)`.
  - `0 -> 24`, `1 -> hero_slot_index + 12`, `2 -> hero_slot_index + 20`, `4 -> hero_slot_index + 16`, khác -> giữ nguyên `state`.
  - Nếu `state != target`: gọi `set_state_and_reset(target)`. Trả `target`.
- `func get_action_type() -> int` (`@orig_method: 0x0041DFE5`): `16..19 -> 4`, `20..23 -> 2`, `24 -> 0`, còn lại `1`.
- `func get_hero_dir() -> int` (`@orig_method: 0x0041E016`): trả `hero_slot_index`.
- `func stop_emotion() -> void` (`@orig_method: 0x0041E02D`): gọi `emotion_actor.stop_emotion()`.
- `func get_draw_order() -> Array[String]` (`@orig_method: 0x0041DEE1`): nếu `emotion_actor != null and emotion_actor.is_active()` trả `["emotion", "chat_balloon"]`, else `["deco_back", "avatar", "deco_front", "chat_balloon"]`.
- `func step_anim() -> int` (`@orig_method: 0x0041E0EE`): theo đúng `spec.md` §4 (step emotion nếu active, step `char_decorator_set`, `v2 = super.step_anim()`, xử lý `act == 0` và `act == 4 && v2 == 2`).
- Giữ nguyên `play_emotion(new_emotion_id)`, `show_chat_balloon(text, duration_ms)`, `update(delta_ms)`, `dispose()`.

### 4. `Client/tests/bomber/test_bomber_ui_avatar_hierarchy.gd` (`TestBomberUIAvatarHierarchy`)
- Phủ toàn bộ 26 case Unicorn trong `cases.json` + kiểm tra kế thừa `is GOAvatar`, `char_decorator_set != null`, `emotion_actor != null` trên `GOCAHeroDlgBomber`, `set_pos` đồng bộ `deco`/`chat_balloon_pos`/`stop_emotion`, `step_anim` của cả 3 lớp, `get_draw_order()`.
- Đăng ký `TestBomberUIAvatarHierarchy.new()` vào `_bomber_suites()` trong `Client/tests/run_tests.gd`.

## Điều kiện xong
- Khớp 100% `tasks/003_bomber_ui_avatar_hierarchy/cases.json`.
- Ghi `# @orig_method: 0x...` phía trên mỗi hàm.
- Tra `assets_compact.txt` cho `fx/BnbNavi/`, `fx/CAHero/`, `fx/Character/`, `charte/AvatarDeco/`, `charte/CharDeco/`, `emote/Character/`, điền bảng `ASSETS` trong `tasks/003_bomber_ui_avatar_hierarchy/RESULT.md`.
- Chỉ sửa đúng 6 file liệt kê ở trên. Không ghi "test đã qua".
