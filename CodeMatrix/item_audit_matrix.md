# Item Branch Audit Matrix (`ca.exe` IDA Export + Google Drive Assets vs Godot `Client/`)

- **Nguồn C Pseudocode (Drive `pseudocode.txt`)**: `1bsSCrYaMaXddenFEDL5te-lGH8etnHpu` (`index.txt`, `strings.txt`, `code_0008.c`, `code_0030.c`, `code_0077.c`, `code_0092.c`, `code_0143.c`, `code_0150.c`, `code_0153.c`, `code_0154.c`, `code_0172.c`, `code_0186.c`, `code_0192.c`, `code_0222.c`, `code_0238.c`, `code_0267.c`, `code_0345.c`, `code_0357.c`, `code_0368.c`, `code_0369.c`, `code_0402.c`, `code_0410.c`, `code_0425.c`, `code_0475.c`, `code_0479.c`, `code_0480.c`, `code_0481.c`, `code_0482.c`, `code_0483.c`, `code_0484.c`, `code_0492.c`, `code_0493.c`, `code_0499.c`, `code_0501.c`, `code_0502.c`, `code_0507.c`, `code_0521.c`, `code_0567.c`, `code_0577.c`, `code_0597.c`, `code_0716.c`, `code_0723.c`, `code_0736.c`, `code_0745.c`) đối chiếu cùng `ca_part1.c` / `ca_part2.c`.
- **Nguồn Assets & Registry (Drive `assetsref.txt`)**: `1c5JaZBb3dtOpDeSaGTJNq4Do98GTtX6o` (`fx/ObjectTable/ObjectTable/objecttable.json`, `fx/Attr/ItemAttr/item_attr.json`, `fx/Item/` [556 thư mục], `ca_class_registry_traced.json`) đối chiếu cùng `assets_compact.txt` và `Client/data/item_master_table.json`.
- **Phạm vi Audit**: Toàn bộ **48 file GDScript** thuộc nhánh Item (7 entity/FX lõi, 8 field-item/runtime/AI/shop-action, 13 system/table/map-action/manager, 20 inventory/shop/UI), cộng **5 class RTTI lõi** chưa port (`MISSING_IN_GODOT`) → tổng **53 mục** (ghi chú thêm 8 dialog UI RTTI phụ ở mục 3.5).
- **Trạng thái sửa code**: **Đã sửa toàn bộ P0 (1), P1 (18), P2 `CGOItem` / `go_effect.gd`, và đối chiếu IDA trực tiếp hoàn tất 6 anchor `TODO_VERIFY` (`CAIGoalGetItem`, `CItemEvent`, `CBuyItemListDlg`, `CItemSearchDlg`, `CItemSelectDlg`, `CSearchByItemSN`); bỏ qua `CGOUseGachaponItemEffect` (quay thưởng).**

---

## 1. Tóm tắt kết quả Audit (sau khi sửa)

| Nhóm đánh giá | Số lượng | Mức độ | Ghi chú |
|---|---:|---|---|
| **VERIFIED** (chuẩn C + asset Drive xác thực) | **9** | OK | `CGOItemEffect`, `CGOEffectEatItem`, `CGOItemBird`, `GOAirplaneUnknownC3601C`, `CPresentBombBox`, `CItemAttr`, `CItemAttrTableBase`, `CItemResourceMan`, `CRPGFieldItem`. |
| **INVENTED_CLASS** (alias/wrapper đã ghi nhận) | **1** | OK | `CGOFieldItem` (slot nhúng tại `CGOBomber+9896`, đối chiếu `bomber_audit_matrix.md`). |
| **PARTIAL** (đã sửa P1/anchor/hook; còn stub phụ, legacy compat hoặc `TODO_VERIFY`) | **27** | P2 | `CGOItem`, `CGODisplayItem`, `CGOSetItemEffect`, `ActiveItemMan`, `CAIGoalGetItem`, `CAIGoalGetItemEvaluator`, `CShopActionBomberUseNormalItem`, `CShopActionBomberUseSpecialItem`, `CRPGBombDecoItem`, `CMapActionItem`, `CMapActionDropItem`, `CRPGUpgradeItemMan`, `CItemInfo`, `UserItem`, `ShopItem`, `CRPGItem`, `CRPGDecoItem`, `CItemEvent`, `CItemBagMapper`, `CItemInventoryNew`, `CInvenItemView`, `CItemBuyDlg`, `CBuyItemListDlg`, `CItemSearchDlg`, `CItemSelectDlg`, `CSearchByItemSN`, `CShopItemPurchase`. |
| **BUG** (sai logic / đảo ctor–dtor / anchor giả `0x014XXXXX`) | **0** | OK | Toàn bộ 1 P0 và 15 P1 BUG đã được khắc phục. |
| **FABRICATED_SHELL** (vỏ stub Dictionary P2 chưa cần động) | **12** | P2 | 12 manager/UI stub (`CItemMan`, `CGameItemMan`, `CUserItemMan`, `CItemBoxOwner`, `CItemEquipHelpMan`, `CItemLockQuestionMan`, `CSearchByItemAttr`, `CItemWnd`, `CShopItemMan`, `CShopPlayItemMan`, `CUIItemSlot`, `CFindItemPasswordDlg`). |
| **MISSING_IN_GODOT** (RTTI lõi trong `ca.exe`, chưa port) | **4** | P2 | `CGOItemBox`, `CGOUseGachaponItemEffect` *(bỏ qua quay thưởng)*, `CGoLobbySquearFishingCatchItemEffect`, `IUseAbleSpecialItem` (+ 8 dialog UI phụ). |

