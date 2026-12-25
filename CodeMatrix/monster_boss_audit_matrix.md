# Monster & Boss Branch Audit Matrix (`ca.exe` IDA Export + Google Drive vs Godot `Client/`)

- **Nguồn C Pseudocode (Drive `pseudocode.txt`)**: `1bsSCrYaMaXddenFEDL5te-lGH8etnHpu` (`index.txt` 78,437 dòng, `strings.txt`, `ca_class_registry_traced.json`) đối chiếu cùng `ca_part1.c` / `ca_part2.c` (`func_index.json` 77,500 hàm).
- **Nguồn Assets & Registry (Drive `assetsref.txt`)**: `1c5JaZBb3dtOpDeSaGTJNq4Do98GTtX6o` (`fx/ObjectTable/ObjectTable/objecttable.json`, `fx/Monster/`, `fx/MonsterSeason2/`, `fx/IamBoss/`, `fx/Dialog/`, `fx/Game/`, `fx/Item/`, `fx/RPG/`, `fx/WhiteAngel/`) đối chiếu cùng `assets_compact.txt`.
- **Phạm vi Audit sau đợt hoàn thiện (2026-12-24)**: **119 mục** (119 file GDScript thật đang có — **`0 MISSING_IN_GODOT`**). Đã xóa 13 shell bịa tên trong `mon2_ui/` và thay bằng 13 class RTTI `CMon2*ComponentUI` thật, đồng thời truy ra cả 7 class cuối qua Drive `calls.txt` / `strings.txt` (`failed.txt` trên Drive = `0 byte`).
- **Kiểm tra tĩnh tự động (sau đợt 4)**:
  - Duplicate `class_name` trong toàn bộ `Client/sim/`: **0**.
  - Chuỗi IDA thô (`"a[A-Z]..._\d+"`) trong 119 file: **0**.
  - Chuỗi asset chưa xác thực trên Drive (`OT=False` & `AC=False`): **0**.
  - Tham chiếu treo tới 13 class `Mon2*ComponentUI` bịa đã xóa (ngoài `.godot/` cache & `specs/` cũ): **0**.
  - Anchor `@orig_method: 0x...` khớp Drive `index.txt`: **242 / 242** (1 wildcard `0x0071B0xx` tại `iam_boss_component.gd:108`).
  - Môi trường kiểm thử: **Không có `godot`/`godot4` CLI** (`NO_GODOT`), chưa chạy được test runtime headless.

---

## 1. Tóm tắt kết quả Audit (hiện tại)

| Nhóm đánh giá | Đợt 1 | Đợt 2 (P0/P1) | Đợt 3 | Hiện tại (đợt 4) | Ghi chú |
|---|---:|---:|---:|---:|---|
| **VERIFIED** | 6 | 12 | 12 | **13** | 6 file gốc + 6 file banner/HP/collide + `CGOIamBossBigBombEffect` (xác minh 1-1 RTTI/vftable/dtor/ctor trên Drive). |
| **BUG** (P0 / P1) | 30 | 0 | 0 | **0** | Không còn lỗi P0/P1 đã biết (cả `modes/go_wriggle_mon.gd`, `npc_trigger.gd:24`, và sibling `modes/go_snowball_big_snow_effect.gd` đã sửa sạch). |
| **PARTIAL** | 31 | 54 | 90 | **96** | +13 `CMon2*ComponentUI`, +17 monster/boss, +6 UI/effect đợt 3, +6 class còn lại đợt 4 (`CGOIamBossBigBombEffect` đã nâng lên `VERIFIED`). |
| **FABRICATED_SHELL** | 13 | 13 | 0 | **0** | Đã xóa toàn bộ 13 file bịa. |
| **INVENTED_CLASS** | 9 | 10 | 10 | **10** | 7 `*MonCollider`, `CNpcCollideStrategyFactory`, `CNpcCollisionChecker`, và shim `go_monster.gd`. |
| **MISSING_IN_GODOT** | 43 | 43 | 7 | **0** | Đã truy ra cả 7 class cuối qua Drive `calls.txt` / `strings.txt` / RTTI order. |
| **Tổng cộng** | 132 | 132 | 119 | **119** | |

---

## 2. Thay đổi chính đã thực hiện trong đợt 3

