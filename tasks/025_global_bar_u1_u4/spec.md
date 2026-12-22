# Spec: Giải `U1–U4` cho `CGlobalButtonDlg` & `CGlobalButtonMenuDlg`

> Nguồn chuẩn: `AnalizeVNClient/ca_unpacked.exe.i64` (assembly x86 + Hex-Rays), đối chiếu `ca_part1.c` và `global_bar_matrix.md`.
> Mọi luật dưới đây đều gắn nhãn `[XÁC NHẬN]` từ assembly đã đọc trực tiếp.

---

## 1. `U1` — Giá trị trả về `v5` của `sub_5E1C29` (`0x005E1C29`) và tọa độ 9 nút giữa

### Luật tính `v5` (`[XÁC NHẬN]`)
- **`0x005E1F07`**: Khởi tạo `var_30 = 0`.
- **`0x005E1F0B..0x005E1F25`**: Nếu `sub_40176C(8) != 0 || sub_40176C(0x2E) == 0` (chuẩn VN: cả hai đều `0`), bỏ qua `6003` (`BtSquare`) và `6004` (`BtLobby`), nhảy tới `0x005E2121`.
  - *(Nhánh non-VN khi `sub_40176C(8) == 0 && sub_40176C(0x2E) != 0`: tạo `6003`/`6004` ở `x = 222` (`0xDE`).)*
- **`0x005E210F..0x005E2146`**: Nếu `sub_8DAF28()` (`ch130`) != 0 thì `var_30 = 0`; ngược lại `var_30 = 84` (`0x54`) **chỉ khi đi qua nhánh `0x005E210F`** (bị bỏ qua ở VN). `6005 BtUserMarket` luôn đặt tại `x = var_30 + 212` (`0xD4`) -> VN là `(212, 6)`.
- **`0x005E226C..0x005E2292`**:
  - Nếu `sub_40176C(7) != 0 && sub_8DAF28() == 0` (bản Global, không phải `ch130`): ẩn `6005 BtUserMarket`, **không** cộng `0x2B` -> trả về **`v5 = 0`**.
  - Ngược lại (bản VN `sub_40176C(7) == 0`, hoặc `ch130 != 0`): nhảy tới `0x005E228B`, `var_30 += 0x2B` (`+43`) -> `mov eax, [ebp+var_30]` -> trả về **`v5 = 43`**.
- **`0x005E5135..0x005E51AB` (`sub_5E50CD`)**: Lưu `v5 = eax`, truyền `v5` làm `arg2` cho toàn bộ creator nút `U1`, và gọi `sub_5DF2DC(v5)` (`0x005DF2F4`) để lưu `this[10542]` (`this + 0xA4B8`) = `v5`.
- Quy đổi nhanh sang GDScript cho cấu hình chuẩn (VN hoặc Global không qua `6003/6004`):
  - `v5 = 0 if (is_glob and not ch_130) else 43`

### Bảng tọa độ 9 nút `U1` (`[XÁC NHẬN]`)

