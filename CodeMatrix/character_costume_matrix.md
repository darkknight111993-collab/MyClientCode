# Ma Trận Reverse-Engineering: Character (`fx/Character`, `BomberAttr`, `emote/Character`) & Trang Phục (`charte/AvatarDeco`, `CharDeco`, `CharDecoAdj`, `BombDeco`, `SetCharDeco`)

> **Nguồn đối chiếu:** `ca_part1.c`, `ca_part2.c`, `assets_compact.txt`, `Client/data/bomber_attr.json` (41 nhân vật), `Client/data/item_master_table.json` (2.115 mục), `Client/data/enums/gameplay_enums.gd`, `Client/sim/runtime/character_catalog.gd`, `Client/sim/meta/avatar/go_avatar.gd`, `Client/sim/runtime/cosmetic_registry.gd`, `Client/sim/runtime/app_context.gd`, và tham chiếu đối chiếu chéo từ `bomber_tree_matrix.md` / `shop_charte_matrix.md`.
> **Nguyên tắc:** Mọi địa chỉ hàm C, dòng mã, số lượng thư mục đĩa, quy tắc đè slot và xung đột Godot đều trích xuất trực tiếp từ file thật trong repo. Các bảng `.rdata` chưa dump hoặc dữ liệu chưa xác minh được ghi rõ **`unknown`** (không suy diễn).

---

## 1. Tổng Quan Asset Nhân Vật & Trang Phục (`assets_compact.txt` vs `item_master_table.json`)

| Thư mục / Nguồn dữ liệu | Số mục (`assets_compact.txt`) | Số mục (`item_master_table.json`) | Vai trò & Cấu trúc chính |
| :--- | ---: | ---: | :--- |
| **`fx/Character/`** | **2.186** | 19 (`Character/*`) | Sprite nhân vật gốc (`C00..C18`, `N01..N19`, `Z01`, `B01`), cộng `FaceTag`, `Snow*`, `bula*`, `remain_aft01..04`. |
| **`fx/StaticChar/`** | **10** | — | 10 animation Nhím biến hình (`Hedgehog-{Blink,Cry,Die,Faint,Hurrah,Slide,WalkDown,WalkLeft,WalkRight,WalkUp}`). |
| **`fx/Prepare/`** | **137** | — | Ảnh/UI chọn nhân vật & phòng chờ (`AIBattle_SelChara*`, `AIBattleSeason2_SelChara_{Boy,Girl}*`, `PRE_SelChara*`, `S_Selrandom`, `CAStage*`). |
| **`emote/Character/`** | **1.370** | — | Biểu cảm nhân vật `C00..C11` (`EmotionA..H*`, `LayerStatic` + `LayerAdjust`; **không có `C12/C13`** vì remap ở C). |
| **`charte/AvatarDeco/`** | **1.565** | **373** | Trang phục paper-doll theo nhân vật (`A02`, `A06`, `A10` × mã part `10,20,21,30,40,41,50,60` × `_0/_1` × `LayerStatic/LayerAdjust` = **402 item duy nhất** + 4 bất thường). |
| **`charte/CharDeco/`** | **663** | **250** | Trang trí dùng chung (`A, B, D, E, G`; **205 ID chuẩn** + 3 ID có `_Dir` + 2 bất thường; gồm 4 hướng `Down/Left/Right/Up` & bản không hướng). |
| **`charte/CharDecoAdj/`** | **426** | *(gộp trong `CharDeco`)* | Lớp tinh chỉnh 2 tầng `LayerStatic/LayerAdjust` cho `CharDeco` (`A, D, E, G`; **53 ID chuẩn** + 1 bất thường `A136`). |
| **`charte/BombDeco/`** | **39** | **39** | Skin bóng nước `Bomb001..Bomb039`. |
| **`charte/GradeDeco/`** | **80** | — | Huy hiệu cấp `GradeDeco_S001..S004_01..10` (+ `*G`). |
| **`charte/LadderDeco/`** | **10** | — | Cờ hiệu đấu hạng `LadderDeco_A`, `A000..A008`. |
| **`charte/Icon/`** | **899** | — | `A02` (76), `A06` (136), `A10` (166), `CharDeco_` (256 + 1 chữ thường `charDeco_A0118icon`), `SetCharDeco_` (205: `0001..0205`), `Bomb` (39), `LadderDeco_` (8), `Super*` (7), `GradeDeco_` (4), `ExcCoupon` (1). |
| **`charte/IDDX/`** | **70** | — | 12 gói sub-pack (`A06_20_0005, 0007, 0008`, `A06_30_0004, 0005`, `A06_41_0002`, `A06_50_0002`, `A06_60_0003`, `A10_30_0003`, `A10_50_0001`, `IconA06_10_0001icon`, `IconA10_10_0001icon`). |
| **`fx/MotionBlur/*`** | *(nằm trong `fx/`)* | **23** | Vệt chạy (`RainbowBlur`, `StripeBlur`, `ShinyBlur`, `HeartBlur`, `CloverBlur`, `StarBlur`, `BigStarBlur`, `RoseBlur`, `FireBlur`, `SnowBlur`, ...). |

