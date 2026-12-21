# Spec: Item hút/cầm `CGOFieldItem` (`byte_E2E8E8`..) & tách `CGOCharDecoratorSet`

> Nguồn đối chiếu: `AnalizeVNClient/ca_unpacked.exe` & `ca_unpacked.exe.i64` (IDA MCP + `pefile`), `bomber_tree_matrix.md` §2.2 & §4.2, Unicorn `traces/002_sub_595F46_expected.json`, `.rdata` `traces/002_bomber_absorbed_item_expected.json`.

## 1. Các bảng `.rdata` cho item đang hút (`CGOFieldItem`)
- **Chỉ số bảng:** `index = frame + 9 * dir`, với `dir ∈ [0..3]`, `frame ∈ [0..8]`. Ngoài khoảng trả `valid = false`. `[XÁC NHẬN — pe:ca_unpacked.exe@.rdata]`
- **`byte_E2E8E8` (`0x00E2E8E8`, `4x9` uint8) `[XÁC NHẬN]`**: `1` = vẽ sau thân (`Draw` @ `0x005A71B0..0x005A72AA`), `0` = vẽ trước thân (`Draw` @ `0x005A7544..0x005A763E`):
  - `dir 0`: `[1, 1, 1, 1, 1, 0, 0, 0, 0]`
  - `dir 1`: `[1, 1, 1, 1, 1, 1, 1, 1, 1]`
  - `dir 2`: `[1, 1, 1, 1, 1, 0, 0, 0, 0]`
  - `dir 3`: `[1, 1, 1, 1, 1, 0, 0, 0, 0]`
- **`byte_E2E8C4` (`0x00E2E8C4`, `4x9` uint8) `[XÁC NHẬN]`**: `1` = `sub_A270D0` bán trong suốt (`alpha = 153`), `0` = `sub_A270C0` đặc (`alpha = 255`):
  - `dir 0`: `[1, 1, 1, 1, 1, 1, 1, 0, 0]`
  - `dir 1`: `[1, 1, 1, 1, 1, 1, 1, 1, 1]`
  - `dir 2`: `[1, 1, 1, 1, 1, 1, 1, 0, 0]`
  - `dir 3`: `[1, 1, 1, 1, 1, 1, 1, 0, 0]`
- **`dword_E2E810` (`0x00E2E810`, `4x9` signed int32) `[XÁC NHẬN]`**: Độ lệch X (px) cộng vào `pos_x`:
  - `dir 0`: `[12, 12, 12, 5, 5, -8, -8, -16, -16]`
  - `dir 1`: `[12, 12, 12, 10, 10, 7, 7, 5, 5]`
  - `dir 2`: `[12, 12, 12, 13, 13, 20, 20, 27, 27]`
  - `dir 3`: `[12, 12, 12, 10, 10, 7, 7, 5, 5]`
- **`dbl_E2E910` (`0x00E2E910`, `double[9]`) `[XÁC NHẬN]`**: Tỉ lệ scale W/H theo frame `0..8`:
  - `[0.55, 0.55, 0.55, 0.65, 0.65, 0.9, 0.9, 1.0, 1.0]`
- **`dbl_C34088` (`0x00C34088`, `double`) `[XÁC NHẬN]`**: `0.55` (scale của item đang cầm `this[2335]` trong `sub_59900F`, vẽ tại `(pos_x + 12, pos_y)` qua `sub_A270D0` với `alpha = 153`).
- **Lưu ý lệch hiện tại trong Godot:** `Client/sim/bomber/go_bomber.gd` trước đây mượn tên `byte_E2E8E8` / `dword_E2E810` cho comment của `is_char_deco_behind_dir` / `get_char_deco_dir_offset`. Hai bảng đó trong C++ gốc dành riêng cho **`CGOFieldItem` đang hút**, không phải `CharDeco`.

## 2. Vòng đời item hút & item cầm trong `CGOBomber`
- **Tên gốc C++ của `this[2333]` (`sub_594D4A`) `[UNKNOWN]`**: Map sang `emotion_block_flag: bool` đã có sẵn ở task `001`.
- **`sub_595F46` (`0x00595F46`) `[XÁC NHẬN — Unicorn]`**:
  - Nếu `sub_594D4A(this) == 0`: no-op, KHÔNG ghi đè `this[2473]` hay `this[2474]`.
  - Nếu `sub_594D4A(this) != 0`: đặt `frame = 0` (`this[2473]`) và gán `item` (`this[2474]`).
