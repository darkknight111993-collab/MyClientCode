# CharUpgrade Parity Matrix (Item nâng cấp nhân vật — `ItemTypeID = 16`, `GroupID = 6`)

> Nguồn chuẩn: `AnalizeVNClient/ca_unpacked.exe.i64` (IDA Pro MCP), đối chiếu `AnalizeVNClient/ca.exe.c`, Unicorn (`emu-mcp`, session `emu-4`, `AnalizeVNClient/ca_unpacked.exe`), và `Client/`.
> Nhãn: `[XÁC NHẬN]` = đã đọc decompile/asm/bảng hằng số trực tiếp trên IDB hoặc chạy Unicorn; `[UNKNOWN]` = chưa xác minh.
> Trạng thái port: `Khớp` | `Lệch` | `Một phần` | `Thiếu`.

---

## 1. Phân nhóm, Lưu trữ & Định tuyến Icon (`ItemTypeID = 16`)

| Thành phần | Hàm gốc / Địa chỉ | Quy tắc / Hằng số IDB | `Client/` hiện tại | Nhãn | Trạng thái |
|---|---|---|---|---|---|
| Phân nhóm `GroupID` | `sub_8C0D40 @0x8c0d40` | `ItemTypeID = 16` (`0x10`) → **`GroupID = 6`** | `item_master_table.json`: `ItemTypeID=16`, `GroupID=6` | `[XÁC NHẬN]` | `Khớp` |
| Vị trí lưu trong `CUserInventoryMan` | `sub_895C20 @0x895c64` | `this + 204 * char_id + 29416` (kiểm tra `sub_414625(v4 + 12) != 0`) | `user_inventory_man.gd`: duyệt `item_records` lọc `item_type == 16` | `[XÁC NHẬN]` | `Một phần` |
| Định tuyến Icon | `sub_8BBFE8 @0x8bc200` → `sub_889FEC @0x889fec` | Format **`"Item/Bomber%d"`** (string `0xc773c4`), ví dụ `Client/Assets/fx/Item/Bomber8..Bomber15` (`item_id` `20022..20030`) | `item_master_table.json`: `10012..10023` trỏ nhầm `icon_png_path` sang **`Client/Assets/fx/Shop/S_Chara00..07, 14, 15`** | `[XÁC NHẬN]` | **`Lệch`** |
| Bảng banner Shop `Shop/S_CharaXX` | `sub_652D7E @0x653753..0x653a71` | Ảnh nền banner nhân vật trong Shop (`this + 0x3C`), **không phải icon vật phẩm túi đồ** | `character_name_man.gd` (`SHOP_CHARA_SPRITES`) khớp IDB, nhưng `item_master_table.json` dùng nhầm cho túi đồ | `[XÁC NHẬN]` | **`Lệch`** (data) |

---

## 2. Cơ chế nâng cấp & mở khóa nhân vật (`ItemTypeID = 16`)

| Hàm gốc / Địa chỉ | Đối chiếu `ca.exe.c` | Quy tắc / Điều kiện biên IDB | `Client/` (`user_inventory_man.gd`) | Nhãn | Trạng thái |
|---|---|---|---|---|---|
| `sub_896BF7 @0x896bf7` | `ca.exe.c:963581` (khớp) | Nếu `(sub_40176C() \|\| !sub_8DACD5())` (không bị khóa ở channel `72/73/74` khi `!sub_40176C()`) **và** `sub_97189F(a2)` (`0 <= a2 < count`) **và** `v3 = sub_895C20(this, 0x10u, a2)` != 0 → trả `sub_414543(v3 + 52)` (`upgrade_target_char`); ngược lại trả `a2` | `find_upgrade_char_id()` (`user_inventory_man.gd:149`) | `[XÁC NHẬN]` | `Một phần` (chưa check điều kiện channel `72/73/74` / `sub_40176C()`) |
| `sub_896C46 @0x896c46` | `ca.exe.c:963592` (khớp) | Nếu `sub_97189F(a2) \|\| sub_97195C(a2)` và `v3 = sub_895C20(this, 0x10u, a2)` != 0 và `sub_414543(v3 + 64) == a2` và `sub_414543(v4 + 76) == 3` → trả `1`, ngược lại `0` | `has_special_char_unlock()` (`user_inventory_man.gd:163`) | `[XÁC NHẬN]` | `Khớp` |
| `sub_8B4637 @0x8b4637` | Đã đối chiếu IDA | Duyệt `v4 = 0..8` gọi `sub_896BF7(v11, v4)` ghi vào `this + 32335` (`stride = 3 DWORD`). Sau đó ghi đè theo privilege trong `dword_E60848`: priv `12` → `base 4 = sub_970B1D(4) (10)`, priv `13` → `base 7 = sub_970B1D(7) (11)`, priv `16` → `base 0 = sub_970B1D(0) (13)` | `rebuild_effective_chars()` (`user_inventory_man.gd:173`) | `[XÁC NHẬN]` | `Khớp` |
| `sub_8B4E5D @0x8b4e5d` | Đã đối chiếu IDA | Nếu `(unsigned int)a3 <= 8` trả `effective_chars[a2][a3]`; ngược lại trả `a3` | `get_effective_char_id()` (`user_inventory_man.gd:188`) | `[XÁC NHẬN]` | `Khớp` |
| `sub_970B1D @0x970b1d` | `ca.exe.c:1148645` (khớp) | Bảng nâng cấp: `0→13`, `4→10`, `5→14`, `6→12`, `7→11`, `8→15`, `9→9`, còn lại `-1` | `GOAvatar.get_upgrade_target_char_id()` | `[XÁC NHẬN]` | `Khớp` |
| `sub_6962B8 @0x6962b8` | Đã đối chiếu IDA | Khi mất nâng cấp (`effective == base_id`) và `sub_896C46 == 0`: nhân vật nâng cấp (`10..15`) hạ về `base_id`; nhân vật đặc biệt (`8, 9`) hạ về `5` (Bazzi) | `resolve_demoted_char_id()` (`user_inventory_man.gd:211`) | `[XÁC NHẬN]` | `Khớp` |
| `sub_8DACD5 @0x8dacd5` | Đã đối chiếu IDA | `v0 = sub_8DAAD5(); return v0 == 74 \|\| v0 == 72 \|\| v0 == 73;` | Chưa có check channel trong `find_upgrade_char_id()` | `[XÁC NHẬN]` | `Thiếu` |

