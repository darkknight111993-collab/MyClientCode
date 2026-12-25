# Tile Branch Audit Matrix (`ca.exe` IDA Export + Google Drive Assets vs Godot `Client/`)

- **Nguồn C Pseudocode (Drive `pseudocode.txt`)**: `1bsSCrYaMaXddenFEDL5te-lGH8etnHpu` (`index.txt`, `strings.txt`, `code_0001.c`, `code_0031.c`, `code_0050.c`, `code_0176.c`, `code_0177.c`, `code_0344.c`, `code_0360.c`, `code_0571.c`, `code_0572.c`) đối chiếu cùng `ca_part1.c` / `ca_part2.c` (`func_index.json`).
- **Nguồn Assets & Registry (Drive `assetsref.txt`)**: `1c5JaZBb3dtOpDeSaGTJNq4Do98GTtX6o` (`fx/ObjectTable/ObjectTable/objecttable.json`, `fx/BnbOlympic/`, `fx/Item/`, `fx/LobbySquare/`, `fx/GlobalUI/`, `fx/Square/`, `fx/TileInfo/`, `ca_class_registry_traced.json`) đối chiếu cùng `assets_compact.txt`.
- **Phạm vi Audit (sau khi dọn bản trùng)**: Toàn bộ **20 file** trong `Client/sim/tile/` (đã xóa bản trùng `go_tile_fixed_box.gd`), **2 file** trong `Client/view/tile/`, `Client/sim/tile_grid.gd`, `Client/sim/system/map_obj_to_tile_info.gd`, `Client/sim/system/special_tile_attr_list.gd` (tổng **25 file Godot**), cộng **1 class RTTI C++** chưa tách class riêng (`CGOTTile`, `0xE3036C`) → tổng **26 mục**.
- **Tổng `@orig_method` sau sửa**: **110** anchor (`109` có trong `func_index.json`; `1` mảnh tail-split `0x005C0B81` trong `sub_5C0A24` đã ghi chú rõ và có mặt trên Drive `index.txt`).

---

## 1. Tóm tắt kết quả Audit (Đã sửa toàn bộ P1)

| Nhóm đánh giá | Trước sửa | Sau sửa | Ghi chú |
|---|---:|---:|---|
| **VERIFIED** (chuẩn C + asset Drive xác thực) | 13 | **18** | Đã sửa/xác thực xong `CGOTileMoveAbleBox`, `CGOTilePassable`, `ComponentAddOnSpecialTileView`, `CGOTileStaticButton`, `CSpecialTileAttrList`. |
| **BUG** (sai logic / sai anchor / sai casing / trùng class) | 5 | **0** | Đã xóa bản trùng `go_tile_fixed_box.gd` và sửa hết P1 (`go_tile_box_fixed.gd`, `go_tile_move_able_box.gd`, `go_tile_passable.gd`, `component_add_on_special_tile_view.gd`). |
| **PARTIAL** (còn P2 nhỏ / helper chưa hoàn chỉnh) | 5 | **4** | `CGOTileFixedBox` (chỉ còn `set_hidden_item` nhận sẵn `preview_icon_id` & kế thừa synthetic `GOTileBox`), `CGOTileGround` (`is_ice_ground` heuristic / emit dict), `CMap` (`tile_grid.gd` chủ đích giữ `0x10` & `(col, row)`), `GOTileStaticButtonView` (thiếu màu phụ & i18n tooltip). |
| **FABRICATED_SHELL** (stub nội bộ) | 1 | **1** | `TileInfo` (`tile_info.gd`, đã gắn `@status: stub` rõ ràng). |
| **INVENTED_CLASS** (class tiện ích Godot không có RTTI) | 2 | **2** | `GOTileBox`, `GOTileBoxMovable` (đã gỡ `@orig_class` giả và ghi chú rõ là class nội bộ Godot). |
| **MISSING_IN_GODOT** (RTTI metadata C++) | 1 | **1** | `CGOTTile` (`0xE3036C` — `CGameObjectTemplate` + 52-byte `CTileInfo` tại `+56`, biểu diễn bằng `Dictionary` `p_tile_info`). |

---

## 2. Cây kế thừa C++ thực tế (`ca.exe` — chứng minh qua base ctor call & RTTI `strings.txt`)