**Tổng mức độ nghiêm trọng**: `P0 = 0` · `P1 = 0` · `P2 = 43` · `OK = 10` (**53 mục**).

---

## 2. Cây kế thừa C++ thực tế (`ca.exe` — chứng minh qua base ctor call & `strings.txt`)

```text
CGameObject (sub_58D298)
├── CGOItem (sub_5B6003, code_0172.c)
├── CGOItemBird (sub_5B6C51, vftable off_C3601C, code_0172.c) [380 B; KHÔNG phải left->right đơn giản]
├── CGOItemEffect (sub_58BA7C, code_0154.c)
├── CGODisplayItem (sub_44EF44, code_0030.c)                [dtor: sub_44EF84; init: sub_44F044]
├── CGOSetItemEffect (sub_96C59D, code_0567.c)              [this+144 = owner*, this+148 = bool]
└── CGOBomberEffect (sub_576189, code_0146.c)
    └── CGOEffectEatItem (sub_7DCE34, code_0402.c)          [go_effect.gd ghi nhầm @orig_class: CGOEffect]

CGameStage (sub_6E1585)
└── CItemMan (sub_89DB3A, code_0483.c)
    ├── CGameItemMan (sub_889DA8, code_0475.c)
    └── CShopPlayItemMan (sub_8B2C45, code_0493.c)

CItemAttrTableBase (sub_89EB8E, code_0483.c) + TSingleton
└── CItemResourceMan (sub_89F2D0, code_0483.c)

CMapAction (sub_7DF4EE)
├── CMapActionItem (sub_752D9D, code_0345.c)                [dtor: sub_752D46]
└── CMapActionDropItem (sub_770EBA, code_0357.c)            [dtor: sub_770E63]

CShopAction (sub_7EEEE6)
├── CShopActionBomberUseNormalItem (sub_7EF31C, code_0410.c)[Execute -> sub_89CAC8]
└── CShopActionBomberUseSpecialItem (sub_7EF3CB, code_0410.c)[Execute -> sub_89BDEA]

CObject (sub_A67870) + CShopItemPurchase (sub_7EFDAA, +8)
└── CItemBuyDlg (sub_5E5CB0, code_0192.c)                   [đa kế thừa: CObject + CShopItemPurchase; Godot extends UIDialog]

CShopSearchInfo -> CSearchByItemAttr (sub_8FA6E0, code_0521.c) / CSearchByItemSN (sub_8FA3A7, code_0521.c)
CObject -> UserItem (copy ctor sub_69B94C) / ShopItem (copy ctor sub_415081)
CRPGItem -> CRPGDecoItem -> CRPGBombDecoItem (sub_8C8A78, code_0502.c)
CAIGoalComposite -> CAIGoalGetItem (ctor sub_78DE14, dtor sub_78DD12, code_0369.c)
CAIGoalEvaluator -> CAIGoalGetItemEvaluator (sub_78D45B, code_0369.c)
TSingleton -> CUserItemMan (sub_8C07AC) / CItemEquipHelpMan (sub_893F0D) / CItemLockQuestionMan (sub_986C73) / CShopItemMan (sub_8B1D42) / CFindItemPasswordDlg (sub_5D96DC)
```

---

## 3. Audit Matrix chi tiết từng Class

### 3.1. Nhóm Core Gameplay Item Entities & FX (`Client/sim/entity/`, `hud/`, `meta/avatar/`)

