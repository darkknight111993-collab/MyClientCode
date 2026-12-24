# Ma Trận Reverse-Engineering & Kiểm Định Port: Lõi AI (`Client/sim/ai/` + `CGridMan` + `CAIGoalBomb`)

> **Nguồn đối chiếu trực tiếp:** `ca_part1.c`, `ca_part2.c`, `func_index.json`, `assets_compact.txt`, `game_screen_matrix.md` (`game_unknown_11`, `game_unknown_15`, mục 4.7), và toàn bộ **44 file** trong `Client/sim/ai/` + **2 file lõi AI nằm ngoài thư mục** (`Client/sim/bomb/ai_goal_bomb.gd`, `Client/sim/system/grid_man.gd`).
> **Nguyên tắc:** Mọi địa chỉ `sub_*`, dòng mã, kích thước cấp phát (`sub_9DBE57`), ID goal, bảng khả năng `CAIBattleAbility`, và kết luận đúng/lệch đều đối chiếu trực tiếp từ mã C decompile & mã GDScript thực tế. Mọi phần không xác định được từ `ca_part*.c` (`.rdata` chưa dump, vtable slot chưa đối chiếu IDB, logic phía server) đều ghi rõ **`UNKNOWN`**, tuyệt đối không suy diễn.

---

## 1. Kết Luận Tổng Quan: `Client/sim/ai/` Đã Port Đúng Chưa?

**CHƯA ĐÚNG — Phần lớn lõi AI trong `Client/sim/ai/` hiện là bản viết lại bằng heuristic tự chế, KHÔNG phải port 1:1 từ C++ gốc (`ca_unpacked.exe`).**

| Nhóm đánh giá | Số file (`sim/ai/` = 44) | Chi tiết ngắn |
| :--- | :---: | :--- |
| **`MATCH` (Khớp 1:1 C++)** | **0 / 44** | Chưa có file nào trong `Client/sim/ai/` khớp 100% logic + địa chỉ C++. |
| **`PARTIAL` (Khớp một phần dữ liệu/hằng số)** | **3 / 44** *(+1 ngoài thư mục)* | `i_ai_able_object.gd` (đúng hằng bitmask & chuỗi tick `game_unknown_11`, nhưng thiếu ~35+ vtable slot), `ai_battle_util.gd` (đúng bảng mùa/stat/event NPC từ `sub_96F4AE`/`sub_96D11F`/`sub_970EBC`, nhưng sai hàm & `build_danger_map`), `ai_battle_npc_selector.gd` (đúng roster 12 NPC, nhưng sai bản chất lớp UI widget). Ngoài thư mục: `Client/sim/bomb/ai_goal_bomb.gd` khớp sát `CAIGoalBomb` nhất nhưng nằm sai chỗ & chưa nối vào `AIGoalThink`. |
| **`MISMATCH / REWRITTEN` (Viết lại / tự chế / sai kiến trúc)** | **39 / 44** | `AIPlayer`, `AIBattlePlayer`, `AIBattleComponent`, `AIBattleAbility`, `AIMonsterAdapter`, `TutorialPlayer` (6), `AIGoal*` (16 file gồm base + composite + think + 13 goal con), `AIGoal*Evaluator` (6 file gồm base + 5 evaluator), `AIBattleClientUtil`, `CmdStageAIBattleSeason2LevelUp`, `DlgAIBattleResult`, `GOAIBattleDisplay`, 5 `GOAIBattleHurrah*/Start*`, `MapSelectAIBattleStrategy`, `PrepareStrategyAIBattle` (11). |
| **`WRONG_CLASS` (Nhầm hẳn lớp C++)** | **1 / 44** | `ai_basic_collider.gd` (`CAIBasicCollider` trong C++ là inner class `CNpcCollideStrategyFactory::CreateForAIBasicMon::CAIBasicCollider` cho va chạm quái `CGOAINpcBasicMon`, **không phải** TileGrid pathfinding collider). |
| **`DEAD / DISABLED_IN_CLIENT` (Tắt ở client, tự bịa ở Godot)** | **1 / 44** | `ai_battle_balancer.gd` (`CAIBattleBalancer`: `sub_78039F()` luôn trả `0` & `sub_782581()` là no-op trong `ca_unpacked.exe`; Godot tự bịa cơ chế chuỗi thắng/thua 2 trận). |

### 7 Lỗi Sai Hệ Thống Lớn Nhất Cần Khắc Phục
1. **Gắn nhầm `@orig_method` trên toàn bộ thư mục**: Hầu hết file lấy 2 hàm chứa `&ClassName::vftable` (vốn là **constructor + destructor**), rồi gán nhãn hàm thứ 2 thành `::Process`, `::CalculateDesirability`, `::Update`, `::InitBattle`, `::AdjustAfterMatch`, `::OnKillEnemy`, `::UpdateTarget`, `::ShowStageBanner`, `::StartHurrah`, `::PlayIntro`, `::SelectMap`, `::Prepare`, `::Execute`.
2. **Đảo ngược mã trạng thái `CAIGoal` (`this[3]`)**:
   - **C++ (`sub_789CE3` @ `ca_part1.c:741429–741465`)**: `0 = INACTIVE`, `1 = ACTIVE`, **`2 = FAILED`**, **`3 = COMPLETED`**.
   - **Godot (`Client/sim/ai/ai_goal.gd:6–9`)**: `STATUS_COMPLETED = 2`, `STATUS_FAILED = 3` (**bị đảo ngược!**) — và mâu thuẫn trực tiếp với `Client/sim/bomb/ai_goal_bomb.gd:9` (`STATUS_COMPLETED = 3`).
3. **Sai 12/14 Goal Type ID & sai lớp cha của 4 Goal**:
   - **C++ (`sub_7888EE` / `sub_789C68`)**: `1=Think`, `2=Fight`, `3=GetItem`, `4=BlockBreak`, `5=Escape`, `6=Save`, `7=MoveAside`, `8=PushBlock`, `9=Stupid`, `10=AvoidStalker`, `11=MoveOneDir`, `12=Move`, `13=Wait`, `14=Bomb`, *(15 không dùng)*, `16=Provocation`.
   - 4 lớp `CAIGoalMove`, `CAIGoalMoveAside`, `CAIGoalMoveOneDir`, `CAIGoalStupid` trong C++ đều kế thừa **`CAIGoalComposite`**, không phải leaf `AIGoal`.
   - `CAIGoalBomb` (ID `14`) không nằm trong `Client/sim/ai/` mà nằm lẻ tại `Client/sim/bomb/ai_goal_bomb.gd` (kế thừa `RefCounted`, không nối vào `AIGoalThink`/`AIGoalFight`/`AIGoalBlockBreak`).
4. **Kiến trúc `CAIPlayer` & 3 Adapter bị lệch hoàn toàn**:
   - Trong C++, `CAIBattlePlayer` (`sub_786401`), `CAIMonsterAdapter` (`sub_757552`), và `CTutorialPlayer` (`sub_79D2A0`) đều là **wrapper composition** giữ con trỏ `CAIPlayer` (`96 B`, tạo bằng `sub_79267E`).
   - Trong Godot: `AIBattlePlayer` kế thừa `AIPlayer` + tự chế `on_kill_enemy()`, `AIMonsterAdapter` viết thành chase Manhattan riêng biệt, còn `TutorialPlayer` chỉ là bộ đếm `step_index += 1` (14 dòng).
5. **`CAIBattleAbility` & 5 Evaluator dùng hoàn toàn sai mô hình**:
   - C++ dùng **7 cấp (`0..6`)** cấu hình **13 ability ID (`0..12`)** dạng tuple `(p0, p1, p2)` (`sub_7883DA` + `sub_788816`), và 5 Evaluator trả điểm **`int`** ngẫu nhiên qua `sub_78BB75(min, max)` sau khi tìm đường `CGridMan`.
   - Godot tự bịa công thức tuyến tính 5 cấp (`1..5`) với điểm `float 0.0..1.0`.
6. **Thiếu lõi `CGridMan` (`Client/sim/system/grid_man.gd` mới chỉ là stub 40 dòng)**:
   - Toàn bộ AI C++ phụ thuộc `CGridMan` (`76 B`, `sub_799BB2`, bảng 103 phần tử `0x67`) cho mô phỏng bom/dây chuyền (`sub_79A241`), kiểm tra diện tích giao 2/3 hitbox (`sub_798E02`), tìm đường an toàn/item/enemy/block (`sub_79942D`, `sub_799565`, `sub_79AEEC`, `sub_79AA0D`, `sub_79AABD`, `sub_796297`, `sub_79AC4A`, `sub_794D06`).
7. **Sai tên asset thực tế cho 5 hiệu ứng AI Battle**:
   - 5 file `go_ai_battle_hurrah_*.gd` và `go_ai_battle_start_*.gd` bind chuỗi **không tồn tại trên đĩa** (`"AIBattle/HurrahBoy"`...), trong khi `assets_compact.txt` là `fx/AIBattle/Effect_Hurrah_Boy/`, `Effect_Hurrah_Girl/`, `Effect_Start_Boy/`, `Effect_Start_Girl/`, `Effect_Start_Stalker/`.

