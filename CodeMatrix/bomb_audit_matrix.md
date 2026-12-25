# Bomb Branch Audit Matrix (`ca.exe` IDA Export + Google Drive Assets vs Godot `Client/`)

- **Nguồn C Pseudocode (Drive `pseudocode.txt`)**: `1bsSCrYaMaXddenFEDL5te-lGH8etnHpu` (`index.txt`, `strings.txt`, `code_XXXX.c`) đối chiếu cùng `ca_part1.c` / `ca_part2.c`.
- **Nguồn Assets & Registry (Drive `assetsref.txt`)**: `1c5JaZBb3dtOpDeSaGTJNq4Do98GTtX6o` (`fx/`, `fx/ObjectTable/ObjectTable/objecttable.json`, `charte/`, `fxasset/`, `ca_class_registry_traced.json`) đối chiếu cùng `assets_compact.txt`.
- **Phạm vi Audit**: Toàn bộ **51 file** thuộc nhánh Bomb & Flame trong `Client/sim/bomb/` (48 file không thuộc nhóm bomber đã audit ở `bomber_audit_matrix.md`, bao gồm `bomb_owner_not_bomber.gd`, `gorpg_skill_bomb_missile.gd`, `gorpg_skill_dir_bomb.gd`), `Client/sim/system/map_action_bomb.gd`, `Client/sim/battle/go_flame.gd`, `Client/view/bomb/go_bomb_view.gd`, cộng **1 class RTTI chỉ có symbol** trong `ca.exe` (tổng **52 mục**).

---

## 1. Tóm tắt kết quả Audit (Đã sửa toàn bộ P0/P1)

| Nhóm đánh giá | Số lượng | Mức độ | Ghi chú |
|---|---:|---|---|
| **VERIFIED** (chuẩn C + asset Drive xác thực) | **33** | OK | Bao gồm 25 class đạt ban đầu + 7 class đã sửa/port xong P0–P1 + `CGOIamBossBigBombEffect` (xác minh 1-1 RTTI/dtor/ctor qua Drive `code_0145.c`/`code_0146.c`). |
| **BUG** (sai logic / sai tên asset / bịa công thức) | **0** | OK | Đã xử lý triệt để 4 lỗi P0–P1 (`CGOFlame`, `CGOSpecialThrowBomb`, `CBombDecoMan`, `CPresentBombBox`). |
| **FABRICATED_SHELL** (bịa tham số / hàm thực thi) | **0** | OK | `CMapActionBomb` đã viết lại theo đúng 10 tham số `sub_752A97` và gói tin 143 `sub_752B44 -> sub_71751A`. |
| **PARTIAL** (còn P2: làm phẳng kế thừa / `.rdata` chưa giải chiếu / thiếu anchor) | **19** | P2 | `CGOSpecialThrowBomb` (đã sửa xong lỗi P0, chỉ còn `.rdata`/IAT chưa giải chiếu trong `sub_57E51F`/`sub_57DDF1` gắn `TODO_VERIFY`), `CGOFallingNuclearBomb` (đã đổi sang `TEMPLATE_NAME = ""` + `TODO_VERIFY` cho `off_E42A38[0]`), 7 `CRpgSkill*Bomb*`, `CGOSealBomb`/`CGONpcBombMissile`/`CRPGBombDecoItem`/`CGOTimebombDisplay`, `CGOSnowBomb`, `CGOBombExplosionEffect`, `CGOSkillBombMissile`, `CShopActionSet*Bomb`, `GOBombView`. |
| **MISSING_IN_GODOT** (chỉ có RTTI) | **0** | OK | `CGOIamBossBigBombEffect` đã tìm thấy & xác minh qua Drive (`sub_576470`/`sub_57581B`). |

---

## 2. Cây kế thừa C++ thực tế (`ca.exe` — chứng minh qua base ctor call)

```text
IGridBaseBombUseAbleObject (sub_577A2E, code_0146.c)
├── CBombOwner (sub_579BFF, code_0147.c)
│   ├── CBombOwnerNotBomber (sub_579E9F, code_0147.c)
│   ├── CBombOwnerMonster (sub_6E390C, code_0298.c)
│   └── CBombOwnerDomino (sub_8742DF, code_0466.c)
└── CBombUseAble (sub_758A27, code_0347.c)

CGameObject (sub_58D298)
├── CGOBomb (sub_58FFBE, code_0156.c)                 [MI: CSensorTrigger sub_89FBC3(1)]
│   ├── CGOBombDomino (sub_875FE9, code_0466.c)       [MI: CDominoText tại this+552]
│   └── CGOGameBomb (sub_43E79D, code_0023.c)
│       ├── CGOSnowBomb (sub_5BD6AF, code_0175.c)
│       ├── CGOSpecialThrowBomb (sub_5BE66C, code_0176.c)
│       └── CHiddenCatchBomb (sub_43E876, code_0023.c)
├── CGOBombSprinkler (sub_75244F, code_0344.c)        [MI: CBombOwner sub_579BFF; KHÔNG kế thừa CGOBomb]
├── CGOFlame (sub_5ACBD7, code_0168.c)
├── CGOBombExplosionEffect (sub_58AE54, code_0154.c)
├── CGOEffectBombExplosion (sub_7DCD93, code_0402.c)
├── CGOHiddenCatchBombExplodeEffect (sub_440820, code_0024.c)
├── CGOFallingNuclearBomb (sub_7B3DD6, code_0385.c)
├── CGOSkillBombMissile (sub_7B46A2, code_0386.c)     [MI: CMovable sub_95191B]
├── CGOSyncObject (sub_888676)
│   └── CGOSealBomb (sub_769AE4, code_0354.c)         [Godot làm phẳng thành GameObject]
├── CGONpcBasicMon (sub_75F186)                       [MI: CMovable]
│   └── CGONpcBombMissile (sub_76056E, code_0350.c)   [Godot làm phẳng thành GameObject]
├── CGOMissionDisplay (sub_73E8C2)
│   └── CGOTimebombDisplay (sub_74EEB5, code_0343.c)  [Godot làm phẳng thành GameObject]
├── CGOShipEffect (sub_5BC0DC)
│   └── CGOShipEffectSharkEatBomb (sub_5BC14E, code_0175.c)
└── CGOBomberEffect (sub_576189, code_0146.c)
    ├── CGOHiddenCatchBombPointEffect (sub_576D04, code_0146.c)
    ├── CGORPGSkillCrossBomb (sub_576A1B, code_0146.c)
    ├── CGORPGSkillBombMissile (sub_576904, code_0146.c)   [PORTED: gorpg_skill_bomb_missile.gd]
    └── CGORPGSkillDirBomb (sub_576AD5, code_0146.c)       [PORTED: gorpg_skill_dir_bomb.gd]

CRpgSkill (sub_7ED0F2, code_0409.c)                   [Godot có sẵn Client/sim/skill/rpg_skill.gd nhưng 7 class dưới đều extends RefCounted!]
├── CRpgSkillDirBomb (sub_7EDA4A)
├── CRpgSkillCrossBomb (sub_7EDAB0)
├── CRPGSkillNuclearBomb (sub_7EDB15)
├── CRPGSkillFallingNuclearBomb (sub_7EDB7A)
├── CRPGSkillBombMissile (sub_7EDC4F)
├── CRPGSkillThrowNuclearBomb (sub_7EDEA8)
└── CRPGSkillRectNuclearBombBoss (sub_7EDF15)

CRPGItem (sub_8C7C98) -> CRPGDecoItem (sub_8C89BC) -> CRPGBombDecoItem (sub_8C8A78, code_0502.c)
CGameComponent (sub_73D1FF) -> CTimebombComponent (sub_74D842, code_0342.c)
CTimebombState (sub_74F033, code_0343.c)
├── CTimebombNondetermined (sub_74F5F9)
├── CTimebombDetermining (sub_74F420)
├── CTimebombRouletteStopping (sub_74F7A0)
└── CTimebombDetermined (sub_74F0C2)
CAIGoal (sub_7888EE) -> CAIGoalBomb (sub_78B323, code_0368.c)
CMapAction (sub_7DF4EE) -> CMapActionBomb (sub_752A97, code_0344.c)
CShopAction (sub_7EEEE6) -> CShopActionSetBomb (sub_7EEF69) / CShopActionSetRemoteBomb (sub_7EEFCD)
CNpcCollideStrategy -> CBombMissileCollider (sub_73F4F3, code_0337.c)
```

