# Session 06: Upgrade CPlayMap, CGamePlayMap, CStageMap, CHiddenCatchPlayMap & CRPGStageMap

- **Trạng thái**: `DONE`
- **File mục tiêu**:
  - `Client/sim/stage/play_map.gd`
  - `Client/sim/hud/game_play_map.gd`
  - `Client/sim/stage/stage_map.gd`
  - `Client/sim/stage/hidden_catch_play_map.gd`
  - `Client/sim/stage/rpg_stage_map.gd`
- **Neo C / Nguồn tra cứu**: `ca_part1.c` (`sub_720169`, `sub_72018F`, `sub_7264DE`, `sub_7265B7`, `sub_7266FF`, `sub_72946F`, `sub_7330C3`, `sub_733DEC`, `sub_6F5D0F`, `sub_6AB8AB`, `sub_465471`), `ca_part2.c` (`sub_9C34EC`, `sub_9C344A`, `sub_9C349A`, `sub_9C3599`)

## Kết quả & Bảng kiểm chứng (`@c_ref`)

| File / Ký hiệu | Nguồn C (`@c_ref`) | Ghi chú xác minh |
|---|---|---|
| `Client/sim/stage/play_map.gd` (`reset_map_c`, `get_ground_tile_gbb`, `mark_tile_whitelist`, `is_tile_whitelisted`, `activate_item_sensor`, `is_item_sensor_active`, `step_tiles`) | `ca_part1.c:655405-655473` (`sub_7266FF`), `658418-658432` (`sub_72946F`), `649518-649538` (`sub_720169/72018F`), `655311-655402` (`sub_7264DE/7265B7`), `667741-667959` (`sub_733DEC`) | Port reset 13 lớp lưới + counters, bảng whitelist `101x101` (`<= 100`), cơ chế ItemSensor (`enabled`, `force_flag`, `ticks`), và bước tick `map_scripts` + giảm `item_sensor_ticks`. |
| `Client/sim/hud/game_play_map.gd` (`step_map`) | `ca_part1.c:614515-614533` (`sub_6F5D0F -> sub_7330C3`) | Nối `step_tiles(GameObject.TICK_MS)` trước `render_cb`. |
| `Client/sim/stage/hidden_catch_play_map.gd` (`load_map_c`) | `ca_part1.c:82428-82486` (`sub_465471`) | Port kích thước lưới `101x101` và đúng 2 bộ 6 tọa độ xuất phát `[(1,4),(1,7),(1,9),(18,4),(18,7),(18,9)]` / `[(8,4),(8,7),(8,9),(11,4),(11,7),(11,9)]`. |
| `Client/sim/stage/stage_map.gd` & `Client/sim/stage/rpg_stage_map.gd` | `ca_part1.c:552794-552927` (`sub_6AB8AB..sub_6ABA33`), `ca_part2.c:317535-317626` (`sub_9C344A..sub_9C3599`) | Đã khớp ctor/dtor/reset/set_zone (`3x3` 60B) và cache version guard `fxstagemap.ssd`; phần binary stream `sub_98D6F0`/`sub_98D876` giữ `deserialize_cb` (`# TODO_VERIFY`). |

## Bảng Asset
- `fxstagemap.ssd` (`sub_6AB996`/`sub_6ABA33`): file cache dữ liệu runtime, không nằm trong `Assets/`.
