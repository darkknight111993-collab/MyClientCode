# Ma Trận Reverse-Engineering: Nhánh `CGameSlot` & Liên Kết `Bomber` / `charte/` / `fx/` / `emote/` Across Shop, Trang Cá Nhân & Phòng Game

> **Nguồn đối chiếu:** `AnalizeVNClient/ca_unpacked.exe.i64` (IDA MCP, `.data`/`.rdata`), `ca_part1.c`, `ca_part2.c`, Google Drive (`1c5JaZBb3dtOpDeSaGTJNq4Do98GTtX6o`: `ca_class_registry_traced.json`, `fx/ObjectTable/ObjectTable`, `charte/ObjectTable/CharTEObjectTable`, `emote/ObjectTable/EmoTEObjectTable`), `assets_compact.txt`, và Godot `Client/` (`view/gfx/ca_game_slot_view.gd`, `view/stage/prepare/slot_viewer_view.gd`, `view/stage/prepare/prepare_stage_view.gd`, `view/stage/shop/shop_stage_view.gd`, `view/stage/shop/inventory_wnd_view.gd`, `view/social/profile_party_system_dlg_view.gd`, `sim/hud/game_slot*.gd`, `sim/hud/game_wnd.gd`).
> **Nguyên tắc:** Mọi địa chỉ hàm C, dòng mã, offset bộ nhớ, kích thước cấp phát và tên file Godot đều được kiểm chứng trực tiếp. Toàn bộ các mục `unknown` `.data`/`.rdata` trong `game_slot_matrix.jsonl` đã được kiểm chứng và giải trực tiếp từ `AnalizeVNClient/ca_unpacked.exe.i64` (không còn bảng binary chưa giải).

---

## 1. Sơ Đồ Cây Lớp `CGameSlot` & Các Lớp Slot Liên Quan (C++ Gốc vs. Godot `Client/`)

```text
CObject (8 B | sub_A67870 / sub_A67880)
│
├── CGameSlot (4.200 B | 0x006500F4 | ctor sub_65023B @ ca_part1.c:480944, dtor sub_6500F4 @ 480893)
│   │   Godot UI: Client/view/gfx/ca_game_slot_view.gd (CAGameSlotView extends Control)
│   │   Godot HUD Sim: Client/sim/hud/game_slot.gd (GameSlot — bản rút gọn chỉ giữ stats + auto_emotion + fanfare)
│   │
│   ├── CGameSlotAutoEmotion (4.272 B | 0x00651505 | ctor sub_651505 @ ca_part1.c:482001, dtor sub_651616 @ 482032)
│   │       + vector biểu cảm thường/cặp đôi, auto timer +4256, state +4260, char_id +4264
│   │       Godot HUD Sim: Client/sim/hud/game_slot_auto_emotion.gd (GameSlotAutoEmotion — logic trận đấu)
│   │       Dùng trong C++: CUserPageWnd, CCoupleWnd, CFishingLaterRankDialog (sub_430729 @ L38790)
│   │
│   └── CGameSlotFanfare (4.232 B | 0x006519FD | ctor sub_6519FD @ ca_part1.c:482262, dtor sub_651965 @ 482226)
│           + flag kích hoạt +4200/+4212, couple item sprite Item/ItemCoupleRing_S (0x00C48980) @ +4224, couple_rank +4228
│           Godot HUD Sim: Client/sim/hud/game_slot_fanfare.gd (GameSlotFanfare)
│           Dùng trong C++: CSlotStage (mảng N x 4.232 B cho CPrepareStage/CChattingStage/CExchangeStage), CMyPageWnd
│
├── CIDSlot (224 B | 0x00651BA7 | ctor sub_651BA7 @ ca_part1.c:482342, Draw sub_652051 @ 482587)
│       Nhúng: CIDDecoMan (+40), CLevelIconEffector (+84), CGradeIconEffector (+180), RPG Lv text / Nickname
│       Godot: gộp tùy chọn show_id_slot trong CAGameSlotView (_id_deco_clip + _id_slot_lbl) & CASlotViewerView (_id_deco_clip + _name_lbl)
│
├── CGameObject (144 B | sub_58D298)
│   └── CGOSlotDecorator (168 B | ctor sub_5BCCC3, dtor sub_5BCC4C @ ca_part1.c:368580-369005)
│           Mảng 9 phần tử nhúng tại CGameSlot+180 (`Slot00..Slot08_*` từ emote/Slot/)
│
├── [Container / Manager dùng CGameSlot & CGameSlotFanfare]
│   ├── CSlotStage (sub_6915C5 @ ca_part1.c:530953, kế thừa CSessionStage sub_690790 set this[4770]=N) — cấp phát `N * 4.232 B` (`CGameSlotFanfare`) tại `this[4773]`
│   │   ├── CPrepareStage (N = 18 | sub_6CF710 @ ca_part1.c:579961) + CHiddenCatchPrepareStage (N = 18 @ 97059)
│   │   ├── CChattingStage (N = 12 | sub_68EE57 @ ca_part1.c:529006)
│   │   └── CExchangeStage (N = 2 @ ca_part1.c:898741)
│   ├── CSlotList (sub_7FA348) -> CSlotListMain (sub_7FA57C @ ca_part1.c:842896-843285)
│   │       Grid danh mục Shop; mỗi ô item avatar cấp phát 1 `CGameSlot` (4.200 B) + 1 `CGOAvatar` (1.288 B)
│   ├── CSlotViewer (sub_827B6E @ ca_part1.c:876639) + 6 CSlotViewerStrategy* (Master, Accessory, Avatar, CharDeco, Premium, Emotion)
│   ├── CSlotDecoWnd (sub_82786A @ ca_part1.c:876186) — tab quản lý `Slot00..Slot08` (5x2 = 10 ô) trong CMyPageWnd
│   ├── CSlotWndViewer (sub_94416B @ ca_part2.c:212894) — trình quản lý danh sách slot con
│   └── CGameSessionSlot (224 B | sub_6ACAD5 @ ca_part1.c:553827) — metadata phòng trong mảng 1.200 phòng của CLobbyRoomUIWnd (KHÔNG phải CGameSlot đồ họa)
```

