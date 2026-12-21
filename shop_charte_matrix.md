# Ma Trận Reverse-Engineering: `Assets/charte` Trong Shop & Giải Quyết `unknown`

> **Nguồn đối chiếu:** Google Drive (`1c5JaZBb3dtOpDeSaGTJNq4Do98GTtX6o`), `ca_part1.c`, `ca_part2.c`, `assets_compact.txt` (3.756 mục dưới `charte/`), và `Client/` (`cosmetic_registry.gd`, `shop_stage_view.gd`, `go_avatar.gd`, `catalog_db.gd`, `bomb_deco_man.gd`).
> **Nguyên tắc:** Mọi đường dẫn, ID template, dòng C đều bám sát dữ liệu thật; các bảng `.rdata` / offset chưa được dump hoặc chưa truy vết nguồn khởi tạo được giữ nguyên là **`unknown`** (không đoán).

---

## 1. Kiến Trúc Nạp `Assets/charte` & Giải Mã `ObjectTable` / `IDDX`

### 1.1. Tổng quan thư mục `charte/` (3.756 mục trong `assets_compact.txt`, 3.695 record trong `manifest.json`)

Archive `charte` (`charte.idx` / `charte.idd`, hash `95551996`) được mount tại `sub_8E49D0` (`ca_part2.c:131685-131713`):

| Thư mục con | Số mục (`assets_compact.txt`) | Vai trò trong game & Shop |
| :--- | ---: | :--- |
| `charte/AvatarDeco/` | 1.565 | Trang phục/phụ kiện theo nhóm nhân vật (`A02`, `A06`, `A10` × mã part `10, 20, 21, 30, 40, 41, 50, 60`; gồm 803 `*LayerStatic`, 758 `*LayerAdjust`, và 4 thư mục bất thường). |
| `charte/CharDeco/` | 663 | Trang trí dùng chung (tiền tố `A, B, D, E, G`): 612 thư mục 4 hướng (`Down=160, Left=151, Right=151, Up=150`) và 51 mục không chia hướng (`Default`, kèm bất thường `CharDeco_A0052up`, `CharDeco_E0033icon`). |
| `charte/CharDecoAdj/` | 426 | Lớp tinh chỉnh cho 50 mẫu `CharDeco/*` (`A, D, E, G`; chia đôi 213 `LayerAdjust` + 213 `LayerStatic`). |
| `charte/BombDeco/` | 39 | Skin bóng nước `Bomb001`..`Bomb039`, nạp qua `CBombDecoMan` (`"BombDeco/Bomb%03d"`). |
| `charte/GradeDeco/` | 80 | Huy hiệu cấp bậc `GradeDeco_S001_01`..`GradeDeco_S004_10G` (cỡ nhỏ + bản `*G`). |
| `charte/LadderDeco/` | 10 | Cờ hiệu đấu hạng `LadderDeco_A`, `LadderDeco_A000`..`LadderDeco_A008`. |
| `charte/Icon/` | 899 | Toàn bộ icon Shop/Inventory (`Axx` 378, `CharDeco_` 256 + `charDeco_A0118icon` 1, `SetCharDeco_` 205, `Bomb` 39, `LadderDeco_` 8, `Super*` 7, `GradeDeco_` 4, `ExcCoupon` 1). |
| `charte/IDDX/` | 70 | 12 gói pack con (`A06_20_0005`.., `A10_30_0003`, `A10_50_0001`, `IconA06_10_0001icon`, `IconA10_10_0001icon`) gồm `index.bin`, `tail.bin`, `entry_XX`. |
| `charte/ObjectTable/` | 3 | Duy nhất 1 bảng `CharTEObjectTable` (`objecttable.json`, `raw.bin`, `[M]`). |
| `charte/manifest.json` | 1 | Metadata archive gốc (`total_records: 3695`, `header_count: 3695`). |