---

## 2. Kiến Trúc Lõi AI Gốc (C++ `ca_unpacked.exe`)

```text
CComponent (CAIBattleComponent: 104 B, sub_785845 | CFighterOfLegendComponent: 112 B, sub_489E65)
 ├── this[14] (56): shared_ptr<CGridMan> (76 B, sub_799BB2) — lưới 40px, mô phỏng bom/lửa/pathfinding
 ├── this[19] (76): shared_ptr<AI_StuckMonitor_16B> (16 B, vector<Entry20B>, sub_7920B4, tick sub_791E40 -> sub_791CBC -> sub_791959: kiểm tra bot đứng yên > 10.000ms)
 ├── this[22..24]: vector<shared_ptr<CAIBattlePlayer>> (bind qua vtable+196 = sub_785BB2)
 ├── AddOn ID 6: CComponentAddOnRevival (80 B, sub_7C0C5D, flags 0,0,0,1)
 └── vtable+20 = sub_784954:
       • Chờ 0x4C (76) tick khởi động (++this[16] < 76 -> return 0)
       • Khi mọi human player chết -> gọi sub_786125(6, 0) (event 6 = All-Humans-Dead Dumb-Down / Handicap -> sub_790829)
       • Duyệt ai_players -> CAIBattlePlayer::sub_7860CC -> CAIPlayer::Update (sub_7929E9)
       • Gom danh sách bom vừa đặt (v13) -> gọi sub_781BFE(this, 0, v13) (BroadcastEventToAllAI nội bộ event 0 tới mọi CAIBattlePlayer)

3 Wrapper Composition cùng bọc CAIPlayer (96 B, ctor sub_79267E, dtor sub_7923CA):
 ├── CAIBattlePlayer  (12 B, ctor sub_786401, init sub_786294, tick sub_7860CC) -> CGOAIBattleBomber (+1524 = IAIAbleObject)
 ├── CTutorialPlayer  (ctor sub_79D2A0, init sub_79D3AD truyền a5=15 bỏ GetItem, tick sub_79D2FA) -> CGOTutorialBomber (+1524)
 └── CAIMonsterAdapter(ctor sub_757552, tick sub_757698) -> CGOAINpcBasicMon / CGOZzolmanAIMonster

CAIPlayer (96 B):
 ├── this[1..2] (+4): shared_ptr<CGridMan>
 ├── this[4]   (+16): IAIAbleObject*
 ├── this[5..6](+20): shared_ptr<CAIGoalThink> (116 B, ctor sub_791166)
 ├── this[7..8](+28): shared_ptr<CAIBattleAbility> (20 B, ctor sub_78831C, config sub_7883DA)
 ├── this[12..23]: 4 flag/timer (this+60 = bomb_enabled, this+72 = initial delay cur_tick + (rand()%4000+2000)/30)
 └── sub_7929E9(tick):
       1) Kiểm tra vtable+136 && !vtable+156 && !flag(this+48)
       2) sub_7927C6: kiểm tra sự kiện nguy hiểm (ev 1=danger, ev 3=recheck mỗi 0x21=33 tick, ev 4=EventManyBombs sub_789105, ev 5=vtable+124)
       3) CAIGoalThink->vtable+12(&v13) -> trả bitmask hành động v13:
            • bit 0x2000 == 0 mới thực thi:
            • v13 & 0xF ∈ [1..4] -> vtable+4 + vtable+12((v13 & 0xF) - 1) (di chuyển 4 hướng)
            • ngược lại -> vtable+8 (dừng); nếu (v13 & 0x1000) -> vtable+16 (provocation/emote)
            • (v13 & 0x10) -> nếu bomb_enabled (this+60): vtable+24 + CGridMan::SimDangerMap (sub_79A241) + log "kActBomb!"; ngược lại chờ vượt timer this+72
            • (v13 & 0x20) -> vtable+116 (dùng item đặc biệt / hành động phụ)
```

---

## 3. Bảng 13 Khả Năng `CAIBattleAbility` (`sub_7883DA`, `sub_788816`) — Đã Giải 100%

C++ dùng **7 cấp (`ai_level = 0..6`)** và map `ability_id (0..12) -> (p0, p1, p2)` (`sub_7879FE` = `(-1,-1,-1)`, `sub_787A0C(p0,p1,p2)`).

| ID | Nơi dùng trong C++ (`sub_788215`) | Ngữ nghĩa xác nhận | Lv 0 | Lv 1 | Lv 2 | Lv 3 | Lv 4 | Lv 5 | Lv 6 |
| :---: | :--- | :--- | :---: | :---: | :---: | :---: | :---: | :---: | :---: |
| **`0`** | `CAIGoalFightEvaluator::sub_78CD7D` | Giảm desirability Fight từ `[35,55)` xuống `[25,45)` | `(-1,-1,-1)` | `(-1,-1,-1)` | — | — | — | — | — |
| **`1`** | `CAIGoalMoveAsideEvaluator::sub_78CE49` | Tăng desirability MoveAside từ `[5,15)` lên `[5,30)` | `(-1,-1,-1)` | `(-1,-1,-1)` | — | — | — | — | — |
| **`2`** | `CAIGoalGetItemEvaluator::sub_78D754` | Tắt xếp hạng item theo stat deficit (chỉ lấy `[20,40)`) | `(-1,-1,-1)` | `(-1,-1,-1)` | — | — | — | — | — |
| **`3`** | `CAIGoalThink::sub_790A19` | Xếp sẵn **6 `CAIGoalStupid`** (`sub_78F22E`) | `(-1,-1,-1)` | `(-1,-1,-1)` | — | — | — | — | `(-1,-1,-1)` |
| **`4`** | `CAIGoalEscape::sub_78B82C`, `CAIGoalThink::sub_790CB5/D50` | Cho phép dùng **`Item/Spring`**, **`Item/Shield`**, **`Item/ItemNiddle`** | — | `(-1,-1,-1)` | `(-1,-1,-1)` | `(-1,-1,-1)` | `(-1,-1,-1)` | `(-1,-1,-1)` | `(-1,-1,-1)` |
| **`5`** | `sub_789105` (`IsManyBombs`), `sub_7907AF` | Ngưỡng hoảng loạn nhiều bom `(max, min, ramp_sec)` | `(4,1,200)` | `(10,3,60)` | `(12,8,60)` | — | — | — | `(11,5,60)` |
| **`6`** | `CAIGoalEscape::sub_78B6AD`, `CAIGoalThink::sub_78FC94` | Phản xạ/sai sót khi né nguy hiểm `(a, b, c)` | `(5,7,30)` | `(5,3,30)` | `(3,0,30)` | — | — | — | `(5,2,30)` |
| **`7`** | `CAIGoalThink::sub_7900A8` | Độ trễ phản ứng theo mật độ địch `(range, count, delay_ms)` (`/30` tick) | `(5,7,2000)` | `(5,4,1000)` | `(3,2,500)` | `(2,1,100)` | — | — | `(4,3,800)` |
| **`8`** | `CAIGoalThink::sub_78FE89` (`ThreatSurround`) | Độ trễ khi bị bao vây `(30%, range=10, delay_ms)` (`/30` tick) | `(30,10,2000)` | `(30,10,1000)` | — | — | — | — | `(30,10,1000)` |
| **`9`** | `sub_78B52D` | Tỉ lệ `%` kỹ năng né/đặt bom nâng cao (`rand()%100 < p0`) | — | — | — | `(50,-1,-1)` | `(100,-1,-1)` | `(100,-1,-1)` | — |
| **`10`** | `sub_78F322` | Tỉ lệ `%` kích hoạt **`CAIGoalSave`** cứu đồng đội bị nhốt | — | — | `(50,-1,-1)` | `(85,-1,-1)` | `(100,-1,-1)` | `(100,-1,-1)` | `(20,-1,-1)` |
| **`11`** | `sub_788EE0` | Đặt bom liên hoàn `(require_4way, bitmask, -1)` | — | — | `(0,1,-1)` | `(1,-1,-1)` | `(1,-1,-1)` | `(1,-1,-1)` | `(0,1,-1)` |
| **`12`** | `sub_78F3D1` (thêm qua `sub_788816`) | Event NPC (`36, 39` & `sub_970EBC`: `24..27, 37`) chạy **`CAIGoalProvocation`** `(1%, -1, 800ms=26 tick)` | *(Event NPC only: `(1, -1, 800)`)* | | | | | | |

---

## 4. Ma Trận Kiểm Định Toàn Bộ 44 File Trong `Client/sim/ai/` (+ 2 File Ngoài Thư Mục)

### 4.1. Nhóm Lõi Điều Khiển & Adapter (11 file + `grid_man.gd`)