> **Lưu ý kiến trúc quan trọng (C++ vs. Godot):**
> - Trong C++, **`CGOBomber` không hề nằm trong cây kế thừa của `CGameSlot`**, và ngược lại `CGameSlot` chỉ có kích thước **4.200 B** (chưa bằng 1/3 kích thước `12.600 B` của `CGOBomber`). Các slot hiển thị nhân vật trong C++ tách rạch ròi giữa `CGameSlot` (khung UI 98×98 + actor rút gọn) và `CGOAvatar` / `CGOShopBomber` khi cần ghép 13 mảnh paper-doll đầy đủ.
> - Bên Godot, **`CAGameSlotView`** (`Client/view/gfx/ca_game_slot_view.gd:93-97`) lại **nhúng trực tiếp một `GOBomber` + `GOBomberView`** vào Pass 2 (`_tier2_clip`, cắt 98×98) kèm fallback `CAAvatarRenderer`, còn `Client/sim/hud/game_slot.gd` (`GameSlot`) lại tách riêng làm dữ liệu HUD trong trận cho `GameWnd`.

---

## 2. Bố Cục Thành Phần Bên Trong `CGameSlot` (`4.200 B`) & Pipeline Vẽ 4-Pass

### 2.1. Bảng Thành Phần Nhúng Theo Offset (`sub_65023B` / `sub_6500F4`, `ca_part1.c:480893-480966`)

| Offset (`this + bytes`) | Kích thước | Kiểu / Lớp C++ | Vai trò & Nguồn dữ liệu |
| :--- | :---: | :--- | :--- |
| **`+0`** | 8 B | `CObject` base + `vftable` | `CGameSlot::vftable` (`+0..+12` hook vẽ lớp con ở Pass 4) |
| **`+8`** (`this[2]`) | 4 B | Sprite handle (`sub_A28F50`) | **`fx/Prepare/PRE_Img`**, mặc định vẽ **frame 10** làm bóng chân ở `(x+57, y+46)` nếu không có `Slot04` |
| **`+12`** (`this+3`) | 168 B | **`CGOFanfareActor`** (`sub_5AC4CE` / `sub_5AC457`) | Chạy hiệu ứng chiến thắng/kỷ lục từ `emote/Fanfare/` + âm thanh `emote/Wave/Fanfare*` (`sub_64FB07` -> `sub_5AC9B8`) |
| **`+180`** (`this+45`) | 1.512 B (`9 × 168 B`) | **`CGOSlotDecorator[0..8]`** (`sub_5BCCC3`) | 9 lớp trang trí slot `Slot00..Slot08` từ **`emote/Slot/Slot%02d_%04d`** (qua `EmoTEObjectTable`) |
| **`+1692`** (`this+423`) | 200 B | **`CGOEmotionActor`** (`sub_5AB9A5` / `sub_5AB910`) | Phát biểu cảm nhân vật từ **`emote/Character/C00..C11-Emotion*`** + **`fx/Wave/Emotion*`** (`sub_64FCBF`) |
| **`+1892`** (`this+473`) | 96 B | **`CLevelIconEffector`** (`sub_905D77` / `sub_905928`) | Vẽ huy hiệu cấp 3 lớp **`fx/Etc/LevelIcons`** tại `(x+72, y+60)` (`sub_9058E4(a2+72, a3+60)`) |
| **`+1988`** (`this+497`) | 1.924 B | **`CGOCharDecoratorSet`** (`sub_5AA2F4` / `sub_5AA22A`) | 9 slot phụ kiện theo nhân vật (`212 B × 9`), đọc **`charte/CharDeco/*`** & **`charte/CharDecoAdj/*`** |
| **`+3912`** (`this+978`) | 144 B | **`CGameObject`** (`sub_58D298` / `sub_58D1C9`) | Sprite thân nhân vật trong slot (`sub_650619`, timer nháy mắt `+4056` = `rand()%5000+1000`, dir+12 trong `sub_6506B3`) |
| **`+4056..+4072`** | 20 B | Primitive fields | `+4056`: blink timer; `+4060,+4064`: `(x, y)` slot; `+4068`: hướng `dir` (init `3` = Down); `+4072`: cờ vẽ thân `draw_char` (init `1`) |
| **`+4076`** (`this+1019`) | 100 B | **`CGradeIconTab`** (`sub_904DEA` / `sub_9048EE`) | Chứa 2 sprite `CGameObject*` cho **`charte/LadderDeco/LadderDeco_A000..A008`** + `CGradeIconEffector` tại `+16` (**`charte/GradeDeco/*`**) |
| **`+4176..+4184`** | 12 B | Flags / Level override | `+4176`: handle sprite thay thế tại `(x+72, y+60)` khi `sub_8DADD8()` (`sub_8DAAD5()==84`, vùng `'T'`) & `!this[1045]` (không có setter ngoài ctor `= 0` trong VN binary); `+4180`: cờ ẩn `LevelIcon`; `+4184`: tắt dịch fanfare `(+17,-9)` |
| **`+4188`** (`this[1047..1048]`) | 8 B | Smart ptr **`CGOPet*`** (`924 B`, `sub_5BB471`) | Cấp phát động qua `sub_650998`, đặt tại **`(slot_x - 8, slot_y + 95)`**, vẽ trong Pass 3 (`sub_6500CE`) |

> **Đính chính quan trọng:** Trong `sub_65023B` (`ca_part1.c:480948-480954`), **`CGOFanfareActor` nằm ở `+12`** còn **`CGOEmotionActor` nằm ở `+1692`**, không phải ngược lại. Nhờ vậy Pass 1 kiểm tra `this+12` (`CGOFanfareActor`), còn Pass 2 & Pass 4 kiểm tra `this+1692` (`CGOEmotionActor`).

### 2.2. Thứ Tự Vẽ 4-Pass (`sub_650852` / `sub_65089D`, `ca_part1.c:481242-481271`) & Tọa Độ

