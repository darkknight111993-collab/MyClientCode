# Spec: `CGOEmotionActor` & pipeline `emote/` trên `CGOBomber`

> Nguồn đối chiếu: `AnalizeVNClient/ca_unpacked.exe` & `ca_unpacked.exe.i64` (IDA MCP), `bomber_tree_matrix.md` §2.3, Unicorn `traces/001_bomber_emotion_actor_expected.json`.

## 1. Cấu trúc & Khởi tạo (`CGOEmotionActor`)
- **Constructor `sub_5AB9A5` (`0x005AB9A5`) `[XÁC NHẬN]`**: Kế thừa `CGameObject` (`sub_58D298`, 144 B; tổng 200 B). Khởi tạo:
  - `char_id` (`+144`, `this[36]`) = `0`
  - `team_color` (`+156`, `this[39]`) = `0`
  - `category` (`+168`, `this[42]`) = `0`
  - `anim_id` (`+180`, `this[45]`) = `0`
  - `repeat_count` (`+192`, `this[48]`) = `0`
  - `sound_handle` (`+196`, `this[49]`) = `-1`
  - `is_valid` = `false` (chỉ bật khi bind template thành công trong `sub_5ABF0D`).
- **Nhúng trong `CGOBomber` (`sub_5A3F7D` @ `0x005A4354`) `[XÁC NHẬN]`**: `CGOBomber` nhúng trực tiếp `CGOEmotionActor` tại offset `+2420` (`this[605]`).

## 2. Accessor & Trạng thái
- **`sub_5ABA45` (`0x005ABA45`) `[XÁC NHẬN]`**: `set_char_id(v)` gán `+144`.
- **`sub_5ABA54` (`0x005ABA54`) `[XÁC NHẬN]`**: `set_team_color(v)` gán `+156`.
- **`sub_5ABA84` (`0x005ABA84`) `[XÁC NHẬN]`**: `is_active()` trả `true` khi và chỉ khi `is_valid != 0` VÀ có template sprite đã bind (`template_name != ""`).
- **`sub_5AB892` (`0x005AB892`) `[XÁC NHẬN]`**: `stop_emotion()` đặt `is_valid = false`, reset `m_nIndex` / `anim_index = 0` (`sub_58D517(this, 0)`, `this+13`) và `m_nCounter` / `anim_counter = 0` (`sub_58D4EA(this, 0)`, `this+16`) — đối chiếu `CGameObject::DebugDump` tại `ca_part1.c:329458-329487, 330323-330341` (`m_nDoNotRepeatFlag` là `this+4`).

## 3. Remap ID nhân vật & Định dạng tên template / âm thanh
- **`sub_970B60` (`0x00970B60`, `__stdcall int(int)`) `[XÁC NHẬN — Unicorn]`**:
  - `8 -> 8`, `9 -> 9`, `10 -> 4`, `11 -> 7`, `12 -> 6`, `13 -> 0`, `14 -> 5`, `15 -> 8`.
  - Tất cả giá trị khác (`< 8` hoặc `>= 16`): trả `-1` (`0xFFFFFFFF` dạng uint32).
- **`sub_9718F2` (`0x009718F2`) `[XÁC NHẬN]`**: Trả `true` khi `cat2_start <= char_id < cat2_start + cat2_count` (trong `CBomberAttr`: `10 <= char_id < 16`).
- **Remap guard trong `sub_5ABF0D` (`0x005ABF8C..0x005ABFB4`) `[XÁC NHẬN]`**:
  - CHỈ gọi `sub_970B60(char_id)` khi `sub_9718F2(char_id)` là `true` VÀ `(char_id == 12 || char_id == 13)`.
  - Nếu `sub_970B60` trả `-1`, giữ nguyên `char_id`.
  - Vì vậy `char_id = 12` → `6` (`C06`), `char_id = 13` → `0` (`C00`), còn `char_id = 10` giữ nguyên `10` (`C10`).
- **Định dạng tên template `sub_971E0B` (`0x00971E0B`) `[XÁC NHẬN]`**:
  - Ghép `"%s%c%03d"` từ `emotion_path` (`CBomberAttr + 412*char_id + 400`, dạng `"Character/<Code>_Emotion"`), `char(category + 65)` (`0->'A' .. 7->'H'`), `anim_id`.
  - Ví dụ: `char_id=0, cat=7, anim_id=46` → `"Character/C00_EmotionH046"`.
- **Định dạng đường dẫn âm thanh `sub_5ABF0D` (`0x005AC1B8..0x005AC264`) `[XÁC NHẬN]`**:
  - Tìm dấu `'_'` đầu tiên trong tên template, cắt phần sau `'_'` rồi ghép `"Wave/%s"`.
  - Ví dụ: `"Character/C00_EmotionH046"` → `"Wave/EmotionH046"` (file thực tế nằm ở `fx/Wave/Emotion*.ogg`, KHÔNG phải `emote/Wave/`).
  - Nếu `sound_handle != -1` thì dừng âm thanh cũ trước khi phát mới (chỉ phát khi tồn tại asset).

