# Ma Trận Reverse-Engineering: Cây Lớp `Bomber` & Cách Dùng `Assets/fx/` + `Assets/charte/` + `Assets/emote/`

> **Nguồn đối chiếu:** `AnalizeVNClient/ca_unpacked.exe` & `ca_unpacked.exe.i64` (IDA MCP, MSVC RTTI, `.rdata`), `ca_part1.c`, `ca_part2.c`, Google Drive (`1c5JaZBb3dtOpDeSaGTJNq4Do98GTtX6o`: `ca_class_registry_traced.json`, `fx/ObjectTable/ObjectTable/objecttable.json`, `fx/Attr/BomberAttr/bomber_attr.json`, `charte/ObjectTable/CharTEObjectTable/objecttable.json`, `emote/ObjectTable/EmoTEObjectTable/objecttable.json`), `assets_compact.txt` (`fx/` = 17.740 mục, `charte/` = 3.756 mục, `emote/` = 5.496 mục), và `Client/` (`sim/bomber/*`, `sim/bomb/*`, `view/bomber/go_bomber_view.gd`, `specs/PORT_STATUS.md`).
> **Nguyên tắc:** Mọi địa chỉ hàm C, dòng mã, kích thước `new`, số `case` trong factory `sub_576FCD`, offset thành viên và đường dẫn asset đều đối chiếu trực tiếp từ mã decompile & dữ liệu Drive/repo.

---

## 1. Sơ Đồ Cây Kế Thừa Đầy Đủ Của `Bomber` (C++ Gốc vs. Godot `Client/`)

Hàm factory trung tâm **`sub_576FCD(int type, int world_ctx)`** (`ca_part1.c:309686-309835`) cấp phát và khởi tạo toàn bộ **27 loại lớp `CGOBomber` (`case 0..26`)** dùng trong Shop, Square và In-Game. Ngoài ra còn 3 lớp hiển thị UI kế thừa trực tiếp từ `CGOAvatar`.

```text
CGameObject (144 B | ctor sub_58D298 @ ca_part1.c:329315, dtor sub_58D1C9 @ 329295)
└── CGOAvatar (13 slot paper-doll | sub_58EC45 @ 330980 / sub_58E548 @ 330604)
    ├── [UI / Display — Không qua CGOBomberBase]
    │   ├── CGOCAHeroDlgBomber  (sub_41DDFE / sub_41DE82 @ ca_part1.c:23197, 23212)   [Godot: extends GameObject*]
    │   ├── CGODisplayBomber    (sub_44ECDE / sub_44ED1C @ ca_part1.c:63877, 63887)   [Godot: extends GameObject*]
    │   └── CGONaviBomber       (sub_451FCE / sub_45201E @ ca_part1.c:66599, 66611)   [Godot: extends GameObject*]
    │
    └── CGOBomberBase (sub_592A2B @ 334003 / sub_592A5E @ 334012)
        └── [Godot thêm tầng trung gian: GOCharacter (go_character.gd) — KHÔNG tồn tại trong C++]
            └── CGOBomber (sub_5A3F7D @ 347946 / sub_5A2D93 @ 347164; MI: +IEffectRegister @+8, +CBombOwner @+1288, +IGridBaseBombUseAbleObject @+1296, +IAIAbleObject @+1524, +IEatObject @+1528, +IAbilityObject @+1532, +IUseAbleSpecialItem @+1536)
                │
                ├── [case 0]  CGOShopBomber               (12.428 B | sub_7EECF2 / sub_7EEA58 @ ca_part1.c:832990, 832819)
                │
                ├── [case 5]  CGOSquareBomber             (12.728 B | sub_8651F6 / sub_865314 @ ca_part2.c:21342, 21409)
                │   ├── [case 6]  CGOSquareNPCGuideBomber (13.744 B | sub_8665C5 / sub_866672 @ ca_part2.c:22265, 22284)
                │   └── [case 25] CGOLobbySquareBomber    (14.068 B | sub_4D48F6 / sub_4D45EB @ ca_part1.c:173472, 173247)
                │       └── [case 7] CGOLobbySquareQuestNpc (14.072 B | sub_4BE46B / sub_4BE4E6 @ ca_part1.c:155340, 155359)
                │
                └── [case 1]  CGOGameBomber               (12.600 B | sub_5B231F / sub_5AF829 @ ca_part1.c:359635, 357374; +IEventListener @+12412)
                    ├── [case 2]  CGOCaptainBomber        (12.756 B | sub_748C72 / sub_748B78 @ 684890, 684825)
                    ├── [case 3]  CGOHedgehogBomber       (12.636 B | sub_74A690 / sub_74A7A1 @ 686194, 686277)
                    ├── [case 4]  CGOSurvivalBomber       (12.616 B | sub_74CAAC / sub_74C9D3 @ 687999, 687941)
                    ├── [case 8]  CGOTimebombBomber       (12.708 B | sub_74E3BD / sub_74DD71 @ 689404, 689072)
                    ├── [case 10] CGOTutorialBomber       (12.656 B | sub_79C1CF / sub_79BFF9 @ 759463, 759361)
                    ├── [case 11] CGOAIBattleBomber       (12.680 B | sub_78727A / sub_786F97 @ 738917, 738750) [Godot: GOAIBattleBomber + GOAIBomber]
                    │   ├── [case 19] CGOFighterOfLegendBomber (12.688 B | sub_488D21 / sub_488DAC @ 110341, 110359)
                    │   └── [case 24] CGOCAHeroGameBomber      (12.680 B | sub_41E579 / sub_41E610 @ 23618, 23659)
                    ├── [case 12] CGOZombieBomber         (13.300 B | sub_7AB992 / sub_7AB5DA @ 773228, 773046)
                    ├── [case 13] CGOCloverBomber         (12.732 B | sub_7AF04E / sub_7AEED2 @ 776460, 776371)
                    ├── [case 15] CGOSuperFighterBomber   (12.600 B | sub_7B6F1D / sub_7B6F9B @ 783140, 783156) [gate !sub_40176C()]
                    ├── [case 16] CGOZzolmanBomber        (12.604 B | sub_7BC38B / sub_7BC1C6 @ 787610, 787513) [+CSkillCharacter, gate]
                    ├── [case 17] CGOSnowBallBomber       (13.504 B | sub_7CFAF0 / sub_7CF8C3 @ 805885, 805794) [+CSkillCharacter +ISnowBallFightEventHandler, gate]
                    ├── [case 21] CGOIamBossBomber        (13.036 B | sub_4A3E40 / sub_4A2DB0 @ 133273, 132421) [+CSkillCharacter]
                    ├── [case 22] CGOHiddenCatchBomber    (12.608 B | sub_48A3B3 / sub_48A43E @ 111513, 111531)
                    ├── [case 23] CGONpcCaptainBomber     (12.760 B | sub_441A61 / sub_441913 @ 52280, 52191)
                    ├── [case 26] CGOSnowBearBomber       (13.532 B | sub_447D36 / sub_447ACE @ 57823, 57718) [+CSkillCharacter +ISnowBallFightEventHandler, gate]
                    ├── [Godot-only] GOCloneBomber        (go_clone_bomber.gd — không có trong binary C++)
                    └── [Abstract] CGOMonGameBomber       (sub_7B5887 / sub_7B5910 @ 781824, 781841)
                        ├── [case 9]  CGOStageClearBomber (12.644 B | sub_76A0BA / sub_769FA7 @ 714465, 714394)
                        │   └── [case 20] CGOOlympicShootingBomber (12.680 B | sub_48B559 / sub_48B5E2 @ 112398, 112419)
                        ├── [case 14] CGORPGBomber        (13.152 B | sub_7B1966 / sub_7B164F @ 778450, 778289) [+CSkillCharacter]
                        └── [case 18] CGOMonSeason2Bomber (12.800 B | sub_7D5847 / sub_7D55DA @ 811347, 811208) [+CSkillCharacter]
```

