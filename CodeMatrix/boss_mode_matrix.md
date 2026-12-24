# Ma Trận Reverse-Engineering & Đối Chiếu Godot: Chế Độ Boss (`MODE_MONSTER` / `MODE_MONSTER_SEASON2` / `CStageClearComponent` / `CMonSeason2Component` / `CIamBossComponent`)

> **Nguồn kiểm chứng:** `ca_part1.c`, `ca_part2.c` và mã nguồn Godot `Client/`.
> **Nguyên tắc Evidence-Only:** Mọi hằng số, nhánh rẽ, packet ID, tọa độ UI, component ID và hành vi chỉ được ghi nhận khi có neo hàm C trực tiếp (`@c_ref`). Toàn bộ luật tính sát thương, AI quái, điều kiện qua màn/rớt đồ, điểm thưởng do server quyết định và không có trong client binary được gắn rõ nhãn **`SERVER_AUTH` / `UNKNOWN`**.

---

## 1. Phân Loại & Ánh Xạ Chế Độ Boss Trong `ca.exe`

Trong `ca.exe`, khái niệm "Chế độ Boss" không phải một chế độ đơn lẻ mà trải qua nhiều `mode_id`, `map_theme_id`, `CComponent`, `CGameStrategy` và lớp kết quả:

| Thành Phần | Giá Trị / Class C++ | Neo C (`@c_ref`) | Ghi Chú Luật Gốc |
| :--- | :--- | :--- | :--- |
| **Lobby Mode 14** | `MODE_MONSTER` (`14`) -> `CStageClearComponent` (`case 14`, `208 B`) | `sub_73D4B0` (`ca_part1.c:674576-674580`), `sub_755F54` (`ca_part1.c:696025`) | Boss/StageClear cổ điển, GolemRun (`131, 134, 247`), Antarctic (`244`), event themes |
| **Lobby Mode 19** | `MODE_MONSTER_SEASON2` (`19`) -> `CMonSeason2Component` (`case 22`, `sub_7DB11E`) | `CGameStage::sub_70C092` (`ca_part1.c:633040-633135`), `CStageClearLobbyStrategy::sub_6B9867` (`ca_part1.c:564131-564134`) | `sub_70C092` đổi sang `22` theo `sub_988CCC(map_theme)` (`113, 115`) |
| **Lobby Mode 27 / Theme 137** | `CIamBossComponent` (`case 27`, `sub_4A962B`) | `sub_70C092` (`ca_part1.c:633045-633046`), `sub_4A962B` (`ca_part1.c:137948`) | Khi `map_theme == 137` trong `sub_70C092` bị ép sang `case 27` |
| **Override `CComponent` theo `map_theme`** | `137 -> 27`<br>`sub_988CCC (113, 115) -> 22`<br>`118` hoặc `sub_988BAD (131,132,134,136) -> 14`<br>Bonus (`a3 == 1`): `95 -> 14`, `96 -> 20` | `CGameStage::sub_70C092` (`ca_part1.c:633040-633135`), `sub_988BAD` / `sub_988CCC` (`ca_part2.c:269128-269148`) | `mode` chỉ là đầu vào ban đầu; `sub_70C092` cho phép `map_theme` override lại `CComponent` |
| **Override `CGameStrategy`** | `sub_988CCC(map_theme)` -> `CMonSeason2GameStrategy` (`sub_7E6E5C`) | `CGameStage::sub_700F05` (`ca_part1.c:623376-623444`) | Quyết định HUD/tương tác màn chơi Monster Season 2 |
| **Phân biệt `MODE_RPG (17)`** | `CRPGComponent` + `CRPGGameStrategy` + `CGameWnd[0..2]` | `sub_70139A` (`ca_part1.c:623554`), `sub_6D0A68` (`ca_part1.c:580865`) | Chế độ RPG riêng, không dùng chung HUD skill bar hay cổng dịch chuyển cho Boss StageClear |

---

## 2. Phase 1: Prepare & Chọn Map