```text
CGameObject (sub_58D298)
├── CGOTileDecorator (sub_5BEF8F, code_0176.c)          [GỌI THẲNG CGameObject, KHÔNG qua CGOTileFixed]
└── CGOTile (sub_5BEC86, code_0176.c)
    ├── CGOTileGround (sub_5C0095, code_0176.c)         [GỌI THẲNG CGOTile, KHÔNG qua CGOTileFixed]
    │   ├── CGOTileEntrance (sub_5BF068, code_0176.c)
    │   ├── CGOTileGBB (sub_5BF877, code_0176.c)
    │   └── CGOTileLap (sub_5C0424, code_0176.c)
    └── CGOTileFixed (sub_5BEE39, code_0176.c)
        ├── CGOTileFixedBox (sub_5BF25F, code_0176.c)   [RTTI 0xE2FDF0; KHÔNG có CGOTileBox/CGOTileBoxFixed]
        ├── CGOTileMoveAbleBox (sub_5C0798 dtor, code_0176.c) [RTTI 0xE30498; KHÔNG có CGOTileBoxMovable]
        ├── CGOTilePassable (sub_5C12BF, code_0177.c)
        └── CGOTileStatic (sub_5C157A, code_0177.c)
            ├── CGOTileStaticButton (sub_5C189F, code_0177.c)
            ├── CGOTileStaticFishing (sub_4529F2, code_0031.c)
            ├── CGOTileStaticReactive (sub_5C1D0A, code_0177.c)
            └── CGOTileStaticLucci (sub_752606, code_0344.c)

CGameObjectTemplate -> CGOTTile (RTTI 0xE3036C; struct 52-byte CTileInfo tại offset +56)
IEventArgs -> CSpecialTileAttrList (sub_4020A4 ctor, sub_4022BC copy ctor, code_0001.c)
CGameComponent(5) -> CComponentAddOnSpecialTile (sub_485A26, code_0050.c)
CMapAction -> CMapActionTileControl (sub_776DA9, code_0360.c)
TSingleton<CMapObjToTileInfo> -> CMapObjToTileInfo (sub_97829D, code_0572.c)
```

---

## 3. Audit Matrix chi tiết từng Class

### 3.1. Nhóm Core Tile & Ground (`Client/sim/tile/`)

| C++ Class | C++ Parent (Proven) | C Anchor (`@c_ref` / Drive file) | Godot File (`extends`) | Lines / `@orig_method` | Trạng thái | Ghi chú kiểm chứng & thay đổi |
|---|---|---|---|---:|---|---|
| `CGOTile` | `CGameObject` | `sub_5BEC86`, `sub_5BED20`, `sub_5BEDDF` (`code_0176.c`) | `Client/sim/tile/go_tile.gd` (`GameObject`) | 68L / 3 | **VERIFIED** | Anchor tọa độ `40*col, 40*row + 39`, `bind_template`, `_template_tile_type` khớp C. |
| `CGOTileFixed` | `CGOTile` | `sub_5BEE39`, `sub_5BEE9E`, `sub_5BEF0C`, `sub_5BEF4E` (`code_0176.c`) | `Client/sim/tile/go_tile_fixed.gd` (`GOTile`) | 56L / 4 | **VERIFIED** | Counter anim & điều kiện shimmer `(counter % 64) == 7 \|\| 11` khớp `sub_5BEF4E`. |
| `CGOTileDecorator` | `CGameObject` | `sub_5BEF8F`, `sub_72BC53` (`code_0176.c`) | `Client/sim/tile/go_tile_decorator.gd` (`GameObject`) | 47L / 2 | **VERIFIED** | `sub_5BEF8F` gọi thẳng `sub_58D298` (`CGameObject`), khớp `extends GameObject` (registry Drive ghi nhầm `CGOTileFixed`). |
| `CGOTileGround` | `CGOTile` | `sub_5C0095`, `sub_5BFE98`, `sub_5C0138`, `sub_5C01FD`, `sub_5C02AA`, `sub_5BFA0A`, `sub_5BFDF7`, `sub_5BFDFE`, `sub_5BFE05`, `sub_5BFBFE` (`code_0176.c`) | `Client/sim/tile/go_tile_ground.gd` (`GOTile`) | 172L / 10 | **PARTIAL (P2)** | Asset `Item/BondGround`, `BananaGround`, `PushpinGround` và SFX `166`/`167`/`172` khớp C & Drive. Còn P2: `is_ice_ground()` heuristic; overlay phát dict event thay vì spawn object. |
| `CGOTileEntrance` | `CGOTileGround` | `sub_5BF068`, `sub_5BF0C6` (`code_0176.c`) | `Client/sim/tile/go_tile_entrance.gd` (`GOTileGround`) | 31L / 2 | **VERIFIED** | Kế thừa & chuyển state `0 -> 1` khớp `sub_5BF0C6`. |
| `CGOTileGBB` | `CGOTileGround` | `sub_5BF877`, `sub_5BF8E2`, `sub_5BF98B`, `sub_5BFBFE`, `sub_5BFC05` (`code_0176.c`) | `Client/sim/tile/go_tile_gbb.gd` (`GOTileGround`) | 53L / 5 | **VERIFIED** | Đọc `*(int16*)(tpl + 98)` (`extra_s16`), chuyển state khớp `sub_5BF8E2`/`sub_5BF98B`. |
| `CGOTileLap` | `CGOTileGround` | `sub_5C0424`, `sub_5C049F`, `sub_5C04D9`, `sub_5C0525`, `sub_5C056E`, `sub_5C05BF` (`code_0176.c`) | `Client/sim/tile/go_tile_lap.gd` (`GOTileGround`) | 90L / 6 | **VERIFIED** | `lap_mask`, `lap_mode`, state `4`/`9`/`+5`, và `SOUND_SMALL_BIRD = 125` khớp `sub_5C056E`. |

