# Session 07: Upgrade Game Strategies, GameWnd Family & CHiddenCatchGameStage

- **Trạng thái**: `DONE`
- **File mục tiêu**:
  - `Client/sim/hud/normal_game_strategy.gd`
  - `Client/sim/hud/rpg_game_strategy.gd`
  - `Client/sim/monster/mon_season2_game_strategy.gd`
  - `Client/sim/hud/game_wnd.gd`
  - `Client/sim/meta/quest/game_quest_wnd.gd`
  - `Client/sim/hud/game_minimap_wnd.gd`
  - `Client/sim/meta/social/game_party_wnd.gd`
  - `Client/sim/stage/hidden_catch_game_stage.gd`
- **Neo C / Nguồn tra cứu**: `ca_part1.c` (`sub_7E936A`, `sub_7E94B8`, `sub_7EBA6D`, `sub_7EBB75`, `sub_7E7180`, `sub_7E63BA`, `sub_7E54F0`, `sub_7E36D6`, `sub_7E3A0E`)

## Kết quả & Bảng kiểm chứng (`@c_ref`)

| File / Ký hiệu | Nguồn C (`@c_ref`) | Ghi chú xác minh |
|---|---|---|
| `Client/sim/hud/normal_game_strategy.gd` (`pack_team_portrait_slots`, `assign_portrait_slots`) | `ca_part1.c:828551-828704` (`sub_7E936A`, `sub_7E94B8`) | Port thuật toán chia nhóm ô chân dung theo đội `group_stride = 8 / team_count` (`reverse_teams` duyệt 12->0) và nối vào `assign_portrait_slots` khi `super_fighter_variant == 1`. |
| `Client/sim/hud/rpg_game_strategy.gd` (`step_strategy`) | `ca_part1.c:830346-830356` (`sub_7EBB75`) | Bước avatar nhúng (`+84`). |
| `Client/sim/monster/mon_season2_game_strategy.gd` (`step_strategy`) | `ca_part1.c:826732-826740` (`sub_7E7180`) | Nối hook `this[1074]` và `this+1022` (`+20`). |
| `Client/sim/hud/game_wnd.gd`, `game_minimap_wnd.gd`, `game_party_wnd.gd`, `game_quest_wnd.gd`, `hidden_catch_game_stage.gd` | `ca_part1.c:825833`, `823723`, `823895`, `824800` | Đã đối chiếu ctor/dtor/kế thừa (`GameQuestWnd -> GameWnd` đã sửa ở Session 01), xác minh asset `RPG/RPG_PartyBg_1P..3P` & `HiddenCatch/HC_loading`. |

## Bảng Asset
| Đường dẫn | Nguồn xác minh (`assets_compact.txt`) |
|---|---|
| `RPG/RPG_PartyBg_1P`, `RPG/RPG_PartyBg_2P`, `RPG/RPG_PartyBg_3P` | `fx/RPG/RPG_PartyBg_1P/ [FIMST]`, `fx/RPG/RPG_PartyBg_2P/ [FIMST]`, `fx/RPG/RPG_PartyBg_3P/ [FIMST]` |
| `RPG/RPG_ChatBg` | `fx/RPG/RPG_ChatBg/ [FIMST]` |
| `HiddenCatch/HC_loading` | `fx/HiddenCatch/HC_loading/ [FIMST]` |