---

## 3. Audit Matrix chi tiết từng Class

### 3.1. Nhánh lõi (`CGOBomb`, `CGOGameBomb`, `CGOFlame`, `CBombDecoMan`, `GOBombView`)

| C++ Class | C++ Parent (Proven) | C Anchor (`@c_ref` / Drive file) | Godot File (`extends`) | Lines / C-Fns | Trạng thái | Ghi chú kiểm chứng & sai lệch |
|---|---|---|---|---:|---|---|
| `CGOBomb` | `CGameObject` + `CSensorTrigger` | `sub_58FFBE`, `sub_58FA7E`, `sub_59028D`, `sub_5903C2`, `sub_590450`, `sub_590533`, `sub_5905C1`, `sub_590A6C`, `sub_591125`, `sub_591133`, `sub_591141`, `sub_5911BE`, `sub_591263`, `sub_5913AF`, `sub_59164B`, `sub_59187C`, `sub_591BD0`, `sub_591BEE`, `sub_591C41`, `sub_591CE3`, `sub_591DB0`, `sub_591E1D`, `sub_592463`, `sub_592609` (`code_0156.c`/`code_0157.c`) | `Client/sim/bomb/go_bomb.gd` (`GameObject`) | 868L / 44 | **VERIFIED** | Đã sửa đủ 3 sai lệch: tách `is_thrown()` (`sub_591BD0`: `slide_state == 1 \|\| 2`) và `is_kick_sliding()` (`sub_591125`: `slide_state == 3`), sửa `can_draw_shadow` (`sub_591DB0`: ẩn bóng khi `is_thrown()`), `can_draw` (`sub_591C41`), `get_render_layer_type` (`sub_591BEE`), và `resolve_bomb_template` (`sub_592463` dùng `is_rpg_monster_bomb` `sub_58FA7E` & `is_thrown_arc != 0` `sub_5911BE`). |
| `CGOGameBomb` | `CGOBomb` | `sub_43E79D`, `sub_43E7DA`, `sub_43E7F8` (`code_0023.c`) | `Client/sim/bomb/go_game_bomb.gd` (`GOBomb`) | 10L / 1 | **VERIFIED** | Lớp con mỏng đúng với C (`sub_43E79D` chỉ gọi `sub_58FFBE` và đổi vftable). |
| `CGOFlame` | `CGameObject` | `sub_5ACBD7`, `sub_5ACC2D`, `sub_5ACC58`, `sub_5ACCCD`, `sub_5ACD4E`, `sub_5ACDEF`, `sub_5ACE1F`, `sub_5ACE4F`, `sub_5AD00C`, `sub_5AD155`, `sub_5AD15C`, `sub_5ADCDB` (`code_0168.c`) | `Client/sim/battle/go_flame.gd` (`GameObject`) | 308L / 13 | **VERIFIED** | Đã sửa lỗi P0: đổi `"Flame/FlameRPGC"`/`"Flame/FlameRPGM"` thành đúng chuỗi C (`0xC35624`/`0xC35638`) & Drive `fx/ObjectTable`: **`"Flame/FlameRPGChar"`** và **`"Flame/FlameRPGMon"`**. |
| `CBombDecoMan` | *(none)* | `sub_58F7B6`, `sub_591EEF`, `sub_591F35`, `sub_59200F`, `sub_5921A9`, `sub_5921EF`, `sub_5922C9` (`code_0156.c`/`code_0157.c`) | `Client/sim/bomb/bomb_deco_man.gd` (`RefCounted`) | 79L / 7 | **VERIFIED** | Đã sửa lỗi P1: bổ sung `format_bomb_explosion_key` (`sub_5921A9`: `"BombExplosion%03d"`) và `format_bomb_explosion_path` (`sub_5921EF`: `"BombExplosion/%s"`), cập nhật `register_bomb_explosion` & `check_explosion_table` (`sub_5922C9`). |
| `GOBombView` | `GameObjectView` | `sub_591CE3`, `sub_591DB0`, `Shadow/Shadow` (`0xC16888`) | `Client/view/bomb/go_bomb_view.gd` (`GameObjectView`) | 71L / 0 | **PARTIAL (P2)** | Dùng đúng `Shadow/Shadow`, fallback `Bomb/BasicBomb` -> `Bomb/Bomb00`, `compute_throw_render_y`, `get_draw_alpha` (shadow đã ẩn đúng khi ném nhờ sửa `GOBomb.can_draw_shadow`). Còn thiếu vẽ overlay/tooltip cho `CGOBombDomino` (`SQ_DominoToolTip00/01`) & `CGOSnowBomb` (`SnowBallEx1/2`). |

### 3.2. Nhóm Ownership, Interface, AI & Map Action (`Client/sim/bomb/` & `Client/sim/system/`)

