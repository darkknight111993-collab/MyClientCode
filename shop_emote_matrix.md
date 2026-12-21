# Ma Trận Reverse-Engineering: `Assets/emote` Trong Shop & Giải Quyết `unknown`

> **Nguồn đối chiếu:** Google Drive (`1c5JaZBb3dtOpDeSaGTJNq4Do98GTtX6o`), `ca_part1.c`, `ca_part2.c`, `assets_compact.txt` (5.496 mục dưới `emote/`), và `Client/` (`cosmetic_registry.gd`, `shop_stage_view.gd`).
> **Liên kết tái sử dụng Shop ↔ Cá Nhân:** Xem [`shop_myinfo_character_emote_matrix.md`](./shop_myinfo_character_emote_matrix.md) (`.jsonl`) cho kiến trúc dùng chung `CGOEmotionActor` (`Wave/Emotion%c%03d`), quy tắc remap `sub_970B60` và tái sử dụng tại `CEmotionWnd` / `CEmotionPopupDlg`.
> **Nguyên tắc:** Mọi đường dẫn, ID template, dòng C đều bám sát dữ liệu thật; các bảng `.rdata`/`.data` trong mục 3 đã được đối chiếu trực tiếp từ `AnalizeVNClient/ca_unpacked.exe.i64` (IDA MCP).

---

## 1. Kiến Trúc Nạp `Assets/emote` & Giải Mã `ObjectTable`

### 1.1. Tổng quan thư mục `emote/` (5.496 mục trong `assets_compact.txt`)

| Thư mục con | Số mục (`assets_compact.txt`) | Vai trò trong game & Shop |
| :--- | ---: | :--- |
| `emote/Character/` | 1.370 | Animation biểu cảm nhân vật (`C00-EmotionA000` .. `C13-*`), nạp qua `EmoTEObjectTable` + `CBomberAttr::sub_971E0B` (`"%s%c%03d"`). |
| `emote/IDDeco/` | 1.267 | Khung trang trí tên/ID (`IDDeco_C001`.., `Shop_IDDeco*`), 3 state: `01 Lobby`, `02 Game`, `03 Preview`. |
| `emote/Slot/` | 1.106 | Nền ô/khung nhân vật (`Slot00`..`Slot07_*`), prefix khởi tạo tại `ca_part2.c:538581-538612`. |
| `emote/Fanfare/` | 30 | Hiệu ứng chữ/huy hiệu kèn chào (`Fanfare000`..). |
| `emote/Wave/` | 60 | Âm thanh đi kèm Fanfare (`Wave/Fanfare%03d`), phát qua `sub_5AC87B` -> `sub_675048`. |
| `emote/Icon/` | 1.650 | Toàn bộ icon item cho Shop/Inventory (`Emotion_*icon`, `Fanfare*icon`, `ItemFanfare*`, `ItemIDDeco_C*`, `IDDeco_C*Icon`, `Slot*icon`, `GradeDeco_S*icon`, `LadderDeco_*icon`). |
| `emote/ObjectTable/` | 12 | 4 bộ ObjectTable (`EmoTEObjectTable`, `C03_EmotionH009`, `C04_EmotionH102`, `Slot07_0104`), mỗi bộ gồm `meta.json`, `objecttable.json`, `raw.bin`. |
| `emote/manifest.json` | 1 | Metadata archive gốc (`emote.idx` / `emote.idd`, `total_records: 5459`). |

### 1.2. Kết quả giải các mục `unknown/unsupported` trong `_report.json` (từ Google Drive)

`_report.json` (22.610 file, 1.443 `unknown/unsupported`) từng gắn cờ 5 mục trong `emote/`. Khi kiểm tra trực tiếp trên Google Drive:

| Mục trong `_report.json` | Trạng thái trên Google Drive | Nội dung thực tế & Bằng chứng C |
| :--- | :--- | :--- |
| `emote/ObjectTable/EmoTEObjectTable` | **Đã giải mã (`converter_version: 2`, `status: "ok"`)** | `raw.bin` = `609.910 B`, `objecttable.json` = `2.388.455 B`, **2.259 entries** (5 header nhóm + 2.254 template): `_ForITE` (2), `Character` (696 — `C00`..`C13`, `'A'`..`'H'`), `Fanfare` (31), `IDDeco` (423), `Slot` (1.107). Được preload lúc khởi tạo tại `sub_5C8265` (`ca_part1.c:378899`). |
| `emote/ObjectTable/C03_EmotionH009` | **Đã giải mã (`status: "ok"`)** | `raw.bin` = `509 B`, `objecttable.json` = `2.139 B`: gói lẻ `id: 0`, `name: "Character/C03_EmotionH009"`, `sprite: "Character/C03-EmotionH009"`. **Trùng với `id: 275` trong `EmoTEObjectTable`.** |
| `emote/ObjectTable/C04_EmotionH102` | **Đã giải mã (`status: "ok"`)** | `raw.bin` = `685 B`, `objecttable.json` = `2.935 B`: gói lẻ `id: 0`, `name: "Character/C04_EmotionH102"`, `sprite: "Character/C04-EmotionH102"`. **Trùng với `id: 407` trong `EmoTEObjectTable`.** |
| `emote/ObjectTable/Slot07_0104` | **Đã giải mã (`status: "ok"`)** | `raw.bin` = `131 B`, `objecttable.json` = `458 B`: gói lẻ `id: 0`, `name: "Slot/Slot07_0104"`, `sprite: "Slot/Slot07_0104"`, 8 frame `[0..7, 6]`. **Trùng với `id: 2227` trong `EmoTEObjectTable`.** |
| `emote/Wave/Fanfare014` | **`unsupported` thật (`raw.bin = 0 B`)** | Drive `meta.json`: `"status": "unsupported", "size": 0, "type": "unknown", "note": "unknown/encrypted format - raw copy kept"`. Là record rỗng/placeholder trong `emote.idx`/`emote.idd`, **không có `sound.ogg`**. |

- **Lý do C tách 3 gói `ObjectTable` lẻ (`C03_EmotionH009`, `C04_EmotionH102`, `Slot07_0104`):** `CWdaAgent` (`ca_part2.c:288142-288169`) khi tải gói tài nguyên patch theo nhu cầu sẽ ghép `"ObjectTable/" + name` và gọi động `sub_5C6ABC(dword_E60948, ...)` để mount bổ sung vào `CGameObjectTemplateLib` (parser `sub_5C6ABC` tại `ca_part1.c:377514-377608`, `sub_5C8694` + `sub_5C7F8E` tại `ca_part1.c:378721-379190`).

---

## 2. Ma Trận Cách Shop Dùng `Assets/emote`

### 2.1. Nạp Icon Vật Phẩm Trong Danh Sách Shop (`ShopItem` -> `CIconMan`)

Hàm dựng đường dẫn icon của `ShopItem` (`ca_part2.c:95155-95420`) phân nhánh theo `item_type` (`this + 5`) và gọi qua `CIconMan`:

| `item_type` | Nhóm vật phẩm | Hàm C (`ca_part2.c`) | Format chuỗi / Fallback | Đường dẫn đĩa `emote/...` & Lưu ý |
| :--- | :--- | :--- | :--- | :--- |
| `3` | Emotion | `L95214-95222` -> `sub_88ADDD` / `sub_889FA2` (`L52301, L53199`) | `"Icon/Emotion_%c%03dIcon"` (`cat+65` = `'A'..'H'`), fallback `off_E48018[cat]` | `emote/Icon/Emotion_*icon` *(trên đĩa chữ `icon` viết thường, C format `Icon` viết hoa)*. |
| `4` | Fanfare | `L95223-95230` -> `sub_88AE00` / `sub_889FC1` -> `sub_5AC618` | `"Fanfare%03d"` (`ca_part1.c:354280`), fallback `aIconFanfare000` | `emote/Icon/Fanfare*icon`, `emote/Icon/ItemFanfare*`. |
| `10` | Slot BG | `L95242-95250` -> `sub_88AE1F` / `sub_889FCA` -> `sub_5BCDC9` | Prefix `Slot00..Slot06` (`L538581-538612`), fallback `aIconSlot000` | `emote/Icon/Slot*icon`. |
| `18` | IDDeco | `L95272-95279` -> `sub_88ADBE` / `sub_889F8A` (`L52295`) | `"Icon/ItemIDdeco_C%03d"` | `emote/Icon/ItemIDDeco_C*` *(lệch hoa/thường: C dùng `ItemIDdeco`, đĩa dùng `ItemIDDeco`; riêng `CIDDecoMan::sub_9052C9` ở `L158111` dùng `"Icon/IDDeco_C%03dIcon"`)*. |
| `28` | GradeDeco | `L95306-95309` -> `sub_88A04E` (`L52352`) | `"Icon/GradeDeco_S%03dicon"` | `emote/Icon/GradeDeco_S*icon`. |
| `29` | LadderDeco | `L95310-95313` -> `sub_88A066` (`L52358`) | `"Icon/LadderDeco_%c%03dicon"` | `emote/Icon/LadderDeco_*icon`. |

*(Ghi chú phân trang Drive: trang đầu `emote/Icon` qua HTML Drive chỉ trả 50 mục đầu nên từng chỉ thấy `Emotion_*`; đối chiếu `assets_compact.txt` xác nhận đầy đủ cả 1.650 thư mục dưới `emote/Icon/`.)*

### 2.2. Xem Trước Nhân Vật & Hiệu Ứng Trong Shop (`CShopStageNew`, `CGCouponShopDlg`, `CIDDecoMan`)

| Class / Vị trí C | Hàm gốc (`File:Lines`) | Cơ chế preview & mapping sang `emote/*` |
| :--- | :--- | :--- |
| `CShopStageNew` (PreviewSlot) | `ca_part1.c:842201-842331` (`PreviewSlot%d`) | Gắn `CGameSlotAutoEmotion` (`v6[11]`) + `CGOCharDecoratorSet` (`v6[12]`): `case 3` (Emotion) -> `sub_64FC87`; `case 4` (Fanfare) -> `sub_64FB07`; `case 10` (Slot) -> `sub_64FD24`; `case 12` (CharDeco) -> `sub_64FCEC`; `case 19` (Avatar) -> `sub_58F557`; `case 59` -> `sub_650998`. |
| `CShopStageNew` (Wrappers) | `sub_7FFC5E..sub_7FFDA1`, `sub_8010E3` (`ca_part1.c:846613-847874`) | Bọc `this+19140` (`CGameSlotAutoEmotion`): `sub_7FFC7C`/`sub_7FFD87` -> `sub_64FCDD` (`CUserIDDeco::IDDeco`); `sub_7FFCDC` -> `sub_64FCB0` (Emote); `sub_7FFD1F` -> `sub_64FB07(..., a5=1)` phát âm thanh `Wave/Fanfare%03d` (`sub_675048`, `ca_part1.c:354661`); `sub_7FFD6D` -> `sub_64FD24` (Slot); `sub_7FFDA1` -> `sub_64FDFB` (Ladder/GradeDeco). |
| `CShopStageNew` (EnterShop / Init User) | `sub_6920EF` (`ca_part1.c:531539-531626`), `ca_part1.c:852308-852320` | Nạp Slot (`sub_64FD24`), CharDeco (`sub_64FCEC`), IDDeco (`sub_64FCCE`), và chỉ số variant nhân vật (`sub_64FBC1`) cho ô preview người chơi khi vào Shop. |
| `CGCouponShopDlg` | `ca_part2.c:180867-180967` | Cũng nhúng `CGameSlotAutoEmotion` tại `this+1248`: áp dụng Slot (`case 10 -> sub_64FAA4`), IDDeco (`case 6 -> sub_64FCDD`), Fanfare (`case 4/5 -> sub_64FAED`), Grade/LadderDeco (`case 28/29 -> sub_64FDF0/sub_64FDFB`), và variant nhân vật (`sub_64FBC1`). |
| `CIDDecoMan` | `sub_905199..sub_90547D` (`ca_part2.c:158027-158340`) | Format `"IDDeco_C%03d"` (`sub_905283`), `"IDDeco/%s"` (`sub_9053A3`), `"ObjectTable/%s"` (`sub_905336`), kiểm tra VFS hoặc tải bổ sung qua `sub_90547D`, vẽ frame qua `sub_9051DC`. Trong `Client/view/stage/shop/shop_stage_view.gd:112-113` lọc thêm tab `"IDDeco/IDDeco"` (5200) và `"IDDeco/Shop_IDDeco"` (5201). |