### 3.2. Nhóm Box Tiles (`Client/sim/tile/`)

| C++ Class | C++ Parent (Proven) | C Anchor (`@c_ref` / Drive file) | Godot File (`extends`) | Lines / `@orig_method` | Trạng thái | Ghi chú kiểm chứng & thay đổi |
|---|---|---|---|---:|---|---|
| `CGOTileBox` *(helper Godot)* | *(none)* | *(không có RTTI trong `ca.exe`)* | `Client/sim/tile/go_tile_box.gd` (`GOTileFixed`) | 79L / 1 | **INVENTED_CLASS (P2)** | Đã gỡ `@orig_class` giả và ghi chú rõ là class tiện ích nội bộ Godot; `step_hit_state` trỏ đúng `sub_5BF1B3`. |
| `CGOTileFixedBox` | `CGOTileFixed` | `sub_5BF25F`, `sub_5BF3C0`, `sub_5BF485`, `sub_5BF104`, `sub_5BF16B`, `sub_5BF6F9`, `sub_5BF711`, `sub_5BF5BD`, `sub_5BF314` (`code_0176.c`) | `Client/sim/tile/go_tile_box_fixed.gd` (`GOTileBox`) | 125L / 9 | **PARTIAL (P2)** | **ĐÃ SỬA P1**: đổi `@orig_class` thành `CGOTileFixedBox` (`0xE2FDF0`), bỏ fallback byte `tpl_68` khỏi `destroy_effect`, sửa `get_peek_alpha_norm()` thành `float(8 * mini(step, 16)) / 255.0` khớp `sub_5BF314` (và cập nhật `test_go_tile_box_fixed.gd`). Còn P2: `set_hidden_item()` nhận sẵn `preview_icon_id`. *(Đã xóa bản trùng `go_tile_fixed_box.gd`.)* |
| `CGOTileBoxMovable` *(helper Godot)* | *(none)* | *(không có RTTI trong `ca.exe`)* | `Client/sim/tile/go_tile_box_movable.gd` (`GOTileBox`) | 22L / 0 | **INVENTED_CLASS (P2)** | Đã gỡ `@orig_class` giả và ghi chú rõ là class tiện ích nội bộ Godot. |
| `CGOTileMoveAbleBox` | `CGOTileFixed` | `sub_5C0798`, `sub_5C0894`, `sub_5C0985`, `sub_5C0634`, `sub_5C071D`, `sub_5C0C2E`, `sub_5C06C2`, `sub_5C0CF1`, `sub_5C0D09`, `sub_5C0A24`, `sub_5C0B81` (`code_0176.c`/`code_0177.c`) | `Client/sim/tile/go_tile_move_able_box.gd` (`GOTileBoxMovable`) | 178L / 10 | **VERIFIED** | **ĐÃ SỬA P1**: bỏ fallback byte `tpl_68` khỏi `destroy_effect`; sửa anchor `0x005C07F0` không tồn tại sang `@c_ref` (`dtor 0x005C0798`); ghi rõ `0x005C0B81` là mảnh tail-split trong `sub_5C0A24`. |

### 3.3. Nhóm Passable & Static Tiles (`Client/sim/tile/`)