| Bước / Thực Thể | Hành Vi Đúng Trong C (`ca.exe`) | Neo C (`@c_ref`) | Đối Chiếu Godot `Client/` | Kết Luận |
| :--- | :--- | :--- | :--- | :--- |
| **Chọn Mode ở Lobby** | `CStageClearLobbyStrategy::sub_6B9867`: lặp từng kênh, chỉ chọn mode `19` nếu `sub_9B73AF(i) && sub_8DAD14()`, ngược lại chọn `sub_9B72D1(i)`; gửi packet `77` | `ca_part1.c:564083-564154` | `StageClearLobbyStrategy` (`client/sim/meta/lobby/stage_clear_lobby_strategy.gd:9`) hardcode `MODE_MONSTER_SEASON2 (19)`; `StageFlowUI` (`client/view/runtime/stage_flow_ui.gd:11-12, 40`) gán nút `5107` tạo `MODE_MONSTER (14)` | **SAI / BỊA** |
| **Tạo Strategy Chọn Map** | `CPrepareStage::sub_6D0A68`:<br>- `mode == 14`: `sub_6477A8` (`CMapSelectStageClearStrategy`)<br>- `mode == 16`: `sub_6477DF`<br>- `mode == 17`: `sub_647816`<br>- `else` (gồm `mode == 19`): `sub_647774` | `ca_part1.c:580834-580870` | `PrepareStage.configure_for_mode` (`client/sim/stage/prepare_stage.gd:154-155`) gộp cả `MODE_MONSTER (14)` và `MODE_MONSTER_SEASON2 (19)` dùng `MapSelectStageClearStrategy` | **SAI** |
| **Lọc Map & Vẽ Ô Map** | `MapSelectStageClearStrategy` trong C chỉ phụ trách vẽ tên map + sao độ khó (`sub_64C890` gọi `sub_64C724`/`sub_6DE74F`), không dùng filter string `"stage"/"season2"/"mon"/"boss"`, không vẽ `"Đánh dấu"` / `"Hạng"` | `CMapSelectStageClearStrategy::sub_64C890` (`ca_part1.c:477810-477889`) | `map_select_stage_clear_strategy.gd:10` bịa `allowed_themes = ["stage", "season2", "mon", "boss"]`; `MapSelectDlgView` (`map_select_dlg_view.gd:99-104, 424-452, 540-559`) gộp chung mode `14/19/16` hiển thị `"Đánh dấu"`, `min_level`, `rank_str` | **BỊA + SAI** |
| **Khung Độ Khó Map ở Prepare** | `CPrepareStage::sub_6D0E43`: với mode `14, 17, 19`, vẽ nhãn `aPredifficulty` và hàng sao qua `sub_6DC39B` dùng `PRE_Img` frame `11` (chỉ hiển thị thông tin độ khó từ map/server, không có nút chọn Easy/Normal/Hard) | `ca_part1.c:581695-581762` | `PrepareStageView` (`prepare_stage_view.gd:36`), `AppContext.pve_difficulty` (`app_context.gd:81`), `Main._load_stage_clear_script_if_needed` (`main.gd:358-384`) tự bịa UI chọn độ khó `1=Easy, 2=Normal, 3=Hard` | **BỊA** |
| **4 Slot Phòng PvE** | Phòng co-op cho 1–4 người chơi thật; không có khái niệm nhồi AI bot bomber vào slot đồng đội | `CPrepareStage::sub_6CF82B` (`ca_part1.c:580102-580230`) | `AppContext.room_bot_count` (`app_context.gd:70`), `MatchController` (`match_controller.gd:676-678`) tự sinh `effective_bots` (AI bomber đồng đội) trong `LAYOUT_PVE_4` | **BỊA + SAI** |
| **Widget Shortcut Map Event** | `CPrepareStrategyStageClear::sub_6D5B3A`: tạo `CMapShortcutWidget` tại `(465, 255)`:<br>- Theme `131, 134, 247`: sprite `aPrepareEventgo*`, command `3900`<br>- Theme `244`: sprite `aAntarcticAntar_2/3`, `aAntarcticResul_1`, command `3901` | `ca_part1.c:584965-585106` | Không có trong `PrepareStageView` hay bất kỳ widget nào của `Client/sim/stage/` | **THIẾU** |
| **Cổng Chặn 2P Golem (`247`)** | `CPrepareStage::sub_6C3557` (khi Start gửi pkt `88`): nếu `theme == 247 && local_players >= 2` -> chặn Start và hiện cảnh báo `a2pcannotenterg` | `ca_part1.c:571839-571864` | Không kiểm tra `theme == 247` với `local_player_count >= 2` trước khi Start | **THIẾU** |

---

## 3. Phase 2: Vào Màn Chơi & Khởi Tạo (`CGameStage` / `CComponent` / `CMapScriptStageClear`)