### 2.1. Thay 13 shell bịa `mon2_ui/` bằng 13 class RTTI thật (`ca_part1.c:sub_524FA6`)
Đã xóa 13 file cũ (`mon2_{damage,death,death_total,exp,guild_point,kill,kill_total,lucci,mission,play_time,player_info,rescue,result}_component_ui.gd`), tạo 13 class thật kế thừa `IMon2ResultUI`, và nối vào `Client/sim/monster/mon2_ui/mon_season2_result_dlg.gd` (giữ nguyên `components.size() == 13` khớp `test_matrix_batches_004_019.gd`):
- `mon2_avartar_component_ui.gd` (`CMon2AvartarComponentUI`, `sub_524FA6` case 0)
- `mon2_pet_component_ui.gd` (`CMon2PetComponentUI`, `sub_523578`, case 1)
- `mon2_self_player_name_component_ui.gd` (`CMon2SelfPlayerNameComponentUI`, `sub_523EE7`, case 2)
- `mon2_rank_texture_component_ui.gd` (`CMon2RankTextureComponentUI`, `sub_524FA6` cases 3/17)
- `mon2_simple_texture_component_ui.gd` (`CMon2SimpleTextureComponentUI`, `sub_524FA6` cases 4/14/15/18)
- `mon2_self_number_component_ui.gd` (`CMon2SelfNumberComponentUI`, `sub_524FA6` cases 6/7/9)
- `mon2_self_exp_component_ui.gd` (`CMon2SelfExpComponentUI`, `sub_524FA6` case 8)
- `mon2_bonus_texture_component_ui.gd` (`CMon2BonusTextureComponentUI`, `sub_524622`, cases 12/13)
- `mon2_player_name_component_ui.gd` (`CMon2PlayerNameComponentUI`, `sub_523F2E`, case 16)
- `mon2_simple_number_component_ui.gd` (`CMon2SimpleNumberComponentUI`, `sub_524FA6` case 19)
- `mon2_other_exp_component_ui.gd` (`CMon2OtherExpComponentUI`, `sub_524FA6` case 21)
- `mon2_lucci_box_component_ui.gd` (`CMon2LucciBoxComponentUI`, `sub_524FA6` case 22)
- `mon2_simple_text_component_ui.gd` (`CMon2SimpleTextComponentUI`, `sub_520F8A`, default case)

### 2.2. Refactor base cho 2 controller Missile (`sub_6E1585` = `IEffectRegister`)
- `Client/sim/monster/mon_season2_npc_missile.gd`: `extends GameObject` → **`extends IEffectRegister`** (`Client/sim/system/i_effect_register.gd`), giữ API `pos_x/pos_y/is_valid/set_pos/set_valid/launch/get_cell/step_missile` tương thích `MonsterComponent`.
- `Client/sim/monster/mon_season2_player_missile.gd`: `extends GameObject` → **`extends IEffectRegister`**.
- `Client/sim/monster/go_mon_season2_player_missile.gd`: sửa `_controller.state` → `_controller.move_dir` cho khớp base mới.

### 2.3. Port 17 Monster/Boss RTTI & nối vào `NpcObjectFactory`
Tạo 16 file mới (skeleton chuẩn parent C++, ctor/dtor anchor, field defaults từ C — không bịa asset hay skill) và sửa `modes/go_wriggle_mon.gd` sẵn có:
- `GONpcLargeGourd` (`sub_764174` → `GONpcAttackMon`, type 31)
- `GONpcLargePooPoo` (`sub_7642CA` → `GONpcBasicMon`, type 32)
- `GONpcPudadakMon` (`sub_765411` → `GONpcBasicMon`, type 7)
- `GONpcSealMon` (`sub_765F86` → `GONpcAttackMon`, type 8)
- `GONpcSmallRobot` (`sub_7663A3` → `GONpcIceMon`, type 12)
- `GONpcSnowBearMon` (`sub_44B344` → `GONpcAttackMon`, type 47)
- `GONpcSnowMon` (`sub_44CC40` → `GONpcBasicMon`, type 49/50)
- `GONpcStarFishMon` (`sub_767938` → `GONpcBasicMon`, type 19/28/34)
- `GONpcZzolmanMon` (`sub_7695A7` → `GONpcBasicMon`, type 33)
- `GOWriggleMon` (`Client/sim/modes/go_wriggle_mon.gd`, `sub_7A5579` → `GONpcObject`, type 16..18 — **đã gỡ asset bịa `"Wriggle/WriggleMon"` & gỡ neo dtor `0x007A570B` khỏi `burrow_to`**)
- `GONpcMonSeason2Kuo` (`sub_7D7895`, type 35), `MKuo` (`sub_7D7CE3`, type 36), `RKuo` (`sub_7D7ABC`, type 37), `Riguner` (`sub_7D7F36`, type 38), `SFlower` (`sub_7D8204`, type 39), `Sancho` (`sub_7D8367`, type 41), `Monkey` (`sub_7D86A1`, type 42) → tất cả `extends GONpcMonSeason2BasicMon`.
- `Client/sim/monster/npc_object_factory.gd`: dispatch trực tiếp đủ 17 subclass thay cho fallback `GONpcBasicMon`.

### 2.4. Port 6 UI / Effect RTTI có C ctor & Drive asset xác thực
- `Client/sim/modes/go_npc_captain_start_effect.gd` (`CGONpcCaptainStartEffect`, `sub_442EFB`, `WhiteAngel/Start` `0xC155E4` — Drive OT=True)
- `Client/sim/modes/go_npc_captain_chat_window.gd` (`CGONpcCaptainChatWindow`, `sub_4438EE`, `WhiteAngel/ChatWindow_{Right,DarkHero,Left,WhiteAngel}` `0xC15740..0xC15798` — Drive fx/)
- `Client/sim/monster/go_zzolman_display_effect.gd` (`CGOZzolmanDisplayEffect`, `sub_7BD071`, `Game/ZzollStart` `0xC66A08` — Drive fx/)
- `Client/sim/monster/go_rpg_damage_effect_boss_critical.gd` (`CGORPGDamageEffectBossCritical`, `sub_9BF899` → `sub_9BF3BE` → `GameObject`)
- `Client/sim/monster/mon2_ui/mon_season2_gui.gd` (`CMonSeason2GUI`, `sub_7DD3C0`)
- `Client/sim/monster/mon2_ui/mon_season2_gui_1p.gd` (`CMonSeason2GUI1P`, `sub_7E834E`, theo quy ước `MonSeason2GUI2P`)

