# Ma Trận Reverse-Engineering: Màn Hình Game (`CGameStage` / `CGameContext` / `CPlayMap` / `CMapScript` / `CMapAction`) & Liên Kết Map ↔ Tile ↔ Bomber ↔ Bom

> **Nguồn đối chiếu:** `AnalizeVNClient/ca_unpacked.exe.i64` (IDA MCP, `.data`/`.rdata`, RTTI, vtables), `AnalizeVNClient/ca_unpacked.exe`, `ca_part1.c`, `ca_part2.c`, `Client/Assets/` (`fx/Map/*/script.xml`, `fx/ObjectTable/ObjectTable/objecttable.json`), và Godot `Client/` (`Client/sim/game_stage.gd`, `Client/sim/hud/game_context.gd`, `Client/sim/hud/game_play_map.gd`, `Client/sim/hud/game_wnd.gd`, `Client/sim/tile_grid.gd`, `Client/sim/runtime/match_controller.gd`, `Client/view/runtime/game_stage_view.gd`, `Client/view/stage/game/game_stage_hud_view.gd`, `Client/sim/system/dynamic_map_man.gd`, `Client/sim/system/map_action*.gd`, `Client/sim/meta/lobby/map_script_square.gd`).
> **Nguyên tắc:** Mọi số lượng class, địa chỉ hàm C, dòng mã, offset bộ nhớ, kích thước cấp phát và tên file Godot đều được kiểm chứng trực tiếp. Toàn bộ `unknown` thuộc client binary (`.data`/`.rdata`, RTTI, vtables, `script.xml`) từ `game_screen_matrix.jsonl` đã được kiểm chứng và giải trực tiếp; chỉ còn các logic thuần phía server (không nằm trong client binary) là gắn **`unknown`**.

---

## 1. Thống Kê Toàn Bộ Class Quản Lý Màn Hình Game (C++ Gốc vs. Godot `Client/`)

Tổng hợp đếm trực tiếp theo `vftable` trong `ca_part1.c` / `ca_part2.c` và file `.gd` thực tế trong `Client/`:

| Nhóm Quản Lý / Thực Thể | Số Class C++ (vftable) | Danh Sách C++ Chính (file:line) | Đối Ứng Godot `Client/` (đếm file `.gd`) |
| :--- | :---: | :--- | :--- |
| **GameStage** (màn trận) | **2** | `CGameStage` (`ca_part1.c:633724`), `CHiddenCatchGameStage` (`ca_part1.c:100401`) | `Client/sim/game_stage.gd` + `Client/view/runtime/game_stage_view.gd` (2.162 dòng) + `Client/view/stage/game/` (2 file: `game_stage_hud_view.gd`, `rpg_skill_bar_view.gd`) |
| **PlayMap / StageMap** (lưới map) | **7** | `CStageMap` (`ca_part1.c:552832`), `CPlayMap` (`ca_part1.c:668039`), `CGamePlayMap` (`ca_part1.c:614162`), `CHiddenCatchPlayMap` (`ca_part1.c:82353`), `CRPGStageMap` (`ca_part2.c:317537`), `CShopPlayMap` (`ca_part1.c:835471`), `CSquarePlayMap` (`ca_part2.c:40095`) | `Client/sim/hud/game_play_map.gd`, `Client/sim/tile_grid.gd`, `Client/sim/meta/lobby/square_play_map.gd`, `Client/sim/runtime/match_controller.gd` (5.554 dòng) |
| **GameStrategy** (luật HUD/bố cục) | **5** | `CGameStrategy` (`ca_part1.c:826315`), `CNormalGameStrategy` (`ca_part1.c:828501`), `CConfusedFightGameStrategy` (`ca_part1.c:826019`), `CMonSeason2GameStrategy` (`ca_part1.c:827209`), `CRPGGameStrategy` (`ca_part1.c:830315`) | `Client/sim/hud/game_strategy.gd` (trong 30 file `Client/sim/hud/`) |
| **GameWnd** (cửa sổ con HUD) | **5** | `CGameWnd` (`ca_part1.c:825791`), `CGameCardWnd` (`ca_part1.c:860060`), `CGameMiniMapWnd` (`ca_part1.c:823726`), `CGamePartyWnd` (`ca_part1.c:823905`), `CGameQuestWnd` (`ca_part1.c:825193`) | `Client/sim/hud/game_wnd.gd` + `Client/view/stage/game/game_stage_hud_view.gd` |
| **Component** (chế độ chơi, non-UI) | **34** | `CComponent` (`ca_part1.c:674396`), `CDefaultComponent` (`ca_part1.c:819648`), `CAIBattleComponent`, `CBonusComponent`, `CBulaComponent`, `CCaptainComponent`, `CCloverComponent`, `CConfusedFightComponent`, `CFighterOfLegendComponent`, `CGoldFlagComponent`, `CHedgehogComponent`, `CHiddenCatchCompetitionComponent`, `CHiddenCatchNormalComponent`, `CHiddenCatchSingleComponent`, `CIamBossComponent`, `CKartComponent`, `CMonSeason2Component`, `CMonsterComponent`, `CNpcCaptainComponent`, `CRPGComponent`, `CRabbitCatchComponent`, `CSnowBallBonusComponent`, `CSnowBallFightComponent`, `CSnowBearComponent`, `CStageClearComponent`, `CSuperFighterComponent`, `CSurvivalComponent`, `CTakeCareOfEventComponent`, `CTimebombComponent`, `CTutorialComponent`, `CWriggleComponent`, `CZombieComponent`, `CZzolmanComponent`, `IPrepareBonusMapComponent` | `Client/sim/modes/`: **52** `.gd` file |
| **ComponentAddOn** (tiện ích gắn chế độ) | **5** | `IComponentAddOn` (`ca_part1.c:788450`), `CComponentAddOnMonster` (`ca_part1.c:790387`), `CComponentAddOnRevival` (`ca_part1.c:791881`), `CComponentAddOnSkill` (`ca_part1.c:799286`), `CComponentAddOnSpecialTile` (`ca_part1.c:108050`) | Gộp trong `Client/sim/modes/` & `Client/sim/runtime/match_controller.gd` |
| **MapScript** (bộ chạy kịch bản map) | **9** | `CMapScript` (`ca_part1.c:647499`), `CMapScriptGeneral` (`ca_part1.c:823426`), `CMapScriptLobbySquare` (`ca_part1.c:162393`), `CMapScriptRPG` (`ca_part1.c:778507`), `CMapScriptRabbitCatch` (`ca_part1.c:728669`), `CMapScriptSprinkler` (`ca_part1.c:691640`), `CMapScriptSquare` (`ca_part2.c:36760`), `CMapScriptStageClear` (`ca_part1.c:695388`), `CMapScriptWriggle` (`ca_part1.c:763681`) | Chỉ có **1** file `map_script*.gd`: `Client/sim/meta/lobby/map_script_square.gd`; chạy action qua `DynamicMapMan` (đã nối vào `MatchController.step_tick` & `StageRouter`) |
| **MapAction** (lệnh kịch bản map) | **42** | `CMapAction` (`ca_part1.c:819969`) + 41 lớp con (`Airplane`, `Attack`, `Bomb`, `ChageBGM`, `CreateCollidingObj`, `CreateEffectArea`, `CreateScriptObj`, `DestroyBox`, `DropItem`, `EventMessage`, `Ground`, `Item`, `LobbySquareDefault`, `MissileAttack`, `Move`, `Mp3`, `ObjAnim`, `ObjState`, `OrderScript`, `Pattern`, `RabbitAppear`, `RabbitCreate`, `RabbitDisappear`, `RabbitSuicide`, `RabbitTransfer`, `RabbitWait`, `Say`, `SetGameArea`, `ShowEffect`, `SpecialAttack`, `SquareDefault`, `SquareInit`, `State`, `Teleport`, `TileControl`, `TriggerOption`, `Turn`, `Wait`, `Wave`, `WrigglePattern`, `WriggleState`) | **42** class sim: **41** file `map_action*.gd` trong `Client/sim/system/` + **1** `map_action_tile_control.gd` trong `Client/sim/tile/` *(kèm 2 file test trong `Client/tests/`)* |
| **Tile / SpecialTile** (ô bản đồ) | **16** | `CGOTile`, `CGOTileDecorator`, `CGOTileEntrance`, `CGOTileFixed`, `CGOTileGBB`, `CGOTileGround`, `CGOTileLap`, `CGOTileMoveAbleBox`, `CGOTilePassable`, `CGOTileStatic`, `CGOTileStaticButton`, `CGOTileStaticFishing`, `CGOTileStaticLucci`, `CGOTileStaticReactive`, `CComponentAddOnSpecialTile`, `CSpecialTileAttrList` (`ca_part1.c:1065`) | `Client/sim/tile/`: **19** `.gd` file (gồm cả `map_action_tile_control.gd`) + `Client/sim/tile_grid.gd` |
| **DynamicMap / Grid / Trigger** | **5** | `CDynamicMapMan` (`ca_part1.c:593588`), `CGridMan` (`ca_part1.c:757156`), `CSensorTrigger` (`ca_part2.c:70590`), `CNpcTrigger` (`ca_part1.c:309846`), `CMapActionTriggerOption` (`ca_part1.c:724325`) | `Client/sim/system/dynamic_map_man.gd` (dùng `Array[MapAction]`) trong **102** file `Client/sim/system/` |
| **Bomb / BombOwner** | **8** | `CGOBomb` (`ca_part1.c:331744`), `CGOBombDomino`, `CGOBombExplosionEffect`, `CGOBombSprinkler`, `CBombOwner`, `CBombOwnerDomino`, `CBombOwnerMonster`, `CBombOwnerNotBomber` | `Client/sim/bomb/`: **87** `.gd` file (gồm bomb/flame/bubble/item/effect phụ) |
| **Bomber** | **4** | `CGOBomber` (`ca_part1.c:347177`), `CGOBomberBase` (`ca_part1.c:334006`), `CGOBomberEffect`, `CGOBomberIconEffect` | `Client/sim/bomber/`: **16** `.gd` file |
| **Flame** (tia nước) | **1** | `CGOFlame` (`ca_part1.c:354701`) | Nằm trong `Client/sim/bomb/` |
| **Bubble** (bóng nước / băng) | **3** | `CGOBubble` (`ca_part1.c:307070`), `CGOBubbleObject` (`ca_part2.c:154268`), `CGOIceBubble` (`ca_part1.c:807656`) | Nằm trong `Client/sim/bomb/` |
| **Item / ItemMan** | **4** | `CGOItem` (`ca_part1.c:362657`), `CGOItemEffect`, `CGameItemMan` (`ca_part2.c:52202`), `CItemMan` (`ca_part2.c:69009`) | Nằm trong `Client/sim/bomb/` & `Client/sim/system/` |
| **Obstacle** (bẫy/cản) | **6** | `CGOObstacleGum`, `CGOObstacleLaser`, `CGOObstacleLaser1`, `CGOObstacleLaser2`, `CGOObstacleTrap`, `CGOObstacleTrapV` | Nằm trong `Client/sim/bomb/` / `Client/sim/tile/` |

> **Chênh lệch tổng quan:** `Client/sim/runtime/` có **9** `.gd` file, trong đó `match_controller.gd` (`5.554` dòng) gom trung tâm việc nạp map, tile, box, bom, tia nước, vật phẩm, quái và chuyển chế độ chơi; còn ở C++ các trách nhiệm này phân tán rõ theo cây `CGameStage` → `CGameContext` → `CPlayMap` → `CComponent*` / `CMapScript*` / `CGameStrategy*`.

---

## 2. Sơ Đồ Kiến Trúc & Kích Thước Bộ Nhớ Lõi (C++ Gốc)

```text
CGameStage (stage_id = 18 | ctor sub_70CBAF @ ca_part1.c:633700 | vftable @ 633724)
│   ├── this[5342] : CGameClock* (từ CGameContext::sub_6E204D)
│   ├── this[5394] : Result dialog (58.040 B | sub_6F987B)
│   ├── this[5404] : CComponent* list dự phòng (swap trong sub_70C5DC)
│   ├── this[5407] : CGameContext* đang hoạt động (getter sub_6FFFDB @ L622311)
│   ├── this[5409..5410] : vector<CGameContext*> (cấp phát sub_70C325 @ L633175, 1.962.884 B/instance)
│   ├── this[5413] (+21652) : danh sách CComponent* đang chạy
│   ├── this[5417] (+21668) : CGameStrategy* (factory sub_700F05 @ L623376)
│   ├── this[5418..5420] (+21672..21680) : tối đa 3 CGameWnd* con (tạo tại sub_70139A @ L623554 khi mode == 17 RPG)
│   │       ├── [0] CGameQuestWnd   (3.380 B  | sub_7E54F0)
│   │       ├── [1] CGameMiniMapWnd (1.344 B  | sub_7E36D6)
│   │       └── [2] CGamePartyWnd   (16.236 B | sub_7E3A0E)
│   └── this[5561] (+22244) : CLuckyCardSelectDlg* (4.144 B | sub_5E905B)
│
└── CGameContext (1.962.884 B ≈ 1,87 MB | ctor sub_6EE9C9 @ ca_part1.c:608239)
    ├── this[4]  (+16)        : helper bẫy/tile (sub_75244F, 380 B, Tile12_Static_Tr*)
    ├── this[5]  (+20)        : void** mảng phụ (count sub_6E3D95)
    ├── this[6]  (+24)        : CGOBomber** mảng nhân vật (getter sub_6E5C2B @ L599554, count sub_6E3D75)
    ├── this[7]  (+28)        : helper object (sub_579E9F, 236 B)
    ├── +48                   : pool CGOGhost (16 × 122.624 B = 1.961.984 B | sub_5B4808)
    ├── this[490512] (+1.962.048) : CPlayMap* (getter sub_6E206E @ L595573; factory sub_6906D1 @ L530191)
    ├── +1.962.064            : 2 × 1.392 B HUD/slot phụ (sub_5B7250)
    ├── +1.962.076            : CGameClock (getter sub_6E204D / sub_6E1999)
    └── +1.962.868            : bomber vector (sub_6E1F05)
        │
        └── CPlayMap (0xA83320 = 11.023.136 B ≈ 10,51 MB; CHiddenCatchPlayMap = 0xA83E88 = 11.026.056 B)
            │   ctor sub_734272 @ ca_part1.c:668011 | dtor sub_734A9E
            │   Biến thể qua factory sub_6906D1 (gọi từ sub_6E1D4C @ L595279):
            │     0 -> CShopPlayMap (0xA83320)
            │     1 -> CGamePlayMap (0xA83320)
            │     2 -> CHiddenCatchPlayMap (0xA83E88)
            │     3 -> CSquarePlayMap / sub_4653A8 (0xA83320)
            │
            ├── Lưới 101×101 = 10.201 ô (khởi tạo trong sub_7266FF @ L655405, scale 40×40 px/ô):
            │   ├── this+1265  (40.804 B)  : CGOTileGround*[]
            │   ├── this+11466 (40.804 B)  : CGOTileStatic* / CGOTilePassable*[] (tra qua sub_7293B4 @ L658383)
            │   ├── this+21667 (40.804 B)  : con trỏ vật cản / bom / box (kiểm tra trong sub_72C076 @ L660835)
            │   ├── this+31874 (+0x1F208, 584 × 10.201 = 5.957.384 B) : inline struct box/object (sub_5ACBD7)
            │   ├── +0x5CD910  (324 × 10.201 = 3.305.124 B) : inline struct decorator/cây/overlay (sub_5B6003)
            │   └── 13 mảng phụ theo ô 101×101 = 10.201 (11×12 B + 1×8 B + 1×16 B tại 0x8F4944..0xA5B364):
            │       đã giải vai trò toàn bộ từ caller thực tế (xem Bảng 3.3 bên dưới)
            ├── this[1212] (+8)   : danh sách vật phẩm/hiệu ứng động theo hàng Y
            ├── this[1213] (+508) : danh sách CGOBomber theo hàng Y
            ├── this[1214] (+708) : danh sách vật thể phía trước theo hàng Y
            ├── this[1216]        : danh sách entity nổi/không cắt (CGOBomber / đặc biệt)
            └── this[1219..1220] (+4876) : std::vector<CMapScript*> (sub_72B8B2)
```

---

## 3. Ma Trận Liên Kết Map ↔ Tile ↔ Bomber ↔ Bom (Hiển Thị & Tương Tác)

### 3.1. Pipeline Hiển Thị (C++ `CGameStage::sub_718C5A` / `CPlayMap::sub_72C756` vs. Godot `GameStageView`)

Hệ tọa độ gốc trên màn hình `800×600`: mỗi ô **`40×40 px`** (`TILE_SIZE = 40`), góc bàn cờ tại **`(20, 40)`** (`BOARD_OFFSET = Vector2(20, 40)`).

| Bước Vẽ | Hàm C++ & Thứ Tự Layer | Thành Phần Hiển Thị | Đối Ứng Godot `game_stage_view.gd` (`z_index`) |
| :---: | :--- | :--- | :--- |
| **1** | `sub_69B08E` + `sub_6FFD69` (`CGameStrategy::vtable+20`) | Nền stage và khung HUD phía sau | `_stage_bg_sprite.z_index = -200` |
| **2** | `sub_70D6BE` | Icon map `(23, 5)`, theme `(46, 7)`, tên map `(64, 8)` | `GameStageHudView` / overlay HUD |
| **3** | `sub_6FFDF2` (`CGameStrategy::vtable+24` / fallback `sub_67CE08`) | Lớp phụ trước khi vẽ map | Nền khung trận |
| **4a** | `CPlayMap::sub_72C756` (`ca_part1.c:661182-661719`) — pre-layer & ground | Hiệu ứng `dword_A831F8`, dịch camera `loc_A83174/78`, `sub_726D74`, tile nền `this+1265`, tile đi qua `sub_7293B4`, overlay sensor `this+1226` | `_ground_layer.z_index = -100`, `_dynamic_overlay_drawer.z_index = -10` |
| **4b** | `sub_72C756` — shadow pass | Bóng của static/decorator (`this+11466`, `0x5CD910` `vtable+64`) | `o_node.z_index = -50` (layer bóng/sàn phụ) |
| **4c** | `sub_72C756` — **quét Y-sorted từng hàng** `row = row_start..row_end - 1` (`dword_8F47E4..F0`) | Trong mỗi hàng: static tile (`this+11466`, tự làm mờ **alpha/2** via `sub_5B5922(v42/2)` khi bomber đứng sau!), inline box (`this+31874`, stride `584`), rồi lần lượt `this[1212]` (+8), **`this[1213]` (+508, `CGOBomber` + kiểm tra bụi/cover)**, `this[1214]` (+708) | `o_node.z_index = r * TILE_PX + 39` (`game_stage_view.gd:988, 994`) — sắp thứ tự theo đáy hàng `r` |
| **4d** | `sub_72C756` — lớp nổi & mái che cao | Thực thể không cắt `this[1216]`, lớp mái/cây cao `0x5CD910` (khi `sub_5B58BD != 0`), overlay bomber (`sub_6E2119`, `sub_6E9E4A`), `loc_A832E8` | Overlay trên hàng `>= 0` (cắt dưới `_overlay_layer`) |
| **5** | `sub_6FFD87` (`Strategy vtable+28`), `sub_6FFDA5` (`+19940`), `sub_70582A`, `sub_708B3D` (`Component vtable+144`), `sub_715D1C` (dim alpha 80/170), `sub_708B72` (`Component vtable+24` + `sub_72B710` MapScript overlay + `sub_6E9869` + `Component vtable+148`), `sub_6FFDC9` (3 `CGameWnd`), `sub_7014BE` (UI/chat) | HUD chế độ, bóng tối kết thúc, lớp vẽ của `CMapScript`, 3 cửa sổ RPG (`Quest`/`MiniMap`/`Party`), chat & UI | `_overlay_layer.z_index = 2000` |

### 3.2. Cơ Chế Tương Tác (Va Chạm, Đặt Bom, Bóng Nước, Bẫy & Component)