| Ctrl ID | Event ID JSON | Hàm tạo & địa chỉ | Công thức C `(x, y)` | Tọa độ VN (`v5 = 43`) | Tọa độ Global (`v5 = 0`) | Ghi chú |
| :---: | :--- | :--- | :--- | :---: | :---: | :--- |
| `6006` | `coupon_shop` | `sub_5E2588` (`0x005E264C`) | `(v5 + 219, 6)` (`+0xDB`) | **`(262, 6)`** | `(219, 6)` | Separator `GlobalUI/GlobalBar` vẽ tại `(x_6006 - 11, y_6006)` = `(251, 6)` ở VN |
| `6017` | `magic_box` | `sub_5E2AE8` (`0x005E2B2C`) | `(v5 + 216, 6)` (`+0xD8`) | **`(259, 6)`** | `(216, 6)` | Click sound `23` (`Bt_c_Pop`) |
| `6018` | `magic_market` | `sub_5E2AE8` (`0x005E2C29`) | `(v5 + 280, 6)` (`+0x118`) | **`(323, 6)`** | `(280, 6)` | Click sound `23` (`Bt_c_Pop`) |
| `6019` | `plant_tree` | `sub_5E2D04` (`0x005E2D42`) | `(v5 + 212, 4)` (`+0xD4`) | **`(255, 4)`** | `(212, 4)` | Silent (`-1`), anim `Etc/PlantTreeAni` (`GlobalUI/BtPlantTree_Ani`) |
| `6023` | `iam_boss` | `sub_5E27BD` (`0x005E27FF`) | `(v5 + 212, 0)` (`+0xD4`) | **`(255, 0)`** | `(212, 0)` | Silent (`-1`), anim `Lobby/ItemIamBossAni` (`IamBoss/IamBossGlobalBar_Ani`) |
| `6029` | `big_event` | `sub_5E271A` (`0x005E2748`) | `(v5 + 212, 3)` (`+0xD4`) | **`(255, 3)`** | `(212, 3)` | Silent (`-1`), anim `Lobby/BigEventGlobalBar_bt_ani` |
| `6031` | `quest_marble` | `sub_5E4143` (`0x005E422A`) | `(this[10542] + 212, 4)` | **`(255, 4)`** | `(212, 4)` | Silent (`-1`), sprite `Quest/Marble_GlobalBar_Bt.bmp` (`GlobalUI/Marble_GlobalBar_Bt`) |
| `6033` | `level_bar` | `sub_5E294A` (`0x005E2978`) | `(v5 + 212, 3)` (`+0xD4`) | **`(255, 3)`** | `(212, 3)` | Silent (`-1`), anim `lobby/levelupupup` (`GlobalUI/LevelGlobalBarAni`) |
| `6034` | `capoint_bar` | `sub_5E2A19` (`0x005E2A47`) | `(v5 + 212, 3)` (`+0xD4`) | **`(255, 3)`** | `(212, 3)` | Silent (`-1`), anim `lobby/CAPointGlobalAni` (`GlobalUI/CAPointGlobalBarAni`) |

---

## 2. `U2` — Thanh ghi `ecx` bị lược trong `sub_5E3BD9` (`0x005E3BD9`) & `sub_5DF7C6` (`0x005DF7C6`)