> **Lưu ý kiến trúc C++ ↔ Godot:**
> 1. `GOCharacter` (`Client/sim/bomber/go_character.gd`) và `GOCloneBomber` (`Client/sim/bomber/go_clone_bomber.gd`) là 2 lớp mở rộng riêng bên Godot (`ca_class_registry_traced.json` gắn `addr: null`).
> 2. `CGOAIBattleBomber` được tách thành 2 file ở Godot (`sim/bomb/goai_battle_bomber.gd` và `sim/bomber/goai_bomber.gd`).
> 3. `CGODisplayBomber`, `CGONaviBomber`, `CGOCAHeroDlgBomber` trong C++ kế thừa `CGOAvatar` (nên mang sẵn 13 slot `AvatarDeco`), còn trong `Client/sim/bomb/` hiện kế thừa `GameObject`.
> 4. `CGOLobbySquareQuestNpc` (`case 7`) không mang chữ `Bomber` trong tên lớp nhưng thực tế kế thừa trực tiếp `CGOLobbySquareBomber`.

---

## 2. Cơ Chế Dùng `Assets/fx/`, `Assets/charte/` & `Assets/emote/` Theo Từng Tầng Gốc

### 2.1. Bảng Dữ Liệu Gốc & Cơ Chế Nạp Layer (`fx/` vs `charte/` vs `emote/`)

| Nguồn dữ liệu | Vị trí C / Drive | Cách các lớp `Bomber` sử dụng |
| :--- | :--- | :--- |
| **`fx/Attr/BomberAttr`** (`bomber_attr.json`, mask `0x622E2740`) | `CBomberAttr` (`sub_971B9A`) | Định nghĩa **41 nhân vật (`id = 0..42`)**: `0..18` = `C00..C18`, `20..38` = `N01..N19`, `39` = `C15`, **`41` = `Z01`** (Zombie), **`42` = `B01`** (IamBoss). Cung cấp `Character/<Code>`, `Prepare/<Code>`, `Character/<Code>_Display`, `Character/<Code>_Portrait`, `Character/<Code>_Emotion` (`+400`, dùng cho `emote/`), cùng chỉ số tốc độ/bom/nước min-max. |
| **`fx/ObjectTable/ObjectTable`** (`objecttable.json`, 4.522 entries) | `sub_5C8265` / `sub_5C8694` (`ca_part1.c:379901-380051`) | Chứa **173** entry `Character/*`: **10 nhân vật** chia 3 lớp `_A/_B/_C` (`C02, C06, C08, C09, C10, C11, C12, C13, C17, C18` — 8 template/char); **29 nhân vật** chỉ có `_A` (3 template/char); cộng thêm **`Character/Bula`** (3 state -> `bula_ani`), **`Character/CaptainFlag`** (-> `fx/Character/C12-Flag`), **`Character/ExtensionShadow`** (-> `fx/ExtensionShadow/GourdBottleEffect`). `ObjectTable` **bỏ qua hậu tố `LayerStatic`/`LayerAdjust`**, được C++ ghép động qua `off_E48CA0[0..1]` (`0 = LayerStatic` dùng `sub_A325B0`, `1 = LayerAdjust` dùng `CWriteRLEModifyHLS sub_A32B90` nhuộm màu đội). |
| **`charte/ObjectTable/CharTEObjectTable`** (726 entries) | `sub_5C8265` (`dword_E60948`, `ca_part1.c:378895`) | Chứa `_ForITE` (12), `AvatarDeco` (369), `BombDeco` (39), `CharDeco` (250 — trong đó 50 mẫu trỏ sang `charte/CharDecoAdj/CharDecoAdj_*`), `GradeDeco` (40), `LadderDeco` (10). |
| **`emote/ObjectTable/EmoTEObjectTable`** (2.259 entries + 2 gói lẻ `C03_EmotionH009`, `C04_EmotionH102`) | `sub_5C8265` (`L378899`) & `CGOEmotionActor::sub_5ABF0D` | Chứa `Character` (696 template `C00..C13_EmotionA..H*` -> thư mục đĩa `emote/Character/C00..C11-Emotion*`), `Fanfare` (31), `IDDeco` (423), `Slot` (1.107). Nhánh `Bomber` chỉ tiêu thụ nhóm **`emote/Character/*`** qua `CGOEmotionActor`. |