| Bước / Thực Thể | Hành Vi Đúng Trong C (`ca.exe`) | Neo C (`@c_ref`) | Đối Chiếu Godot `Client/` | Kết Luận |
| :--- | :--- | :--- | :--- | :--- |
| **Chọn `CComponent` theo `mode` + `map_theme`** | `CGameStage::sub_70C092` (và `sub_70C275`):<br>1. `map_theme == 137 -> 27` (`CIamBossComponent`)<br>2. `sub_988CCC(map_theme)` (`113, 115`) `-> 22` (`CMonSeason2Component`)<br>3. `map_theme == 118` hoặc `sub_988BAD(map_theme)` (`131,132,134,136`) `-> 14` (`CStageClearComponent`)<br>4. Bonus (`a3==1`): `95->14`, `96->20` | `ca_part1.c:633040-633147`, `ca_part2.c:269128-269148` | `GameStage.init_stage_for_match` (`game_stage.gd:431`) chỉ gọi `to_cpp_component_case(p_mode)` (không nhận/không xét override theo `p_map_theme_id`); `MatchController.load_map` (`match_controller.gd:483-485`) còn bịa fallback `match_map_theme_id = 113` | **SAI + BỊA** |
| **Time Limit Trận Đấu** | - `CStageClearComponent::sub_7563FC`: mặc định `120000 ms`; theme `244` -> `600000 ms`; themes `131, 134, 247` -> `330000 ms`<br>- `CMonSeason2Component::sub_7DB74D`: `300000 ms` (`this[19] = 300000`) | `ca_part1.c:696321-696337`, `ca_part1.c:816568` | `MatchController` (`match_controller.gd:427, 499, 623, 630`) hardcode `180000 ms` truyền cho `game_context`, `game_stage`, `game_wnd`; còn `stage_clear_component.gd:37-42` có hàm `compute_time_limit_ms` nhưng `match_controller.gd:4519` truyền `0`! | **SAI** |
| **Tham Số Init `CStageClearComponent` & `CMonSeason2Component`** | - `sub_7563FC` nhận `map_type` (`map_theme`), check `sub_71CA34` (`this[20] = 3` nếu có special clear script, ngược lại `1`), cấu hình AddOn 6 `(0, 1, 1, 0)`<br>- `sub_7DB74D` nhận `is_final_stage`, `stage_type` (`113` hoặc `115`), `has_special_script_flag`, `entry_count` (`>= 3` gọi `sub_7DAEAB` đẩy `{0..2, 3, 150}`) | `ca_part1.c:696305-696370`, `ca_part1.c:816088-816115, 816557-816610` | `match_controller.gd:4519` gọi `init_stage_clear(0)` sai `map_type`; `match_controller.gd:4523` hardcode `init_mon_season2(false, MonSeason2Component.STAGE_TYPE_113)` bỏ qua `is_final_stage`, theme `115`, `entry_count`; `match_controller.gd:2650-2662` không xử lý `clear_condition_flag == 3` (`sub_71CA34`) | **SAI** |
| **Nạp `script.xml` (`CMapScriptStageClear`)** | `CStageClearComponent::sub_756F14`: RTTI cast `CMapScript -> CMapScriptStageClear`, đọc UTF-16LE BOM (`FF FE`) / UTF-8 `aClientdataStag` / `aClientdataStag_0`, gọi `sub_7546DF` | `ca_part1.c:696874-697110` | `Main._load_stage_clear_script_if_needed` (`main.gd:344-386`) lọc theo `mode` (`14, 19, 17`) thay vì theo `CComponent`/`map_theme` và thử vòng lặp `[diff-1, diff, 0]`; còn `StageClearComponent.bind_and_load_stage_script` (`stage_clear_component.gd:55-74`) là code chết không được gọi | **SAI** |
| **Banner Bắt Đầu (`Ready` / `BossIn`)** | - `CStageClearComponent::sub_756621`: phân nhánh theo theme `249`, `247` (`aGameGolemrunRe` + SFX `129, 134, 311`), `244` (`aAntarcticAntar_4` + SFX `92, 96, 378`), `sub_988B51` (`116..119,121,122`), `sub_988B7D` (`124..129`), `sub_988DB8` (`131..134,136`), khác thì `sub_587178` + `108` -> `sub_582A3B`<br>- `CMonSeason2Component::sub_7DAD75`: nếu `this[15]` (`is_final_stage`) tạo `CGOMonS2BossIn` + `CGOMonS2FinalReadyImage`, ngược lại `CGOMonS2ReadyImage` | `ca_part1.c:696443-696566`, `ca_part1.c:816041-816085`, `ca_part2.c:269064-269176` | `GameStageView` (`game_stage_view.gd:907`) luôn phát banner `["Game/Start"]`; `MonSeason2Component.spawn_stage_banners()` (`mon_season2_component.gd:94-103`) chỉ tạo object sim và không hề nối sang `GameStageView` để render | **SAI / THIẾU** |
| **Nhạc Nền (BGM)** | Dùng BGM theo map / `<Bgm>` timer trong `CMapScriptStageClear::sub_754AC5` và `CMapActionChageBGM` | `ca_part1.c:695162` | `MatchController` (`match_controller.gd:646-649`) hardcode `"Mp3/boss"` cho `MODE_MONSTER` và `"Mp3/M2_Sand_Normal"` cho `MODE_MONSTER_SEASON2` | **SAI + BỊA** |

