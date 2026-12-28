# Card / Account Privilege Audit Matrix (Group 7 — `CShopItemMan` / `CSlotViewerStrategyPremium`)

> Nguồn xác minh: IDA Pro MCP (`AnalizeVNClient/ca_unpacked.exe.i64`), đối chiếu `AnalizeVNClient/ca.exe.c`.
> Unicorn (`emu-mcp`): chưa kiểm chứng bằng chạy do các hàm phụ thuộc packet stream server, renderer và singleton UI (`dword_E60818`, `dword_E6081C`, `dword_E60848`).

## 1. Kiến trúc lưu trữ & gói tin

| Thành phần | Địa chỉ / Ký hiệu | Hành vi | Trạng thái |
|---|---|---|---|
| Bảng ánh xạ 13 thẻ | `sub_894C96` (`0x894C96`, `ca.exe.c:961783`) | `switch (ItemTypeID)` + so khớp chuỗi `item_code` → trả slot `0..12` (hoặc `-1`). | `[XÁC NHẬN]` |
| Kiểm tra quyền | `sub_8964D5` (`0x8964D5`, `ca.exe.c:963206`) | Tra slot `0..23` tại `this + 204 * slot + 34312`, trả `true` khi `count > 0` (`sub_414543(...) > 0`). Client gốc **không có bước trang bị riêng** — có `count > 0` là bật. | `[XÁC NHẬN]` |
| Packet nạp 12 ô UI | `sub_8B141B` (`0x8B141B`, `ca.exe.c:986898`) | Xóa `dword_E60818 + 0xE0`, đọc `count (i32)`, resize cố định `12` phần tử (`32` byte: `{ int item_id; std::string sprite_name; }`), đọc `(slot_idx: u8, item_id: i32, sprite_name: string)`. | `[XÁC NHẬN]` |
| Nơi gọi `sub_8B141B` | `sub_6A3F88` (`0x6A421C`), `sub_9559FA` (`0x955A28`), `sub_956708` (`0x9567B4`) | Cập nhật danh sách 12 thẻ từ server. | `[XÁC NHẬN]` |
| Nạp sprite 12 ô | `sub_82AF39` (`0x82AF39`) | Ghép `"Item/" + sprite_name` → `sub_88B4F1` → `sub_88AE85` → `sub_A28C50` vào `this[16..27]`. | `[XÁC NHẬN]` |
| Init & Rect 12 ô | `sub_8285FC` (`0x8285FC`), `dword_E464C0` | Nạp `MyInfo/MP_Img`, `type=7`, `count=24`. Rect: origin `(263, 134)`, bước `(72, 75)`, size `(65, 64)`. | `[XÁC NHẬN]` |
| Vẽ 12 ô | `sub_82B064` (`0x82B064`, `ca.exe.c:879607`) | `0x82B0E9`: `frame 1` (xanh đậm chìm); `0x82B161`: `frame 0` (xanh sáng nổi 3D) khi `sub_89668D` hoặc `type==9 && sub_9B6E34`; `0x82B18E`: `MyInfo/MP_Img` frame `10` (viền vàng `[63, 56]`) khi chọn. | `[XÁC NHẬN]` |
| Nền panel cha | `sub_8113A0..` (`ca.exe.c:860233-860235`) | `MyInfo/MP_Back_PremiumDeco` (327×243, 12 ô chữ "X") + `MyInfo/MP_ItemBag`. | `[XÁC NHẬN]` |
| Asset 12 thẻ trên đĩa | `Client/Assets/fx/Item/Premiun_item_000..011` | Chính tả gốc `Premiun`, mỗi sprite `65×58`, 2 frame (`frame_0000` sáng / `frame_0001` chìm). `Premiun_item_007` là thẻ `UP` (`AdvMotionBlur`). | `[XÁC NHẬN]` |

## 2. Ma trận 13 loại thẻ (Group 7)