---

## 2. Ma Trận Toàn Bộ 41 Nhân Vật (`BomberAttr`, Sprite `fx/Character/`, `emote/Character/`, AvatarDeco & Chỉ Số)

`CBomberAttr::sub_9710C1` (`ca_part2.c:248503-248507`) cấp phát **43 slot** (`id = 0..42`, stride `412 B`); `Client/data/bomber_attr.json` chứa **41 entry** (bỏ trống `id = 19, 40`, trùng `Character/C15` ở `id = 15` và `id = 39`).

### 2.1. Nhân Vật Chơi Được — Core (`C00..C07`) & Extended (`C08..C18`)

| ID (`BomberAttr`) | Code | Phần thân (`fx/Character/`) | Số thư mục (`St`/`Adj`) | Anim đặc trưng (`vs C00: 22 anim`) | `emote/Character/` (thư mục & remap) | `AvatarDeco` đĩa & `sub_970BBC` | `sub_970B60` (Remap) | Chỉ số (Spd / Bomb / Pwr: init→max) |
| :---: | :---: | :--- | :---: | :--- | :---: | :--- | :---: | :---: |
| **`0`** | `C00` | 1 phần (`_A`) | 44 (`22`/`22`) | Gốc 22 anim* | 168 (`A..H`) + 2 `H041_` | Không có `A00` trên đĩa | `-1` | 5→7 / 1→10 / 1→7 |
| **`1`** | `C01` | 1 phần (`_A`) | 44 (`22`/`22`) | Giống `C00` | 154 (`A..H`) + 2 `H041_` | Không có `A01` trên đĩa | `-1` | 4→8 / 2→7 / 1→9 |
| **`2`** | `C02` | **3 phần (`_A,_B,_C`)** | 91 (`54`/`37`) | Giống `C00` | 164 (`A..H`) + 2 `H041_` | **`A02`: 329 thư mục (83 item)** | `-1` | 5→8 / 1→6 / 2→7 |
| **`3`** | `C03` | 1 phần (`_A`) | 44 (`22`/`22`) | Giống `C00` | 158 (`A..H`) + 2 `H041_` | Không có `A03` trên đĩa | `-1` | 5→8 / 1→8 / 1→5 |
| **`4`** | `C04` | 1 phần (`_A`) | 44 (`22`/`22`) | Giống `C00` | 162 (`A..H`) + 2 `H041_` | Không có `A04` trên đĩa | `-1` | 4→8 / 2→9 / 1→6 |
| **`5`** | `C05` | 1 phần (`_A`) | 44 (`22`/`22`) | Giống `C00` | 154 (`A..H`) + 2 `H041_` | Default C `A05_30_0001` (**thiếu đĩa**) | `-1` | 4→8 / 1→10 / 1→8 |
| **`6`** | `C06` | **3 phần (`_A,_B,_C`)** | 88 (`35`/`53`) | Giống `C00` | 170 (`A..H`) + 2 `H041_` | **`A06`: 575 thư mục (149 item)** | `-1` | 5→9 / 1→6 / 1→7 |
| **`7`** | `C07` | 1 phần (`_A`) | 44 (`22`/`22`) | Giống `C00` | 152 (`A..H`) + 2 `H041_` | Không có `A07` trên đĩa | `-1` | 4→8 / 1→9 / 2→8 |
| **`8`** | `C08` | **3 phần (`_A,_B,_C`)** | 101 (`60`/`41`) | `+Img_{A,B,C}_{0,1}` (28) | 20 (`A..H`) | Không có `A08` trên đĩa | `8` | 5→8 / 1→8 / 1→8 |
| **`9`** | `C09` | **3 phần (`_A,_B,_C`)** | 101 (`60`/`41`) | `+Img_{A,B,C}_{0,1}` (28) | 16 (`A..H`) | Không có `A09` trên đĩa | `9` | 5→8 / 1→8 / 1→7 |
| **`10`** | `C10` | **3 phần (`_A,_B,_C`)** | 74 (`54`/`20`) | Giống `C00` | 20 (`A..H`) | **`A10`: 657 thư mục (170 item)**; default C `A10_60_0001` | `4` | 4→8 / 2→9 / 2→8 |
| **`11`** | `C11` | **3 phần (`_A,_B,_C`)** | 91 (`54`/`37`) | Giống `C00` | 16 (`A..H`) | Không có `A11` trên đĩa | `7` | 5→9 / 1→8 / 1→7 |
| **`12`** | `C12` | **3 phần (`_A,_B,_C`)** | 97 (`57`/`40`) | **`+Flag`** (23) | **Remap -> `C06`** (`sub_970B60`) | **Dùng chung `A06`** (`sub_970BBC(6,12)=1`) | `6` | 4→8 / 1→9 / 2→9 |
| **`13`** | `C13` | **3 phần (`_A,_B,_C`)** | 91 (`54`/`37`) | Giống `C00` | **Remap -> `C00`** (`sub_970B60`) | Không có `A13` trên đĩa | `0` | 6→9 / 1→8 / 1→7 |
| **`14`** | `C14` | 1 phần (`_A`) | 42 (`21`/`21`) | `-BlinkSmall` (21) | `-1` (không có đĩa) | Cho phép `A05` (`sub_970BBC(5,14)=1`); default C `A05_30_0010` (**Godot bug: `A14_30_0010`**) | `5` | 4→8 / 1→9 / 2→8 |
| **`15`** | `C15` | 1 phần (`_A`) | 42 (`21`/`21`) | `-BlinkSmall` (21) | `-1` (không có đĩa) | Cho phép `A08` (`sub_970BBC(8,15)=1`; thiếu đĩa) | `8` | 4→8 / 2→9 / 1→8 |
| **`16`** | `C16` | 1 phần (`_A`) | 44 (`22`/`22`) | **`+Attack`**, `-BlinkSmall` (22) | `-1` (không có đĩa) | Không có `A16` trên đĩa | `-1` | 5→8 / 2→8 / 1→8 |
| **`17`** | `C17` | **3 phần (`_A,_B,_C`)** | 88 (`35`/`53`) | Giống `C00` | `-1` (không có đĩa) | Không có `A17` trên đĩa | `-1` | 5→8 / 1→8 / 2→7 |
| **`18`** | `C18` | **3 phần (`_A,_B,_C`)** | 101 (`60`/`41`) | `+Img_{A,B,C}_{0,1}` (28) | `-1` (không có đĩa) | Không có `A18` trên đĩa | `-1` | 5→9 / 1→8 / 1→7 |