| Pass | Hàm C++ & Điều kiện | Thành phần vẽ & Thứ tự | Tọa độ so với `(x, y)` gốc slot | Đối ứng Godot `CAGameSlotView` |
| :---: | :--- | :--- | :--- | :--- |
| **Pass 1** | `sub_65056A` (`L481091`) | 1. Nếu `CGOFanfareActor` (`+12`) đang chạy -> vẽ `+12` và **thoát Pass 1**.<br>2. Ngược lại: vẽ `Slot00` (nếu có) **HOẶC** `Slot01..03` (`+180`).<br>3. Vẽ `Slot04` (nếu có) **HOẶC** `Prepare/PRE_Img` frame `10` (bóng mặc định).<br>4. Vẽ `CLevelIconEffector` (`Etc/LevelIcons`, `sub_64FB6D`) hoặc `this[1044]` frame `0`. | `Slot00..04`: `(x, y)`<br>`PRE_Img[10]`: **`(x + 57, y + 46)`**<br>`LevelIcons`: **`(x + 72, y + 60)`** | `_back_canvas` (`ca_game_slot_view.gd:74, 473-516`) — cộng thêm `back_deco` aura nếu `GOBomberView` chưa vẽ |
| **Pass 2** | `sub_650712` (`L481185`)<br>*(chỉ chạy khi `this[1018] != 0` và `CGOEmotionActor` `+1692` không active)* | 1. Tính `(vx, vy)` qua `sub_64FC0B`: gốc `(x+12, y+94)`, nếu `CGOFanfareActor` active và `!this[4184]` thì cộng **`(+17, -9)`**.<br>2. Nếu `!CGOFanfareActor` và `emotion_id != 19`: vẽ `CGOCharDecoratorSet` mặt sau (`+1988 vtable+16`).<br>3. Vẽ `CGameObject` (`+3912`) tại `(vx, vy)` hoặc fallback `sub_6506B3` (`dir+12`).<br>4. Nếu `!CGOFanfareActor` và `emotion_id != 19`: vẽ `CGOCharDecoratorSet` mặt trước (`+1988 vtable+24`). | `(x + 12, y + 94)` *(+17, -9 khi Fanfare)* | `_tier2_clip` (`clip_contents = true`, kích thước **98×98**), chứa `GOBomberView` + `GOBomber` ở **`BOMBER_SLOT_POS = (12, 94)`** (hoặc fallback `CAAvatarRenderer`) |
| **Pass 3** | `sub_6500CE` (`L480876`)<br>*(chỉ chạy khi `this[1018] != 0`)* | Cập nhật tick (`vtable+64`) và vẽ **`CGOPet*`** (`this[1047]`) nếu khác null. | **`(x - 8, y + 95)`** | `_pet_sprite` (`Sprite2D` gắn trực tiếp lên `CAGameSlotView` ngoài `_tier2_clip`, nên **không bị cắt** ở mép trái/dưới) |
| **Hook** | `(*this vtable+12)` | Chỉ gọi trong `sub_650852` (`sub_65089D` bỏ qua bước này); dùng cho host vẽ lớp xen giữa (ví dụ `CPrepareStage` / `CSessionStage`). | Theo từng host | Nằm giữa `_pet_sprite` và `_front_canvas` (hoặc vẽ ở `CASlotViewerView`) |
| **Pass 4** | `sub_650483` (`L481040`)<br>*(bỏ qua toàn bộ nếu `CGOFanfareActor` active hoặc `Slot00` đang bật)* | 1. Vẽ `Slot05..08` (`+180`).<br>2. Gọi `CGradeIconTab::Draw` (`sub_9049A5`): vẽ cờ `LadderDeco` tại `(x, y)` + `GradeDeco` tại **`(x - 3, y + 6)`**.<br>3. Gọi `sub_64FB34`: nếu `CGOEmotionActor` (`+1692`) active -> vẽ biểu cảm tại `(x+12, y+94)` đè lên thân. | `Slot05..08`: `(x, y)`<br>`LadderDeco`: `(x, y)`<br>`GradeDeco`: **`(x - 3, y + 6)`**<br>`EmotionActor`: `(x+12, y+94)` | `_front_canvas` (`ca_game_slot_view.gd:112, 521-585`): `Slot05..08`, `emote`, `LadderDeco/LadderDeco_A000..A008`, `GradeDeco/GradeDeco_S001_*` |
| **Ngoài 98×98** | **`CIDSlot::Draw`** (`sub_652051` @ `L482587`) | Vẽ tách biệt khỏi `CGameSlot` 98×98: `IDDeco` (`CIDDecoMan`), cấp/cờ nhỏ (`CLevelIconEffector`, `CGradeIconEffector`) hoặc text `Lv.%d` RPG + Nickname tại `(x+56, y+3)` (`sub_652051`). | Phía trên/dưới ô 98×98 | `_id_deco_clip` (**98×20**) + `_id_slot_lbl` (chỉ bật khi `show_id_slot = true`, hoặc do `CASlotViewerView` vẽ riêng ở y=106..122) |

---

## 3. Liên Kết Giữa `CGameSlot` Với `Bomber`, `Assets/charte/`, `Assets/fx/` & `Assets/emote/`

### 3.1. Cơ Chế Liên Kết `CGameSlot` ↔ `Bomber` / `CGOAvatar`

1. **Tách vai trong C++ (`CGameSlot` ≠ `CGOBomber`):**
   - `CGameSlot` tự mình chỉ giữ `CGameObject` (`+3912`, nhận sprite `Prepare/<Char>` hoặc `Character/<Char>`) + `CGOCharDecoratorSet` (`+1988`) + `CGOEmotionActor` (`+1692`) + `CGOFanfareActor` (`+12`) + `CGOPet*` (`+4188`). Nó **không chứa 13 slot `CGOAvatar` (`AvatarDeco`)** và không chứa logic di chuyển/đặt bom của `CGOBomber`.
   - Khi màn hình cần hiển thị **quần áo `AvatarDeco` (tóc/áo/set/mũ)** hay **nhân vật thử item thật**, C++ **ghép đôi một đối tượng `CGOAvatar` (1.288 B) hoặc `CGOShopBomber` (12.428 B) đứng song song cạnh `CGameSlot`**:
     - **`CShopStageNew`** (`ca_part1.c:836369-837100, 846722-846749, 848338, 848410, 848719`): tách hẳn 2 vùng phải để vừa có khung chân dung slot vừa thử được nhân vật sống:
       - Khung trái **`CPortraitWnd (529, 186)`**: giữ `CGameSlot` (`+19140`) chỉ vẽ chân dung đứng yên/nháy mắt + `CharDeco` + `Slot00..08` + `Pet` (`sub_650852`), kèm một **`CGOAvatar` phụ (`this+42612` = `this+10653`, tag `aShopavatar`, cập nhật qua `sub_7FFE2E`)** khi thử item `AvatarDeco` (`case 19` ở `L848719`).
       - Khung phải **`CShopPlayWnd (643, 199)`** (`this+19092`): hàm `sub_7F28D0` (`L836387`) cấp phát **mini game engine `1.962.884 B` (`sub_6EE9C9(v2, 0, 0)`)** + **`CShopPlayMap`** và spawn một **`CGOShopBomber` (`12.428 B`, kế thừa `CGOBomber` qua `sub_5A2D93`)** ở slot 0 (`sub_6E5C2B(this[7], 0)` + RTTI cast `CGOBomber` -> `CGOShopBomber`). Nhờ là `CGOBomber` thật, nhân vật thử đồ ở đây mới đi lại, đặt bom (`BombDeco`), dính bóng nước, dùng Shield/Spring/Scanner/Needle (`CShopActionBomberLocked` / `Release` / `UseShield` / `UseSpring` / `UseScanner` / `UseNormalItem` / `UseSpecialItem` qua queue `sub_7F317D` + `Tile00`), và bị giật điện/nháy (`sub_7F3100` -> `sub_5A2BCD`) — rồi được đồng bộ song song với `CGameSlot` bên trái qua `sub_801E23` / `sub_802111` (`sub_7F2000`, `sub_7F201D`, `sub_7F206D`, `sub_7F208A`, `sub_7F20AB`, `sub_7F2169`).
     - `CSlotListMain` (`L843053-843104`): mỗi ô xem trước trong Shop cấp phát cặp `v7[11] = CGameSlot (4200 B)` + `v7[12] = CGOAvatar (1288 B)` rồi gọi `sub_64FB95` & `sub_58E33F` đồng bộ `char_id`.
     - `CGCouponShopDlg` (`ca_part2.c:180580-180583`): giữ `CIDSlot` (`this+256`), `CGameSlot` (`this+312`), và `CGOAvatar` (`this+1366`).
     - `CRPGUserInfoDlg` (`ca_part1.c:874066, 874084`): giữ `CGameSlot` (`this+166`) + `CGOAvatar` (`this+1892`).
     - `CPrepareStage` / `CSessionStage`: mảng `CGameSlotFanfare` (`this[4773]`) kết hợp `sub_8D8982` / `CGOAvatar` riêng cho người chơi local (`ca_part1.c:579580-579641`).
