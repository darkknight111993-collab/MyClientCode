# RESULT: tasks/002_bomber_absorbed_item_draw

## Trạng thái
`XONG (chưa chạy test)`

## File đã sửa / tạo (đúng phạm vi 7 file)
1. `Client/sim/meta/avatar/go_char_decorator.gd` (sửa)
2. `Client/sim/meta/avatar/go_char_decorator_set.gd` (sửa)
3. `Client/sim/bomber/go_bomber.gd` (sửa)
4. `Client/view/bomber/go_bomber_view.gd` (sửa)
5. `Client/tests/bomber/test_bomber_absorbed_item_draw.gd` (tạo mới)
6. `Client/tests/run_tests.gd` (sửa — chỉ thêm `TestBomberAbsorbedItemDraw.new()` vào `_bomber_suites()`)
7. `tasks/002_bomber_absorbed_item_draw/RESULT.md` (tạo mới)

## Tóm tắt dò tay `cases.json`
- **`rdata_tables`**:
  - `ABSORB_ITEM_BEHIND_TABLE` (`byte_E2E8E8`, 4×9), `ABSORB_ITEM_TRANSLUCENT_TABLE` (`byte_E2E8C4`, 4×9), `ABSORB_ITEM_OFFSET_X_TABLE` (`dword_E2E810`, 4×9), `ABSORB_ITEM_SCALE_TABLE` (`dbl_E2E910`, 9), `HELD_ITEM_SCALE` (`dbl_C34088 = 0.55`), `HELD_ITEM_OFFSET_X = 12`, `HELD_ITEM_ALPHA = 153`: khớp từng phần tử với `cases.json`.
- **`draw_params_samples`**:
  - `(0, 0)` → `valid=true, behind=true, translucent=true, alpha=153, offset_x=12, scale=0.55`
  - `(0, 5)` → `valid=true, behind=false, translucent=true, alpha=153, offset_x=-8, scale=0.9`
  - `(0, 7)` → `valid=true, behind=false, translucent=false, alpha=255, offset_x=-16, scale=1.0`
  - `(1, 8)` → `valid=true, behind=true, translucent=true, alpha=153, offset_x=5, scale=1.0`
  - `(2, 8)` → `valid=true, behind=false, translucent=false, alpha=255, offset_x=27, scale=1.0`
  - `(4, 0)` và `(0, 9)` (cũng như chỉ số âm) → `valid=false`
  - `get_held_item_draw_params()` → `{offset_x: 12, offset_y: 0, scale: 0.55, alpha: 153}`
- **`start_absorbed_item_uc` (`0x00595F46`)**:
  - `flag_0_noop`: `emotion_block_flag = false` → trả `false`, giữ nguyên `absorbed_item_frame`, `absorbed_item_template`, `absorbed_item_active`.
  - `flag_1_sets_item`: `emotion_block_flag = true` → đặt `frame = 0`, `dir = clampi(p_dir, 0, 3)`, `template = p_template`, `active = not p_template.is_empty()`.
  - `flag_1_resets_frame`: `emotion_block_flag = true`, `initial_frame = 8` → reset `frame = 0`.
  - `step_anim()` (`0x005A63D6..0x005A6420`): tăng `absorbed_item_frame` mỗi tick khi `emotion_block_flag && absorbed_item_active`; tại tick `== 9` (`ABSORB_ITEM_CLEAR_FRAME`) clear item hút và xử lý `absorbed_item_pop_flag`.
- **`char_decorator_set` (`0x005AA2F4`..`0x005A9F3E`)**:
  - `MAX_SLOTS = 9`, `slots.size() == 9`, `enabled = true` mặc định.
  - `step_all()` trả `0` khi `enabled == false`, trả `4` khi `enabled == true` (và step các slot active).
  - `get_back_slots()` / `get_front_slots()` trả `[]` khi `enabled == false`; lọc theo `should_draw_back()` (`back_flag == 1`) và `should_draw_front()` (`back_flag == 0`) khi bật.
  - `set_all_pos(x, y)` và `set_all_dir_state(dir_state, force)` thao tác trên 9 slot.
  - Giữ nguyên tương thích ngược `decorators`, `add_decorator`, `update_for_bomber`.