| Cặp Liên Kết | Cơ Chế C++ Gốc | Cơ Chế Godot `Client/` |
| :--- | :--- | :--- |
| **Map ↔ Tile** | `CPlayMap` lưu trực tiếp mảng con trỏ 101×101 (`this+1265` ground, `this+11466` static/passable, `this+21667` blocking/bomb/box) + 2 mảng inline struct (`this+31874` stride `584`, `+0x5CD910` stride `324`). `sub_7293B4` (`L658383`) tra `CGOTilePassable`. | `TileGrid` (`TILE_SIZE = 40`) quản lý lưới ô; `Client/sim/tile/` tách 19 file lớp tile & control; `MatchController` cập nhật trạng thái ô và phá box. |
| **Bomber ↔ Tile / Bomb (Va chạm)** | `sub_72C076` (`L660835`): kiểm tra bom/vật cản tại ô (`this+21667`); `sub_72C0DF`: kiểm tra nhiều cờ đi qua được; `sub_72C18E`: kiểm tra đường đi / đặt bom. | `MatchController` đọc `TileGrid` & danh sách bom/hộp hoạt động để kiểm tra di chuyển, trượt, đẩy hộp và đặt bom. |
| **Bomber ↔ Bomb / Flame / Bubble / Item** | `CGameContext` giữ mảng `CGOBomber**` (`this[6]`), cập nhật trong `CGameStage::sub_718CF3` (`sub_704AFA`, `sub_716B75`, `sub_702AA6`, `vtable+256`). Bom (`CGOBomb` + `CBombOwner*`), tia nước (`CGOFlame`), bóng nước (`CGOBubble` / `CGOIceBubble`), vật phẩm (`CGOItem` / `CGameItemMan` / `CItemMan`) tương tác trên ô lưới `this+21667` và các list `this[1212..1216]`. | `Client/sim/bomb/` (87 file) & `Client/sim/bomber/` (16 file) được điều phối tập trung trong `MatchController` (`5.554` dòng). |
| **GameStage ↔ Strategy / Component / HUD** | `sub_700F05` (`L623376`) chọn `CGameStrategy`: `CNormalGameStrategy(0)` (`2.356 B`), `CNormalGameStrategy(1)` (`2.356 B`, mode `18/21/25`), `CRPGGameStrategy` (`3.100 B`, mode `17`), `CMonSeason2GameStrategy` (`4.304 B`), `CConfusedFightGameStrategy` (`2.408 B`, map/mode `114`). `this[5413]` chạy danh sách `CComponent*` (`vtable+60` init, `vtable+20` tick, `vtable+24/144/148` draw). | `Client/sim/modes/` (52 file) + `Client/sim/hud/game_strategy.gd` + `GameWnd` + `GameStageHudView`. |
| **Map ↔ DynamicMapMan / Trigger** | `CDynamicMapMan` (`dword_E60930`) cấp thông tin map/tên/thời gian qua `sub_6EC237`; `CSensorTrigger`, `CNpcTrigger`, `CMapActionTriggerOption` kích hoạt hiệu ứng/script theo ô `40×40`. | `AppContext` (`app_context.gd:12,116,1595`) tạo `dynamic_map_man: DynamicMapMan`; **cả `MatchController.step_tick` (`match_controller.gd:1193-1194`) và `StageRouter` (`stage_router.gd:163-164`) đều gọi `ctx.dynamic_map_man.step(GameObject.TICK_MS)`** khi `running == true` (test tại `test_special_tiles.gd:383-389`). |

### 3.3. Giải Mã Toàn Bộ 13 Mảng Lưới `101×101` (`10.201` Ô) Trong `CPlayMap` (`0x8F4944..0xA5B364`)

Đếm từ `CPlayMap::sub_734272` (`ca_part1.c:668083-668096`) & `sub_7266FF` (`L655414-655438`): gồm **10 mảng `12 B` (`sub_4450F8`) + 1 mảng `12 B` bitmask (`sub_573913`) + 1 mảng `8 B` (`sub_722618`) + 1 mảng `16 B` (`sub_72F8EF`)**.

| Offset `CPlayMap` | Stride | Accessor chính | Vai trò thực tế (kiểm chứng qua caller C++) |
| :--- | :---: | :--- | :--- |
| **`0x8F4944`** | `12 B` | `sub_7295D8` / `sub_729890` | **Tường cứng / hard-block** — kiểm tra đầu tiên ở `sub_72C0DF` (`L660862`), `sub_72A864` (`L659569`), `sub_72C18E` (`L660874`), chặn tia bom (`L660057`). |
| **`0x912770`** | `12 B` | `sub_72975F` / `sub_729A24` | **Cờ cấm đặt bom / ô hạn chế** — ghép OR với `0x9E3AA4` (`sub_58D4DA`), `sub_729009`, và bit `4` của `0x9F796C` (`L331541`). |
| **`0x93059C`** | `12 B` | `sub_729616` / `sub_729B30` | **Cản đặt động / Shop box** — bật/tắt trong `CShopPlayMap::sub_7F1C8B` (`L835544, 835616`); kiểm tra khi `a4[1]` bật ở `sub_72C0DF` (`L660863`). |
| **`0x94E3C4`** | `12 B` | `sub_72985E` / `sub_7298E9` | **Cờ địa hình tĩnh không đi qua** — kiểm tra cùng `sub_7293B4` (`CGOTilePassable`) tại `L132836, L340673`. |
| **`0x96C1F4`** | `12 B` | `sub_72991D` / `sub_729970` | **Refcount hộp / vật cản phá được** — giảm ở `CGOTileGBB` (`L370978`), `CGOTileMoveAbleBox` (`L372264`), `CShopPlayMap` (`L835543`); tăng/giảm vùng rect ở `sub_5B905B` (`L365339`); chặn tia bom (`L660059`). |
| **`0x98A020`** | `12 B` | `sub_729573` / `sub_7297EE` | **Refcount bom đang chiếm ô** — giảm khi nổ/dời bom (`L332069, 332090, 310367, 835542`), kiểm tra ở `sub_72A864` (`L659573`) & `sub_72C18E` (`L660884`). |
| **`0x9A7E4B`** | `12 B` | `sub_726A25` (`L655535-595`) | **Refcount bounding-box 4 góc thực thể** — chia rect `(x, y, x+w, y+h)` cho `40 px`, tăng/giảm 4 ô góc (gọi tại `L61952, 62402, 706838, 708145, 712030, 712164`). |
| **`0x9C5C78`** | `12 B` | `sub_729520` / `sub_729826` | **Refcount vật cản động phủ nhiều ô** — cập nhật cả vùng rect cạnh `0x96C1F4` trong `sub_5B905B` (`L365338`); kiểm tra kèm `sub_72C076` ở `sub_72C0DF` (`L660864`). |
| **`0x9E3AA4`** | `8 B` | `sub_722618` / `sub_726CB9` | **Smart ptr object cản / đặc biệt theo ô** — kiểm tra `sub_58D4DA` trong `sub_729A24` (`L658787`) và đọc khi vẽ Y-sorted `sub_72C756` (`L661479, 661523`). |
| **`0x9F796C`** | `12 B` | `sub_72964B` / `sub_7299A8` / `sub_729701` | **Bitmask 5 bit hướng + tâm** — `bit 4`=`-1` (tâm), `bit 2`=`0`, `bit 3`=`1`, `bit 0`=`2`, `bit 1`=`3`; dời theo hộp đẩy trong `sub_730EF4` (`L665097`). |
| **`0xA15798`** | `12 B` | `sub_726F76` (`L655905`) / `L653522` | **Mã tile đặc biệt `Tile33_Static_Tu*`** (`1..2`, chuỗi `dword_E3EBEC/E3EC08` @ `ca_part2.c:545910-545921`). |
| **`0xA335C4`** | `12 B` | `sub_7241AF` / `sub_726FB2` / `L653542` | **Mã tile đặc biệt `Tile33_Box_Turnb*` / `Tile33_Passble_P*` / `Tile33_Passble_S*`** (`3..13`, `dword_E3EAD4..E3EBD0` @ `ca_part2.c:545800-545899`), dời cùng hộp đẩy ở `sub_730EF4` (`L665088`), xóa cùng `0x98A020` ở `sub_729573` (`L658480`). |
| **`0xA5B364`** | `16 B` | `sub_72F8EF` / `L660027-145` | **Vector vùng nguy hiểm tia bom (`std::vector<void*>`)** — lan truyền bom chữ thập (`type=1`) hoặc vuông (`type=2`), dừng tại `0x8F4944`, `0x96C1F4`, hoặc cạnh `CGOTilePassable`. |

---

## 4. Kịch Bản Chạy Một Trận (Lifecycle: Enter → Tick → Draw → End)

1. **Vào màn & Khởi tạo (`CGameStage::sub_71B519` → `sub_71A9EC` @ `L644754`):**
   - Reset `this[4926]`, đọc 16 slot người chơi (`sub_8E9BF6`), lấy `map_id` (`sub_8E9977`).
   - Gắn `CGameStrategy` (`sub_6FFCC4`), tạo 3 cửa sổ phụ RPG nếu `sub_8E78DB() == 17` (`sub_70139A`: `CGameQuestWnd`, `CGameMiniMapWnd`, `CGamePartyWnd`).
   - Cache `CGameClock*` (`this[5342]`), preload `Bomb/Bubble00` (`sub_6FFCED` @ `L622109`), gọi `vtable+60` trên toàn bộ `CComponent*` trong `this[5413]`.
2. **Nạp Map & Spawn Bomber (`sub_718AC8` @ `L643010`):**
   - Gọi `CGameContext::vtable+12` (nạp dữ liệu map vào `CPlayMap` qua factory `sub_6906D1`).
   - Gọi `sub_6EBC30` (`L605516`): `sub_6EACE5` hủy bomber/bẫy cũ, `sub_6EB9A9` spawn `CGOBomber` theo slot (`sub_576FCD` + `sub_6E5AC2`).
   - Gọi `sub_6EC237` (đọc tên map, thời gian, thuộc tính từ `CDynamicMapMan` `dword_E60930`), `sub_6E3AFE` (`Game/GameStage_Type_icon`), `sub_70D493`, `sub_715C3A`, tạo mới result dialog (`58.040 B`).
3. **Vòng lặp Update mỗi tick (`CGameStage::sub_70572A` @ `L627250` → `sub_71BF9A` @ `L645798`):**
   - Khi đồng hồ còn chạy (`sub_6E19F6`): tính số tick `a3 - a2 + 1`, phát âm đếm ngược SFX `165` khi `1001 <= rem_ms <= 9999` (`off <= 0x2326`); hết giờ thì gọi `sub_704837` (`OnMatchEnd`).
   - Trong từng tick của `sub_71BF9A`: `sub_70485C` → `sub_701646` (ngắt sớm nếu `this[5343]`) → `sub_701668` → **`sub_718CF3`** (update `CGOBomber`) → **`sub_70B57D`** (kiểm tra thắng/thua & timer đội) → **`sub_708BF6`** (`CComponent::vtable+20`) → **`sub_6FFE5A`** (update 3 `CGameWnd` via `vtable+16`).
   - Sau vòng tick: `sub_715E1B`, `sub_719C5D` (cập nhật dialog kết quả / phần thưởng / lucky card `this[5561]`).
4. **Vẽ từng frame (`CGameStage::sub_718C5A` @ `L643082`):** chạy theo đúng thứ tự 5 bước tại Mục 3.1 (bao gồm quét Y-sorted từng hàng trong `CPlayMap::sub_72C756`).

### 4.1. Chi Tiết Thông Số `CGameStage` Nạp Khi Vào Màn Chơi

| Pha | Nguồn / Hàm C++ | Thông số & Tài nguyên nạp | Đích lưu / Tác dụng |
| :--- | :--- | :--- | :--- |
| **Pha 1 (`sub_71A9EC`)**<br>`ca_part1.c:644754-644885` | `dword_E60884` → `sub_8E9BF6(0..15)` | **16 slot người chơi** (`580 * i + this[121] + 124`, `ca_part2.c:136495`) | Mảng tạm `v25[16]` truyền vào `vtable+588(map_id, v25)` = `sub_718AC8` (`CGameStage::vtable+588`, slot 147 @ `0x00C557B8`) |
| **Pha 1** | `sub_8E9977` (`+508`, `ca_part2.c:136338`) | **`map_id`** (`uint16`) | Chọn map, `CGameStrategy`, và metadata từ `CDynamicMapMan` |
| **Pha 1** | `sub_8E78DB` (`this[228]`, `ca_part2.c:134058`) | **`game_mode`** | Chọn `CGameStrategy` (`sub_700F05`); nếu `== 17` (RPG) nạp thêm `RPG/RPG_ChatBG` + khung chat & 3 `CGameWnd` |
| **Pha 1** | `sub_8E7E3F` (`this[84]`), `dword_E60884 + 312` | **Cờ & giới hạn thời gian (ms)** (`L644802-817`); nhánh region/flag ép `120000 ms` (`L644830-834`) | Nạp vào `CGameClock*` (`this[5342]` qua `sub_6E1F0C`) + theme/map từ `CDynamicMapMan` (`dword_E60930`) |
| **Pha 1** | `sub_6FFCC4`, `sub_701277`, `sub_7012A3`, `sub_70139A` | `CGameStrategy*` (`this[5417]`), slot HUD (`this + 4784`), **3 `CGameWnd`** khi RPG (`Quest` `3.380 B`, `MiniMap` `1.344 B`, `Party` `16.236 B`) | `this[5417]`, `this + 4784`, `this + 21672..21680` |
| **Pha 1** | `sub_6FFCED` (`L622109`), `sub_71A6E1` (`L644619`) | Preload **`Bomb/Bubble00`** và danh sách icon **`Icon_EventItem*`** (`dword_EA5018`) | Cache sprite dùng chung trong trận |
| **Pha 1** | Reset state + vòng `this[5413]` | Xóa bộ đếm/mảng (`this[4926]`, `this[4930..4937]`, `this[5378]` 64 B, `this[5400..5401]`, `this[5421..5423]`, `this[5500]`, `this[5536..5546]`, `this[5555..5556]`), gọi `CComponent::vtable+60` | Khởi tạo sạch trạng thái trận & chế độ chơi |
| **Pha 2 (`sub_718AC8`)**<br>`ca_part1.c:643010-643079` | `CGameContext::vtable+12`, `sub_6EBC30` | Dữ liệu map (`CPlayMap` qua `sub_6906D1`) + spawn **`CGOBomber`** theo slot (`sub_6EACE5` + `sub_6EB9A9`) | `CGameContext` sẵn sàng mô phỏng |
| **Pha 2** | `sub_6EC237` (`ca_part1.c:605928-605964`) | Metadata bản đồ từ `CDynamicMapMan` (`dword_E60930`): tên map, theme, thời gian, thuộc tính map | Gán vào `CGameContext` (`sub_6E1FD9/FC5/FE9`, `sub_6EBA1E`) |
| **Pha 2** | `sub_6E3AFE` (`ca_part1.c:597474`) | Sprite **`Game/GameStage_Type_icon`** (frame theo `game_mode`, ví dụ `18/21/25` → frame `7`) | `this[490535]` / `this[490534]` trong `CGameContext` |
| **Pha 2** | `sub_70D493`, `sub_715C3A`, `sub_70B578`, `sub_701368` | `map_id`, cờ `sub_8E7E3F`, cờ `sub_8E7A7F != -1`, số người chơi (`this + 4781`), danh sách đội & map/mode info | Thiết lập đội, điều kiện thắng/thua & HUD |
| **Pha 2** | `sub_6F987B` (`58.040 B`), `sub_704ED0` | Hủy/tạo mới dialog kết quả trận + reset bộ đếm kết thúc (`this[5503..5504]`) | `this[5394]` |

### 4.2. Camera Map Lớn & Chế Độ 2 Người Chơi Nội Bộ (2P)

| Cơ Chế | Class / Hàm C++ Gốc | Chi Tiết Kỹ Thuật Đã Kiểm Chứng | Đối Ứng Godot `Client/` |
| :--- | :--- | :--- | :--- |
| **Cuộn camera map lớn** *(không có class `CCamera` riêng; `CScroll*` chỉ là widget UI)* | **`CPlayMap`** (`sub_71FDC9` `L649159`, `sub_7201D3` `L649565`, `sub_722019` `L651491`, `sub_71FEFA`/`sub_71FF16` `L649255`, `sub_728874` `L657670`, `sub_72F59A` `L663650`, `sub_728AFC` `L657797`, `sub_72906D` `L658172`, `sub_732C45` `L666841`) | Viewport tại `loc_A8314C..58` (rộng/cao `loc_A83144/48` qua `sub_720023/2A`); vùng đệm (margin) 4 phía `loc_A8315A..68` mặc định **`200, 200, 200, 200` px** (`sub_734272` `L668106-109`); độ dịch render âm `loc_A8316C/70` cộng thêm `loc_A83174/78` (script/rung qua `sub_732C45`) trong `sub_72C756`; kẹp vùng giới hạn `loc_A831E6`; `sub_728874` xuất dải ô hiển thị `dword_8F47E4..F0` để culling. | **Chưa port** — `game_play_map.gd` và `game_stage.gd` hiện chưa có biến/hàm camera hay scroll. |
| **Chế độ 2P nội bộ** *(không chia đôi màn hình / split-screen)* | `sub_99AEE3(dword_E60880) >= 2` (`ca_part2.c:284080`) + `CGameStage` (`L623414, 624797, 629160, 629216, 632026, 634584, 645025`) + **`CMonSeason2GUI2P`** (`ca_part1.c:827772`) | Dùng chung **một** `CGameContext` / `CPlayMap` (`this[5407]`). Mảng `CPlayMap::loc_A83188` lưu `(x, y)` cũ của tối đa **2 nhân vật local** (`v6 = 0, 1` trong `sub_72F59A` `L663723-795`) để tính delta camera `sub_71FDC9` + kẹp `sub_7201D3`. `CGameStage` lặp `0..sub_99AEE3()-1` (chặn tối đa `2` ở gói thưởng/kết thúc) cho input (`sub_7083EC`), bật/tắt điều khiển (`L634584`), gửi kết quả (`L629160/216`). `sub_700F05` dời khung chat khi 2P (`MonSeason2`: `(442, 500)` thay vì `(457, 525)`). | `game_stage_view.gd` đã có HUD 2P: `is_two_player_match()`, `_item_box_2p_res` (`Game/ItemBox01`), `_quick_bar_bg_p1` (frame `1` @ `(24, 564)` thay vì frame `0` @ `(153, 564)`), `_quick_bar_bg_p2` (frame `2` @ `(324, 564)`), `_quick_slots_p2` (6 ô). |

### 4.3. Kết Thúc Màn Chơi (Thường) & Tự Qua Màn / Nạp Map Mới (Boss / Monster Nhiều Màn)

| Chế Độ / Bước | Class & Hàm C++ Gốc | Chi Tiết Đã Kiểm Chứng | Đối Ứng Godot `Client/` |
| :--- | :--- | :--- | :--- |
| **Kiểm tra thắng/thua (thường)** | `CGameStage::sub_70B57D` (`ca_part1.c:632235-632373`, gọi từ `L645821`) → `sub_709969` (`L630684-630735`) | Khi trận còn chạy (`!sub_6E2007(CGameContext*)`) và không phải mode đặc biệt (`*(this+22136) != 1 && !sub_6FFFE2(this)`), hàm đếm số team còn sống (`v23`). Khi **`v23 <= 1`**, gọi `sub_709969(this, bomber)` — cho phép `CComponent*` trong `this[5413]` can thiệp qua `vtable+100`; nếu không bị chặn thì xử lý/khóa bomber và gửi kết quả (`sub_88842A` + `vtable+448(..., 15)`). | `Client/sim/runtime/match_controller.gd` |
| **Hiển thị kết quả & phần thưởng (thường)** | `CGameStage::sub_719C5D` (`L644054-644101`, gọi tại `L645844`) → `sub_7190C6` (`L643385`) | Khi `sub_6E2007(CGameContext*) != 0`: `this[5394]` (`+21576`, `58.040 B`, `sub_6F987B`, vftable `off_C54B6C` — **`CGameResultDocument`**, `TD 0x00E3E70C`, nạp `aGamePatresultd`, `aGameResultimg`, `aGameZombieimg`, `aGameResultimg2`, `aGameWriggleres`, `aGameLadderresu`, `aGameResultinfo`) gọi `sub_7190C6` để tạo các dialog: **`CGameResultRewardDlg`** (`this[5395]`, `+21580`, `8.396 B`, `sub_6FEB99` @ `L621391`, cấp phát `L643723-643737`, update `sub_6FCC69`), **`CLuckyCardSelectDlg`** (`this[5561]`, `+22244`, `4.144 B`, `sub_5E905B`, update `sub_5E99FE`), **`CMonSeason2ResultDlg`** (`this[5396]`, `+21584`, `340 B`, `sub_524976` @ `L241264`, `TSingleton<CMonSeason2ResultDlg>`; nhánh khác cấp phát `3.616 B` qua `sub_603A29`, vftable `off_C3E88C` — **`CRPGGameResultDlg`**, `TD 0x00E31900`). Các dialog khác theo mode trong binary: `CDlgAIBattleResult`, `CDlgAntarcticResult`, `CGOSuperFighterResult`, `CWinningResultDlg`, `IMon2ResultUI`. | `Client/view/stage/result/game_result_dlg_view.gd` (`CGameResultRewardDlg`, `CDlgAIBattleResult`, `CDlgAntarcticResult`, `CGOSuperFighterResult`) + `Client/view/social/minigame_care_dlg_view.gd` (`CLuckyCardSelectDlg`) |
| **Thoát về phòng / sảnh** | `CGameStage::sub_708FFE` (`ca_part1.c:630136-630167`) | Chuyển stage (`20` nếu `sub_8DB058()` else `11`) và đặt `this[5343] = 1` để ngắt vòng lặp tick. | `Client/sim/stage.gd` (`next_stage_id`) |
| **Component & Script chế độ boss / nhiều màn** | **`CStageClearComponent`** (`L695843`, RTTI-cast tại `sub_7190C6` `L643878`), **`CMonSeason2Component`** (`L816233`), **`CMonsterComponent`** (`L782285`), **`CIamBossComponent`** (`L137952`), **`CMapScriptStageClear`** (`L695388`) | Cả `CStageClearComponent` (`L696904`) và `CMonSeason2Component` (`L816415`) đều RTTI-cast `CMapScript` sang **`CMapScriptStageClear`** để nạp kịch bản stage (`aClientdataStag` / `aClientdataStag_0`). `CGameStage::sub_70C5DC` (`L633340-633408`) hoán đổi danh sách `CComponent*` active (`this[5413]`) với danh sách lưu (`this[5404]`). | `Client/sim/modes/` |
| **Tự qua màn & nạp màn mới (gói `571` / `572`)** | `case 571` (`L645597`) → **`sub_71ADEC`** (`L644919-645090`) → **`sub_71AD24`** (`L644888-644916`) → **`sub_71A9EC(this, 1)`** + `vtable+620(this, 1)` + gói `140`; `case 572` (`L645600`) → **`sub_709D5E`** (`L630895`) | `sub_71ADEC` đọc thông số màn mới (`v33`, `v34`, `v35`, `v39`, `this[4887]`), đóng/hủy `this[5395]` (`CGameResultRewardDlg`), gọi `vtable+140` trên `this[5396]`, đóng `this[5561]` (`CLuckyCardSelectDlg`). Khi **`v33 == 2`**: reset 16 slot (`sub_8E9BF6(i)`) và gọi `sub_71AD24` ngay trong cùng `CGameStage` (dọn qua `sub_70319B` + `sub_70D514(this, 1)`, bật `this+22280 = 1`, `this+22281 = 1`, reset `this+19700 = 0`, gọi `sub_71A9EC(this, 1)` + `vtable+620(this, 1)` = **`sub_70EEF3`** (`PlayMapBGM` @ `0x00C557D8`: chọn BGM từ `CDynamicMapMan` / `EventBgm` / `Xmas -> Carol%02d`, phát `"Mp3/%s"` qua `sub_67371F`), gửi gói `140`). Khi nhận `case 572`, `sub_709D5E` bật lại `this+19700 = 1` và đồng bộ lượt chơi mới. | `Client/sim/stage.gd` (`next_stage_id`); logic server gói `571/572` chưa rõ |