2. **Hợp nhất bên Godot (`CAGameSlotView`):**
   - `CAGameSlotView` (`Client/view/gfx/ca_game_slot_view.gd:93-102, 403-449`) chọn cách nhúng **thẳng `GOBomber` + `GOBomberView`** tại `(12, 94)` bên trong `_tier2_clip` (98×98), cho phép cùng một widget vừa vẽ được 13 slot `CGOAvatar` (`AvatarDeco/*` + `Character/*` nhuộm màu đội), vừa vẽ `CGOCharDecoratorSet` (`CharDeco/*`), vừa gắn `Ship/*`, `BackDeco`, và `CGOPet` (`_pet_sprite` ở Pass 3).
   - Hệ quả khác biệt: trong C++, `CGameSlot` không gắn `AvatarDeco` (trừ khi ghép `CGOAvatar`/`GOBomber`), còn trong Godot mọi nơi dùng `CAGameSlotView` (Shop, Inventory, Profile, Prepare) đều hiển thị đầy đủ cả `AvatarDeco` lẫn `CharDeco` + `Slot00..08` + `Pet` trên cùng một pipeline 4-Pass.

### 3.2. Bảng Phân Bổ Thư Mục Tài Nguyên Theo Từng Thành Phần

| Thư mục gốc | Nhánh con dùng bởi `CGameSlot` | Thành phần C++ nạp & sử dụng | Quy tắc hiển thị & ghi đè |
| :--- | :--- | :--- | :--- |
| **`Assets/fx/`** | `Prepare/PRE_Img` | `CGameSlot::this[2]` (`+8`, `sub_6504EC`) & `CPrepareStage` (`this[4782]`) | Frame `10` = bóng mặc định tại `(x+57, y+46)` (bị tắt nếu có `Slot04` hoặc đang `Fanfare`); `CPrepareStage` còn dùng frame `0..3` cho dải trạng thái tại `(x+2, y+122)` |
| **`Assets/fx/`** | `Etc/LevelIcons` | `CGameSlot::CLevelIconEffector` (`+1892`) & `CIDSlot` | Vẽ 3 lớp (nền/vạch/huy hiệu) tại `(x+72, y+60)` trong Pass 1 (hoặc trong `CIDSlot`) |
| **`Assets/fx/`** | `Character/*`, `Prepare/*` | `CGameSlot::CGameObject` (`+3912`, `sub_650619`) | Chân dung/sprite đứng yên & nháy mắt trong slot (C++ `sub_650619`) |
| **`Assets/fx/`** | `Pet/*` | `CGOPet*` (`+4188`, `sub_650998` / `sub_6500CE`) | Pet 1..27 (`(a2-1) <= 0x1A`), vẽ không cắt khung tại `(x-8, y+95)` ở Pass 3 |
| **`Assets/fx/`** | `Wave/Emotion*` *(không ở `emote/Wave/`)* | `CGOEmotionActor` (`+1692`, `sub_5ABF0D`) | Âm thanh biểu cảm (`Wave/EmotionH046..H059`) |
| **`Assets/fx/`** | `Item/ItemCouple*` | `CGameSlotFanfare::this[1056]` (`+4224`, `sub_6519FD` / `sub_651B4B`) | Vẽ biểu tượng hạng cặp đôi tại `(x+76, y)` ở Pass 4 khi không chạy Fanfare/Slot00 |
| **`Assets/fx/`** | `MyInfo/MP_Img` | `CSlotViewer` + 6 `CSlotViewerStrategy*` (`ca_part1.c:877162-877346`) | Khung/icon ô trang bị khi đặt `Slot` trong CMyPageWnd / CEmotionWnd |
| **`Assets/charte/`** | `CharDeco/*` & `CharDecoAdj/*` | `CGOCharDecoratorSet` (`+1988`, `sub_5AA2F4`) | Vẽ mặt sau (`vtable+16`) và mặt trước (`vtable+24`) thân nhân vật trong Pass 2; ẩn khi `Fanfare` chạy hoặc `emotion_id == 19` |
| **`Assets/charte/`** | `LadderDeco/LadderDeco_A000..A008` | `CGradeIconTab::this[2], this[3]` (`+4076`, `sub_9049A5`) | Cờ bậc thang đỉnh trái slot `(x, y)` ở Pass 4 (chỉ hiện với người chơi thật, ẩn ở AI/NPC & khi `Slot00`/`Fanfare` active) |
| **`Assets/charte/`** | `GradeDeco/GradeDeco_S001..S004_*` | `CGradeIconTab -> CGradeIconEffector` (`+4092`, `sub_9048D1`) | Huy hiệu cấp bậc đè trên cờ tại **`(x-3, y+6)`** ở Pass 4 (cũng dùng trong `CIDSlot` tại `+180`) |
| **`Assets/charte/`** | `AvatarDeco/A%02d_*` *(gián tiếp)* | `CGOAvatar` đi kèm trong `CSlotListMain`/`CPrepareStage`; Godot dùng trực tiếp qua `GOBomber` trong `CAGameSlotView` | Ghi đè 13 slot paper-doll lên thân `fx/Character/*` |
| **`Assets/emote/`** | `Slot/Slot00..08_%04d` | `CGOSlotDecorator[0..8]` (`+180`, `sub_5BCC31`/`sub_5BCEF8` qua `EmoTEObjectTable`) | **Slot00** (Set full) vẽ Pass 1 và **ghi đè tắt** `Slot01..03`, `Slot05..08` & `CGradeIconTab`; **Slot01..03** = nền/khung sau; **Slot04** = bóng/đế (thay `PRE_Img[10]`); **Slot05..08** = khung/hiệu ứng mặt trước ở Pass 4 |
| **`Assets/emote/`** | `IDDeco/IDDeco_*` | `CIDSlot::CIDDecoMan` (`+40`, `sub_905199` / `sub_905283`) | Dải nền bảng tên; luôn vẽ **bên ngoài** hộp 98×98 (hoặc kẹp rộng 98px ở `_id_deco_clip` trong Godot) |
| **`Assets/emote/`** | `Fanfare/Fanfare%03d` + `Wave/Fanfare*` | `CGameSlotFanfare -> CGOFanfareActor` (`+12`, `sub_5AC9B8`) | Nền/hoạt ảnh kỷ lục/lên hạng ở Pass 1; khi chạy sẽ ẩn `CharDeco`, `Slot`, `GradeIconTab` và dịch nhân vật `(+17, -9)` (trừ RPG mode) |
| **`Assets/emote/`** | `Character/C00..C11-Emotion*` | `CGameSlotAutoEmotion -> CGOEmotionActor` (`+1692`, `sub_5ABF0D`) | Biểu cảm nhân vật (C12->C06, C13->C00); khi active sẽ ẩn `CGameObject` (`+3912`) ở Pass 2 và vẽ hoạt ảnh biểu cảm ở Pass 4 |

