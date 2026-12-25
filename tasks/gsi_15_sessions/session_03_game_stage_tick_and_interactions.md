# Session 03: Upgrade CGameStage Tick Loop & Interaction Dispatch

- **Trạng thái**: `DONE`
- **File mục tiêu**:
  - `Client/sim/game_stage.gd`
- **Neo C / Nguồn tra cứu**: `ca_part1.c` (`sub_71BF9A`, `sub_718CF3`, `sub_704AFA`, `sub_704B85`, `sub_702AA6`, `sub_716B75`, `sub_70B993`, `sub_7172E7`, `sub_709969`, `sub_70B57D`)

## Kết quả & Bảng kiểm chứng (`@c_ref`)

| File / Ký hiệu | Nguồn C (`@c_ref`) | Ghi chú xác minh |
|---|---|---|
| `Client/sim/game_stage.gd` (`check_colliding_object`, `check_effect_area`, `check_interaction`) | `ca_part1.c:626594-626645` (`sub_704AFA`, `sub_704B85`), `624928-624974` (`sub_702AA6`) | Nối `CollidingObjectMan.query_colliding_rect` / `query_effect_area` và gọi callback hit của bomber (`on_colliding_object_hit` `+492`, `on_effect_area` `+496`, `on_interaction_hit` `+484`). |
| `Client/sim/game_stage.gd` (`on_bomber_rescue`, `on_bomber_pop`, `check_bomber_rescue_pop`, `step_bomber_interactions`) | `ca_part1.c:632478-632500` (`sub_70B993`), `641925-641953` (`sub_7172E7`), `641485-641684` (`sub_716B75`), `643105-643148` (`sub_718CF3`) | Port kiểm tra vùng giao `40x40 >= 400` pixel giữa bomber bị kẹt và đồng đội/đối thủ (rescue `+604` / pop `+600` / auto-pop khi `>= trap_max_ticks`); nhánh object/monster ngoài bẫy đánh dấu `# TODO_VERIFY`. |
| `Client/sim/game_stage.gd` (`handle_bomber_death`, `step_team_survival_check`) | `ca_part1.c:630684-630735` (`sub_709969`), `632235-632373` (`sub_70B57D`) | Port kiểm tra component `+100` (`can_handle_bomber_death`) chặn mặc định, và kiểm tra số đội sống `<= 1` / bộ đếm `slot_finish_timers`. |
| `Client/sim/game_stage.gd` (`on_match_tick`) | `ca_part1.c:645798-645857` (`sub_71BF9A`) | Nối `check_exit_button_enable`, bước `PlayMap.step_tiles`, `update_components`, `update_game_wnds`, và `step_result_dialogs` giữ nguyên tương thích `test_game_stage.gd`. |

## Bảng Asset
- Không bổ sung asset mới trong phiên này.