### 4.4. Quản Lý Vị Trí Xuất Hiện (Spawn), Chế Độ Thường, AI Battle & Hồi Sinh

| Nhóm / Chức Năng | Class & Hàm C++ Gốc | Chi Tiết Đã Kiểm Chứng | Đối Ứng Godot `Client/` |
| :--- | :--- | :--- | :--- |
| **Vị trí xuất hiện (Spawn Positions)** | **`CPlayMap`** (`dword_8F4848`, reader `sub_7223A1` @ `L651733-651758`, writer XML **`sub_73022F`** @ `L664409-664562`, fallback **`sub_731B80`** @ `L665837-665849`, clear `sub_72FDCE` @ `L664209`), `CGOTileEntrance` (`L370567`), `CGameStage::sub_715C3A` (`L640872-640908`) → `CGameContext::sub_6EC1DA` (`L605901-605925`) → `sub_6EB788` (`L605267-605337`) | `CPlayMap::dword_8F4848` lưu vector `(x, y)` (`8 B`/slot). **`sub_73022F`** parse XML `aMapscriptoptio` → `aStartingpoint` (`"%u,%u"`, slot `0..15`, resize qua `sub_72F8B2`); **`sub_731B80`** nạp mảng mặc định (vd `(11,4),(11,7),(11,9)` tại `L82482`). Khi vào trận, `sub_715C3A` → `sub_6EC1DA` đọc `sub_7223A1(v12, slot_idx)` rồi truyền qua `sub_6EB788` vào **`CGOBomber::vtable+140(..., y, x, ...)`** (`L605323-605332`). | `Client/sim/runtime/match_controller.gd` |
| **Chế độ thường (Bomber Factory)** | `CGameContext::sub_6EBC30` (`L605516`) → `sub_6EB9A9` (`L605381-605410`) → **`sub_576FCD`** (`L309686-309838`), **`CGOGameBomber`**, **`CNormalGameStrategy`**, **`CDefaultComponent`** | `sub_576FCD(bomber_type, CGameContext*)` tạo bomber theo chế độ: `case 0` `CGOShopBomber`, **`case 1` `CGOGameBomber` (`12.600 B`, `sub_5B231F`)**, `case 2` `CGOCaptainBomber`, `case 3` `CGOHedgehogBomber`, `case 4` `CGOSurvivalBomber`, `case 5` `CGOSquareBomber`, `case 10` `CGOTutorialBomber`, **`case 11` `CGOAIBattleBomber` (`12.680 B`, `sub_78727A`)**, `case 15` `CGOSuperFighterBomber`, `case 25` `CGOLobbySquareBomber`. | `Client/sim/bomber/` + `Client/sim/hud/game_strategy.gd` |
| **Chế độ AI Battle** | **`CAIBattleComponent`** (`L737440`), **`CAIBattlePlayer`** (`L737895`), **`CGOAIBattleBomber`** (`L738755`, `case 11`), `CAIBattleBalancer` (`L733510`), `CAIBattleAbility` (`L739691`), `CAIBattleNpcSelector` (`L565514`), `CAIBattleClientUtil` (`L513769`), `CAIBattleUtil` (`ca_part2.c:247821`), `CGOAIBattleDisplay` (`L318941`), `CDlgAIBattleResult` (`L478928`), `CPrepareStrategyAIBattle` (`L582055`), `CMapSelectAIBattleStrategy` (`L478699`) | `CAIBattleComponent` gắn add-on hồi sinh ID `6` (`CComponentAddOnRevival`) và gọi `sub_7C0D17(0, 0, 0, 1)` tại `L737763-737773`. | `Client/sim/ai/` (`ai_battle_component.gd`, `ai_battle_player.gd`, `ai_battle_balancer.gd`, `ai_battle_ability.gd`, `ai_battle_npc_selector.gd`, `dlg_ai_battle_result.gd`, ...) + `Client/sim/bomb/goai_battle_bomber.gd` |
| **Hồi sinh (Revival / Resurrection)** | **`CComponentAddOnRevival`** (`IComponentAddOn`, AddOn ID `6`, `sub_7C0C5D` @ `L791876-791940`, `sub_7C0D17`, `sub_7C1168`, `sub_7C1923`), **`CGOResurrectionCardEffect`** (`L318696`); phân biệt với `CAutoReviveContext` (`L585980`, cụm `CPrepareStrategy*`) | Delay mặc định **`3.500 ms`** (`this[10] = 3500`), nạp **`aGameKillRevive`** (`L791923`). **4 cờ `sub_7C0D17(a2, a3, a4, a5)`:** `a2→this[6]` (`L792820`: `!=0` gọi trực tiếp `bomber->vtable+444`, `==0` qua `sub_8B37A2+sub_5B86F8`), `a3→this[7]` (`L792230`: item `49` kiểm tra `!sub_6791BB \|\| sub_6791C6`), `a4→this[8]` (`L792250`: bật item cứu đồng đội loại `47`), `a5→this[9]` (`L792223`: khớp `item_attr+184` cho item loại `49`). Gắn ở 6 mode: `CSnowBear` `(0,1,1,0)`, `CStageClear` `(0,1,1,0)`, `CAIBattle` `(0,0,0,1)`, `CRPG` `(1,0,1,0)`, `CMonster` (`L782613`), `CMonSeason2` `(0,1,1,0)`. | `ResurrectionCardEffect` có trong `Client/sim/runtime/match_controller.gd`; chưa có file riêng cho `ComponentAddOnRevival` / `AutoReviveContext` |

### 4.5. Máy Bay / Xe Trượt Tuyết Thả Đồ (Airplane & Santa Sleigh)

| Hạng Mục | Class & Hàm C++ Gốc | Chi Tiết Đã Kiểm Chứng | Đối Ứng Godot `Client/` |
| :--- | :--- | :--- | :--- |
| **Điều phối & Gói tin (`CGameStage`)** | `sub_71B521` (`L645264-645315`, gọi mỗi tick @ `L645834`), `sub_70E9FC` (`L635138`), `sub_70EADB` (`L635182`), `sub_71B275` (`L645093`), `sub_7173A5` (`L641956`, **`case 192`**), `sub_715210` (`L640366`, **`case 193`**), `sub_71798F` (`L642273`, **`case 539`**) | Client gửi **`141`** (máy bay thường, từ `sub_70E9FC` hoặc `CMapActionAirplane::sub_752A70 → sub_70EADB`) hoặc **`142`** (xe trượt tuyết Santa, từ `sub_71B275`). Server trả **`192`** (`a2=0`, máy bay thường), **`193`** (`a2=1`, Santa, mỗi đợt cách nhau `+500 ms` qua `v16 += 500`), **`539`** (bật cờ `this+5489`, mốc `this+5492`, tooltip `fx/Etc/BigSantaEventTooltip/` tại `(123, 42, 195, 50)`). Factory spawn: `sub_6EBAE0` (`L605448-605481`; còn gọi ở `sub_4E14B1:184462`, `sub_86E9C0` `ca_part2.c:28808`). | Chưa port luồng gói `141/142/192/193/539` và tooltip `BigSantaEventTooltip` |
| **Thực thể bay (`CGOItemBird`, `off_C3601C` / `off_C36014`)** | **`380 B`** (`sub_A67890(380)`), kế thừa `CGameObject` (`sub_58D298`), RTTI = **`CGOItemBird`** (`TD 0x00E2FFC4`). Ctor `sub_5B6C51` (`L363349`), Init `sub_5B6DD9` (`L363408`), Tick `sub_5B69AA` (`L363216`), Draw `sub_5B6714` (`L363053`), Dtor `sub_5B6D27` (`L363384`), StopSFX `sub_5B66BE` (`L363037`) | Lưu trong list `CPlayMap + 1962032` (`dword +490508`). Phân biệt qua `this[94] = a2` (`0` = máy bay thường, `1` = xe trượt tuyết Santa). | **Chưa port** — `map_action_airplane.gd` chỉ là stub `3000 ms` |
| **Action XML & Sự kiện** | **`CMapActionAirplane`** (`32 B`, `L693240-693282`, parse thẻ `aAirplane` / `aCount` @ `L691771-691803`), **`CAirPlaneEvent`** (`200 B`, `ca_part2.c:308900-309003`, `this[3] = 5`) | `CMapActionAirplane::sub_752A70` gọi `CGameStage::sub_70EADB(this[7])` khi `sub_8EA9B0(dword_E60884)` đúng. `CAirPlaneEvent`: `this[46]` = xác suất, `this[47]` = item ID (`dword_E60934`), `this[48]` = `a5 > 0`, `this[49]` = `a6`, `this+4` = tên map; format `"Airplane, Item:%s, Map:%s, Probability:%d"` (`L308997`). | `Client/sim/system/map_action_airplane.gd` (stub), `Client/view/social/event_navi_wnd_view.gd` (mục `ev_airplane`) |
| **Tỷ lệ & Cooldown** | `sub_71B521` (`L645276-645315`), `sub_70E9FC` (`L635153-635157`), `sub_70EADB` (`L635204-635208`), `sub_71B275` (`L645214-645215`), `sub_707101` (**`case 196`**, `L628422-628454`) | **Máy bay thường:** chờ `v3 > *(this+4919)` và `v3 - *(this+4916) > *(this+4922)`, xác suất mỗi tick **`sub_654153(3) % 12 == 0`**, chọn tối đa **`3` điểm thả** (`sub_6EE7A1` / `sub_6ED146`). Hai giá trị `this+4919`/`this+4922` nhận từ gói **`196`** (`sub_707101`): **nếu `< 1000` (`0x3E8`) thì nhân `1000` (giây → ms)** *(pseudocode hiện `-24 * v7` do Hex-Rays gõ nhầm tham số 2 của `sub_44AD23` là `char a2` @ `L60570` dù vòng mã hóa chạy 4 byte `v14 = 4` @ `L60603`, cắt `0x3E8` → `(int8)0xE8 = -24`; lặp lại ở `sub_9B4C20` `ca_part2.c:304954`)*. **Santa:** chờ `v3 > *(this+5492)`, cooldown **`0x7D0` = `2000 ms`**, xác suất **`sub_654153(3) % 12 == 0`**, gửi tối đa **`10` đợt** (`v12 = 10`). **Tỷ lệ/phân phối item phía server (`CAirPlaneEvent::this[46]`): `unknown`.** | Không khớp (xem bảng phát hiện sai bên dưới) |
| **Quỹ đạo, tốc độ & thả đồ** | `sub_5B69AA` (`L363216-363345`), `sub_5B6714` (`L363053-363105`), `sub_728F9E` / `sub_728FC7` (`L658123-658139`) | Chờ `30 * sub_6E2146(map) >= this[38]` (`a3 - map_offset`, `L605461`). Bắt đầu tại **`X = 40 * map_cols_or_rows` (`sub_726BA7`), `Y = 40 * this[74] - 40`** (mép phải). Bay ngang sang trái **`X -= this[36]`** với **`this[36] = 8` px/tick** (`L363373`). Bóng/sprite vẽ tại `(x, y + 80)` (mặc định sprite ID `18` nếu `this[92] == 0`). Thả item khi `X + this[36] + 2 < 40 * tile_x` & `this[88][i] == 1` (bỏ qua nếu `sub_6E9D4F` đúng): `sub_728F9E(40*tile_x + 20, 40*tile_y - 119, tile_y, tile_x, ..., 100000, ...)` (**rơi từ cao độ `-119 px`**) + `sub_728FC7`. Hủy & dừng SFX khi `X < -this[93]`. | Chưa port |
| **Âm thanh & Tài nguyên** | `sub_5B6DD9` (`L363480-363525`), `sub_5B69AA` (`L363293, 363334-363341`), `ca_part2.c:542406-542410, 542526-542527`, `assets_compact.txt` | **Máy bay thường (`a2=0`):** sprite `fx/Bonus/Airplane1/` (hoặc custom từ `sub_907FCD`/`dword_E63214`, fallback `aGameAirplane1`); SFX bay (loop `a4=1`) ID **`70`** → **`fx/Wave/Obj_ItemShip00/sound.ogg`** (hoặc `Wave/<custom>`). **Santa (`a2=1`):** sprite `fx/Game/AirplaneSanta/` (kèm `fx/Etc/BigSantaEventTooltip/`, `fx/Item/SantaBox/`, `fx/Game/SantaImg/`); SFX bay (loop `a4=1`) ID **`110`** → **`fx/Wave/PPL_002/sound.ogg`** (nạp vào `this[65]` qua `sub_675048`, fallback ID `70` nếu lỗi `-1`). **SFX thả đồ (cả hai):** ID **`71`** → **`fx/Wave/Obj_ItemShip01/sound.ogg`**. | ID `70/71` đăng ký ở `app_context.gd:1390-1391`; enum sai số ID (`12/13`) |

#### Phát Hiện Sai / Lệch Đã Kiểm Chứng (Godot `Client/` & Nhận Định Cũ)

| # | Vị trí | Nội dung sai / lệch | Bằng chứng thực tế đối chiếu |
| :---: | :--- | :--- | :--- |
| **1** | `Client/tests/runtime/test_ship_mechanics.gd:154, 263` | **Test sai ngữ nghĩa ID `70`/`71`:** assert `"Mounting Ship/Turtle0 emits authentic Wave/Obj_ItemShip00 (70)"` và `"Dismount emits authentic Wave/Obj_ItemShip01 (71)"` | Trong C++, `70` (`Obj_ItemShip00`) là SFX bay lặp của máy bay thả đồ (`sub_5B69AA:363340-363341`) và `71` (`Obj_ItemShip01`) là SFX thả item (`sub_5B69AA:363293`), **không phải** SFX lên/xuống thú cưỡi `Ship/Turtle0`. |
| **2** | `Client/tests/runtime/test_three_phases_e2e.gd:575, 588` | **Test sai ngữ nghĩa ID `70`/`71`:** assert `mount_ship(0, SHIP_TURTLE0)` phát `70` và `dismount_ship(0)` phát `71` | Tương tự mục #1. **Lưu ý đính chính quan trọng:** `Client/sim/runtime/match_controller.gd:3011-3099` hiện **đã KHÔNG phát `70`/`71`** trong `mount_ship`/`dismount_ship` (chỉ phát `154` `Wave/Itm_TankRide` khi cưỡi Tank tại `L3068-3069`) — nhận định ban đầu rằng `app_context.gd` emit nhầm cho thú cưỡi là **không chính xác**; lỗi nằm ở 2 file test cũ chưa cập nhật. |
| **3** | `Client/data/enums/asset_enums.gd:326-327` | **Sai số enum SFX:** `SOUND_ITEM_SHIP00 = 12`, `SOUND_ITEM_SHIP01 = 13` | Trong bảng âm thanh C++ gốc (`ca_part2.c:542406-542410`), `Wave/Obj_ItemShip00` có ID **`70`** và `Wave/Obj_ItemShip01` có ID **`71`** (`app_context.gd:1352-1353` đang đăng ký thêm key enum `12/13` song song key số `70/71` tại `L1390-1391`). |
| **4** | `Client/sim/system/map_action_airplane.gd:1-36` | **Port sai hành vi `CMapActionAirplane`:** stub `flight_duration_ms = 3000`, `start_tile`/`end_tile`/`dropped_bombs` | Thực tế `CMapActionAirplane::sub_752A70` (`ca_part1.c:693277-693282`) không tự bay 3000 ms mà chỉ gọi `CGameStage::sub_70EADB(this[7])` gửi packet `141`; quỹ đạo `8 px/tick`, rơi từ `-119 px`, và SFX `70/71/110` thuộc thực thể `380 B` **`CGOItemBird`** (`off_C3601C`). |
| **5** | `Client/view/social/event_navi_wnd_view.gd:27` | **Hardcode sai mô tả sự kiện:** `"[Máy Bay Quà] Rơi hộp quà mỗi 15 phút"` (`reward: 350`) | C++ gốc `CAirPlaneEvent` (`ca_part2.c:308997`) cấu hình theo từng `(Item, Map, Probability)` từ server (`"Airplane, Item:%s, Map:%s, Probability:%d"`), không có mốc cố định `15 phút` hay thưởng `350` trong client C++. |

#### Tham Chiếu Thực Nghiệm PvP 3:00 (Nguồn: Video Boom Online VNG 2013 & Solo 1x — Chưa Kiểm Chứng Server Gốc)

> **Lưu ý nguồn:** Dữ liệu dưới đây do người dùng quan sát từ **3 ván đấu hết giờ giải Boom Online VNG 2013 + bản ghi solo tốc độ 1x** để dùng làm thông số cấu hình tham chiếu khi implement sau này (không phải hằng đọc trực tiếp từ server binary).

| Lượt xuất hiện | Đồng hồ GIỚI HẠN (3:00 → 0:00) | Thời gian đã trôi qua | Khoảng cách so với lượt trước |
| :---: | :---: | :---: | :---: |
| **Lần 1** | `1:59` | `1:01` (`61 s`) | Sau `60 s` đầu tiên |
| **Lần 2** | `1:36` | `1:24` (`84 s`) | `23 s` |
| **Lần 3** | `1:14` | `1:46` (`106 s`) | `22 s` |
| **Lần 4** | `0:51` | `2:09` (`129 s`) | `23 s` |
| **Lần 5** | `0:29` | `2:31` (`151 s`) | `22 s` |
| **Lần 6** | `0:07` | `2:53` (`173 s`) | `22 s` |

- **Đối chiếu nhanh với code client C++ (`sub_71B521` / `sub_707101` / `sub_5B69AA`):**
  - **Mốc đầu `60 s` & chu kỳ `22–23 s` (`~22,5 s`/lượt, 6 lượt/trận 3 phút):** khớp cấu trúc gói `196` (`sub_707101`, đổi giây → ms nếu `< 1000`): cấu hình tham chiếu gợi ý **`this+4919 = 60.000 ms`**, **`this+4922 = 22.000 ms`** *(hoặc ~`20 s` chờ sau khi máy bay trước thoát màn hình; giá trị chính xác phía server gốc vẫn `unknown`)*.
  - **Hướng & thời lượng bay (`phải → trái`, `2,5–3 s`):** khớp công thức C++ **`X -= 8 px/tick`** (`this[36] = 8` @ `sub_5B6C51:363373`, tick `30 ms` → `~266,7 px/s`, bay hết `600–800 px` mất `~2,25–3,0 s`).
  - **Chênh lệch cần lưu ý về số lượng đồ thả:** Clip quan sát **tối đa `2` vật phẩm/lượt**, trong khi **client C++ kẹp trần `0..3` vật phẩm/lượt** (`if (v3 > 3) v3 = 3` @ `ca_part1.c:635156-635157, 635207-635208`).
  - **Điều kiện xuất hiện theo clip:** Gắn đồng hồ trận PvP (Đấu thường, Siêu cấp); vẫn có thể bay qua ngay sau bảng `THẮNG / SẶC NƯỚC` nếu đồng hồ vẫn chạy qua mốc (vd `1:36`). Không thấy xuất hiện ở màn Săn Boss (`2:00`/màn) — cơ chế chặn phía server vẫn **`unknown`**.