---

## 4. Cách Dùng `CGameSlot` Trong Shop, Trang Cá Nhân & Phòng Game (C++ vs. Godot)

### 4.1. Màn Hình 1: **Shop & Chợ / Kho Đổi Vé (`Shop`)**

| Chủ thể C++ (Địa chỉ / Dòng) | Lớp Slot sử dụng | Cách dựng & tương tác `Bomber`/`charte/`/`fx/`/`emote/` | Đối ứng Godot (`Client/`) |
| :--- | :--- | :--- | :--- |
| **`CShopStageNew`** (`ca_part1.c:836387, 846722, 848338, 848410, 848719`) | `CGameSlot` (`+19140`) + `CIDSlot` (`+23340`) + **`CGOAvatar` phụ (`+42612`, `aShopavatar`)** + **`CShopPlayWnd` (`+19092`)** | **Vì sao Shop đi lại/đặt bom/dính bóng nước/blink được dù `CGameSlot` không nhúng `CGOBomber`:**<br>1. Khung trái **`CPortraitWnd` `(529, 186)`** (hoặc `(546, 186)` khi flag `sub_8DAF28()`): `CGameSlot` chỉ vẽ chân dung/Slot/CharDeco/Pet, còn `AvatarDeco` (`case 19`) ghép qua `CGOAvatar` phụ (`+42612`, `sub_7FFE2E`); `CIDSlot` đặt ở `(512, 154)` (`L846760`).<br>2. Khung phải **`CShopPlayWnd` `(643, 199)`**: `sub_7F28D0` tạo **mini game engine `1.962.884 B` (`sub_6EE9C9`)** + **`CShopPlayMap`** + **`CGOShopBomber` (`12.428 B`, con của `CGOBomber`)** ở slot 0 để chạy hành động thật qua queue `CShopActionBomber*` (`sub_7F317D`, `Tile00`, bóng nước, Shield/Spring/Scanner/Needle) và giật điện/blink (`sub_7F3100` -> `sub_5A2BCD`). Chuột phải xoay hướng (`sub_801E23`) và thử đồ (`sub_802111`) đồng bộ cả 2 khung qua `sub_7F2000..sub_7F2169`. | **`ShopStageView`** (`shop_stage_view.gd:237, 453, 1451`): giữ nguyên 2 vùng phải `_portrait_click_area (529, 186, 108×148)` chứa `_preview_avatar = CAGameSlotView.new("shop", false)` tại `(5, 0)` (không bật `CIDSlot`) và `_play_wnd_box (643, 199)` chứa `ShopPlayWnd` + `GOShopBomber`; vì `CAGameSlotView` tự nhúng `GOBomber` nên Godot không cần `CGOAvatar` phụ (`+42612`). |
| **`CShopSlotWnd` -> `CSlotListMain` / `CSlotList`** (`ca_part1.c:839766, 843053-843262`) | `CGameSlot` (`4.200 B`) + `CGOAvatar` (`1.288 B`) trên **từng ô danh mục Shop** | Các ô catalog bán nhân vật/item avatar (`sub_7F7518`) tự cấp phát riêng `CGameSlot` tại 10 tọa độ mảng tĩnh `dword_E44F18/1C[2*a2]`: ô nhỏ `0..5` = `(33+75*i, 295)` (`(33,295)..(408,295)`, cộng `+(28,2)` cho slot khi `sub_7F755F` true, `+(14,71)` cho nút Mua `5750..5755`); ô lớn `6..9` = `(25+114*(i-6), 407)` (`(25,407)..(367,407)`, cộng `+(11,11)` cho slot, `+(39,112)`/`+(17,112)` cho nút Mua `5756..5759`), gọi **`sub_65089D`** (không Hook) hoặc `sub_650712 + sub_6500CE`. | Godot không cấp phát `CAGameSlotView` cho từng ô lưới catalog (`shop_stage_view.gd:1229` đặt 6 ô nhỏ `[(31+i*75, 232)]` + 4 ô lớn `[(31+(i-6)*114, 368)]` dùng icon phẳng; `CAGameSlotView` chỉ dùng cho ô chân dung chính). |
| **`CGCouponShopDlg`** (`ca_part2.c:179667, 179672, 180580-180583`) | `CIDSlot` (`+1024`) + `CGameSlot` (`+1248`) + `CGOAvatar` (`+5464`) | Cửa hàng đổi Coupon hiển thị chân dung thử đồ (`sub_652051` + `sub_650852`) kèm `CGOAvatar` để ghép đồ 13 slot. | Không tách `CAGameSlotView` riêng trong `shop_special_market_dlg_view.gd` (chỉ có UI danh sách coupon). |
| **`CUserMarketStage`** (`ca_part2.c:16252, 16350`) & **`CMagicBookMarketStage`** (`ca_part2.c:43047, 43235`) | `CGameSlot` (`+19140`, kế thừa layout Shop) + `CMarketSlotWnd` / `CMagicBookMarketSlotWnd` | Tái sử dụng đúng offset `+19140` (`CGameSlot`), `+19092` (`CShopPlayWnd`) và gọi `sub_650852` ở màn Chợ người chơi & Sách phép. | `exchange_and_scroll_views.gd` / `shop_special_market_dlg_view.gd` chưa gắn `CAGameSlotView`. |
| **`CTimeLimitShopDlg`** (`ca_part1.c:210098, 212341, 215357`; `sub_4FE87F`, `sub_4FE8DB`, `sub_505700`) | `CIDSlot` (`+7020` = `this+1755`) + `CGOAvatar` (`+7244` = `this+1811`) + `CGameSlot` (`+8532` = `this+2133`) | `CIDSlot` đặt tại `(488, 93)` (`sub_651FA5`), `CGameSlot` đặt tại `(510, 120)` (`sub_64FFFE`, `L215357`); vẽ cả `CIDSlot` (`sub_652051`) lẫn `CGameSlot` (`sub_650852`), đồng bộ `char_id` qua `sub_4FE8DB`. | Chưa port dialog này sang `CAGameSlotView`. |
| **`CInventoryWndNew`** *(liên thông Shop/Kho đồ)* | C++ `ca_part2.c:56077` dùng `MP_Img` lưới kho; **Godot thêm slot thử đồ** | Bên Godot bổ sung khung avatar xem trước cho Kho đồ bằng `CAGameSlotView`. | **`InventoryWndView`** (`inventory_wnd_view.gd:49, 88, 274`): dùng `CAGameSlotView.new("inventory", true, "bottom")` (**98×118** có bật `CIDSlot` hiển thị tên + `IDDeco` dưới chân). |