### 2.2. Thứ Tự Vẽ Painter's Order Trong `CGOBomber::Draw` (`sub_5A700B`, `ca_part1.c:349870-350080`)

| Thứ tự vẽ | Thành phần / Thành viên C++ | Nguồn `Assets/fx/` | Nguồn `Assets/charte/` |
| :---: | :--- | :--- | :--- |
| **1** | Bóng dưới chân (`Shadow`) | `fx/Shadow/Shadow` (gắn cố định mặt đất khi nhảy) & `fx/ExtensionShadow/GourdBottleEffect` | — |
| **2** | Tàu cưỡi phía sau (`CGOShip` @ `this+2104` / `sub_59923A`) | `fx/Ship/*` (97 mục: `Airship*`, `Kart*`, `Octopus*`, `Turtle*`, `Chicken_Box00*`...) | — |
| **3** | Item đang hút phía sau thân (`CGOFieldItem` @ `this[2474]=+9896` từ `sub_595F46`/`sub_5B5828`, `this[2473]` frame `0..8`, khi `byte_E2E8E8[9*item+f] == 1`) | `fx/Item/*` (blit qua `byte_E2E8C4`, lệch X `dword_E2E810`, scale `dbl_E2E910` — đã dump đầy đủ ở mục 4.2) | *(Lưu ý lệch Godot: `Client/sim/bomber/go_bomber.gd:508-527` mượn tên `byte_E2E8E8`/`dword_E2E810` cho `CharDeco` trước/sau & lệch X `±2`, khác với `CGOFieldItem` trong C++)* |
| **4** | **Thân nhân vật 13 slot (`CGOAvatar`) hoặc `CGOEmotionActor` (`this[605]=+2420`)** | `fx/Character/%s_A.._C` (`LayerStatic` + `LayerAdjust`), hoặc vẽ **thay thế** bằng **`emote/Character/Cxx-Emotion*`** khi `sub_5ABA84(this+2420)` active & không cưỡi Tàu (`L349983-349991`) | `charte/AvatarDeco/A%02d_%2d_%04d` (`_0/_1` x `LayerStatic/LayerAdjust`, ghi đè slot `10->2,3`, `11->4,6`, `12->2,3,4,6`; bị ẩn trong lúc chạy `CGOEmotionActor`) |
| **5** | Tàu cưỡi phía trước (`sub_4C6FD5` + `sub_59923A`) | `fx/Ship/*` | — |
| **6** | Bóng nước trói (`CGOBubble`), `Bomb/IceBubble` (`this[603]=+2412`), `Game/IconCouple` (`this[2467]=+9868`) & hiệu ứng | `fx/Bomb/Bubble00` (`Bomb/Bubble`), `fx/Bomb/IceBubble`, `fx/Bomb/HELP!`, `fx/Game/IconCouple` | — |
| **7** | Khiên, cờ & hiệu ứng (`+2776..+3208` `Item/ShieldOn`, `ShieldFlash`, `TeamShieldOn`, `TeamShieldFlash`; `CGOSetItemEffect` @ `+3520`; `CGOGinsengEffect` @ `+3352`; `+9348` `CGOKartSand` (`Game/KartSand`); `+9492` `CGOFirstPlaceFlag` (`Game/FirstPlaceFlag`); `+9636` `CGOFinalFlag` (`Game/FinalFlag`); `CGameObject[12]` pool `MotionBlur` @ `+3680` & `+5408..+6128` `RainbowBlur*`/`StripeBlur*`) | `fx/Item/ShieldOn`, `ShieldFlash`, `TeamShieldOn`, `TeamShieldFlash`, `Item/GinsengEffect`, `fx/Game/KartSand`, `Game/FirstPlaceFlag`, `Game/FinalFlag`, `fx/MotionBlur/*` (22+ loại trail, `RainbowBlur{,Adjust,Static}`, `StripeBlur{,Adjust,Static}`, `FloorEffect*_*`) | `charte/CharDeco/CharDeco_%c%04d` & `CharDecoAdj/CharDecoAdj_*` (9 slot ở `this+7244`, slot `8` là bom) |
| **8** | Item đang hút phía trước thân (`!byte_E2E8E8[9*item+f]`) | `fx/Item/*` (`byte_E2E8C4`, `dword_E2E810`, `dbl_E2E910` — mục 4.2) | — |
| **9** | Huy hiệu, tên & chat trên đầu (`CGOGameId` @ `+6272`, `CGOChatBalloon` @ `+6444/+6656`, `CGOElecDisplay` @ `+6868`, `Game/SelfIndicator`) | `fx/Game/SelfIndicator*`, `Game/StartIndicator`, `fx/Ladder/Small_LD` & `Big_LD` | `charte/GradeDeco/GradeDeco_S001..S004_01..10` (`+ *G`), `charte/LadderDeco/LadderDeco_A*` |
| **10** | Bóng nước đặt ra (`CBombOwner` + `CBombDecoMan`) | `fx/Bomb/BasicBomb` (`Bomb/Bomb00`), `fx/Bomb/Fire00..` (`Flame/*`) | `charte/BombDeco/Bomb001..Bomb039` (`"BombDeco/Bomb%03d"`) |