> \* **22 animation chuẩn của `C00`:** `Blink`, `BlinkSmall`, `Die`, `Dril`, `Faint`, `Ghost`, `GhostInOut`, `Hurrah`, `Portrait`, `PortraitDie`, `RideDown/Left/Right/Up`, `SlideJump`, `SlideRide`, `Start`, `Throw`, `WalkDown/Left/Right/Up`.
> \*\* **Đính chính `BomberAttr` thật (`Client/Assets/fx/Attr/BomberAttr/bomber_attr.json`) vs `Client/data/bomber_attr.json` (lỗi ánh xạ của Godot!):** Bảng 2.1 phía trên được tổng hợp từ bản **`Client/data/bomber_attr.json` bị gán tuần tự sai `0..18 -> C00..C18`**. Trong binary gốc **`Client/Assets/fx/Attr/BomberAttr/bomber_attr.json`** (41 mục trong 43 slot `0..42`):
> - `0..7` (`type=0` core): `0=C00 (Dao)`, `1=C01 (Dizni)`, `2=C03 (Mos)`, `3=C05 (Ethi)`, `4=C04 (Marid)`, `5=C06 (Bazzi)`, `6=C02 (Uni)`, `7=C07 (Kephi)`
> - `8..9` (`type=5` special): `8=C08 (Sue)`, `9=C09 (HooU)`
> - `10..15` (`type=2` upgrades): `10=C10 (L.Marid)`, `11=C11 (L.Kephi)`, `12=C12 (S.Uni)`, `13=C13 (L.Dao)`, `14=C17 (S.Bazzi)`, `15=C18 (S.Sue)`
> - `16..18` (`type=1` extended): `16=C14 (Lodumani)`, **`17=C15 (Santa playable, type=1)`**, `18=C16`
> - `19`: ô trống ranh giới giữa playable (`0..18`) và NPC (`20..39`)
> - `20..39` (`type=3` NPC): `20..38=N01..N19`, **`39=C15 (Santa NPC, type=3, stats 6/9, 3/9, 3/7)`**
> - `40`: ô trống ranh giới giữa NPC (`20..39`) và transform mode (`41=Z01 type=4`, `42=B01 type=6`).
> *(Vì thế ghi chú cũ `bomber_tree_matrix.md:164` viết `17 & 39` là `C15` mới là ĐÚNG theo binary thật; `15=C15` là lỗi của `Client/data/bomber_attr.json`.)*

### 2.2. NPC / AI Battle / Event / CAHero (`N01..N19`, `C15` id=39) & Mode Đặc Biệt (`Z01`, `B01`)