| C++ Class | C++ Parent (Proven) | C Anchor (`@c_ref` / Drive file) | Godot File (`extends`) | Lines / C-Fns | Trạng thái | Ghi chú kiểm chứng & sai lệch |
|---|---|---|---|---:|---|---|
| `IGridBaseBombUseAbleObject` | *(interface)* | `sub_577A2E`, `sub_5785B1`, `sub_5787AE`, `sub_577AD6`, `sub_577B96` (`code_0146.c`/`code_0147.c`) | `i_grid_base_bomb_use_able_object.gd` (`RefCounted`) | 66L / 5 | **VERIFIED** | Interface khớp vtable trong C. |
| `CBombOwner` | `IGridBaseBombUseAbleObject` | `sub_579BFF`, `sub_577AD6`, `sub_577B50`, `sub_577B96`, `sub_5785B1`, `sub_5787AE`, `sub_578DD5`, `sub_57AE0A`, `sub_578A16`, `sub_579B97`, `sub_5781AA`, `sub_579DC0` (`code_0147.c`) | `bomb_owner.gd` (`IGridBaseBombUseAbleObject`) | 243L / 12 | **VERIFIED** | Logic pool bom, SFX (`9` / `334` / `355` khớp `sub_5781AA`), flags (`24`, `|4`, `|0x20`), stats & `TryPlaceBomb` khớp chuẩn C. |
| `CBombOwnerNotBomber` | `CBombOwner` | `sub_579E9F`, `sub_57AE59`, `sub_57AEFB`, `sub_57AF28` (`code_0147.c`/`code_0148.c`) | `bomb_owner_not_bomber.gd` (`BombOwner`) | 89L / 4 | **VERIFIED** | Kế thừa, công thức `RecomputeBounds` và packet hazard opcode 8 khớp C. |
| `CBombOwnerMonster` | `CBombOwner` | `sub_6E390C` (`code_0298.c`), `sub_6ED5A1` (`code_0302.c`) | `bomb_owner_monster.gd` (`BombOwner`) | 39L / 2 | **VERIFIED** | 8 trường khởi tạo khớp `sub_6E390C`. |
| `CBombOwnerDomino` | `CBombOwner` | `sub_8742DF`, `sub_874342` (`code_0466.c`) | `bomb_owner_domino.gd` (`BombOwner`) | 28L / 2 | **VERIFIED** | Tạo pool `GOBombDomino` + mảng `domino_texts` khớp `sub_874342`. |
| `CBombUseAble` | `IGridBaseBombUseAbleObject` | `sub_758A27`, `sub_7586AB`, `sub_758183`, `sub_758A5E`, `sub_758192`, `sub_758A6D` (`code_0347.c`) | `bomb_use_able.gd` (`IGridBaseBombUseAbleObject`) | 72L / 6 | **VERIFIED** | Delegate wrapper 6 hàm khớp C. |
| `CAIGoalBomb` | `CAIGoal` (`sub_7888EE`) | `sub_78B323`, `sub_78B356`, `sub_78B399`, `sub_78B3E6`, `sub_78B43B` (`code_0368.c`) | `ai_goal_bomb.gd` (`AIGoal`) | 120L / 5 | **VERIFIED** | `GOAL_BOMB=14`, cờ hành động `0x10`, chuyển trạng thái `1 -> 3` khớp `sub_78B43B`. |
| `CMapActionBomb` | `CMapAction` (`sub_7DF4EE`) | `sub_752A97`, `sub_752B01`, `sub_752B44`, `sub_71751A` (`code_0344.c`/`code_0319.c`) | `Client/sim/system/map_action_bomb.gd` (`MapAction`) | 117L / 4 | **VERIFIED** | Đã thay vỏ tự bịa bằng đúng 10 trường C của `sub_752A97` (`owner_id, pos_x, pos_y, target_row, target_col, extend_scope, power, damage, count, bomb_state`) và `execute` gọi dispatch gói tin 143 (`sub_752B44 -> sub_71751A`). |
| `CPresentBombBox` | *(none)* | `sub_658BF2`, `sub_657CD1`, `sub_657CDD`, `sub_658CD9`, `sub_657D41`, `sub_658E3B` (`code_0238.c`) | `present_bomb_box.gd` (`RefCounted`) | 134L / 6 | **VERIFIED** | Đã thay công thức tuyến tính bịa bằng đúng bảng `match` 72 dòng của `sub_658E3B` (bao gồm trả `-1` mặc định). |

### 3.3. Nhóm Bom chuyên biệt (`Client/sim/bomb/`)

| C++ Class | C++ Parent (Proven) | C Anchor (`@c_ref` / Drive file) | Godot File (`extends`) | Lines / C-Fns | Trạng thái | Ghi chú kiểm chứng & sai lệch |
|---|---|---|---|---:|---|---|
| `CGOBombDomino` | `CGOBomb` + `CDominoText` | `sub_875FE9`, `sub_8744A9`, `sub_876110`, `sub_8761FB` (`code_0466.c`) | `go_bomb_domino.gd` (`GOBomb`) | 53L / 4 | **VERIFIED** | Khớp C & Drive `fx/Square/SQ_DominoToolTip00`/`01`, offset `(-4,-66)` / `(2,-66)`. |
| `CGOBombSprinkler` | `CGameObject` + `CBombOwner` | `sub_75244F`, `sub_7524C2`, `sub_752562` (`code_0344.c`), `sub_579E30` | `go_bomb_sprinkler.gd` (`GameObject`) | 47L / 2 | **VERIFIED** | C `sub_75244F` chứng minh kế thừa `CGameObject` + MI `CBombOwner` (không phải `CGOBomb` như bản trace cũ). `can_draw() == false` khớp `sub_752562`. |
| `CGOSealBomb` | `CGOSyncObject` (`sub_888676(9)`) | `sub_769AE4`, `sub_769B75`, `sub_769A7B`, `sub_769BE0` (`code_0354.c`) | `go_seal_bomb.gd` (`GameObject`) | 110L / 4 | **PARTIAL (FLATTENED_BASE — P2)** | Logic rơi `y - 200`, gia tốc `+1/tick`, `Game/MonSealBomb` & `Shadow/Shadow` (xác thực Drive) chuẩn C; làm phẳng kế thừa `CGOSyncObject` thành `GameObject`. |
| `CGOSnowBomb` | `CGOGameBomb` | `sub_5BD6AF`, `sub_5BD91C`, `sub_5BD828`, `sub_5BD3C7`, `sub_57E51F`, `sub_5BDA2A`, `sub_5BDBA3`, `sub_5BDC1D` (`code_0175.c`) | `go_snow_bomb.gd` (`GOGameBomb`) | 132L / 8 | **PARTIAL (P2)** | Giữ đúng cả quirk `snap_to_grid` (`40*col, 40*row` không `+39` trong `sub_5BDBA3`) và asset Drive `Bomb/SnowBallEx1`/`Ex2`. Tuy nhiên `build_snow_spline` (`sub_57E51F`) chỉ xấp xỉ bằng `sin(t*PI)*10` và `get_snow_overlay_offset` (`sub_5BDC1D`, 115L C) bị rút gọn còn 1 dòng `Vector2i(-5, 5 if spline_dir == -1 else pos_y)`. |
| `CGOSpecialThrowBomb` | `CGOGameBomb` | `sub_5BE66C`, `sub_5BE721`, `sub_5BE81A`, `sub_5BE703`, `sub_5BE52B`, `sub_5BE87E`, `sub_5BE618`, `sub_5BEA72`, `sub_5BE96F`, `sub_5BEB00`, `sub_5BE5CA`, `sub_5BE5F1`, `sub_5BE59C`, `sub_57D833` (`code_0176.c`/`code_0149.c`) | `go_special_throw_bomb.gd` (`GOGameBomb`) | 264L / 14 | **PARTIAL (TODO_VERIFY_RDATA — P2)** | Đã sửa xong lỗi P0: `start_throw` khởi tạo `target_px_x/y` từ ô gốc `(grid_col, grid_row)` trước `super.start_throw`, sửa `origin_x/y` theo `sub_5BE775`/`sub_5BE545`, sửa guard `is_thrown()` ở `has_reached_target`/`can_draw`/`can_draw_shadow`, thứ tự `step_anim` (`sub_5BE59C`), và port `sub_57D833` lấy mẫu polyline. Chỉ còn hằng `.rdata` chưa giải chiếu (`dbl_C300B0`, `dbl_C14050`, `dbl_C121B0`, `dbl_C300A8`, IAT `dword_C0F720`) ở `sub_57E51F`/`sub_57DDF1` được tách thành `Callable` đánh dấu `TODO_VERIFY`. |
| `CHiddenCatchBomb` | `CGOGameBomb` | `sub_43E876`, `sub_43E845`, `sub_43E85C`, `sub_43E829` (`code_0023.c`) | `hidden_catch_bomb.gd` (`GOGameBomb`) | 34L / 4 | **VERIFIED** | Khớp 4 hàm C. |
| `CHiddenCatchBombOperator` | `CGameStage` (`sub_6E1585`) | `sub_43F160`, `sub_43F51A`, `sub_43EBEA`, `sub_43EB1B`, `sub_43F36E` (`code_0023.c`) | `hidden_catch_bomb_operator.gd` (`RefCounted`) | 94L / 5 | **VERIFIED** | Mảng 16 `CHiddenCatchBomb`, `3000ms` fuse, mode 0/3 & sự kiện competition code 4 khớp C. |

