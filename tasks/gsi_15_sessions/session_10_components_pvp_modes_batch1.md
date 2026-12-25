# Session 10 — PvP Mode Components Batch 1 (`DONE`)

## Mục tiêu
Port logic C đã xác nhận từ `ca_part1.c` / `vtables.txt` cho 7 mode component PvP nhóm 1:
`CBulaComponent`, `CCaptainComponent`, `CCloverComponent`, `CConfusedFightComponent`, `CGoldFlagComponent`, `CHedgehogComponent`, `CKartComponent`.

## Verification Table
| Target File | Symbol / Block | `@c_ref` Source Anchor | Asset / Note |
|---|---|---|---|
| `Client/sim/modes/bula_component.gd` | `can_handle_bomber_death`, `world_to_paint_cell_c`, `has_territory_majority_c`, `start_respawn_timer_c`, `step` | `ca_part1.c:sub_74317F` (`return 1`), `sub_743362` (`3*(x/40)+(x%40)/13+1`, `(y-34)/20+1`), `sub_74348E` (`>= 2*w*h/3`), `sub_743185` (`sub_6D721B`) | Giữ nguyên `init_mode`/`hit_bula` cho test cũ |
| `Client/sim/modes/captain_component.gd` | `RESULT_OBJ_SIZE_BYTES`, `STRATEGY_OBJ_SIZE_BYTES` + vtable map | Drive `vtables.txt` `0xC581F4` (`+20=sub_73C764`, `+64=sub_73C6B2`, `+100=sub_73B7A8`, `+40=sub_748944`, `+44=sub_7488EE` 212B, `+48=sub_748A80` 180B) | Không override step/packet riêng trong C++ |
| `Client/sim/modes/clover_component.gd` | `can_handle_bomber_death`, `step`, `on_packet` | `ca_part1.c:sub_7ACECE` (`+100=1`), `sub_7AD212` (`+20`: 4000ms timer slots 0..7, sound 131, pkt 154, `c_field_163=1`), `sub_7AE1CA` (`+64`: opcodes 179 & 525 sub 0..7) | Giữ nguyên `collect_clover` |
| `Client/sim/modes/confused_fight_component.gd` | `step_c`, `step`, `SOUND_HURRY_UP`, `STEP_RETURN_CODE` | `ca_part1.c:sub_7DE323` (`+20`: 30000ms timer -> sound 79, `c_field_14=1`, `return 4`) | Giữ nguyên `add_points`/`evaluate_outcome` |
| `Client/sim/modes/gold_flag_component.gd` | `step`, `GOLD_FLAG_ITEM_ID`, `PKT_GOLD_FLAG_181` | `ca_part1.c:sub_7AC5A7` (`+20`: 4000ms respawn -> sound 131 + pkt 154), `sub_7AC7F4` (item 19), `sub_7AC9D8` (pkt 181) | Giữ nguyên `init_flag`/`step_flag` |
| `Client/sim/modes/hedgehog_component.gd` | `HEDGEHOG_STATE_*`, `is_hedgehog_walk_state_c` | `ca_part1.c:sub_7493E8`, `sub_749445`, `sub_7494A5` (states 63..66, 67..70, 71..74) | Giữ nguyên `init_mode`/`record_pop` |
| `Client/sim/modes/kart_component.gd` | `can_handle_bomber_death`, `step`, `on_packet` | `ca_part1.c:sub_74ACD7` (`return 1`), `sub_74AF0F` (4000ms slots 0..7 -> sound 131 + pkt 154), `sub_74B2D3` (opcodes 179 & 187 -> sound 22) | Giữ nguyên `complete_lap` |

## Trạng thái
- `DONE` (chưa chạy Godot headless test vì sandbox không có binary Godot).
