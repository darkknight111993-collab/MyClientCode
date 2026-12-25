# Session 08: Upgrade CGameSlot Family & Result Dialogs

- **Trạng thái**: `DONE`
- **File mục tiêu**:
  - `Client/sim/hud/game_slot.gd`
  - `Client/sim/hud/game_slot_auto_emotion.gd`
  - `Client/sim/hud/game_slot_fanfare.gd`
  - `Client/sim/hud/game_result_document.gd`
  - `Client/sim/hud/lucky_card_select_dlg.gd`
  - `Client/sim/hud/winning_result_dlg.gd`
  - `Client/sim/hud/rpg_game_result_dlg.gd`
- **Neo C / Nguồn tra cứu**: `ca_part1.c` (`sub_65023B`, `sub_651505`, `sub_6519FD`, `sub_6F987B`, `sub_5E905B`, `sub_5E8F31`, `sub_5E89A3`, `sub_517B92`, `sub_603A29`, `sub_603CBD`)

## Kết quả & Bảng kiểm chứng (`@c_ref`)

| File / Ký hiệu | Nguồn C (`@c_ref`) | Ghi chú xác minh |
|---|---|---|
| `Client/sim/hud/lucky_card_select_dlg.gd` (`CARD_POSITIONS`, `reset_layout_c`, `reset_picks_c`, `pick_card`) | `ca_part1.c:404106-404121` (`sub_5E89A3`), `404478-404586` (`sub_5E8F31`, `sub_5E905B`) | Port 3 tọa độ lá bài `(71,211)`, `(198,211)`, `(325,211)` và reset trạng thái chọn của 2 người chơi (`0`, `-1`). |
| `Client/sim/hud/winning_result_dlg.gd`, `rpg_game_result_dlg.gd`, `game_slot_fanfare.gd` | `ca_part1.c:229926-230035` (`sub_517B92`), `424714-424891` (`sub_603A29/603CBD`), `482262-482272` (`sub_6519FD`) | Xác minh toàn bộ asset trên `assets_compact.txt`, giữ rõ `# TODO_VERIFY` cho render UI native. |
| `Client/sim/hud/game_slot.gd`, `game_slot_auto_emotion.gd`, `game_result_document.gd` | `ca_part1.c:480944-480966` (`sub_65023B`), `482001-482037` (`sub_651505`), `617490-617656` (`sub_6F987B`) | Khớp ctor/dtor/kế thừa (`GameResultDocument -> RefCounted` đã sửa ở Session 01). |

## Bảng Asset
| Đường dẫn | Nguồn xác minh (`assets_compact.txt`) |
|---|---|
| `Item/ItemCoupleRing_S` | `fx/Item/ItemCoupleRing_S/ [FIMST]` |
| `Lobby/Winning_Img_ResultDlg` | `fx/Lobby/Winning_Img_ResultDlg/ [FIMST]` |
| `Etc/BtOk` | `fx/Etc/BtOk/ [FIMST]` |
| `RPG/RPG_ResultDlg` | `fx/RPG/RPG_ResultDlg/ [MS]` |
| `Prepare/PRE_Img` | `fx/Prepare/PRE_Img/ [FIMST]` |
