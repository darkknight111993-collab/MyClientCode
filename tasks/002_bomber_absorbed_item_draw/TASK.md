# TASK 002: Port bảng vẽ item hút/cầm `CGOFieldItem` (`byte_E2E8E8`..) & tách `CGOCharDecoratorSet`

## Mục tiêu
Port chính xác 5 bảng `.rdata` và vòng đời vẽ item hút/cầm `CGOFieldItem` trong `CGOBomber::Draw` (`0x005A700B`, `0x0059900F`, `0x00595F46`, `0x005A63D6`), đồng thời hoàn thiện `GOCharDecorator` / `GOCharDecoratorSet` 9 slot theo C++ gốc (`0x005AA2F4`..`0x005A9F3E`) và gỡ comment gây nhầm tên bảng trên `is_char_deco_behind_dir` / `get_char_deco_dir_offset`.

## Class sẵn có (BẮT BUỘC tái sử dụng, KHÔNG tạo trùng)
- `GameObject` (`Client/sim/game_object.gd`)
- `GOAvatar` (`Client/sim/meta/avatar/go_avatar.gd`)
- `GOBomberBase` (`Client/sim/bomber/go_bomber_base.gd`), `GOCharacter` (`Client/sim/bomber/go_character.gd`), `GOBomber` (`Client/sim/bomber/go_bomber.gd`), `GOEmotionActor` (`Client/sim/bomber/go_emotion_actor.gd`)
- `GOCharDecorator` (`Client/sim/meta/avatar/go_char_decorator.gd`), `GOCharDecoratorFollower` (`Client/sim/meta/avatar/go_char_decorator_follower.gd`), `GOCharDecoratorSet` (`Client/sim/meta/avatar/go_char_decorator_set.gd`)
- `GOBomberView` (`Client/view/bomber/go_bomber_view.gd`), `CatalogDB` (`Client/view/catalog_db.gd`)

**KHÔNG tạo class sim mới.** Mở rộng trực tiếp các class sẵn có ở trên. Giữ nguyên tương thích ngược cho các caller hiện tại (`MatchController`, `TestInventoryAvatarPet`, `TestGOAvatarCParity`: giữ hoạt động `decorators`, `add_decorator`, `update_for_bomber`, `is_char_deco_behind_dir`, `get_char_deco_dir_offset`).

## Phạm vi file ĐƯỢC phép tạo/sửa (CHỈ 7 file, CẤM sửa file khác)
1. `Client/sim/meta/avatar/go_char_decorator.gd`
2. `Client/sim/meta/avatar/go_char_decorator_set.gd`
3. `Client/sim/bomber/go_bomber.gd`
4. `Client/view/bomber/go_bomber_view.gd`
5. `Client/tests/bomber/test_bomber_absorbed_item_draw.gd` (tạo mới)
6. `Client/tests/run_tests.gd` (CHỈ thêm `TestBomberAbsorbedItemDraw.new()` vào `_bomber_suites()`)
7. `tasks/002_bomber_absorbed_item_draw/RESULT.md` (tạo mới)

## Chữ ký hàm & hằng số GDScript bắt buộc

### 1. `Client/sim/meta/avatar/go_char_decorator.gd` (`GOCharDecorator`)
- Thêm thuộc tính: `var back_flag: int = 0`, `var dir_state: int = 0`.
- `func set_dir_state(p_dir: int, p_force: bool = false) -> void` (`@orig_method: 0x005A9B85`) — nếu `is_valid and not template_name.is_empty()` và `(p_force or dir_state != p_dir)`, cập nhật `dir_state = s32(p_dir)` và `set_state_and_reset(dir_state)`.
- `func should_draw_back() -> bool` (`@orig_method: 0x005A96B1`) — trả `is_valid and not template_name.is_empty() and back_flag == 1`.
- `func should_draw_front() -> bool` (`@orig_method: 0x005A9601`) — trả `is_valid and not template_name.is_empty() and back_flag == 0`.

