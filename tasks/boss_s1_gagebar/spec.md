# Spec: Boss & Monster Season 1 Overhead Gagebar (`Monster/BM00_gagebar`, `Monster/mon_gagebar`)

Xem bản gốc tại `specs/boss_s1_gagebar.md`.

## Tóm tắt luật [XÁC NHẬN — IDA `0x0075BD63`, `0x0075EF83`, `0x0075E08A`, `0x0075DD0D`]
- Hiển thị khi: `state != 1 && gage_bar && !sprite.is_empty() && hp > 0`.
- Boss (`CGONpcAttackMon`): `width = 82`, `sprite = "Monster/BM00_gagebar"`.
- Quái thường (`CGONpcBasicMon`): `width = 38`, `sprite = "Monster/mon_gagebar"`.
- Vị trí nền: `bg = (pos_x - gage_bar_pos.x, pos_y - gage_bar_pos.y)` (nhánh non-RPG mặc định).
- Vị trí fill: `(bg_x + 2, bg_y + 2)`.
- `fill_px = int((double(hp) / double(max_hp)) * double(width))`, clamp `= width` khi `fill_px > width || hp == max_hp`.
- `fill_frame = 2` khi `hp > anger_hp`, `1` khi `hp <= anger_hp`.