### 1.2. Kết quả giải mục `unknown/unsupported` trong `_report.json` & kiểm tra `IDDX` từ Google Drive

`_report.json` chỉ gắn cờ duy nhất **1** mục dưới `charte/` là `charte/ObjectTable/CharTEObjectTable` (`type: "unknown"`, `status: "unsupported"`). Khi kiểm tra trực tiếp trên Google Drive:

| Mục trên Drive | Trạng thái Drive | Nội dung thực tế & Bằng chứng C |
| :--- | :--- | :--- |
| **`charte/ObjectTable/CharTEObjectTable`** | **Đã giải mã (`converter_version: 2`, `status: "ok"`)** | `size = 204.713 B`, `type = "object_table"`, `objecttable.json` có **726 entries** (6 header nhóm `states: null` + **720 templates**). Được preload lúc khởi tạo tại `sub_5C8265` (`ca_part1.c:378895-378906`) qua `sub_5C6ABC` vào `dword_E60948`. |
| **`charte/IDDX/*`** (12 thư mục) | **Đã giải mã (`converter_version: 2`, `status: "ok"`)** | Ví dụ `IDDX/A06_20_0005/meta.json`: `type: "pack"`, `pack_entries: 158`, `payload_type: "sprites"`, `payload_entries: 4` (`entry_00..03` + `index.bin` + `tail.bin`). Code Shop C không đọc đường dẫn `IDDX/`, mà nạp trực tiếp qua `AvatarDeco/%s` và `Icon/%sicon`. |

Chi tiết **6 nhóm (726 entries)** trong `CharTEObjectTable/objecttable.json`:
1. **`_ForITE`** (13 = 1 header + 12 templates): `C00`, `C02_A..C`, `C06_A..C`, `C10_A..C`, `Chicken`, `Turtle1` (4 state đi bộ `00 Left`..`03 Down` -> `_ForITE/...`).
2. **`AvatarDeco`** (370 = 1 header + 369 templates): mỗi mục có 2 state `'00'` và `'01'` -> `AvatarDeco/Axx_xx_xxxx_0` / `_1`.
3. **`BombDeco`** (40 = 1 header + 39 templates): `Bomb001`..`Bomb039`, state `Default`.
4. **`CharDeco`** (251 = 1 header + 250 templates): gồm bản 4 hướng (`00 Left`..`03 Down` -> `CharDeco_...Left/Up/Right/Down`) và bản `Default`; trong đó **50 templates** trỏ sprite sang **`CharDecoAdj/CharDecoAdj_*`** (ví dụ `CharDeco/CharDeco_A0077` -> `CharDecoAdj/CharDecoAdj_A0077`).
5. **`GradeDeco`** (41 = 1 header + 40 templates): mỗi cấp có 3 state: `01 Small` -> `GradeDeco_Sxxx_xx`, `02 Large` -> `GradeDeco_Sxxx_xxG`, và **`03 Preview`** -> `GradeDeco/Shop_GradeDeco_Sxxx`.
6. **`LadderDeco`** (11 = 1 header + 10 templates): `LadderDeco_A`, `LadderDeco_A000`..`LadderDeco_A008`.

---

## 2. Ma Trận Cách Shop Dùng `Assets/charte`

### 2.1. Nạp Icon Vật Phẩm Trong Danh Sách Shop (`ShopItem` -> `CIconMan`)

Hàm phân giải đường dẫn icon trong `ShopItem` (`ca_part2.c:95155-95420`) nhánh theo `item_type` (`this + 5`) và gọi `CIconMan` (`ca_part2.c:52277-53250`):