### 3.4. Nhóm Bomb Effects & Projectiles/Missiles (`Client/sim/bomb/` + 3 class thiếu)

| C++ Class | C++ Parent (Proven) | C Anchor (`@c_ref` / Drive file) | Godot File (`extends`) | Lines / C-Fns | Trạng thái | Ghi chú kiểm chứng & sai lệch |
|---|---|---|---|---:|---|---|
| `CGOBombExplosionEffect` | `CGameObject` | `sub_58AE54` (`code_0154.c`), `sub_583A63` (`code_0151.c`), `sub_5921EF` (`code_0157.c`), `0xC56CD8` (`sub_731176`) | `go_bomb_explosion_effect.gd` (`GameObject`) | 61L / 3 | **PARTIAL (P2)** | `BombExplosion/BombExplosion%03d` & `Wave/BombExplosion%03d` khớp C và Drive. Sai lệch nhẹ: `@orig_method: 0x00583A9D` **không tồn tại** trong `func_index.json` lẫn Drive `index.txt` (gần nhất là `sub_583ABB`); `DEFAULT_DURATION_TICKS = 16` tự thêm làm fallback. |
| `CGOEffectBombExplosion` | `CGameObject` | `sub_7DCD93`, `sub_7DCB7E`, `sub_7DC499` (`code_0402.c`) | `go_effect_bomb_explosion.gd` (`GameObject`) | 29L / 3 | **VERIFIED** | Khớp chính xác 3 hàm trong `code_0402.c`. |
| `CGOHiddenCatchBombExplodeEffect` | `CGameObject` | `sub_440820`, `sub_44072F`, `sub_43F7B5` (`code_0024.c`) | `go_hidden_catch_bomb_explode_effect.gd` (`GameObject`) | 37L / 3 | **VERIFIED** | Khớp 3 hàm & `Game/SnowExplode` (`0xC14D60`, xác thực Drive `fx/ObjectTable`). |
| `CGOHiddenCatchBombPointEffect` | `CGOBomberEffect` | `sub_576D04` (`code_0146.c`) | `go_hidden_catch_bomb_point_effect.gd` (`GOBomberEffect`) | 13L / 1 | **VERIFIED** | Khớp `sub_576D04` & `HiddenCatch/HC_BomberPoint` (`0xC2F8E4`, xác thực Drive `fx/ObjectTable`). |
| `CGOShipEffectSharkEatBomb` | `CGOShipEffect` (`sub_5BC0DC`) | `sub_5BC14E`, `sub_5BC1F2`, `sub_5BC1B1`, `sub_5BC2C8`, `sub_5BC3BD`, `sub_5BC2F0` (`code_0175.c`) | `go_ship_effect_shark_eat_bomb.gd` (`GOShipEffect`) | 66L / 6 | **VERIFIED** | Khớp 6 hàm C, offset `(20, 35)` và `Effect/ShipEffect_EatBomb01` (xác thực Drive `fx/ObjectTable`). |
| `CGOFallingNuclearBomb` | `CGameObject` | `sub_7B3DD6`, `sub_7B3E86`, `sub_7B3EF5`, `sub_7B4055` (`code_0385.c`) | `go_falling_nuclear_bomb.gd` (`GameObject`) | 98L / 4 | **PARTIAL (TODO_VERIFY_RDATA — P2)** | Logic rơi (`TARGET_Y_OFFSET=25`, `START_ROW_OFFSET=5`, packet 188, skill 3) khớp C. Đã bỏ chuỗi suy đoán `"Game/MonSealBomb"`, đặt `TEMPLATE_NAME = ""` gắn `# TODO_VERIFY` cho con trỏ `.rdata` `off_E42A38[0]` chờ xác thực trên IDA `.i64`. |
| `CGONpcBombMissile` | `CGONpcBasicMon` (`sub_75F186`) | `sub_76056E`, `sub_76001C`, `sub_75C793`, `sub_75C6EF`, `sub_7604DE`, `sub_75D0AF` (`code_0350.c`) | `go_npc_bomb_missile.gd` (`GameObject`) | 92L / 5 | **PARTIAL (WRONG_BASE_CLASS — P2)** | Timer `200ms`/`66ms`, `MISSILE_BOMB_TYPE=11`, cảnh báo `cur_dir+11` khớp C; nhưng kế thừa thẳng `GameObject` thay vì `CGONpcBasicMon` (`sub_75F186`), mất phần di chuyển/va chạm NPC. |
| `CBombMissileCollider` | `CNpcCollideStrategy` | `sub_73F4F3`, `sub_73F521` (`code_0337.c`), `sub_952297`, `sub_9522A6` | `bomb_missile_collider.gd` (`RefCounted`) | 43L / 4 | **VERIFIED** | Khớp 4 hàm C (gọi `can_detonate()` -> `on_impact()`). |
| `CGOSkillBombMissile` | `CGameObject` + `CMovable` (`sub_95191B`) | `sub_7B46A2`, `sub_7B4A08`, `sub_7B45F9`, `sub_7B462A`, `sub_7B4134`, `sub_7B505C`, `sub_7B4AF6`, `sub_7B489B`, `sub_7B496A`, `sub_7B49EA` (`code_0386.c`) | `go_skill_bomb_missile.gd` (`GameObject`) | 201L / 10 | **PARTIAL (P2)** | State machine tên lửa (`0..3 -> 5..8 -> 14..17 -> 18..21`), offset `(8, -10)`, `Game/RPGBombMissile` (xác thực Drive `fx/ObjectTable`) khớp C. Sai lệch: `@orig_method: 0x007B56C3` không có trong `func_index.json` / Drive `index.txt` (gần nhất là `sub_7B5685`); thiếu kiểm tra va chạm bản đồ của `CMovable`. |
| `CGORPGSkillCrossBomb` | `CGOBomberEffect` | `sub_576A1B` (`code_0146.c`) | `gorpg_skill_cross_bomb.gd` (`GOBomberEffect`) | 12L / 1 | **VERIFIED** | Khớp `sub_576A1B` & `RPG/SkillCrossBomb` (xác thực Drive `fx/ObjectTable`). |
| `CGORPGSkillBombMissile` | `CGOBomberEffect` | `sub_576904`, `sub_575B53` (`code_0146.c`), `"RPG/SkillBombMissile"` (`0xC2F7FC`) | `gorpg_skill_bomb_missile.gd` (`GOBomberEffect`) | 13L / 2 | **VERIFIED** | Đã port mới theo đúng `sub_576904`/`sub_575B53` & template `RPG/SkillBombMissile` (xác thực Drive `fx/ObjectTable`). |
| `CGORPGSkillDirBomb` | `CGOBomberEffect` | `sub_576AD5`, `sub_575C52` (`code_0146.c`), `"RPG/SkillDirBomb"` (`0xC2F864`) | `gorpg_skill_dir_bomb.gd` (`GOBomberEffect`) | 13L / 2 | **VERIFIED** | Đã port mới theo đúng `sub_576AD5`/`sub_575C52` & template `RPG/SkillDirBomb` (xác thực Drive `fx/ObjectTable`). |
| `CGOIamBossBigBombEffect` | `CGOBomberEffect` (`sub_576189`) | `sub_576470` (`code_0146.c:261-289`), `sub_57581B` (`code_0145.c:1681`), `0xE2D1D4` | `Client/sim/modes/go_iam_boss_big_bomb_effect.gd` (`GOBomberEffect`) | 32L / 4 | **VERIFIED** | Khớp 1-1 bảng RTTI/vftable/dtor/ctor qua 14 class liên tiếp `0xE2D1AC..0xE2D3B0`; load `Game/SnowBallBigSnow` (OT id=`466`), `sub_58D3E9(a3)`, SFX `0->339`/`1->340` (`sub_6734D5`). Ghi chú: `0` direct callers trong binary. |