### 2.3. Cơ Chế Dùng `Assets/emote/` Trên Nhánh `Bomber` (`CGOEmotionActor`)

| Thành phần / Cơ chế | Địa chỉ C & Vị trí | Cách dùng `Assets/emote/` & Chi tiết kỹ thuật |
| :--- | :--- | :--- |
| **Nhúng `CGOEmotionActor`** | `CGOBomber` @ **`this+2420`** (`this[605]`, `L348024/L347334`); `CGOCAHeroDlgBomber` @ **`this+3212`** (`this[803]`, `L23203/L23217`) | Hai điểm duy nhất trong cây `Bomber` nhúng trực tiếp `CGOEmotionActor` (`sub_5AB9A5`). `CGOBomber` đồng bộ `char_id` (`sub_5ABA45`, `+144`) và màu đội (`sub_5ABA54`, `+156`) khi tạo/đổi nhân vật (`L348685-348686`, `L339789`, `L340101`). |
| **Remap ID & Đường dẫn sprite (`emote/Character/*`)** | `sub_5ABF0D` (`ca_part1.c:354005-354185`); `sub_970B60` (`ca_part2.c:248222`); `CBomberAttr::sub_971E0B` (`ca_part2.c:249129`) | Nếu `char_id == 12` (`C12`) -> remap sang `6` (`C06`); `13` (`C13`) -> `0` (`C00`), giải thích vì sao đĩa `assets_compact.txt` chỉ có `1.370` mục `emote/Character/` cho **`C00..C11`** (không có `C12/C13`). `sub_971E0B` ghép `"%s%c%03d"` từ `BomberAttr+400` (`Character/Cxx_Emotion`), `cat+65` (`'A'..'H'`), `anim_id`, rồi tra `EmoTEObjectTable` qua `sub_5C8694` để lấy `LayerStatic` + `LayerAdjust`. |
| **Âm thanh đi kèm (`fx/Wave/Emotion*`, KHÔNG từ `emote/Wave/`)** | `sub_5ABF0D` (`ca_part1.c:354155-354181`) | Cắt chuỗi sau `'_'` để tạo `"Wave/%s"` (vd. `Wave/EmotionH046`). Trên đĩa, `30` file `Wave/EmotionH046..H059/sound.ogg` nằm trong **`fx/Wave/`**; còn `emote/Wave/` (`60` mục) chỉ chứa `Fanfare*` cho `CGOFanfareActor` ở Shop/Room. |
| **Kích hoạt, vẽ đè & ngắt biểu cảm** | `sub_595D7A` (`L337047`); `CGOBomber::Draw` (`L349983-349991`, `L346113`); `sub_5AB892` (`L353653`) | Màn chơi/UI gọi `sub_595D7A` (`CGamePlayStage` `L627604..630490`, `CShopStageNew` `L835849`, `CGOSquareBomber` `ca_part2.c:23260..24549`, `CGOLobbySquareBomber` `L176966..177211`). Khi active (`sub_5ABA84`) và không cưỡi Tàu (`!this[526]`), `vtable+556` vẽ `CGOEmotionActor` **thay toàn bộ thân `CGOAvatar`** (`vtable+552`). Bị tắt ngay (`sub_5AB892`) khi di chuyển (`L334687`), trúng/chết (`L339384, L343738, L343777`), lên Tàu (`L339742, L339769`), hoặc biến Nhím (`CGOHedgehogBomber` @ `L685990`) / Boss (`CGOIamBossBomber` @ `L134070`). |
| **Nhóm `emote/` KHÔNG dùng & trạng thái Godot `Client/`** | `CIDDecoMan`, `CGOFanfareActor`, `Client/sim/`, `Client/view/` | `emote/IDDeco/`, `emote/Slot/`, `emote/Fanfare/` **không** gắn vào `CGOBomber` hay `CGOGameId` (chúng thuộc Room/Lobby/Shop UI); `emote/Icon/Emotion_*icon` dùng cho bảng chọn `CEmotionWnd`/Shop. Ở Godot, `GOBomber`/`GOBomberView`/`GOAvatar` **chưa port `CGOEmotionActor`**; mới có `GOCAHeroDlgBomber.play_emotion()`, `GOAIBomber.send_emote_packet()` (`opcode 165`, throttle `166 ms`), và `CAAvatarRenderer` (`ca_avatar_renderer.gd:294`) cho UI Slot/Shop/MyInfo. |

---

## 3. Ma Trận `Assets/fx/`, `Assets/charte/` & `Assets/emote/` Cho Toàn Bộ 27 Lớp Factory + UI + Lớp Phụ Trợ