---

## 4. Phase 3: Gameplay, Đồng Bộ Packet & HUD Trong Trận

| Bước / Thực Thể | Hành Vi Đúng Trong C (`ca.exe`) | Neo C (`@c_ref`) | Đối Chiếu Godot `Client/` | Kết Luận |
| :--- | :--- | :--- | :--- | :--- |
| **Mô Hình Server-Authoritative vs. Client Tự Giả Lập** | Toàn bộ spawn quái, AI boss, sát thương lên boss, combo, kill count, clear stage, đổi pha boss đều từ **server gửi packet xuống client**:<br>- **Pkt `169`** (`CMonSeason2Component::sub_7DBE7B`, sub `0..7`): spawn boss, skill/missile, sub-object (`sub_7DB35F`), đổi state, action/chết + SFX `358`, `CGORpgDamageEffectBoss` tại `(x-60, y-70)` (`case 6`), đồng bộ HP/shield 4 boss (`case 7`)<br>- **Pkt `541, 542, 543`** (`CComponentAddOnMonster::sub_7C6E46`)<br>- **Pkt `299, 357`** (`CMonsterComponent::sub_7B66EA`, `sub_7B6306`, `sub_7B6090` combo glyph `(x-57, y-70)` + SFX `229`)<br>- **Pkt `340, 580`** (`CStageClearComponent::sub_756CDA`)<br>**`SERVER_AUTH` / `UNKNOWN`:** công thức damage & AI hành vi nội bộ trên server | `ca_part1.c:816980-817213`, `797836-797861`, `782109-782710`, `696767-696822` | `MatchController` tự mô phỏng toàn bộ gameplay tại chỗ: `apply_blast_at_cell` (`match_controller.gd:2594-2604`) tự trừ máu/giết quái, tự bịa FX `"Monster2nd/Effect_MonExplosion00"` (`2602`), `_step_monsters()` (`2689`) tự bước AI; `GONpcObject` (`go_npc_object.gd:346-359`) tự thêm fallback chase AI khi không có script | **SAI CĂN BẢN + BỊA** |
| **Skill Bar RPG Trên HUD** | Chỉ `MODE_RPG (17)` mới dùng HUD RPG / skill bar; `CMonSeason2Component` dùng `CMonSeason2GameStrategy` (`sub_7E6E5C`) | `sub_700F05` (`ca_part1.c:623376-623444`), `sub_70139A` (`623554`), `ca_part1.c:827290-827917` | `game_stage_view.gd:898-904` bật `_rpg_skill_bar` cho cả `MODE_MONSTER` và `MODE_MONSTER_SEASON2` | **SAI** |
| **Thanh Máu Boss (`CMonSeasonBossHP` & `CMonSeason2HpUI`)** | `CMonSeason2Component::sub_7DB4ED` tạo `CMonSeasonBossHP(map_script, game_context)` cập nhật theo packet `169` (`case 7`), vẽ tọa độ chuẩn `(208, 50)` / `(291, 81)` | `ca_part1.c:816398-816450`, `sub_7DD537/sub_7DD5FD` | `MonSeasonBossHP` (`mon_season_boss_hp.gd:1-200`) không được gắn/render trong `GameStageView`; `MonSeason2HpUI` (`mon_season2_hp_ui.gd:6-26`) tự bịa `max_hp = 3` và `set_hp()` | **THIẾU + BỊA** |
| **Mũi Tên Chỉ Quái Còn Sót** | `CStageClearComponent::sub_7569A4` + `sub_756C83` & `CMonSeason2Component::sub_7DB8A1` + `sub_7DBB4D`: khi số quái sống `< 3` và `this[20] == 1` thì vẽ mũi tên `aRpgRpgArrowmyt`, `aRpgRpgArrowsm0`, `aRpgRpgArrowbm0` | `ca_part1.c:696575-696765`, `ca_part1.c:816645-816820` | Không có trong `GameStageView` | **THIẾU** |
| **Bắn Đạn Golem / Theme `132, 136`** | `CStageClearComponent::sub_755902`: cho phép cơ chế bắn đặc biệt tại theme `132, 136` | `ca_part1.c:695705-695770` | Không gắn vào luồng `MatchController` | **THIẾU** |
| **`CIamBossComponent` (Mode `27` / Theme `137`)** | Server gán vai trò Boss/Human/Infectee và HP qua Packet `173(3)` (`sub_4A9860`) | `ca_part1.c:137948-138060` | `IamBossComponent.init_mode` (`iam_boss_component.gd:24-52`) + `match_controller.gd:4486` hardcode `boss_slot = 1, p_boss_hp = 10` (`# TODO_VERIFY`) | **SAI (Hardcode)** |

