# Session 13 — Remaining CMapAction Subclasses & ShowEffect Strings (`DONE`)

## Mục tiêu
Giải mã chuỗi `ShowEffect` trên Drive `strings.txt` và port logic Execute/XML đã xác nhận từ `ca_part1.c` / `ca_part2.c` / `vtables.txt` cho 10 `CMapAction*` còn `PARTIAL`.

## Verification Table
| Target File | Symbol / Block | `@c_ref` Source Anchor | Asset / Note |
|---|---|---|---|
| `Client/sim/system/map_action_show_effect.gd` | `EFFECT_CODE_BY_NAME`, `parse_effect_code_c` | Drive `strings.txt` (`0xC5F3B8="zzmanluccishow"`, `0xC5F3A8="zzmanhurryup"`, `0xC5F394="movegamearea_right"`), `ca_part1.c:sub_7762A7/7759C8` | Đã loại bỏ toàn bộ `TODO_VERIFY` về raw string |
| `Client/sim/system/map_action_order_script.gd` | `PACKET_SUB_OPCODE_ORDER_SCRIPT=21`, `parse_xml_func_c`, `execute` | Drive `vtables.txt` (`+24=sub_773F7D`), `ca_part1.c:sub_773F7D` (pkt 125 sub 21 + func string), `sub_77408F` | Sửa đúng chủ sở hữu `sub_773F7D` |
| `Client/sim/system/map_action_obj_state.gd` | `parse_xml_attrs_c`, `execute` anchor | Drive `vtables.txt` (`+12=sub_773AA7`, `+24=sub_773135`) | Đính chính: `sub_773F7D` thuộc `CMapActionOrderScript`, không phải `ObjState` |
| `Client/sim/system/map_action_event_message.gd` | `PACKET_SUB_OPCODE_EVENT_MESSAGE=29`, `dispatch_event_packet_c` | `ca_part1.c:sub_771463` (`+16`: pkt 125 sub 29 + `sub_97A501`) | Giữ nguyên timer tương thích test |
| `Client/sim/system/map_action_teleport.gd` | `PACKET_SUB_OPCODE_TELEPORT=27`, `parse_pos_c`, `parse_bounds_c`, `execute` | `ca_part1.c:sub_77666E` (`+24`: pkt 125 sub 27 + `(x,y)`), `sub_7767E9`, `sub_776A0F` | Đủ parser & packet 125/27 |
| `Client/sim/system/map_action_create_colliding_obj.gd` | `get_attr_14_c`, `resolve_spawn_tile_c`, `execute` | `ca_part1.c:sub_76E410` (`+20`), `sub_76E5A1` (`+16`: `c_field_7==0` abs / `1` rel) | `# TODO_VERIFY` phần `sub_76E481` tile check đầy đủ |
| `Client/sim/system/map_action_create_script_obj.gd` | `MAX_SCRIPT_OBJECTS=120`, `execute` | `ca_part1.c:sub_77092B` (`+16`: `c_field_7==1` override, cap `0x78` = 120) | `# TODO_VERIFY` template loader `sub_4A0C94` |
| `Client/sim/system/map_action_missile_attack.gd` | `XML_OPTION_ABSOLUTE_POS`, `parse_option_xml_c` | `ca_part1.c:sub_76EF54` (`"absolutepos" -> this[15]=0`), `vtables.txt` (`+12=sub_76F803`, `+16=sub_76F6AC`, `+20=sub_76F555`) | `# TODO_VERIFY` trajectory 101L `sub_76F6AC` |
| `Client/sim/system/map_action_move.gd` | `last_move_mode`, `execute` | Drive `vtables.txt` (`+12=sub_77234D`, `+24=sub_7720B5`, `+28=sub_771F6A`) | `# TODO_VERIFY` path step `sub_772026/771D71` |
| `Client/sim/system/map_action_attack.gd` | `NPC_QUERY_STATE_24`, `NPC_ACTION_ATTACK_19` | Drive `vtables.txt` (`+12=sub_76BE7A`, `+24=sub_76E07A`, `+28=sub_76B965`) | `# TODO_VERIFY` full attack 775L |
| `Client/sim/system/map_action_square_init.gd` | `XML_KEY_COUNT_AI_BATTLE`, `XML_KEY_COUNT_MAP_OBJECT`, `execute` | `ca_part2.c:sub_877DD9` (`+16`: 3 pha `sub_877B61/876BDE/876C70`), `sub_877280/877575` | `# TODO_VERIFY` `CSquareGameContext` spawn |

## Trạng thái
- `DONE` (chưa chạy Godot headless test vì sandbox không có binary Godot).