### 3.5. Nhóm RPG Bomb Skills, Deco & Shop Actions (`Client/sim/bomb/`)

| C++ Class | C++ Parent (Proven) | C Anchor (`@c_ref` / Drive file) | Godot File (`extends`) | Lines / C-Fns | Trạng thái | Ghi chú kiểm chứng & sai lệch |
|---|---|---|---|---:|---|---|
| `CRPGBombDecoItem` | `CRPGDecoItem` (`sub_8C89BC`) | `sub_8C8A78`, `sub_8CBEB1`, `sub_8C8F2B`, `sub_8C8F5D` (`code_0502.c`) | `rpg_bomb_deco_item.gd` (`RefCounted`) | 52L / 4 | **PARTIAL (WRONG_BASE_CLASS — P2)** | `CATEGORY_BOMB_DECO=14` & getter đúng C; làm phẳng kế thừa `CRPGDecoItem -> CRPGItem` thành `RefCounted`. |
| `CRpgSkillDirBomb` | `CRpgSkill` (`sub_7ED0F2`) | `sub_7EDA4A`, `sub_7EE3AF`, `sub_7EC9FB`, `sub_9C26AF`, `sub_7ECA42` (`code_0409.c`) | `rpg_skill_dir_bomb.gd` (`RefCounted`) | 66L / 5 | **PARTIAL (WRONG_BASE_CLASS — P2)** | Logic `SKILL_TYPE=0`, `COL=2`, serialize khớp C; nhưng `extends RefCounted` dù `Client/sim/skill/rpg_skill.gd` (`RpgSkill`) đã tồn tại! |
| `CRpgSkillCrossBomb` | `CRpgSkill` (`sub_7ED0F2`) | `sub_7EDAB0`, `sub_7EE3E3`, `sub_7ECA64`, `sub_7ECA91`, `sub_7ECA9D` (`code_0409.c`) | `rpg_skill_cross_bomb.gd` (`RefCounted`) | 61L / 5 | **PARTIAL (WRONG_BASE_CLASS — P2)** | Logic `SKILL_TYPE=1`, `COL=2` khớp C; `extends RefCounted` thay vì `RpgSkill`. |
| `CRPGSkillNuclearBomb` | `CRpgSkill` (`sub_7ED0F2`) | `sub_7EDB15`, `sub_7EE417`, `sub_7ECABF`, `sub_7ECAEC`, `sub_7ECAF8` (`code_0409.c`) | `rpg_skill_nuclear_bomb.gd` (`RefCounted`) | 61L / 5 | **PARTIAL (WRONG_BASE_CLASS — P2)** | Logic `SKILL_TYPE=2`, `COL=3` khớp C; `extends RefCounted` thay vì `RpgSkill`. |
| `CRPGSkillFallingNuclearBomb` | `CRpgSkill` (`sub_7ED0F2`) | `sub_7EDB7A`, `sub_7EE44B`, `sub_7ECB48`, `sub_7ECE71`, `sub_7ECB1A`, `sub_7ECB26` (`code_0409.c`) | `rpg_skill_falling_nuclear_bomb.gd` (`RefCounted`) | 90L / 6 | **PARTIAL (WRONG_BASE_CLASS — P2)** | Logic `SKILL_TYPE=3`, `COL=2`, `RANGE_COL=4`, tính tọa độ rơi 4 hướng khớp C; `extends RefCounted` thay vì `RpgSkill`. |
| `CRPGSkillBombMissile` | `CRpgSkill` (`sub_7ED0F2`) | `sub_7EDC4F`, `sub_7EE4B3`, `sub_7ECBDD`, `sub_9C28F8`, `sub_7ECC24` (`code_0409.c`) | `rpg_skill_bomb_missile.gd` (`RefCounted`) | 78L / 5 | **PARTIAL (WRONG_BASE_CLASS — P2)** | Logic `SKILL_TYPE=5`, `COL=2`, serialize 7 trường khớp C; `extends RefCounted` thay vì `RpgSkill`. |
| `CRPGSkillThrowNuclearBomb` | `CRpgSkill` (`sub_7ED0F2`) | `sub_7EDEA8`, `sub_7EE5EB`, `sub_7ED005`, `sub_9C2BB5`, `sub_7ECD6C` (`code_0409.c`) | `rpg_skill_throw_nuclear_bomb.gd` (`RefCounted`) | 81L / 5 | **PARTIAL (WRONG_BASE_CLASS — P2)** | Logic `SKILL_TYPE=11`, `COL=2` khớp C; `extends RefCounted` thay vì `RpgSkill`. |
| `CRPGSkillRectNuclearBombBoss` | `CRpgSkill` (`sub_7ED0F2`) | `sub_7EDF15`, `sub_7EE61F`, `sub_7ED04B`, `sub_9C2B1A`, `sub_7ECD9A` (`code_0409.c`) | `rpg_skill_rect_nuclear_bomb_boss.gd` (`RefCounted`) | 81L / 5 | **PARTIAL (WRONG_BASE_CLASS — P2)** | Logic `SKILL_TYPE=12`, `COL=2` khớp C; `extends RefCounted` thay vì `RpgSkill`. |
| `CShopActionSetBomb` | `CShopAction` (`sub_7EEEE6`) | `sub_7EEF69`, `sub_7EEFAF` (`code_0410.c`) | `shop_action_set_bomb.gd` (`ShopAction`) | 25L / 1 | **PARTIAL (P2)** | Ctor `sub_7EEF69` đúng kế thừa & trường; `execute()` chưa gắn `@c_ref` virtual C. |
| `CShopActionSetRemoteBomb` | `CShopAction` (`sub_7EEEE6`) | `sub_7EEFCD`, `sub_7EF00D` (`code_0410.c`) | `shop_action_set_remote_bomb.gd` (`ShopAction`) | 23L / 1 | **PARTIAL (P2)** | Ctor `sub_7EEFCD` đúng kế thừa & trường; `execute()` chưa gắn `@c_ref` virtual C. |