---

## 5. Phase 4: Qua Màn / Chuyển Màn & Kết Thúc Trận

| Bước / Thực Thể | Hành Vi Đúng Trong C (`ca.exe`) | Neo C (`@c_ref`) | Đối Chiếu Godot `Client/` | Kết Luận |
| :--- | :--- | :--- | :--- | :--- |
| **Qua Màn Trung Gian & Chuyển Màn Liên Tiếp** | - Server gửi **Packet `571`** (`CGameStage::sub_71ADEC`): khi `v33 == 2`, client nạp lại stage mới với map ID `v34`, khôi phục trạng thái bomber & vật phẩm, đóng các result dialog trước đó, rồi gọi `sub_71AD24` gửi **Packet `140(1)`** báo sẵn sàng màn tiếp<br>- Thua màn/round nhận **Packet `572`** (`CGameStage::sub_709D5E`: đặt `this+19700 = 1`, anim `24`, `9973`) | `sub_71ADEC` (`ca_part1.c:644919-645090`), `sub_71AD24` (`ca_part1.c:644888-644916`), `sub_709D5E` (`ca_part1.c:630895-630985`) | **KHÔNG CÓ LUỒNG CHUYỂN MÀN:** `match_controller.gd:4930-4936` hễ `get_alive_monster_count() == 0` là gọi ngay `_finalize_match(RESULT_WIN, "boss_clear")` kết thúc trận luôn! Đồng thời `match_controller.gd:2603, 2731` còn gọi nhầm `activate_all_entrances()` (cổng RPG) khi hết quái; `GameStage.advance_next_stage` (`game_stage.gd:347`) chỉ là stub chưa nối | **THIẾU 100% + SAI** |
| **Win Glyph Khi Thắng StageClear** | `CStageClearComponent::sub_7560FB`: dùng `sub_587987` nếu `this[15]` (`is_final_stage`), ngược lại `sub_5875BF` (khác chữ thắng PvP thường) | `ca_part1.c:696122-696175` | `GameStageView` dùng hiển thị kết thúc chuẩn PvP thông thường | **THIẾU / SAI** |
| **Dialog Kết Thúc Monster Season 2** | `CGameStage::sub_7190C6`: khi `mode_flag == 3`, tạo `CMonSeason2ResultDlg` (`340 B`, `sub_524976`) dùng nền `MonsterSeason2/UI_Mon2Result_BG0` (`aMonsterseason2_2`), layout `(78, 150)` và 14 component `CMon2*` (`sub_524FA6` cases `0..14`) | `ca_part1.c:643555-643910`, `sub_524976` (`ca_part1.c:241248-241302`), `sub_524FA6` (`ca_part1.c:241555-242050`) | `match_controller.gd:4853-4885` tạo `GameResultRewardDlg`; `game_stage_view.gd:2243-2244` truyền `EResultMode.MODE_MONSTER2`, nhưng `GameResultDlgView` (`game_result_dlg_view.gd:154-163`) **không có nhánh `MODE_MONSTER2`** nên rơi về `_` vẽ nền PvP `Game/RewResultDlg01_1p`! Còn `MonSeason2ResultDlg` (`mon_season2_result_dlg.gd`) là dead code | **SAI + THIẾU** |
| **Dialog Kết Thúc Antarctic (`244`)** | `CStageClearComponent::sub_75718C`: theme `244` tạo `CDlgAntarcticResult` và `CDlgAntarcticDailyRecord` | `ca_part1.c:697137, 697162` | Không có trong `Client/` | **THIẾU** |
| **Sự Kiện Horde Challenge Sau Màn 3 / 6** | `CGameStage::sub_7190C6`: kiểm tra `stage_idx + 1 == 3 || 6`, mở popup `aHordeeventChal` và gửi **Packet `184`** khi xác nhận | `ca_part1.c:643881-643912` | Không có trong `Client/` | **THIẾU** |

---

## 6. Tổng Hợp Đối Chiếu Godot `Client/`: Đang Sai / Đang Bịa / Đang Thiếu

