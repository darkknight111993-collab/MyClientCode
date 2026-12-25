# Session 11 — PvP Mode Components Batch 2 (`DONE`)

## Mục tiêu
Port logic C đã xác nhận từ `ca_part1.c` / `vtables.txt` cho 8 mode component nhóm 2:
`CNpcCaptainComponent`, `CRabbitCatchComponent`, `CSnowBallBonusComponent`, `CSnowBallFightComponent`, `CSurvivalComponent`, `CWriggleComponent`, `CZombieComponent`, `CIamBossComponent`.

## Verification Table
| Target File | Symbol / Block | `@c_ref` Source Anchor | Asset / Note |
|---|---|---|---|
| `Client/sim/modes/npc_captain_component.gd` | `is_blink_visible_c`, `start_respawn_timer_c`, `step` | `ca_part1.c:sub_441E1E` (`% 5 < 2`), `sub_442065` (`sub_6D721B(this+14)`), `sub_441F7F` | Giữ nguyên `init_npc_captain`/`damage_captain` |
| `Client/sim/modes/rabbit_catch_component.gd` | `can_handle_bomber_death`, `step`, `on_packet` (175/179) | `ca_part1.c:sub_77C66C` (`return 1`), `sub_77CA80` (timer `this+708` -> sound 131 + pkt 154), `sub_77C8A5` (opcodes 175 & 179) | `fx/Game/SmallBird00..04/` đã verify |
| `Client/sim/modes/snowball_bonus_component.gd` | `can_handle_bomber_death`, `init_component`, `on_packet` | `ca_part1.c:sub_7D0D09` (`return 1`), `sub_7D0A3D` (`flag_310 == 1` gate), `sub_7D05AA` (`monster_addon`) | Kế thừa hợp lệ `monster_addon` |
| `Client/sim/modes/snowball_fight_component.gd` | `can_handle_bomber_death`, `init_component`, `step` | `ca_part1.c:sub_7D0D09` (`return 1`), `sub_7D0A3D` (`flag_310 == 1`) | Giữ nguyên `record_hit`/`step_effects` |
| `Client/sim/modes/survival_component.gd` | `is_slot_respawning_c`, `step` | `ca_part1.c:sub_74BB91` (`sub_6D7238`), `sub_74BBBB` (16 slots `this+15` -> sound 131 + pkt 154) | Giữ nguyên `update_survival` |
| `Client/sim/modes/wriggle_component.gd` | `can_handle_bomber_death`, `step`, `on_packet` (179/346) | `ca_part1.c:sub_7A166B` (`+100=1`), `sub_7A3C95` (`+20`: 4000ms -> sound 131 + pkt 154), `sub_7A3A26` (`+64`: 179/346), `sub_7A1D60/7A2CE5` (pkt 169), `sub_7A3B83/7A1EF7` (sounds 219/221/222) | Giữ nguyên `spawn_wriggle`/`hit_at_cell` |
| `Client/sim/modes/zombie_component.gd` | `step`, `on_packet` (207 sub 0..8), constants 172/62/63/64/246 | `ca_part1.c:sub_7AB253` (`+20`, gate `sub_9B6F75(4) != 1`), `sub_7AAD9B` (opcode 207 sub 0..8), `sub_7A95B7` (pkt 172), `sub_7A9138/7AA8C7/7A8CA6` (sounds 62/63/64/246) | Giữ nguyên `init_mode`/`infect_slot`/`step_mode` |
| `Client/sim/modes/iam_boss_component.gd` | `step`, `on_packet` (173) | `ca_part1.c:sub_4A9860` (`+20`: 4500ms timer `this+220` -> anim 200, SFX 131, pkt 173 sub 3) | `fx/IamBoss/SealSkill1.._Bar/` đã verify |

## Trạng thái
- `DONE` (chưa chạy Godot headless test vì sandbox không có binary Godot).