| File Godot (`Client/sim/ai/`) | Lớp C++ gốc | Địa chỉ C++ thật (ctor / dtor / core) | Địa chỉ ghi trong `.gd` (Kiểm tra) | Trạng thái Port | Sai lệch chính & `UNKNOWN` |
| :--- | :--- | :--- | :--- | :---: | :--- |
| `i_ai_able_object.gd` | `IAIAbleObject` | Interface thuần (`CGOBomber@+1524`, `CGOAINpcBasicMon@+1400`); 6 vtable: `0xC33AEC` (pure), `0xC34834` (`CGOBomber`), `0xC60254` (`CGOAIBattleBomber`, sub `0xC11914`/`0xC1C43C`), `0xC613AC` (`CGOTutorialBomber`), `0xC5B0B4` (`CGOAINpcBasicMon`), `0xC65EA4` (`CGOZzolmanAIMonster`) | Đúng (`game_unknown_11`) | **PARTIAL** | Đúng 5 bitmask `0xF/0x10/0x20/0x1000/0x2000` & địa chỉ chuỗi tick; thiếu toàn bộ 44 phương thức ảo (`vt+0..+172`). **[`ai_unknown_01`: RESOLVED]** |
| `ai_player.gd` | `CAIPlayer` (`96 B`) | ctor `sub_79267E`, dtor `sub_7923CA`, init `sub_792C57`, event `sub_7927C6`, tick `sub_7929E9`, debug `sub_792D85` | **ĐẢO**: ghi `7923CA` là ctor, `79267E` là Update | **MISMATCH** | Viết lại hoàn toàn bằng BFS & `reaction_cooldown`. Thiếu delay đặt bom đầu trận `(rand()%4000+2000)/30`, thiếu bộ sự kiện `sub_7927C6` (`0x21`=33 tick, `EventManyBombs!` `sub_789105`), thiếu dispatch bitmask `v13` trong `sub_7929E9`, không dùng `CGridMan`. |
| `ai_battle_player.gd` | `CAIBattlePlayer` (`12 B`) | ctor `sub_786401`, dtor `sub_786095`, init `sub_786294`, tick `sub_7860CC`, event `sub_786125` | **SAI**: ghi `786095` là ctor, `786401` là `OnKillEnemy` | **MISMATCH** | C++ dùng **composition** (`this[1]` trỏ `CAIPlayer` 96B), không kế thừa `CAIPlayer`. `on_kill_enemy()`, `kills/deaths/win_streak`, `provocation_cooldown=90` là tự bịa. |
| `ai_battle_component.gd` | `CAIBattleComponent` (`104 B`) | ctor `sub_785845`, dtor `sub_785988`, bind `sub_785BB2` (vt+196), tick `sub_784954` (vt+20), broadcast `sub_781BFE` | **SAI**: ghi `785988` (dtor) là `InitBattle` | **MISMATCH** | Thiếu `CGridMan` (`76B`), thiếu AI Stuck Monitor `this[19]` (`16B` `sub_7920B4`/`sub_791E40`/`sub_791959`, ngưỡng 10s), thiếu delay `0x4C` (76 tick), thiếu event `6` (`sub_790829` Dumb-Down) khi hết human, thiếu broadcast bom `sub_781BFE(0, v13)`, thiếu `CComponentAddOnRevival(0,0,0,1)`, thiếu lớp con `CFighterOfLegendComponent` (`112B`, `sub_489E65`). **[`ai_unknown_06`: đã giải hành vi]** |
| `ai_battle_ability.gd` | `CAIBattleAbility` (`20 B`) | ctor `sub_78831C`, dtor `sub_788261`, config `sub_7883DA`, event-addon `sub_788816`, lookup `sub_788215`/`sub_788366` | **ĐẢO**: ghi `788261` (dtor) là ctor, `78831C` (ctor) là `ConfigureForLevel` | **MISMATCH** | Godot tự bịa công thức tuyến tính 5 cấp (`1..5`); C++ dùng bảng 7 cấp (`0..6`) × 13 ability ID (`0..12`) ở mục 3. |
| `ai_battle_balancer.gd` | `CAIBattleBalancer` (`20 B`) | ctor `sub_7813E3`, factory `sub_78149B`, dtor `sub_78151E`, gate `sub_78039F` (trả `0`), hook `sub_782581` (no-op) | **SAI**: ghi `78151E` (dtor) là `AdjustAfterMatch` | **DEAD / INVENTED** | Đã xác nhận tắt hoàn toàn ở client (`sub_78039F() == 0`; dải `0x780380..0x7815CA` chỉ còn `std::map` boilerplate). Cơ chế thắng/thua 2 trận liên tiếp ở Godot là tự bịa. **[`ai_unknown_04`: server-side/removed]** |
| `ai_basic_collider.gd` | `CNpcCollideStrategyFactory::CreateForAIBasicMon::CAIBasicCollider` | ctor `sub_73F1C7`, collide `sub_73F1F5`, check `sub_73F242` (`sub_8886E2==30`) | Ghi đúng `73F1C7` nhưng sai hoàn toàn chức năng | **WRONG_CLASS** | Nhầm thành TileGrid pathfinding collider cho `AIPlayer`; thực tế là chiến lược va chạm của quái `CGOAINpcBasicMon` (thuộc cụm `CNpcCollideStrategy`). |
| `ai_monster_adapter.gd` | `CAIMonsterAdapter` | ctor `sub_757552`, dtor `sub_757590`, tick `sub_757698`, event `sub_757602`, check `sub_757651` | **SAI**: ghi `757590` (dtor) là `UpdateTarget` | **MISMATCH** | Trong C++ bọc `CAIPlayer` (`96 B`, `this[1]`) cho `CGOAINpcBasicMon`/`CGOZzolmanAIMonster`. Godot viết lại thành đuổi Manhattan `aggro_range=6` không dùng `CAIPlayer`. |
| `tutorial_player.gd` | `CTutorialPlayer` | ctor `sub_79D2A0`, dtor `sub_79D2DE`, init `sub_79D3AD` (`a5=15`), tick `sub_79D2FA`, event `sub_79D322` | Chỉ ghi tên ở comment | **STUB / MISMATCH** | Trong C++ bọc `CAIPlayer` (`96 B`) với `a5=15` (tắt `GetItemEvaluator`). Godot chỉ là stub 14 dòng `step_index += 1`. |
| `ai_battle_util.gd` | `CAIBattleUtil` (Singleton `dword_E61038`) | ctor `sub_970241` (+ bản sao `sub_156A641`), season `sub_96F4AE`, stats `sub_96D11F`, badge `sub_96EF69`, event `sub_970EBC` | **LỆCH MỘT PHẦN**: `970241`/`156A641` bị gán nhầm `ManhattanDist`/`DirectionBetween`; `786A14` không có trong `func_index` | **PARTIAL** | **ĐÚNG**: bảng 4 mùa (`sub_96F4AE`), bảng 20 NPC×8 slot (`sub_96D11F`), phân loại Event NPC (`sub_970EBC`), badge array `[3,10,52,109,163,226,43]` (nhưng `get_ai_level_badge_value` clamp `0..4` bỏ mất cấp `5..6`). **SAI**: `build_danger_map` không khớp `CGridMan::sub_79A241` & `sub_793DC7` (`+26..+70`). |
| `ai_battle_client_util.gd` | `CAIBattleClientUtil` (Singleton `dword_E608A4`) | ctor `sub_67AE85`, `sub_67AC59`, `sub_67AD3E/60/7A/BB`, `sub_67AAA4`, `sub_67AB62/DC`, `sub_67AF89/B03C` | **SAI**: ghi `67AE85` (ctor) là `IsAIBattleMode` | **MISMATCH** | C++ là bảng **Bomb skin ID** (`40/45/55/79` -> `IGridBaseBombUseAbleObject::vt+96`), **Equip slot 6 cosmetic** (`101/102`), **Prepare avatar badge** (`14/8` -> `sub_651AAF`), **Rank icon** (`sub_67AAA4`), và câu thoại `"AIBattleSay_Prepare_%d_%d"`. Godot tự bịa `Rookie..Master` & `calc_season2_reward_lucci`. **[`ai_unknown_07`: đã giải bảng số]** |
| *(Ngoài thư mục)* `Client/sim/system/grid_man.gd` | `CGridMan` (`76 B`) | ctor `sub_799BB2`, sim `sub_79A241`, danger rect `sub_798E02` (2/3 area), safe bomb `sub_79942D`, items `sub_79AEEC`, paths `sub_799565`/`79AA0D`/`79AABD`/`796297`/`79AC4A` | Chỉ có `799BB2` & `799C10` | **STUB** | Mới chỉ là từ điển `occupancy` 40 dòng; thiếu 100% lõi mô phỏng bom/lửa/pathfinding và chưa nối với `AIPlayer`. |

---

### 4.2. Nhóm Bộ Não, 15 Goal & 5 Evaluator (23 file trong `sim/ai/` + `ai_goal_bomb.gd` ở `sim/bomb/`)