| C++ Class | C++ Parent (Proven) | C Anchor (`@c_ref` / Drive file) | Godot File (`extends`) | Lines / `@orig_method` | Trạng thái | Ghi chú kiểm chứng & sai lệch |
|---|---|---|---|---:|---|---|
| `CGOItem` | `CGameObject` | `sub_5B6003`, `sub_5B617B`, `sub_5B5C2A`, `sub_5B63DE`, `sub_5B6436`, `sub_5B6578`, `sub_5B61D3`, `sub_5B61F3`, `sub_5B5D09`, `sub_5B6282`, `sub_5B5940` (`code_0172.c`), `sub_89F9E0` (`code_0484.c`) | `Client/sim/entity/go_item.gd` (`GameObject`) | 393L / 13 | **PARTIAL (P2)** | Đã sửa `sub_5B6282` (`anim_index == arc_duration`, `rand % (10 * sprite_anim_count)`, gọi `sub_58D4DA`), làm rõ `sub_5B617B` kiểm `sub_414543(this+28) == 1` thì trả `sub_414543(this+164) != 209` (ngược lại trả `1`; không gọi `sub_58D4DA`), và bổ sung ẩn theo `spawn_delay_ticks > 0` + arc scale (`anim_index / arc_duration`) trong `Client/view/game_object_view.gd` (file này đã nối sẵn `get_arc_draw_pos`/`get_bob_y_offset`/`get_outline_frame_index`). Giữ guard Godot `template_name != "Item/Lucci"` để đồng xu Bronze không nhảy sang Silver state 1. |
| `CGOItemEffect` | `CGameObject` | `sub_58BA7C` (`code_0154.c`), `sub_5898BB` (`code_0153.c`), `sub_580EA3` (`code_0150.c`), `sub_587F87` (`code_0153.c`) | `Client/sim/entity/go_item_effect.gd` (`GameObject`) | 125L / 4 | **VERIFIED** | Khớp cả 4 hàm C (thang rise, alpha blink `10*rise_step <= 0xFF`, scale `2/3` case 6). Đủ 6 template đã xác thực trên Drive `fx/ObjectTable/ObjectTable/objecttable.json` (`id: 511, 512, 516, 521, 530, 533`). |
| `CGOEffectEatItem` | `CGOBomberEffect` | `sub_7DCE34` (`code_0402.c`), `0xC330D4` | `Client/sim/entity/go_effect_eat_item.gd` (`GOEffect`) | 14L / 1 | **VERIFIED** | `sub_7DCE34` gọi `sub_576189` (`CGOBomberEffect`) với `Item/DarkHeroRewardEffect` → Drive `ObjectTable id:521` sprite `Item/DarkEventRewardEffect`. Đã sửa `@orig_class` của file cha `go_effect.gd` thành `CGOBomberEffect` (`0x00576189`). |
| `CGOItemBird` | `CGameObject` | `sub_5B6C51`, `sub_5B6D27`, `sub_5B6DD9`, `sub_5B69AA`, `sub_5B6714`, `sub_5B6683`, `sub_5B66BE` (`code_0172.c`), `off_C3601C` | `Client/sim/entity/go_item_bird.gd` (`GameObject`) | 245L / 7 | **VERIFIED** | Đã viết lại khớp `code_0172.c`: bay **phải→trái** (`pos_x - 8`), delay `30*stage_tick >= start_delay_ticks`, hàng đợi multi-drop, check `pos_x + speed + 2 < 40*col && active_flag == 1`, spawn `(40*col+20, 40*row-119)` expire `100000`, SFX `70` loop / `71` drop, template `"Game/AirPlane1"` & `"Game/AirplaneSanta"`, shadow `pos_y+80`. Đã sửa compat `step_flight()` phát SFX `70` khi bắt đầu bay (khớp `sub_5B69AA` / `B016.bird_init_sfx_70`). |
| `GOAirplaneUnknownC3601C` | *(alias vftable `off_C3601C` của `CGOItemBird`)* | `off_C3601C` (`sub_5B6C51`, `code_0172.c`) | `Client/sim/entity/go_airplane_unknown_c3601c.gd` (`GOItemBird`) | 11L / 0 | **VERIFIED** | `off_C3601C` chính là vftable của `CGOItemBird` (`sub_5B6C51`), không phải class con riêng; file Godot chỉ là alias/compatibility subclass với default `p_dir_x = -1`. |
| `CGODisplayItem` | `CGameObject` | `sub_44EF44`, `sub_44EF84`, `sub_44F044`, `sub_44F0B0`, `sub_44EFED` (`code_0030.c`) | `Client/sim/hud/go_display_item.gd` (`GameObject`) | 78L / 5 | **PARTIAL (P2)** | Đã sửa đủ 5 anchor (`0x0044EF44` ctor, `0x0044EF84` dtor `dispose()`, `0x0044F044` `init_display_item()`, `0x0044F0B0` `set_sort_order()`, `0x0044EFED` `get_draw_pos_with_bias()`). Giữ compat fields/helpers (`item_code`, `quantity`, `cooldown_ticks`, `set_slot_item()`, `trigger_cooldown()`, `step_cooldown()`) cho `game_wnd.gd` & test. |
| `CGOSetItemEffect` | `CGameObject` | `sub_96C59D`, `sub_96C5E4`, `sub_96C5DD`, `sub_96C643`, `sub_96C6E5`, `sub_96C76E` (`code_0567.c`) | `Client/sim/meta/avatar/go_set_item_effect.gd` (`GameObject`) | 79L / 6 | **PARTIAL (P2)** | Đã bám sát `code_0567.c`; thêm 2 template Drive ObjectTable `"Game/SetItemEffect"` (`id:444`) & `"Game/SetItemEffect_GoldenGirl"` (`id:445`), `owner`, `is_golden_girl`. Giữ compat helpers (`set_id`, `aura_tick`, `active`, `activate_set()`, `step_aura()`) cho test. |

### 3.2. Nhóm Absorbed Field Slot, Runtime Manager, AI & Shop-Action

