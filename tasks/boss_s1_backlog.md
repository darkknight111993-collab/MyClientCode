# Backlog: Boss Season 1 Parity Gaps (từ `boss_ref.mp4` + đối chiếu IDA)

| Task ID | Cơ chế | Địa chỉ IDA / Nguồn | Trạng thái | Ghi chú |
|---|---|---|---|---|
| `boss_s1_gagebar` | Thanh máu trên đầu Boss (`Monster/BM00_gagebar`, `82px`) & quái (`Monster/mon_gagebar`, `38px`) | `0x0075BD63`, `0x0075EF83`, `0x0075E08A`, `0x0075DD0D` | **Xong (7/7 PASS + ảnh)** | Đã implement & verify trực quan trên `monster03_gage_full.png` & `monster03_gage_anger.png`. |
| `boss_s1_say_bubble` | Bong bóng thoại `<Action name="say">` (`NPmst01*`, `NPmst03*`) | `ClientString/data.xml`, `chatPos` trong `script.xml` | **Xong (verify + ảnh)** | Đọc tiếng Việt gốc từ `ClientString/data.xml`, vẽ trên đầu NPC/Boss. |
| `boss_s1_stage_progression` | Chuyển màn `Monster01 → Monster02 → Monster03` + `MÀN 1/2 KẾT THÚC!!` + 5 rương thưởng | `RewardBox` (11 chuỗi ở `0xC35C87..0xC56B7C`, `0xE3E56D`), video `03:30` | Chưa làm spec | Cần trace packet/flow server-vs-client cho chuyển màn & 5 rương. |
| `boss_s1_boss_die_coin_shower` | Boss chết giữ animation `BM00_Die` + mưa 7 xu vàng (`CGOCoinEffect5`) | `sub_57F78C` (`GOMovingLucciEffect`), `0xC4DDBD` | **Xong (verify)** | Chưa có đoạn `BM00_Locking` server-side; đã nối mưa 7 xu vàng & chờ `BM00_Die` kết thúc trước khi kết trận. |
| `boss_s1_boss_play_anim` | Wire `BeforeAttack` / `Attack` / `Angry` (`states 11..18, 31`) | `0x0075B1F3`, `0x0075B230`, `0x0075B26D`, `0x0075B332` | **Xong (verify)** | Đã thêm `GONpcBasicMon.on_script_anim_event()` khớp vtable gốc. |