| C++ Class | C++ Parent (Proven) | C Anchor (`@c_ref` / Drive file) | Godot File (`extends`) | Lines / `@orig_method` | Trạng thái | Ghi chú kiểm chứng & thay đổi |
|---|---|---|---|---:|---|---|
| `CGOTilePassable` | `CGOTileFixed` | `sub_5C12BF`, `sub_5C14A0`, `sub_5C0E98`, `sub_5C0EE2`, `sub_5C1030`, `sub_5C107A`, `sub_5C10E1`, `sub_5C1136`, `sub_5C1175`, `sub_5C1380` (`code_0177.c`) | `Client/sim/tile/go_tile_passable.gd` (`GOTileFixed`) | 316L / 10 | **VERIFIED** | **ĐÃ SỬA P1**: giới hạn từ khóa SFX khớp đúng `sub_5C1175` (`Tent`→`158`; `Herb`/`BasicBlock_pass`/`Plant`/`Z_PassA`/`MonS2_Pass`→`63`); `step_anim` `return 2` ngay khi `keep_hidden` true khớp `sub_5C1380` (đã cập nhật `test_go_tile_passable.gd`); đã xác thực `blast_gate` (`dw6/+24`) nằm ở **4 caller C** (`ca_part1.c:659712,660072,660187,660313`). |
| `CGOTileStatic` | `CGOTileFixed` | `sub_5C157A`, `sub_5C1611`, `sub_5C15DF` (`code_0177.c`) | `Client/sim/tile/go_tile_static.gd` (`GOTileFixed`) | 46L / 3 | **VERIFIED** | Kế thừa, gán `tile_info`, `static_attr_16` (`*(+16)`), reset state `0` khớp C. |
| `CGOTileStaticButton` | `CGOTileStatic` | `sub_5C189F`, `sub_5C168E`, `sub_5C16DC`, `sub_5C1770`, `sub_5C1A6C` (`code_0177.c`) | `Client/sim/tile/go_tile_static_button.gd` (`GOTileStatic`) | 106L / 5 | **VERIFIED** | **ĐÃ SỬA P2**: đưa nhánh gán `action_code` (`208`/`77`) vào trong điều kiện tiền tố `TileSquare/` hoặc `TileLobbySquare/` khớp `sub_5C189F`. |
| `CGOTileStaticFishing` | `CGOTileStatic` | `sub_4529F2` (`code_0031.c`) | `Client/sim/tile/go_tile_static_fishing.gd` (`GOTileStatic`) | 9L / 1 | **VERIFIED** | Subclass mỏng đúng `sub_4529F2`. |
| `CGOTileStaticLucci` | `CGOTileStatic` | `sub_752606`, `sub_7526F2`, `sub_7526AC`, `sub_752743`, `sub_752705`, `sub_752827`, `sub_7528A6` (`code_0344.c`) | `Client/sim/tile/go_tile_static_lucci.gd` (`GOTileStatic`) | 120L / 7 | **VERIFIED** | `LOOT_TABLE_SIZE=100`, packet `144`, SFX `146`, state `1 -> 2 -> 1` khớp C. |
| `CGOTileStaticReactive` | `CGOTileStatic` | `sub_5C1D0A`, `sub_5C1C36`, `sub_5C1C6A`, `sub_5C1DC6` (`code_0177.c`) | `Client/sim/tile/go_tile_static_reactive.gd` (`GOTileStatic`) | 76L / 4 | **VERIFIED** | `MAX_PLAYERS=16`, `200ms + rand()%66`, ngưỡng lân cận `dx<=1 && dy<=1` khớp C. |

### 3.4. Nhóm System, Map, Action, Component & Metadata