| File Godot | Lớp C++ gốc | C++ Goal ID / Parent / Size | Địa chỉ C++ thật (ctor / dtor / core) | Godot ID / Parent | Trạng thái Port | Sai lệch chính |
| :--- | :--- | :---: | :--- | :---: | :---: | :--- |
| `ai_goal.gd` | `CAIGoal` | Base (`this[4]=id`, `this[3]=status`) | ctor `sub_7888EE`, dtor `sub_788914`, activate `sub_78891B`, guard `sub_788A3C` | Base | **MISMATCH** | **Đảo `STATUS_COMPLETED=2` / `STATUS_FAILED=3`** (C++: `2=FAILED, 3=COMPLETED`); sai 12/14 hằng `GOAL_*`; gán nhầm `788914` (dtor) là `Activate`. |
| `ai_goal_composite.gd` | `CAIGoalComposite` | `CAIGoal` | ctor `sub_789C68`, dtor `sub_789E9E`, `ProcessSubgoals` `sub_789CE3`, remove `sub_789CAC`/`789EDE` | `AIGoal` | **MISMATCH** | Gán nhầm `789E9E` (dtor) là `ProcessSubgoals`; thiếu cờ `this[12]` (tiếp tục khi subgoal fail hay trả `2` ngay); dùng mã status đảo. |
| `ai_goal_think.gd` | `CAIGoalThink` | ID **`1`** / `Composite` / `116 B` | ctor `sub_791166`, dtor `sub_7901E4`, arbitrate `sub_7903CB`, onDanger `sub_78F854`, findPath `sub_7913BB`, dangerMove `sub_78FC94`, items `sub_790CB5`/`790D50`, stupid6 `sub_790A19`, surround `sub_78FE89`/`7900A8` | ID `1` / `Composite` | **MISMATCH** | Đảo ctor/Process (`7901E4`/`791166`). Viết lại thành float heuristic; thiếu 5 evaluator `int`, thiếu `a6==15` tắt GetItem, thiếu đếm `MoveAside` (`3` hoặc `6` lần -> `CAIGoalWait`), thiếu xếp 6 `Stupid`, thiếu dùng `Shield`/`ItemNiddle`/`Spring`, thiếu `EventManyBombs!`. **[`ai_unknown_02`]** |
| `ai_goal_evaluator.gd` | `CAIGoalEvaluator` | Base (`this[12]=goal_id`) | ctor `sub_78CBD1`, dtor `sub_78CC22`, copyPath `sub_78D448` | Base | **MISMATCH** | Gán nhầm `78CC22` (dtor) là `CalculateDesirability`. C++ trả **`int`** và lưu sẵn `path` (`this+6`), không dùng `character_bias: float`. |
| `ai_goal_fight_evaluator.gd` | `CAIGoalFightEvaluator` | ID **`2`** / `Evaluator` | ctor `sub_78CD2B`, dtor `sub_78CD59`, eval **`sub_78CD7D`** | `Evaluator` | **MISMATCH** | Gán nhầm dtor `78CD59`. C++: `bombs==max -> 0`, `FindPath(1)` thất bại `-> 0`, có ability `0` -> `rand(25,45)` else `rand(35,55)`. |
| `ai_goal_get_item_evaluator.gd` | `CAIGoalGetItemEvaluator` | ID **`3`** / `Evaluator` | ctor `sub_78D45B` (blacklist `{7,8,11}`), dtor `sub_78D1D8`, rank `sub_78D51A` (`[112,2,5,1,0,117,123]`), eval **`sub_78D754`** | `Evaluator` | **MISMATCH** | Gán nhầm ctor `78D45B` là `CalculateDesirability` & dtor `78D1D8` là ctor. C++ gọi `CGridMan::sub_79AEEC`, xếp hạng theo stat deficit (`rand(30,50)` hoặc `rand(20,40)`), tôn trọng ability `2` & blacklist `{7,8,11}`. |
| `ai_goal_block_break_evaluator.gd` | `CAIGoalBlockBreakEvaluator` | ID **`4`** / `Evaluator` | ctor `sub_78CC67`, dtor `sub_78CC95`, eval **`sub_78CCB9`** | `Evaluator` | **MISMATCH** | Gán nhầm dtor `78CC95`. C++: `bombs==max -> 0`, `FindPath(4)`, `path.size <= 5 -> rand(20,40)` else `rand(10,30)`. |
| `ai_goal_move_aside_evaluator.gd` | `CAIGoalMoveAsideEvaluator` | ID **`7`** / `Evaluator` | ctor `sub_78CDF7`, dtor `sub_78CE25`, eval **`sub_78CE49`** | `Evaluator` | **MISMATCH** | Gán nhầm dtor `78CE25`. C++: `FindPath(6)`, có ability `1` -> `rand(5,30)` else `rand(5,15)`. |
| `ai_goal_push_block_evaluator.gd` | `CAIGoalPushBlockEvaluator` | ID **`8`** / `Evaluator` | ctor `sub_78CE86`, dtor `sub_78CEB4`, eval **`sub_78CED8`** | `Evaluator` | **MISMATCH** | Gán nhầm dtor `78CEB4`. C++: `FindPath(7)` -> `rand(1,10)`. |
| `ai_goal_fight.gd` | `CAIGoalFight` | ID **`2`** / `Composite` / `76 B` | ctor `sub_78DB22`, core `sub_78D9AA`/`78DA4B`/`78DC57`/`78DCC5` | ID `3` / `Composite` | **MISMATCH** | Sai Goal ID (`3` vs `2`); gắn `78DB22` cho cả ctor & Process; tự chế logic thay vì chạy đường đi `this+13` + đặt `CAIGoalBomb` / ability `11` (`sub_788EE0`). |
| `ai_goal_get_item.gd` | `CAIGoalGetItem` | ID **`3`** / `Composite` / `88 B` | ctor `sub_78DE14`, dtor `sub_78DD12`, core `sub_78DF45`/`78E057`/`78E157`/`78E2B3` | ID `5` / `Composite` | **MISMATCH** | Sai Goal ID (`5` vs `3`); đảo ctor/dtor (`78DD12`/`78DE14`); viết lại bằng `AIGoalMove` đơn giản. |
| `ai_goal_block_break.gd` | `CAIGoalBlockBreak` | ID **`4`** / `Composite` / `76 B` | ctor `sub_78B272`, dtor `sub_78B196`, core `sub_78B1CA` | ID `4` / `Composite` | **MISMATCH** | Đảo ctor/dtor (`78B196`/`78B272`); viết lại, không dùng path `this+13` & `CAIGoalBomb`. |
| `ai_goal_escape.gd` | `CAIGoalEscape` | ID **`5`** / `Composite` / `68 B` | ctor `sub_78B642`, dtor `sub_78B5C3`, dangerMove `sub_78B6AD` (ab 6), spring `sub_78B82C` (ab 4), complete `sub_78B95F`, core `sub_78BA7A` | ID `2` / `Composite` | **MISMATCH** | Sai Goal ID (`2` vs `5`); đảo ctor/dtor (`78B5C3`/`78B642`); thiếu dùng **`Item/Spring`** (`sub_78B82C` + `sub_794D06`), thiếu ability `6` & `9` (`sub_78B52D`). |
| `ai_goal_save.gd` | `CAIGoalSave` | ID **`6`** / `Composite` / `56 B` | ctor `sub_78EE20`, dtor `sub_78EE59`, core `sub_78EE9C`/`78EF70`/`78F011` | ID `10` / `Composite` | **MISMATCH** | Sai Goal ID (`10` vs `6`); gán nhầm dtor `78EE59` là `Process`; kích hoạt cố định thay vì theo ability `10` (`sub_78F322`: 50/85/100/20%). |
| `ai_goal_move_aside.gd` | `CAIGoalMoveAside` | ID **`7`** / **`Composite`** / `76 B` | ctor `sub_78E993`, dtor `sub_78E8E3`, core `sub_78E917` | ID `7` / **`AIGoal`** | **MISMATCH** | Sai lớp cha (`AIGoal` vs `Composite`); đảo ctor/dtor (`78E8E3`/`78E993`); tự chế 6 tick di chuyển thay vì đi theo path `this+13`. |
| `ai_goal_push_block.gd` | `CAIGoalPushBlock` | ID **`8`** / `Composite` / `76 B` | ctor `sub_78ED6F`, dtor `sub_78ECBF`, core `sub_78ECF3` | ID `9` / `Composite` | **MISMATCH** | Sai Goal ID (`9` vs `8`); đảo ctor/dtor (`78ECBF`/`78ED6F`); tự chế đẩy 10–16 tick thay vì đi theo path `this+13`. |
| `ai_goal_stupid.gd` | `CAIGoalStupid` | ID **`9`** / **`Composite`** / `76 B` | ctor `sub_78F22E`, dtor `sub_78F17E`, core `sub_78F1B2` | ID `13` / **`AIGoal`** | **MISMATCH** | Sai Goal ID (`13` vs `9`) & lớp cha (`AIGoal` vs `Composite`); đảo ctor/dtor; C++ xếp 6 goal đi theo path ngẫu nhiên khi có ability `3`. |
| `ai_goal_avoid_stalker.gd` | `CAIGoalAvoidStalker` | ID **`10`** / `Composite` / `80 B` | ctor `sub_78B0B9`, dtor `sub_78AC5C`, core `sub_78AC90`/`78AD89`/`78AF9D` | ID `11` / `Composite` | **MISMATCH** | Sai Goal ID (`11` vs `10`); đảo ctor/dtor (`78AC5C`/`78B0B9`); tự chế né khoảng cách Manhattan <= 2 thay vì `sub_78AC90`/`78AD89`. |
| `ai_goal_move_one_dir.gd` | `CAIGoalMoveOneDir` | ID **`11`** / **`Composite`** | ctor `sub_78EA44`, dtor `sub_78EA7D`, process **`sub_78EAA9`** | ID `8` / **`AIGoal`** | **MISMATCH** | Sai Goal ID (`8` vs `11`) & lớp cha (`AIGoal` vs `Composite`); gán nhầm dtor `78EA7D` là `Process`. C++ set `*a2 \|= (dir + 1) \| 0x2000`, không đếm `remaining_ticks`. |
| `ai_goal_move.gd` | `CAIGoalMove` | ID **`12`** / **`Composite`** / `144 B` | ctor `sub_78E6CD`, core `sub_78E7DC`/`78E842` | ID `6` / **`AIGoal`** | **MISMATCH** | Sai Goal ID (`6` vs `12`) & lớp cha (`AIGoal` vs `Composite`); viết lại bằng BFS đơn giản, thiếu toàn bộ state machine 144 B & cờ `a3 == 2` (`+108 = 1`). |
| `ai_goal_wait.gd` | `CAIGoalWait` | ID **`13`** / `CAIGoal` / `32 B` | ctor `sub_7916D4`, dtor `sub_79170D`, activate `sub_791750`, process **`sub_79176A`** | ID `14` / `AIGoal` | **MISMATCH** | Sai Goal ID (`14` vs `13`); gán nhầm dtor `79170D` là `Process`. C++ so `cur_tick > start_tick + duration` rồi set `this[3] = 3` (COMPLETED), không tự hủy khi danger (do `CAIGoalThink` ngắt). |
| *(Ngoài thư mục)* `Client/sim/bomb/ai_goal_bomb.gd` | `CAIGoalBomb` | ID **`14`** / `CAIGoal` | ctor `sub_78B323`, dtor `sub_78B356`, activate `sub_78B399`, check `sub_78B3E6`, process `sub_78B43B` | ID `14` / **`RefCounted`** | **PARTIAL** | **File sát C++ nhất** (đúng ID `14`, đúng `STATUS_COMPLETED=3`, đúng `0x10`, đúng 4 địa chỉ), nhưng nằm nhầm ở `sim/bomb/`, không kế thừa `AIGoal`, **không được dùng** bởi bất kỳ goal nào trong `sim/ai/`, và thiếu `CGridMan::sub_79942D`. |
| `ai_goal_provocation.gd` | `CAIGoalProvocation` | ID **`16`** / `CAIGoal` / `32 B` | ctor `sub_78EB5D`, dtor `sub_78EB96`, activate `sub_78EBD9`, process **`sub_78EBF3`** | ID `12` / `AIGoal` | **MISMATCH** | Sai Goal ID (`12` vs `16`); gán nhầm dtor `78EB96` là `Process`. C++ xuất `*a2 = 0x1000` (4096 -> `IAIAbleObject::vtable+16`) trong `this[6]` tick (`800/30 = 26` tick từ `sub_78F3D1`), Godot chỉ đứng im 15 tick. |