| `case` / Nhóm | Lớp C++ (`Godot`) | `Assets/fx/` sử dụng riêng / đặc trưng | `Assets/charte/` sử dụng & quy tắc đè |
| :---: | :--- | :--- | :--- |
| **`0`** | **`CGOShopBomber`** (`GOShopBomber`) | `Character/*`, `Bomb/BasicBomb`, `Item/Scanner`, `Item/Shield*`, `Item/Spring*` (gọi qua 7 `CShopActionBomber*`). | `AvatarDeco/*`, `CharDeco/*`, `CharDecoAdj/*`, `BombDeco/Bomb%03d` (thử đồ trực tiếp trên `CShopPlayWnd`). |
| **`1`** | **`CGOGameBomber`** (`GOGameBomber`) | Toàn bộ pipeline `CGOBomber` + **`Game/SelfIndicator*`**, `Game/StartIndicator`, `Ladder/Small_LD` & `Big_LD` (qua `CGOGameId`). | Toàn bộ `AvatarDeco/*`, `CharDeco/*`, `BombDeco/*` + **`GradeDeco/*`** & **`LadderDeco/*`** trên đầu nhân vật. |
| **`2`** | **`CGOCaptainBomber`** (`GOCaptainBomber`) | Kế thừa `CGOGameBomber` + gắn **`Character/CaptainFlag`** (`fx/Character/C12-Flag` tại `this[3153]`) + `Dialog/*` (`CGOCaptainDisplay`). | Kế thừa đầy đủ `charte/*` của `CGOGameBomber`. |
| **`3`** | **`CGOHedgehogBomber`** (`GOHedgehogBomber`) | Khi biến hình Nhím, nạp state `[58..67]` ngay trong `Character/*_A` trỏ tới **`fx/StaticChar/Hedgehog-*`** (10 anim: `Blink, Cry, Die, Faint, Hurrah, Slide, WalkDown/Left/Right/Up`) + `Dialog/*` (`CGOHedgehogDisplay`). | **Ẩn/tắt `CharDeco` & `AvatarDeco`** khi ở dạng Nhím (`ca_part1.c:686362`, `sub_5A9C8B -1, 1`). |
| **`4`** | **`CGOSurvivalBomber`** (`GOSurvivalBomber`) | Kế thừa `CGOGameBomber` (quy tắc mode Sinh tồn). | Kế thừa `CGOGameBomber`. |
| **`5`** | **`CGOSquareBomber`** (`GOSquareBomber`) | `Character/*`, `Shadow/Shadow`, `Square/*`, `Wave/*` (avatar đi lại ở Quảng trường). | `AvatarDeco/*`, `CharDeco/*`, `CharDecoAdj/*`, `GradeDeco/*`, `LadderDeco/*`. |
| **`6`** | **`CGOSquareNPCGuideBomber`** (`GOSquareNPCGuideBomber`) | Kế thừa `CGOSquareBomber` + 2 node `fx/Square/*` (`this+12744`, `this+12888` cho NPC hướng dẫn). | Kế thừa `CGOSquareBomber`. |
| **`7`** | **`CGOLobbySquareQuestNpc`** *(kế thừa case 25)* | Kế thừa `CGOLobbySquareBomber` + UI hướng dẫn `fx/LobbySquare/*`. | Kế thừa `CGOLobbySquareBomber`. |
| **`8`** | **`CGOTimebombBomber`** (`GOTimebombBomber`) | Kế thừa `CGOGameBomber` + **`Game/TimebombIndicator`** (`this[3170]`), **`Game/TimebombRoulette`** (`this[3176]`). | Kế thừa `CGOGameBomber`; cập nhật `AvatarDeco`/`CharDeco` khi nhận/truyền bom hẹn giờ (`ca_part1.c:689485-689580`). |
| **`9`** | **`CGOStageClearBomber`** (`GOStageClearBomber`) | Kế thừa `CGOMonGameBomber` + `StageClear/*`, `Monster/*`. | Kế thừa `CGOGameBomber`. |
| **`10`** | **`CGOTutorialBomber`** (`GOTutorialBomber`) | Kế thừa `CGOGameBomber` + bối cảnh `Tutorial/*`. | Kế thừa `CGOGameBomber`. |
| **`11`** | **`CGOAIBattleBomber`** (`GOAIBattleBomber` / `GOAIBomber`) | Kế thừa `CGOGameBomber` + item bot **`Item/ItemNiddle`**, **`Item/Shield`**, **`Item/Spring`**. | Kế thừa `CGOGameBomber`. |
| **`12`** | **`CGOZombieBomber`** (`GOZombieBomber`) | Đổi `char_id = 41` (`sub_597432(41)` @ `L773407`) -> **`fx/Character/Z01_A`**, thêm `Game/GoldflagImg`, `Game/ZombieImg`, `ZombieInfectionEffect_*`, `ZombieSeedEffect`, `Dialog/*`. | **Reset/ẩn trang phục người (`sub_58E9B5`, `sub_593F9F`)** khi hóa Zombie `Z01`. |
| **`13`** | **`CGOCloverBomber`** (`GOCloverBomber`) | Kế thừa `CGOGameBomber` + `Dialog/*` nhiệm vụ Clover. | Kế thừa `CGOGameBomber`. |
| **`14`** | **`CGORPGBomber`** (`GORPGBomber`) | Kế thừa `CGOMonGameBomber` + `+CSkillCharacter` + **`RPG/*`** (`Rpg_GameStage*`, `Rpg_Entrance*`, `Rpg_Arrow*`, `SkillTable`), `TileRPG/*`, `CGORPGDamageEffectBomber`. | Kế thừa `CGOGameBomber`. |
| **`15`** | **`CGOSuperFighterBomber`** (`GOSuperFighterBomber`) | Kế thừa `CGOGameBomber` + `MotionBlur/Blur_Sfighter` & chuỗi chiêu Super. | Kế thừa `CGOGameBomber`. |
| **`16`** | **`CGOZzolmanBomber`** (`GOZzolmanBomber`) | Kế thừa `CGOGameBomber` + `+CSkillCharacter` + **`Game/Zzol*`**, **`RPG/ZzolmanSkillTable`**. | Kế thừa `CGOGameBomber`. |
| **`17`** | **`CGOSnowBallBomber`** (`GOSnowBallBomber`) | Kế thừa `CGOGameBomber` + `+CSkillCharacter +ISnowBallFightEventHandler`: state `[80..85]` của `Character/*_A` (`SnowHit03_A`, `SnowDying_A`, `SnowSpin*_A`), `Bomb/Snow*`, **`Game/Snow*`** (9 template ObjectTable), `CGOSnowBomberHpEffect`. | Kế thừa `CGOGameBomber`. |
| **`18`** | **`CGOMonSeason2Bomber`** (`GOMonSeason2Bomber`) | Kế thừa `CGOMonGameBomber` + `+CSkillCharacter` + **`MonsterSeason2/*`** (`SkillTable`). | Kế thừa `CGOGameBomber`. |
| **`19`** | **`CGOFighterOfLegendBomber`** (`GOFighterOfLegendBomber`) | Kế thừa `CGOAIBattleBomber` (bot giải đấu Huyền thoại). | Kế thừa `CGOAIBattleBomber`. |
| **`20`** | **`CGOOlympicShootingBomber`** (`GOOlympicShootingBomber`) | Kế thừa `CGOStageClearBomber` + **`BnbOlympic/*`**. | Kế thừa `CGOStageClearBomber`. |
| **`21`** | **`CGOIamBossBomber`** (`GOIamBossBomber`) | Đổi `char_id = 42` (`sub_597432(42)` @ `L133649`) -> **`fx/Character/B01_A`** (thêm state `[76..85]` `BeforeAttackB_A` / `AttackB_*`), **`IamBoss/*`** (`B01_gaugebar`, `SealSkill1..2`, `SealSkill_Bar`, `B01-Effect-Transform`), **`Game/BonusLife*`**, `Item/Spring*`. | **Reset/ẩn trang phục thường** khi biến thành Boss `B01`. |
| **`22`** | **`CGOHiddenCatchBomber`** (`GOHiddenCatchBomber`) | Kế thừa `CGOGameBomber` + **`Item/ItemHCHint`**, `HiddenCatch/*`, `Prepare_HC/*`. | Kế thừa `CGOGameBomber`. |
| **`23`** | **`CGONpcCaptainBomber`** (`GONpcCaptainBomber`) | Kế thừa `CGOGameBomber` + cờ/logic NPC Captain (`Character/CaptainFlag`). | Kế thừa `CGOGameBomber`. |
| **`24`** | **`CGOCAHeroGameBomber`** (`GOCAHeroGameBomber`) | Kế thừa `CGOAIBattleBomber` trong chế độ `CAHero/*`. | Kế thừa `CGOAIBattleBomber`. |
| **`25`** | **`CGOLobbySquareBomber`** (`GOLobbySquareBomber`) | Kế thừa `CGOSquareBomber` + **`LobbySquare/*`**, **`FishingObjects/*`** (`aSquareFishingc_2`). | Kế thừa `CGOSquareBomber`. |
| **`26`** | **`CGOSnowBearBomber`** (`GOSnowBearBomber`) | Kế thừa `CGOGameBomber` + `+CSkillCharacter +ISnowBallFightEventHandler`: `Game/SnowBallArrow*`, **`Game/SnowBearStone`** (`Monster/Boss_Snow_Spin/Explode/Effect`), `Game/Snow_effect_Hit`. | Kế thừa `CGOGameBomber`. |
| **UI** | **`CGODisplayBomber` / `CGONaviBomber` / `CGOCAHeroDlgBomber`** | `fx/Character/*`, `fx/BnbNavi/*` (`Navi`), `fx/CAHero/*` (`CAHeroDlg`) + `emote/*` (`CGOEmotionActor` trong `CAHeroDlg`). | Cả 3 kế thừa **`CGOAvatar`** (nên dùng `AvatarDeco/*`) và nhúng **`CGOCharDecoratorSet`** (`sub_5AA2F4` -> `CharDeco/*`, `CharDecoAdj/*`). |
| **Phụ trợ** | `CBomberAttr`, `CGOCharDecoratorSet`, `CBombDecoMan`, `CGOMotionBlur`, `CGOBomberEffect`, `CSquareGOBomberEffect`, `CGOBomberIconEffect`, `CGOSnowBomberHpEffect`, `CGORPGDamageEffectBomber`, `IBomberExternalContext*`, `CBomberDecoDlg`, `CUpgradeBomberNoticeDlg` | `Attr/BomberAttr`, `MotionBlur/*`, `IamBoss/*`, `Game/*`, `Dialog/*`, `Etc/*`. | `ObjectTable/CharTEObjectTable`, `CharDeco/*`, `CharDecoAdj/*`, `BombDeco/*`, `GradeDeco/*`, `LadderDeco/*`, `Icon/*`. |

