# Spec: Boss & Monster Season 1 Overhead Gagebar (`Monster/BM00_gagebar`, `Monster/mon_gagebar`)

## Hàm gốc (IDA `AnalizeVNClient/ca_unpacked.exe.i64`)
- `0x0075BD63` `CGONpcAttackMon::InitFromScriptInfo` (`sub_75BD63`) — khởi tạo thanh máu Boss.
- `0x0075EF83` `CGONpcBasicMon::InitFromScriptInfo` (`sub_75EF83`) — khởi tạo thanh máu quái thường.
- `0x0075E08A` `CGONpcBasicMon::ShouldDrawGageBar` (`sub_75E08A`, vtable `+380`) — điều kiện hiển thị.
- `0x0075DD0D` `CGONpcBasicMon::DrawGageBar` (`sub_75DD0D`) — tính vị trí, độ dài thanh máu, màu (frame).

## Hằng số & Asset [XÁC NHẬN]
- Boss (`CGONpcAttackMon`, `0x0075BD63`):
  - `gage_bar_width = 82` (`this + 280`, `+0x460`).
  - `gage_bar_sprite = "Monster/BM00_gagebar"` (`this[276]`, `+0x450`, string `0xC5B88C`).
  - Frame trong `Client/Assets/fx/Monster/BM00_gagebar/sprite.json`:
    - Frame `0`: `86×11` (khung nền).
    - Frame `1`: `1×7` (dải máu khi `hp <= anger_hp`, chế độ anger).
    - Frame `2`: `1×7` (dải máu bình thường khi `hp > anger_hp`).
  - Offset popup sát thương trên Boss: `(0, -177)` (cả thường lẫn crit).
- Quái thường (`CGONpcBasicMon`, `0x0075EF83`):
  - `gage_bar_width = 38` (`this + 280`, `+0x460`).
  - `gage_bar_sprite = "Monster/mon_gagebar"` (`this[276]`, `+0x450`, string `0xC5BB18`).
  - Offset popup sát thương: thường `(0, -61)`, crit `(0, -60)`.
- `Monster03/script.xml` (Boss `bossMon1`): `life="Max=20,Anger=6,gageBar=1"`, `gagebarpos="19,181"`.

## Điều kiện hiển thị (`0x0075E08A`) [XÁC NHẬN]
Thanh máu chỉ vẽ khi TẤT CẢ đều đúng:
1. `state != 1` (không đang ở trạng thái `01 Die`).
2. `gage_bar != 0` (`this + 286`).
3. `gage_bar_sprite` đã load khác rỗng (`this[276] != 0`).
4. `hp > 0` (`this + 270`).

## Vị trí & Thứ tự vẽ (`0x0075DD0D`, nhánh non-RPG `sub_8DAF28() == 0`) [XÁC NHẬN]
1. Anchor nền `bg_pos`:
   - `this[64] == 1`: `(pos_x + gage_bar_pos.x, pos_y)` — [UNKNOWN] cần đối chiếu nhánh `this[64] == 1` trong thực tế (`Monster03` dùng `else`).
   - Mặc định (`else`): `bg_pos = (pos_x - gage_bar_pos.x, pos_y - gage_bar_pos.y)` (`sub_A215C0`).
2. Vẽ frame `0` (khung `86×11`) tại `(bg_x, bg_y)`.
3. Tính số pixel máu (`0x75DE72..0x75DEDB`):
   - `fill_px = int((double(hp) / double(max_hp)) * double(gage_bar_width))` (`sub_9DC010` = cắt phần nguyên `_ftol2_sse`).
   - Nếu `fill_px > gage_bar_width` hoặc `hp == max_hp`: gán `fill_px = gage_bar_width`.
   - Nếu `fill_px <= 0`: không vẽ dải máu.
4. Chọn frame dải máu (`0x75DEFF..0x75DF09`):
   - `fill_frame = 2` nếu `hp > anger_hp` (`setnle cl; inc ecx`).
   - `fill_frame = 1` nếu `hp <= anger_hp`.
5. Vẽ `fill_px` lát `1×7` tại `(bg_x + 2 + i, bg_y + 2)` với `i = 0..fill_px - 1` (`0x75DEE4: add edi, 2; 0x75DEE7: add ebx, 2`).

## Khác biệt cần chú ý [XÁC NHẬN]
- Boss Season 1 (`MODE_MONSTER`, `Monster03`, ...) dùng thanh máu trên đầu `Monster/BM00_gagebar`, KHÔNG dùng HUD đỉnh màn hình `MonSeasonBossHP` (đó là của Season 2 `MODE_MONSTER_SEASON2`).