### 4.6. Kiểm Soát Tile: Xuyên Qua, Bị Phá, Chặn Nhảy/Đĩa Bay, Kích Nổ Bom & Nổ Dây Chuyền

> **Tham chiếu chéo Bảng 3.3:** Mọi offset mảng `101×101` (`0x8F4944..0xA5B364`) dưới đây dùng thống nhất theo Bảng 3.3 (`game_unknown_03`). Các hàm tra cứu va chạm trung tâm của `CPlayMap`: `sub_72C18E` (`L660870`), `sub_72C345` (`L660960`), `sub_72C0DF` (`L660859`), `sub_72A864` (`L659565`), `sub_7287E9` (`L657631`).

| Nhóm Cơ Chế | Class / Hàm C++ Xác Nhận (`ca_part1.c` / `ca_part2.c`) | Cơ Chế & Offset Liên Quan | Đối Ứng Godot `Client/` |
| :--- | :--- | :--- | :--- |
| **Quản lý tile chung** | `CPlayMap` (`L668083-668096`), `CGOTile*` (14 lớp con), `CMapObjToTileInfo` (`0x00977D94`), `CSpecialTileAttrList` (`0x004020A4`), `CMapActionTileControl` (`0x00776DA9`) | 3 mảng con trỏ chính (`this+1265`: ground, `this+11466`: static/passable, `this+21667`: blocking/box) + 13 mảng `101×101` (Bảng 3.3). *Lưu ý:* `CComponentAddOnSpecialTile` (`0x00485A26`, AddOn ID `5`, pkt `578`) là component riêng cho minigame **BnB Olympic**, không phải bộ điều khiển tile chung. | `Client/sim/tile/` (19 `.gd`), `Client/sim/tile_grid.gd` |
| **Tile xuyên qua được** | `CGOTilePassable` (`0x005C12BF`), `CPlayMap::sub_7293B4` (`L658383`) | 3 mask 4 hướng trong `CTileInfo` (`this[43]`): `+4..+7` người đi (`sub_5C0E98/0EE2/0F18/1027`), `+8..+11` bom đá/ném (`sub_5C1030/107A/10B0`; hạ cánh `sub_58F9A6` cần cả `107A && 0EE2`), `+12..+15` tia bom (`sub_5C10E1/1136/116C`, cổng `*(DWORD*)(this[43]+24)` ở `sub_72AFC1` `L660061-660075`). SFX `sub_5C1175` (`L372556-372581`): `158` (`Tent`), `63` (`Herb`, `BasicBlock_pass`, `Plant`, `Z_PassA`, `MonS2_Pass`). | `Client/sim/tile/go_tile_passable.gd` |
| **Tile bị phá & hộp đẩy** | **`CGOTileFixedBox`** (`sub_5BF25F`, `244 B`, `off_C36C04`/`off_C36BF8`, RTTI tại `L359523, L658357`), `CGOTileMoveAbleBox` (`0x005C0798`), `CGOTileGBB` (`0x005BF877`), `CMapActionDestroyBox` (`0x00770BF8`) | Tường cứng không phá: `0x8F4944` (`sub_729890`/`sub_7295D8`). Refcount hộp/vật cản phá được: `0x96C1F4` (`sub_729970`/`sub_72991D`, chặn tia bom `L660059`). Phá hộp gọi `sub_729573` (`L370931`, giảm `0x98A020` & xóa `0xA335C4`) + `sub_7322B5` rơi item. Đẩy hộp (`L665091-665097`) gọi `sub_729573` + `sub_72991D` + `sub_729701` và xóa item ô đích (`sub_71F9C2`). *Sai lệch registry:* `ca_class_registry_traced.json` thiếu `CGOTileFixedBox` và trỏ trùng `CGOTileBox*` về `0x00977FFB` (tên `CGOTileBox` trần có 0 hit trong `ca_part1.c`). | `go_tile_box_fixed.gd`, `go_tile_move_able_box.gd`, `go_tile_gbb.gd` |
| **Tile chặn nhảy vào** | `CGOBomber::sub_598B26` (`StartSpringJump`, `L340665-340718`), `sub_4A348A` (`L132836-132844`) | Mảng `0x94E3C4` (`sub_72985E`/`sub_7298E9`) chặn cả ô xuất phát lẫn đường/ô đáp ở cả `StartSpringJump` (`L340673, 340680`) và `sub_4A348A` (`L132836, 132839`). Nhảy tối đa `3` ô (`v20 <= 3`); bị chặn thêm bởi `!sub_726BBD`, `sub_72C18E(..., 1, 0/1)`, `sub_7292F3`, `sub_71FBFD`, hoặc `!sub_5C0EE2(dir)`. `sub_7298E9` được gọi tại **`0x00735EBD` & `0x00736677`** bên trong **`CPlayMap::LoadMap` (`0x007354FD`, `vtable+28`)**, có điều kiện cổng **`sub_5CA183`** (đọc cờ `CTileInfo`: `*this==1 -> this[3]`, `*this==3 -> this[7]`, `*this>4 -> 1`, còn lại `0`). | `Client/sim/bomber/go_bomber.gd` (`start_spring_jump`) |
| **Đĩa bay (`CGOShip`) bay qua** | `CGOShip` (`0x005BC4E0`, `sub_5BC88E` `L368431-368432`), `sub_72C18E` (`L660870`), `sub_72A864` (`L659565`) | `*(int*)(shipAttr + 96) == 2` gán vào `this+168` (`move_type == 2`). **Đính chính `vtable+392` (`slot 98`, `0x00C34B74`):** trên `CGOBomber` + 25 lớp con, `vtable+392` trỏ tới **`sub_594DE1` (`return 0;`)**, chỉ duy nhất **`CGOHedgehogBomber`** (`vt=0x00C58E6C`) override bằng **`sub_749AF5` (`return this[3150]`)** = cờ trạng thái biến Nhím (**không phải** `CGOShip::IsFlying`). Tham số `a5` của `sub_72C18E` mang nghĩa "bỏ qua bom `0x98A020` & `0x9C5C78`", dùng chung cho cả Nhím lẫn các caller nhảy/bay truyền cứng `a5=1` (`L56274-75, 132840, 313851, 315866, 717828, 804995-96`, cũng skip `0x98A020`/`0x9C5C78`, chỉ chặn `0x8F4944`, `0x93059C`, `sub_72C076`). | `Client/sim/entity/go_ship.gd`, `ship_attr.gd` (`fly_over_boxes`), `active_item_man.gd:288` |
| **Tile kích nổ bom** | `CPlayMap::sub_72964B` (`L658513`), `sub_7299A8` (`L658714`), `sub_58F806` (`L331541`), `sub_58F957` (`L331560`) | **(1) Ghim/gai tĩnh** (`0x9F796C`): bit `0x10` = tâm (`-1`), `0x04/0x08/0x01/0x02` = hướng `0/1/2/3`. `sub_58F806` OR với `sub_729A24` & `sub_729009` (`this[1219]` → `sub_71C8AD`). Bom trượt gặp ghim hướng (`L332957, 369859, 625164`) nổ ngay. Bitmask tĩnh, không có bộ đếm tự đâm người. **(2) Đinh bẫy mặt đất** (`Item/PushpinGround`): `sub_58F957` check `CGOTileGround` (`this+1265`) có `sub_5BFE13 == 4` → xóa đinh & nổ bom ngay (`L332994-333006`, `L369583-369588`). *(Ghi chú: `sub_726F76` cho `Tile33_*` được kiểm tra trong va chạm di chuyển tại `L62793-62825` với điều kiện `this[384] != 14`, chưa thấy kích nổ bom; `Tile17/18/19/22` vẫn **`unknown`**.)* | `tile_grid.gd` (`has_cell_pin_dir`), `match_controller.gd:5512-5553` (`_consume_pushpin_trap_at_cell`, `_trigger_bomb_if_on_center_pin`) |
| **Tile nổ đồng loạt / dây chuyền (hố bom)** | **`CGOTileGround::sub_5BFDF7`** (`this[50]`, `L371332-371335`), **`CPlayMap::sub_73057B`** (`L664674-664675`), **`CPlayMap::sub_72D669`** (`L661998-662144`), `L666560-666609`, `CGOBombDomino` (`0x00875FE9`, `ca_part2.c:34814`), `CBombOwnerDomino` (`0x008742DF`), `CDominoMan` (`0x00875E27`), `CDominoText` (`0x00875F6F`), `sub_72AFC1` (`L660026, 660142`), `CMapActionBomb` (`0x00752B44`, `L693308`) | **(1) Hố bom (map Nhà máy / Hole ground tile):** không phải class `CGOTile*` riêng mà là cờ **`CGOTileGround::this[50]`** (`is_hole_ground`). Khi bom **nổ** trên ô hố bom (`sub_73057B` `L664674-664675` bật `*v77=1`), `L666563-666593` kích nổ ngay mọi bom đang nằm trên ô hố bom khác (`dword_A8321C` → `dword_A83228`), rồi **`sub_72D669`** quét toàn map (không lọc tên sprite): mỗi ô thỏa `sub_5BFDF7 && !sub_7292F3 && !sub_71FBFD` (`L662072`) sẽ nổ **ô tâm + đúng 1 ô theo 4 hướng** (dấu `+`, `v30=1`, `for (i=0; i>-1; --i)` tại `L662097-662126`, qua `sub_72AA60/72AB7A/5ADCDB/72D21B`). `sub_72AFC1` (`L660026, 660142`) cũng tính vùng nguy hiểm nổ từ các ô `sub_5BFDF7`. **Mã `-17` (`0xEF` signed char, đã giải):** ở `sub_44AD23(v25, -17)` / `sub_980DE6(4, -1, 0, -17)` (`L661913, 661918, 662076, 662079`; `sub_980DE6` @ `ca_part2.c:262628` gói `a1,a2,a3` vào `DWORD` thấp) là **`owner_slot` sentinel môi trường** giúp **bỏ qua đăng ký `CSensorTrigger` / `sub_72AFC1` (bản đồ nguy hiểm)** — kiểm chứng tại `CGOBomb::sub_592609` (`ca_part1.c:333867`: `if (sub_578344(this+70) != -17) sub_72AFC1(this+36)`). **(2) Domino (Square mode):** `CGOBombDomino`/`CDominoMan` (`Square/DominoSenser%02d`, `aSquareSqDomino`). **(3) Script:** `CMapActionBomb` (`sub_71751A`). | `go_tile_ground.gd:150` (`is_hole_ground`), `tile_grid.gd:249` (`is_hole_ground_tile`), `match_controller.gd:2208-2275` (`_trigger_hole_chain_explosion`), `go_bomb.gd:398, 612` & `go_snow_bomb.gd:126` (`sensor_registered = owner_slot != -17`), `go_bomb_domino.gd`, `bomb_owner_domino.gd`, `map_action_bomb.gd` *(chênh lệch parity: Godot khai báo `hole_group_cells` không dùng, và `match_controller.gd:2208-2275` vẫn truyền `owner_slot/owner_team` gốc thay vì `-1/-17`)* |

- **Hiệu chỉnh / ghi chú phát hiện cũ:**
  - *Đã đính chính:* Khi rà `sub_5BF5BD` (`L370931`), `sub_729573` thực chất giảm refcount **bom chiếm ô `0x98A020`** và xóa mã **`0xA335C4`** (như Bảng 3.3), **không phải** cờ "tile phá được" (cờ phá được là **`0x96C1F4`**).
  - *Đã đính chính (đã giải):* `ca_class_registry_traced.json` gắn `CGOTileBox*` về `0x00977FFB`, trong khi `ca_part1.c` xác nhận qua RTTI cast (`L359523, L658357`) rằng hộp phá tại chỗ `sub_5BF25F` (`244 B`, `off_C36C04` / `off_C36BF8`) chính là **`CGOTileFixedBox`**.
  - *Đã đính chính (đã giải — "tile nổ đồng loạt"):* Trước đó tìm kiếm theo class `CGOTile*` riêng nên chưa thấy; thực tế cơ chế "tile hố bom nổ đồng loạt hình dấu `+`" nằm ở cờ **`CGOTileGround::this[50]`** (`sub_5BFDF7`) + **`CPlayMap::sub_73057B` / `sub_72D669`**.

### 4.7. Đưa AI Lên Map & Kiểm Soát / Điều Khiển AI (`CGameStage` ↔ `CAIPlayer` ↔ `CAIGoalThink`)

| Tầng / Vai Trò | Class & Hàm C++ Xác Nhận (`ca_part1.c`) | Cơ Chế Hoạt Động Đã Kiểm Chứng | Đối Ứng Godot `Client/` |
| :--- | :--- | :--- | :--- |
| **Sinh entity AI lên map (tầng chung)** | `CGameStage::sub_718AC8` (`L643010–643052`) → `CGameContext::sub_6EBC30` (`L605516`) → `sub_6EB9A9` (`L605381`) → factory **`sub_576FCD`** (`L309686`), đặt vị trí qua `sub_715C3A` → `CPlayMap::dword_8F4848` | `sub_576FCD`: **`case 11`** tạo **`CGOAIBattleBomber`** (`12.680 B`, `sub_78727A`), **`case 10`** tạo **`CGOTutorialBomber`** (`12.656 B`, `sub_79C1CF`). Biến thể khác: `CGOFighterOfLegendBomber` (gọi ctor `sub_78727A` @ `L110343`) và quái AI `CGOZzolmanAIMonster` (`L787486`). | `Client/sim/bomb/goai_battle_bomber.gd`, `Client/sim/runtime/match_controller.gd` (`L718–723`) |
| **Gắn AI theo chế độ (Component factory)** | `sub_73D4B0` (`L674538`, gọi tại `CGameStage` `L633143`): **`CAIBattleComponent`** (`L737421, 737622`), **`CFighterOfLegendComponent`** (`L111191`), **`CTutorialComponent`** (`L759946, 760119`), **`CZzolmanComponent`** (`L788064, 788199`), **`CSnowBallBonusComponent`** (`L806324, 806384`), **`CComponentAddOnMonster`** (`L789793–789842`) | `CAIBattleComponent::sub_785BB2` duyệt bomber trong `CGameContext`, lọc RTTI **`CGOAIBattleBomber`**, tạo **`CAIBattlePlayer`** (`sub_786401`), lưu vào vector `this+22`, gọi `sub_786294` để gắn `IAIAbleObject` + danh sách đối thủ. `CFighterOfLegendComponent` kế thừa `CAIBattleComponent` (`sub_785845`). `CTutorialComponent` tạo **`CTutorialPlayer`** (`sub_79D2A0`). `CZzolmanComponent` & `CSnowBallBonusComponent` qua `CComponentAddOnMonster::sub_7BE9A9` → `sub_7BE8B4` tạo **`CAIMonsterAdapter`** (`sub_757552`) gắn vào `CGOZzolmanAIMonster` (`v6 + 350`). *(Đã giải vtable `CAIBattleComponent` `0x00C5FF9C`: `sub_785BB2` tại **`vtable+196`**, slot 49 @ `0x00C60060`; `sub_7929E9` chạy từ **`vtable+20`**, slot 5 @ `0x00C5FFB0` = `sub_784954` → `sub_7860CC` → `sub_7929E9`.)* | `Client/sim/ai/ai_battle_component.gd`, `ai_battle_player.gd`, `ai_monster_adapter.gd` |
| **Bộ điều khiển lõi (`CAIPlayer` & 3 adapter)** | **`CAIPlayer`** (`L749554, 749661, 749872, 750012`) bọc bởi **`CAIBattlePlayer`** (`L737895`), **`CTutorialPlayer`** (`L760356`), **`CAIMonsterAdapter`** (`L697217`) | `sub_792C57` (`L750012`) gắn `IAIAbleObject`, tạo **`CAIBattleAbility`** (`sub_78831C`, `L739737`) và **`CAIGoalThink`** (`sub_791166`, `L748435`). Mỗi tick `sub_7929E9` (`L749872–749938`) gọi `sub_7927C6` (né bom / `EventManyBombs!`), lấy bitmask hành động `v13` (`0xF` = hướng 4 chiều, `0x10` = đặt bom `kActBomb!`, `0x20` = vtable `+116`, `0x1000` = vtable `+16`, `0x2000` = khóa điều khiển) rồi gọi trực tiếp vtable `IAIAbleObject`. *(Phân biệt: AI thú cưng là nhánh riêng `CPetAI` / `CPetAIFollowOwner` / `CPetAIRoaming`.)* | `Client/sim/ai/ai_player.gd`, `ai_battle_ability.gd`, `Client/sim/meta/pet/pet_ai*.gd` |
| **Bộ não chọn mục tiêu (`CAIGoalThink`)** | **`CAIGoalThink`** (`L748435–748600`), 5 `CAIGoalEvaluator` (`L744313–744776`) & 14 `CAIGoal*` (`L740053–748798`) | 5 evaluator: `CAIGoalMoveAsideEvaluator` (`sub_78CDF7`, id `7`), `CAIGoalFightEvaluator` (`sub_78CD2B`, id `2`), `CAIGoalBlockBreakEvaluator` (`sub_78CC67`, id `4`), `CAIGoalGetItemEvaluator` (`sub_78D45B`, id `3`, bỏ qua khi `a6 == 15`), `CAIGoalPushBlockEvaluator` (`sub_78CE86`, id `8`). Các goal thực thi: `Escape`, `Fight`, `BlockBreak`, `GetItem`, `Move`, `MoveAside`, `MoveOneDir`, `PushBlock`, `Bomb`, `Save`, `AvoidStalker`, `Provocation`, `Stupid`, `Wait`. | `Client/sim/ai/` (42 `.gd` file: `ai_goal_think.gd`, 5 evaluator, nhóm `ai_goal_*.gd`) |

---

### 4.8. Chế Độ Boss, Monster, Thanh Máu & Dead Ra Tiền (`CMonsterComponent` / `CMonSeasonBossHP` / `CGOCoinEffect`)