| `item_type` | Nhóm vật phẩm | Hàm C (`File:Lines`) | Format chuỗi / Fallback | Đường dẫn đĩa `charte/Icon/...` & Lệch thực tế |
| :--- | :--- | :--- | :--- | :--- |
| `12` | `CharDeco` | `ca_part2.c:95251-95259` -> `sub_88AD68` / `sub_889F52` (`L52283-52286`) | `"Icon/CharDeco_%c%04dIcon"` (`a2+65`), fallback `sub_88A159` -> `aIconSlot000` | `charte/Icon/CharDeco_*icon` *(trên đĩa `icon` viết thường; riêng **`charDeco_A0118icon`** viết thường chữ `c`, và có 1 icon lạc nằm ở `charte/CharDeco/CharDeco_E0033icon`)*. |
| `14` | `BombDeco` | `ca_part2.c:95260-95267` -> `sub_88AD49` / `sub_889F3A` (`L52277-52280`) | `"Icon/Bomb%03dicon"`, fallback `sub_88A13C` -> `aIconSlot000` | `charte/Icon/Bomb001icon`..`Bomb039icon`. |
| `19` | `AvatarDeco` | `ca_part2.c:95280-95289` -> `sub_88AD8B` / `sub_889F71` -> `sub_58E3A8` (`ca_part1.c:330508-330529`) | `"Icon/%sicon"` với `sub_58E2DA` (`L330475`: `"A%02d_%2d_%04d"`), map slot `sub_58E281` (`0..9->10*i`, `10->21`, `11->41`, `12->22`), fallback `sub_88A176` -> `aIconSlot000` | `charte/Icon/A02_*icon`, `A06_*icon`, `A10_*icon` (378 mục; riêng 3 icon `A10_10_0005icon`, `A10_20_0010icon`, `A10_41_0004icon` bị đặt nhầm vào `charte/AvatarDeco/`). |
| `28` | `GradeDeco` | `ca_part2.c:95306-95309` -> `sub_88A04E` (`L52352-52355`) | `"Icon/GradeDeco_S%03dicon"` | `charte/Icon/GradeDeco_S*icon` (4 mục). |
| `29` | `LadderDeco` | `ca_part2.c:95310-95313` -> `sub_88A066` (`L52358-52361`) | `"Icon/LadderDeco_%c%03dicon"` (`a2/1000+64`, `a2%1000`) | `charte/Icon/LadderDeco_A*icon` (8 mục). |
| `27` & `0/2/5/6/13/15/20...` | Set / Item chuỗi raw | `ca_part2.c:95158-95205`, `95290-95305` -> `sub_88AB6F` / copy trực tiếp `this+8` | Dùng nguyên chuỗi icon lưu sẵn trong record `ShopItem` (`this+8`), case `27` fallback `aIconSlot000` | Phục vụ `SetCharDeco_*` (205 mục), `SuperBazzi`..`SuperUni` (7 mục), `ExcCoupon` (1 mục) trong `charte/Icon/`. |

### 2.2. Xem Trước & Khởi Tạo Trong Shop (`CShopStageNew`, `CGCouponShopDlg`, Các Lớp `CGO*`)