---

## 4. Kiểm Toán Các Mục `unknown` Liên Quan Tới `Bomber` (Đã Giải Toàn Bộ)

### 4.1. File `unknown/unsupported` trong `_report.json` (`1.443` mục trên Google Drive) thuộc `Bomber`

| File trong `_report.json` | Lớp `Bomber` sử dụng | Trạng thái & Kết quả kiểm tra trực tiếp trên Drive + `Client/Assets/` + `ca_unpacked.exe` |
| :--- | :--- | :--- |
| **`fx/Attr/BomberAttr`** | `CBomberAttr` -> toàn bộ cây `CGOBomber` | **Đã giải (`resolved_from_drive`)**: `status: "ok"`, `mask: 0x622E2740`, `41` nhân vật (`id = 0..42`). |
| **`fx/ObjectTable/ObjectTable`** | Toàn bộ cây `CGOBomber` | **Đã giải (`resolved_from_drive`)**: `status: "ok"`, `4.522` entries (`173` template `Character/*`). |
| **`fx/ObjectTable/NameTable`** | Bảng tên dùng chung (`fx/*`) | **Đã giải (`resolved_from_drive`)**: `status: "ok"`, `size: 3.141 B`, `type: "encrypted_xml"`, `mask: 0x7B57EB26` -> `data.xml` (`<NameTable><ScriptObjectTemplateNames><Desc name="Game/MonPudadak1".../>`). |
| **`charte/ObjectTable/CharTEObjectTable`** | `CGOAvatar`, `CGOCharDecoratorSet`, `CBombDecoMan`, `CGOGameId` | **Đã giải (`resolved_from_drive`)**: `status: "ok"`, `726` entries (`_ForITE`, `AvatarDeco`, `BombDeco`, `CharDeco`, `GradeDeco`, `LadderDeco`). |
| **`fx/RPG/SkillTable`** | `CGORPGBomber` + `CSkillCharacter` | **Đã giải (`resolved_from_drive`)**: `status: "ok"`, `size: 9.236 B`, `mask: 0x15723D34` -> `data.xml` (`11` `<Skill Type="0..">` như `DirectBomb`, `CrossBomb`, `RectNuclearBomb`, `RemoteNuclearBomb`...). |
| **`fx/RPG/ZzolmanSkillTable`** | `CGOZzolmanBomber` + `CSkillCharacter` | **Đã giải (`resolved_from_drive`)**: `status: "ok"`, `size: 3.929 B`, `mask: 0x164E7308` -> `data.xml` (`10` `<Skill Type="0..">`: `DirectBomb`, `CrossBomb`, `RectNuclearBomb`, `RemoteNuclearBomb`...). |
| **`fx/RPG/SnowBallSkillTable`** | `CGOSnowBallBomber` + `CSkillCharacter` | **Đã giải (`resolved_from_drive`)**: `status: "ok"`, `size: 515 B`, `mask: 0x51D2B400` -> `data.xml` (`1` `<Skill Type="10" Name="BigSnowBall">`). |
| **`fx/MonsterSeason2/SkillTable`** | `CGOMonSeason2Bomber` + `CSkillCharacter` | **Đã giải (`resolved_from_drive`)**: `status: "ok"`, `size: 427 B`, `mask: 0xBEA586EC` -> `data.xml` (`1` `<Skill Type="11" Name="ThrowNuclearBomb">` với `Len=3`, `Damage=5`, `Cooltime`...). |
| **`fx/Map/{IamBoss01..06,08; Ladder01..05; LobbyPet01..02}`** (14 map) | `CGOIamBossBomber`, `CGOGameBomber`, `CGOPet` | **Đã giải (`resolved_from_drive`)**: cả **14/14** thư mục map đều `status: "ok"`, `type: "map"` (chứa `map.json`, `script.xml`, `raw.bin`, `meta.json`). |
| **`fx/Etc/FxLang`** | Không dùng trong `Bomber` / binary | **Đã giải (`resolved` — không mã hóa)**: `Client/Assets/fx/Etc/FxLang/raw.bin` (53.836 B) là bảng chuỗi nhị phân Nexon **`ISTF` v1** thuần (`magic="ISTF"`, `ver=1`, `field8=31`, `lang_cnt=4`: `0x0404` zh-TW, `0x0411` ja-JP, `0x0412` ko-KR, `0x0804` zh-CN; bản ghi UTF-16LE hoạt động gồm `0x0412` + `0x0804`, ví dụ `General/NotRegisteredId` = `'등록되지 않은 유저 아이디입니다.'` / `'您还没有注册账号。'`). Cả `"FxLang"` lẫn `"ISTF"` có **`0` kết quả** trong `ca_unpacked.exe` — tài nguyên đa ngôn ngữ legacy không còn được cây `Bomber` gọi. |