---

### 4.3. Nhóm Hỗ Trợ AI Battle: UI, Display, Effect, Strategy, Command (11 file)

| File Godot (`Client/sim/ai/`) | Lớp C++ gốc | Địa chỉ C++ thật (ctor / dtor / core) | Asset gốc (`assets_compact.txt`) vs Godot | Trạng thái Port | Sai lệch chính & `UNKNOWN` |
| :--- | :--- | :--- | :--- | :---: | :--- |
| `ai_battle_npc_selector.gd` | `CAIBattleNpcSelector` (`~32.4 KB`) | ctor `sub_6BB5ED`, dtor `sub_6BBFF5`, 40 hàm UI (`0x6BA4D5..0x6BC300`) | C++: `fx/Shadow/Shadow`, `Prepare/AIBattle_*`, `Etc/Lock*`, `Etc/Tooltip*`. Godot: không load asset. | **PARTIAL** | Đúng `NPC_ROSTER` 12 NPC & `select_season_npcs`, nhưng C++ là UI widget 4 slot ở phòng chờ (không phải bộ random `select_npcs`). Gán nhầm dtor `6BBFF5` là `SelectNpcs`. |
| `cmd_stage_ai_battle_season2_level_up.gd` | `CCmdStageAIBattleSeason2LevelUp` | ctor `sub_931CB8`, factory `sub_93C31C(149,81,season,npc_id)`, copy-ctor `sub_936038`, dtor `sub_931CFE` | `fx/AIBattle/LayerPopup_SuperStarLevelUp/` | **MISMATCH** | Gán nhầm copy-ctor `936038` là `Execute`. Thực tế là Stage UI command mở popup lên cấp tại tọa độ **`(149, 81)`** cho `(season_id, unlocked_npc_id)` tính qua `CAIBattleUtil::sub_96FFBD` (`ca_part1.c:734759`), không cộng `bonus_lucci` hay sửa `balancer`. **[`ai_unknown_05`: đã giải phía client]** |
| `dlg_ai_battle_result.gd` | `CDlgAIBattleResult` | dtor `sub_64DAEB`, `sub_64E30E` (89L), `sub_64DCB7` | C++: `fx/AIBattle/Dlg_Result_Back/`, `Dlg_Result_CharBack/`, `Dlg_Result_StalkerTip/`, `dword_E34048[20][2]` (`Prepare/AIBattle*`). Godot: không bind asset, tự bịa `dialog_id=8100`. | **MISMATCH** | Gán nhầm dtor `64DAEB` là ctor; tính `reward_lucci` tự chế. **[`ai_unknown_03`: đã giải `dword_E34048`; còn `dword_E34028`]** |
| `go_ai_battle_display.gd` | `CGOAIBattleDisplay` | ctor `sub_580F4E`, dtor `sub_580F9A`, 10 hàm `0x580FC5..0x5812FA` | C++: `aDialogDlgmissi_0` -> **`fx/Dialog/DlgMissionAIBattle/`**, `aItemLiquidmedi` -> **`fx/Item/LiquidMedicine/`**. Godot chỉ đặt chữ `"AI BATTLE LV.%d"`. | **MISMATCH** | Gán nhầm dtor `580F9A` là `ShowStageBanner`. **[`ai_unknown_07`: đã giải asset]** |
| `go_ai_battle_hurrah_girl.gd` | `CGOAIBattleHurrahGirl` | ctor `sub_57655C` (`aEffectAibattle`), dtor `sub_575881` | **SAI TÊN**: Godot `"AIBattle/HurrahGirl"` vs Đĩa **`fx/AIBattle/Effect_Hurrah_Girl/`** | **MISMATCH** | Đảo ctor/dtor (`575881`/`57655C`); sai tên template asset. **[`ai_unknown_03`: đã đối chiếu đĩa]** |
| `go_ai_battle_hurrah_boy.gd` | `CGOAIBattleHurrahBoy` | ctor `sub_5765BA` (`aEffectAibattle_0`), dtor `sub_5758B4` | **SAI TÊN**: Godot `"AIBattle/HurrahBoy"` vs Đĩa **`fx/AIBattle/Effect_Hurrah_Boy/`** | **MISMATCH** | Đảo ctor/dtor (`5758B4`/`5765BA`); sai tên template asset. **[`ai_unknown_03`: đã đối chiếu đĩa]** |
| `go_ai_battle_start_girl.gd` | `CGOAIBattleStartGirl` | ctor `sub_576618` (`aEffectAibattle_1`), dtor `sub_5758E7` | **SAI TÊN**: Godot `"AIBattle/StartGirl"` vs Đĩa **`fx/AIBattle/Effect_Start_Girl/`** | **MISMATCH** | Đảo ctor/dtor (`5758E7`/`576618`); sai tên template asset. **[`ai_unknown_03`: đã đối chiếu đĩa]** |
| `go_ai_battle_start_boy.gd` | `CGOAIBattleStartBoy` | ctor `sub_576676` (`aEffectAibattle_2`), dtor `sub_57591A` | **SAI TÊN**: Godot `"AIBattle/StartBoy"` vs Đĩa **`fx/AIBattle/Effect_Start_Boy/`** | **MISMATCH** | Đảo ctor/dtor (`57591A`/`576676`); sai tên template asset. **[`ai_unknown_03`: đã đối chiếu đĩa]** |
| `go_ai_battle_start_stalker.gd` | `CGOAIBattleStartStalker` | ctor `sub_5766D4` (`aEffectAibattle_3`), dtor `sub_57594D` | **SAI TÊN**: Godot `"AIBattle/StartStalker"` vs Đĩa **`fx/AIBattle/Effect_Start_Stalker/`** | **MISMATCH** | Đảo ctor/dtor (`57594D`/`5766D4`); sai tên template asset; thêm `stalker_variant` tự chế. **[`ai_unknown_03`: đã đối chiếu đĩa]** |
| `map_select_ai_battle_strategy.gd` | `CMapSelectAIBattleStrategy` | ctor `sub_64D756`, dtor `sub_64D60B`, 19 hàm `0x64D482..0x64DA00` | C++: `aRpgRpgHidemapf` -> **`fx/RPG/RPG_HideMapFavorite/`** + `dword_E60924`. Godot: tự bịa mảng 6 map `ALLOWED_AI_MAPS`. | **MISMATCH** | Đảo ctor/dtor (`64D60B`/`64D756`); danh sách 6 map hardcode không khớp C++. **[`ai_unknown_07`: đã giải asset]** |
| `prepare_strategy_ai_battle.gd` | `CPrepareStrategyAIBattle` (`~50.4 KB`) | ctor `sub_6D2C1D`, dtor `sub_6D2AF4`, `sub_6D32B8`, 11 hàm `0x6D2CEB..0x6D3500` | C++ nhúng `CAIBattleNpcSelector` tại `+17200`, gọi `CAIBattleClientUtil::sub_67ADBB` (slot 6) & `sub_67AD3E` (`sub_651AAF`), `aAibattlecannot*`. | **MISMATCH** | Đảo ctor/dtor (`6D2AF4`/`6D2C1D`); Godot chỉ trả Dictionary tóm tắt 5 key. **[`ai_unknown_07`: còn text `aAibattlecannot*`]** |

