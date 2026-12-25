# Session 09 — Core & AddOn Components (`DONE`)

## Mục tiêu
Audit & port các phương thức vtable đã xác nhận từ `ca_part1.c` / Drive `vtables.txt` cho 5 component/addon nền tảng:
`CDefaultComponent`, `CComponentAddOnRevival`, `CComponentAddOnSkill`, `CComponentAddOnMonster`, `CTimebombComponent`.

## Verification Table
| Target File | Symbol / Block | `@c_ref` Source Anchor | Asset / Note |
|---|---|---|---|
| `Client/sim/mode/default_component.gd` | `bind_stage_map`, `on_packet`, `spawn_obstacle_by_kind` | `ca_part1.c:sub_7DF1F1` (map 238/98 -> `sub_7BEBB9`), `sub_7DF05C` (173), `sub_7DF0C6`, `sub_7DF12B` (78), `sub_7DF18F`, vtable+64=`sub_73C6B2` | `# TODO_VERIFY` cho các class obstacle `sub_5847CD/5854EE/584EC1/5851FE` |
| `Client/sim/mode/component_add_on_revival.gd` | `handle_packet_c`, `PKT_OP_REVIVE_START..LIFE_RESTORE`, `step_addon` | `ca_part1.c:sub_7C2020` (vtable+20: opcodes 180=`sub_7C1C50`, 181=`sub_7C1B08`, 182=`sub_7C1923`, 183=`sub_7C1E77`), `sub_7C152D` (vtable+8, wave 130) | `fx/Game/Kill_RevivePoint/` đã verify tại `assets_compact.txt` |
| `Client/sim/skill/component_addon_skill.gd` | `handle_skill_packet`, `step_delayed_queue_c`, `enqueue_delayed_skill` | `ca_part1.c:sub_7C73E7` (vtable+20 -> `sub_7C6E46` opcodes 541/542/543), `sub_7C73DC` (vtable+8 -> `sub_7C6D8C` delayed queue `this[15]`) | Sửa lại attribution: `sub_7C6E46` (541-543) thuộc `CComponentAddOnSkill`, không phải `CComponentAddOnMonster` |
| `Client/sim/monster/component_addon_monster.gd` | `bind_owner_stage`, `handle_addon_packet` (opcode 403), `step_addon` | `ca_part1.c:sub_7BEBB9` (`sub_7BD363`), `sub_7BECA7` (vtable+20: opcode 403 -> `sub_7BEB68`, `v3 <= 14` -> `sub_75430C`), `sub_7BFB48` (vtable+8: timer `this[9]`, event 22 cho `this[10]`, `sub_7BF9E9`) | Giữ backward-compat 541-543 cho `MonsterComponent`/`MatchController` kèm chú thích nguồn C++ thực tế |
| `Client/sim/bomb/timebomb_component.gd` | `_init`, `init_component`, `on_packet`, `step` | `ca_part1.c:sub_74D842` (`sub_73D1FF(13)`), `sub_74D428` (vtable+16), `sub_74D24F` (vtable+20) | Bổ sung `super._init(COMPONENT_ID, "CTimebombComponent")` & override vtable base |

## Trạng thái
- `DONE` (chưa chạy Godot headless test vì sandbox không có binary Godot).