| Thành Phần / Tầng | Class & Hàm C++ Xác Nhận (`ca_part1.c` / `ca_part2.c`) | Cơ Chế Hoạt Động Đã Kiểm Chứng | Đối Ứng Godot `Client/` |
| :--- | :--- | :--- | :--- |
| **Chế độ Boss / Monster (`CComponent` factory `sub_73D4B0`)** | Base **`CMonsterComponent`** (`sub_7B6510`, `L782562`): `case 14` **`CStageClearComponent`** (`208 B`, `sub_755F54`, `L696025`), `case 17` **`CRPGComponent`** (`1.116 B`, `sub_7B3248`, `L779744`), `case 22` **`CMonSeason2Component`** (`196 B`, `sub_7DB11E`, `L816225`). Nhánh riêng: `case 19` **`CZzolmanComponent`** (`136 B`, `sub_7BCF8A`, `L788219`), `case 27` **`CIamBossComponent`** (`456 B`, `sub_4A962B`, `L137948`). Script: **`CMapScriptStageClear`** (`L695389`) | `CMonsterComponent` gắn AddOn ID `6` (`CComponentAddOnRevival`); lưu ý `sub_7B6090` (`L782302–782348`) cấp phát `164 B` để spawn **`CGOComboGlyphEffect`** (`sub_7A6B75`, `L769069`), **không phải** coin. `CRPGComponent` & `CIamBossComponent` implement `ISkillComponentInfoProvider`. `CMonSeason2Component` tạo `CMonSeasonBossHP` (`L816424`) và xử lý trúng đòn/rớt item-tiền trong `sub_7DB35F` (`L816318–816376`). Cả `CStageClearComponent` lẫn `CMonSeason2Component` đều RTTI-cast `CMapScriptStageClear` (`L816415`). | `Client/sim/monster/monster_component.gd`, `mon_season2_component.gd`, `Client/sim/modes/iam_boss_component.gd` |
| **Entities Monster & Boss** | Gốc: **`CGONpcObject`** (`L365633`), **`CGONpcBasicMon`** (`L704923`), **`CGOAINpcBasicMon`** (`L700627`), **`CGOZzolmanAIMonster`** (`L787491`), **`CGOGoldenBonusMon`** (`L112205`). Bomber chế độ: **`CGOStageClearBomber`** (`L714398`), **`CGOMonSeason2Bomber`** (`L811216`), **`CGOIamBossBomber`** (`L132435` + `CGOIamBossDisplay` & các state `*IamBoss*`). | **Cổ điển (19 class `CGONpc*`):** `AttackMon`, `BlueMon`, `BounceMon`, `GolemMon`, `IceMon`, `LargeGourd`, `LargePooPoo`, `MiniGolemMon`, `MonEgg`, `PudadakMon`, `RobotMon`, `SealMon`, `SharkMon`, `SmallRobot`, `SnowBearMon`, `SnowMon`, `StarFishMon`, `TurtleMon`, `ZzolmanMon`. **Monster Season 2:** `BasicMon`, `FireMon`, `Kuo`, `MKuo`, `RKuo`, `Monkey`, `Riguner`, `SFlower`, Boss **`SandKing`** (`L815382`). **Đạn/hiệu ứng phụ trợ:** `CGONpcBombMissile`, `CMonSeason2NpcMissile`, `CMonSeason2PlayerMissile`, `CGOMonS2BossIn`, `CStageClearGolemGuide`, `CBombOwnerMonster`, `CGORPGDamageEffectBoss` / `BossCritical` (`ca_part2.c:314139, 314169`), `CRPGSkillRectNuclearBombBoss`. | `Client/sim/monster/` (`go_npc_object.gd`, `go_npc_basic_mon.gd`, `go_npc_mon_season2_sand_king.gd`, `go_mon_s2_boss_in.gd`, `mon_season2_npc_missile.gd`, ...) & `Client/sim/bomb/` (`go_stage_clear_bomber.gd`, `go_mon_season2_bomber.gd`, `go_iam_boss_bomber.gd`) |
| **Thanh máu (HP Bar)** | Season 2: **`CMonSeasonBossHP`** (`64 B`, `sub_7DD537`, `L818356–818376`; update/rung `sub_7DD5FD`, `L818388`) & **`CMonSeason2HpUI`** (`sub_7DD438`, `L818279`). Cổ điển: field inline **`this[276]` (`+1104`)** & rộng **`this+280` (`+1120`)**. | `CMonSeasonBossHP` nạp 4 sprite `aMonsterseason2_12..15`; `CMonSeason2HpUI` bám `CGOMonSeason2Bomber` (`aGameBonuslife_0`, `aGameBonuslifeB`). **Quái/Boss cổ điển không tách class riêng:** Boss gauge **`aMonsterBm00Gag`** (`82 px`) tạo trong **`CGONpcAttackMon::sub_75BD63`** (`L702147–702162`, dùng chung cho `SnowBearMon`, `GolemMon`, `MiniGolemMon`, `SealMon`, `SandKing`) và `CGONpcBlueMon::sub_75FBEA` (`L705564–705567`); quái thường **`aMonsterMonGage`** (`38 px`) tạo trong **`CGONpcBasicMon::sub_75EF83`** (`L704979–705010`). Mode RPG gắn thêm `aRpgRpgGamestag` vào `this+1108` (`L705015–705018`). Khác: `CGOSnowBomberHpEffect`, `COlympicLifeUI`, `CAntarcticLifeUI`, `CGOFuelGauge`, `CZombieBoosterGaugeUI`. | `Client/sim/monster/mon_season_boss_hp.gd`, `mon_season2_hp_ui.gd`, `Client/sim/bomb/go_snow_bomber_hp_effect.gd`, `Client/sim/modes/zombie_booster_gauge_ui.gd` |
| **Dead ra tiền (Coin / Lucci Drop)** | **`CGOCoinEffect`** (`164 B`, `sub_57F047`, `L317441`), **`CGOCoinEffect3`** (`off_C3087C`/`off_C30874`, `588 B`, `sub_57F46F`, `L317633`, `TD 0x00E2DA98`), **`CGOCoinEffect5`** (`1.164 B`, `sub_57F658`, `L317718`). Spawner: `CPlayMap` (`L655144–655275`), **`sub_574C67`** (`L307619–307730`), **`CMonSeason2Component::sub_7DB35F`** → **`CPlayMap::sub_728F9E`** (`L816318–816376`). | `CGOCoinEffect`: 1 đồng bay parabol `2*(4-t/2)^2 - 67` trong 24 tick (`aGameCoineffimg`, `aItemLucci`, arg4: `0=đồng`, `1=bạc`, `2=vàng`, `-1=túi`). **`CGOCoinEffect3`** (`588 B`): spawn **3** đồng con `144 B` trễ 5 tick. `CGOCoinEffect5` (`1.164 B`): spawn **7** đồng con `144 B`. Phụ trợ khác: `CGOFollowCoinEffect`, `CGOMovingLucciEffect`, `CLucciPocketEffect`, `CGOExCoinEffect`, `CGOExCoinEffect2`, `CGOPCRoomLucciBonusEffect`, `CGORescueCoinEffect`, `CGOHCCoinEffect`, `CGOTileStaticLucci`, `CMon2LucciBoxComponentUI`. `sub_574C67` được gọi tại `L137619` (gần `CSeedIamBossState`), `L317588` (`CGOFollowCoinEffect`), `L340365`, `L623823`, `L772253` (`CZombieComponent`). | `Client/sim/meta/inventory/go_moving_lucci_effect.gd`, `lucci_pocket_effect.gd`, `lucci_display.gd`, `lucci_event.gd`, `Client/sim/tile/go_tile_static_lucci.gd` *(chưa có file riêng cho `CGOCoinEffect`/`CGOCoinEffect3`/`CGOCoinEffect5`/`CGOFollowCoinEffect`)* |

---

### 4.9. Trạng Thái Monster/Boss (Dừng/Đóng Băng, Rã Băng, Chết), Va Chạm Tile & Ngưỡng % Máu Boss

| Thành Phần / Cơ Chế | Class & Hàm C++ Xác Nhận (`ca_part1.c` / `ca_part2.c`) | Cơ Chế Hoạt Động Đã Kiểm Chứng | Đối Ứng Godot `Client/` |
| :--- | :--- | :--- | :--- |
| **Máy trạng thái & gói tin Monster/Boss** | **`CGONpcObject`** (`L365633`) → **`CGONpcBasicMon`** (`L704923, 705034`), nhận gói **`sub_75E814`** (`L704560–704825`), điều phối lệnh **`sub_75CE26`** (`L703218`), override **`CGONpcAttackMon::sub_75C218`** (`L702406`) & **`CGONpcMonSeason2SandKing::sub_7DA13E`** (`L815410`) | `sub_75E814` switch theo byte sub-code `v3` (đã giải đủ 21 sub-code `2..37`). Dính bom/tương tác: `sub_75F447` / `sub_75F605` (`L705116–705297`, check `sub_71F9C2`, gửi gói **`189`**). Biến mất/hủy: `sub_75D8AB` (`L703773–703792`, log `"local ObjId[%d] %s vanished"`, `sub_88695D(id, 1)`, `vtable+12(0)`). Spawn hiệu ứng phụ: **`CGOKickedObjectEffect`** (`sub_5811C3`, `L319076`, gọi tại `L704719`). *(Đã giải vtable: `CGONpcBasicMon` `0x00C5B95C` `+368=nullsub_2016`, `+372=sub_75C92A` (`sub_888928`), `+480..+500` thuộc `CGONpcAttackMon`/`SandKing` `sub_75B1F3..332` — chi tiết tại Mục 6 `game_unknown_13`.)* | `Client/sim/monster/go_npc_object.gd`, `go_npc_basic_mon.gd`, `go_npc_attack_mon.gd`, `go_npc_mon_season2_sand_king.gd` |
| **Đóng băng / dừng & rã băng / hết dừng** | **`CGONpcBasicMon::sub_75D1DE`** (`L703446–703478`, ON) & **`sub_75D2B8`** (`L703481–703507`, OFF); hiệu ứng **`CGOMonsterStopEffect`** (`sub_580C4C`, `L318772`, `aItemMonstersto`, spawn `L777227–777244`) | **`sub_75D1DE(this, type, duration_ms, silent)`:** ghi `this[184] = type`, đặt timer `duration_ms / 30` tick (`sub_95217E`), gửi gói **`125`** (sub-code **`24`**, flag **`1`**), gọi `vtable+368`. `type=0`: `L703743–703751` (`a3 == 4`) & `sub_7C622F` (`L797059–797099`, quét mọi `CGONpcBasicMon`, `silent=1`). `type=1`: **`CBasicMonCollider::sub_73FA78`** (`L676649–676661`, **`5000 ms`**, âm thanh ID `290`). **`sub_75D2B8`:** reset timer (`sub_9521F2`), gửi gói **`125`** (sub-code **`24`**, flag **`0`**), gọi `vtable+372`; tự gọi khi hết timer (`L704533–704534`) hoặc gói `v37 == 1` (`L704693–704703`). *(Trạng thái "cá sấu" `croc|alligat|gator`: **0 kết quả** trong C++/Godot → `game_unknown_13`.)* | `Client/sim/entity/go_monster_stop_effect.gd` *(chưa có đồng bộ gói `125/24` & timer `sub_75D1DE/sub_75D2B8` trong `go_npc_object.gd`)* |
| **Quái va chạm Tile & hướng di chuyển** | **`CNpcCollideStrategy`** & **`CNpcCollideStrategyFactory`** (`ca_part1.c:676025–676664`, ~20 collider con); check di chuyển **`sub_95E8C8`** (`ca_part2.c:234659–234672`); chọn hướng **`CPatternHandler`** (`L724933–726118`: `Avoid`, `Chase`, `Defense`, `Free`, `Line`, `MonChase`) | `sub_95E8C8` đòi hỏi đồng thời **3 điều kiện**: (1) ô hiện tại `sub_7293B4` cho thoát hướng `dir` (`sub_5C0E98(tile, dir)`), (2) ô đích cho vào hướng ngược lại (`sub_5C0E98(tile, (dir+2)%4)`), (3) không bị chặn bởi `sub_72C0DF` (vật cản/bom). | `Client/sim/monster/npc_collide_strategy.gd`, `basic_mon_collider.gd`, ..., `pattern_handler_mon_chase.gd` *(khớp `sub_95E8C8`)* |
| **Kiểm tra cây máu Boss & ngưỡng % hiệu ứng** | **`CMonSeasonBossHP::sub_7DD83C`** (`ca_part1.c:818500–818630`), vẽ/rung **`sub_7DD5FD`** (`L818388–818497`, `dbl_C10618 = 100.0` @ `L866074`) + XML Drive **`fx/MapScriptTemplate/MonInfo_*/data.xml`** & **`MonAction_*/data.xml`** | **`boss->vtable[192]()`** chính là **`Anger` HP** trong `<InitInfo life="Max=...,Anger=...,gageBar=1"/>` (`MonGolem`: base `20%` = `2000/10000`, theo `<MonLevel>`×`<Difficulty>`: Lv1 easy `35%`, normal `39.5%`, Lv2–4 `25%`; `MonOcto`/`MonPenguin`/`MonSeal`/`MonHidden`: base `3%` = `60/2000`; `MonGhost`: base `8%` = `20/250`). Khi `HP < Anger`, `CMonSeasonBossHP` chuyển state **`3`** (rung cảnh báo `this[10]/8`), và `MonAction_*` chạy `<Trigger Type="bossAnger" ActionList="601"/>` → `setState speed="3"` + **`<Action name="playAnim" anitype="Angry" func="PlayAndWait" count="1"/>`** (chờ xong mới đi tiếp); `bossDamaged` (`ActionList="600"`) → `speed="5"` → `chase 3000ms` → `speed="3"`. *(Chưa thấy `MonInfo_SandKing` trên Drive.)* | `Client/sim/monster/mon_season_boss_hp.gd` *(lệch: chưa có state `0..6`, 4 mốc % & rung thanh máu)*; `go_npc_mon_season2_sand_king.gd` *(tự hardcode `<= 0.5` → `boss_phase=2`)*; `component_addon_monster.gd` *(tự hardcode `enrage_hp_ratio=0.35`)* |

---

## 5. Kịch Bản Chạy Map (`CMapScript` & 42 `CMapAction`)

### 5.1. Bộ Phân Tích Tag Kịch Bản (`CPlayMap::sub_72BD92` @ `ca_part1.c:660699-660832`)

`sub_72BD92` đọc các tag kịch bản map, đẩy ID vào vector tạm rồi khởi tạo `CMapScript*` tương ứng lưu vào **`CPlayMap::this[1219..1220]` (`+4876`)** qua `sub_72B8B2`:

| ID | Tag XML / Script | Hàm Khởi Tạo & Kích Thước | Lớp `CMapScript` | Trạng Thái |
| :---: | :--- | :--- | :--- | :--- |
| **`0`** | `aTime` | `sub_7DFB3C` (`204 B`) | `CMapScriptSprinkler` (`sub_750929`) | Resolved |
| **`1`** | `aStageclearscri_1` | `sub_7DFB75` (`316 B`) | `CMapScriptStageClear` (`ca_part1.c:695388`) | Resolved |
| **`2`** | `aRabbitcatchscr` | `sub_7DFBAE` (`200 B`) | `CMapScriptRabbitCatch` (`sub_77C02C`) | Resolved |
| **`3`** | `aTutorialscript` | *(không có factory trong cụm `sub_7DFB3C..sub_7DFCCB` @ `L820321-820422`, rơi vào `default: break;`)* | *(tag cũ đã bỏ; `CTutorialComponent` mode `15` dùng thẳng `CGridMan` `76 B` qua `sub_799BB2`/`sub_799929` @ `L757009, 757154, 760079`)* | **Resolved** |
| **`4`** | `aSquarescript` | `sub_7DFBE7` (`176 B`) | `CMapScriptSquare` (`sub_877E20`) | Resolved *(Godot có `map_script_square.gd`)* |
| **`5`** | `aLobbysquarescr` | `sub_7DFC20` (`176 B`) | `CMapScriptLobbySquare` (`sub_4C6198`) | Resolved |
| **`6`** | `aWrigglescript` | `sub_7DFC59` (`720 B`) | `CMapScriptWriggle` (`sub_7A0F19`) | Resolved |
| **`7`** | `aGeneralscript` | `sub_7DFC92` (`208 B`) | `CMapScriptGeneral` (`sub_7E3094`) | Resolved |
| **`8`** | `aRpgscript` | `sub_7DFCCB` (`384 B`) | `CMapScriptRPG` (`sub_7B1C44`) | Resolved |

- Sau khi khởi tạo, nếu `a4 != 130` (hoặc `sub_6DDDE3(dword_E60930, &v12)` trả về khác 0), vòng lặp (`L660811-822`) cấu hình `sub_71CBFC(script, a5)`, `sub_71CC0B(script, v13)` và gọi **`vtable+16(a3, a2)`**.
- **Trigger & Draw:** `sub_71C7E7` (`L646409`) kiểm tra va chạm hộp ô `40×40` với danh sách trigger (`this[6..7]`); `sub_71C9E4` (`L646543`) gọi `vtable+64` cho action đang hoạt động; `sub_72B710` vẽ overlay script trong pass `sub_708B72`.

### 5.2. Phân Nhóm 42 Lớp `CMapAction` (C++ & Godot Khớp 1-1 Về Tên Lớp)

- **Lớp gốc (1):** `CMapAction` (`ca_part1.c:819969` ↔ `Client/sim/system/map_action.gd`).
- **Tạo/điều khiển vật thể & map (12):** `CreateCollidingObj`, `CreateEffectArea`, `CreateScriptObj`, `DestroyBox`, `DropItem`, `Ground`, `Item`, `SetGameArea`, `ShowEffect`, `Teleport`, `TileControl` *(Godot: `Client/sim/tile/map_action_tile_control.gd`)*, `TriggerOption`.
- **Chiến đấu, bom & di chuyển (10):** `Airplane`, `Attack`, `Bomb`, `MissileAttack`, `Move`, `ObjAnim`, `ObjState`, `SpecialAttack`, `State`, `Turn`.
- **Âm thanh, hội thoại & nhịp (8):** `ChageBGM`, `EventMessage`, `Mp3`, `OrderScript`, `Pattern`, `Say`, `Wait`, `Wave`.
- **Mini-mode Rabbit / Square / Wriggle (11):** `RabbitAppear`, `RabbitCreate`, `RabbitDisappear`, `RabbitSuicide`, `RabbitTransfer`, `RabbitWait`, `LobbySquareDefault`, `SquareDefault`, `SquareInit`, `WrigglePattern`, `WriggleState`.
- **Tình trạng nối dây bên Godot (đã xác nhận):** `AppContext` giữ `dynamic_map_man: DynamicMapMan` (`actions: Array[MapAction] = []`), và **cả `MatchController.step_tick` (`match_controller.gd:1193-1194`) lẫn `StageRouter` (`stage_router.gd:163-164`) đều đã gọi `ctx.dynamic_map_man.step(GameObject.TICK_MS)`** khi `running == true` (có unit test `test_special_tiles.gd:383-389`). Phần chưa port chỉ còn parser XML `sub_72BD92` và 8 lớp `CMapScript*` ngoài `MapScriptSquare`.

### 5.3. Kịch Bản Phun Bom (`CMapScriptSprinkler` / `PangLand15`) & Phân Loại `script.xml` Thực Tế (Drive)

- **Chuỗi class xử lý phun bom đầu trận (`ca_part1.c` / `ca_part2.c`):**
  - **`CMapScriptSprinkler`** (`type = 0`, `204 B`, ctor `sub_750929`, factory `sub_7DFB3C` @ `L820321`): parser `sub_7522C6` (`L692823`) đọc các thẻ `<time ms="...">`, quy đổi **`ms / 30`** (`30 ms/tick`), lưu vào `std::multimap` ở `this+44`, kích hoạt theo tick tại `sub_75058A` (`L691438`). Hỗ trợ **7 class `CMapAction*`** con:
    - `CMapActionBomb` (`sub_752A97`, `68 B`, `<bomb x y power count state targetcol targetrow extendscope damage/>`) → gọi `sub_71751A(dword_E60924, ...)` phát **gói `143`** (`L642092`). *(Chú ý: `CMapActionAttack` `case 1` @ `L717206` cũng gọi `sub_71751A` nhưng `PangLand15` dùng `CMapActionBomb`.)*
    - `CMapActionAirplane` (`sub_7529F7`, `32 B`, `<airplane count/>`) → `sub_70EADB` (gói `141`, trần `0..3`).
    - `CMapActionItem` (`sub_752D9D`, `84 B`, `<item name count x y targetrow targetcol targetcy targetcx/>`) → `sub_70EBE4` (gói `179`).
    - `CMapActionState` (`sub_752EEB`, `48 B`, `<state col row state repeat randomidx/>`) → `sub_752F7A` (RTTI-cast **`CGOTileStatic`** → **`CGOTileStaticLucci`**).
    - `CMapActionGround` (`sub_752CC6`, `60 B`, `<ground name state/>`) → `sub_752BDD`.
    - `CMapActionWave` (`sub_7530F5`, `56 B`, `<wave name/>`) → `sub_675048`.
    - `CMapActionMp3` (`sub_752E5B`, `56 B`, `<mp3 name/>`) → `sub_67371F`.
  - **`CGOBombSprinkler`** (`380 B`, ctor `sub_75244F` @ `L692901`): đa kế thừa **`CGameObject` (`144 B`) + `CBombOwner` (`236 B`)**, **không** kế thừa `CGOBomb`. Render là no-op (`nullsub_1988`); gắn vào stage ở `sub_6E1D5E` (`L595285`, `owner_slot = 114`) và `sub_866A7C` (`ca_part2.c:22466`, `owner_slot = 0`) kèm chuỗi `"Tile12_Static/Truck00"` (`aTile12StaticTr`). Bom phun ra dùng sprite **`Bomb/SprinklerBomb`** (`L333735`) và SFX **`Wave/SprinklerBomb`** (ID `148`, `ca_part2.c:542641`).
  - **Owner phụ trợ cùng cụm:** `CBombOwnerNotBomber` (`236 B`, `sub_579E9F` @ `L312402`, slot `101`/`18`) và `CBombOwnerDomino` (`240 B`, `sub_8742DF` @ `ca_part2.c:33056`, slot `102`).
  - **Godot đối ứng:** `Client/sim/bomb/go_bomb_sprinkler.gd`, `bomb_owner_not_bomber.gd`, `Client/sim/system/map_action_bomb.gd` (chưa port `CMapScriptSprinkler` và parser XML `sub_72BD92`).