---

## 3. Bảng Tĩnh C (Đã Giải Từ IDA `ca_unpacked.exe.i64` — `0` `unknown` Còn Lại)

| Ký hiệu C | Vị trí C | Vai trò & Kiểu dữ liệu | Giá trị đã xác minh từ `ca_unpacked.exe.i64` |
| :--- | :--- | :--- | :--- |
| **`off_E48018`** | `CIconMan::sub_88A1B0` (`ca_part2.c:52445-52453`), gọi từ `sub_88ADDD` (`L53199-53205`) | Mảng `const char*[8]` đường dẫn icon fallback theo nhóm Emotion `a2` (`0..7` tương ứng `'A'..'H'`) khi `Icon/Emotion_%c%03dIcon` không tồn tại trong VFS. | **`0x00E48018` (8 con trỏ chuỗi):**<br>`[0]` (`0xC77344`): `"Shop/EmotSmile"`<br>`[1]` (`0xC77334`): `"Shop/EmotAngry"`<br>`[2]` (`0xC77324`): `"Shop/EmotLove"`<br>`[3]` (`0xC77314`): `"Shop/EmotSad"`<br>`[4]` (`0xC77304`): `"Shop/EmotGreet"`<br>`[5]` (`0xC772F4`): `"Shop/EmotShy"`<br>`[6]` (`0xC772E4`): `"Shop/EmotDance"`<br>`[7]` (`0xC772D0`): `"Shop/EmotSpecial"` |
| **`dword_C4890C`** | `CGameSlotAutoEmotion::sub_650EBC` (`ca_part1.c:481723`) & `sub_651505` (`ca_part1.c:482034`) | **Đính chính:** **không phải** mảng chuỗi prefix nhân vật (prefix `"Character/C00"`.. lấy từ `BomberAttr` qua `CBomberAttr::sub_971E0B` ở `ca_part2.c:249129`). Là mảng **`int32[10]`** (40 B ngay trước `"AutoEmotion\0"` @ `0x00C48934`) đánh chỉ số theo `char_id` `0..9` (`sub_971798(dword_E60844)` = `41 - type1(3) - type2(6) - type3(20) - type4(1) - type6(1) = 10`, gồm `type0(8) + type5(2)`) để chọn variant/sub-template truyền vào `sub_64FBC1` -> `CGOEmotionActor+156` (`sub_5ABA54`) & `CGOCharDecoratorSet` (`sub_5AA665`) -> `sub_5C8694`/`sub_5C59D6` (chỉ nối `"/%d"` khi `!= -1`). | **`0x00C4890C..0x00C48933` (`int32[10]`):**<br>**`[5, 6, 2, 2, 6, 0, 1, 3, 0, 0]`**<br>Đối chiếu `fx/Attr/BomberAttr/bomber_attr.json` thật:<br>`0(C00 Dao)=5`, `1(C01 Dizni)=6`, `2(C03 Mos)=2`, `3(C05 Ethi)=2`, `4(C04 Marid)=6`, `5(C06 Bazzi)=0`, `6(C02 Uni)=1`, `7(C07 Kephi)=3`, `8(C08 Sue)=0`, `9(C09 HooU)=0`. |