| ID | Code | Vai trò C++ (`character_catalog.gd` / `sub_970EBC`) | Thư mục `fx/Character/` (`St`/`Adj`) | Anim đặc trưng (`vs C00`) | Chỉ số (Spd / Bomb / Pwr) | Ghi chú `GameplayEnums` / `AvatarDeco` |
| :---: | :---: | :--- | :---: | :--- | :---: | :--- |
| **`20..23`** | `N01..N04` | AI Battle Mùa 1 (selectable) | 42 mỗi mã (`21`/`21`, chỉ `_A`) | `-BlinkSmall` (21) | 3→6..7 / 1→5..6 / 1..2→5 | `N02, N03` kiêm Boss CAHero |
| **`24..25`** | `N05..N06` | Event NPC (`sub_970EBC` = 1 luôn bật) | 42 mỗi mã (`21`/`21`, chỉ `_A`) | `-BlinkSmall` (21) | 6→9 / 3→9 / 3→7 | Không chọn ở Prepare |
| **`26..27`** | `N07..N08` | Event NPC (`sub_970EBC` khi `!sub_40176C()`) + CAHero Boss | 42 mỗi mã (`21`/`21`, chỉ `_A`) | `-BlinkSmall` (21) | `N07`: 7→10/3→10/3→10; `N08`: 6→9/3→9/3→7 | Không chọn ở Prepare |
| **`28..31`** | `N09..N12` | AI Battle Mùa 2 — Girl Idol (selectable) | 42 mỗi mã (`21`/`21`, chỉ `_A`) | `-BlinkSmall` (21) | 3→6..7 / 1→5..6 / 1..2→5 | `N10` kiêm Boss CAHero |
| **`32..35`** | `N13..N16` | AI Battle Mùa 3 — Boy Idol (selectable) | 42 mỗi mã (`21`/`21`, chỉ `_A`) | `-BlinkSmall` (21) | 3→6..7 / 1→5..6 / 1..2→5 | `N15` kiêm Boss CAHero |
| **`36`** | `N17` | Event Stalker (FatStalker) + CAHero Boss | 42 (`21`/`21`, chỉ `_A`) | `-BlinkSmall` (21) | 3→6 / 1→5 / 2→5 | Không chọn ở Prepare |
| **`37`** | `N18` | Event NPC (`sub_970EBC` khi `!sub_40176C()`) + CAHero Boss | **44** (`22`/`22`, chỉ `_A`) | **`+Attack`**, `-BlinkSmall` (22) | 5→9 / 2→9 / 2→8 | FighterOfLegend |
| **`38`** | `N19` | CAHero Boss (WhiteAngel) | 42 (`21`/`21`, chỉ `_A`) | `-BlinkSmall` (21) | 7→10 / 3→10 / 3→10 | Chỉ số max 10/10/10 |
| **`39`** | `C15` | Event NPC Santa (AI Battle Mùa 2) | *(dùng chung `C15`)* | *(dùng chung `C15`)* | 3→6 / 1→5 / 2→5 | Trùng `Character/C15` với `id=15` |
| **`41`** | `Z01` | Zombie mode (`CGOZombieBomber`, `sub_597432(41)`) | 13 (`12`/`1`, chỉ `_A`) | 12 anim (`+Stone`, bỏ Ride/Ghost/Throw/Dril/BlinkSmall) | 6→9 / 1→6 / 1→6 | **Ẩn/reset trang phục người**. **`GameplayEnums` gán lệch = `102`** |
| **`42`** | `B01` | IamBoss mode (`CGOIamBossBomber`, `sub_597432(42)`) | 33 (`30`/`3`, chỉ `_A`) | 22 anim (`AttackB_*`, `BeforeAttackB`, `BlinkDisplay`, `HurrahWin`, `Jump_*`, `Locking`, `Walking*`) | 5→8 / 2→10 / 3→10 | **Ẩn/reset trang phục thường**. **`GameplayEnums` gán lệch = `100`** |
| **`—`** | `bula` | Vật thể thu thập/ăn trong chế độ Bula (`CBulaComponent`; `ObjectTable` `id:57` `Character/Bula`, `id:361` `Game/Bula`, state `00 Empty`, `01 Edible`, `02 Eaten`) | 4 (`bula*`, `bula_ani*`; kèm `Tile15/bula_ani`, `Tile15/bula_stop`) | — | Không áp dụng (không phải nhân vật chơi được) | Không có trong `bomber_attr.json`; `GameplayEnums` gán synthetic **`101`** |
| **`19, 40`** | `—` | Ô trống ranh giới trong `BomberAttr` (`43` slot): `19` tách playable (`0..18`) khỏi NPC (`20..39`); `40` tách NPC (`20..39`) khỏi transform mode (`41=Z01`, `42=B01`) | — | — | Không áp dụng | Đã xác minh từ `Client/Assets/fx/Attr/BomberAttr/bomber_attr.json` |

---

## 3. Ma Trận `AvatarDeco` (13 Slot `CGOAvatar`) & Phân Bố Thật Trên Đĩa (`charte/AvatarDeco/`)

Hàm định dạng & map slot C++:
- **`sub_58E281(slot)`** (`ca_part1.c:330439-330450`): `0..9 -> 10*slot`, `10 -> 21`, `11 -> 41`, `12 -> 22`.
- **`sub_58E2DA`** (`ca_part1.c:330468-330476`): `"A%02d_%2d_%04d"` (tách 2 chữ số từ `BomberAttr` tại offset `+11/+12`).
- **`sub_58E4E0`** (`ca_part1.c:330580`): `"AvatarDeco/%s"`; **`sub_58E3A8`** (`L330508`): `"Icon/%sicon"`; **`sub_58E410`** (`L330532`): `"ObjectTable/%s"`.