- **Xác nhận bản đồ "Mưa Bom 15" = `PangLand15` / `NXCL_PangLand15` (Drive `fx/Map/*/script.xml` + `map.json` + `/tmp/ObjectTable_objecttable.json`):**
  - Hai file `PangLand15/script.xml` và `NXCL_PangLand15/script.xml` giống hệt nhau (**`7.697 B`**).
  - Ô **`(row=6, col=6)`** trong `PangLand15/map.json` (`13×15`, BGM `fx/MP3/PangLand/sound.ogg`, spawns `[[5,3],[7,3],[9,3],[5,5],[9,5],[5,7],[7,7],[9,7]]`):
    - `ground = 1866` → **`Tile17_Ground/Tile01`** (`Default` / `ShowTime` / `ShowTime02`) — đổi sang `state="1"` bởi `<ground name="Tile17_Ground/Tile01" state="1"/>`.
    - `object = 1882` → **`Tile17_Static/Octop_Large`** (Bạch tuộc lớn — `0=Default` `Octop_L00Off`, `1=Default2On` `Octop_L01On`, `2=On` `Octop_L03Wait`, `3=On2Default` `Octop_L01On` đảo ngược, `4=Pang` `Octop_L02Drop`).
  - **5 mốc `<time>` (điểm phóng bom `x="284" y="178"`):**
    - `ms=0` (`<!-- show time1 -->`): `mp3/ChangeTime` + `Octop_Large` → `state=1` (`repeat=1, randomidx=1`).
    - `ms=1000`: `mp3/ShowTime` + `Octop_Large` → `state=2` (`repeat=1, randomidx=1`).
    - **`ms=2000`**: `Octop_Large` → `state=4` (`repeat=0`) + **`53×` `<wave name="wave/SprinklerBomb"/>`** + **`53×` `<bomb x="284" y="178" count="1" power="1" state="3" targetcol="..." targetrow="..." extendscope="0"/>`** (phủ `row 0..12, col 0..14`).
    - `ms=5000` (`<!-- break time -->`): `Octop_Large` → `state=3` (`repeat=0`).
    - `ms=6000`: `mp3/BreakTime` + `Octop_Large` → `state=0` (`repeat=1, randomidx=1`).

- **Thống kê đầy đủ `script.xml` (`733/733` file trên toàn bộ `1.021` thư mục `Client/Assets/fx/Map/`):**
  - **`CMapScriptStageClear` (`<StageClearScript>`):** **`314`** map.
  - **`NON_XML` (dữ liệu rác/nhị phân/chuỗi `Item/...`, không chạy kịch bản):** **`160`** map.
  - **Chỉ có `<mapscriptoption>` / `<MapItemConfig>` / rỗng / legacy `<StageInfo>`:** **`71`** map *(gồm 7 map legacy `Hidden04..06, 10..12, Monster00`, 10 `SnowBallFight*` `<GameMapItemAttrTable>`, 18 `IamBoss*`/`SnowBallFight*` `<ItemSkillAttrTable>`, 2 `BonusMazeMap01..02` `<PresentBoxLimit>`/`<UserItemConfig>`)*.
  - **`CMapScriptStageClear` + `CMapScriptRPG` (`<RPGScript>`):** **`71`** map.
  - **`CMapScriptSprinkler` (`<time ms="...">`):** **`33`** map đơn + **`9`** map kết hợp `StageClearScript + Sprinkler` = **`42`** map tổng cộng (gồm `PangLand00..15`, `NXCL_PangLand15`, `Clover01..06`, `Clovertest_01..03`, `SnowyFields15, 16`, ...).
  - **`CMapScriptRabbitCatch` (`<RabbitCatchScript>`):** **`24`** map (`BlackRabbit01..11`, `Rabbit01..11`, `seafields07..08`).
  - **`CMapScriptLobbySquare` (`<LobbySquareScript>`):** **`20`** map (`LobbyCaffe01..05`, `LobbyClothing01`, `LobbyJewelry01..02`, `LobbyPet01..02`, `LobbySquare01..09`).
  - **`CMapScriptWriggle` (`<WriggleScript>`):** **`15`** map (`SnowyFields13..14`, `Wriggle01..07`, `Wriggletest_01..04`, `seafields09..10`).
  - **`CMapScriptGeneral` (`<GeneralScript>`):** **`10`** map (`BonusBigRPG01..02`, `BonusBigReward01..02, 04..09`).
  - **`CMapScriptSquare` (`<SquareScript>`):** **`3`** map (`LobbySquareFishingTest`, `Square01`, `Square02`).
  - **`<snowyfieldscript>`:** **`3`** map (`SnowyFields01`, `SnowyFields02`, `SnowyFields03`).
  - **`<TutorialScript>`:** **`0`** map.

---

## 6. Trạng Thái Các Mục `unknown` (Sau Khi Giải)

| ID | Thành Phần | Trạng Thái | Kết Quả / Cách Kiểm Chứng Tiếp |
| :--- | :--- | :---: | :--- |
| **`game_unknown_01`** | `CPlayMap::sub_72BD92` (`ca_part1.c:660699`) | **Resolved** | Gọi trực tiếp (`E8`) tại **`0x00736B1D`** trong **`CPlayMap::LoadMap` (`0x007354FD`, `CPlayMap::vtable+28` slot 7 @ `0x00C56D58`, dùng chung bởi `CGamePlayMap`/`CShopPlayMap`/`CSquarePlayMap`)**. Sở dĩ `ca_part1.c` và IDA xrefs không thấy vì vùng `0x007354FD..0x00736D8F` bị bỏ sót định nghĩa hàm (`<no function>` / `dd`) trong `.i64`. |
| **`game_unknown_02`** | `aTutorialscript` (`case 3` trong `sub_72BD92`) | **Resolved** | Cụm 8 factory `sub_7DFB3C..sub_7DFCCB` (`L820321-820422`, cách đều `+0x39 B`) không có factory cho ID `3`. `CTutorialComponent` (mode `15`, `L760004-760079`) gắn thẳng `CGridMan` (`76 B`, `sub_799BB2`) vào `CPlayMap*` qua `sub_799929`. |
| **`game_unknown_03`** | 13 mảng lưới `101×101` `CPlayMap` (`0x8F4944..0xA5B364`) | **Resolved** | Đã giải vai trò thực tế của **toàn bộ 13 mảng** (`11×12 B + 1×8 B + 1×16 B`) từ caller C++ và chuỗi `Tile33_*` tại `ca_part2.c:545800-545921` (chi tiết ở Bảng 3.3). |
| **`game_unknown_04`** | Godot `MatchController ↔ DynamicMapMan / MapAction` | **Resolved** | Đã xác nhận `MatchController.step_tick` (`L1193-1194`) và `StageRouter` (`L163-164`) gọi `ctx.dynamic_map_man.step(GameObject.TICK_MS)` (test `test_special_tiles.gd:383-389`). Còn thiếu parser XML `sub_72BD92` + 8 `CMapScript*` ngoài `MapScriptSquare`. |
| **`game_unknown_05`** | `Client/Assets/` | **Resolved** *(disk đã mount)* | `Client/Assets/` **đã tồn tại đầy đủ trên đĩa** (`fx/Game` [286], `fx/Bomb` [22], `fx/Map` [1.021], `fx/MonsterSeason2` [240], `fx/Item/DarkEventRewardEffect` [5], `fx/Tile*`, `charte/`, `emote/`); chỉ còn bước kiểm chứng pixel trực quan từng frame lúc chạy Godot là chưa thực hiện. |
| **`game_unknown_06`** | Đích `vtable+620` / slot `sub_718AC8` & tên RTTI gốc của `off_C54B6C` / `off_C3E88C` | **Resolved** | **(1) `off_C3E88C`** (`3.616 B`, `sub_603A29`, `L424714`) = **`CRPGGameResultDlg`** (`COL 0x00CBD6F0`, `TD 0x00E31900`). **(2) `off_C54B6C`** (`58.040 B`, `sub_6F987B`, `L617490`) = **`CGameResultDocument`** (`COL 0x00CC3378`, `TD 0x00E3E70C`). **(3) `CGameStage::vtable+620`** (`0x00C557D8`) = **`sub_70EEF3`** (`PlayMapBGM`: tra `map_id` qua `CDynamicMapMan`, đổi `Xmas` → `Carol%02d`, `Event` → `EventBgm`, phát `"Mp3/%s"` qua `sub_67371F`). **(4) `sub_718AC8`** = **`CGameStage::vtable+588` (slot 147 @ `0x00C557B8`)**. |
| **`game_unknown_07`** | Nguồn ghi vào `CPlayMap::dword_8F4848` & ý nghĩa 4 cờ `sub_7C0D17` (`CComponentAddOnRevival`) | **Resolved** | **(1) `dword_8F4848`:** XML parser **`CPlayMap::sub_73022F`** (`L664409-664562`) đọc `aMapscriptoptio` → `aStartingpoint` (`"%u,%u"`, slot `0..15`, resize qua `sub_72F8B2`); fallback **`sub_731B80`** (`L665837-665849`, gọi tại `L82482`); xóa bởi `sub_72FDCE` (`L664209`). **(2) 4 cờ `sub_7C0D17(a2,a3,a4,a5)`:** `a2→this[6]` (`L792820`, `!=0` gọi trực tiếp `bomber->vtable+444` khi nhận gói hồi sinh, `==0` qua `sub_8B37A2+sub_5B86F8`); `a3→this[7]` (`L792230`, kiểm tra `!sub_6791BB \|\| sub_6791C6` cho item loại `49`); `a4→this[8]` (`L792250`, cho phép item cứu đồng đội loại `47`); `a5→this[9]` (`L792223`, khớp `item_attr+184` cho item loại `49`). |
| **`game_unknown_08`** | Tên RTTI gốc của `off_C3601C`/`off_C36014` (`380 B`) & tỷ lệ server-side `CAirPlaneEvent` | **Resolved (Client)** / Server-only `unknown` | **(1) ĐÃ GIẢI `ca_part1.c:628445/628450` (`case 196` → `sub_707101`):** `-24 * v7` là **`1000 * v7`** (`0x3E8` bị cắt thành byte có dấu `0xE8 = -24`) do Hex-Rays gõ nhầm tham số `a2` của `sub_44AD23` thành `char` (`L60570`) dù thân hàm mã hóa đủ 4 byte (`v14 = 4` @ `L60603`). **(2) ĐÃ GIẢI RTTI `off_C3601C`/`off_C36014` (`380 B`, `sub_5B6C51`):** **`CGOItemBird`** (`COL 0x00CBA548`, `TD 0x00E2FFC4`). **(3) Server-only `unknown`:** công thức xác suất/pool item `CAirPlaneEvent::this[46]` và logic phát gói `192/193/196/539` không có trong binary client. |
| **`game_unknown_09`** | Nguồn ghi `0x94E3C4` (`sub_7298E9`), thân slot `vtable+392`, & luật nổ `Tile17-22` | **Resolved (Client)** / Server-only `unknown` | **(1) ĐÃ GIẢI — RTTI `sub_5BF25F`:** **`CGOTileFixedBox`** (`L359523, L658357`). **(2) ĐÃ GIẢI — hố bom Nhà máy:** **`CGOTileGround::this[50]`** + `sub_73057B` / `sub_72D669`. **(3) ĐÃ GIẢI — mã `-17`:** `owner_slot` sentinel môi trường bỏ qua `CSensorTrigger` (`CGOBomb::sub_592609` @ `L333867`). **(4) ĐÃ GIẢI — chủ đề `fx/Tile17..22`:** `Tile17` (41: Ocean/Octopus/Robot/Lucci dropper), `Tile18` (44: Farm/Rabbit/Hole), `Tile19` (39: Bakery/Cookie), `Tile20` (20: Wriggle/Insectivore), `Tile21` (193: Mud/Excavation), `Tile22` (15: Octopus). **(5) ĐÃ GIẢI — `sub_7298E9` (ghi `0x94E3C4`):** gọi tại **`0x00735EBD` & `0x00736677`** trong **`CPlayMap::LoadMap` (`0x007354FD`, `vtable+28`)**, có cổng **`sub_5CA183`** (đọc `CTileInfo`: `*this==1 -> this[3]`, `*this==3 -> this[7]`, `*this>4 -> 1`, else `0`). **(6) ĐÃ GIẢI & ĐÍNH CHÍNH — `CGOBomber::vtable+392` (`slot 98`, `0x00C34B74`):** là **`sub_594DE1` (`return 0;`)** trên `CGOBomber` + 25 lớp con; chỉ duy nhất **`CGOHedgehogBomber`** (`0x00C58E6C+392`) override bằng **`sub_749AF5` (`return this[3150]`)** = cờ biến Nhím (không phải `CGOShip::IsFlying`; `a5` của `sub_72C18E` bỏ qua `0x98A020` & `0x9C5C78` cho cả Nhím lẫn caller nhảy/bay truyền cứng `a5=1`). **(7) Server-only `unknown`:** luật kích nổ bom server-side (nếu có) của `Tile17..22`. |
| **`game_unknown_10`** | Thống kê đầy đủ 733 file `script.xml` & map dùng `<GeneralScript>` | **Resolved** | Đã quét đủ **`733/733`** file `script.xml` trong `Client/Assets/fx/Map/` (`1.021` thư mục map): `StageClearScript` (`314`), `NON_XML` (`160`), `OptionOnly/Empty/LegacyStageInfo` (`71`), `StageClearScript+RPGScript` (`71`), `Sprinkler` (`33` + `9` kèm `StageClearScript` = `42`), `RabbitCatchScript` (`24`), `LobbySquareScript` (`20`), `WriggleScript` (`15`), **`<GeneralScript>` (`10`: `BonusBigRPG01..02`, `BonusBigReward01..02, 04..09`)**, `SquareScript` (`3`: `LobbySquareFishingTest`, `Square01..02`), `<snowyfieldscript>` (`3`: `SnowyFields01..03`), `<TutorialScript>` (`0`). |
| **`game_unknown_11`** | Slot vtable `CAIBattleComponent` gọi `sub_785BB2` & `sub_7929E9` | **Resolved** | `CAIBattleComponent::vftable` (`0x00C5FF9C`): **`sub_785BB2`** (bind AI players) nằm tại **`vtable+196` (slot 49 @ `0x00C60060`, cũng ở `CFighterOfLegendComponent` `0x00C1CB80`)**; **`sub_7929E9`** (per-tick update) chạy gián tiếp từ **`vtable+20` (slot 5 @ `0x00C5FFB0` = `sub_784954`)** → `sub_7860CC` (`0x784A99`) → `sub_7929E9` (`0x7860D7`). |
| **`game_unknown_12`** | Tên RTTI gốc của `off_C3087C` / `off_C30874` (`588 B`, `sub_57F46F`) | **Resolved** | RTTI = **`CGOCoinEffect3`** (`COL 0x00CB7F1C`, `TD 0x00E2DA98`), nằm giữa `CGOCoinEffect` (`164 B`, 1 đồng) và `CGOCoinEffect5` (`1.164 B`, 7 đồng); spawn 3 đồng con `144 B` (`aGameCoineffimg`, `aItemLucci`, arg4 `-1`, trễ 5 tick). |
| **`game_unknown_13`** | Trạng thái "cá sấu", bảng enum sub-code `v3` (`sub_75E814`) & slot `vtable+368/+372/+480..500` | **Resolved** | **(1) "Cá sấu" (`croc/gator/allig`):** 0 kết quả trong C++, enum (`776` enum) lẫn Drive. **(2) 21 sub-code `v3` của `sub_75E814`:** `2`=cập nhật HP & phản ứng trúng đòn (`vtable+184/412/388`), `3`=hit-flash (`this+1008=16`), `4`=attack/hit (`vtable+352/356`), `5`=bóng chat (`sub_5AB65D`), `6`=state byte (`vtable+196`), `11/12/13`=ghi cặp `int16` tọa độ (`this[38..39]/[36..37]/[34..35]`), `14`=`sub_75C940`, `17`=ẩn/hiện (`vtable+12`), `19`=`vtable+320`, `20`=`sub_75D8AB` (vanish), `21`=`vtable+360` (`sub_75D901`), `23`=spawn `CGOKickedObjectEffect` + SFX `232`, `26`=`vtable+104` (pos), `27`=Freeze/Unfreeze (`sub_75D1DE`/`sub_75D2B8`), `30`=`vtable+376` (`sub_75CAD0`), `31`=`vtable+284` (`sub_75CAED`), `34`=`vtable+364` (`sub_75C926`), `35`=SFX `286` + `CPlayMap::sub_729BBB`, `37`=MP3/SFX (`sub_673773`). **(3) Vtable slots:** `CGONpcBasicMon` (`0x00C5B95C`): `+368 = nullsub_2016` (`0x75C927`, hook Freeze ON no-op), `+372 = sub_75C92A` (thunk `sub_888928`, hook Unfreeze OFF), `+376 = sub_75CAD0` (không có lớp con `CGONpc*` nào override `+368/+372`); **`+480..+500`** thuộc **`CGONpcAttackMon` (`0x00C5B66C`) & `CGONpcMonSeason2SandKing` (`0x00C69D8C`)**: `sub_75B1F3/230/26D/2A2/2DE/332` (6 hàm đổi anim tấn công qua `vtable+92` với state `dir+11/+15/+19/+27/+23` và `31`, kiểm guard `vtable+460..476`). |
| **`game_unknown_14`** | Ngưỡng `boss->vtable[192]()` & hiệu ứng chuyển phase Boss theo % HP | **Resolved** *(ghi chú `SandKing`)* | Giải trực tiếp từ **`fx/MapScriptTemplate/MonInfo_*/data.xml`** & **`MonAction_*/data.xml`** (Drive): `boss->vtable[192]()` = **`Anger` HP** (`MonGolem`: base **`20%`** = `2000/10000`, Lv1 easy **`35%`**, Lv1 normal **`39.5%`**, Lv2–4 **`25%`**; `MonOcto`/`MonPenguin`/`MonSeal`/`MonHidden`: base **`3%`** = `60/2000`; `MonGhost`: base **`8%`** = `20/250`). Khi `HP < Anger`: `CMonSeasonBossHP` bật state **`3`** (rung cảnh báo), và `<Trigger Type="bossAnger" ActionList="601"/>` chạy `setState speed="3"` + **`playAnim anitype="Angry" func="PlayAndWait" count="1"`** (chờ xong mới đi tiếp); `bossDamaged` (`ActionList="600"`) chạy `speed="5"` → `chase 3000ms` → `speed="3"`. *(Ghi chú: không có `MonInfo_SandKing` trên Drive — ngưỡng riêng `SandKing` nếu có nằm ở server/file khác.)* |
| **`game_unknown_15`** | RTTI gốc của 4 case trong `sub_73D4B0`: `case 16`, `case 26`, `case 32` (`104–112 B`), `case 33` (`1.448 B`, `sub_44A063`) | **Resolved** | Đã giải cả 4 case trong **Cụm 1** (`ca_part1.c:674538–674829`): `case 16` & `case 32` (`104 B`, `LABEL_51` → `sub_785845`, `L674559–674564`) = **`CAIBattleComponent`** (khớp registry `0x00785845`); `case 26` (`112 B`, `sub_489E65`, `L111191`) = **`CFighterOfLegendComponent`** (kế thừa `CAIBattleComponent`, gọi `sub_7B9701`); `case 33` (`1.448 B`, `sub_44A063`, `L59791`) = **`CSnowBearComponent`** (`ISkillComponentInfoProvider`, `sub_73D1FF(33)`, `sub_485A26`). |
| **`game_unknown_16`** | Thư mục thật của key `aGameOptionDial` (`CGameOptionDlg`) & nơi nạp `CGOIdTag` | **Resolved** | **(1) `aGameOptionDial`** = **`"Game Option Dialog"`** — là **tên cửa sổ `CWnd`** truyền vào `CDialog::Create` (`sub_A705CC`), không phải thư mục asset (sprite thật là `fx/Etc/Dlg_Option/` & `fx/Etc/Dlg_Option_Back_Game/`). **(2) `CGOIdTag`** có thật trong binary gốc (`ca_part2.c`): vtable **`0x00C7C8C4`** (`TD 0x00E4BD70`), ctor **`sub_904045`**, dtor **`sub_9040EB`**, kế thừa `CGameObject` (`sub_58D298`), nạp **`aGameIconcouple` = `"Game/IconCoupleMatch"`**. |
| **`game_unknown_17`** | Thư mục thật của key `aItemDarkherore` (`CGOEffectEatItem::sub_7DCE34`) | **Resolved** | `aItemDarkherore` (`0x00C330D4`) = **`"Item/DarkHeroRewardEffect"`** → `fx/ObjectTable/ObjectTable/objecttable.json` (`id: 521`) trỏ tới sprite **`"Item/DarkEventRewardEffect"`** → xác nhận có trên đĩa tại **`Client/Assets/fx/Item/DarkEventRewardEffect/`** (`5` file). |
| **`game_unknown_18`** | Thư mục thật của `aGameresultrewa` / `aMonsterseason2_2` (`CMon2*`) & `aChatIgnoreDial` (`CChatIgnoreDlg`) | **Resolved** | **(1) `aMonsterseason2_2`** (`0x00C29398`) = **`"MonsterSeason2/UI_Mon2Result_BG0"`** (`CMonSeason2ResultDlg::sub_524976`) → xác nhận có trên đĩa tại **`Client/Assets/fx/MonsterSeason2/UI_Mon2Result_BG0/`**. **(2) `aGameresultrewa`** (`0x00C29384`) = **`"GameResultRewardDlg"`** và **`aChatIgnoreDial`** = **`"Chat ignore Dialog"`** đều là **tên cửa sổ `CWnd`** truyền vào `sub_A705CC`, không phải tên thư mục asset. |