| Thành phần C | Vị trí (`File:Lines`) | Cơ chế xử lý `Assets/charte` trong Shop |
| :--- | :--- | :--- |
| **`CShopStageNew` (`PreviewSlot%d`)** | `ca_part1.c:842213-842328` | Mỗi ô preview tạo `CGOAvatar` (`v6[12]`) + `CGameSlotAutoEmotion` (`v6[11]`): `case 19` (`AvatarDeco`, `L842253`) gọi `sub_58F557` + `sub_58ED4D` + `PreviewSlot%d` + `sub_650619`; `case 12` (`CharDeco`, `L842293`) gọi `sub_64FCEC(v6[11], ...)`. |
| **`CShopStageNew` (`sub_802111` & Wrappers)** | `ca_part1.c:846606-846749`, `847255-847308`, `848498-848828` | Khi click mặc thử:<br>- `case 12` (`CharDeco`, `L848759`): `sub_7FFC2B` cập nhật **đồng thời** nhân vật thử đồ `CShopPlayWnd` (`sub_7F201D` -> `sub_59B9E1`) **và** `CGOCharDecoratorSet` (`sub_64FCEC` ở `this+19140`).<br>- `case 14` (`BombDeco`, `L848750`): `sub_7FFCCD` -> `sub_7F208A` gắn `BombDeco/Bomb%03d` cho nhân vật đặt bom.<br>- `case 19` (`AvatarDeco`, `L848719`): `sub_7FFE2E` -> `sub_58F557(this+10653)` (khung chân dung `aShopavatar` ở `L846748`).<br>- `case 20` (`L848744`): `sub_7FFC5E` -> `sub_7F2660` (`ca_part1.c:836185-836211`, áp `CharDeco` + pose lên `CShopPlayWnd`).<br>- `case 28` (`GradeDeco`, `L848739`): `sub_801F93` -> `sub_64FDD2`; `case 29` (`LadderDeco`, `L848732`): `sub_802052` -> `sub_64FDE1`.<br>- `sub_800698` (`L847255`) và `sub_8010E3` (`L847820`) dùng để gỡ/reset từng loại (`12, 14, 19, 20, 28, 29...`). |
| **`CShopStageNew` (EnterShop Init)** | `sub_6920EF` (`ca_part1.c:531604-531662`), `ca_part1.c:852265-852345` | Khi vào Shop, khởi tạo slot `CharDeco` (`sub_64FCEC`) và preload `BombDeco/Bomb%03d` đang trang bị qua `sub_59200F` + `sub_5C8694`; ngoài ra `sub_904200` (Grade icon) được gọi trong UI Shop tại `ca_part1.c:844717, 845736`. |
| **`CGCouponShopDlg`** | `ca_part2.c:179525-179610`, `180867-180967` | Nhúng `CGOAvatar` tại `this+5464` (`this+1366` DWORDs, tag `aGcouponshopdlg` ở `L179552`, gọi `sub_58F557` / `sub_58E914`) và `CGameSlotAutoEmotion` tại `this+1248` (`CharDeco` `case 12`, `GradeDeco` `case 28`, `LadderDeco` `case 29`). |
| **`CGOAvatar` (13-slot paper doll)** | `ca_part1.c:330439-331456` | `sub_58E4E0` format `"AvatarDeco/%s"`; `sub_58E9BC` kiểm tra VFS hoặc tải `ObjectTable/%s`; `sub_58EF7E` áp quy tắc đè slot bộ (`10->2,3`; `11->4,6`; `12->2,3,4,6`), kiểm tra tương thích nhóm nhân vật `sub_970BBC` và fallback mặc định (`3/1`, `6/1`, `3/10`). Trên đĩa có lỗi chính tả `A10_60_0009_0LayerStaitc`. |
| **`CGOCharDecoratorSet`** | `ca_part1.c:351371-352999` | 9 slot trang trí (stride `212 B`, slot `8` dành cho bom). `sub_5AA4B6` format `"CharDeco_%c%04d"` (khi `char_id == -1/-2`) hoặc `"C%02d_CharDeco_%c%04d"`; `sub_5AA70A` ghép `"CharDeco/%s"`; `sub_5AA780` kiểm tra VFS/tải `ObjectTable/%s`. Trên đĩa có typo `CharDeco_A0052up`. |
| **`CBombDecoMan`** | `ca_part1.c:333426-333550` | `sub_591EEF` + `sub_591F35` format `"Bomb%03d"` -> `"BombDeco/Bomb%03d"`; `sub_59200F` kiểm tra `CharTEObjectTable` hoặc tải động `"ObjectTable/Bomb%03d"`. |
| **`CGradeIconEffector` / `CGradeIconTab`** | `ca_part2.c:156992-157872` | `sub_904795` format `"GradeDeco_S%03d_%02d"` (`this[10]` chuyển giữa `sub_904200` / `sub_904251`); `sub_904EB9` format `"LadderDeco_%c%03d"` (`a2 > 1000`, fallback `aLadderdecoA000`). |