| Slot `CGOAvatar` | Mã số (`sub_58E281`) | Vai trò / Lớp ghi đè (`sub_58EF7E`) | `A02` (item đĩa / master) | `A06` (item đĩa / master) | `A10` (item đĩa / master) | Tổng item duy nhất trên đĩa |
| :---: | :---: | :--- | :---: | :---: | :---: | :---: |
| **`0`** | `00` | Base thân `Character/<Code>_A` | — | — | — | — |
| **`1`** | `10` | Phụ kiện lưng / nón-tóc (`SLOT_BACK_ACC`) | 11 / 10 | 24 / 22 | 29 / 26 | **64** (`0001..1002`) |
| **`2`** | `20` | Base đầu `Character/<Code>_B` / đồ đầu (`SLOT_HEAD_B`) | 0 / 0 | 27 / 24 | 28 / 27 | **55** (`0001..1003`) |
| **`3`** | `30` | Mặt / phụ kiện mặt (`SLOT_FACE_ACC`; default C: `char 5, 14`) | 0 / 0 | 7 / 8 | 3 / 3 | **10** (`0001..0008`) |
| **`4`** | `40` | Base áo `Character/<Code>_C` / thân (`SLOT_BODY_C`) | 0 / 0 | 5 / 5 | 5 / 5 | **10** (`0001..0005`) |
| **`5`** | `50` | Mắt / kính (`SLOT_EYE_ACC`) | 3 / 3 | 7 / 7 | 7 / 6 | **17** (`0001..1001`) |
| **`6`** | `60` | Trang phục thân (`SLOT_CLOTH_ACC`; default C: `char 10`) | 0 / 0 | 7 / 7 | 16 / 15 | **23** (`0001..5005`) |
| **`7, 8, 9`** | `70, 80, 90` | Tay / Chân / Phụ kiện phụ | 0 / 0 | 0 / 0 | 0 / 0 | **0** |
| **`10`** | **`21`** | **Set Đầu** (`SLOT_SET_HEAD`) — **ghi đè slot `2, 3`** | 34 / 31 | 28 / 26 | 34 / 31 | **96** (`0001..1003`) |
| **`11`** | **`41`** | **Set Thân** (`SLOT_SET_BODY`) — **ghi đè slot `4, 6`** | 35 / 32 | 44 / 39 | 48 / 46 | **127** (`0001..1004`) |
| **`12`** | **`22`** | **Full Set** (`SLOT_SET_FULL`) — **ghi đè slot `2, 3, 4, 6`** | 0 / 0 | 0 / 0 | 0 / 0 | **0** |
| **Tổng** | — | — | **83 item** (329 dir) | **149 item** (575 dir) | **170 item** (657 dir) | **402 item (1.561 chuẩn + 4 dị thường = 1.565)** |

> Ghi chú: `item_master_table.json` có tổng cộng **373 mục `AvatarDeco`** (`A02: 76`, `A06: 138`, `A10: 159`, đã bao gồm `A02_50_0001..0003`).
> **Đối chiếu Icon ↔ Sprite (`charte/Icon/` vs `charte/AvatarDeco/`):**
> - **7 `icon_only`** (không có thư mục sprite trong `AvatarDeco/`): `A06_20_0007`, `A06_30_0004`, `A06_41_0002`, `A06_50_0002` *(cả 4 nằm trong `charte/IDDX/`)*; và `A10_10_0007`, `A10_20_0014`, `A10_41_0008` *(không có trong `IDDX/`)*.
> - **31 `sprite_only`** (không có icon Shop): đa số là ID mặc định/nội bộ `1001..1004` và `5005` (`A02`: 7, `A06`: 17, `A10`: 7).
> - **24 item thiếu bộ 4 (`_0/_1 × LayerStatic/LayerAdjust`):** 1 item có 1 dir (`A10_10_0004`), 21 item có 2 dir (chỉ `LayerStatic`), 2 item có 3 dir (`A02_41_1001`, `A06_10_0001`).

---

## 4. Ma Trận Loại Trừ Lẫn Nhau (`sub_8BE9E1`, `ca_part2.c:97653-97867`)

Được gọi trực tiếp từ `CGOAvatar::sub_58EE0D` (`ca_part1.c:331080`) và Shop/Equip để tự động gỡ các slot xung đột giữa **`item_type = 12` (`CharDeco`)** và **`item_type = 19` (`AvatarDeco`)**:

| Item vừa mặc (`item_type`, `slot`) | Các slot `AvatarDeco` (`item_type = 19`) bị gỡ | Các slot `CharDeco` (`item_type = 12`) bị gỡ | Vị trí C (`ca_part2.c`) |
| :--- | :--- | :--- | :--- |
| **`(12, 0)`** (`CharDeco` slot 0) | `4, 6, 11, 12` | `1` | `L97671-97692` |
| **`(12, 1)`** (`CharDeco` slot 1) | `6, 11, 12` | `0` | `L97693-97709` |
| **`(12, 3)`** (`CharDeco` slot 3) | `3, 10, 12` | `4` | `L97710-97726` |
| **`(12, 4)`** (`CharDeco` slot 4) | — | `3` | `L97728-97732` |
| **`(19, 2)`** (`AvatarDeco` slot 2 / `20`) | `10, 12` | — | `L97738-97744` |
| **`(19, 3)`** (`AvatarDeco` slot 3 / `30`) | `10, 12` | `3` | `L97745-97759` |
| **`(19, 4)`** (`AvatarDeco` slot 4 / `40`) | `11, 12` | `0` | `L97760-97768` |
| **`(19, 6)`** (`AvatarDeco` slot 6 / `60`) | `11, 12` | `0, 1` | `L97769-97787` |
| **`(19, 10)`** (`AvatarDeco` Set Đầu / `21`) | `2, 3, 12` | `3` | `L97851-97866` |
| **`(19, 11)`** (`AvatarDeco` Set Thân / `41`) | `4, 6, 12` | `0, 1` | `L97791-97808` |
| **`(19, 12)`** (`AvatarDeco` Full Set / `22`) | `2, 3, 4, 6, 10, 11` | `0, 1, 3` | `L97811-97849` |

*(Ghi chú: `go_avatar.gd` hiện mới xử lý ghi đè hiển thị `10->2,3`, `11->4,6`, `12->2,3,4,6` trong `resolve_composite_layers()`, **chưa port `sub_8BE9E1`** để gỡ chéo slot `CharDeco` ↔ `AvatarDeco`.)*

---

## 5. Ma Trận `CharDeco`, `CharDecoAdj`, `BombDeco`, `GradeDeco`, `LadderDeco`, `SetCharDeco` & `MotionBlur`

| Nhóm | Tiền tố / Phân loại | Số lượng đĩa (`assets_compact.txt`) | `item_master_table.json` | Hàm C & Đường dẫn / Slot | Ghi chú kỹ thuật & Dị thường đĩa |
| :--- | :--- | :--- | ---: | :--- | :--- |
| **`CharDeco`** | `A, B, D, E, G` (`Down/Left/Right/Up` + không hướng) | **663 dir** (**205 ID chuẩn**: `A:97, B:17, D:6, E:30, G:55`; hướng: `Down=157, Left=148, Right=148, Up=147, NO_DIR=49`) | **250** (`A:140, B:19, D:7, E:27, G:57`) | `CGOCharDecoratorSet` (`ca_part1.c:352600-352752`): `"CharDeco_%c%04d"` hoặc `"C%02d_CharDeco_%c%04d"`, 9 slot (stride `212 B`, slot `8` là bom) | 12 dir có gạch dưới (`CharDeco_B0009..B0011_{Down,Left,Right,Up}`), 1 sai hoa/thường (`CharDeco_A0052up`), 1 icon lạc (`CharDeco_E0033icon`). |
| **`CharDecoAdj`** | `A, D, E, G` (`LayerStatic` + `LayerAdjust`) | **426 dir** (**53 ID chuẩn**: `A:45, D:1, E:5, G:2`; `209 St + 209 Adj`) | *(gộp trong `CharDeco`)* | `CharTEObjectTable` ánh xạ 50 template `CharDeco/*` sang `CharDecoAdj/CharDecoAdj_*` | 8 dir thiếu số `0` đầu: `CharDecoAdj_A136{Down,Left,Right,Up}{LayerAdjust,LayerStatic}`. |
| **`BombDeco`** | `Bomb001..Bomb039` | **39 dir** (+ 39 Icon) | **39** | `CBombDecoMan` (`ca_part1.c:333426-333550`): `"BombDeco/Bomb%03d"` | — |
| **`GradeDeco`** | `S001..S004 × 01..10` (+ `*G`) | **80 dir** (+ 4 Icon) | — | `CGradeIconEffector` (`ca_part2.c:156992-157872`): `"GradeDeco_S%03d_%02d"` | Kèm `fx/Ladder/Small_LD` & `Big_LD` (`sub_8D8A48()+528/+604`). |
| **`LadderDeco`** | `A`, `A000..A008` | **10 dir** (+ 8 Icon) | — | `sub_904EB9`: `"LadderDeco_%c%03d"` (fallback `aLadderdecoA000`) | — |
| **`SetCharDeco`** | `SetCharDeco_0001..0205icon` | **205 Icon** | — | `ShopItem` raw icon string (`ca_part2.c:95158-95205`) | Chỉ tồn tại icon gói bộ đồ dưới `charte/Icon/`. |
| **`MotionBlur`** | `RainbowBlur`, `StripeBlur`, `ShinyBlur`, ... | *(thuộc `fx/MotionBlur/`)* | **23** | `CGOBomber` `@+3680`, `+5408..+6128` (`RainbowBlur*`/`StripeBlur*`) | Gắn vào `SLOT_MOTION_BLUR = 11` trong `CosmeticRegistry`. |

---

## 6. Xung Đột & Lỗi Thực Tế C++ ↔ Godot (`Client/`) + Mục `unknown`

### 6.1. Sai Lệch Đã Xác Minh Giữa Binary C Và `Client/` (Cần Lưu Ý Khi Fix)