### 4.2. Màn Hình 2: **Trang Cá Nhân & Tủ Đồ (`MyInfo` / `Profile`)**

| Chủ thể C++ (Địa chỉ / Dòng) | Lớp Slot sử dụng | Cách dựng & tương tác | Đối ứng Godot (`Client/`) |
| :--- | :--- | :--- | :--- |
| **`CMyPageWnd`** (`ca_part2.c:227808, 228457, 231844, 232280`) | **`CGameSlotFanfare`** (`+112764` = `this+28191`) + **`CIDSlot`** (`+116996` = `this+29249`) | Ô avatar 98×98 bên cột trái `(73, 155)`, phát được Fanfare (`sub_955413 -> sub_651ADC`), Emotion (`sub_95541E -> sub_64FCBF`), tách `CIDSlot` vẽ riêng (`sub_955401 -> sub_652051`). Kết hợp các tab con **`CSlotDecoWnd`** (lưới 5×2 `Slot00..08` + `SlotBg`), **`CSlotViewer` + 6 `CSlotViewerStrategy*`** (`MP_Img`), **`CEmotionWnd`**. | **`ProfilePartySystemDlgView`** (`profile_party_system_dlg_view.gd:188, 474, 1380`): dùng `_avatar_view = CAGameSlotView.new("myinfo", false, "bottom")` đặt tại **`(73, 155)`** kích thước **98×98** (`show_id_slot = false` vì tên/cấp nằm ở ô edit cột trái; tab SlotDeco vẽ lưới 5×2). |
| **`CUserPageWnd`** (`ca_part2.c:236145, 236171, 236222`) | **`CGameSlotAutoEmotion`** (`+47972` = `this[11993]`) | Xem hồ sơ người khác (`UP_Stage`): đặt `CGameSlotAutoEmotion` tại `(275, 254)` hoặc `(73, 155)` (và `CLevelIconEffector` `+46804` tại `(290,228)`/`(90,128)`), tự động chạy vòng biểu cảm ngẫu nhiên của chủ profile (`sub_650EBC`). | Dùng chung khung hồ sơ `ProfilePartySystemDlgView` (không tách `CGameSlotAutoEmotion` UI riêng ở Godot). |
| **`CCoupleWnd`** (`ca_part1.c:856607, 857089`) | **`CGameSlotAutoEmotion`** (`+10112` = `this+2528`) | Trang Cặp đôi bên trong `CMyPageWnd`: chạy `CGameSlotAutoEmotion` cho nhân vật bạn đời (`sub_650852` ở `sub_80C3CF`), kèm chữ nhật tên/cấp/trái tim. | `couple_dlg_view.gd` chưa gắn `CAGameSlotView`. |
| **`CRPGMyInfoDlg`** (`ca_part1.c:868834, 868948`) & **`CRPGUserInfoDlg`** (`ca_part1.c:874031, 874066`) | **`CGameSlot`** (`+35352` / `+664`) + `CIDDecoMan` (`+39552`) / `CGOAvatar` (`+7568`) | Dialog thông tin nhân vật chế độ RPG: dùng `CGameSlot` cơ bản (`sub_65023B`) + `CIDDecoMan` / `CLevelIconEffector` vẽ tên tại `(79, 126)` (`ca_part2.c:30430-30436`). | Chưa có dialog RPG tách riêng trong `Client/`. |
| **`CBomberDecoDlg`** (`ca_part2.c:30203, 30306, 30436`) | **`CGameSlot`** (`+664`) | Dialog tùy biến Bomber: vẽ `CIDDecoMan` + `CGradeIconEffector` + `CLevelIconEffector`, chữ tại `(79, 126)`, rồi gọi `sub_650852` cho `CGameSlot`. | Gộp vào tab MyItem của `ProfilePartySystemDlgView`. |

### 4.3. Màn Hình 3: **Phòng Game, Lobby & Trong Trận (`Prepare` / `Lobby` / `In-Game HUD`)**