---

## 3. Bảng ánh xạ `char_id -> Shop/S_CharaXX` (`sub_652D7E @0x653753..0x653a71`)

| `char_id` | Tên gốc (binary) | `Shop/S_CharaXX` (IDB) | Địa chỉ xref | `item_id` đang gắn nhầm ở `test01` | Ghi chú lệch trong `item_master_table.json` |
|---:|---|---|---|---|---|
| `0` | Dao | `Shop/S_Chara00` | `0x65375f` | `10012` (`Character/C00`) | Ghi tên `"Nhanh Nhẩu (Bazzi)"`, trỏ ảnh `Shop/S_Chara00` |
| `1` | Dizni | `Shop/S_Chara01` | `0x65378e` | `10013` (`Character/C01`) | Ghi tên `"Mật Ngọt (Dao)"`, trỏ ảnh `Shop/S_Chara01` |
| `2` | Mos | `Shop/S_Chara03` | `0x6537bd` | `10014` (`Character/C02`) | Ghi tên `"Bé Bỏng (Marid)"`, trỏ ảnh `Shop/S_Chara02` |
| `3` | Ethi | `Shop/S_Chara05` | `0x6537ec` | `10015` (`Character/C03`) | Ghi tên `"Đầu Đinh (Cappi)"`, trỏ ảnh `Shop/S_Chara03` |
| `4` | Marid | `Shop/S_Chara04` | `0x65381b` | `10016` (`Character/C04`) | Ghi tên `"Mắt Xanh (Uni)"`, trỏ ảnh `Shop/S_Chara04` |
| `5` | Bazzi | `Shop/S_Chara06` | `0x65384a` | `10017` (`Character/C05`) | Ghi tên `"Mọt Sách (Kephi)"`, trỏ ảnh `Shop/S_Chara05` |
| `6` | Uni | `Shop/S_Chara02` | `0x653879` | `10018` (`Character/C06`) | Ghi tên `"Khò Khò (Ethi)"`, trỏ ảnh `Shop/S_Chara06` |
| `7` | Kephi | `Shop/S_Chara07` | `0x6538a8` | `10019` (`Character/C07`) | Ghi tên `"Thịt Mỡ (Mos)"`, trỏ ảnh `Shop/S_Chara07` |
| `8` | Sue | `Shop/S_Chara14` | `0x6538d7` | `10020` (`Character/C08`) | Trỏ ảnh `Shop/S_Chara14` |
| `9` | HooU | `Shop/S_Chara15` | `0x653906` | `10021` (`Character/C09`) | Trỏ ảnh `Shop/S_Chara15` |
| `10` | LuxuryMarid | `Shop/S_Chara10` | `0x653983` | — | — |
| `11` | LuxuryKephi | `Shop/S_Chara11` | `0x6539af` | — | — |
| `12` | SuperUni | `Shop/S_Chara02` | `0x6539db` | — | — |
| `13` | LuxuryDao | `Shop/S_Chara13` | `0x653a07` | — | — |
| `14` | SuperBazzi | `Shop/S_Chara06` | `0x653a33` | `10022` (`Character/C14`) | Ghi tên `"Hải Tặc (Lodumani)"`, trỏ ảnh `Shop/S_Chara14` |
| `15` | SuperSue | `Shop/S_Chara14` | `0x653a5f` | `10023` (`Character/C15`) | Ghi tên `"Ông Già Noel (Santa)"`, trỏ ảnh `Shop/S_Chara15` |

---

## 4. Kiểm chứng Unicorn (`emu-mcp`, session `emu-4`, `AnalizeVNClient/ca_unpacked.exe`)

| Hàm | Input | Output (`eax`) | Số lệnh | Trạng thái |
|---|---|---|---|---|
| `sub_970B1D @0x970b1d` | `a1 = 0` | `0x0d (13)` | 9 | `[XÁC NHẬN]` |
| `sub_970B1D @0x970b1d` | `a1 = 5` | `0x0e (14)` | 14 | `[XÁC NHẬN]` |

## 5. Phần `[UNKNOWN]` / Chưa làm
- `sub_896BF7`, `sub_896C46`, `sub_8B4637` chưa chạy Unicorn do phụ thuộc global state (`dword_E60844`, `dword_E6081C`, `dword_E60848`, `dword_E60880`); mới đối chiếu qua IDA/asm và `AnalizeVNClient/ca.exe.c`.
- Chưa sửa dữ liệu trong `Client/data/item_master_table.json` và `Client/data/mock_accounts.json` (cần thay `10012..10023` trỏ `Shop/S_Chara*` bằng icon đúng `Item/Bomber*` và chỉnh lại tên nhân vật theo `char_id` gốc).