| Mức độ | Vị trí Godot | Hành vi Godot hiện tại | Hành vi C gốc / Dữ liệu đĩa thật |
| :---: | :--- | :--- | :--- |
| **Cao** | `Client/sim/runtime/cosmetic_registry.gd:696-705` | `get_char_body_group()` gộp `C00/01/02→A02`, `C03/04/06→A06`, `C05/07→A10`, `_→A02`. | **`sub_970BBC` (`ca_part2.c:248260-248281`) & `go_avatar.gd:82-91`** chỉ cho phép `item_char_id == current_char_id`, plus `12←6`, `14←5`, `15←8`. Mặc `A02_*` cho `C00`/`C01` bị `go_avatar.gd:231` từ chối! |
| **Cao** | `Client/data/enums/gameplay_enums.gd:47-49` | Gán `CHAR_B01 = 100`, `CHAR_BULA = 101`, `CHAR_Z01 = 102`. | `BomberAttr` & `CharacterCatalog` dùng **`CHAR_Z01 = 41`**, **`CHAR_B01 = 42`** (`Bula` không có trong `BomberAttr`). |
| **Cao** | `Client/data/bomber_attr.json` vs `Client/Assets/fx/Attr/BomberAttr/bomber_attr.json` | Gán tuần tự sai `id 0..18 -> C00..C18` (làm lệch `C02..C06`, `C14..C18` và sinh nhầm `id=15 -> C15`). | Binary thật (`fx/Attr/BomberAttr/bomber_attr.json`): `0=C00, 1=C01, 2=C03, 3=C05, 4=C04, 5=C06, 6=C02, 7=C07, 8=C08, 9=C09, 10=C10, 11=C11, 12=C12, 13=C13, 14=C17, 15=C18, 16=C14, 17=C15 (type=1), 18=C16, 19=trống, 20..38=N01..N19, 39=C15 (type=3), 40=trống, 41=Z01, 42=B01`. |
| **Trung bình** | `Client/sim/meta/avatar/go_avatar.gd:278-280` | `case 14` fallback mặc định gọi `format_avatar_deco_path(14, 3, 10)` -> `AvatarDeco/A14_30_0010`. | C (`ca_part1.c:331335-331337`) gọi `sub_970B60(14) = 5`; `sub_58E2DA` cắt 2 chữ số `[11..12]` từ `BomberAttr[5].name` (**`"Character/C06"`**) nên format ra **`AvatarDeco/A06_30_0010`** (và `char 5` ra **`A06_30_0001`**) — **CẢ HAI ĐỀU CÓ TRÊN ĐĨA** tại `Client/Assets/fxasset/AvatarDeco/`! (`A05_*` không tồn tại trong binary thật.) |
| **Trung bình** | `Client/sim/meta/avatar/go_avatar.gd:228-256` | Chỉ xử lý đè slot nội bộ `AvatarDeco` (`10→2,3`, `11→4,6`, `12→2,3,4,6`). | **Chưa port `sub_8BE9E1`** (`ca_part2.c:97653-97867`) để gỡ chéo slot `CharDeco (12)` ↔ `AvatarDeco (19)`. |
| **Trung bình** | `character_catalog.gd` vs `app_context.gd` vs `item_master_table.json` | **Xung đột tên & ID `C00..C18`** giữa 3 file `Client/` (đều gán lệch `0..7`). | Đã xác minh bảng ID chuẩn C++ tại `ca_part1.c:483431-483502` & `.rdata` (`0=Dao, 1=Dizni, 2=Mos [0xC48FF0], 3=Ethi, 4=Marid, 5=Bazzi, 6=Uni, 7=Kephi, 8=Sue, 9=HooU, 10=LuxuryMarid, 11=LuxuryKephi, 12=SuperUni, 13=LuxuryDao, 14=SuperBazzi, 15=SuperSue, 16=Lodumani, 17=Santa` — xem chi tiết tại [`character_account_shop_matrix.md §2.1`](./character_account_shop_matrix.md)). Riêng tên dịch VN chuẩn gốc vẫn `unknown` (`FxLang/raw.bin` chưa giải mã; `ClientString/data.xml` chỉ có thoại NPC). |
| **Thấp** | `Client/view/catalog_db.gd` / `cosmetic_registry.gd` | Cần lookup không phân biệt hoa/thường & alias lỗi chính tả đĩa. | Các lỗi chính tả thật trên đĩa: `A10_60_0009_0LayerStaitc`, `CharDeco_A0052up`, `charDeco_A0118icon`, `CharDecoAdj_A136*`, `CharDeco_B0009..B0011_*`, `C00..C07_EmotionH041Layer*`, `fx/Item/bomber13/`, và 3 icon lạc trong `charte/AvatarDeco/` + 1 icon lạc trong `charte/CharDeco/`. |

> **Liên kết mở rộng (Nâng cấp nhân vật, Account, Shop & Trang phục đào thải):** Xem [`character_account_shop_matrix.md`](./character_account_shop_matrix.md) và [`character_account_shop_matrix.jsonl`](./character_account_shop_matrix.jsonl).

### 6.2. Trạng Thái Giải Các Mục `unknown` (Đã Đối Chiếu IDA & Dữ Liệu Thật `Client/Assets/`)