| Chủ thể C++ (Địa chỉ / Dòng) | Lớp Slot sử dụng | Cách dựng & tương tác | Đối ứng Godot (`Client/`) |
| :--- | :--- | :--- | :--- |
| **`CPrepareStage`** (`ca_part1.c:578141, 579435-579720, 579961, 580102-580231`) | **`CSlotStage`** chứa **18 × `CGameSlotFanfare`** (`this[4773]`) | Phòng chờ trận chính nạp `dword_EA4E48` theo mode: **8-slot PvP** `(27,94)..(345,239)`, **Ladder 3-slot** `(54/186/318, 113)`, **1-slot** `(54,113)`, **2-slot** `(54/318, 113)`, **Monster 4-slot** `(27/133/239/345, 113)`, **RPG 4-slot** `(39/228/417/606, 116)` *(OnEnter cộng `+(46,10)` -> `(85..652, 126)` và gọi `sub_64FFDC`)*. Slot **local** dùng sprite/avatar trực tiếp tại `(x+12, y+94)`, còn **remote** gọi `sub_650712 + sub_6500CE + vtable+16`. Kèm `IDDeco`, tên `(x+6, y+107)`, `PRE_Img[0..3]` ở `(x+2, y+122)` (hoặc `RPG_Pre_Img` ở `(x-46, y+151)`). | **`PrepareStageView`** + **`CASlotViewerView`** (`slot_viewer_view.gd:85, 498`, `prepare_stage_view.gd:48-69, 826`): dùng các hằng số `SLOT_POS_*` khớp từng nhánh C++; mỗi ô giữ `_game_slot = CAGameSlotView.new("prepare", false)` tại `(0,0)` (hoặc `(40,25)` ở RPG), còn `_id_deco_clip` (`98×18 @ (0,106)`), `_name_lbl` `(6,107)`, `_status_img` `(2,122)`, `_ai_flag_ctrl` `(55,20)` do `CASlotViewerView` quản lý bao quanh. |
| **`CHiddenCatchPrepareStage`** (`ca_part1.c:95578, 97059, 97181-97207`) | **`CSlotStage`** (`18 × CGameSlotFanfare`) | Phòng chờ Tìm Điểm Khác Biệt; push 8 tọa độ vào `dword_E60A28`: `[(27,94), (133,94), (239,94), (345,94), (27,239), (133,239), (239,239), (345,239)]` (set `sub_64FE1D(1)` khi `v11 != 0`). | Dùng chung `PrepareStageView` chế độ `"hc"` (`SLOT_POS_HC_4` / `SLOT_POS_HC_1`). |
| **`CChattingStage`** *(kế thừa `CSlotStage(12)` -> `CSessionStage`)* (`sub_68EE57`, `ca_part1.c:526195, 528636, 529006`) | **`CSlotStage`** (`12 × CGameSlotFanfare`) + `CGOAvatar` (`this+12003`) | Phòng chờ chat/session 12 slot lưới `6×2` từ `dword_E3CA38/3C`: hàng 1 `(36+126*c, 82)` (`36, 162, 288, 414, 540, 666`), hàng 2 `(36+126*c, 231)` (ô hit-test `98×98` trong `sub_68DC31`; nút Open/Close `(x,y)`, AskExchange `(x+7, y+121)`), dùng `sub_68B23D` vẽ slot qua `sub_650852`. | Không có Stage riêng; dùng chung flow `PrepareStageView`. |
| **`CQuestBasicWnd`** (`ca_part1.c:494263, 494452, 499701, 501662`) | **`CGameSlot`** (`+18804`) + **`CIDSlot`** (`+20176`) | **`sub_66036E` (`CQuestBasicWnd::Draw`)** được gọi bởi `CRPGQuestDlg`, `CQuestWnd`, `CQuestExtensiveDlg`, `CQuestExtensiveWnd`; vẽ `CGameSlot` (`sub_650852`) + `CIDSlot` (`sub_652051`) cho nhân vật nhiệm vụ (`sub_667B9D`). | `quest_title_wnd_view.gd` chưa gắn `CAGameSlotView`. |
| **`CLobbyRoomUIWnd`** (`ca_part1.c:171289, 172487`) | 1 × **`CGameSlot`** (chân dung góc trái `(21, 41)`) + `1.200 × CGameSessionSlot` (`224 B`) | Chân dung người chơi tại Sảnh đặt qua `sub_64FFFE(21, 41)`; danh sách phòng dùng `CGameSessionSlot` (chỉ là dữ liệu phòng/số người/map, **không phải** `CGameSlot`). | `lobby_stage_view.gd` không dùng `CAGameSlotView`; chỉ giữ `GameSessionSlot` dữ liệu. |
| **`CGameWnd`** *(HUD trong trận)* (`ca_part1.c:825791, 825946`) | **KHÔNG dùng `CGameSlot`** trong C++ | C++ `CGameWnd` chỉ quản lý khung HUD, đồng hồ, nút, danh sách người chơi (`sub_7386C0`) — bản thân **không nhúng `CGameSlot`**. | **`GameWnd`** (`Client/sim/hud/game_wnd.gd:7, 42`) tạo mảng `Array[GameSlot]` (**`Client/sim/hud/game_slot.gd`** — mô phỏng `CGameSlot` như dữ liệu HUD + **`GameSlotAutoEmotion`** + **`GameSlotFanfare`** cho kill/trap/win). |

---

## 5. Kết Quả Giải `unknown` (Đã Giải Toàn Bộ Bảng `.data`/`.rdata`)

### 5.1. Các Mục Đã Được Giải Quyết (`ca_part1.c` / `ca_part2.c` + `ca_unpacked.exe.i64` qua IDA MCP)