### 2. `Client/sim/meta/avatar/go_char_decorator_set.gd` (`GOCharDecoratorSet`)
- `const MAX_SLOTS: int = 9`
- `var enabled: bool = true`
- `var slots: Array[GOCharDecorator] = []` (resize 9 phần tử trong `_init`, khởi tạo `null` hoặc slot hợp lệ; giữ `decorators` và `add_decorator` tương thích ngược!)
- `func set_slot(slot_idx: int, deco: GOCharDecorator) -> void` (chỉ nhận `0 <= slot_idx < MAX_SLOTS`)
- `func clear_slot(slot_idx: int) -> void`
- `func set_all_pos(x: int, y: int) -> void` (`@orig_method: 0x005A941E`)
- `func set_all_dir_state(dir_state: int, force: bool = false) -> void` (`@orig_method: 0x005A9C8B`)
- `func step_all() -> int` (`@orig_method: 0x005A9F3E`) — trả `0` nếu `not enabled`, ngược lại step tất cả slot active và trả `4`.
- `func get_back_slots() -> Array[GOCharDecorator]` (`@orig_method: 0x005A9BE6`) — trả `[]` nếu `not enabled`.
- `func get_front_slots() -> Array[GOCharDecorator]` (`@orig_method: 0x005A9CCC`) — trả `[]` nếu `not enabled`.

### 3. `Client/sim/bomber/go_bomber.gd` (`GOBomber`)
- Hằng số chính xác từ `.rdata` (`AnalizeVNClient/ca_unpacked.exe`):
  - `const ABSORB_ITEM_MAX_FRAME: int = 8`
  - `const ABSORB_ITEM_CLEAR_FRAME: int = 9`
  - `const HELD_ITEM_SCALE: float = 0.55`
  - `const HELD_ITEM_OFFSET_X: int = 12`
  - `const HELD_ITEM_ALPHA: int = 153`
  - `const ABSORB_ITEM_BEHIND_TABLE: Array = [[1, 1, 1, 1, 1, 0, 0, 0, 0], [1, 1, 1, 1, 1, 1, 1, 1, 1], [1, 1, 1, 1, 1, 0, 0, 0, 0], [1, 1, 1, 1, 1, 0, 0, 0, 0]]`
  - `const ABSORB_ITEM_TRANSLUCENT_TABLE: Array = [[1, 1, 1, 1, 1, 1, 1, 0, 0], [1, 1, 1, 1, 1, 1, 1, 1, 1], [1, 1, 1, 1, 1, 1, 1, 0, 0], [1, 1, 1, 1, 1, 1, 1, 0, 0]]`
  - `const ABSORB_ITEM_OFFSET_X_TABLE: Array = [[12, 12, 12, 5, 5, -8, -8, -16, -16], [12, 12, 12, 10, 10, 7, 7, 5, 5], [12, 12, 12, 13, 13, 20, 20, 27, 27], [12, 12, 12, 10, 10, 7, 7, 5, 5]]`
  - `const ABSORB_ITEM_SCALE_TABLE: Array[float] = [0.55, 0.55, 0.55, 0.65, 0.65, 0.9, 0.9, 1.0, 1.0]`