### 3.6. Nhóm Timebomb State Machine & Display (`Client/sim/bomb/`)

| C++ Class | C++ Parent (Proven) | C Anchor (`@c_ref` / Drive file) | Godot File (`extends`) | Lines / C-Fns | Trạng thái | Ghi chú kiểm chứng & sai lệch |
|---|---|---|---|---:|---|---|
| `CTimebombComponent` | `CGameComponent` (`sub_73D1FF(13)`) | `sub_74D842`, `sub_74D34D`, `sub_74D384`, `sub_74D428`, `sub_74D3B5`, `sub_74D403`, `sub_74D407`, `sub_74D414`, `sub_74D59C`, `sub_74D24F`, `sub_74D270` (`code_0342.c`) | `timebomb_component.gd` (`GameComponent`) | 154L / 11 | **VERIFIED** | `COMPONENT_ID=13`, 4 state + `TimebombRoulette`, 11 C refs khớp chuẩn. |
| `CTimebombState` | *(base)* | `sub_74F033`, `sub_74F955`, `sub_74F087`, `sub_74F088` (`code_0343.c`) | `timebomb_state.gd` (`RefCounted`) | 52L / 4 | **VERIFIED** | Base state + chuyển sang `STATE_DETERMINING` khi `sub_op == 1` khớp C. |
| `CTimebombNondetermined` | `CTimebombState` | `sub_74F5F9`, `sub_74F682`, `sub_74F6C4`, `sub_74F733` (`code_0343.c`) | `timebomb_nondetermined.gd` (`TimebombState`) | 58L / 4 | **VERIFIED** | Delay `20000ms`, gửi packet `156/1`, thông báo lỗi khớp nguyên văn C. |
| `CTimebombDetermining` | `CTimebombState` | `sub_74F420`, `sub_74F4A9`, `sub_74F4DE`, `sub_74F564` (`code_0343.c`) | `timebomb_determining.gd` (`TimebombState`) | 69L / 4 | **VERIFIED** | Quay tối thiểu `3000ms`, packet `156/2`, chuyển `STATE_ROULETTE_STOPPING` khớp C. |
| `CTimebombRoulette` | *(none)* | `sub_74D977`, `sub_74DA4A`, `sub_74DAAF`, `sub_74DADB`, `sub_74DAF4`, `sub_74DB09`, `sub_74DBE1`, `sub_74DC3E`, `sub_74DA5B` (`code_0342.c`) | `timebomb_roulette.gd` (`RefCounted`) | 150L / 9 | **VERIFIED** | Bước `200ms`, 16 slot / 12 HUD `(623, 85 + 43*slot)`, SFX `163`, asset `Game/Kill_Crown` & `Game/TimebombSlot` đều xác thực trên Drive. |
| `CTimebombRouletteStopping` | `CTimebombState` | `sub_74F7A0`, `sub_74F80D`, `sub_74F86C`, `sub_74F8DE` (`code_0343.c`) | `timebomb_roulette_stopping.gd` (`TimebombState`) | 68L / 4 | **VERIFIED** | Giữ `200ms` sau khi trúng `target_slot` rồi chuyển `STATE_DETERMINED` khớp C. |
| `CTimebombDetermined` | `CTimebombState` | `sub_74F0C2`, `sub_74F197`, `sub_74F247`, `sub_74F27F`, `sub_74F287`, `sub_74F357`, `sub_74F364`, `sub_74F147` (`code_0343.c`) | `timebomb_determined.gd` (`TimebombState`) | 123L / 8 | **VERIFIED** | Chuyển bom (`156/4`, `156/5`, `sub_op==3`), SFX `164`, `Game/Kill_ImageNo-Revive` xác thực Drive. |
| `CGOTimebombDisplay` | `CGOMissionDisplay` (`sub_73E8C2`) | `sub_74EEB5`, `sub_74EF42` (`code_0343.c`) | `go_timebomb_display.gd` (`GameObject`) | 51L / 2 | **PARTIAL (FLATTENED_BASE — P2)** | `Dialog/DlgMissionTimebomb` (xác thực Drive), vị trí `(175,266)`/`(157,86)`, `DEFAULT_DURATION=35` khớp `sub_74EF42`; làm phẳng `CGOMissionDisplay` thành `GameObject`. |

