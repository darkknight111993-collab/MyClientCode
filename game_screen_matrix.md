# Ma Trận Reverse-Engineering: Màn Hình Game (`CGameStage` / `CGameContext` / `CPlayMap` / `CMapScript` / `CMapAction`) & Liên Kết Map ↔ Tile ↔ Bomber ↔ Bom

> **Nguồn đối chiếu:** `ca_part1.c`, `ca_part2.c`, và Godot `Client/` (`Client/sim/game_stage.gd`, `Client/sim/hud/game_context.gd`, `Client/sim/hud/game_play_map.gd`, `Client/sim/hud/game_wnd.gd`, `Client/sim/tile_grid.gd`, `Client/sim/runtime/match_controller.gd`, `Client/view/runtime/game_stage_view.gd`, `Client/view/stage/game/game_stage_hud_view.gd`, `Client/sim/system/dynamic_map_man.gd`, `Client/sim/system/map_action*.gd`, `Client/sim/meta/lobby/map_script_square.gd`).
> **Nguyên tắc:** Mọi số lượng class, địa chỉ hàm C, dòng mã, offset bộ nhớ, kích thước cấp phát và tên file Godot đều được kiểm chứng trực tiếp. Các phần thiếu dữ liệu `.data`/`.rdata` hoặc chưa rõ caller/mapping được gắn rõ **`unknown`**.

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
| **Pha 1 (`sub_71A9EC`)**<br>`ca_part1.c:644754-644885` | `dword_E60884` → `sub_8E9BF6(0..15)` | **16 slot người chơi** (`580 * i + this[121] + 124`, `ca_part2.c:136495`) | Mảng tạm `v25[16]` truyền vào `vtable+588(map_id, v25)` |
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
| **Hiển thị kết quả & phần thưởng (thường)** | `CGameStage::sub_719C5D` (`L644054-644101`, gọi tại `L645844`) → `sub_7190C6` (`L643385`) | Khi `sub_6E2007(CGameContext*) != 0`: `this[5394]` (`+21576`, `58.040 B`, `sub_6F987B`, vftable `off_C54B6C` — **tên class gốc: `unknown`**, nạp `aGamePatresultd`, `aGameResultimg`, `aGameZombieimg`, `aGameResultimg2`, `aGameWriggleres`, `aGameLadderresu`, `aGameResultinfo`) gọi `sub_7190C6` để tạo các dialog: **`CGameResultRewardDlg`** (`this[5395]`, `+21580`, `8.396 B`, `sub_6FEB99` @ `L621391`, cấp phát `L643723-643737`, update `sub_6FCC69`), **`CLuckyCardSelectDlg`** (`this[5561]`, `+22244`, `4.144 B`, `sub_5E905B`, update `sub_5E99FE`), **`CMonSeason2ResultDlg`** (`this[5396]`, `+21584`, `340 B`, `sub_524976` @ `L241264`, `TSingleton<CMonSeason2ResultDlg>`; nhánh khác cấp phát `3.616 B` qua `sub_603A29`, vftable `off_C3E88C` — **tên class gốc: `unknown`**). Các dialog khác theo mode trong binary: `CDlgAIBattleResult`, `CDlgAntarcticResult`, `CGOSuperFighterResult`, `CWinningResultDlg`, `IMon2ResultUI`. | `Client/view/stage/result/game_result_dlg_view.gd` (`CGameResultRewardDlg`, `CDlgAIBattleResult`, `CDlgAntarcticResult`, `CGOSuperFighterResult`) + `Client/view/social/minigame_care_dlg_view.gd` (`CLuckyCardSelectDlg`) |
| **Thoát về phòng / sảnh** | `CGameStage::sub_708FFE` (`ca_part1.c:630136-630167`) | Chuyển stage (`20` nếu `sub_8DB058()` else `11`) và đặt `this[5343] = 1` để ngắt vòng lặp tick. | `Client/sim/stage.gd` (`next_stage_id`) |
| **Component & Script chế độ boss / nhiều màn** | **`CStageClearComponent`** (`L695843`, RTTI-cast tại `sub_7190C6` `L643878`), **`CMonSeason2Component`** (`L816233`), **`CMonsterComponent`** (`L782285`), **`CIamBossComponent`** (`L137952`), **`CMapScriptStageClear`** (`L695388`) | Cả `CStageClearComponent` (`L696904`) và `CMonSeason2Component` (`L816415`) đều RTTI-cast `CMapScript` sang **`CMapScriptStageClear`** để nạp kịch bản stage (`aClientdataStag` / `aClientdataStag_0`). `CGameStage::sub_70C5DC` (`L633340-633408`) hoán đổi danh sách `CComponent*` active (`this[5413]`) với danh sách lưu (`this[5404]`). | `Client/sim/modes/` |
| **Tự qua màn & nạp màn mới (gói `571` / `572`)** | `case 571` (`L645597`) → **`sub_71ADEC`** (`L644919-645090`) → **`sub_71AD24`** (`L644888-644916`) → **`sub_71A9EC(this, 1)`** + `vtable+620(this, 1)` + gói `140`; `case 572` (`L645600`) → **`sub_709D5E`** (`L630895`) | `sub_71ADEC` đọc thông số màn mới (`v33`, `v34`, `v35`, `v39`, `this[4887]`), đóng/hủy `this[5395]` (`CGameResultRewardDlg`), gọi `vtable+140` trên `this[5396]`, đóng `this[5561]` (`CLuckyCardSelectDlg`). Khi **`v33 == 2`**: reset 16 slot (`sub_8E9BF6(i)`) và gọi `sub_71AD24` ngay trong cùng `CGameStage` (dọn qua `sub_70319B` + `sub_70D514(this, 1)`, bật `this+22280 = 1`, `this+22281 = 1`, reset `this+19700 = 0`, gọi `sub_71A9EC(this, 1)` + `vtable+620(this, 1)`, gửi gói `140`). Khi nhận `case 572`, `sub_709D5E` bật lại `this+19700 = 1` và đồng bộ lượt chơi mới. | `Client/sim/stage.gd` (`next_stage_id`); logic server `571/572` & `vtable+620` chưa rõ đầy đủ |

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
| **Thực thể bay (`off_C3601C` / `off_C36014`)** | **`380 B`** (`sub_A67890(380)`), kế thừa `CGameObject` (`sub_58D298`), **RTTI gốc: `unknown`**. Ctor `sub_5B6C51` (`L363349`), Init `sub_5B6DD9` (`L363408`), Tick `sub_5B69AA` (`L363216`), Draw `sub_5B6714` (`L363053`), Dtor `sub_5B6D27` (`L363384`), StopSFX `sub_5B66BE` (`L363037`) | Lưu trong list `CPlayMap + 1962032` (`dword +490508`). Phân biệt qua `this[94] = a2` (`0` = máy bay thường, `1` = xe trượt tuyết Santa). | **Chưa port** — `map_action_airplane.gd` chỉ là stub `3000 ms` |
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
| **4** | `Client/sim/system/map_action_airplane.gd:1-36` | **Port sai hành vi `CMapActionAirplane`:** stub `flight_duration_ms = 3000`, `start_tile`/`end_tile`/`dropped_bombs` | Thực tế `CMapActionAirplane::sub_752A70` (`ca_part1.c:693277-693282`) không tự bay 3000 ms mà chỉ gọi `CGameStage::sub_70EADB(this[7])` gửi packet `141`; quỹ đạo `8 px/tick`, rơi từ `-119 px`, và SFX `70/71/110` thuộc thực thể `380 B` (`off_C3601C`). |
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
| **Tile chặn nhảy vào** | `CGOBomber::sub_598B26` (`StartSpringJump`, `L340665-340718`), `sub_4A348A` (`L132836-132844`) | Mảng `0x94E3C4` (`sub_72985E`/`sub_7298E9`) chặn cả ô xuất phát lẫn đường/ô đáp ở cả `StartSpringJump` (`L340673, 340680`) và `sub_4A348A` (`L132836, 132839`). Nhảy tối đa `3` ô (`v20 <= 3`); bị chặn thêm bởi `!sub_726BBD`, `sub_72C18E(..., 1, 0/1)`, `sub_7292F3`, `sub_71FBFD`, hoặc `!sub_5C0EE2(dir)`. *(Không có caller trực tiếp tới `sub_7298E9` trong `ca_part1.c`/`ca_part2.c` → nguồn ghi `0x94E3C4` vẫn **`unknown`**.)* | `Client/sim/bomber/go_bomber.gd` (`start_spring_jump`) |
| **Đĩa bay (`CGOShip`) bay qua** | `CGOShip` (`0x005BC4E0`, `sub_5BC88E` `L368431-368432`), `sub_72C18E` (`L660870`), `sub_72A864` (`L659565`) | `*(int*)(shipAttr + 96) == 2` gán vào `this+168` (`move_type == 2`). Tham số **`a5`** (`vtable+392` tại `L334453, 339147, 809509`) là cờ **đang bay (`IsFlying`)** — được kiểm chứng qua `sub_59DA6F` (`L343903`, đang bay không đá bom), `L364212` (bỏ qua va chạm mặt đất) và `L654884` (`a6 \|\| !(*v15+392)`). Khi `a5 == 1` (`L660876-660880`, cũng dùng cứng ở `L56274-75, 132840, 313851, 315866, 717828, 804995-96`): chỉ chặn `0x8F4944`, `0x93059C` và `sub_72C076`, **bỏ qua** bom (`0x98A020`) và `0x9C5C78`. *(Thân slot `vtable+392` vẫn cần `.rdata` IDA.)* | `Client/sim/entity/go_ship.gd`, `ship_attr.gd` (`fly_over_boxes`), `active_item_man.gd:288` |
| **Tile kích nổ bom** | `CPlayMap::sub_72964B` (`L658513`), `sub_7299A8` (`L658714`), `sub_58F806` (`L331541`), `sub_58F957` (`L331560`) | **(1) Ghim/gai tĩnh** (`0x9F796C`): bit `0x10` = tâm (`-1`), `0x04/0x08/0x01/0x02` = hướng `0/1/2/3`. `sub_58F806` OR với `sub_729A24` & `sub_729009` (`this[1219]` → `sub_71C8AD`). Bom trượt gặp ghim hướng (`L332957, 369859, 625164`) nổ ngay. Bitmask tĩnh, không có bộ đếm tự đâm người. **(2) Đinh bẫy mặt đất** (`Item/PushpinGround`): `sub_58F957` check `CGOTileGround` (`this+1265`) có `sub_5BFE13 == 4` → xóa đinh & nổ bom ngay (`L332994-333006`, `L369583-369588`). *(Ghi chú: `sub_726F76` cho `Tile33_*` được kiểm tra trong va chạm di chuyển tại `L62793-62825` với điều kiện `this[384] != 14`, chưa thấy kích nổ bom; `Tile17/18/19/22` vẫn **`unknown`**.)* | `tile_grid.gd` (`has_cell_pin_dir`), `match_controller.gd:5512-5553` (`_consume_pushpin_trap_at_cell`, `_trigger_bomb_if_on_center_pin`) |
| **Tile nổ đồng loạt / dây chuyền** | `CGOBombDomino` (`0x00875FE9`, `ca_part2.c:34814`), `CBombOwnerDomino` (`0x008742DF`), `CDominoMan` (`0x00875E27`), `CDominoText` (`0x00875F6F`), `sub_72AFC1` (`L659966-660105`), `CMapActionBomb` (`0x00752B44`, `L693308`) | Không tìm thấy class `CGOTile*` riêng nào xử lý "nổ đồng loạt toàn map" trong client C → **`unknown`**. Nổ dây chuyền đã xác nhận gồm: bom Domino ở **Square mode** (`Square/DominoSenser%02d`, `aSquareSqDomino`), lan truyền vùng nguy hiểm `sub_72AFC1` (`0xA5B364`), và script tạo bom `CMapActionBomb` (`sub_71751A`). | `Client/sim/bomb/go_bomb_domino.gd`, `bomb_owner_domino.gd`, `map_action_bomb.gd` |