| C++ Class | C++ Parent (Proven) | C Anchor (`@c_ref` / Drive file) | Godot File (`extends`) | Lines / `@orig_method` | Trạng thái | Ghi chú kiểm chứng & thay đổi |
|---|---|---|---|---:|---|---|
| `CMap` | *(base)* | `sub_726BA7`, `sub_726BB2`, `sub_726BBD`, `sub_726BFB`, `sub_729890`, `sub_72964B`, `sub_7299A8`, `sub_729701`, `sub_729B30`, `sub_7293B4`, `sub_72C18E`, `sub_5CA167` | `Client/sim/tile_grid.gd` (`RefCounted`) | 595L / 12 | **PARTIAL (P2)** | Đã chú thích rõ quy ước `(col, row)` vs C `(row, col)` và khác biệt có chủ đích ở `move_cell_pins` (`0x0F` vs C `sub_729701` chép cả byte `0x1F`). |
| `CMapObjToTileInfo` | `TSingleton<CMapObjToTileInfo>` | `sub_97829D`, `sub_977D94`, `sub_977FFB`, `sub_97818D`, `sub_977786`, `sub_97798C`, `sub_5CA183` (`code_0571.c`/`code_0572.c`) | `Client/sim/system/map_obj_to_tile_info.gd` (`RefCounted`) | 309L / 6 | **VERIFIED** | Layout 52 byte `CTileInfo` hex (104 ký tự) khớp `fx/TileInfo/TileInfoList/data.xml` trên Drive. |
| `CTileInfo` *(stub Godot)* | *(none)* | *(không có RTTI riêng; nhúng trong `CGOTTile+56`)* | `Client/sim/tile/tile_info.gd` (`RefCounted`) | 19L / 0 | **FABRICATED_SHELL (P2)** | Đã đổi `@status: stub` và chú thích rõ struct 52 byte thật nằm ở `MapObjToTileInfo.decode_tile_info_hex`. |
| `CSpecialTileAttrList` | `IEventArgs` | `sub_4020A4`, `sub_4022BC` (`code_0001.c`) | `Client/sim/system/special_tile_attr_list.gd` (`RefCounted`) | 24L / 1 | **VERIFIED** | **ĐÃ SỬA P2**: sửa chú thích `0x004022BC` từ `~CSpecialTileAttrList` thành copy constructor và ghi rõ kế thừa `IEventArgs`. |
| `CComponentAddOnSpecialTile` | `CGameComponent` (`5`) | `sub_485A26`, `sub_485319`, `sub_48552E`, `sub_485759`, `sub_4858DA` (`code_0050.c`) | `Client/sim/tile/component_add_on_special_tile.gd` (`RefCounted`) | 163L / 5 | **VERIFIED** | `COMPONENT_ID=5`, `MAX_BOMBERS=8`, packet `215`, `TYPE_CAPTURE=1`, `TYPE_TRACK=2`, modes `131`/`134` khớp C. |
| `CMapActionTileControl` | `CMapAction` | `sub_776DA9`, `sub_776F14`, `sub_776E2D`, `sub_776E0B` (`code_0360.c`) | `Client/sim/tile/map_action_tile_control.gd` (`MapAction`) | 81L / 4 | **VERIFIED** | Packet `125`, subcode `36`, XML attrs `tiletype`/`col`/`row`/`state`/`repeat` khớp C. |
| `CGOTTile` | `CGameObjectTemplate` | RTTI `0xE3036C` (`strings.txt`) | *(chưa có class riêng)* | 0L / 0 | **MISSING_IN_GODOT (P2)** | `CGameObjectTemplate` + 52-byte `CTileInfo` tại `+56`; Godot đang biểu diễn bằng `Dictionary` `p_tile_info`. |

### 3.5. Nhóm Tile Views (`Client/view/tile/`)

| View Class | C++ Anchor (`ca.exe`) | Godot File (`extends`) | Lines / `@orig_method` | Trạng thái | Ghi chú kiểm chứng & thay đổi |
|---|---|---|---:|---|---|
| `ComponentAddOnSpecialTileView` | `sub_485319` (`code_0050.c`), `strings.txt` `0xC1BD0C..0xC1BD94` | `Client/view/tile/component_add_on_special_tile_view.gd` (`Node2D`) | 103L / 0 | **VERIFIED** | **ĐÃ SỬA P1**: đổi prefix `"bnbolympic/..."` sang **`"BnbOlympic/..."`** khớp thư mục thật trên Drive `fx/BnbOlympic/` (và cập nhật `test_component_add_on_special_tile.gd`). |
| `GOTileStaticButtonView` | `sub_5C16DC`, `sub_5C1770`, `sub_5C1A6C` (`code_0177.c`) | `Client/view/tile/go_tile_static_button_view.gd` (`Node2D`) | 66L / 0 | **PARTIAL (P2)** | Khớp màu chữ `(0, 55, 119)` và ẩn/hiện tooltip/button; còn thiếu màu phụ `(0, 255, 255)` và dịch chuỗi `LobbyFishing_BoardMsg`. |

---

## 4. Bảng đối chiếu Asset nhánh Tile với Google Drive (`assetsref.txt`)