---

## 4. Bảng đối chiếu Asset nhánh Bomb với Google Drive (`assetsref.txt`)

| Đường dẫn trong Godot / C | File tham chiếu | Kết quả đối chiếu Google Drive (`assetsref.txt`) | Trạng thái |
|---|---|---|---|
| `Flame/FlameRPGChar`, `Flame/FlameRPGMon` | `Client/sim/battle/go_flame.gd` L297, L300 | Đã sửa từ `FlameRPGC`/`FlameRPGM` sang đúng chuỗi C (`0xC35624`, `0xC35638`) & xác thực `True` trong Drive `fx/ObjectTable/ObjectTable/objecttable.json`. | **VERIFIED_ON_DRIVE (FIXED)** |
| `BombExplosion/BombExplosion%03d` | `Client/sim/bomb/bomb_deco_man.gd` L38–44, L67 | Đã sửa `CBombDecoMan` từ `BombDeco/Bomb%03d` sang đúng `sub_5921A9`/`sub_5921EF` (`BombExplosion/BombExplosion%03d`, xác thực `BombExplosion/BombExplosion001` trên Drive `fx/ObjectTable`). | **VERIFIED_ON_DRIVE (FIXED)** |
| `off_E42A38[0]` trong `GOFallingNuclearBomb` | `Client/sim/bomb/go_falling_nuclear_bomb.gd` L6–7 | Đã gỡ chuỗi suy đoán `"Game/MonSealBomb"`, để `TEMPLATE_NAME = ""` gắn `# TODO_VERIFY` chờ xác thực từ `.rdata` IDA `.i64`. | **TODO_VERIFY (P2)** |
| `Bomb/BasicBomb`, `Bomb/RemoteBomb`, `Bomb/SprinklerBomb`, `Bomb/RPGMonBomb01` | `go_bomb.gd`, `bomb_owner.gd`, `go_bomb_view.gd` | Cả 4 đều xác thực `True` trong Drive `fx/ObjectTable/ObjectTable/objecttable.json`; fallback sprite `fx/Bomb/Bomb00/` xác thực `[FIMST]`. | **VERIFIED_ON_DRIVE** |
| `Flame/Flame` (cùng `Flame/FlameSnow`, `Flame/FlamePebble`) | `go_flame.gd` | Xác thực `True` trong Drive `fx/ObjectTable/ObjectTable/objecttable.json`. | **VERIFIED_ON_DRIVE** |
| `Bomb/SnowBallEx1`, `Bomb/SnowBallEx2` | `go_snow_bomb.gd` | Xác thực trực tiếp tại `fx/Bomb/SnowBallEx1/`, `fx/Bomb/SnowBallEx2/` `[FIMST]`. | **VERIFIED_ON_DRIVE** |
| `Square/SQ_DominoToolTip00`, `Square/SQ_DominoToolTip01` | `go_bomb_domino.gd` | Xác thực trực tiếp tại `fx/Square/SQ_DominoToolTip00/`, `fx/Square/SQ_DominoToolTip01/` `[FIMST]`. | **VERIFIED_ON_DRIVE** |
| `Shadow/Shadow` | `go_bomb_view.gd`, `go_seal_bomb.gd`, `go_falling_nuclear_bomb.gd` | Xác thực trực tiếp tại `fx/Shadow/Shadow/` `[FIMST]`. | **VERIFIED_ON_DRIVE** |
| `Game/SnowExplode`, `HiddenCatch/HC_BomberPoint`, `HiddenCatch/HC_Point`, `Effect/ShipEffect_EatBomb01`, `Game/RPGBombMissile`, `RPG/SkillCrossBomb` | `go_hidden_catch_bomb_*`, `go_ship_effect_shark_eat_bomb.gd`, `go_skill_bomb_missile.gd`, `gorpg_skill_cross_bomb.gd` | Tất cả đều xác thực `True` trong Drive `fx/ObjectTable/ObjectTable/objecttable.json`. | **VERIFIED_ON_DRIVE** |
| `RPG/SkillBombMissile`, `RPG/SkillDirBomb` | `gorpg_skill_bomb_missile.gd`, `gorpg_skill_dir_bomb.gd` (`sub_576904`, `sub_576AD5`) | Xác thực `True` trong Drive `fx/ObjectTable/ObjectTable/objecttable.json` (đã port mới 2 class Godot tương ứng). | **VERIFIED_ON_DRIVE (PORTED)** |
| `Game/TimebombSlot`, `Game/Kill_Crown`, `Game/Kill_ImageNo-Revive`, `Dialog/DlgMissionTimebomb`, `GlobalUI/Glob_ToolTip` | `timebomb_roulette.gd`, `timebomb_determined.gd`, `go_timebomb_display.gd`, `present_bomb_box.gd` | Tất cả đều xác thực trực tiếp trên Drive `fx/Game/`, `fx/Dialog/`, `fx/GlobalUI/` `[FIMST]` (và `Game/TimebombSlot` trong `fx/ObjectTable`). | **VERIFIED_ON_DRIVE** |
| `Icon/Bomb%03dicon`, `Wave/BombExplosion%03d` | `bomb_deco_man.gd`, `go_bomb_explosion_effect.gd` | Xác thực trên Drive `charte/Icon/Bomb001icon/` (`0xC77364`) và `fx/Wave/BombExplosion001/002/004/sound.ogg` (`0xC56CD8`). | **VERIFIED_ON_DRIVE** |

---

## 5. Trạng thái xử lý lỗi (Actionable Findings)