---

## 5. Kết Quả Giải `UNKNOWN` Chi Tiết (Đối Chiếu Trực Tiếp `ca_part1.c` / `ca_part2.c` / `assets_compact.txt`)

### 5.1. Bảng Vtable `IAIAbleObject` (`vt+0..vt+172` — **44/44 slot & 6 vtable đã giải**)
*(6 vtable `.rdata`: `IAIAbleObject` thuần `0x00C33AEC`, `CGOBomber@+1524` `0x00C34834`, `CGOAIBattleBomber@+1524` `0x00C60254` (subclass `0x00C11914`, `0x00C1C43C`), `CGOTutorialBomber@+1524` `0x00C613AC`, `CGOAINpcBasicMon@+1400` (`this[350]`, ctor `sub_75A420`) `0x00C5B0B4`, `CGOZzolmanAIMonster@+1400` (`this[350]`, ctor `sub_7BC0A4`) `0x00C65EA4`. Lưu ý: `sub_78D51A` và `sub_78883B` dùng `dynamic_cast<IGridBaseBombUseAbleObject*>` (`sub_9DF38D`) gọi riêng 4 slot của `IGridBaseBombUseAbleObject`: `vt+132` = `GetBombLimit()`, `vt+136` = `GetActiveBombs()`, `vt+140` = `GetMaxBombCap()`, `vt+144` = `GetMaxBombPower()`.)*

| Offset | Slot | Chữ ký / Ngữ nghĩa đã xác nhận | Thunk `CGOBomber` (`this-1524`) / Bằng chứng C++ |
| :---: | :---: | :--- | :--- |
| `+4` | 1 | `StartMove()` | `sub_7929E9`, `sub_78F64A` (gọi ngay trước `vt+12(dir)`) |
| `+8` | 2 | `StopMove()` | `sub_7929E9`, `sub_78F64A`, `sub_79C74E` |
| `+12` | 3 | `MoveDir(dir: 0..3)` | **`sub_59C1BC`** (`CGOBomber`: đảo `(dir+2)%4` khi bị ngược phím) / **`sub_5AE857`** (`CGOGameBomber`) |
| `+16` | 4 | `DoProvocation()` | `sub_7929E9` khi `(v13 & 0x1000) != 0` |
| `+20` | 5 | `OnMoveUpdate()` / `SyncMove()` | `sub_78F64A` (gọi sau khi di chuyển/dừng trong `MoveOneDir`) |
| `+24` | 6 | `PlaceBomb(int* out_bomb_id) -> bool` | `sub_7929E9` khi `(v13 & 0x10) != 0` -> trả ID bom cho `CGridMan::sub_79A241` |
| `+28` | 7 | `GetGridX() -> int` | **`sub_5A01B2`** (`sub_59C4F4(bomber) / 40`) |
| `+32` | 8 | `GetGridY() -> int` | **`sub_5A01A0`** (`sub_59C500(bomber) / 40`) |
| `+36` | 9 | `GetBombPower() -> int` | `sub_7929E9` (`sub_79A241`) & `sub_78D51A` (tính thiếu tầm nổ cho item `5, 1`) |
| `+40` | 10 | `GetPlayerId() -> int` | `sub_785BB2`, `sub_784954`, `sub_78EE9C` (`"Bomber %d not locked in, failed"`) |
| `+44` | 11 | `GetEquippedSlotItemCount() -> int` | `sub_788877` (cộng vào tổng số item khi `vt+112()==1 && vt+60()==slot_type`) |
| `+48` | 12 | `GetSpecialItemCount(item_attr*) -> int` | **`sub_7870D9`** (`CGOAIBattleBomber` map `+11108`) / **`sub_79C109`** (`CGOTutorialBomber` map `+11116`) |
| `+52` | 13 | `GetMaxSpeed() -> int` | `sub_78D51A` (`vt+52() - vt+56(0)` -> thiếu tốc độ cho item `112, 2`) |
| `+56` | 14 | `GetCurrentSpeed(int flag) -> int` | **`sub_59EC93`** (`CGOBomber`: trả `2` khi bị làm chậm, xử lý thú cưỡi `+580`) |
| `+60` | 15 | `GetEquippedActiveItemType() -> int` | `sub_788877` (so với `sub_89EE86(item_name)`) |
| `+64/+68/+72` | 16–18 | `GetBubbleEscapeThreshold()` / `GetTrapTimeA()` / `GetTrapTimeB()` | `sub_790D50`: `vt+64() > (vt+68() - vt+72())` -> kích hoạt `Item/ItemNiddle` |
| `+76` | 19 | `GetNpcId() -> int` | `sub_792C57` (`36, 39` hoặc `sub_970EBC` -> kích hoạt ability `12` Provocation) |
| `+80/+84` | 20–21 | `GetInvulnRemainA()` / `GetInvulnRemainB()` | `sub_7888B2`: `> 33` tick -> bỏ qua `Item/Shield` trong `sub_790CB5` |
| `+88` | 22 | `GetTicksPerTile() -> uint` | **`sub_594E2C`** (`CGOBomber`), **`sub_7578CE`** (`CGOAINpcBasicMon`): `v2 = (float)((double)vt+56(0) / 33.33333206176758); return (uint)(40.0 / v2)` (`dbl_C33EF8 = 33.33333206176758`, `dbl_C25DE0 = 40.0`) |
| `+92` | 23 | `GetFeetHitboxRect(int out[4]) -> int*` | **`sub_594B2D`** (`{x+4, y-15, 32, 15}`), xác nhận bằng `"FeetCenter Pos"` ở `sub_792D85` |
| `+96` | 24 | `GetCenterPos(int out[2])` | **`sub_594881`/`sub_5948A7`**, xác nhận bằng `"Center Pos"` ở `sub_792D85` |
| `+100` | 25 | `GetGridPos(int out[2])` | `sub_78FA97`, `sub_7927C6`, `sub_790F9E`, `sub_790D50`, `sub_796401`, `sub_79AA0D` |
| `+104` | 26 | `GetScreenDrawPos(int out[2])` | `sub_792D85` (tọa độ vẽ debug text) |
| `+108` | 27 | `GetWorldPos(int out[2])` | `sub_78EE9C` (`sub_79A866(posA, posB, 40)` khoảng cách cứu đồng đội `<= 40px`) |
| `+112` | 28 | `HasEquippedActiveItem() -> int` | `sub_788877` (`== 1`) |
| `+116` | 29 | `DoSecondaryAction()` | `sub_7929E9` khi `(v13 & 0x20) != 0` |
| `+120` | 30 | `UseSpecialItem(int slot_type, int item_attr) -> bool` | `sub_788E7B` (`Item/Shield`, `Item/ItemNiddle`, `Item/Spring`) |
| `+124` | 31 | `IsPendingEvent5() -> bool` | `sub_7927C6` (nếu true -> gửi Event `5` tới `CAIGoalThink` -> `sub_78F3D1` Provocation) |
| `+128` | 32 | `IsItemPickupDisabled() -> bool` | `sub_78D754` (`CAIGoalGetItemEvaluator`) & `sub_78DF45` (`CAIGoalGetItem`) |
| `+132` | 33 | `IsInvincibleOrProtected(int a2) -> bool` | `sub_4C6CC6`, `sub_7888B2(-1)`, `sub_78B95F(-1)` (`CAIGoalEscape` hoàn thành sớm) |
| `+136` | 34 | `IsAlive() -> bool` | **`sub_594876`** (`sub_58D4DA(bomber)`), kiểm tra trong `sub_7929E9`, `sub_792D85`, `sub_78EE9C` |
| `+140` | 35 | `GetBomberAttrB8() -> int` | **`sub_599CAA`** (`CGOBomber`: `sub_414543(this_ia + 0xB8)`) / **`sub_757995`** (`CGOAINpcBasicMon`: `return 0`) |
| `+144` | 36 | `IsState70NoMount580() -> bool` | **`sub_599726`** (`CGOBomber`: `sub_414543(this_ia + 0x70) && !sub_58D4DA(this_ia + 0x244)`) / **`sub_757998`** (`CGOAINpcBasicMon`: `return 0`) |
| `+148` | 37 | `IsCannotMoveOrProvoke() -> bool` | `sub_78F3D1` (chặn `Provocation`) & `sub_791959` (miễn kiểm tra stuck 10s) |
| `+152` | 38 | `IsTrappedInBubble() -> bool` | `sub_78EE9C` (`CAIGoalSave`), `sub_78FA97`, `sub_790D50` (`Item/ItemNiddle`) |
| `+156` | 39 | `IsDeadOrDisabled() -> bool` | `sub_7929E9`, `sub_792D85`, `sub_7921C1`, `sub_791E40` |
| `+160` | 40 | `GetAILevel() -> int` (`0..6`) | `sub_792C57` -> truyền thẳng vào `CAIBattleAbility::sub_7883DA(ability, level)` |
| `+164` | 41 | `CheckItemPickup()` | **`sub_59C2B2`** (`CGOBomber`), **`sub_5B12D8`** (`CGOAIBattleBomber`/`CGOTutorialBomber`), **`sub_758CD3`** (`CGOAINpcBasicMon`) |
| `+168` | 42 | `OnPushBlockTick()` | `nullsub_291` (`0x0041E601` no-op trên `CGOBomber`); **`sub_758E88`** (`CGOAINpcBasicMon`: đẩy block & gửi pkt `116`) |
| `+172` | 43 | `CanPickItem(int* item_id) -> bool` | **`sub_41E602`** (`return 1` trên `CGOBomber`), **`sub_757F48`** (`return 1` trên `CGOAINpcBasicMon`), gọi trong `sub_78D754` |