- **`BomberAttr` `id = 19, 40` và trùng `Character/C15` (`id = 17` vs `39`):** **Đã giải** — Xem chú thích `**` mục 2.1 (`19` và `40` là ô trống ranh giới playable/NPC/transform; `17` là Santa playable `type=1`, `39` là Santa NPC `type=3`, chỉ số `6/9, 3/9, 3/7`).
- **Chuỗi `.rdata` của `&off_C48FF0` (ID `2`):** **Đã giải** = **`"Mos"`** (`0x00C48FF0`; cùng `0x00C48FFC = "Dao"`, `0x00C3E6C4 = "Uni"`). **Phần vẫn `unknown`:** tên hiển thị tiếng Việt bản địa hóa chính thức cho `C00..C18` (`FxLang/raw.bin` `ISTF` v1 chưa giải mã; `ClientString/data.xml` 4.307 mục chỉ có thoại NPC `NPmst*`).
- **`Character/Bula` (`fx/Character/bula*`, `bula_ani*`):** **Đã giải** — `fx/ObjectTable/ObjectTable/objecttable.json` có `id: 57` (`Character/Bula`) và `id: 361` (`Game/Bula`) với 3 state `00 Empty`, `01 Edible`, `02 Eaten` (sprite `Character/bula_ani`, `Tile15/bula_ani`, `Tile15/bula_stop`). Là **vật thể ăn/thu thập cho chế độ Bula (`CBulaComponent`)**, không phải nhân vật chơi được (nên không có chỉ số `BomberAttr`; `CHAR_BULA = 101` trong Godot là hằng tự đặt).
- **Nguồn sinh `A05_*` / `A08_*`:** **Đã giải** — `sub_58E2DA` cắt 2 chữ số `[11..12]` từ `BomberAttr[char_id].name`, không cắt từ `char_id`. Vì `BomberAttr[5]` thật là `"Character/C06"` (Bazzi), `char_id = 5` và `char_id = 14` (`sub_970B60(14) = 5`) thực tế format **`A06_30_0001`** và **`A06_30_0010`** — **cả hai có mặt trong `Client/Assets/fxasset/AvatarDeco/`** (cùng `A10_60_0001`, tổng 10 thư mục). `A05_*` không tồn tại trong binary gốc mà chỉ do `Client/data/bomber_attr.json` đánh sai index. Riêng `A08_*` (`id=8` `C08` Sue / `id=15` `C18` Super Sue) **thực sự không có trên đĩa** (`charte/` & `fxasset/` chỉ đóng gói `A02`, `A06`, `A10`).
- **Cấu trúc UI `CMyPageCharaWnd` (`CCharDecoWnd`) 4×3 slot vs `CGOAvatar` 13 slot & `CosmeticRegistry` slot `15..19`:** **Đã giải** từ `sub_80B4F7`, `sub_80B5F8`, `sub_8284B6` (`dword_E46040`, `table 5` = `AvatarDeco`), `sub_82855A` (`dword_E46340`, `table 10` = `CharDeco`), `sub_827F52` (`12 → 10`). Mỗi ô kích thước `64×57` (cột `x = 253, 328, 403, 478`; hàng `y = 118, 196, 274`; nhãn `MP_CharSlot00..09`, bỏ nhãn `10, 11`):
  - Ô `0` `(253,118)`: `AvatarDeco slot 1 (10)`
  - Ô `1` `(328,118)`: `AvatarDeco slot 4 (40)` + `slot 11 (41 Set Body)`
  - Ô `2` `(403,118)`: `AvatarDeco slot 6 (60)` + `CharDeco slot 0` + `CharDeco slot 1`
  - Ô `3` `(478,118)`: `AvatarDeco slot 5 (50)`
  - Ô `4` `(253,196)`: `AvatarDeco slot 2 (20)` + `slot 10 (21 Set Head)` *(+ `slot 12 → 10` qua `sub_827F52`)*
  - Ô `5` `(328,196)`: `AvatarDeco slot 3 (30)` + `CharDeco slot 3`
  - Ô `6` `(403,196)`: `CharDeco slot 4`
  - Ô `7` `(478,196)`: `CharDeco slot 6`
  - Ô `8` `(253,274)`: `table 10 slot 9`
  - Ô `9` `(328,274)`: `table 10 slot 8`
  - Ô `10` `(403,274, không nhãn)`: `table 10 slot 10`
  - Ô `11` `(478,274, không nhãn)`: `table 10 slot 11`
  - Ẩn `(0,0,0,0)`: `AvatarDeco slot 0, 7, 8, 9, 12`; `table 10 slot 2, 5, 7`.
  - *(Ghi chú: `CosmeticRegistry` slot `15..19` — `SLOT_EXPRESSION`, `SLOT_WIG`, `SLOT_BAG`, `SLOT_POWERUP_1`, `SLOT_POWERUP_2` — và `CHARA_SLOT_DEFS` là bố cục phẳng Godot tự đặt, không khớp kiến trúc 2 bảng của C++.)*
