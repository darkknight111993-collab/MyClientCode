# Session 12 — Special Mode Components (`DONE`)

## Mục tiêu
Port & đồng bộ logic C đã xác nhận từ `ca_part1.c` / `vtables.txt` cho 12 mode component đặc biệt:
`CBonus`, `CFighterOfLegend`, `CRPG`, `CSnowBear`, `CSuperFighter`, `CSuperFighter2`, `CTutorial`, `CZzolman`, `CHiddenCatchCompetition`, `CHiddenCatchNormal`, `CHiddenCatchSingle`, `CTakeCareOfEvent`.

## Verification Table
| Target File | Symbol / Block | `@c_ref` Source Anchor | Asset / Note |
|---|---|---|---|
| `Client/sim/mode/bonus_component.gd` | vtable map | Drive `vtables.txt` `0xC57B24`, `ca_part1.c:sub_742B2A/742B5F` | Kế thừa trực tiếp `CComponent` `+20/+64/+100` |
| `Client/sim/mode/fighter_of_legend_component.gd` | `can_handle_bomber_death`, `FOL_PACKET_OPCODES`, `on_packet` | `ca_part1.c:sub_7815EF` (`+100=1`), `sub_7856F3` (`+64`: 13 opcodes 107..349 + `sub_73C6B2`), `sub_489F4C` (`+20`) | Giữ nguyên base `AIBattleComponent` |
| `Client/sim/mode/rpg_component.gd` | `step`, `on_packet` | `ca_part1.c:sub_7B2ED4` (`+20`), `sub_7B3248` (`skill_addon` + `revival_addon`) | Chuyển tiếp packet 541-543 & 180-183 sang addons |
| `Client/sim/mode/snow_bear_component.gd` | `init_component`, `step`, `on_packet` | `ca_part1.c:sub_448058` (`+16`, `this[310]==1`), `sub_448DCF` (`+20`, `this[311]==1`, `this[310]==1`, `sub_73C764`) | Giữ nguyên `revival_addon` & `monster_addon` |
| `Client/sim/mode/super_fighter_component.gd` | `step`, `pending_stage_notify_cb` | `ca_part1.c:sub_7B9363` (`+20`, dùng chung với `CSuperFighterComponent2`) | `CSuperFighterComponent2` kế thừa trực tiếp `step()` |
| `Client/sim/mode/tutorial_component.gd` | `STEP_TRIGGER_TICKS = 76`, `step` | `ca_part1.c:sub_79CEDA` (`+20`: `!this[21] && ++this[20] >= 0x4C`) | Ngưỡng kích hoạt 76 tick đã xác nhận |
| `Client/sim/mode/zzolman_component.gd` | `can_handle_bomber_death`, `on_packet` | `ca_part1.c:sub_7BCC64` (`return 1`), `sub_7BCF8A` (`monster_addon`) | Chuyển tiếp packet 403 sang `monster_addon` |
| `Client/sim/mode/hidden_catch_competition_component.gd` | vtable thunks | `ca_part1.c:sub_43F63B/43F64D/43F644` -> `sub_73D362/73C764/73C6B2` | Thunk thuần về `CDefaultComponent`/`CComponent` |
| `Client/sim/mode/hidden_catch_normal_component.gd` | vtable thunks (Normal & Single) | `ca_part1.c:sub_48AA43/48AA55/48AA4C` -> `sub_73D362/73C764/73C6B2` | Dùng chung cho `HiddenCatchSingleComponent` |
| `Client/sim/mode/take_care_of_event_component.gd` | `step_event_cb` + vtable map | Drive `vtables.txt` (`+0=sub_676259`, `+4=sub_675563`, Cat `sub_676C98`, Dog `sub_6767B4`) | `# TODO_VERIFY` bảng ngưỡng pet-care |

## Trạng thái
- `DONE` (chưa chạy Godot headless test vì sandbox không có binary Godot).