| Hạng mục đã giải | Kết quả đã xác minh | Bằng chứng C++ / Binary / Godot |
| :--- | :--- | :--- |
| **`dword_EA4E48`** (`CPrepareStage`) | **Đã giải đủ 7 nhánh tọa độ:** PvP 8 (`27..345, 94/239`), Ladder 3 (`54/186/318, 113`), Solo 1 (`54,113`), Practice/Bonus 2 (`54/318, 113`), Monster8 (`27..345, 113/239`), Monster4 (`27..345, 113`), RPG 4 (`39/228/417/606, 116` -> OnEnter `+46,+10` thành `85..652, 126`). | `ca_part1.c:580102-580231`, `578143`, khớp `prepare_stage_view.gd:48-69` |
| **`dword_E60A28`** (`CHiddenCatchPrepareStage`) | **Đã giải đủ 8 tọa độ:** `[(27,94), (133,94), (239,94), (345,94), (27,239), (133,239), (239,239), (345,239)]`. | `ca_part1.c:97181-97207` |
| **`sub_430729` & `sub_66036E`** (Sở hữu class) | **`sub_430729` = `CFishingLaterRankDialog`** (khớp offset `+920` `CGameSlotAutoEmotion*` & `+924` trong `sub_432835`); **`sub_66036E` = `CQuestBasicWnd::Draw`** (khớp offset `+449`, `+16647`, `+18795`, `+18804` `CGameSlot`, `+20176` `CIDSlot` trong `sub_667B9D`). | `ca_part1.c:38790, 40215`, `494263, 494452, 499701` |
| **`CGameSlot+4176` (`this[1044]`)** | **Đã giải trạng thái trong binary VN:** Chỉ được gán `0` tại ctor `sub_65023B`; nhánh đọc ở `sub_65056A` chỉ chạy khi **`sub_8DADD8()`** (`sub_8DAAD5()==84`, vùng `'T'`) trả về true. Quét toàn bộ `ca_part1.c`/`ca_part2.c` xác nhận **không có hàm setter nào ghi vào `CGameSlot+4176`** (tương tự `this[1286]=0` ở `L226303` & `this[42]=0` ở `L359858` đều bỏ trống trong client VN). | `ca_part1.c:480955, 481099-481103`, `ca_part2.c:123636` |
| **`dword_C4890C[0..9]`** (`slot_unknown_01`) | **Đã dump đầy đủ từ `.rdata` (`0x00C4890C..0x00C48933`, 40 B = `int32[10]`, nằm ngay trước `"AutoEmotion\0"` @ `0x00C48934`):**<br>**`[5, 6, 2, 2, 6, 0, 1, 3, 0, 0]`**<br>Ánh xạ `char_id` theo `fx/Attr/BomberAttr/bomber_attr.json`: `0 (C00)=5`, `1 (C01)=6`, `2 (C03)=2`, `3 (C05)=2`, `4 (C04)=6`, `5 (C06)=0`, `6 (C02)=1`, `7 (C07)=3`, `8 (C08)=0`, `9 (C09)=0`.<br>Truyền variant/team-color mặc định vào `sub_64FBC1`/`sub_64FCBF` -> `CGOEmotionActor+156` (`sub_5ABA54`) & `CGOCharDecoratorSet` (`sub_5AA665`) -> `sub_5C8694` -> `sub_5C59D6` (`"%s/%d"` khi `!= -1`). | `ca_unpacked.exe.i64` @ `0x00C4890C`; biên độ dài `10` khớp `sub_971798(dword_E60844)` trả `total(41) - type1(3) - type2(6) - type3(20) - type4(1) - type6(1) = 10` (`type0(8)+type5(2)`) và `rand() % 10` trong `sub_651505` (`0x6515EB`) / `sub_650EBC` (`0x651116`). |
| **`dword_E44F18` / `dword_E44F1C`** (`slot_unknown_02` — `CSlotListMain`) | **Đã dump đầy đủ từ `.data`/`.rdata` (`0x00E44F18..0x00E44F67`, 80 B = `10 × (int32 x, int32 y)`, kết thúc ngay trước `CPreviewAssistStock RTTI Type Descriptor` @ `0x00E44F68`):**<br>- 6 ô nhỏ (`0..5`, `S_BtItemSlot01`, `dx=75`): **`(33, 295), (108, 295), (183, 295), (258, 295), (333, 295), (408, 295)`** (`CGameSlot` cộng `+(28,2)` khi `sub_7F755F` true; nút Mua `+(14,71)`).<br>- 4 ô lớn (`6..9`, `S_BtItemSlot02`, `dx=114`): **`(25, 407), (139, 407), (253, 407), (367, 407)`** (`CGameSlot` cộng `+(11,11)` khi `sub_7F755F` false; nút Mua `+(39,112)` / `+(17,112)`).<br>*(So với Godot `shop_stage_view.gd:1229`: cùng bước nhảy `75`/`114`, nhưng Godot dùng gốc `(31, 232)` và `(31, 368)`).* | `ca_unpacked.exe.i64` @ `0x00E44F18`; xref `sub_7FA61A` (`0x7FA6E8..0x7FA710`), `sub_7FF4A7` (`0x7FF53F`, `0x7FF602`) |
| **`dword_E3CA38` / `dword_E3CA3C`** (`slot_unknown_02` — `CChattingStage`) | **Đã dump đầy đủ từ `.data`/`.rdata` (`0x00E3CA38..0x00E3CA97`, 96 B = `12 × (int32 x, int32 y)`):** lưới `6×2` (`stride_x = 126`, `stride_y = 149`, vùng hit-test `98×98`):<br>- Hàng 1 (`0..5`): **`(36, 82), (162, 82), (288, 82), (414, 82), (540, 82), (666, 82)`**<br>- Hàng 2 (`6..11`): **`(36, 231), (162, 231), (288, 231), (414, 231), (540, 231), (666, 231)`** | `ca_unpacked.exe.i64` @ `0x00E3CA38`; xref `sub_68AD81`, `sub_68D5F1`, `sub_68DC31` (và 5 hàm `CChattingStage` khác) |
| **Xác minh offset & cây lớp (`?` cũ)** | - **`CIDSlot`**: `CLevelIconEffector` nằm tại **`+84`** (`sub_905D77(this + 21)` trong `sub_651BA7`).<br>- **`CTimeLimitShopDlg`**: `CIDSlot` **`+7020`** (`this+1755`) @ `(488, 93)`, `CGOAvatar` **`+7244`** (`this+1811`), `CGameSlot` **`+8532`** (`this+2133`) @ `(510, 120)`.<br>- **`CGameSlotFanfare`**: kế thừa trực tiếp **`CGameSlot`** (gọi `sub_65023B`, **không** qua `CGameSlotAutoEmotion`); sprite couple là **`Item/ItemCoupleRing_S`** (`0x00C48980`).<br>- **`CChattingStage` vs `CSessionStage`**: `CSlotStage` (`sub_6915C5`) kế thừa `CSessionStage` (`sub_690790`, set `this[4770] = N`); lớp con `N = 12` tại `ca_part1.c:529006` (`sub_68EE57`) là **`CChattingStage`**. | `ca_unpacked.exe.i64`: `sub_651BA7`, `sub_4FE87F`, `sub_4FE8DB`, `sub_505700`, `sub_6519FD`, `sub_6915C5`, `sub_690790`, `sub_68EE57` |

### 5.2. Trạng Thái Còn Lại / Ghi Chú Kiểm Chứng

- **`.data`/`.rdata` còn `unknown`:** **`0` mục** (cả `slot_unknown_01` và `slot_unknown_02` trong `game_slot_matrix.jsonl` đã được giải đầy đủ trực tiếp từ `AnalizeVNClient/ca_unpacked.exe.i64` bằng IDA MCP).

| Hạng mục | Vị trí C++ / Tài nguyên | Trạng thái & Ghi chú |
| :--- | :--- | :--- |
| **Kiểm chứng pixel `Client/Assets/` lúc chạy Godot** | `CAGameSlotView`, `CASlotViewerView` | `Client/Assets/` **đã tồn tại đầy đủ trên đĩa** với cả 14 nhánh tài nguyên slot (`fx/Prepare/PRE_Img` [5], `fx/Etc/LevelIcons` [5], `fx/Item/ItemCoupleRing_S` [5], `fx/Pet` [418], `fx/Wave` [492], `charte/CharDeco` [663], `charte/CharDecoAdj` [426], `charte/GradeDeco` [80], `charte/LadderDeco` [10], `emote/Slot` [1106], `emote/IDDeco` [1267], `emote/Fanfare` [30], `emote/Character` [1370], `emote/Wave` [30]); chỉ còn bước **kiểm chứng pixel trực quan từng frame lúc chạy Godot** là chưa thực hiện. |