| C++ Class | C++ Parent (Proven) | C Anchor (`@c_ref` / Drive file) | Godot File (`extends`) | Lines / `@orig_method` | Trạng thái | Ghi chú kiểm chứng & sai lệch |
|---|---|---|---|---:|---|---|
| `CGOFieldItem` | *(embedded slot)* | `sub_595F46`, `sub_5B5828`, `sub_5A700B`, `sub_599099` (`code_0165.c`) | `Client/sim/bomber/go_field_item.gd` (`GameObject`) | 124L / 4 | **INVENTED_CLASS** | Đối chiếu `bomber_audit_matrix.md`: không có RTTI `.?AVCGOFieldItem@@` độc lập; đây là slot nhúng trong `CGOBomber+9896` với bảng `.rdata` đã giải chiếu (`E2E8E8/E2E8C4/E2E810/E2E910`). |
| `ActiveItemMan` | *(Godot runtime)* | `sub_89CAC8`, `sub_89BDEA`, `sub_89EE86`, `sub_89F3DE`, `sub_8C20A1` | `Client/sim/runtime/active_item_man.gd` (`RefCounted`) | 1007L / 0 | **PARTIAL (P2)** | Lớp điều phối phía Godot (không có class tương đương trong C). Đã bổ sung header `@c_ref`; `DEFAULT_ITEM_ATTR_BASE_WEIGHTS` **khớp 100%** Drive `fx/Attr/ItemAttr/item_attr.json` (21 trọng số khác 0, tổng `12925 / 32768`). |
| `CAIGoalGetItem` | `CAIGoalComposite` | `sub_78DE14` (ctor), `sub_78DD12` (dtor), `sub_78DD65` (`Activate`), `sub_78DCC5` (`Process`) (`code_0369.c`) | `Client/sim/ai/ai_goal_get_item.gd` (`AIGoalComposite`) | 69L / 4 | **PARTIAL (P2)** | Đã xác nhận qua IDA: ctor `0x0078DE14`, dtor `0x0078DD12`, `Activate` `0x0078DD65` (vftable[1]), `Process` `0x0078DCC5` (vftable[3]). |
| `CAIGoalGetItemEvaluator` | `CAIGoalEvaluator` | `sub_78D45B`, `sub_78D1D8`, `sub_78BBB2` (`code_0368.c`), `sub_78D51A`, `sub_78D754` (`code_0369.c`) | `Client/sim/ai/ai_goal_get_item_evaluator.gd` (`AIGoalEvaluator`) | 124L / 5 | **PARTIAL (P2)** | Đã kiểm chứng blacklist `[7, 8, 11]`, comparator `sub_78BBB2`, bảng ưu tiên `sub_78D51A`, và hàm desirability `sub_78D754`. Còn 2 hàm shim cũ `# shortcut: legacy shim, remove after task 024`. |
| `CShopActionBomberUseNormalItem` | `CShopAction` | `sub_7EF31C`, `sub_7EF378` (`code_0410.c`) | `Client/sim/bomb/shop_action_bomber_use_normal_item.gd` (`ShopAction`) | 31L / 2 | **PARTIAL (P2)** | Đã thêm hook `dispatch_normal_item_cb` trong `execute()` khớp `sub_7EF378 -> sub_89CAC8` (caller nối callback). |
| `CShopActionBomberUseSpecialItem` | `CShopAction` | `sub_7EF3CB`, `sub_7EF427` (`code_0410.c`) | `Client/sim/bomb/shop_action_bomber_use_special_item.gd` (`ShopAction`) | 29L / 2 | **PARTIAL (P2)** | Đã thêm hook `dispatch_special_item_cb` trong `execute()` khớp `sub_7EF427 -> sub_89BDEA` (caller nối callback). |
| `CRPGBombDecoItem` | `CRPGDecoItem` | `sub_8C8A78`, `sub_8CBEB1`, `sub_8C8F2B`, `sub_8C8F5D` (`code_0502.c`) | `Client/sim/bomb/rpg_bomb_deco_item.gd` (`RefCounted`) | 51L / 4 | **PARTIAL (P2)** | Đối chiếu `bomb_audit_matrix.md`: làm phẳng cây kế thừa `CRPGItem -> CRPGDecoItem` thành `RefCounted`. |
| `CPresentBombBox` | *(none)* | `sub_658BF2`, `sub_658E3B` (`code_0238.c`) | `Client/sim/bomb/present_bomb_box.gd` (`RefCounted`) | 133L / 6 | **VERIFIED** | Đối chiếu `bomb_audit_matrix.md`: khớp bảng `match` 72 dòng của `sub_658E3B`. |

### 3.3. Nhóm System Item Tables, Map Actions & Managers (`Client/sim/system/`)