## Giả định, chỗ chưa chắc, mâu thuẫn
1. **Tên gốc C++ của `this[2333]` (`sub_594D4A`)**: `unknown` (tái sử dụng `emotion_block_flag` từ task 001).
2. **Đơn giản hóa `sub_598F08` trong `code.c` vs `TASK.md`**: Trong `code.c` dòng 377–396, khi `queue_count > 0`, C gọi `sub_89C8C2` để pop ID item mới từ manager vào `this[2335]` rồi giảm `queue_count`. Theo `TASK.md` §3, bản port pure-sim đơn giản hóa: nếu `held_item_queue_count > 0` thì giảm `held_item_queue_count` (chưa pop `held_item_id` mới vì không có manager tương ứng ở `GOBomber`); khi `<= 0` thì đặt `held_item_id = -1`, `held_item_template = ""`.
3. **Thứ tự Painter's Order của Front CharDeco trong `go_bomber_view.gd`**: Trước đây `_front_deco_sprite` / `_front_deco_adj_sprite` nằm sau `_attached_fx_holder`. Đã chuyển lên giữa `Avatar/Emotion` và `Bubble` để khớp đúng `spec.md` §4 (Shadow → Held Item → Absorbed Back → Ship Back → Back CharDeco → Avatar/Emotion → Front CharDeco → Bubble → Shield → Curse/AttachedFX → Absorbed Front → Overhead → IDTag → Chat).
4. **Comment cũ trên `is_char_deco_behind_dir` / `get_char_deco_dir_offset`**: Đã bỏ ghi nhầm `byte_E2E8E8` / `dword_E2E810` và giữ nguyên toàn bộ hành vi cũ để không phá `TestGOAvatarCParity`.
5. **Alpha avatar (`avatar_alpha_override`)**: Áp dụng `Color(1.0, 1.0, 1.0, avatar_alpha_override / 255.0)` trực tiếp lên sprite 13 slot avatar và sprite emotion (`_emotion_static_sprite` / `_emotion_adjust_sprite`), tránh nhân đôi alpha lên `_held_item_sprite` / `_absorbed_item_*_sprite` vốn đã tự áp alpha `153/255` hoặc `255/255`.
6. **Chú thích `sub_59900F` (`get_outlined_sprite_frame`)**: `_resolve_field_item_visual()` thử `catalog.get_outlined_sprite_frame(item_tpl, 0, 0)` trước cho held item (tương ứng `sub_8D98E8`), sau đó fallback sang `get_frame_visual`, `get_default_visual`, `get_sprite_frame_direct`; nếu không có texture thì ẩn sprite gọn gàng.

## Cần lead cung cấp / kiểm tra
- Chạy bộ test headless Godot trên máy thật (gồm `TestBomberAbsorbedItemDraw`, `TestGOEmotionActor`, `TestGOAvatarCParity`, `TestInventoryAvatarPet`).
- Kiểm tra `MatchController` vẫn hoạt động bình thường với `GOCharDecoratorSet`.
- Xác nhận thực tế trên Google Drive các thư mục `fx/Item/*`, `charte/CharDeco/*`, `charte/CharDecoAdj/*`.
- Nếu muốn mô phỏng đầy đủ `sub_89C8C2` (pop ID item kế tiếp vào `held_item_id` khi `held_item_queue_count > 0`), cần Lead cung cấp class manager tương ứng của `this[2469]`.

## ASSETS
(Đã tra `assets_compact.txt`: tổng cộng `fx/Item/` = **556** mục, `charte/CharDeco/` = **663** mục, `charte/CharDecoAdj/` = **426** mục. Không mở được Google Drive từ sandbox nên đánh dấu `chưa xác nhận trên Drive`.)

| Đường dẫn trên Drive | Đích res:// | Hàm dùng | Trạng thái |
|---|---|---|---|
| `fx/Item/` (556 mục, vd. `fx/Item/Airship/`, `fx/Item/AIBattleReward/`, `fx/Item/AdvMotionBlur/`, `fx/Item/Alphabet_01/`, `fx/Item/Alphabet_02/`) | `res://assets/fx/Item/` (tra qua `CatalogDB`) | `GOBomberView._sync_held_item_sprite`, `GOBomberView._sync_absorbed_item_sprites` | chưa xác nhận trên Drive (đã thấy trong `assets_compact.txt`) |
| `charte/CharDeco/` (663 mục, vd. `charte/CharDeco/CharDeco_A0012/`, `charte/CharDeco/CharDeco_A0015{Down,Left,Right,Up}/`, `charte/CharDeco/CharDeco_A0016/`) | `res://assets/charte/CharDeco/` (tra qua `CatalogDB`) | `GOBomberView._sync_char_deco_sprites`, `GOCharDecoratorSet` | chưa xác nhận trên Drive (đã thấy trong `assets_compact.txt`) |
| `charte/CharDecoAdj/` (426 mục, vd. `charte/CharDecoAdj/CharDecoAdj_A0001{Down,Left,Right,Up}Layer{Adjust,Static}/`) | `res://assets/charte/CharDecoAdj/` (tra qua `CatalogDB`) | `GOBomberView._sync_char_deco_sprites` | chưa xác nhận trên Drive (đã thấy trong `assets_compact.txt`) |