### 2.5. Truy tìm trên Drive (`calls.txt` / `strings.txt` / `failed.txt` = 0 byte) & port 7 class cuối (đợt 4)
Cả 7 class còn thiếu trước đó đều đã có trong decompile trên Drive (vftable không được đặt tên nên bị trượt khi grep tên):
- `Client/sim/modes/start_ready_iam_boss_image.gd` (`CStartReadyIamBossImage`, `sub_583B95`, `off_C329AC`, pos `(117, 131)`, `IamBoss/IamBossStart` `0xC32A30` — Drive fx/)
- `Client/sim/modes/result_iam_boss_image.gd` (`CResultIamBossImage`, `sub_583CE4`, `off_C32A6C`, pos `(187, 442)`, `IamBoss/result_win` `0xC32AF0` & `IamBoss/result_lose` `0xC32A48` — Drive fx/)
- `Client/sim/monster/golem_run_life_ui.gd` (`CGolemRunLifeUI`, `sub_7DD0C7`, `off_C6A92C`, truy qua `calls.txt`: `sub_7B5B87 -> sub_7B5D86 -> sub_7B61B3 -> sub_7B642C -> sub_7B699B -> sub_7DD0C7`, `Game/BonusLife` & `Game/BonusLife_Bg` — Drive fx/)
- `Client/sim/monster/mon_season2_skill_provider.gd` (`CMonSeason2SkillProvider`, `sub_57017F`, `off_C2E024`, truy qua `calls.txt`: `sub_7DAACE -> sub_7DB07E -> sub_7DB2D3 -> sub_7DB492 -> sub_7DB58A -> sub_7DB601 -> sub_57017F`, `extends ISkillComponentInfoProvider`, 4 slot `i + count * (rand() % 20)`)
- `Client/sim/monster/bomber_npc_trigger.gd` (`CBomberNpcTrigger`, `sub_577584`, `off_C2F918`, dtor `sub_577559`, `extends NpcTrigger`)
- `Client/sim/monster/script_object_npc_trigger.gd` (`CScriptObjectNpcTrigger`, `sub_7E1FC7`, `off_C6B4D8`, dtor `sub_7E1FFA`, `extends NpcTrigger`)
- `Client/sim/modes/go_iam_boss_big_bomb_effect.gd` (**`VERIFIED`**, `CGOIamBossBigBombEffect`, `sub_576470` `code_0146.c:261-289`, dtor `sub_57581B` `code_0145.c:1681`, thunk `sub_575846`, scalar dtor `sub_575E63`, `*this=off_C2E714`, `this[2]=loc_C2E707+5`, `extends GOBomberEffect`, `Game/SnowBallBigSnow` OT id=`466`, `set_state_and_reset` `sub_58D3E9`, SFX `0->339`/`1->340` `sub_6734D5` — khớp 1-1 bảng RTTI/dtor/ctor across 14 class liên tiếp `0xE2D1AC..0xE2D3B0`; ghi chú trung thực: `sub_576470` có **0 direct callers** trong `ca_part1.c`/`ca_part2.c`/Drive `calls.txt`).
- Sửa kèm: `Client/sim/monster/npc_trigger.gd:24` gỡ neo sai `0x00577584` khỏi `check_proximity()`; `Client/sim/modes/go_snowball_big_snow_effect.gd` đổi parent `GameObject` → `GOBomberEffect`, gỡ asset bịa `"SnowBall/BigSnow"` → `"Game/SnowBallBigSnow"` (OT id=`466`), sửa neo ctor `sub_5763D7`/dtor `sub_5757E8`, thêm SFX `0/1/2 -> 339/340/517`.

---

## 3. Hạng mục còn lại chưa đụng (ghi nhận trung thực)

- **`Client/sim/monster/script_object.gd` (1,261L)**: giữ nguyên chưa tách thành 12 file vì các hàm `_exec_*` / `_step_pattern_*` phụ thuộc chéo nội bộ và môi trường hiện tại không có Godot CLI (`NO_GODOT`) để kiểm tra lỗi cú pháp/vòng phụ thuộc.
- **Các hàm `TODO_VERIFY`** trong 96 file `PARTIAL` và đồng bộ `Client/specs/port_manifest.json` / `Client/specs/PORT_STATUS.md`.
- **Kiểm thử runtime**: môi trường hiện không có `godot`/`godot4` CLI (`NO_GODOT`), chưa chạy được test runner headless.