### 5.2. Layout Vtable `CAIGoal` / `CAIGoalEvaluator` & Đầy Đủ 8 Nhánh `CAIGoalThink::HandleMessage` (`sub_790C15`)
- **`CAIGoal` vtable (`14 slot`, `vt+0..vt+52`)**: `+0` dtor, `+4` `Activate()`, `+8` `Terminate()`, `+12` `Process(int* action_mask) -> status`, `+16` `DebugDraw(a2)`, `+20` `OnSubgoalNotify(type, param)`, `+24` `HandleMessage(event_id, param) -> bool`, `+28` `Reset()`, `+32` `FindPath(path_type, out_path*) -> bool` (`sub_7913BB`), `+36` `GetOwner() -> IAIAbleObject*`, `+40` `GetGridMan(out_shared*)`, `+44` `GetAbility() -> CAIBattleAbility*`, `+48` `GetAvoidList(out_vec*)`, `+52` `CollectDebugStrings(depth, out_vec*)` (`sub_791643`).
- **`CAIGoalEvaluator` vtable (`3 slot`, `vt+0..vt+8`)**: `+0` dtor, `+4` `Init(grid, owner, ability, think)`, `+8` `CalculateDesirability() -> int`.
- **`CAIGoalThink::HandleMessage` (`sub_790C15` @ `ca_part1.c:748114–748151`)** (gọi `sub_789667` chuyển subgoal trước; nếu chưa xử lý):
  - **`case 1` (`sub_78F854`)**: Nguy hiểm -> nếu `!IsManyBombs` (`sub_789105`), xóa Goal `5` cũ & đẩy `CAIGoalEscape` (`68 B`).
  - **`case 2` (`sub_78F322`)**: Đồng đội bị nhốt -> tung xúc xắc `ability 10` (`50/85/100/20%`) -> đẩy `CAIGoalSave` (`56 B`).
  - **`case 3` (`sub_790733`)**: Kiểm tra định kỳ `> 0x21` (33 tick) & `CGridMan::sub_79AC4A` -> đẩy `CAIGoalMoveAside` (`76 B`).
  - **`case 4` (`sub_7907AF`)**: `EventManyBombs!` -> nếu có `ability 5` & chưa có Goal `9`, xóa subgoals & đẩy `CAIGoalStupid` (`76 B`).
  - **`case 5` (`sub_78F3D1`)**: `IAIAbleObject::vt+124()` -> nếu có `ability 12` (Event NPC) & chưa có Goal `16` & `!vt+148()`, tung `1%` -> đẩy `CAIGoalProvocation` (`32 B`, `800/30 = 26 tick`).
  - **`case 6` (`sub_790829`)**: **All-Humans-Dead Dumb-Down / Handicap** (gửi từ `CAIBattleComponent::sub_784954` khi hết người chơi sống) -> xóa `CAIBattleAbility`, nạp cấu hình yếu tối đa (`ab 5=(4,1,200), ab 2, ab 3, ab 6=(7,7,1), ab 7=(5,7,2000), ab 8=(90,10,2000), ab 11=(0,-1,-1)`) và đẩy `CAIGoalStupid` để bot đánh nhau xong nhanh!
  - **`case 7` (`sub_790932`)**: Phát hiện Stalker (`sub_78F64A` khi `v6[0]==1`) -> xóa subgoals, gọi `FindPath(9)`, đẩy `CAIGoalAvoidStalker` (`80 B`).
  - **`case 8` (`sub_7909AC`)**: Đổi vị trí khẩn cấp -> xóa subgoals, đẩy `CAIGoalMoveAside` (`76 B`).
- Các hàm phụ đã đọc rõ: **`sub_790697(min, max)`** chọn ngẫu nhiên 1 phần tử trong vector theo dải `[min, max]`; **`sub_790E77`** là `CAIGoalThink::Process` (gọi `Arbitrate`, `ProcessSubgoals`, xử lý bit `0x2000 -> sub_78F64A`, `DangerMove` `sub_78FC94`, `Shield` `sub_790CB5`, `ItemNiddle` `sub_790D50`, `PushBlockTick` `sub_78F3A5`, và gọi `sub_790A19` 6×Stupid nếu `Escape` fail `v3 == 2`); **`sub_790F9E`** chọn ngẫu nhiên 1 ô kề đi được (bảng offset `dword_C7B890..C7B8A8`) tạo đường đi 2 điểm.

### 5.3. Hằng `.rdata`, `CAIBattleClientUtil`, `this[19]` Stuck Monitor & UI Assets Đã Giải
- **`flt_C10674` = `4294967296.0f` (`2^32`, `0x4F800000`)**: hằng bù x87 chuyển `uint32 -> double` (xác nhận tại `sub_409BAD` & `sub_789105`). Công thức `IsManyBombs` (`sub_789105`): `ratio = min(1.0, (30 * elapsed_ticks) / (1000 * p2))`, `threshold = p0 - (int)((p0 - p1) * ratio)`.
- **`dword_C10540` = `""` (chuỗi C rỗng `\0`)**: xác nhận tại `ca_part2.c:541205` (`strlen(&dword_C10540)` + `std::string::assign`).
- **`dword_E34048[0..39]`** (`ca_part2.c:541205..541380`): mảng `std::string[20][2]` cho 20 NPC (`20..39`) × `[unlocked_sprite, locked_sprite]`: mùa 0–1 (`20..23`) = `Prepare/AIBattle_SelChara*/HidChara*`; Event NPC (`24..27`, `36..39`) = `""`; mùa 2 (`28..31`) = `Prepare/AIBattleSeason2_{Sel,Hid}Chara_Boy01..04`; mùa 3 (`32..35`) = `Prepare/AIBattleSeason2_{Sel,Hid}Chara_Girl01..04`.
- **`CAIBattleComponent::this[19]` (`16 B`)**: **`std::vector<Entry20B>` AI Stuck/Idle Monitor** (`sub_7920B4`, `sub_791E40`, `sub_791CBC`, `sub_791959`). Mỗi phần tử 20 byte chứa `(shared_ptr<CAIBattlePlayer>, last_move_ms, last_x, last_y)`. Nếu bot không đổi tọa độ quá `0x2710` (**`10.000 ms`**) và không ở Goal `13=Wait` / `11=MoveOneDir` / `vt+148()`, gọi `sub_58D4DA` (log cảnh báo debug đã bị strip ở release; tương tự nhánh `v12==4/7` gọi `sub_791B72/B4E`).
- **`CAIBattleClientUtil` (`sub_67AE85`, `sub_67AC59`)**:
  - `this[1..20]` (`40, 40, 40, 40, 40, 40, 45, 40, 55×8, 0, 79, 0, 0`) & `sub_67AD7A(season, npc_id)` (`40` mùa 0..1, `55` mùa 2..3) = **Bomb skin/type ID** truyền vào `IGridBaseBombUseAbleObject::vt+96` (`sub_6E3A23` @ `ca_part1.c:597447`).
  - `sub_67ADBB(season, npc_id)` (`101` mùa 2 NPC `28..31`, `102` mùa 3 NPC `32..35`) = **Equip slot `6` cosmetic ID** (`sub_8E8C15(slot, -1, 6, v7)` @ `ca_part1.c:582323`).
  - `sub_67AD3E(season, npc_id)` (`14` mùa 0..1, `8` mùa 2..3) = **Prepare-slot avatar badge/flag ID** truyền vào `sub_651AAF` (`ca_part1.c:582442`).
  - `sub_67AB62`/`67ABDC`/`67AF89`/`67B03C`: tạo key thoại AI `"AIBattleSay_Prepare_%d_%d"`.