### 6.1. Đang Sai (Không Khớp Code C Gốc)
1. **Phân luồng `MODE_MONSTER (14)` vs `MODE_MONSTER_SEASON2 (19)` ở Prepare & Lobby:**
   - `StageClearLobbyStrategy` (`stage_clear_lobby_strategy.gd:9`) hardcode `19`; `StageFlowUI` (`stage_flow_ui.gd:11-12, 40`) tách thủ công thành 2 mode cố định, nút `5107` tạo `14`.
   - `PrepareStage.configure_for_mode` (`prepare_stage.gd:154-155`) cho cả `14` và `19` dùng `MapSelectStageClearStrategy`, sai với `sub_6D0A68` (`mode == 14` dùng `sub_6477A8`, `mode == 19` vào `sub_647774`).
   - `MapSelectDlgView` (`map_select_dlg_view.gd:99-104, 424-452, 540-559`) gộp chung UI `"Đánh dấu"` / `min_level` / `rank_str` với `MODE_AI_BATTLE`.
2. **Thiếu cơ chế override `CComponent` theo `map_theme_id`:**
   - `GameStage.init_stage_for_match` (`game_stage.gd:431`) chỉ xét `p_mode`, bỏ qua `sub_70C092` (`137 -> 27`, `113/115 -> 22`, `118/131/132/134/136 -> 14`, bonus `95->14, 96->20`).
3. **Hardcode thông số khởi tạo trận đấu:**
   - `MatchController` (`match_controller.gd:427, 499, 623, 630`) hardcode `180000 ms` thay vì `120000 / 330000 / 600000 / 300000 ms`.
   - `match_controller.gd:4519` truyền `init_stage_clear(0)`; `match_controller.gd:4523` hardcode `init_mon_season2(false, 113)`.
   - `match_controller.gd:646-649` hardcode BGM `"Mp3/boss"` / `"Mp3/M2_Sand_Normal"`.
   - `Main._load_stage_clear_script_if_needed` (`main.gd:344-386`) lọc XML theo `mode` và loop độ khó thay vì theo `CComponent` / `map_theme`.
   - `IamBossComponent.init_mode` (`iam_boss_component.gd:24-52`) và `match_controller.gd:4486` hardcode `boss_slot = 1, p_boss_hp = 10`.
4. **Tự mô phỏng gameplay ở client thay vì nhận packet server + nhầm cơ chế RPG:**
   - `MatchController` (`match_controller.gd:2594-2604, 2689`) tự tính kill quái, tự chạy AI chase fallback (`go_npc_object.gd:346-359`) thay cho luồng packet `169, 299, 340, 357, 541-543, 580`.
   - `match_controller.gd:2603, 2731` gọi `activate_all_entrances()` (cổng RPG) khi hết quái.
   - `game_stage_view.gd:898-907` bật `_rpg_skill_bar` và luôn hiện banner `["Game/Start"]`.
5. **Kết thúc trận dùng nhầm dialog PvP và kết thúc ngay khi hết quái:**
   - `match_controller.gd:4930-4936` vừa hết quái là `_finalize_match(RESULT_WIN, "boss_clear")`.
   - `game_stage_view.gd:2243-2244` + `game_result_dlg_view.gd:154-163` rơi vào nhánh `_` vẽ nền PvP `Game/RewResultDlg01_1p`.

### 6.2. Đang Bịa (Không Có Trong `ca.exe`)
1. `allowed_themes = ["stage", "season2", "mon", "boss"]` trong `MapSelectStageClearStrategy` (`map_select_stage_clear_strategy.gd:10`).
2. Độ khó `pve_difficulty` (Easy/Normal/Hard do người chơi chọn) và signal `pve_difficulty_selected` (`prepare_stage_view.gd:36`, `app_context.gd:81`, `main.gd:358-384`).
3. Bot đồng đội `room_bot_count` / `effective_bots` trong 4 slot phòng PvE (`app_context.gd:70`, `match_controller.gd:676-678`).
4. Fallback `match_map_theme_id = 113` trong `MatchController.load_map` (`match_controller.gd:483-485`).
5. FX nổ quái `"Monster2nd/Effect_MonExplosion00"` trong `match_controller.gd:2602`.
6. Giá trị `max_hp = 3` và `set_hp()` trong `MonSeason2HpUI` (`mon_season2_hp_ui.gd:6-26`).
7. Fallback chase AI tự đuổi bomber trong `GONpcObject` (`go_npc_object.gd:346-359`) khi không có script.