| C++ Class | C++ Parent (Proven) | C Anchor (`@c_ref` / Drive file) | Godot File (`extends`) | Lines / `@orig_method` | Trạng thái | Ghi chú kiểm chứng & sai lệch |
|---|---|---|---|---:|---|---|
| `CItemAttr` | *(none)* | `sub_89ED14`, `sub_89EBDE` (`code_0483.c`), `sub_89F3DE` | `Client/sim/system/item_attr.gd` (`RefCounted`) | 100L / 2 | **VERIFIED** | Khớp ctor/dtor và layout 8 giá trị / 5 param. |
| `CItemAttrTableBase` | *(none)* | `sub_89EB8E`, `sub_89EFF8`, `sub_89F000`, `sub_89F057` (`code_0483.c`) | `Client/sim/system/item_attr_table_base.gd` (`RefCounted`) | 53L / 4 | **VERIFIED** | Đủ 4 anchor khớp chính xác C. |
| `CItemResourceMan` | `CItemAttrTableBase` + `TSingleton` | `sub_89F2D0`, `sub_89F0E0`, `sub_89EE86`, `sub_89EF9B`, `sub_89F7AB`, `sub_89F755`, `sub_89F3DE` (`code_0483.c`/`code_0484.c`) | `Client/sim/system/item_resource_man.gd` (`ItemAttrTableBase`) | 407L / 6 | **VERIFIED** | Parser binary/JSON & 32768-slot drop LUT khớp C và Drive `fx/Attr/ItemAttr/item_attr.json` (269 items, 16 ships). |
| `CMapActionItem` | `CMapAction` | `sub_752D9D` (ctor), `sub_752D46` (dtor), `sub_752D09` (`code_0345.c`) | `Client/sim/system/map_action_item.gd` (`MapAction`) | 63L / 3 | **PARTIAL (P2)** | Đã đảo lại ctor `0x00752D9D` (9-param) / dtor `0x00752D46`, thêm field thật (`target_key`, `param_14..param_20`) và hook `dispatch_item_action_cb` (`sub_752D09 -> sub_70EBE4`). |
| `CMapActionDropItem` | `CMapAction` | `sub_770EBA` (ctor), `sub_770E63` (dtor), `sub_770F25` (`code_0357.c`) | `Client/sim/system/map_action_drop_item.gd` (`MapAction`) | 52L / 3 | **PARTIAL (P2)** | Đã đảo lại ctor `0x00770EBA` / dtor `0x00770E63`, thêm field thật (`drop_table_key`, `drop_radius`, `drop_chance_pct`, `drop_mode`, `drop_param`) và hook `dispatch_drop_cb` (`sub_770F25`). |
| `CItemMan` | `CGameStage` | `sub_89DB3A`, `sub_89D95B` (`code_0483.c`) | `Client/sim/system/item_man.gd` (`RefCounted`) | 44L / 2 | **FABRICATED_SHELL (P2)** | Ctor/dtor đúng; đã gắn `@c_ref` ghi rõ base `CGameStage` (`sub_6E1585`) & mảng 1000 slot stride 5 (`this+14`), thân vẫn là stub Dictionary (`TODO_VERIFY`). |
| `CGameItemMan` | `CItemMan` | `sub_889DA8`, `sub_889DE0` (`code_0475.c`) | `Client/sim/system/game_item_man.gd` (`ItemMan`) | 26L / 2 | **FABRICATED_SHELL (P2)** | Ctor/dtor đúng; helper `drop_weights` là stub. |
| `CUserItemMan` | `TSingleton` | `sub_8C07AC`, `sub_8C0623` (`code_0499.c`) | `Client/sim/system/user_item_man.gd` (`RefCounted`) | 29L / 2 | **FABRICATED_SHELL (P2)** | Ctor/dtor đúng; đã thêm hằng `INI_STOVI="fxstovi.ini"` (`0xC78B18`) & `INI_STOVS="fxstovs.ini"` (`0xC78B0C`) — cả hai là `MISSING_ASSET` trong `assets_compact.txt`. |
| `CItemBoxOwner` | *(none)* | RTTI `0xE25028` (`strings.txt`) | `Client/sim/system/item_box_owner.gd` (`RefCounted`) | 18L / 0 | **FABRICATED_SHELL (P2)** | Không có `@orig_method` hex; stub hàng đợi đơn giản. |
| `CItemEquipHelpMan` | `TSingleton` | `sub_893F0D` (`code_0479.c`) | `Client/sim/system/item_equip_help_man.gd` (`RefCounted`) | 21L / 1 | **FABRICATED_SHELL (P2)** | Ctor đúng; đã gắn `@c_ref` `TSingleton` `dword_E61020` & 3 mảng size 2 (`this+2/10/18`); thân là stub Dictionary. |
| `CItemLockQuestionMan` | `TSingleton` | `sub_986C73`, `sub_986D11` (`code_0577.c`) | `Client/sim/system/item_lock_question_man.gd` (`RefCounted`) | 28L / 2 | **FABRICATED_SHELL (P2)** | Ctor/dtor đúng; đã thêm hằng `SSD_QUESTION_STR="questionstr.ssd"` (`0xC85060`) — `MISSING_ASSET` trong `assets_compact.txt`. |
| `CRPGUpgradeItemMan` | *(none)* | `sub_570064` (ctor), `sub_56FFF5` (dtor) (`code_0143.c`) | `Client/sim/system/rpg_upgrade_item_man.gd` (`RefCounted`) | 29L / 2 | **PARTIAL (P2)** | Đã đảo lại ctor `0x00570064` / dtor `0x0056FFF5`; helper recipe vẫn là stub. |
| `CSearchByItemAttr` | `CShopSearchInfo` | `sub_8FA6E0` (`code_0521.c`) | `Client/sim/system/search_by_item_attr.gd` (`ShopSearchInfo`) | 22L / 1 | **FABRICATED_SHELL (P2)** | Ctor đúng (local class trong `CShopSearchSelect::GetAsItemAttr`); `matches()` là stub. |

### 3.4. Nhóm Inventory, Shop & UI Item (`Client/sim/meta/inventory/`, `Client/sim/ui/`)