| Slot (`sub_894C96`) | `ItemTypeID` | `item_code` | Sprite ô UI (tự định nghĩa theo đĩa) | Bằng chứng client (`ca_unpacked.exe.i64`) | Chức năng đã xác nhận / Phần server | Trạng thái Godot (`Client/`) |
|---:|---:|---|---|---|---|---|
| `0` | `2` | `Item/RoomTicket` | `Premiun_item_008` | Chỉ có trong `sub_894C96` (`0x894DB8`). | `[TỰ ĐỊNH NGHĨA]`: phòng được ưu tiên lên đầu danh sách phòng. | Đã có `PERM_ROOM_TICKET` + nhãn `"Ưu tiên phòng"` (cần gắn vào sort danh sách phòng). |
| `1` | `2` | `Item/SuperChief` | `Premiun_item_001` | `sub_8E8481` (`0x8E8481`) gọi `sub_8B36E9(dword_E6081C, a1, "Item/SuperChief")`. | `[XÁC NHẬN]` check client / `[UNKNOWN]` rule đá phòng ở server. | Đã gắn `super_chief_active` (`prepare_stage.gd:202-207`). |
| `2` | `2` | `Item/BanReflex` | `Premiun_item_002` | `sub_8E849B` (`0x8E849B`) gọi `sub_8B36E9(dword_E6081C, a1, "Item/BanReflex")`. | `[XÁC NHẬN]` check client / `[UNKNOWN]` rule phản kick ở server. | Đã gắn `ban_reflex_protected` (`prepare_stage.gd:202-207`). |
| `3` | `33` | `Item/DoubleLucci` | `Premiun_item_003` | Chỉ có trong `sub_894C96` (`0x894D38`). | `[TỰ ĐỊNH NGHĨA]`: nhân đôi vàng (Lucci) nhận được trong trận (`lucci_mult *= 2.0`). | Đã gắn `lucci_mult *= 2.0` (`app_context.gd:1008-1053`). |
| `4` | `33` | `Item/DoubleExp` | `Premiun_item_004` | `sub_719D08` (`0x719D08`, `ca.exe.c:644356`) kiểm tra `sub_8964D5(33, "Item/DoubleExp")` và `sub_8B376A`. | `[XÁC NHẬN]` check client khi xử lý kết quả trận/EXP. | Đã gắn `exp_mult *= 2.0` (`app_context.gd:1008-1053`). |
| `5` | `20` | `Item/AdvMotionBlur` | `Premiun_item_007` (`UP`) | `sub_5A2960` (`0x5A2960`), `sub_595CB6` (`0x595CB6`). | `[XÁC NHẬN]`: tăng số bóng mờ `3→10` (speed 6–7) / `4→12` (speed ≥8), và `+1` speed ở tick `anim_tick % 3 != 0` khi base speed ≥6. | Đã gắn đầy đủ (`go_bomber.gd`, `app_context.gd`, `cosmetic_registry.gd`, `my_page_wnd.gd`, `profile_party_system_dlg_view.gd`). Có thêm cơ chế trang bị & làm mờ khi chưa đeo vệt bóng mờ (khác client gốc chỉ check `count > 0`). |
| `6` | `9` | `Item/Premium` | `Premiun_item_000` | Chỉ có trong `sub_894C96` (`0x894D9C`); trong `sub_82B064` type `9` kiểm tra qua `sub_9B6E34` (`0x9B6E34`). | `[TỰ ĐỊNH NGHĨA]`: nhân đôi vàng và kinh nghiệm, cộng dồn với `DoubleLucci` / `DoubleExp` (`lucci_mult *= 2.0`, `exp_mult *= 2.0`). | Đã cập nhật `lucci_mult *= 2.0`, `exp_mult *= 2.0` (`app_context.gd`, `permission_man.gd`). |
| `7` | `2` | `Item/NiddlePlus` | `Premiun_item_006` | `sub_896EEC` (`0x896EEC`): nếu item là `Item/Niddle` và user có `Item/NiddlePlus` (`sub_89668D`) thì đọc `v5+60`. `sub_803416` (`0x803B90`): sau khi mua `Item/NiddlePlus`/`Item/RescueCoinPlus` gọi `sub_7F40B1(v2+23644, 0)` để cập nhật UI. | `[XÁC NHẬN]` cơ chế check & refresh UI sau mua / `[UNKNOWN]` giá trị server ghi vào `v5+60`. | Đã gắn cấp Kim siêu cấp vào trận (`app_context.gd:1102`). |
| `8` | `2` | `Item/ResurrectionTicket` | `Premiun_item_009` (`+LIFE`) | `sub_7C0DCD` (`0x7C0DCD`, `0x7C0E6E`): khi bomber chết (`!sub_58D4DA`), bật cờ qua `sub_679029(v9, 1)`. | `[XÁC NHẬN]` client bật cờ UI/hồi sinh. | Đã gắn (`app_context.gd:1110`). |
| `9` | `36` | `Item/UserTitle` | `Premiun_item_010` | Chỉ có trong `sub_894C96` (`0x894D1C`). | `[TỰ ĐỊNH NGHĨA]`: thẻ đuổi ngược chủ phòng. | Đã có `PERM_USER_TITLE` + nhãn `"Đuổi ngược chủ phòng"` (cần gắn vào action kick ở phòng chờ). |
| `10` | `2` | `Item/RescueCoinPlus` | `Premiun_item_011` | `sub_7F8FA5` (`0x7F8FA5`), `sub_7FA61A` (`0x7FA61A`), `sub_803416` (`0x803BC4`: refresh UI sau mua giống `NiddlePlus`). | `[XÁC NHẬN]` cơ chế check & refresh UI / `[UNKNOWN]` số lượng server cộng. | Đã gắn (`app_context.gd:1115`). |
| `11` | `41` | `Item/ItemAvatarCoupon` | *(chưa gán slot UI)* | `sub_7F4F32` (`0x7F4F32`, `0x7F500F`): nếu mua item có `sub_8A0516 == 1` mà chưa có `Item/ItemAvatarCoupon`, hiện dialog `"BuyAvatarCoupon"` rồi tự mở tìm/mua `"RentItemName"`. | `[XÁC NHẬN]` luồng mua/thuê trang phục dùng thử. | Đã thêm `PERM_AVATAR_COUPON` + cờ `avatar_coupon` (`permission_man.gd`, `app_context.gd`). |
| `12` | `41` | `Item/ItemPinkTicket` | *(chưa gán slot UI)* | Chỉ có trong `sub_894C96` (`0x894D0F`). | `[TỰ ĐỊNH NGHĨA]`: thẻ mua item tím. | Đã thêm `PERM_PINK_TICKET` + cờ `pink_ticket` (`permission_man.gd`, `app_context.gd`; cần gắn vào kiểm tra mua item tím trong shop). |