### 6.3. Đang Thiếu (Có Trong `ca.exe` Nhưng Chưa Nối / Chưa Có Ở Godot)
1. **Luồng chuyển màn qua Packet `571` -> `sub_71ADEC` -> `sub_71AD24` -> Packet `140(1)` và thua màn qua Packet `572` (`sub_709D5E`).**
2. **Nối `MonSeason2ResultDlg` (`MonsterSeason2/UI_Mon2Result_BG0`, 14 component `CMon2*`) vào luồng kết thúc thay cho `GameResultRewardDlg`.**
3. **Dialog Antarctic (`CDlgAntarcticResult` + `CDlgAntarcticDailyRecord` cho theme `244`) & popup Horde Challenge (`aHordeeventChal`, Packet `184` tại stage 3 / 6).**
4. **Nối `MonSeasonBossHP` và `MonSeason2Component.spawn_stage_banners()` (`CGOMonS2BossIn`, `CGOMonS2ReadyImage`, `CGOMonS2FinalReadyImage`) vào `GameStageView`.**
5. **Banner Start theo theme (`sub_756621`: `249`, `247`, `244`, `sub_988B51`, `sub_988B7D`, `sub_988DB8`, `sub_587178`) & Win glyph (`sub_7560FB`).**
6. **Mũi tên chỉ quái khi `< 3` quái sống & `this[20] == 1` (`aRpgRpgArrowmyt/sm0/bm0`).**
7. **Prepare `CMapShortcutWidget` ở `(465, 255)` (cmd `3900 / 3901`) & chặn 2P vào Golem theme `247` (`a2pcannotenterg`).**
8. **Xử lý `clear_condition_flag == 3` (`sub_71CA34`) và gọi `StageClearComponent.bind_and_load_stage_script` trong luồng chính.**

---

## 7. Bảng Kiểm Chứng Nguồn C Bắt Buộc (Mandatory C-Source Verification Table)

