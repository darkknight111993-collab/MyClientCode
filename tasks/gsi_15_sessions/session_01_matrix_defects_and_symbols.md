# Session 01: Fix Matrix Defects, Inverted Ctor/Dtor, Wrong Parents & Leaked IDA Symbols

- **Trạng thái**: `DONE` (chưa chạy Godot test trên máy thật)
- **File đã sửa**:
  - `Client/sim/hud/game_option_dlg.gd`
  - `Client/sim/meta/quest/game_quest_wnd.gd`
  - `Client/sim/hud/game_result_document.gd`
  - `Client/sim/tile/component_add_on_special_tile.gd`
  - `Client/sim/mode/game_component.gd`
  - `Client/sim/stage/hidden_catch_game_stage.gd`
  - `Client/sim/system/colliding_map_object.gd`
  - `Client/sim/mode/component_add_on_revival.gd`
  - `Client/sim/modes/iam_boss_component.gd`
  - `Client/sim/modes/rabbit_catch_component.gd`
  - Đồng bộ `# @status: partial`: `game_stage.gd`, `mon_season2_game_strategy.gd`, `game_slot.gd`, `rpg_stage_map.gd`, `component_addon_monster.gd`, `timebomb_component.gd`

## Bảng kiểm chứng (`@c_ref`)

| File / Symbol | Neo C (`ca_part1.c` / Drive) | Thay đổi đã xác nhận |
|---|---|---|
| `Client/sim/hud/game_option_dlg.gd` | `sub_5DB3D6` (`L394040-394088`), `sub_5DAF75` (`L393844-393861`), `strings.txt:0xC3953C/550/560` | Sửa đảo ctor/dtor (`_init -> 0x005DB3D6`, `dispose -> 0x005DAF75`), thêm hằng số pool `2x912B`, `2x14x712B`, `c_field_6451..6453`; gắn `# TODO_VERIFY` cho `apply_to_audio`/`open_options`. |
| `Client/sim/meta/quest/game_quest_wnd.gd` | `sub_7E54F0` (`L825184-825228`), `sub_7E55F0` (`L825229-825236`) | Đổi kế thừa `UIDialog -> GameWnd` (`super._init(false)`), port 3 slot `(626, 53+33*i, 149, 29)`, `quest_slot_ids=[-1,-1,-1]`, `dispose()`. |
| `Client/sim/hud/game_result_document.gd` | `sub_6F987B` (`L617490-617630`), `sub_6F9820` (`L617481-617487`) | Tách khỏi `UIDialog -> RefCounted` (C++ là standalone document 58040B), bỏ `open()`. |
| `Client/sim/tile/component_add_on_special_tile.gd` | `sub_485A26` (`IComponentAddOn`) | Đổi kế thừa `RefCounted -> IComponentAddOn`. |
| `Client/sim/mode/game_component.gd` | `sub_73D1FF`, `sub_73C60A` (+16), `sub_73C764` (+20), `sub_73C65E` (+60), `sub_73B7A8` (+100), `sub_73D4B0`, `sub_73D3C2` | Sửa `TOTAL_FACTORY_CASES=27`, thêm `create_hidden_catch_for_case` (28/29/31), port 4 slot base `+16/+20/+60/+100` & `subobjects_36`. |
| `Client/sim/stage/hidden_catch_game_stage.gd` | `sub_47C726`, `strings.txt:0xC1A37C/0xC19FD0` | Thay `aHiddencatchHcL_0`/`aLadderLoadingD` bằng `"HiddenCatch/HC_loading"` & `"Ladder Loading Dialog"`. |
| `Client/sim/system/colliding_map_object.gd` | `sub_57D05E` (`L315599-315679`), `strings.txt:0xC30000..0xC30050` | Xác nhận C++ parent là `ICollidingObject` (không phải `CGameObject`); giải 4 chuỗi `Monster2nd/Obj_Fire01..02`, `Monster2nd/Obj_Tornado_Day_01/Night_01` (ghi rõ `MISSING_ASSET`). |
| `Client/sim/mode/component_add_on_revival.gd` | `sub_7C0D17`, `strings.txt:0xC541AC` | Thay `aGameKillRevive` bằng `"Game/Kill_RevivePoint"`. |
| `Client/sim/modes/iam_boss_component.gd` | `sub_4A962B`, `globals.txt/strings.txt:0xC1F224/210/1F8` | Thay 3 symbol bằng `"IamBoss/SealSkill1"`, `"IamBoss/SealSkill2"`, `"IamBoss/SealSkill_Bar"` đúng thứ tự `this[96..98]`. |
| `Client/sim/modes/rabbit_catch_component.gd` | `sub_77CE74` (`L729515-729539`), `globals.txt/strings.txt:0xC5FB40..0xC5FAF0` | Thay bằng đủ 5 đường dẫn `"Game/SmallBird00"`..`"Game/SmallBird04"`. |

## Bảng Asset đã đối chiếu (`assets_compact.txt`)

| Đường dẫn trong C (`strings.txt`) | Kết quả tra `assets_compact.txt` | Trạng thái |
|---|---|---|
| `Etc/Dlg_Option` | `fx/Etc/Dlg_Option/ [FIMST]` | VERIFIED |
| `Etc/Dlg_Option_Back_Game` | `fx/Etc/Dlg_Option_Back_Game/ [FIMST]` | VERIFIED |
| `HiddenCatch/HC_loading` | `fx/HiddenCatch/HC_loading/ [FIMST]` | VERIFIED |
| `Game/Kill_RevivePoint` | `fx/Game/Kill_RevivePoint/ [FIMST]` | VERIFIED |
| `IamBoss/SealSkill1`, `SealSkill2`, `SealSkill_Bar` | `fx/IamBoss/SealSkill1.._Bar/ [FIMST]` | VERIFIED |
| `Game/SmallBird00`..`04` | `fx/Game/SmallBird00..04/ [FIMST]` | VERIFIED |
| `Monster2nd/Obj_Fire01`, `Obj_Fire02`, `Obj_Tornado_Day_01`, `Obj_Tornado_Night_01` | Không có thư mục `fx/Monster2nd/*` (manifest chỉ có `fx/MonsterSeason2/Obj_Fire01_1..3`, `Tornado_Day_01`, `Tornado_Night_01`) | `MISSING_ASSET` |