- **Hiệu chỉnh / ghi chú phát hiện cũ:**
  - *Đã đính chính:* Khi rà `sub_5BF5BD` (`L370931`), `sub_729573` thực chất giảm refcount **bom chiếm ô `0x98A020`** và xóa mã **`0xA335C4`** (như Bảng 3.3), **không phải** cờ "tile phá được" (cờ phá được là **`0x96C1F4`**).
  - *Đã đính chính (đã giải):* `ca_class_registry_traced.json` gắn `CGOTileBox*` về `0x00977FFB`, trong khi `ca_part1.c` xác nhận qua RTTI cast (`L359523, L658357`) rằng hộp phá tại chỗ `sub_5BF25F` (`244 B`, `off_C36C04` / `off_C36BF8`) chính là **`CGOTileFixedBox`**.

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

---

## 6. Trạng Thái Các Mục `unknown` (Sau Khi Giải)

| ID | Thành Phần | Trạng Thái | Kết Quả / Cách Kiểm Chứng Tiếp |
| :--- | :--- | :---: | :--- |
| **`game_unknown_01`** | `CPlayMap::sub_72BD92` (`ca_part1.c:660699`) | **`unknown`** | Vẫn không có caller văn bản trực tiếp trong cả `ca_part1.c` lẫn `ca_part2.c` (`func_index.json`: `L660699-660832`); nhiều khả năng gọi gián tiếp qua vtable/con trỏ hàm. Cần tra xref `0x72BD92` trong `ca_unpacked.exe.i64`. |
| **`game_unknown_02`** | `aTutorialscript` (`case 3` trong `sub_72BD92`) | **Resolved** | Cụm 8 factory `sub_7DFB3C..sub_7DFCCB` (`L820321-820422`, cách đều `+0x39 B`) không có factory cho ID `3`. `CTutorialComponent` (mode `15`, `L760004-760079`) gắn thẳng `CGridMan` (`76 B`, `sub_799BB2`) vào `CPlayMap*` qua `sub_799929`. |
| **`game_unknown_03`** | 13 mảng lưới `101×101` `CPlayMap` (`0x8F4944..0xA5B364`) | **Resolved** | Đã giải vai trò thực tế của **toàn bộ 13 mảng** (`11×12 B + 1×8 B + 1×16 B`) từ caller C++ và chuỗi `Tile33_*` tại `ca_part2.c:545800-545921` (chi tiết ở Bảng 3.3). |
| **`game_unknown_04`** | Godot `MatchController ↔ DynamicMapMan / MapAction` | **Resolved** | Đã xác nhận `MatchController.step_tick` (`L1193-1194`) và `StageRouter` (`L163-164`) gọi `ctx.dynamic_map_man.step(GameObject.TICK_MS)` (test `test_special_tiles.gd:383-389`). Còn thiếu parser XML `sub_72BD92` + 8 `CMapScript*` ngoài `MapScriptSquare`. |
| **`game_unknown_05`** | `Client/Assets/` | **`unknown`** | Kiểm tra trực tiếp `Client/` chỉ có `.godot, data, docs, fonts, scenes, sim, specs, tests, tools, view` (không có `Client/Assets/`), nên bỏ qua kiểm chứng pixel/offset thực tế cho tới khi mount `Client/Assets/`. |
| **`game_unknown_06`** | Đích `vtable+620` / slot `sub_718AC8` & tên RTTI gốc của `off_C54B6C` / `off_C3E88C` | **`unknown`** *(đã thu hẹp)* | **(1) `off_C3E88C`** (`3.616 B`, `sub_603A29`, `L424714`): đã xác nhận là **`TSingleton` dialog kết quả chế độ RPG** (`dword_E6402C`, nhánh `sub_6F5EB4()[2] == 1`, component `17`, RTTI-cast `CGameQuestWnd`, nạp `fx/RPG/RPG_ResultDlg/*`, `aRpggameresultq`, `aRpgresultwinit*`) — chỉ còn thiếu tên RTTI gốc. **(2) `off_C54B6C`** (`58.040 B`, `sub_6F987B`, `L617490`): không kế thừa `CDialog` (`sub_A704A1`) mà kế thừa `sub_6F5DC6` → `sub_97B4C6()`, nạp `fx/Game/PatResultDlg*`, `fx/Game/ResultInfoBar`, `fx/Game/WriggleResult*` — chỉ còn thiếu tên RTTI gốc. **(3) `CGameStage::vtable+620`**: đã thấy **7 chỗ gọi** (`L630819, 631057, 631099, 631842, 634711, 634906, 644906`), toàn bộ thuộc luồng bắt đầu / chuyển `CGameContext` (`this[5409..5410]` tại `L634707-634725`) / reset stage. **(4) `sub_718AC8`**: ngoài định nghĩa (`L643010`), chỉ có 1 caller trực tiếp tại `CHiddenCatchGameStage::sub_47CE10` (`L100700`). Để chốt địa chỉ thân `vtable+620` và slot của `sub_718AC8` cần bảng `.rdata` vftable trong `ca_unpacked.exe.i64`. |
| **`game_unknown_07`** | Nguồn ghi vào `CPlayMap::dword_8F4848` & ý nghĩa 4 cờ `sub_7C0D17` (`CComponentAddOnRevival`) | **Resolved** | **(1) `dword_8F4848`:** XML parser **`CPlayMap::sub_73022F`** (`L664409-664562`) đọc `aMapscriptoptio` → `aStartingpoint` (`"%u,%u"`, slot `0..15`, resize qua `sub_72F8B2`); fallback **`sub_731B80`** (`L665837-665849`, gọi tại `L82482`); xóa bởi `sub_72FDCE` (`L664209`). **(2) 4 cờ `sub_7C0D17(a2,a3,a4,a5)`:** `a2→this[6]` (`L792820`, `!=0` gọi trực tiếp `bomber->vtable+444` khi nhận gói hồi sinh, `==0` qua `sub_8B37A2+sub_5B86F8`); `a3→this[7]` (`L792230`, kiểm tra `!sub_6791BB \|\| sub_6791C6` cho item loại `49`); `a4→this[8]` (`L792250`, cho phép item cứu đồng đội loại `47`); `a5→this[9]` (`L792223`, khớp `item_attr+184` cho item loại `49`). |
| **`game_unknown_08`** | Tên RTTI gốc của `off_C3601C`/`off_C36014` (`380 B`) & tỷ lệ server-side `CAirPlaneEvent` *(hằng `L628445/628450` **đã giải**)* | **`unknown`** *(đã thu hẹp 1/3)* | **(1) ĐÃ GIẢI `ca_part1.c:628445/628450` (`case 196` → `sub_707101`):** `-24 * v7` là **`1000 * v7`** (`0x3E8` bị cắt thành byte có dấu `0xE8 = -24`) do Hex-Rays gõ nhầm tham số `a2` của `sub_44AD23` thành `char` (`L60570`), trong khi thân hàm mã hóa đủ **4 byte** (`v14 = 4` @ `L60603`); cùng lỗi kiểu xuất hiện ở `sub_9B4C20` (`ca_part2.c:304954`). Nghĩa là `this+4919`/`this+4922` đổi **giây → ms** nếu `< 1000`. **(2) Còn `unknown` — RTTI `off_C3601C`/`off_C36014`:** đã quét toàn bộ 1.684 class trong `/tmp/ca_class_registry_traced.json` (khoảng giữa `CGOItem` `0x005B6003` và `CGOPet` `0x005BAA22` không có mục `0x005B6C51`) → cần `.rdata`/IDA `ca_unpacked.exe.i64`. **(3) Còn `unknown` — server-side:** công thức xác suất/pool item `CAirPlaneEvent::this[46]` và logic phát gói `192/193/196/539` không có trong binary client. |
| **`game_unknown_09`** | Nguồn ghi `0x94E3C4` (`sub_7298E9`), thân slot `vtable+392`, & tile nổ đồng loạt / `Tile17-22, Tile33_*` *(**đã giải 2/4**)* | **`unknown`** *(đã thu hẹp 2/4)* | **(1) ĐÃ GIẢI — RTTI `sub_5BF25F`:** chính là **`CGOTileFixedBox`** (`RTTI Type Descriptor` tại `ca_part1.c:359523` & `658357` trong `sub_7292F3`, `sub_5BEDDF == 2`; tên `CGOTileBox` trần 0 hit). **(2) ĐÃ GIẢI — vai trò `a5` (`vtable+392`) trong `sub_72C18E`:** là cờ **`IsFlying`** (kiểm chứng qua `sub_59DA6F` `L343903` không đá bom, `L364212` bỏ va chạm đất, `L654884` `a6 \|\| !(*v15+392)`, và 6 chỗ gọi cứng `a5=1` ở `L56274-75, 132840, 313851, 315866, 717828, 804995-96`); còn thiếu địa chỉ thân hàm slot `vtable+392` trong `.rdata`. **(3) ĐÃ THU HẸP — `Tile33_*`:** `sub_726F76` được check va chạm di chuyển ở `L62793-62825` (`this[384] != 14`), không thấy kích nổ bom. **(4) Còn `unknown`:** `sub_7298E9` (ghi `0x94E3C4`, check ở cả `StartSpringJump` `L340673/340680` & `sub_4A348A` `L132836/132839`) có **0 caller văn bản** trong `ca_part1.c`/`ca_part2.c` → cần xref IDA; không có class `CGOTile*` nổ đồng loạt toàn map trong client C (cùng `Tile17/18/19/22` → cần server/XML map). |