- **`.rdata` arrays (`sub_96EF69`, `sub_64DCB7`)**:
  - `dword_E54644[0..6]` = **`[3, 10, 52, 109, 163, 226, 43]`** (khớp 100% mảng badge trong `ai_battle_util.gd`, nhưng cần bỏ clamp `0..4`).
  - `dword_E34028[0..7]` (`this[62] = dword_E34028[2 * season_id + is_lose]`) = **`[0, 1, 0, 1, 2, 3, 4, 5]`** (chỉ số frame nền `Dlg_Result_Back` cho mùa 0..3 thắng/thua).
- **UI Strings & `.rdata` Speech Tables (`ai_unknown_07`)**:
  - `aAibattleseason_2..10`: `_2="AIBattleSeason2_SantaTip_Win"`, `_3="AIBattleSeason2_StalkerTip_Win"`, `_4="AIBattleSeason2_SantaTip_Lose"`, `_5="AIBattleSeason2_StalkerTip_Lose"`, `_6="AIBattleSeason2_ResultMsg_AllOpen"`, `_7="AIBattleSeason2_1PPoint"`, `_8="AIBattleSeason2_2PPoint"`, `_9="AIBattleSeason2_ResultMsg_2P"`, `_10="AIBattleSeason2_ResultMsg_1P"`.
  - `aAibattlecannot*`: `0xC53BDC="AIBattleCannotOpenSlot"`, `0xC53BF4="AIBattleCannotCloseSlot"`.
  - `dword_E3B868[0..15]` (`sub_BFF746`): 16 key thoại thường `AIBattleSay_{Starting,Playing,SelfLockedIn,EnemyLockedIn,AIDie,UserDie,AIUseItemNeedle,AIUseItemShield,AIUseItemSpring,AIWin,AILose,AIDraw,StalkerIn,SantaIn,MoveOneDir,MoveOneDirSanta}_%d_%d`.
  - `dword_E3BA28[0..13]` (`sub_BFFA35`): 14 key thoại CAHero (13 key đầu trừ `SantaIn`, + `MoveOneDir`, hậu tố `_CAHero_%d_%d`).
  - `dword_E3AE68/6C[16][20]` (`sub_67AB62`): bảng `[event 0..15][npc 20..39]` cặp `{chance_pct, variant_count}`. Các mục khác 0:
    - ev `0`: `(26,100,8), (27,100,3), (36,100,1), (37,100,5), (39,100,1)`
    - ev `1`: `(26,100,7), (27,100,7), (36,100,2), (37,100,5), (39,100,3)`
    - ev `2`: `(26,100,8), (27,100,2), (37,100,5)` | ev `3`: `(26,100,8), (37,100,5)` | ev `4`: `(26,100,8), (27,100,2), (37,100,5)`
    - ev `5`: `(20,10,1), (21,20,1), (22,15,1), (23,5,1), (37,100,5)`
    - ev `6`: `(20..23,70,1), (37,100,5)` | ev `7`: `(20..23,70,1)` | ev `8`: `(20..23,70,1)`
    - ev `9`: `(20,10,1), (21,2,1), (22,5,1), (23,7,1), (26,100,8), (27,100,2), (37,100,5)`
    - ev `10`: `(20,35,1), (21,25,1), (22,30,1), (23,20,1)` | ev `11`: `(26,100,8), (27,100,2), (37,100,5)`
    - ev `12,14`: `(26,100,8), (27,100,2), (28..35,100,2)` | ev `13,15`: `(28..35,100,2)`
- **UI Assets đã khớp 1:1 với `assets_compact.txt`**: `aDialogDlgmissi_0` -> `fx/Dialog/DlgMissionAIBattle/`, `aItemLiquidmedi` -> `fx/Item/LiquidMedicine/`, `aRpgRpgHidemapf` -> `fx/RPG/RPG_HideMapFavorite/`, `aAibattleDlgRes*` -> `fx/AIBattle/Dlg_Result_{Back,CharBack,StalkerTip}/`, `aEffectAibattle.._3` -> `fx/AIBattle/Effect_{Hurrah,Start}_{Girl,Boy,Stalker}/`.

---

## 6. Bảng Trạng Thái 7 Mục `UNKNOWN` Sau Khi Giải

| ID | Trạng thái | Đã giải được từ `ca_part1.c` / `ca_part2.c` / `assets_compact.txt` | Phần còn lại thực sự `UNKNOWN` (cần IDA `.rdata` / Server) |
| :--- | :---: | :--- | :--- |
| **`ai_unknown_01`** | **RESOLVED** *(44/44 slot + 6 vtable)* | Giải đầy đủ 44/44 slot `IAIAbleObject` (`vt+0..+172`, gồm `vt+88 sub_594E2C/7578CE`, `vt+140 sub_599CAA/757995`, `vt+144 sub_599726/757998`, `vt+164 sub_59C2B2/5B12D8/758CD3`, `vt+168 nullsub_291/758E88`, `vt+172 sub_41E602/757F48`) & 6 vtable `.rdata` (`0xC33AEC`, `0xC34834`, `0xC60254`, `0xC613AC`, `0xC5B0B4`, `0xC65EA4`). | Đã giải xong phía client (0 unknown). |
| **`ai_unknown_02`** | **RESOLVED** *(Hành vi 100%)* | Giải 100% layout vtable `CAIGoal` (14 slot), `CAIGoalEvaluator` (3 slot), toàn bộ 8 case `CAIGoalThink::HandleMessage` (`sub_790C15`), `sub_790697`, `sub_790829`, `sub_790E77`, `sub_790F9E` (mục 5.2). | Không còn unknown về logic; chỉ cần dump `.rdata` nếu muốn ghi địa chỉ từng override trên 17 lớp con. |
| **`ai_unknown_03`** | **RESOLVED** *(6/6 mục `.rdata`)* | Giải xong `flt_C10674 = 4294967296.0f`, `dword_C10540 = ""`, `dword_E34048[20][2]`, 5 chuỗi `aEffectAibattle.._3`, **`dword_E54644[0..6] = [3,10,52,109,163,226,43]`**, và **`dword_E34028[0..7] = [0,1,0,1,2,3,4,5]`** (mục 5.3). | Đã giải xong phía client (0 unknown). |
| **`ai_unknown_04`** | **CONFIRMED DEAD** *(Client)* | Quét toàn bộ `0x780380..0x781650`: `sub_78039F() == 0`, chỉ còn `std::map` boilerplate & dọn bộ nhớ (`sub_78143D`/`sub_78151E`); không còn thuật toán nào trong `ca_unpacked.exe`. | Logic gốc (nếu đã chuyển lên server hoặc bị gỡ bỏ) -> đánh dấu **tự định nghĩa / server-side**. |
| **`ai_unknown_05`** | **PARTIAL** *(Client đã giải; Server vẫn UNKNOWN)* | Giải rõ `sub_781BFE` = broadcast bom nội bộ event `0` giữa các AI; `CCmdStageAIBattleSeason2LevelUp(149,81,season,npc_id)` là Stage UI popup & ngưỡng mở khóa NPC tính tại client bằng `sub_96FFBD`/`sub_96F4AE`. | Quy tắc **server-side**: công thức thưởng Lucci/EXP AI Battle, tỉ lệ & điều kiện server spawn Event NPC (`24..27, 36..39`), gói điểm mùa từ server. |
| **`ai_unknown_06`** | **RESOLVED** *(Hành vi 100%)* | Giải xong `CAIBattleComponent::this[19]` = **AI Stuck/Idle Monitor** (`vector<Entry20B>`, ngưỡng `10.000 ms`, mục 5.3); xác nhận 100% Goal ID `15` không tồn tại trong toàn bộ `ca_part1.c` + `ca_part2.c`. | Tên class C++ gốc của `this[19]` (không có vtable/RTTI) & tên lịch sử của Goal ID `15` đã xóa. |
| **`ai_unknown_07`** | **RESOLVED** *(Client strings & `.rdata`)* | Giải 100% `CAIBattleClientUtil`, UI sprites, 9 key `aAibattleseason_2..10`, 2 key `aAibattlecannot*`, 16 key `dword_E3B868`, 14 key `dword_E3BA28`, và toàn bộ bảng `{chance_pct, variant_count}` `dword_E3AE68/6C[16][20]` (mục 5.3). | Text dịch localization nằm ngoài exe (file `FxLang` riêng). |