### 2.3. Hiện Trạng Trên `Client/` (Godot)

- `Client/sim/meta/avatar/go_avatar.gd`, `Client/sim/bomb/bomb_deco_man.gd`, `Client/sim/runtime/cosmetic_registry.gd`, `Client/view/catalog_db.gd`, `Client/view/gfx/ca_avatar_renderer.gd`, `Client/view/gfx/ca_game_slot_view.gd` và `Client/view/stage/shop/shop_stage_view.gd` đã ánh xạ cả 6 nhóm (`AvatarDeco`, `CharDeco`, `CharDecoAdj`, `BombDeco`, `GradeDeco` + `*G`, `LadderDeco`) và chuẩn hóa hậu tố `LayerStatic` / `LayerAdjust` / hướng `Down,Up,Left,Right`.
- Lưu ý khác biệt cần giữ đồng bộ từ C: Shop C dùng `CharDeco` + `CShopPlayWnd` khi bấm thử ở danh sách và tách `SetCharDeco_*` / `Super*` / `ExcCoupon` bằng đường dẫn `Icon/*` trực tiếp; đồng thời cần lookup không phân biệt hoa/thường và xử lý các lỗi chính tả trên đĩa (`A10_60_0009_0LayerStaitc`, `CharDeco_A0052up`, `charDeco_A0118icon`).

---

## 3. Kết Quả Giải Các Mục `unknown` Trước Đó (Đã Xác Minh 100%)

| Ký hiệu / Offset C | Vị trí C | Kết quả đã giải & Bằng chứng xác minh | Trạng thái |
| :--- | :--- | :--- | :--- |
| **`off_E48CA0`** | `ca_part1.c:380051`, `ca_part2.c:118258-118402` (`sub_8D5617`), `ca_part2.c:118866-118912` | Mảng `const char*` 2 phần tử xác định từ chính nhánh vẽ C:<br>- Index **`0`** (`v66 == 0` / `v35 == 0`) gọi `sub_A325B0` (blit RLE thường, **không** đổi màu HLS) -> **`"LayerStatic"`**.<br>- Index **`1`** (`v66 == 1` / `v35 == 1`) gọi `CWriteRLEModifyHLS` (`sub_A32B90` / `sub_A32990` với `qword_E48CA8`, `dbl_E48D10`, `dbl_E48D78`) -> **`"LayerAdjust"`**.<br>Khớp hoàn toàn với `aLayerstatic` (`ca_part1.c:378831, 380028`) và vòng lặp `off_E48CA0[v5 % 2]` ở `ca_part1.c:380051`. | **Đã giải (`resolved`)** |
| **`sub_8D8A48()+528` & `+604`** | Constructor `CFxImageLib` (`ca_part2.c:123056-123067`), `sub_904200` / `sub_904251` (`ca_part2.c:156992-157059`), Shop UI (`ca_part1.c:844717, 845736`) | Constructor `CFxImageLib` gán trực tiếp:<br>- **`+528`** (`aLadderSmallLd`) = **`fx/Ladder/Small_LD`** (Google Drive `1-XlN5-mdY9zhc-iISt_cLW41ABJzxiHu`, `status: "ok"`, `15 frames`, 228×16 — khớp index `0..9` cho rank `1..10`, `10..14` cho `101..105`, `0` cho `106`).<br>- **`+604`** (`aLadderBigLd`) = **`fx/Ladder/Big_LD`** (Google Drive `1cM4GEhpAPIdmsF1MiePTPdQeQVITiZ9Z`, `status: "ok"`, `10 frames`, 436×16 — `sub_904251` dùng `0..9` cho `1..10`, và fallback về `+528` cho `101..105`).<br>*(Lưu ý: `fx/Ladder/` không có trong `assets_compact.txt` nhưng đã có bản giải mã đầy đủ trên Google Drive.)* | **Đã giải (`resolved_from_drive`)** |