| Đường dẫn trong Godot / C | File tham chiếu | Kết quả đối chiếu Google Drive (`assetsref.txt`) | Trạng thái |
|---|---|---|---|
| `Item/BondGround`, `Item/BananaGround`, `Item/PushpinGround` | `go_tile_ground.gd` (`sub_5BFE98`) | Xác thực trực tiếp tại `fx/Item/{BondGround,BananaGround,PushpinGround}/` (và `BondGround` trong `fx/ObjectTable`). | **VERIFIED_ON_DRIVE** |
| `LobbySquare/SquareBtFishingBoardBt` | `go_tile_static_button.gd` (`sub_5C1A6C`) | Xác thực trực tiếp tại `fx/LobbySquare/SquareBtFishingBoardBt/`. | **VERIFIED_ON_DRIVE** |
| `Square/SquareStaticBtFriendSearchBt`, `Square/SquareStaticBtGamePlayBt` | `go_tile_static_button.gd` (`sub_5C189F`) | Xác thực trong Drive `fx/ObjectTable` lẫn `fx/Square/SquareStaticBt*Bt/`. | **VERIFIED_ON_DRIVE** |
| `GlobalUI/Glob_ToolTip` | `go_tile_static_button.gd` (`sub_5C1A6C`) | Xác thực trực tiếp tại `fx/GlobalUI/Glob_ToolTip/`. | **VERIFIED_ON_DRIVE** |
| `TileInfo/TileInfoList/data.xml` | `map_obj_to_tile_info.gd` (`sub_97818D`) | Xác thực trực tiếp tại `fx/TileInfo/TileInfoList/data.xml`. | **VERIFIED_ON_DRIVE** |
| `BnbOlympic/Olympic_Count_{Blue,Green,Yellow}` | `component_add_on_special_tile_view.gd` (`sub_485319`) | **ĐÃ SỬA CASING** khớp `fx/BnbOlympic/Olympic_Count_{Blue,Green,Yellow}/`. | **VERIFIED_ON_DRIVE (FIXED)** |
| `BnbOlympic/olympic_Count_{Left,Right}_Back` | `component_add_on_special_tile_view.gd` (`sub_485319`) | **ĐÃ SỬA CASING** khớp `fx/BnbOlympic/olympic_Count_{Left,Right}_Back/`; đã cập nhật `assets_compact.txt` từ `[MS]` -> `[IMS]` khớp đủ `images/, meta.json, sprite.json` trên Drive. | **VERIFIED_ON_DRIVE (FIXED)** |

---

## 5. Trạng thái xử lý lỗi (Actionable Findings)

1. ~~**[P1] `Client/sim/tile/go_tile_fixed_box.gd` (bản trùng)**~~: **ĐÃ XÓA**.
2. ~~**[P1] `Client/sim/tile/go_tile_box_fixed.gd`**~~: **ĐÃ SỬA** (`@orig_class: CGOTileFixedBox`, bỏ `tpl_68` khỏi `destroy_effect`, `get_peek_alpha_norm()` = `8 * min(step, 16) / 255.0` khớp `sub_5BF314`).
3. ~~**[P1] `Client/sim/tile/go_tile_move_able_box.gd`**~~: **ĐÃ SỬA** (bỏ `tpl_68` khỏi `destroy_effect`, sửa anchor `0x005C07F0`, chú thích tail-split `0x005C0B81`).
4. ~~**[P1] `Client/sim/tile/go_tile_passable.gd`**~~: **ĐÃ SỬA** (SFX khớp đúng `sub_5C1175`, `step_anim` `return 2` sớm khi `keep_hidden` khớp `sub_5C1380`; đã xác thực `blast_gate`/`dw6` từ 4 caller C).
5. ~~**[P1] `Client/view/tile/component_add_on_special_tile_view.gd`**~~: **ĐÃ SỬA** (`BnbOlympic/...` khớp Drive `fx/BnbOlympic/`).
6. ~~**[P2] `go_tile_static_button.gd` & `special_tile_attr_list.gd`**~~: **ĐÃ SỬA** (`action_code` nằm trong nhánh prefix; `0x004022BC` sửa ghi chú copy ctor).
7. **[P2] Ghi nhận còn lại**: ~~cập nhật lại `assets_compact.txt` cho `olympic_Count_{Left,Right}_Back` (`[IMS]`)~~ **ĐÃ CẬP NHẬT**; khi có môi trường Godot headless thì chạy lại 3 file test đã sửa (`test_go_tile_box_fixed.gd`, `test_go_tile_passable.gd`, `test_component_add_on_special_tile.gd`).