## 4. `play_emotion` (`sub_5ABF0D`, `sub_5AC2BB`, `sub_5AC39E`)
- **Early-out (`0x005ABF79`) `[XÁC NHẬN]`**: Nếu đang `is_active()` VÀ cả 4 trường `(char_id, team_color, category, anim_id)` trùng giá trị đang lưu → giữ nguyên, không restart animation/âm thanh (lưu ý: `sub_5ABF0D` so sánh `a2` trước remap).
- **Thiếu template (`0x005AC025`) `[XÁC NHẬN]`**: Nếu template không tồn tại trong `EmoTEObjectTable`/catalog → gọi `stop_emotion()` (`sub_5AB892`) và trả `false`.
- **Bind mới (`0x005AC032..0x005AC15E`) `[XÁC NHẬN]`**: Lưu `(effective_char_id, team_color, category, anim_id)`, bật `is_valid = true`, bind template, reset state về `0`.
- **`sub_5AC2BB` (`0x005AC2BB`) `[XÁC NHẬN]`**: Gọi `sub_5ABF0D`; nếu thất bại trả `0`, thành công thì gọi `sub_58D517(this, a6)` (đặt `m_nIndex` / `anim_index`, `this+13` theo `ca_part1.c:329481`) và trả `1`. *(Lưu ý: `GOEmotionActor.play_emotion` phía Godot giữ `loop_flag = p_loop` để tránh lệch frame trên sprite 1 frame.)*
- **`sub_5AC39E` (`0x005AC39E`) `[XÁC NHẬN]`**: Đọc `team_color` đã lưu (`+156`) rồi gọi `sub_5AC2BB`.

## 5. Thứ tự xử lý trong 1 tick & kết thúc animation
- **`CGOEmotionActor::StepAnim` (`sub_5ABBA5`, `0x005ABBA5`) `[XÁC NHẬN]`**:
  - Nếu `!is_active()` trả `0`.
  - Gọi `v = super.step_anim()` (`sub_58DF45`).
  - Nếu `v == 0` hoặc `v == 1`: gọi `set_valid(false)` ngay (bất kể `repeat_count`).
  - Nếu `v == 2` (`ANIM_FINISHED`):
    - Nếu `repeat_count > 0`: giảm `repeat_count -= 1` và giữ active (trả `v`).
    - Ngược lại (`repeat_count <= 0`): gọi `set_valid(false)` (trả `v`).
  - Nếu `v < 0`: giữ nguyên active và trả `v`.
- **Thứ tự trong `CGOBomber::StepAnim` (`sub_5A6244` @ `0x005A6781..0x005A67B4`) `[XÁC NHẬN]`**:
  - Nếu `emotion_actor.is_active()` → gọi `emotion_actor.step_anim()` ngay TRƯỚC khi step `ship` (`this + 2104`).

## 6. Kích hoạt, hủy & vẽ đè trong `CGOBomber`
- **`CGOBomber::PlayEmotion` (`sub_595D7A`, `0x00595D7A`) `[XÁC NHẬN]`**:
  - Từ chối và trả `false` nếu: đang cưỡi tàu (`is_mounted_ship`), HOẶC không ở trạng thái sống bình thường (`!is_normal_alive()`), HOẶC cờ `sub_594D4A(this) != 0` (`this[2333]`, tên gốc C++ `[UNKNOWN]`).
  - Nếu hợp lệ, gọi `emotion_actor.play_emotion(...)` (dùng `team_color` của bomber).
- **Wrapper `sub_594CA9` / `sub_594CB4` `[XÁC NHẬN]`**: `is_emotion_active()` và `stop_emotion()` ủy quyền sang `emotion_actor`.
- **Đồng bộ `char_id` / `team_color` (`ca_part1.c:348685-348686`) `[XÁC NHẬN]`**: Khi đặt nhân vật/màu đội trong `CGOBomber` (`set_char_id_and_avatar`), đồng bộ `emotion_actor.set_char_id(char_id)` và `emotion_actor.set_team_color(team_color)`.
- **Các điểm hủy `stop_emotion()` `[XÁC NHẬN]`**:
  - Khi di chuyển thực sự (`move_in_direction` dịch > 0 px, `sub_593737` / `ca_part1.c:334687`).
  - Khi bắt đầu nhảy lò xo (`start_spring_jump`, `0x00598B26`).
  - Khi bắt đầu lên tàu (`start_ship_mount`, `0x005992A0`), bắt đầu xuống tàu (`start_ship_dismount`, `0x0059F248`), hoàn tất xuống tàu (`finalize_ship_dismount`, `0x0059937D`).
  - Khi bị trói bóng nước / chết / kích hoạt ghost cloak (`sub_595C71`).
  - Trong lúc vẽ nếu đang cưỡi tàu (`0x005A700B` @ `0x005A7389`).
- **Vẽ đè tại Layer 4 của `CGOBomber::Draw` (`sub_5A700B` @ `0x005A7370..0x005A7393`, `sub_5A1A97`, `sub_5ABB87`) `[XÁC NHẬN]`**:
  - Nếu `emotion_actor.is_active()` VÀ `!is_mounted_ship` (và không bị trói / đang chuyển trạng thái tàu): vẽ `emotion_actor` (`LayerStatic` + `LayerAdjust` nhuộm màu đội HLS, áp dụng cùng quy tắc alpha ghost/dive/fade của bomber từ `sub_5A1A97`) **thay thế toàn bộ 13 slot `CGOAvatar`**.
  - Nếu `is_mounted_ship` khi `emotion_actor.is_active()`: gọi `stop_emotion()` và vẽ 13 slot `CGOAvatar` bình thường.
  - Khi `is_active()` nhưng asset sprite không tồn tại trên catalog trong `GOBomberView`, ẩn sprite emotion và quay về vẽ avatar bình thường để tránh nhân vật tàng hình.