- **`CGOBomber::StepAnim` (`sub_5A6244` @ `0x005A63D6..0x005A6420`) `[XÁC NHẬN]`**:
  - Trong 1 tick, nếu `emotion_block_flag` (`sub_594D4A`) bật và có `absorbed_item`:
    - Tăng `absorbed_item_frame += 1`.
    - Khi `absorbed_item_frame == 9` (`ABSORB_ITEM_CLEAR_FRAME`): gọi clear (`absorbed_item_active = false`, `absorbed_item_template = ""`, `absorbed_item_frame = 0`). Nếu `absorbed_item_pop_flag` (`this[2336]`, `sub_594DAF`) bật: gọi pop hàng đợi item cầm (`sub_598F08`: nếu `held_item_queue_count > 0` giảm đi 1, ngược lại đặt `held_item_id = -1`).
- **Alpha avatar khi `sub_594D4A(this) != 0` (`sub_5A15BF` @ `0x005A1789`) `[XÁC NHẬN]`**: Avatar vẽ với alpha `153` (`153/255`).

## 3. `CGOCharDecorator` & `CGOCharDecoratorSet` (9 slot, tách khỏi `byte_E2E8E8`)
- **`CGOCharDecoratorSet` (`sub_5AA2F4`, `0x005AA2F4`) `[XÁC NHẬN]`**:
  - Chứa đúng `9` slot `CGOCharDecoratorFollower` (`sub_5AA26B`, stride `212 B`), cờ `enabled` (`+1916`) khởi tạo `true` (`1`).
- **`sub_5A941E` (`0x005A941E`) `[XÁC NHẬN]`**: Gán vị trí `(x, y)` cho cả 9 slot.
- **`sub_5A9C8B` (`0x005A9C8B`) `[XÁC NHẬN]`**: Gán `dir_state` cho các slot đang active (`is_valid && template_name != ""`) khi `force == true` hoặc `slot.dir_state != dir_state`.
- **`sub_5A96B1` (`0x005A96B1`) & `sub_5A9601` (`0x005A9601`) `[XÁC NHẬN]`**:
  - `should_draw_back()` (`sub_5A96B1`): `is_valid && template_name != "" && back_flag == 1`.
  - `should_draw_front()` (`sub_5A9601`): `is_valid && template_name != "" && back_flag == 0`.
- **`sub_5A9BE6` (`DrawBack`) & `sub_5A9CCC` (`DrawFront`) `[XÁC NHẬN]`**: Nếu `!enabled` trả `[]`. Ngược lại duyệt 9 slot và trả về danh sách các slot thỏa `should_draw_back()` / `should_draw_front()`.
- **`sub_5A9F3E` (`StepAnim`) `[XÁC NHẬN]`**: Nếu `!enabled` trả `0`. Ngược lại step từng slot active và trả `4`.

## 4. Thứ tự vẽ Painter's Order trong `CGOBomber::Draw` (`sub_5A700B`, tất cả child `z_index = 0`) `[XÁC NHẬN]`
1. Shadow (`_shadow_sprite`)
2. Held item (`_held_item_sprite`, từ `sub_59900F` @ `0x005A7112` khi `emotion_block_flag && held_item_template != ""`)
3. Absorbed item behind (`_absorbed_item_back_sprite`, khi `behind == true` @ `0x005A71B0`)
4. Ship back (`_ship_back_sprite`)
5. Back CharDeco (`_back_deco_sprite`, `_back_deco_adj_sprite` — giữ tương thích `sub_5A15BF` @ `0x005A1A74`)
6. 13-slot `GOAvatar` / `GOEmotionActor` (áp dụng `avatar_alpha_override = 153/255` khi `emotion_block_flag`)
7. Front CharDeco (`_front_deco_sprite`, `_front_deco_adj_sprite` — `sub_5A15BF` @ `0x005A1A8C`)
8. Bubble (`_bubble_sprite`, `_bubble_help_sprite`)
9. Shield (`_shield_sprite`)
10. Curse & attached FX (`_curse_sprite`, `_attached_fx_holder`)
11. Absorbed item front (`_absorbed_item_front_sprite`, khi `behind == false` @ `0x005A7544`)
12. Overhead icon / mode overlay / boss gauge / indicator
13. ID tag & chat balloon