| C++ Class | C++ Parent (Proven) | C Anchor (`@c_ref` / Drive file) | Godot File (`extends`) | Lines / `@orig_method` | Trạng thái | Ghi chú kiểm chứng & sai lệch |
|---|---|---|---|---:|---|---|
| `CItemInfo` | *(none)* | `sub_896BF7`, `sub_896C46`, `sub_897B3D`, `sub_898D9B`, `sub_8B2FA4`, `sub_8B3070` (`code_0480.c`/`code_0493.c`) | `Client/sim/meta/inventory/item_info.gd` (`RefCounted`) | 68L / 0 | **PARTIAL (P2)** | Mô hình dữ liệu bám sát hằng số C, chưa có `@orig_method` ctor. |
| `UserItem` | `CObject` | `sub_69B94C` (`code_0267.c`) | `Client/sim/meta/inventory/user_item.gd` (`RefCounted`) | 106L / 1 | **PARTIAL (P2)** | `0x0069B94C` là copy ctor `(this, const&)` kế thừa `CObject`; Godot mở rộng thêm trường helper. |
| `ShopItem` | `CObject` | `sub_415081` (`code_0008.c`) | `Client/sim/meta/inventory/shop_item.gd` (`RefCounted`) | 121L / 1 | **PARTIAL (P2)** | `0x00415081` là copy ctor `(this, const&)` kế thừa `CObject`; Godot thêm trường catalog JSON. |
| `CRPGItem` | *(none)* | `ca_part1.c:538613` | `Client/sim/meta/inventory/rpg_item.gd` (`RefCounted`) | 27L / 0 | **PARTIAL (P2)** | Stub struct tối giản theo `account_schema.json`, thiếu `@orig_method`. |
| `CRPGDecoItem` | `CRPGItem` | `sub_8C5BD2` (`code_0501.c`) | `Client/sim/meta/inventory/rpg_deco_item.gd` (`RPGItem`) | 20L / 0 | **PARTIAL (P2)** | Stub tối giản gắn `@c_ref: sub_8C5BD2`. |
| `CItemEvent` | *(none)* | `sub_9BA8AE` (ctor), `sub_9BA80C` (dtor) (`code_0597.c`) | `Client/sim/meta/inventory/item_event.gd` (`RefCounted`) | 23L / 1 | **PARTIAL (P2)** | Đã xác nhận qua IDA: ctor thật `0x009BA8AE` (`sub_9BA8AE`), dtor `0x009BA80C` (`sub_9BA80C`). |
| `CItemBagMapper` | *(none)* | `sub_6315CE` (`code_0222.c`) | `Client/sim/meta/inventory/item_bag_mapper.gd` (`RefCounted`) | 42L / 1 | **PARTIAL (P2)** | Đã gỡ anchor giả `0x0147E2D6` (`code_0716.c` rebased ctor, `TODO_VERIFY`); giữ ctor đúng `0x006315CE`. |
| `CItemInventoryNew` | *(none)* | `sub_898ACD` (`code_0481.c`) | `Client/sim/meta/inventory/item_inventory_new.gd` (`RefCounted`) | 288L / 1 | **PARTIAL (P2)** | Đã gỡ anchor giả `0x01492F87` (`code_0723.c` `~CItemInventoryNew` dtor, `TODO_VERIFY`); giữ ctor đúng `0x00898ACD`. |
| `CInvenItemView` | *(none)* | `sub_8D3DAC` (`code_0507.c`) | `Client/sim/meta/inventory/inven_item_view.gd` (`UIDialog`) | 27L / 1 | **PARTIAL (P2)** | Đã gỡ anchor giả `0x014CE1AC` (`code_0736.c` rebased ctor, `TODO_VERIFY`); giữ ctor đúng `0x008D3DAC`. |
| `CItemWnd` | *(none)* | `sub_8113D6` (`code_0425.c`) | `Client/sim/meta/inventory/item_wnd.gd` (`UIDialog`) | 47L / 1 | **FABRICATED_SHELL (P2)** | Ctor đúng nhưng C nhúng `CGOAvatar` (`sub_58EC45`); Godot chỉ là stub sync UI. |
| `CItemBuyDlg` | `CObject` (`+0`) + `CShopItemPurchase` (`+8`) | `sub_5E5CB0` (`code_0192.c`) | `Client/sim/meta/inventory/item_buy_dlg.gd` (`UIDialog`) | 42L / 1 | **PARTIAL (P2)** | Ctor đúng (`sub_5E5CB0`); C++ đa kế thừa `CObject` (`sub_A67870` tại `this+0`) và `CShopItemPurchase` (`sub_7EFDAA` tại `this+8`), không phải `UIDialog`. |
| `CBuyItemListDlg` | *(none)* | `sub_4173F0` (ctor), `sub_415DD4` (dtor) (`code_0008.c`) | `Client/sim/meta/inventory/buy_item_list_dlg.gd` (`UIDialog`) | 48L / 1 | **PARTIAL (P2)** | Đã xác nhận qua IDA: ctor thật `0x004173F0` (`sub_4173F0`), dtor `0x00415DD4` (`sub_415DD4`). |
| `CItemSearchDlg` | *(none)* | `sub_4ECB3F` (ctor), `sub_4EC95E` (dtor) (`code_0092.c`) | `Client/sim/meta/inventory/item_search_dlg.gd` (`UIDialog`) | 31L / 1 | **PARTIAL (P2)** | Đã xác nhận qua IDA: ctor thật `0x004ECB3F` (dialog `"Shop/S_DlgSearch"`, `"Shop Present Dialog"`), dtor `0x004EC95E`. |
| `CItemSelectDlg` | *(none)* | `sub_4C7EE3` (ctor), `sub_4C7DF3` (dtor) (`code_0077.c`) | `Client/sim/meta/inventory/item_select_dlg.gd` (`UIDialog`) | 29L / 1 | **PARTIAL (P2)** | Đã xác nhận qua IDA: ctor thật `0x004C7EE3` (dialog `"Quest/Dlg_ItemSelect"`, `"Quest Dialog"`), dtor `0x004C7DF3`. |
| `CSearchByItemSN` | `CShopSearchInfo` | `sub_8FA3A7` (ctor), `sub_8F9F76` (`Matches`) (`code_0521.c`) | `Client/sim/meta/inventory/search_by_item_sn.gd` (`RefCounted`) | 25L / 2 | **PARTIAL (P2)** | Đã xác nhận qua IDA vftable `0x00C7BF7C`: ctor `0x008FA3A7`, `Matches` `0x008F9F76`, `ToStrings` `0x008FA979` (`"SN%d"`), `GetPriority` `0x008F9A68`. |
| `CShopItemMan` | `TSingleton` | `sub_8B1D42` (`code_0492.c`), `sub_8B2AD6` (`code_0493.c`) | `Client/sim/ui/shop_item_man.gd` (`RefCounted`) | 36L / 2 | **FABRICATED_SHELL (P2)** | Ctor/dtor đúng; thiếu `TSingleton` và logic bảng thật. |
| `CShopItemPurchase` | *(none)* | `sub_7EFDAA` (ctor), `sub_7EFD3E` (dtor) (`code_0410.c`) | `Client/sim/ui/shop_item_purchase.gd` (`RefCounted`) | 28L / 2 | **PARTIAL (P2)** | Đã đảo lại ctor `0x007EFDAA` / dtor `0x007EFD3E` (`code_0410.c`). |
| `CShopPlayItemMan` | `CItemMan` | `sub_8B2C45`, `sub_8B2C7D` (`code_0493.c`) | `Client/sim/ui/shop_play_item_man.gd` (`ItemMan`) | 24L / 2 | **FABRICATED_SHELL (P2)** | Ctor/dtor đúng; stub tối giản. |
| `CUIItemSlot` | *(none)* | *(không có trong `strings.txt` `.?AV`)* | `Client/sim/ui/ui_item_slot.gd` (`UIDialog`) | 32L / 0 | **FABRICATED_SHELL (P2)** | Chỉ xuất hiện ở `ca_class_registry_traced.json`, không có `@orig_method`. |
| `CFindItemPasswordDlg` | `TSingleton` | `sub_5D96DC`, `sub_5D98D9` (`code_0186.c`) | `Client/sim/ui/find_item_password_dlg.gd` (`UIDialog`) | 32L / 2 | **FABRICATED_SHELL (P2)** | Ctor/dtor đúng; stub UI tối giản. |

