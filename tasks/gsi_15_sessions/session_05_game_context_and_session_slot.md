# Session 05: Upgrade CGameContext & CGameSessionSlot

- **Trạng thái**: `DONE`
- **File mục tiêu**:
  - `Client/sim/hud/game_context.gd`
  - `Client/sim/hud/game_session_slot.gd`
- **Neo C / Nguồn tra cứu**: `ca_part1.c` (`sub_6EE9C9`, `sub_6ED78A`, `sub_6E1D5E`, `sub_6ED2F2`, `sub_6E1D4C`, `sub_6E413C`, `sub_6EC86B`, `sub_6EC9E0`, `sub_6ACDFE`, `sub_6ACBB5`, `sub_6ACCE2`), `ca_part2.c` (`sub_900317`)

## Kết quả & Bảng kiểm chứng (`@c_ref`)

| File / Ký hiệu | Nguồn C (`@c_ref`) | Ghi chú xác minh |
|---|---|---|
| `Client/sim/hud/game_context.gd` (`init_context_c`, `bind_owner_stage`, `step_context`) | `ca_part1.c:607371-607524` (`sub_6ED78A` `+12`), `595279-595282` (`sub_6E1D4C` `+40`), `607091-607262` (`sub_6ED2F2` `+24`) | Port khởi tạo `time_limit_ms=180000`, `Map/%s`, liên kết owner stage và bước tick `context_tick_count`, `hazard_countdown`, `play_map.step_tiles`, `colliding_object_man.step`. |
| `Client/sim/hud/game_context.gd` (`collect_overlapping_tiles`, `query_interaction_rect`, `query_interaction`) | `ca_part1.c:597876-597880` (`sub_6E413C`), `606385-606468` (`sub_6EC86B`), `606564-606636` (`sub_6EC9E0`), `ca_part2.c:153427-153442` (`sub_900317`) | Port truy vấn ô lưới 40px (`mode == 8` duyệt toàn vùng, khác 8 duyệt tối đa 4 góc) và ngưỡng diện tích `total_area >= percent_threshold * w * h / 100`. |
| `Client/sim/hud/game_session_slot.gd` (`decode_slot_v1`, `decode_slot_v2`) | `ca_part1.c:553847-553891` (`sub_6ACBB5`), `553894-553934` (`sub_6ACCE2`) | Port giải gói đầy đủ trường `this[9/18/19/22/23/26/29/32/35/38/44/50]` (v2 gán cố định `c_field_26=0`, `c_field_29=255`). |

## Bảng Asset
- Tham chiếu chuỗi `"Map/%s"` (`sub_6ED78A`) và `"Tile12/StaticTrap"` (`sub_6E1D5E` — ghi nhận trong C, chưa tạo node hiển thị mới ở phiên này).