- Thuộc tính mới: `char_decorator_set: GOCharDecoratorSet = null`, `held_item_id: int = -1`, `held_item_template: String = ""`, `held_item_queue_count: int = 0`, `absorbed_item_active: bool = false`, `absorbed_item_template: String = ""`, `absorbed_item_dir: int = 0`, `absorbed_item_frame: int = 0`, `absorbed_item_pop_flag: bool = false` (khởi tạo trong `_init`, reset trong `reset_attrs()`).
- Hàm:
  - `static func get_absorbed_item_draw_params(p_dir: int, p_frame: int) -> Dictionary` — trả `{"valid": false}` nếu ngoài biên (`p_dir < 0 or p_dir > 3 or p_frame < 0 or p_frame > 8`); ngược lại trả `{"valid": true, "behind": bool, "translucent": bool, "alpha": int (153/255), "offset_x": int, "scale": float}`.
  - `static func get_held_item_draw_params() -> Dictionary` — trả `{"offset_x": 12, "offset_y": 0, "scale": 0.55, "alpha": 153}`.
  - `func start_absorbed_field_item(p_template: String, p_dir: int) -> bool` (`@orig_method: 0x00595F46`) — nếu `not emotion_block_flag` trả `false` và KHÔNG sửa `absorbed_item_frame` / `absorbed_item_template` / `absorbed_item_active`; ngược lại đặt `absorbed_item_frame = 0`, `absorbed_item_dir = clampi(p_dir, 0, 3)`, `absorbed_item_template = p_template`, `absorbed_item_active = not p_template.is_empty()`, trả `absorbed_item_active`.
  - `func clear_absorbed_field_item() -> void`
  - Trong `step_anim()` (`0x005A63D6..0x005A6420`): nếu `emotion_block_flag and absorbed_item_active`, tăng `absorbed_item_frame += 1`; khi `== ABSORB_ITEM_CLEAR_FRAME` (`9`), gọi `clear_absorbed_field_item()` và nếu `absorbed_item_pop_flag`: giảm `held_item_queue_count` nếu `> 0`, ngược lại đặt `held_item_id = -1`, `held_item_template = ""`. Step `char_decorator_set` nếu `char_decorator_set != null`.
  - Trong `get_render_state()`: bổ sung khóa `"held_item_draw"`, `"absorbed_item_draw"`, `"char_deco_back_slots"`, `"char_deco_front_slots"`, `"avatar_alpha_override": (153 if emotion_block_flag else 255)`.
  - Sửa comment trên `is_char_deco_behind_dir` và `get_char_deco_dir_offset` để không ghi nhầm là `byte_E2E8E8` / `dword_E2E810` (GIỮ NGUYÊN hành vi để không phá caller/test cũ).

### 4. `Client/view/bomber/go_bomber_view.gd` (`GOBomberView`)
- Thêm `_held_item_sprite: Sprite2D`, `_absorbed_item_back_sprite: Sprite2D`, `_absorbed_item_front_sprite: Sprite2D` (tất cả `z_index = 0`) đúng thứ tự Painter's Order trong `spec.md` §4:
  - Shadow -> Held Item -> Absorbed Item Back -> Ship Back -> Back CharDeco -> 13-slot Avatar / Emotion -> Front CharDeco -> Bubble -> Shield -> Curse/AttachedFX -> Absorbed Item Front -> Overhead -> IDTag -> Chat.
- Áp dụng `avatar_alpha_override` (`153 / 255.0`) lên alpha khi `emotion_block_flag` bật.
- Khi thiếu texture cho held/absorbed item: ẩn sprite gọn gàng, không vẽ giả.

### 5. `Client/tests/bomber/test_bomber_absorbed_item_draw.gd` (`TestBomberAbsorbedItemDraw`)
- Phủ toàn bộ bảng và case trong `cases.json` (4x9 của 3 bảng, 9 phần tử scale, held item scale `0.55`, guard `emotion_block_flag` của `start_absorbed_field_item`, clear tại tick `== 9`, pop queue, `GOCharDecorator` / `GOCharDecoratorSet` 9 slot + `enabled`, painter's order của 3 sprite mới trong `GOBomberView`).
- Đăng ký `TestBomberAbsorbedItemDraw.new()` vào `_bomber_suites()` trong `Client/tests/run_tests.gd`.

## Điều kiện xong
- Khớp 100% `tasks/002_bomber_absorbed_item_draw/cases.json`.
- Ghi `# @orig_method: 0x...` phía trên mỗi hàm.
- Tra `assets_compact.txt` cho `fx/Item/*` và `charte/CharDeco/*` liên quan, điền bảng `ASSETS` trong `tasks/002_bomber_absorbed_item_draw/RESULT.md`.
- Chỉ sửa đúng 7 file liệt kê ở trên. Không ghi "test đã qua".