---

## 7. Danh Mục Class & Cơ Chế Từ `CGameStage` Chưa Phân Tích Sâu (Coverage Backlog)

Kiểm toán chéo `CGameStage` (`ca_part1.c:622500–646500`), factory `sub_73D4B0` (`L674538–674829`), 428 lớp `vftable` gameplay và `Client/sim/`:

| Nhóm | Class / Cơ Chế Còn Thiếu Trong Matrix | Trạng Thái Hiện Tại | Đối Ứng Godot `Client/` |
| :--- | :--- | :--- | :--- |
| **1. Component chế độ chơi (`sub_73D4B0`)** | Đã bóc đủ **24/24 case**, kích thước, ctor, kế thừa, cách nạp `Assets/` và parity Godot ở **Mục `7.1`** (`game_unknown_15` đã **Resolved**); nếu cần sẽ bóc sâu luật/state riêng từng mode | `resolved` *(khung factory 24/24 case)* | `Client/sim/modes/` (49 file `.gd`; thiếu 6 file mode chuyên biệt) |
| **2. Hiệu ứng / Glyph / HUD / Tiện ích trực tiếp từ `CGameStage`** | Đã bóc đủ **Cụm 2** ở **Mục `7.2`** (Glyph, Bonus/Reward/Event Effect, Guide, Dart, `CGameMiniMapWnd`/`CMiniMapUI`/`CGamePartyWnd`, `CGameOptionDlg`, Tag, 8 helper `CGameStage`; liên kết chéo `CGameSlot*` ở `game_slot_matrix.md`) | `resolved` *(`game_unknown_16` đã giải)* | `Client/sim/hud/` (30 file `.gd`; **cả 10 file `go_*_glyph*.gd` dùng sai tên `"Game/*Glyph"`**) |
| **3. Bom / Bóng nước / Vật phẩm / Skill / Thú cưng** | Đã bóc đủ **Cụm 3** ở **Mục `7.3`** (5 `CGOEffect*`, `CBombDecoMan`/`CBombUseAble`, `CItemBagMapper`/`CItemWnd`, `CGORPGBomber`/`CComponentAddOnSkill`/`CGOSkillContinueEffect` + 10 icon `fx/Item/Skill*/`, 12 `CRPGSkill*`, 13 `CPet*`; liên kết chéo cây `CGOBomber` ở `bomber_tree_matrix.md`) | `resolved` *(`game_unknown_17` đã giải)* | `Client/sim/{bomb,bomber,skill,meta/pet}/` (**`go_skill_continue_effect.gd` sai tên `"Effect/SkillContinue"`**; thiếu `CRPGSkillListDescDlg`, `CPetOwnerSquareNpc` & 6 file khác) |
| **4. Pool Effect, Chat, Quest & Trạng thái `CGOBomber`** | Đã bóc đủ **Cụm 4** ở **Mục `7.4.3`** (`CEffectMan` 3 pool, `CEffectArea`, `CEffectEntryList`, `CChatCommand`, `CChatIgnoreDlg`, `CQuestWnd`/`AttachWnd`/`Dialog`; cây/state `CGOBomber` ở `bomber_tree_matrix.md`) | `resolved` | `Client/sim/{system,meta/social,meta/quest}/` (thiếu `effect_entry_list.gd`, `quest_attach_wnd.gd`) |
| **5. Chi tiết 42 `CMapAction` & 14 UI `CMon2*`** | Đã bóc đủ **42/42 `CMapAction*`** (`40` ở `ca_part1.c` + `2` ở `ca_part2.c`) & **14/14 UI `CMon2*`** *(đính chính: 14, không phải 15)* ở **Mục `7.4.1–7.4.2`** | `resolved` *(`game_unknown_18` đã giải)* | **42/42** `map_action*.gd` có sẵn; **0/14** UI `CMon2*` |

### 7.1. Ma Trận Đầy Đủ 24 Case Mode Component (`sub_73D4B0`) & Cách Dùng `Assets/`

Nguồn: `ca_part1.c:674538–674829`. Toàn bộ 24 case đã ánh xạ 100% RTTI, kích thước object, hàm khởi tạo và lớp phụ trợ:

| Case | Class Mode | Size (B) | Ctor / Dòng `ca_part1.c` | Kế Thừa / Class Phụ Trợ | Cách Dùng `Assets/` (Hàm / Key) | Đối Ứng Godot `Client/sim/` |
| :---: | :--- | ---: | :--- | :--- | :--- | :--- |
| `0` | `CDefaultComponent` | `56` | `sub_7DF28E` (`L819818`) | `CComponent` | Không nạp sprite trực tiếp | `MatchController` mặc định |
| `1` | `CKartComponent` | `764` | `sub_74B358` | `+ CGOKartDisplay` | `aGameKillCrown`, `aGameKillImage`, `aGameKillImagen_0` (`L687022`) | `kart_component.gd`, `go_kart_display.gd` |
| `2` | `CBulaComponent` | `189.200` | `sub_742F22` | `+ CGOInnerSoul`, `CGOOuterSoul`, `CGOBulaDisplay` | Nạp gián tiếp qua display/entity (`vtable+20`) | `bula_component.gd`, `bula_context.gd`, `go_bula*.gd` |
| `4` | `CRabbitCatchComponent` | `3.400` | `sub_77CE74` | `+ CRabbitCatchCounter`, `CGORabbitCatchDisplay` | `aGameRabbitpoin`, `aGameSmallbird0..3`, `aGameTeamcolor`, `aRabbitcatch` | `rabbit_catch_component.gd`, `go_rabbit*.gd` |
| `5` | `CWriggleComponent` | `1.264` | `sub_7A2B66` | `+ CGOWriggleDisplay`, `CGOWriggleMon` | Nạp gián tiếp qua display/entity | `wriggle_component.gd`, `go_wriggle*.gd` |
| `6` | `CZombieComponent` | `9.936` | `sub_7A99A9` | `+ CGOZombieBomber`, `CGOZombieDisplay`, `CZombieBoosterGaugeUI` | `CGOZombieDisplay` (`L773515`) nạp `aGameGoldflagIm` | `zombie_component.gd`, `zombie_state.gd`, `go_zombie_display.gd` |
| `7` | `CGoldFlagComponent` | `292` | `sub_7AC92F` | `+ CGOGoldFlagDisplay`, `CGOGameResultGoldFlag` | Nạp gián tiếp qua display/entity | `gold_flag_component.gd`, `go_gold_flag_display.gd` |
| `8` | `CCloverComponent` | `704` | `sub_7AD98D` | `+ CGOCloverBomber`, `CGOCloverDisplay` | Ctor `aGameCloverImag_0`; khối `aClovermissionb*`, `aClovermissiond*`, `aGameCloverImag*` | `clover_component.gd`, `go_clover_display.gd` |
| `10` | `CSurvivalComponent` | `13.624` | `sub_74C35C` | `+ CGOSurvivalBomber`, `Display`, `Headcount` | `aGameSurvivalhe` | `survival_component.gd`, `go_survival*.gd` |
| `11` | `CHedgehogComponent` | `56` | `sub_74900D` | `+ CGOHedgehogBomber`, `Display` | Nạp gián tiếp qua display/entity | `hedgehog_component.gd`, `go_hedgehog_display.gd` |
| `12` | `CCaptainComponent` | `56` | `sub_748885` | `+ CGOCaptainBomber`, `Display` | Nạp gián tiếp qua display/entity | `captain_component.gd`, `go_captain_display.gd` |
| `13` | `CTimebombComponent` | `136` | `sub_74D842` | `+ CGOTimebombBomber`, `CTimebombRoulette` | Ctor `aGameKillCrown`; khối `aGameTimebombsl` | **Thiếu** file chuyên biệt trong `Client/sim/modes/` |
| `14` | `CStageClearComponent` | `208` | `sub_755F54` | `CMonsterComponent` + RTTI-cast `CMapScriptStageClear` | `aGameGolemrunRe` | `monster_component.gd` |
| `15` | `CTutorialComponent` | `88` | `sub_79CC1D` | `+ CTutorialPlayer`, `CGridMan` | Không nạp sprite trực tiếp | Qua `CGridMan` / tutorial |
| `16 / 32` | `CAIBattleComponent` | `104` | `sub_785845` (`L674559–674564`) | `+ CAIBattlePlayer` (`LABEL_51`) | Không nạp sprite trực tiếp | `Client/sim/ai/ai_battle_component.gd` |
| `17` | `CRPGComponent` | `1.116` | `sub_7B3248` | `CMonsterComponent`, `ISkillComponentInfoProvider` | `aRpgEntrance{up,down,left,right}`, `aRpgRpgArrow*`, `aRpgcannotusesk`, `aRpgmovemap{ok,cancel}`, `aRpgscript`, `aRpgtitleallequ` | `rpg_skill_bar_view.gd`, `rpg_map_client_man.gd` |
| `18` | `CSuperFighterComponent` | `88` | `sub_7B91ED` | `+ CSuperFighterResourceLoader` (`L585137`) | Preload: `aBnbolympicOlym_3`, `aBonusBonusstag_*`, `aConfusedfightP`, `aEtcPortraithan`, `aGameClover*`, `aGameGameSurpri`, ... | **Thiếu** file chuyên biệt |
| `19` | `CZzolmanComponent` | `136` | `sub_7BCF8A` | `+ CGOZzolmanDisplayEffect`, `CComponentAddOnMonster` | Ctor `aGameZzollstart`; khối `aZzolmandisplay*` | Dùng chung `ai_monster_adapter.gd` (**thiếu** file mode riêng) |
| `20` | `CSnowBallBonusComponent` / `CSnowBallFightComponent` | `1.484` / `1.440` | `sub_7D05AA` / `sub_7D1994` | `+ CGOSnowBall*`, `CGOAvalanche*`, `CGOSnowBomberHpEffect` | `aGameSnowballav`, `aGameSnowexplod`, `aGameSnowimghit_0`, `aSnowfightnosno` | `snowball_bonus_component.gd`, `snowball_fight_component.gd`, `go_snowball*.gd` |
| `21` | `CSuperFighterComponent2` | `88` | `sub_7D3282` | Kế thừa `sub_7B91ED` + `CSuperFighter2ResourceLoader` (`L785465`) | Preload: `aGameResultimg`, `aGameSf2Resulti`, `aGameSf2Round02/03`, `aGameSfCount*`, `aGameSfFantasti`, `aGameSfResultim*` | **Thiếu** file chuyên biệt |
| `22` | `CMonSeason2Component` | `196` | `sub_7DB11E` | `CMonsterComponent` + `CMonSeasonBossHP` | `aGameSensor`, `aRpgRpgArrowbm0`, `aRpgRpgArrowmyt`, `aRpgRpgArrowsm0` (+ `CMonSeasonBossHP` nạp `aMonsterseason2_12..17`) | `mon_season2_component.gd`, `mon_season_boss_hp.gd` |
| `23` | `CConfusedFightComponent` | `460` | `sub_7DDE31` | `+ CGOConfusedFight*` | Ctor `aConfusedfightR_3`; khối `aConfusedfightR_5..9` | `confused_fight_component.gd`, `go_confused_fight*.gd` |
| `26` | `CFighterOfLegendComponent` | `112` | `sub_489E65` (`L111191`) | Kế thừa `CAIBattleComponent` | Gián tiếp qua `sub_7B9701` (`CSuperFighter*ResourceLoader`) | **Thiếu** file chuyên biệt |
| `27` | `CIamBossComponent` | `456` | `sub_4A962B` | `ISkillComponentInfoProvider` + `CGOIamBossBomber` | Ctor `aIambossSealski`, `aIambossSealski_0`, `aIambossSealski_1` | `iam_boss_component.gd`, `go_iam_boss_display.gd` |
| `30` | `CNpcCaptainComponent` | `224` | `sub_441F7F` | `+ CGONpcCaptain*` | Nạp gián tiếp qua display/entity | `npc_captain_component.gd` |
| `33` | `CSnowBearComponent` | `1.448` | `sub_44A063` (`L59791`) | `ISkillComponentInfoProvider`, `sub_73D1FF(33)`, `sub_485A26` | Gián tiếp qua `sub_7D2D7B` / `sub_44A79B` | **Thiếu** file chuyên biệt |

**3 mẫu nạp `Assets/` trong các Mode Component:**
1. **Nạp trực tiếp trong ctor / Display:** gọi `sub_A28C50` / `sub_A28F50` với key `aGame*`, `aRpg*`, `aIamboss*`, `aConfusedfight*`, `aClovermission*`, `aZzolmandisplay*`.
2. **Preload qua lớp `*ResourceLoader` chuyên biệt:** `CSuperFighterResourceLoader` (`L585137`) và `CSuperFighter2ResourceLoader` (`L785465`), dùng lại bởi `CFighterOfLegendComponent` (`sub_7B9701`).
3. **Nạp gián tiếp qua `vtable+20` (`SetSprite`)** trong các class `CGO*Display` / `CGO*Bomber` / entity con.

**Khoảng thiếu Godot (`Client/sim/modes/`):** chưa có file mode chuyên biệt cho **6** chế độ: `CTimebombComponent`, `CSuperFighterComponent`, `CSuperFighterComponent2`, `CFighterOfLegendComponent`, `CSnowBearComponent`, và `CZzolmanComponent`.

### 7.2. Cụm 2: Glyph / HUD / Minimap / Party / Option / Slot / Tag & Tiện Ích Trực Tiếp Từ `CGameStage`

Nguồn: `ca_part1.c`, `assets_compact.txt`, `game_slot_matrix.md` (`L1–182`) và `Client/sim/hud/`.

#### 7.2.1. Nhóm Glyph (Chữ Thông Báo) & Bắt Đầu / Kết Thúc

| Class | Size (B) | Ctor / Vftable (`ca_part1.c`) | Gọi tại `CGameStage` | Cách Dùng `Assets/` (Key C++ → Disk thật) | Godot `Client/sim/hud/` |
| :--- | ---: | :--- | :--- | :--- | :--- |
| **`CGOStartGlyph`** | `176` | `sub_58D084` (`L329236`) | `L631736` (`sub_58B9C3`) | Tạo các sprite con `144 B` tại `(140/185/231/291/345/397, 249)`, bind logical `aEffectStartgam` (`vtable+20`, `L328117`) → disk **`fx/Game/Start/`** | **`go_start_glyph.gd`** dùng sai `"Game/StartGlyph"` |
| **`CGOHurryUpGlyph`** | `1.676` | `sub_586C2C` (`L323850`) | `L626063` | Mảng **10** slot con `144 B` (`9` chữ cái tại `x=a2+{162,202,241,281,321,371,403}, y=a3+253`); `aGameHurryup` / `aEffectHurryup` → disk **`fx/Game/HurryUp/`** | **`go_hurry_up_glyph.gd`** dùng sai `"Game/HurryUpGlyph"` |
| **`CGOBonusGlyph`** | `2.584` | `sub_5862A5` (`L323471`) | `L634842, L634855` | Mảng **16** slot con `144 B` (`10` chữ cái, `y=205/281`); `aBonusBonusstag` (`sub_A28F50` `L323530`) + `aEffectBonussta` → disk **`fx/Bonus/BONUSSTAGE!!/`** | Thiếu |
| **`CGOMissionGlyph`** | `156` | `sub_586A09` (`L323762`) | `L643622` | `sub_A28F50(aGameMission)` + `vtable+20(aEffectMission)` tại `(182, -11)` → disk **`fx/Game/Mission/`** | Thiếu |
| **`CGOStageStartGlyph`** / **`Change`** / **`Clear`** | — | `vft L318454` / `318401` / `318519` | qua `CStageClear*` | `aEffectStartgam`, `aEffectStagenum`, `aEffectStagesta` (`L324217–324223` xếp số stage lệch `y-342`) | **`go_stage_*_glyph.gd`** dùng sai `"Game/Stage*Glyph"` |
| **`CGODrawGlyph`** / **`Lose`** / **`Perfect`** | — | `vft L322634` / `322445` / `322805` | kết thúc trận | `aEffectDrawgame`/`aGameDraw`, `aEffectLosegame`/`aGameLose`, `aEffectPerfectg`/`aGamePerfect` (`+ aGamePlayer01/02`) → disk **`fx/Game/{Draw,Lose,Perfect}/`** | **`go_{draw,lose,perfect}_glyph.gd`** dùng sai `"Game/*Glyph"` |
| **`CGOComboGlyphEffect`** / **`CGOKillGlyphEffect`** | `164` *(combo)* | `vft L769072` / `769042` | `CMonsterComponent::sub_7B6090` | Nạp gián tiếp qua `vtable+20` (disk liên quan: `fx/Game/Wriggle_ImageCombo2/`, `fx/Game/Kill_Image*`) | **`go_{combo,kill}_glyph_effect.gd`** dùng sai `"Game/*Glyph"` |
| **`CStartReadyBnbOlympicImage`** | `160` | `sub_58BE08` (`L328345`) | `L631751` | Nạp `aBnbolympicBnbo` → disk **`fx/BnbOlympic/bnbOlympicStart/`** | Thiếu |

#### 7.2.2. Nhóm Bonus Map, Reward / Event Effect, Guide & Dart

| Class | Size (B) | Ctor / Init (`ca_part1.c`) | Gọi tại `CGameStage` | Cách Dùng `Assets/` & Hành Vi | Godot |
| :--- | ---: | :--- | :--- | :--- | :--- |
| **`CGOBonusMapDisplay`** | `164` | `sub_583EE2` (`L321405`), init `sub_583F59` | `L631595` | `sub_A28C50(a2)` canh giữa `((620-w)/2+26, (600-h)/2-22)`, bắt đầu ở `y = -20-h` | Thiếu |
| **`CGOBonusStageObject`** | `1.428` *(nhúng)* | `sub_5A8F24` (`L351122`) | `L633749` (`this+19940..21368`) | `sub_A28C50(aBonusBonusstag_1)` → disk **`fx/Bonus/BonusStage/`** | Thiếu |
| **`CBonusMapGoldenWriggle`** / **`SweetCandy`** | `60` | `sub_4EB679` (`a2==98`) / `sub_4EB6A5` (`a2==89`) | factory `L193068–193085` | Kế thừa `sub_4EB5DC`; không nạp sprite trực tiếp trong ctor | Thiếu |
| **`CGOExpEffect`** | `168` | `sub_581ED1` (`L319752`) | `L623844, L641191` | Case `210/211/212` → frame `0/1/2`; nạp chung **`aGameCoineffimg`** (**`fx/Game/CoinEffImg/`**) + bind logical `aItemExpeffect` lệch `(+20, +35)` | Thiếu |
| **`CGOCpEffect`** | `168` | `sub_582048` (`L319826`) | `L641224` | Case `213/214` → frame `0/1`; nạp chung **`aGameCoineffimg`** (**`fx/Game/CoinEffImg/`**) + bind logical `aItemCpeffect` lệch `(+20, +35)` | Thiếu |
| **`CGORandomBoxEffect`** | `204` | `sub_58B81E` (`L328021`) | `L639157` | Thời lượng `*a3 / 30` tick; sprite truyền từ ngoài qua `sub_58AF50` | Thiếu |
| **`CGOSeaChampResultEffect`** | `244` | `sub_58952E` + init `sub_583E17` (`L321375`) | `L643361` | Đặt tại `(0, 427)`, delay `200` tick; nạp `aSeachampResult{,_0,_1}` (**`fx/SeaChamp/Result_*`**) + `aGameResultimg` (**`fx/Game/ResultImg/`**) | Thiếu |
| **`CGOSnowyChampResultEffect`** | `236` | `sub_588FB4` + init `sub_5834DC` (`L320918`) | `L643314` | Đặt tại `(0, 390)`, delay `200` tick; nạp `aSnowychampResu{,_0,_1}` (**`fx/SnowyChamp/Result_*`**) + `aGameResultimg` | Thiếu |
| **`CGOTakeCareOfEventEffect`** | `160` | `sub_582B6A` (`L320426`) | `L643750` | Fade in `0..16`, giữ `16..100`, fade out `100..133` tick; sprite nạp ngoài (`this[36]`, disk liên quan `fx/Game/TakeCareOfDog_Fighting/`) | Thiếu |
| **`CGOBeginnerGuide`** | `160` | `sub_58268E` (`L320153`) | `L631671` | Switch `a2`: `0` → `aGameUserbomb` `(101,152)`, `1` → `aGameUserctrl{,2p}`, `2` → `aGameUserguide{,2}`; sống `133` tick (fade out từ `100`) → **`fx/Game/User{Bomb,Ctrl,Guide}*/`** | Thiếu |
| **`CGODart`** | `152` | `sub_57EBA8` (`L317238`), init `sub_57EC06` | `L623887` | `sub_A28F50(aItemThrowndart)` + `vtable+20(aItemThrowndart)` ở `y-20` → disk **`fx/Item/ThrownDart/`** | Thiếu |