1. ~~**[P0] `CGOFlame` (`Client/sim/battle/go_flame.gd`)**~~: **ĐÃ SỬA** (`Flame/FlameRPGChar`, `Flame/FlameRPGMon`).
2. ~~**[P0] `CGOSpecialThrowBomb` (`Client/sim/bomb/go_special_throw_bomb.gd`)**~~: **ĐÃ SỬA** (khởi tạo cursor từ ô gốc trước `super.start_throw`, guard `is_thrown()`, port `sub_57D833`; tách hằng `.rdata`/IAT chưa giải chiếu thành `Callable` gắn `TODO_VERIFY`).
3. ~~**[P1] `CBombDecoMan` (`Client/sim/bomb/bomb_deco_man.gd`)**~~: **ĐÃ SỬA** (`format_bomb_explosion_key` `sub_5921A9`, `format_bomb_explosion_path` `sub_5921EF`, `BombExplosion/BombExplosion%03d`).
4. ~~**[P1] `CGOBomb` (`Client/sim/bomb/go_bomb.gd`)**~~: **ĐÃ SỬA** (`is_thrown` `sub_591BD0` / `is_kick_sliding` `sub_591125`, `can_draw_shadow` `sub_591DB0`, `resolve_bomb_template` theo `sub_58FA7E` & `sub_5911BE`).
5. ~~**[P1] `CPresentBombBox` (`Client/sim/bomb/present_bomb_box.gd`)**~~: **ĐÃ SỬA** (đúng bảng `match` 72 dòng của `sub_658E3B`).
6. ~~**[P1] `CMapActionBomb` (`Client/sim/system/map_action_bomb.gd`)**~~: **ĐÃ SỬA** (đủ 10 trường `sub_752A97` + dispatch gói tin 143 `sub_752B44 -> sub_71751A`).
7. ~~**[P1] Port 2 class hiệu ứng RPG Bomb còn thiếu**~~: **ĐÃ PORT** (`Client/sim/bomb/gorpg_skill_bomb_missile.gd`, `Client/sim/bomb/gorpg_skill_dir_bomb.gd`).
8. **[P2] Hạng mục còn lại (chưa sửa theo phạm vi P0/P1)**:
   - Đổi 7 class `Client/sim/bomb/rpg_skill_*.gd` sang `extends RpgSkill` (`Client/sim/skill/rpg_skill.gd`).
   - Sửa 2 anchor không tồn tại (`0x00583A9D` ở `go_bomb_explosion_effect.gd`, `0x007B56C3` ở `go_skill_bomb_missile.gd`); xác thực `.rdata` `off_E42A38[0]` (đã gắn `TODO_VERIFY` ở `go_falling_nuclear_bomb.gd`) và `dbl_C300B0`/`dbl_C14050`/`dbl_C121B0`/`dbl_C300A8`/`dword_C0F720` (`TODO_VERIFY` ở `go_special_throw_bomb.gd`); hoàn thiện `GOBombView` cho Domino/Snow overlay và kiểm tra việc làm phẳng base ở `CGOSealBomb`, `CGONpcBombMissile`, `CRPGBombDecoItem`, `CGOTimebombDisplay`.

---

## 6. Bảng kiểm chứng (Verification Table)

| Mục đã audit | Nguồn C gốc đã đối chiếu (`ca.exe` / Drive `pseudocode.txt`) |
|---|---|
| `go_bomb.gd`, `bomb_deco_man.gd`, `go_bomb_view.gd` | `code_0156.c`..`code_0157.c`: `sub_58FFBE`, `sub_58FA7E`, `sub_591125`, `sub_591133`, `sub_591141`, `sub_5911BE`, `sub_591BD0`, `sub_591C41`, `sub_591CE3`, `sub_591DB0`, `sub_591EEF`, `sub_591F35`, `sub_59200F`, `sub_5921A9`, `sub_5921EF`, `sub_5922C9`, `sub_592463`, `sub_592609`, `sub_58DADD`, `sub_58DC70` |
| `go_game_bomb.gd`, `hidden_catch_bomb.gd`, `hidden_catch_bomb_operator.gd` | `code_0023.c`: `sub_43E79D`, `sub_43E7DA`, `sub_43E7F8`, `sub_43E876`, `sub_43F160` |
| `go_flame.gd` | `code_0168.c`: `sub_5ACBD7`, `sub_5ACC2D`, `sub_5ACC58`, `sub_5ACE4F`, `sub_5AD00C`, `sub_5ADCDB`; `strings.txt`: `0xC35618`, `0xC35624`, `0xC35638` |
| `i_grid_base_bomb_use_able_object.gd`, `bomb_owner*.gd`, `bomb_use_able.gd` | `code_0146.c`..`code_0148.c` (`sub_577A2E`, `sub_577AD6`, `sub_5781AA`, `sub_578A16`, `sub_579BFF`, `sub_579DC0`, `sub_579E9F`), `code_0298.c` (`sub_6E390C`), `code_0347.c` (`sub_758A27`), `code_0466.c` (`sub_8742DF`, `sub_874342`) |
| `ai_goal_bomb.gd`, `map_action_bomb.gd`, `present_bomb_box.gd` | `code_0368.c` (`sub_78B323`, `sub_78B43B`), `code_0344.c` (`sub_752A97`, `sub_752B01`, `sub_752B44`), `code_0238.c` (`sub_658BF2`, `sub_658CD9`, `sub_658E3B`) |
| `go_bomb_domino.gd`, `go_bomb_sprinkler.gd`, `go_seal_bomb.gd`, `go_snow_bomb.gd`, `go_special_throw_bomb.gd` | `code_0466.c` (`sub_875FE9`), `code_0344.c` (`sub_75244F`, `sub_7524C2`), `code_0354.c` (`sub_769AE4`, `sub_769A44`), `code_0175.c` (`sub_5BD6AF`, `sub_5BDBA3`, `sub_5BDC1D`), `code_0176.c` (`sub_5BE66C`, `sub_5BE87E`, `sub_5BE96F`), `code_0149.c` (`sub_57E51F`) |
| `go_*effect*.gd`, `go_falling_nuclear_bomb.gd`, `go_*missile*.gd`, `bomb_missile_collider.gd`, `gorpg_skill_*.gd` | `code_0154.c` (`sub_58AE54`), `code_0151.c` (`sub_583A63`), `code_0402.c` (`sub_7DCD93`, `sub_7DCB7E`, `sub_7DC499`), `code_0024.c` (`sub_440820`, `sub_44072F`, `sub_43F7B5`), `code_0146.c` (`sub_576904`, `sub_576A1B`, `sub_576AD5`, `sub_576D04`), `code_0175.c` (`sub_5BC14E`), `code_0385.c` (`sub_7B3DD6`, `sub_7B3EF5`), `code_0350.c` (`sub_75F186`, `sub_76056E`), `code_0337.c` (`sub_73F4F3`, `sub_73F521`), `code_0386.c` (`sub_7B46A2`) |
| `rpg_bomb_deco_item.gd`, `rpg_skill_*.gd` (7 files), `shop_action_set_*bomb.gd` | `code_0502.c` (`sub_8C89BC`, `sub_8C8A78`), `code_0409.c` (`sub_7ED0F2`, `sub_7EDA4A`..`sub_7EDF15`), `code_0410.c` (`sub_7EEF69`, `sub_7EEFAF`, `sub_7EEFCD`, `sub_7EF00D`) |
| `timebomb_*.gd` (7 files), `go_timebomb_display.gd` | `code_0342.c` (`sub_74D842`, `sub_74D977`), `code_0343.c` (`sub_74EEB5`, `sub_74F033`, `sub_74F0C2`, `sub_74F420`, `sub_74F5F9`, `sub_74F7A0`) |