### 3.5. RTTI Item Classes chưa có trong Godot (`MISSING_IN_GODOT`)

- **5 mục RTTI lõi (có dòng trong `item_audit_matrix.jsonl`)**:
  - `CGOItemBox` (TD `0xE3003C`, string `0xE30044`, COL `0xCBA5BC`/`0xCBA5E8`/`0xCBA610` — **0 xref tới vftable/ctor trong IDA**, không bịa code)
  - `CRPGFieldItem` (**ĐÃ PORT — VERIFIED**: [rpg_field_item.gd](file:///c:/Users/Martin/Documents/GitHub/MyClientCode/Client/sim/meta/inventory/rpg_field_item.gd), ctor `0x008C8C55`, dtor `0x008C8C9D`, `GetName` `0x008C8F2B`, `GetIconName` `0x008C8F5D`, `GetRPGItemType` `0x008C76C6` = `4`, `SetStateValue` `0x008C7708`)
  - `CGOUseGachaponItemEffect` *(bỏ qua theo yêu cầu — quay thưởng)* (`0xE2DD6C`, `Item/GachaponItemEffect` — `MISSING_ASSET`)
  - `CGoLobbySquearFishingCatchItemEffect` (TD `0xE2D58C`, string `0xE2D594`, COL `0xCB7530`/`0xCB755C`/`0xCB7584` — **0 xref tới vftable/ctor trong IDA**, không bịa code)
  - `IUseAbleSpecialItem` (TD `0xE2265C`, string `0xE22664`, interface **0 xref tới vftable/ctor riêng trong IDA**, không bịa code)
- **8 dialog/UI RTTI phụ (đã port toàn bộ 8 class có C anchor qua IDA)**:
  - **Đã port (`partial`)**:
    - `CWinningItemSelectDlg` (`0xE2902C`, `sub_516D96`) → [winning_item_select_dlg.gd](file:///c:/Users/Martin/Documents/GitHub/MyClientCode/Client/sim/ui/winning_item_select_dlg.gd)
    - `CChangeItemPasswordDlg` (`0xE306A8`, `sub_5CC558`) → [change_item_password_dlg.gd](file:///c:/Users/Martin/Documents/GitHub/MyClientCode/Client/sim/ui/change_item_password_dlg.gd)
    - `CItemLockPassCheckDlg` (`0xE30D2C`, `sub_5E61C7`) → [item_lock_pass_check_dlg.gd](file:///c:/Users/Martin/Documents/GitHub/MyClientCode/Client/sim/ui/item_lock_pass_check_dlg.gd)
    - `CUserItemLockDlg` (`0xE31D44`, `sub_610A18`) → [user_item_lock_dlg.gd](file:///c:/Users/Martin/Documents/GitHub/MyClientCode/Client/sim/ui/user_item_lock_dlg.gd)
    - `CItemPeriodChangerDlg` (`0xE339E4`, `sub_633328`) → [item_period_changer_dlg.gd](file:///c:/Users/Martin/Documents/GitHub/MyClientCode/Client/sim/ui/item_period_changer_dlg.gd)
    - `CRPGItemStrengthenDlg` (`0xE457E8`, `sub_81B6CA`) → [rpg_item_strengthen_dlg.gd](file:///c:/Users/Martin/Documents/GitHub/MyClientCode/Client/sim/ui/rpg_item_strengthen_dlg.gd)
    - `CRegisterItemDlg` (`0xE47928`, `sub_85FF9C`) → [register_item_dlg.gd](file:///c:/Users/Martin/Documents/GitHub/MyClientCode/Client/sim/ui/register_item_dlg.gd)
    - `CInventoryWndStrategyItemPeriodChange` (`0xE481B4`, `sub_88F803`, `sub_88F830`) → [inventory_wnd_strategy_item_period_change.gd](file:///c:/Users/Martin/Documents/GitHub/MyClientCode/Client/sim/ui/inventory_wnd_strategy_item_period_change.gd)
  - **Chưa port (0 ctor/vftable xref trong IDA / `ca.exe.c`)**: `CItemPeriodChangerView` (`0xE339BC`).
- **Lưu ý RTTI mở rộng**: IDA có tổng cộng **134** chuỗi RTTI khớp `\.?AV.*Item.*@@` (bao gồm các class nhánh RPG/Fishing/Shop/ScrollView chưa liệt kê riêng như `CFishingItem`, `CSpecialObjectItem`, `CRPGEquipItem`, `CRPGSkillItem`, `CRPGPlayItem`, `CRPGItemInventory`, `CRPGItemBag`, `CRPGCharDecoItem`, `CRPGAvatarDecoItem`, `CRPGMaterialItem`, `CRPGRetryUpgradeItem`, `CRPGUpgradeProtectItem`, `CRPGItemBagMapper`).

---

## 4. Kiểm chứng Assets (Google Drive + `assets_compact.txt` + `item_master_table.json`)

- **ObjectTable (`fx/ObjectTable/ObjectTable/objecttable.json` trên Drive, 4522 entries)**:
  - `id: 511` — `Item/AIBattleE_RewardEffect` → **VERIFIED**
  - `id: 512` — `Item/BattleRewardEffect` → **VERIFIED**
  - `id: 516` — `Item/BonusBigE_RewardEffect` → **VERIFIED**
  - `id: 521` — `Item/DarkHeroRewardEffect` (sprite `Item/DarkEventRewardEffect`) → **VERIFIED**
  - `id: 530` — `Item/LiquidMedicine` (`0 EffectAppear`, `1 EffectEat`, `2 EffectRescue`, `3 EffectRescuer`) → **VERIFIED**
  - `id: 531` — `Item/Lucci` (`0-Bronze`, `1-Silver`, `2-Gold`, `3-BigGold`) → **VERIFIED**
  - `id: 533` — `Item/MonsterEventReward_Effect` → **VERIFIED**
  - `BigSantaEvent` → **không có trong ObjectTable** (cần rà lại chuỗi `Etc/BigSantaEventTooltip` ở `sub_71798F`).
- **ItemAttr (`fx/Attr/ItemAttr/item_attr.json` trên Drive)**:
  - `269` items, `16` ships, `21` trọng số rơi > 0, tổng **`12925 / 32768` (`39.44%`)** → khớp 100% `ActiveItemMan.DEFAULT_ITEM_ATTR_BASE_WEIGHTS`.
- **Thư mục `fx/Item/` trên Drive**: xác nhận có **556** mục con.
- **`Client/data/item_master_table.json` vs `assets_compact.txt`** *(sau khi cắt tiền tố `Client/Assets/` và sửa chữ hoa/thường)*:
  - **`3293 / 3293` đường dẫn khác `null` PASS** (`exact_miss = 0`, `case_mismatch = 0`, `no_f_flag = 0`).
  - **Đã sửa `item_id=10519`**: `CharDeco_A0118icon` → **`charDeco_A0118icon`** (khớp `assets_compact.txt` `[FIMST]` và `fx_image_lib.gd:17`).
  - **28 mục có `icon_png_path: null`** (không phải string `"None"`): trong đó `10502`, `10509`, `11621`, `20338` là thư mục `[MS]` chưa có `frames/`, còn `11529` (`ItemAvatarCoupon`) chưa có trong `assets_compact.txt`.

---

## 5. Trạng thái khắc phục & việc còn lại (P2)

1. **Đã hoàn thành**:
   - **P0**: Viết lại `Client/sim/entity/go_item_bird.gd` (+ `go_airplane_unknown_c3601c.gd`) theo `code_0172.c`.
   - **P1 (logic gameplay)**: Sửa `go_display_item.gd`, `go_set_item_effect.gd`, `shop_action_bomber_use_normal_item.gd`, `shop_action_bomber_use_special_item.gd`, `map_action_item.gd`, `map_action_drop_item.gd`.
   - **P1 (ctor/dtor & anchor giả `0x014XXXXX`)**: Sửa đủ 11 file (`ai_goal_get_item.gd`, `rpg_upgrade_item_man.gd`, `shop_item_purchase.gd`, `item_event.gd`, `buy_item_list_dlg.gd`, `item_search_dlg.gd`, `item_select_dlg.gd`, `item_bag_mapper.gd`, `item_inventory_new.gd`, `inven_item_view.gd`, `search_by_item_sn.gd`).
   - **P2**: Sửa `go_item.gd` (`sub_5B6282` / `sub_5B617B`), `go_effect.gd` (`CGOBomberEffect`), `Client/data/item_master_table.json` (`item_id=10519` `charDeco_A0118icon` → `3293/3293` PASS), `Client/view/game_object_view.gd` (ẩn khi `spawn_delay_ticks > 0` + arc scale theo `sub_5B5940`), và bổ sung `@c_ref` / hằng xác thực cho `active_item_man.gd`, `item_man.gd`, `user_item_man.gd`, `item_equip_help_man.gd`, `item_lock_question_man.gd`.
2. **Việc P2 còn lại (cần asset hoặc Godot CLI)**:
   - Chạy kiểm thử Godot headless khi có `godot` CLI (sandbox hiện không cài `godot`/`godot4`).
   - Các asset `MISSING_ASSET` (`fxstovi.ini`, `fxstovs.ini`, `questionstr.ssd`, `Item/GachaponItemEffect`, `11529` `ItemAvatarCoupon`, và `frames/` cho các thư mục `[MS]` như `10502`, `10509`, `11621`, `20338`).
   - Nối callback thực thi cho `CShopAction*` / `CMapAction*` khi có stage gọi tới, và cân nhắc port đầy đủ 12 `FABRICATED_SHELL` / 5 `MISSING_IN_GODOT` nếu gameplay cần.