#### 7.2.3. Nhóm Minimap, Party, Option, Slot, Tag & Tiện Ích `CGameStage`

- **`CGameMiniMapWnd`** (`1.344 B`, ctor `sub_7E36D6` @ `L823723`, kế thừa `CGameWnd` `sub_7E63BA`, tạo ở `CGameStage L623579` khi `v8==1`) & **`CMiniMapUI`** (`16 B`, ctor `sub_7DD0C7`, vẽ `(41, a3+41)` @ `L818115`): nạp **`aGameMinimapBac`** (`fx/Game/Minimap_backGround/`), **`aGameMinimapPoi`** (`fx/Game/Minimap_Point/`), **`aAntarcticMinim`** (`fx/Antarctic/MiniMap_Antarctic_BG/`). Godot: `game_minimap_wnd.gd` (`50` dòng), `minimap_ui.gd` (`36` dòng) chưa gắn path sprite thật.
- **`CGamePartyWnd`** (`16.236 B`, ctor `sub_7E3A0E` @ `L823895`, mảng 12×`1.288 B`, tạo ở `CGameStage L623585–623587` khi `v8==2`): kế thừa `CGameWnd`, nạp **`fx/RPG/RPG_Party*`** (`aRpgRpgPartybg1..3`, `aRpgRpgPartylin*`).
- **`CGameOptionDlg`** (ctor `sub_5DAF75`, vft `L393846/394056`): `aEtcDlgOptionBa` (**`fx/Etc/Dlg_Option_Back_Game/`**) + `aEtcDlgOption` (**`fx/Etc/Dlg_Option/`**) + `aGameOptionDial` = tên cửa sổ `CWnd` **`"Game Option Dialog"`** (`sub_A705CC`, không phải thư mục asset). Godot: `game_option_dlg.gd` (`38` dòng).
- **`CGameSlot` (`4.200 B`)**, **`CGameSlotAutoEmotion` (`4.272 B`)**, **`CGameSlotFanfare` (`4.232 B`)**, **`CGameSessionSlot` (`224 B`)**: liên kết chéo ma trận chuyên sâu **`game_slot_matrix.md`** (`L1–182`).
- **Tag:** `CGOGameId` (`vft L359678`), `CGOGuildTag` (`vft L142400`), `CGOUserTitleTag` (`vft L143425`), **`CGOIdTag`** (`vft 0x00C7C8C4`, `TD 0x00E4BD70`, ctor `sub_904045` / dtor `sub_9040EB` ở `ca_part2.c`, kế thừa `CGameObject`, nạp `Game/IconCoupleMatch`). Godot: `go_{game_id,id_tag,guild_tag,user_title_tag}.gd`.

| Helper Class | Ctor (`ca_part1.c`) | Gọi tại `CGameStage` | Vai Trò Ngắn |
| :--- | :--- | :--- | :--- |
| **`CItemBoxOwner`** | `sub_5C2415` (`L373389`) | `L633719` | Chủ sở hữu / interface hộp vật phẩm trên map |
| **`CGameMsgCache`** | `sub_6F4FD1` (`L613972`) | `L633734` | `TSingleton` (`dword_E608D0`) cache thông báo trận |
| **`CMapPublicValue`** | `sub_71C4DB` (`L646165`) | `L646165` *(singleton)* | `TSingleton` (`dword_E61014`) lưu biến dùng chung của map |
| **`CLagLogger`** | `sub_4E71E6` (`L189221`) | `L627266, 627274, 627282, 630358, 638270` | Bộ đo độ trễ / timestamp (`dword_E61048/E6104C`) |
| **`CSessionStage`** | `sub_690790` (`L530226`) | `L633717` | Base stage kế thừa `sub_687465` (`this[4770..4771]`) |
| **`CUser`** | `sub_6798C9` (`L512686`) | qua stage/session | Dữ liệu người chơi (avatar / các vector thuộc tính) |
| **`IEffectRegister`** | `sub_419E08` (`L19949`) | base của `CGameObject` | Interface đăng ký hiệu ứng (nhúng tại `this+8`) |
| **`IEventListener`** | `sub_482ACF` (`L104781`) | `L633722` | Interface nhận sự kiện (`this[1..3]`) |

**Phát hiện quan trọng về parity `Assets/` (Godot):**
- **Tất cả 10/10 file `Client/sim/hud/go_*_glyph*.gd`** dùng tên sprite giả `"Game/*Glyph"` không tồn tại trên đĩa; cần bind qua `ObjectTable` hoặc đường dẫn thật (`fx/Game/{Start,HurryUp,Draw,Lose,Perfect,Mission}/`, `fx/Bonus/BONUSSTAGE!!/`).
- **`CGOExpEffect` & `CGOCpEffect`** dùng chung sprite **`fx/Game/CoinEffImg/`** (`aGameCoineffimg`) rồi gắn tên logical `aItemExpeffect` / `aItemCpeffect` qua `vtable+20`.

### 7.3. Cụm 3: `CGOBomber` + Bomb / Item / Skill / Pet & Cách Dùng `Assets/`

Nguồn: `ca_part1.c`, `ca_part2.c`, `assets_compact.txt`, `bomber_tree_matrix.md` (`L1–164`) và `Client/sim/{bomb,bomber,skill,meta/pet}/`. Cây kế thừa `CGOBomber` (27 lớp factory), Painter's Order (`sub_5A700B`) và lớp `charte/` + `fx/` + `emote/` liên kết chéo sang **`bomber_tree_matrix.md`**.

#### 7.3.1. Nhóm `CGOEffect*` (5 Lớp Hiệu Ứng Monster Season 2 / Item)

| Class | Ctor / Dtor (`ca_part1.c`) | Cách Dùng `Assets/` (Key C++ → Disk thật) | Godot `Client/sim/` |
| :--- | :--- | :--- | :--- |
| **`CGOEffectBombExplosion`** | `sub_7DCD93` (`L817841`) | Kế thừa `sub_58D298`, nhận chuỗi sprite qua tham số `a2` (`sub_4027AD`; disk: `fx/MonsterSeason2/Effect_M_Explosion00..04/`) | `bomb/go_effect_bomb_explosion.gd` |
| **`CGOEffectHPRecover`** | `sub_7DCDD6` (`L817851`) | Kế thừa `sub_576189`, nạp `aMonster2ndEffe_8` → **`fx/MonsterSeason2/Effect_Recovery/`** | Thiếu file riêng |
| **`CGOEffectPowerUp`** | `sub_7DCE92` (`L817889`) | Kế thừa `sub_576189`, nạp `aMonster2ndEffe_9` → **`fx/MonsterSeason2/Effect_PowerUp/`** | Thiếu file riêng |
| **`CGOEffectEatItem`** | `sub_7DCE34` (`L817870`) | Kế thừa `sub_576189`, nạp `aItemDarkherore` (`"Item/DarkHeroRewardEffect"` → `ObjectTable id:521` → **`fx/Item/DarkEventRewardEffect/`**, `5` file) | Thiếu file riêng |
| **`CGOEffectShooting`** | `sub_7DC4B7` (`L817296`) | Kế thừa `sub_58D298` (`this[36]=a2`, `this[37]=a3`); vùng lân cận nạp `aMonster2ndEffe_6/7` → **`fx/MonsterSeason2/Effect_Shooting_{L,R}/`** | Thiếu file riêng |

#### 7.3.2. Nhóm Bomb, Item & Skill (`CGORPGBomber`, `CGOSkillContinueEffect`, 12 `CRPGSkill*`)

| Class | Ctor / Vftable (`ca_part1.c`) | Kế Thừa / Vai Trò | Godot `Client/sim/` |
| :--- | :--- | :--- | :--- |
| **`CBombDecoMan`** | `sub_58F7B6` (`L331502`) | Kế thừa `sub_A67870`; quản lý deco bom (gọi `sub_58F806`, tra `this[106]`) | `bomb/bomb_deco_man.gd` |
| **`CBombUseAble`** | `sub_758A27` (`L698888`) | Kế thừa `IGridBaseBombUseAbleObject`; wrapper ủy quyền `vtable+8/+16` cho `this[1]+8` | `bomb/bomb_use_able.gd` |
| **`CItemBagMapper`** | `sub_6315CE` (`L459203`), `vft L460520/855093` | Ánh xạ túi vật phẩm ↔ slot | Thiếu file riêng |
| **`CItemWnd`** | `sub_8113D6` (`L860248`) | Kế thừa `sub_A67870`, nhúng `sub_58EC45` (`+16`), `sub_5AB9A5` (`+1304`), `sub_907796`, tạo helper `40 B` (`sub_827DB4(8)`) | Thiếu file riêng |
| **`CComponentAddOnSkill`** | `sub_7C8271` (`L799284`), `vft L799286/799432` | AddOn kỹ năng cho mode `ISkillComponentInfoProvider` (`CRPG`, `CIamBoss`, `CSnowBear`) | `skill/component_addon_skill.gd` |
| **`CGORPGBomber`** | `vft L778291–778298` | Nhúng trực tiếp **`CGOSkillContinueEffect`** tại **`this+3182`** (`+12.728 B`, `L778306`) | qua `bomb/` & `skill/` |
| **`CGOSkillContinueEffect`** | `sub_7AF8B8` / `sub_7B1328` (`L778152–778182`) | Bind **`aRpgContinueski`** (**`fx/RPG/RPG_SkillContinueEffect/`**) + preload **10/10** icon skill `this[49..58]`: `SkillDirBomb`, `SkillCrossBomb`, `SkillNuclear`, `SkillFallingNuclear`, `SkillChargeDash`, `SkillBombMissile`, `SkillDodge`, `SkillDefenseUp`, `SkillPowerUp`, `SkillConfuse` (dưới **`fx/Item/`**) | **`skill/go_skill_continue_effect.gd` dùng sai `"Effect/SkillContinue"`** |
| **12 `CRPGSkill*`** | `L831890–832416` + `L872487` | `BigSnowBall`, `ChargeDash`, `Confuse`, `DefenseUp`, `Dodge`, `PowerUp` (`skill/`); `BombMissile`, `FallingNuclearBomb`, `NuclearBomb`, `RectNuclearBombBoss`, `ThrowNuclearBomb` (`bomb/`); **`CRPGSkillListDescDlg`** (`L872487`) | **11/12** đã port (thiếu **`CRPGSkillListDescDlg`**) |

*Ghi chú dữ liệu:* `fx/RPG/SkillTable`, `SnowBallSkillTable`, `ZzolmanSkillTable` nằm trong nhóm `unknown/unsupported` của `_report.json` (cần JSON giải mã trong `data/`).

#### 7.3.3. Nhóm Pet (Owner / UI ở `ca_part1.c`; AI / FX / UI ở `ca_part2.c`)

| Phân Nhóm | Class & Vị Trí C++ | Cách Dùng `Assets/` (Key C++ → Disk thật) | Godot `Client/sim/meta/pet/` |
| :--- | :--- | :--- | :--- |
| **Owner** (`ca_part1.c`) | **`CPetOwnerPlayer`** (`sub_4C6E8C`, `L163342`), **`CPetOwnerSquareNpc`** (`sub_4C6E20`, `L163219`) | Quản lý pet của người chơi / NPC quảng trường | `pet_owner_player.gd` *(thiếu `pet_owner_square_npc.gd`)* |
| **UI Túi** (`ca_part1.c`) | **`CPetBagDialog`** (`sub_4EA8BE`, `L191967/192038`) | `aDialogDlgPetca` → **`fx/Dialog/Dlg_Petcarrier/`** (+ `aPetBagDialog`) | `pet_bag_dialog.gd` |
| **AI** (`ca_part2.c`) | **`CPetAI`** (`sub_95C229`, `L232537`), **`CPetAIFollowOwner`** (`sub_95C89E`, `L232971`), **`CPetAIRoaming`** (`sub_95C3E5`, `L232682`) | Không nạp sprite trực tiếp (tách khỏi `CAIPlayer` trận đấu) | `pet_ai.gd`, `pet_ai_follow_owner.gd`, `pet_ai_roaming.gd` |
| **Effect / UI** (`ca_part2.c`) | **`CPetSaveEffectOnOwner`** (`sub_95D11F`), **`CPetSaveEffectOnPet`** (`sub_95D402`), **`CPetShieldEffect`** (`sub_95D1B6`), **`CPetTrailEffect`** (`sub_95D07A`), **`CPetTrailEffectSP`** (`sub_95D3AC`), **`CPetHelper`** (`sub_9CD2D2`), **`CPetWnd`** (`sub_95D76C`) | `aPetPetEffectsa` → **`fx/Pet/Pet_EffectSave/`**, `aPetPetEffectsh` → **`fx/Pet/Pet_EffectMiniShieldFlash/`** (+ `fx/Pet/Pet_EffectFluster/`, `fx/Pet/Pet001_*`) | Đủ 7 file tương ứng trong `meta/pet/` |

### 7.4. Cụm 4: 42 `CMapAction*` + 14 UI `CMon2*` + `CEffectMan` / Chat / Quest & Cách Dùng `Assets/`

Nguồn: `ca_part1.c`, `ca_part2.c`, `assets_compact.txt` và `Client/sim/` + `Client/view/`.

#### 7.4.1. Toàn Bộ 42 `CMapAction*` (`40` ở `ca_part1.c` + `2` ở `ca_part2.c`)

* **Parity Godot:** **42/42** đã có file tương ứng trong `Client/sim/system/map_action*.gd`.

| Nhóm | SL | Các Lớp `CMapAction*` (`ca_part1.c` / `ca_part2.c`) | Key XML / Cơ Chế `Assets/` Đã Xác Minh |
| :--- | :---: | :--- | :--- |
| **Gốc / Square / Lobby** | `4` | `CMapAction` (`L819969`), `LobbySquareDefault` (`L159961`), `SquareDefault` (`p2 L35054`), `SquareInit` (`p2 L36041`) | Lớp cha + action khởi tạo/mặc định quảng trường |
| **Âm thanh (BGM/MP3/Wave)** | `3` | `ChageBGM` (`L717698`), `Mp3` (`L693482`), `Wave` (`L693633`) | `ChageBGM` đọc `aBgm` → **`dword_E6083C::sub_673244`**; `Mp3` → **`sub_67371F`**; `Wave` → **`sub_675048`** (`fx/MP3/`, `fx/Wave/`) |
| **Hiệu ứng / UI / Thông báo** | `4` | `ShowEffect` (`L722463`), `CreateEffectArea` (`L718124`), `EventMessage` (`L719715`), `Say` (`L722306`) | `ShowEffect`: `aCode_0`, `aZzmanhurryup`, `aZzmanluccishow`; `CreateEffectArea`: `aEffect`, `aAbsolutepos`, `aDuration`, `aOptionpos`; `EventMessage`: **`aBgname`**, **`aIconname`**, `aBgalpha`, `aFonttype`, `aLineheight` |
| **Tạo / Phá vật thể & Item** | `6` | `CreateCollidingObj` (`L717772`), `CreateScriptObj` (`L718950`), `DestroyBox` (`L719282`), `DropItem` (`L719406`), `Item` (`L693449`), `Airplane` (`L693240`) | `CreateCollidingObj`: `aFire01/02`, `aDamage`, `aDuration`; `CreateScriptObj`: `aClass_0`, `aBosspos`, `aFirstmondie`, `aScript`; `DropItem`: `aTablename`, `aDropitemcount`, `aRadius`, `aLinkairplaneev` |
| **Bom / Tấn công** | `4` | `Bomb` (`L693308`), `Attack` (`L716202`), `MissileAttack` (`L718423`), `SpecialAttack` (`L723546`) | `MissileAttack`: `aAccel`, `aAngle`, `aCircleradius*`, `aCircleangle*` |
| **Di chuyển / Trạng thái / Anim / Pattern** | `9` | `Move` (`L720294`), `Teleport` (`L723766`), `Turn` (`L724721`), `Wait` (`L724786`), `State` (`L693533`), `ObjAnim` (`L720624`), `ObjState` (`L721330`), `Pattern` (`L721711`), `OrderScript` (`L721592`) | `Move`: `aAbsolute*`, `aDirection`, `aPosx_0`; `Teleport`: `aFixedpos`/`aRandompos`/`aRandomarea`; `ObjAnim`: `aAnitype`, `aAngry_0`, `aAttack*`; `ObjState`: `aAnger`, `aCollision{base,bomb,flame}`; `Pattern`: `aAvoid`, `aChase`, `aDefense*` |
| **Map / Khu vực / Trigger** | `4` | `Ground` (`L693349`), `TileControl` (`L724128`), `SetGameArea` (`L722380`), `TriggerOption` (`L724323`) | `TileControl`: `aTiletype`, `aState_0`, `aStatic_1`, `aRepeat`; `TriggerOption`: `aTrigger`, `aTriggerinterva`, `aRectangle`/`aStraight` |
| **Rabbit Catch (6)** | `6` | `RabbitAppear`, `RabbitCreate`, `RabbitDisappear`, `RabbitSuicide`, `RabbitTransfer`, `RabbitWait` (`L731722–732266`) | `aObjclass`, `aAllowdelay` |
| **Wriggle (2)** | `2` | `WrigglePattern` (`L769093`), `WriggleState` (`L769551`) | `aAvoid`, `aChase`, `aDuration`, `aEvent_1`, `aUserdist` |

#### 7.4.2. Toàn Bộ 14 UI `CMon2*` *(đính chính: có `14`, không phải `15`)*

Xác nhận trên cả `ca_part1.c` lẫn `ca_part2.c` — tất cả **14/14** đều nằm ở `ca_part1.c` (`L237971–242315` + `CMon2SeasonPortraitWnd` @ `L826559`):
* **13 component UI kết quả/bảng điểm:** `AvartarComponentUI`, `BonusTextureComponentUI`, `LucciBoxComponentUI`, `OtherExpComponentUI`, `PetComponentUI`, `PlayerNameComponentUI`, `RankTextureComponentUI`, `SelfExpComponentUI`, `SelfNumberComponentUI`, `SelfPlayerNameComponentUI`, `SimpleNumberComponentUI`, `SimpleTextComponentUI`, `SimpleTextureComponentUI`.
* **1 cửa sổ chân dung:** `CMon2SeasonPortraitWnd` (`sub_7E6EF8`, `L826559`).
* **Cách dùng `Assets/`:** `aMonsterseason2_2` (`0x00C29398`) → **`fx/MonsterSeason2/UI_Mon2Result_BG0/`** (`CMonSeason2ResultDlg::sub_524976`); `aGameresultrewa` (`0x00C29384`) = tên cửa sổ `CWnd` **`"GameResultRewardDlg"`** (`sub_A705CC`, không phải thư mục asset).
* **Godot parity:** **0/14** file `mon2*` tồn tại trong `Client/sim/` lẫn `Client/view/`.

#### 7.4.3. `CEffectMan` / `Chat` / `Quest`

| Class | Ctor / Vft (`ca_part1.c`) | Cơ Chế & `Assets/` | Godot `Client/sim/` |
| :--- | :--- | :--- | :--- |
| **`CEffectMan`** | `sub_6E170D` (`L594927`) | `TSingleton`, giữ **3** pool `CEffectEntryList` tại `+44, +64, +84` + `sub_6E15AA` tại `+4` | `system/effect_man.gd` |
| **`CEffectArea`** | `vft L313108/313943` | Kiểm vùng va chạm / hiệu ứng (`sub_6DB298(a2, this+32)`) | `system/map_action_create_effect_area.gd` |
| **`CEffectEntryList`** | `sub_6E1357` (`L594633`) | Danh sách entry effect nhúng trong `CEffectMan` | **Thiếu** file riêng |
| **`CChatCommand`** | `sub_67B33D` (`L514035`) | `TSingleton`, xử lý lệnh chat (`/`) | `meta/social/chat_command.gd` |
| **`CChatIgnoreDlg`** | `vft L438784/438828` | `aLobbyDlgLbIgno` → **`fx/Lobby/Dlg_LB_IgnoreList/`** (+ `fx/Etc/Dlg_IgnoreList-Bt_Ok/`, `aChatIgnoreDial` = tên cửa sổ `CWnd` **`"Chat ignore Dialog"`**) | `meta/social/chat_ignore_dlg.gd` |
| **`CQuestWnd`** | `vft L864495/864504` | Kế thừa `sub_667B9D(100,100,40,2,2,20,11,0,10,1)` | `meta/quest/quest_wnd.gd` |
| **`CQuestAttachWnd`** | `vft L195083/195134` | Cửa sổ gắn nhiệm vụ | **Thiếu** file riêng |
| **`CQuestDialog`** | `vft L423124/423185` | `aMyinfoMpQuest` → **`fx/MyInfo/MP_Quest/`** (+ `aQuestDialog`) | `meta/quest/quest_dialog.gd` |

