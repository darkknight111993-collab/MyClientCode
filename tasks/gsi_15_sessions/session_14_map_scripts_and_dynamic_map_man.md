# Session 14 — Remaining CMapScript Subclasses & CDynamicMapMan (`DONE`)

## Mục tiêu
Port logic XML/vtable đã xác nhận từ `ca_part1.c` / `vtables.txt` cho `CMapScriptGeneral`, `CMapScriptRPG`, `CMapScriptWriggle`, và `CDynamicMapMan`.

## Verification Table
| Target File | Symbol / Block | `@c_ref` Source Anchor | Asset / Note |
|---|---|---|---|
| `Client/sim/system/map_script_general.gd` | `create_custom_action_c`, `load_xml_c`, `step_actions_c` | `ca_part1.c:sub_7E299D` (`+12=0`), `sub_7E36A2` (`+16` -> `<generalscript>/<globalscript>/<specialitem>` `sub_7E3288`), `sub_7E2A8E` (`+28`) | Giữ nguyên `SPECIAL_ITEM_ENTRY_STRIDE=52` |
| `Client/sim/system/map_script_rpg.gd` | `create_custom_action_c`, `load_xml_c` | `ca_part1.c:sub_7B1B90` (`+12=0`), `sub_7B24AC` (`+16` -> `<rpgscript>/<movemap>` `sub_7B1C89` 4 groups x 4 slots) | Đồng bộ 16 `c_slot_pairs` & 4 `c_group_headers` |
| `Client/sim/system/map_script_wriggle.gd` | `create_custom_action_c`, `load_xml_c`, `step_actions_c`, `dispatch_wriggle_event_c` | `ca_part1.c:sub_79E199` (`+12`: Pattern 108B / State 60B), `sub_7A127A` (`+16`), `sub_79D9E8` (`+28`), `sub_79DA19` (`+48`: event 0..3 -> `sub_79D448`) | Đúng 4 event hợp lệ 0..3 |
| `Client/sim/system/dynamic_map_man.gd` | `rebuild_filtered_maps_c`, `is_map_eligible_c`, `load_dynamic_map_catalog` | `ca_part1.c:sub_6E06A0` (lọc category `this[27]` & flag `+120`), `sub_6DEE48` (cases 3..10 eligibility), `sub_6E077C` (catalog loader) | Giữ nguyên `add_action`/`step` cho test cũ |

## Trạng thái
- `DONE` (chưa chạy Godot headless test vì sandbox không có binary Godot).