### 4.2. Các Mục `.rdata`, Vtable MI & Bất Thường Dữ Liệu (Đã Giải Bằng `ca_unpacked.exe` + IDA MCP + MSVC RTTI)

| Ký hiệu / Nhóm | Vị trí C / Binary | Trạng thái | Giá trị / Bằng chứng đã xác minh |
| :--- | :--- | :---: | :--- |
| **11 slot `144 B` `CGameObject` trong `CGOBomber`** | `ca_part1.c:307032-307061, 345722-345762, 350152-350215` | **Đã giải** | `+2632` (`this[658]`) = overhead icon/team; `+2776..+3208` = `Item/ShieldOn`, `ShieldFlash`, `TeamShieldOn`, `TeamShieldFlash`; `+5408..+6128` = `MotionBlur/RainbowBlur{,Adjust,Static}` & `StripeBlur{,Adjust,Static}`; `+6444/+6656` = cặp `CGOChatBalloon`; `+9348` (`CGOKartSand`) = `Game/KartSand`; `+9492` (`CGOFirstPlaceFlag`) = `Game/FirstPlaceFlag`; `+9636` (`CGOFinalFlag`) = `Game/FinalFlag`. |
| **`dbl_C34088`** | `sub_59900F` (`0x599099..0x5990c9`) | **Đã giải** | **`0.55`** (`double`, hex `9a9999999999e13f`). Nhân cả rộng (`[esi+0x20]`) lẫn cao (`[esi+0x24]`) của sprite item đang cầm (`this[2335]`) với `0.55`, vẽ tại `(x + 12, y)` qua `sub_A270D0` với alpha `0x99` (`153`). |
| **`byte_E2E8E8`** (`0x00E2E8E8`, `4x9` B) | `CGOBomber::Draw` (`0x5A71BD..0x5A72AA`, `0x5A7551..0x5A7600`) | **Đã giải** | Index `9 * sub_5B58E1(item) + frame(0..8)` (`sub_5B58E1` trả `item->this[60]`). `1` = vẽ sau thân, `0` = vẽ trước thân: row 0 `[1,1,1,1,1,0,0,0,0]`, row 1 `[1,1,1,1,1,1,1,1,1]`, row 2 `[1,1,1,1,1,0,0,0,0]`, row 3 `[1,1,1,1,1,0,0,0,0]`. *(Ghi chú: Godot `go_bomber.gd:508-527` mượn tên ký hiệu này cho `CharDeco`, khác `CGOFieldItem` của C++)*. |
| **`byte_E2E8C4`** (`0x00E2E8C4`, `4x9` B) | `CGOBomber::Draw` (`0x5A7277`, `0x5A75FA`) | **Đã giải** | Chế độ blit (`1` = `sub_A270D0`, `0` = `sub_A270C0`): row 0 `[1,1,1,1,1,1,1,0,0]`, row 1 `[1,1,1,1,1,1,1,1,1]`, row 2 `[1,1,1,1,1,1,1,0,0]`, row 3 `[1,1,1,1,1,1,1,0,0]`. |
| **`dword_E2E810`** (`0x00E2E810`, `4x9` `int32`) | `CGOBomber::Draw` (`0x5A7266`, `0x5A75FA`) | **Đã giải** | Lệch X (px) khi vẽ `CGOFieldItem` đang hút: row 0 `[12,12,12,5,5,-8,-8,-16,-16]`, row 1 `[12,12,12,10,10,7,7,5,5]`, row 2 `[12,12,12,13,13,20,20,27,27]`, row 3 `[12,12,12,10,10,7,7,5,5]`. *(Row 4 `+0x90`: `[0,0,0,0,0,-1,-1,-2,-2]` là bảng liền kề 5 dword cuối `0xE2E8A0..0xE2E8B3`, không thuộc 4x9)*. |
| **`dbl_E2E910`** (`0x00E2E910`, `double[9]`) | `CGOBomber::Draw` (`0x5A7225`, `0x5A75B9` — địa chỉ `14870800`) | **Đã giải** | Hệ số scale W/H theo frame `0..8` của `CGOFieldItem` đang hút: **`[0.55, 0.55, 0.55, 0.65, 0.65, 0.9, 0.9, 1.0, 1.0]`**. |
| **10 vtable MI ẩn danh + 3 interface con của `CGOBomber`** | `CompleteObjectLocator` (`[vt-4]`) trong `ca_unpacked.exe` | **Đã giải** | `off_C349EC` (`COL 0xCB9E9C`) = `CGOBomber@+0`; `off_C349E0` (`0xCB9EB0`) = `CGOBomber` **`IEffectRegister@+8`**; `off_C349C4` (`0xCB9EC4`) = `CGOBomber` **`CBombOwner@+1288`**; `off_C347AC` (`0xCB9F14`) = `CGOBomber` **`IAbilityObject@+1532`**; 3 vtable interface cùng `sub_5A3F7D`: `off_C33AEC` = **`IAIAbleObject@+1524`**, `off_C33BA0` = **`IEatObject@+1528`**, `off_C33C2C` = **`IUseAbleSpecialItem@+1536`** (kèm `IGridBaseBombUseAbleObject@+1296` trong `ClassHierarchyDescriptor`). `off_C359AC` (`0xCBA334`) = `CGOGameBomber@+0`; `off_C356D4` (`0xCBA3D4`) = `CGOGameBomber` **`IEventListener@+12412`**. `off_C35CFC` (`0xCBA43C`) = `CGOGameId` **`IEffectRegister@+8`**. `off_C35D94` (`0xCBA450`) = **`CGOGameResultNew@+0`** (`GameResultDocumentConstant@+144`, `GameBonus@+145`). `off_C33D54` (`0xCB9C18`) = **`CGOKartSand@+0`** (`Game/KartSand`). `off_C33E74` (`0xCB9CE8`) = **`CGOFinalFlag@+0`** (`Game/FinalFlag`). |
| **Bất thường `BomberAttr` (`id=17` vs `39`, khoảng trống `19, 40`)** | `sub_9710C1` (`0x9710E2`) & `bomber_attr.json` | **Đã giải** | `sub_9710C1` cấp phát `43` slot (`id=0..42`, stride `412 B`). Phân nhóm theo trường `type` trong `bomber_attr.json` cho thấy rõ ranh giới: **khối playable (`0..18`)**: `type=0` (`0..7` `C00..C07`), `type=5` (`8..9` `C08..C09`), `type=2` (`10..15` `C10..C13, C17, C18`), `type=1` (`16..18` `C14..C16`, trong đó **`id=17` là `Character/C15` playable**, chỉ số `5/9, 2/9, 2/8`); **`id=19` = slot biên để dành** giữa playable và NPC; **khối NPC (`20..39`, `type=3`)**: `N01..N19` (`20..38`) + **`id=39` là `Character/C15` bản NPC** (`type=3`, chỉ số khác `6/9, 3/9, 3/7`); **`id=40` = slot biên để dành** giữa NPC và **khối biến hình mode (`41..42`)**: `type=4` `id=41` `Z01`, `type=6` `id=42` `B01`. |
| **`ObjectTable` dấu cách thừa** | `fx/ObjectTable/ObjectTable/objecttable.json` | **Đã giải** | `'ExtensionShadow/GourdBottleEffect '` là typo dữ liệu gốc upstream — chỉ cần `.strip()` khi nạp. |
| **4 lớp `addr: null` trong `ca_class_registry_traced.json`** | RTTI scan toàn bộ `ca_unpacked.exe` | **Đã giải** | Cả 4 lớp (`CGOAIBomber`, `CGOCharacter`, `CGOCloneBomber`, `CGOMotionBlur`) có **`0` RTTI match** trong binary gốc — đều là lớp trừu tượng phía Godot: `CGOAIBomber` trùng với `CGOAIBattleBomber`; `CGOCharacter` là tầng Godot trung gian; `CGOCloneBomber` là lớp bọc decoy phía Godot (binary chỉ có asset `Wave/Item_CloneBomber`); `CGOMotionBlur` không tồn tại trong C++ (`CGOBomber` nhúng trực tiếp mảng `CGameObject[12]` tại `+3680` trong `sub_5A3F7D` @ `0x5A4403`, `sub_5A7C19` là method của `CGOBomber`, RTTI binary chỉ có **`CMotionBlurFloorEffect`**). |