| Mục / Thực Thể | Neo Godot (`Client/`) | Neo C Gốc (`@c_ref`) | Trạng Thái |
| :--- | :--- | :--- | :--- |
| Chọn mode StageClear theo kênh (`19` vs `sub_9B72D1`, pkt `77`) | `client/sim/meta/lobby/stage_clear_lobby_strategy.gd:7-10`<br>`client/view/runtime/stage_flow_ui.gd:11-12, 40` | `CStageClearLobbyStrategy::sub_6B9867` (`ca_part1.c:564083-564154`) | Sai / Bịa |
| Chọn `MapSelectStrategy` ở Prepare (`14` vs `19`) | `client/sim/stage/prepare_stage.gd:150-158` | `CPrepareStage::sub_6D0A68` (`ca_part1.c:580795-580920`) | Sai |
| Vẽ item dialog chọn map StageClear & `allowed_themes` | `client/sim/meta/lobby/map_select_stage_clear_strategy.gd:8-10`<br>`client/view/stage/prepare/map_select_dlg_view.gd:99-104, 424-452, 540-559` | `CMapSelectStageClearStrategy::sub_64C890` (`ca_part1.c:477810-477889`) | Bịa + Sai |
| Hiển thị độ khó `aPredifficulty` & sao `PRE_Img` frame `11` | `client/view/stage/prepare/prepare_stage_view.gd:36`<br>`client/sim/runtime/app_context.gd:81` | `CPrepareStage::sub_6D0E43` (`ca_part1.c:581540-581769`) | Bịa |
| 4 slot phòng PvE (không bot đồng đội) | `client/sim/runtime/app_context.gd:70`<br>`client/sim/runtime/match_controller.gd:676-678` | `CPrepareStage::sub_6CF82B` (`ca_part1.c:580102-580230`) | Bịa + Sai |
| Widget shortcut `(465, 255)` themes `131/134/247` & `244` | *(chưa có)* | `CPrepareStrategyStageClear::sub_6D5B3A` (`ca_part1.c:584950-585113`) | Thiếu |
| Chặn 2P vào Golem theme `247` (`a2pcannotenterg`) | *(chưa có)* | `CPrepareStage::sub_6C3557` (`ca_part1.c:571812-571877`) | Thiếu |
| Override `CComponent` theo `map_theme_id` & `CGameStrategy` | `client/sim/game_stage.gd:431`<br>`client/sim/runtime/match_controller.gd:483-485` | `CGameStage::sub_70C092` (`ca_part1.c:633011-633136`), `sub_70C275` (`633139-633147`), `sub_700F05` (`623376-623444`), `sub_988BAD`/`sub_988CCC` (`ca_part2.c:269128-269148`) | Sai + Bịa |
| Time limit StageClear (`120000 / 330000 / 600000`) & nạp XML | `client/sim/mode/stage_clear_component.gd:11-85`<br>`client/sim/runtime/match_controller.gd:427, 499, 623, 630, 4519`<br>`client/view/runtime/main.gd:341-387` | `CStageClearComponent::sub_755F54` (`ca_part1.c:696025`), `sub_7563FC` (`696305-696370`), `sub_756F14` (`696874-697110`), `sub_75535F` (`695462`), `sub_755902` (`695705`) | Sai |
| Khởi tạo `CMonSeason2Component`, `300000 ms`, `sub_7DAEAB`, banners | `client/sim/monster/mon_season2_component.gd:1-117`<br>`client/sim/runtime/match_controller.gd:4523` | `CMonSeason2Component::sub_7DB11E` (`ca_part1.c:816225`), `sub_7DB74D` (`816557-816610`), `sub_7DAD75` (`816041-816085`), `sub_7DAEAB` (`816088-816115`), `sub_7DB601` (`816480`) | Sai + Thiếu |
| BGM màn chơi & `<Bgm>` script | `client/sim/runtime/match_controller.gd:646-649` | `CMapScriptStageClear::sub_754AC5` (`ca_part1.c:695162`) | Sai + Bịa |
| Banner Ready theo theme (`249/247/244/...`) & Win glyph | `client/view/runtime/game_stage_view.gd:907` | `CStageClearComponent::sub_756621` (`ca_part1.c:696443-696566`), `sub_7560FB` (`696122-696175`), `sub_988B51`/`sub_988B7D`/`sub_988DB8` (`ca_part2.c:269064-269176`) | Sai + Thiếu |
| Mũi tên chỉ quái (`< 3` alive & `this[20] == 1`) | *(chưa có)* | `CStageClearComponent::sub_7569A4` / `sub_756C83` (`ca_part1.c:696575-696765`), `CMonSeason2Component::sub_7DB8A1` / `sub_7DBB4D` (`ca_part1.c:816645-816820`) | Thiếu |
| Đồng bộ packet server (`169`, `299`, `340`, `357`, `541-543`, `580`) & tự giả lập AI/kill | `client/sim/runtime/match_controller.gd:2594-2604, 2650-2689, 2731`<br>`client/sim/monster/go_npc_object.gd:346-359` | `CMonSeason2Component::sub_7DBE7B` (`ca_part1.c:816980-817213`), `sub_7DB35F` (`816318`), `CComponentAddOnMonster::sub_7C6E46` (`797836-797861`), `CMonsterComponent::sub_7B66EA` / `sub_7B6306` / `sub_7B6090` (`782109-782710`), `CStageClearComponent::sub_756CDA` (`696767-696822`) | Sai + Bịa |
| HUD `RPGSkillBar`, `CMonSeasonBossHP`, `CMonSeason2HpUI` | `client/view/runtime/game_stage_view.gd:898-904`<br>`client/sim/monster/mon_season_boss_hp.gd:1-200`<br>`client/sim/monster/mon_season2_hp_ui.gd:1-27`<br>`client/sim/monster/mon_season2_game_strategy.gd:1-26` | `CMonSeason2Component::sub_7DB4ED` (`ca_part1.c:816398-816450`), `CMonSeason2GameStrategy` (`ca_part1.c:827290-827917`), `CGameStage::sub_70139A` (`623554`) | Sai + Bịa + Thiếu |
| `CIamBossComponent` (case `27`, pkt `173(3)`) | `client/sim/modes/iam_boss_component.gd:13-88`<br>`client/sim/runtime/match_controller.gd:4486` | `CIamBossComponent::sub_4A962B` / `sub_4A9860` (`ca_part1.c:137948-138060`) | Sai (Hardcode) |
| Chuyển màn liên tiếp (Packet `571 -> 140(1)`) & Thua màn (Packet `572`) | `client/sim/runtime/match_controller.gd:4930-4936`<br>`client/sim/game_stage.gd:347` | `CGameStage::sub_71ADEC` (`ca_part1.c:644919-645090`), `sub_71AD24` (`644888-644916`), `sub_709D5E` (`630895-630985`) | Thiếu 100% + Sai |
| Kết thúc trận (`CMonSeason2ResultDlg`, `CDlgAntarcticResult`, Horde `184`) | `client/sim/runtime/match_controller.gd:4853-4885`<br>`client/view/runtime/game_stage_view.gd:2243-2244`<br>`client/view/stage/result/game_result_dlg_view.gd:154-163`<br>`client/sim/monster/mon2_ui/mon_season2_result_dlg.gd:1-41` | `CGameStage::sub_7190C6` (`ca_part1.c:643485-643912`), `CMonSeason2ResultDlg::sub_524976` (`ca_part1.c:241248-241302`), `sub_524FA6` (`241555-242050`), `CStageClearComponent::sub_75718C` (`697137, 697162`) | Sai + Thiếu |