*(Stride mỗi `CCtrlButtonWithImage` trên `CGlobalButtonDlg` = `0x2C8` = 712 B, base slot #0 = `+0x00D4`.)*

### Bảng target `ecx` & luật thực thi (`[XÁC NHẬN]`)

| Địa chỉ | Offset `ecx` | Thực thể | Luật trong `sub_5E3BD9` / `sub_5DF7C6` |
| :--- | :--- | :--- | :--- |
| `0x005E3C27`, `0x5E3C7A`, `0x5E3C89` | `esi + 0x0EBC` (`this[943]`) | **`6010` `Gachapon`** | Ẩn trước; nếu `sub_9D48CD(sub_8E753E())`, stage `10/12/17` gọi `sub_A7128D(1)` (disable), stage khác hiện (`1`) |
| `0x005E3D0E` | `esi + 0x24FC` (`this[2367]`) | **`6017` `BtMagic`** | Hiện khi `!ch80 && !ch81 && !ch120 && !ch82` && `stage in {11, 14(sub_stage==11), 21}` && `sub_9955BB(dword_E61030)` |
| `0x005E3D1A` | `esi + 0x27C4` (`this[2545]`) | **`6018` `BtMagicMarket`** | Hiện cùng điều kiện `6017` nhưng **chỉ** ở `stage in {11, 14(sub_stage==11)}` (tắt ở `stage 21`) |
| `0x005E3D2B` | `esi + 0x40D4` (`this[4149]`) | **`6022` `SnowyChamp`** | Nếu `6017` hiện -> ẩn `6022` |
| `0x005E3D37` | `esi + 0x4BF4` (`this[4861]`) | **`6023` `IamBoss`** | Nếu `6017` hiện -> ẩn `6023` |
| `0x005E3D43` | `esi + 0x4664` (`this[4505]`) | **`6028` `AttendKing`** | Nếu `6017` hiện -> ẩn `6028` |
| `0x005E3D5A` | `esi + 0x27C4` (`this[2545]`) | **`6018` `BtMagicMarket`** | Nếu `6018` đang hiện (`sub_A70C95(6018) != 0`) -> ẩn `6006 CouponShop` (`sub_5DF961(0)`) |
| `0x005E3DAE..0x005E3E2E` | `0x0BF4`, `0x9D34`, `0x1F6C`, `0x9DC4` | Promo Box + anim, **`6016` `Tournament`** + anim | Khi `(ch80 \|\| ch81) && stage != 10`: ẩn Promo Box + tắt anim `0x9D34` + ẩn `6006`; nếu `ch80` thì hiện `6016` + anim `0x9DC4`, ngược lại ẩn `6016` + tắt anim `0x9DC4` |
| `0x005E3EEB..0x005E3F26` | `esi + 0x2234` (`this[2189]`) | Slot #12 (**dead/uncreated**) | Gọi `sub_A7195B(stage == 11 && !ch130)`. `find_bytes("34 22 00 00")` xác nhận **không bao giờ được `Create`** (creator bị strip thành `nullsub_1289`). Không cần dựng ở Godot |
| `0x005E3F3D..0x005E3FB2` | `0x0BF4`, `0x9D34`, `0x24FC`, `0x27C4`, `0x9D20` | **`ch82` (`sub_8DADA3`)** | Khi `ch82 != 0`: ẩn Promo Box + anim, ẩn `6017`, ẩn `6018`, tắt `6002 Shop`, tắt `6011/6012/Menu 1,2,4`, tắt `Menu 3 MyGuild` (`sub_4AD21F(0)`), tắt `6005 UserMarket`, ẩn `6006 CouponShop` |
| `0x005E3FB2..0x005E3FDA` | `this[3792]` (`esi + 0x3B40`) | `BtSquare`/`BtLobby` (**dead VN**) | Khi `ch130 != 0`: ẩn nếu đang visible |
| `0x005DF7C6..0x005DF80E` | `ecx + 0x301C` (`this[3079]`) | **`6029` `BigEvent`** | Ẩn `6029`, rồi hiện nếu `stage == 11 && dword_E61024 != 0 && sub_6547E0(dword_E61024, sub_8DAAD5()) != -1` |
| `0x005E4020..0x005E4033` | `sub_5DE04F(0)` | **`6013` `Messenger`** | Chỉ tắt khi `sub_40176C(0xE6) != 0` (VN không tắt) |
| `0x005E4044..0x005E4057` | `sub_4AD22E(0)` | **Menu index `8` (`Help` / `guide`)** | Khi `sub_8DAF47() != 0` (kênh `200`) -> tắt nút menu `guide` |

### Lưu ý thứ tự xử lý `6017` / `6018` / `6006` / `6022` / `6023` / `6028` (`[XÁC NHẬN]`)
1. Tính `magic_6017_vis`: `event_config.is_global_bar_event_enabled("magic_box") && !is_glob && !ch80 && !ch81 && !ch82 && !ch120 && (stage == 11 || (stage == 14 && shop_magic_sub_stage_11) || stage == 21)`.
2. Tính `magic_market_6018_vis`: như `magic_6017_vis`, nhưng **bỏ** `stage == 21`.
3. `6022` (`SnowyChamp`), `6023` (`IamBoss`), `6028` (`AttendKing`) đều bị **ẩn nếu `magic_6017_vis == true`**.
4. `6006` (`CouponShop`) tại `(v5 + 219, 6)` bị ẩn nếu `magic_market_6018_vis == true` hoặc `ch80 || ch81 || ch82 || ch130` hoặc `stage not in {11, 14, 19, 20, 21}`.
5. `6029` (`BigEvent`) tại `(v5 + 212, 3)` hiện ở `stage == 11` khi `big_event` và `dynamic_img_ctx` cùng bật (`sub_5DF7C6`).

---

## 3. `U3` — `this[3257]` (`+0x32E4`) & ID `6021, 6026, 6030, 6042` (`[XÁC NHẬN]`)

- **`nullsub_1289` (`0x005E0AAD`)**: chỉ gồm `retn 4`.
- **`nullsub_1290` (`0x005E2717`)**: chỉ gồm `retn 8`.
- **`this[3257]` (`+0x32E4`, slot #18)**: `find_bytes("E4 32 00 00")` chỉ ra 11 hits toàn binary (ctor, dtor, EH unwind, `sub_5DE0B4`, `sub_5DE773`), **không có bất kỳ lời gọi `Create` nào**. `sub_5DE0B4` và `sub_5DE773` đều guard bằng `sub_A70CC3` -> luôn `0`.
- **`6021 (0x1785)`, `6026 (0x178A)`, `6030 (0x178E)`, `6042 (0x179A)`**: `find_bytes` xác nhận **0 creator** trong `0x005DDE00..0x005E5700`, chỉ còn nhánh `OnCommand` trong `sub_5E1755`.
- **Kết luận cho Godot:** Giữ nguyên `pos: null` và **ẩn** các slot `U3` (`confused_fight_alt_6021`, `sea_champion`, `bnb_olympic`, `funfun_binggo`, `slot_3257`) — đúng 100% với binary VN.

---

## 4. `U4` — Ánh xạ `CGlobalButtonMenuDlg` (`0x004AD1C5..0x004AD22E`, `0x004AD455`) (`[XÁC NHẬN]`)

Base offset = `0x00D8`, stride = `0x0390` (912 B). Công thức: `index = (offset - 0xD8) / 0x390`.

| Hàm | Địa chỉ | Offset | Index | Mục menu | Action key Godot | Ghi chú |
| :--- | :--- | :---: | :---: | :--- | :--- | :--- |
| `sub_4AD1D4` | `0x004AD1D4` | `+0x00D8` | `0` | `Shop` | `"shop"` | Tắt ở `stage 10, 14`, `ch82` |
| `sub_4AD1E3` | `0x004AD1E3` | `+0x0468` | `1` | `MyItem` | `"myitem"` | Tắt ở `stage 10`, `ch82` |
| `sub_4AD1F2` | `0x004AD1F2` | `+0x07F8` | `2` | `MyInfo` | `"profile"` | Tắt ở `stage 10`, `ch82` |
| `sub_4AD21F` | `0x004AD21F` | `+0x0B88` | `3` | `MyGuild` | `"guild"` | Ẩn khi `!v2`; tắt ở `stage 10`, `ch82` |
| `sub_4AD201` | `0x004AD201` | `+0x0F18` | `4` | `MyQuest` | `"quest"` | Tắt ở `stage 10`, `ch82` |
| `sub_4AD455` | `0x004AD455` | `+0x12A8` | `5` | `UserMarket` | `"market"` | Chỉ gọi `sub_A7195B(a1)` nếu `!sub_40176C(7)`; luôn tắt nếu `sub_8DAF28()` (`ch130`) |
| `sub_4AD210` | `0x004AD210` | `+0x1638` | `6` | `Messenger` | `"messenger"` | Tắt nếu `sub_40176C(0xE6)` |
| *(không wrapper)* | — | `+0x19C8` | `7` | `Option` | `"option"` | Luôn bật |
| `sub_4AD22E` | `0x004AD22E` | `+0x1D58` | **`8`** | **`Help` (`guide`)** | **`"guide"`** | **Tắt khi `is_hidden_catch_channel_200_sub_8DAF47` hoặc `is_hidden_catch_lobby_strategy`** |
| `sub_4AD1C5` | `0x004AD1C5` | `+0x20E8` | `9` | `Back` | `"back"` | Theo nút `6001` |
| *(không wrapper)* | — | `+0x2478` | `10` | `Exit` | `"exit"` | Luôn bật |