## 3. Các điểm đã giải vs còn `[UNKNOWN]`

- **Đã giải từ IDA Pro MCP**:
  - Thứ tự 12 ô thẻ trên UI (`dword_E60818 + 0xE0`) do **server gửi động** qua `sub_8B141B`, không hardcode trong binary.
  - Asset nền ô thẻ là **`Item/Premiun_item_000..011`** (`frame 1` chìm / `frame 0` sáng), viền chọn là **`MyInfo/MP_Img` frame 10**, nền panel là **`MyInfo/MP_Back_PremiumDeco`**.
  - Chức năng client-side của `Item/ItemAvatarCoupon` (`sub_7F4F32` — luồng thuê/dùng thử trang phục), `Item/NiddlePlus` (`sub_896EEC` + `sub_803416`), `Item/RescueCoinPlus` (`sub_803416`), `Item/ResurrectionTicket` (`sub_7C0DCD`), `Item/DoubleExp` (`sub_719D08`), `Item/SuperChief` (`sub_8E8481`), `Item/BanReflex` (`sub_8E849B`), `Item/AdvMotionBlur` (`sub_5A2960` + `sub_595CB6`).
- **Đã ghi nhận quy tắc `[TỰ ĐỊNH NGHĨA]` (theo người dùng chỉ định, không có trong client binary gốc)**:
  - `Item/RoomTicket`: phòng được ưu tiên lên đầu danh sách phòng.
  - `Item/DoubleLucci`: nhân đôi vàng (Lucci) trong trận (`×2.0`).
  - `Item/Premium`: nhân đôi vàng và kinh nghiệm, cộng dồn với `DoubleLucci`/`DoubleExp` (`×2.0` mỗi loại → `×4.0` khi cộng dồn).
  - `Item/UserTitle`: thẻ đuổi ngược chủ phòng.
  - `Item/ItemPinkTicket`: thẻ mua item tím.
- **Còn `[UNKNOWN]` (phía server, không nằm trong `ca_unpacked.exe`)**:
  - Con số bonus/hạn mức server gửi cho `Item/NiddlePlus` (`v5+60`) và `Item/RescueCoinPlus`.
  - Thứ tự chính xác mà server gốc VN gửi trong packet `sub_8B141B` (mapping `0..11` hiện tại trong Godot là **tự định nghĩa** theo hình trên `Premiun_item_000..011`).
