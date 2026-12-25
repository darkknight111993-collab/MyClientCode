# Session 02: Fix CCollidingObjectMan, CCollisionDetect, CEffectArea & CCollidingMapObject

- **Trạng thái**: `DONE`
- **File mục tiêu**:
  - `Client/sim/system/colliding_object_man.gd`
  - `Client/sim/system/collision_detect.gd`
  - `Client/sim/system/effect_area.gd`
  - `Client/sim/system/colliding_map_object.gd`
- **Neo C / Nguồn tra cứu**: `ca_part1.c` (`sub_6D9D68`, `sub_6DA1B6`, `sub_6DA23D`, `sub_6DA2EA`, `sub_6DA6F5`, `sub_6DA739`, `sub_6DA775`, `sub_6DABDB`, `sub_6DAC2C`, `sub_6DAD18`, `sub_6DAD59`, `sub_6DADCE`; `sub_6DAF1E`, `sub_6DAF4A`, `sub_6DB03A`, `sub_6DB298`; `sub_57A40E..sub_57A592`, `sub_57A5D3`, `sub_57B2D4`, `sub_57B338`, `sub_57C708`, `sub_57D05E`, `sub_57D18F`), `ca_part2.c` (`sub_97A34B`, `sub_97A40B`)

## Kết quả & Bảng kiểm chứng (`@c_ref`)

| File / Ký hiệu | Nguồn C (`@c_ref`) | Ghi chú xác minh |
|---|---|---|
| `Client/sim/system/colliding_object_man.gd` (`_step_and_prune_list`, `_prune_list_only`, `_prune_object_map`, `_prune_pending_attachments`, `step`) | `ca_part1.c:588710-588739` (`sub_6D9D68`), `589304-589364` (`sub_6DA6F5`, `sub_6DA739`), `589701-589732` (`sub_6DABDB`), `589817-589835` (`sub_6DAD59`) | List `0..2` vừa prune (`is_expired`) vừa tick (`step_tick`), list `3..4` chỉ prune; `pending_attachments` hết hạn khi `(last_step_arg - ts) & 0xFFFFFFFF >= 0x42` (66). |
| `Client/sim/system/colliding_object_man.gd` (`register_colliding`, `query_effect_area`, `query_colliding_rect`, `query_aux3_rect`) | `ca_part1.c:589367-589389` (`sub_6DA775`), `589038-589062` (`sub_6DA2EA`), `588966-588993` (`sub_6DA1B6`), `589735-589786` (`sub_6DAC2C`) | `query_effect_area` gọi `CEffectArea::check_hit` (`+20 = sub_57A5D3`); thêm đăng ký list 3/4 (`a4==0`/`a4==1`) và truy vấn rect trên list 4 & list 3. `@status: partial` do `sub_57A232` ngoài lớp. |
| `Client/sim/system/collision_detect.gd` (`segment_intersect`) | `ca_part1.c:589931-590081` (`sub_6DB03A`, L590018/590030/590039-590040) | Sửa phép chia slope theo chia nguyên C (`idiv`) rồi ép `float`; giữ `Vector2(a1.x, a2.y)` đúng bản decompile; hạ `@status: partial` do `dbl_C54260` chưa xác minh giá trị `.rdata`. |
| `Client/sim/system/effect_area.gd` (`unpack_from_packet`, `check_hit`) | `ca_part2.c:257123-257148` (`sub_97A40B`), `ca_part1.c:313119-313125` (`sub_57A5D3 -> sub_6DB298`) | Port giải gói 48B param struct và nối `check_hit` với `CollisionDetect.point_in_rect`. |
| `Client/sim/system/colliding_map_object.gd` (`_init`, `set_*`, `step_tick`, `set_state`, `expire`, `is_expired`, `check_rect_hit`, `get_rect`, `get_sub_type`, `get_uid`, `get_damage`, `get_hit_kind`) | `ca_part1.c:312898-313103` (`sub_57A40E..sub_57A592`), `315056-315072` (`sub_57C708`), `315599-315690` (`sub_57D05E`, `sub_57D18F`) | Port đủ 12 slot vtable `0xC30074` (`+0..+44`) và máy trạng thái 4 bước (`-1 -> 0 -> 1 -> 2 -> -1/expire`). Xác nhận lớp cha C++ là `ICollidingObject` (không phải `CGameObject`). `sub_980DE6` đánh dấu `# TODO_VERIFY`. |

## Bảng Asset
| Đường dẫn / Khóa trong C | Trạng thái trong `assets_compact.txt` |
|---|---|
| `Monster2nd/Obj_Fire01`, `Monster2nd/Obj_Fire02`, `Monster2nd/Obj_Tornado_Day_01`, `Monster2nd/Obj_Tornado_Night_01` (`sub_57D05E`, `0xC30000..0xC30050`) | `MISSING_ASSET` (chỉ có `fx/MonsterSeason2/Obj_Fire01_1..3` và `fx/MonsterSeason2/Tornado_Day_01`, `Tornado_Night_01`; không tự đổi tên). |
