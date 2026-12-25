# Game State & Interaction Audit Matrix — 15-Session Remediation Plan

- **Matrix gốc**: `CodeMatrix/game_state_interaction_audit_matrix.jsonl` (98 mục) & `CodeMatrix/game_state_interaction_audit_matrix.md`
- **Nguồn đối chiếu bắt buộc**:
  - `ca_part1.c`, `ca_part2.c` + Drive `pseudocode.txt` (`1bsSCrYaMaXddenFEDL5te-lGH8etnHpu`: `types.h`, `globals.txt`, `vtables.txt`, `strings.txt`, `calls.txt`, `index.txt`, `code_XXXX.c`)
  - `assets_compact.txt` + Drive `assetsref.txt` (`1c5JaZBb3dtOpDeSaGTJNq4Do98GTtX6o`)
- **Quy tắc bắt buộc mỗi phiên**:
  1. Tra cứu mã C & asset manifest trước khi sửa; mọi hằng số/nhánh/công thức đều gắn `@c_ref`.
  2. Không bịa logic, không đoán đường dẫn asset; phần chưa chứng minh ghi `# TODO_VERIFY` / `MISSING_SYMBOL` / `MISSING_ASSET`.
  3. Giữ nguyên tương thích test hiện có trong `Client/tests/` (không phá vỡ test cũ).
  4. Sau mỗi phiên: cập nhật trạng thái vào file `session_XX_*.md` (kèm Bảng kiểm chứng `@c_ref` + bảng Asset), đồng bộ `CodeMatrix/game_state_interaction_audit_matrix.jsonl` & `.md`.

## Danh sách 15 phiên

| Phiên | File task | Phạm vi chính | Trạng thái |
|---:|---|---|---|
| 01 | `session_01_matrix_defects_and_symbols.md` | Sửa lỗi "làm bậy bạ" (CGameOptionDlg đảo ctor/dtor, CComponent base/cases, 4 lớp cha sai, giải 5 file dính symbol IDA `a...`, đồng bộ `@status` & matrix) | `DONE` |
| 02 | `session_02_collision_and_effect_area.md` | Sửa `CCollidingObjectMan`, `CCollisionDetect`, nâng cấp `CEffectArea` & `CCollidingMapObject` theo `ca_part1.c` | `DONE` |
| 03 | `session_03_game_stage_tick_and_interactions.md` | Nâng cấp `CGameStage` (`sub_71BF9A`, `sub_718CF3`, `sub_716B75`, `sub_704AFA`, `sub_704B85`, `sub_702AA6`, `sub_709969`, `sub_70B57D`) | `DONE` |
| 04 | `session_04_game_stage_packets_and_bonus_swap.md` | Port `CGameStage::OnPacket` (`sub_71B631`: pkt 191/141/192/311), `sub_7060B2`, `sub_70C5DC`, `sub_719C5D` | `DONE` |
| 05 | `session_05_game_context_and_session_slot.md` | Nâng cấp `CGameContext` (`sub_6E413C->sub_900317->sub_6EC9E0`, `+12/+16/+24/+40`) & `CGameSessionSlot` (`sub_6ACBB5/6ACCE2`) | `DONE` |
| 06 | `session_06_play_map_and_stage_maps.md` | Nâng cấp `CPlayMap` (`sub_7354FD`, `sub_7266FF`, `sub_72946F`, `sub_720169/8F`, `sub_7264DE/733DEC`), `CGamePlayMap`, `CStageMap`, `CHiddenCatchPlayMap`, `CRPGStageMap` | `DONE` |
| 07 | `session_07_strategies_and_game_wnds.md` | Nâng cấp `CNormalGameStrategy` (`sub_7E936A`), `CRPGGameStrategy`, `CMonSeason2GameStrategy`, `CGameWnd`, `CGameQuestWnd`, `CGameMiniMapWnd`, `CGamePartyWnd`, `CHiddenCatchGameStage` | `DONE` |
| 08 | `session_08_slots_and_result_dialogs.md` | Nâng cấp `CGameSlot`, `CGameSlotAutoEmotion`, `CGameSlotFanfare`, `CGameResultDocument`, `CLuckyCardSelectDlg`, `CWinningResultDlg`, `CRPGGameResultDlg` | `DONE` |
| 09 | `session_09_components_core_and_addons.md` | Nâng cấp `CDefaultComponent`, `CComponentAddOnRevival`, `CComponentAddOnSkill`, `CComponentAddOnMonster`, `CTimebombComponent` | `DONE` |
| 10 | `session_10_components_pvp_modes_batch1.md` | Port C logic cho 7 mode component: `CBula`, `CCaptain`, `CClover`, `CConfusedFight`, `CGoldFlag`, `CHedgehog`, `CKart` | `DONE` |
| 11 | `session_11_components_pvp_modes_batch2.md` | Port C logic cho 8 mode component: `CNpcCaptain`, `CRabbitCatch`, `CSnowBallBonus`, `CSnowBallFight`, `CSurvival`, `CWriggle`, `CZombie`, `CIamBoss` | `DONE` |
| 12 | `session_12_components_special_modes.md` | Port C logic cho 10+ mode component: `CBonus`, `CFighterOfLegend`, `CRPG`, `CSnowBear`, `CSuperFighter`, `CSuperFighter2`, `CTutorial`, `CZzolman`, `HiddenCatch(x3)`, `TakeCareOfEvent` | `DONE` |
| 13 | `session_13_map_actions_remaining.md` | Port 10 `CMapAction` còn `PARTIAL` (`Attack`, `Move`, `Teleport`, `MissileAttack`, `CreateCollidingObj`, `ObjState`, `OrderScript`, `CreateScriptObj`, `EventMessage`, `SquareInit`) + chuỗi `ShowEffect` | `DONE` |
| 14 | `session_14_map_scripts_and_dynamic_map_man.md` | Port 3 `CMapScript` còn `PARTIAL` (`General`, `RPG`, `Wriggle`) + `CDynamicMapMan` (`sub_6DEE48`, `sub_6E06A0`, `sub_6E077C`) | `DONE` |
| 15 | `session_15_views_assets_and_final_audit.md` | Kiểm chứng toàn bộ asset còn `NO_ASSETS_DIR` trên `assets_compact.txt`/Drive, audit `CMainWnd`/`GameStageView`/`GameStageHudView`/`GameResultDlgView`/`MatchController`, chốt bản cuối matrix | `DONE` |
