# Session 04: Port CGameStage Packet Dispatch & Bonus Swap

- **Trạng thái**: `DONE`
- **File mục tiêu**:
  - `Client/sim/game_stage.gd`
- **Neo C / Nguồn tra cứu**: `ca_part1.c` (`sub_71B631`, `sub_709A38`, `sub_70E9FC`, `sub_707F0F`, `sub_719A3C`, `sub_7060B2`, `sub_70C5DC`, `sub_719C5D`)

## Kết quả & Bảng kiểm chứng (`@c_ref`)

| File / Ký hiệu | Nguồn C (`@c_ref`) | Ghi chú xác minh |
|---|---|---|
| `Client/sim/game_stage.gd` (`on_packet`, `on_packet_match_start`, `build_item_sync_packet`, `build_match_end_packet`, `on_packet_311`) | `ca_part1.c:645323-645795` (`sub_71B631`), `630738-630892` (`sub_709A38`), `635138-635179` (`sub_70E9FC`), `629138-629206` (`sub_707F0F`), `643915-644029` (`sub_719A3C`) | Port điều phối gói `20`, `173`, `191` (khởi động trận + shield ticks `ms/30`), `192` (chặn gửi lặp `end_packet_sent`, cap 2 local players), `141` (cap 3 mục), `311` (`sub_cmd == 5`, phát opcode `203` + `on_tile_trigger_c` khi `flag_v8 == 0`), và nhánh fallback `LABEL_138` (strategy `+48` -> components `+64`). |
| `Client/sim/game_stage.gd` (`check_exit_button_enable`) | `ca_part1.c:627511-627553` (`sub_7060B2`) | Ngưỡng `1000ms` (hoặc `10000ms` khi `long_exit_delay_mode`) và kiểm tra không có local bomber bị chặn thoát. |
| `Client/sim/game_stage.gd` (`step_result_dialogs`) | `ca_part1.c:644054-644101` (`sub_719C5D`) | Bước tuần tự `result_document` (`this[5394]`), `result_reward_dlg` (`this[5395]`), `lucky_card_dlg` (`this[5561]`), `mode_result_dlg` (`this[5396]`). |
| `Client/sim/game_stage.gd` (`swap_bonus_state`) | `ca_part1.c:633340-633408` (`sub_70C5DC`) | Đối chiếu xác nhận khớp 100% 4 trạng thái `0..3` và đã gắn `@c_ref`. |

## Bảng Asset
- Không bổ sung asset mới trong phiên này.
