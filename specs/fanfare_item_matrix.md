# FanfareItem Parity Matrix (Kèn hiệu — Siêu thị / Cá nhân / Phòng chờ)

> Nguồn chuẩn: `AnalizeVNClient/ca_unpacked.exe.i64` (IDA Pro MCP), đối chiếu `AnalizeVNClient/ca.exe.c`, Unicorn (`emu-mcp`, session `emu-4`, `AnalizeVNClient/ca_unpacked.exe`), và `Client/`.
> Nhãn: `[XÁC NHẬN]` = đã đọc decompile/asm/bảng hằng số trực tiếp trên IDB hoặc chạy Unicorn; `[UNKNOWN]` = chưa xác minh.
> Trạng thái port: `Khớp` | `Lệch` | `Một phần` | `Thiếu`.

---

## 1. Đối chiếu Class / RTTI (`AnalizeVNClient/ca_unpacked.exe.i64` vs `Client/`)

| Class gốc (RTTI) | vftable | File GDScript hiện có | Trạng thái | Ghi chú |
|---|---|---|---|---|
| `CFanfareMan` | `0xc354b4` (`FanfareMan@@`) | — | `Thiếu` | Chưa có class riêng; string `FanfareMan::HasFanfareObjTbl` (`0xc35555`), `FanfareObjTbl` (`0xc35564`) |
| `CGOFanfareActor` | `0xc354b4` / `FanfareActor@@` (`0xe2fc3b`) | `Client/sim/meta/avatar/go_fanfare_actor.gd` | `Khớp` | Đã sửa biên `[-1, 998]`, `-1` dừng/xoá, `loop_flag` (`this+0x9C`), `p_play_sound` (`a5`), `format_object_table_path()` (`sub_5AC679`), `is_playing()` (`sub_5AC55F`); giữ skip audio rỗng `Fanfare014` |
| `CGameSlotFanfare` | `0xc4896c` (`Fanfare@@` / `CGameSlotFanfare`) | `Client/sim/hud/game_slot_fanfare.gd` | `Khớp` | Khớp init `this[1053]=-2`, `this[1057]=-1`, `couple_ring_key="Item/ItemCoupleRing_S"`; đã thêm `pending_fanfare`, `should_auto_trigger(game_type, stage_alpha)` và nối vào `GameSlot.step_actors_tick` + `CAGameSlotView._process` |
| `CGameSlot` | — (`sub_650352`, `sub_65056A`, `sub_650483`, `sub_6503F7`, `sub_6504EC`, `sub_650712`, `sub_64FE34`) | `Client/sim/hud/game_slot.gd` | `Khớp` | `build_render_passes()` ẩn toàn bộ trang trí (`layers`, `couple_ring`, `grade_deco`, `level_icon`, `pre_img`, `emotion_actor`, avatar, pet) khi `fanfare_active == true` |

---

## 2. Định danh `item_type` & Phân loại (LỖI NGHIÊM TRỌNG TRONG `Client/`)

| Hạng mục | IDB (`ca_unpacked.exe.i64`) | `Client/` hiện tại | Nhãn | Trạng thái |
|---|---|---|---|---|
| **`item_type` của Kèn hiệu (Fanfare)** | **`4`** (tất cả 5 caller: `sub_4FF7A9`, `sub_7F95F9`, `sub_840959`, `sub_802111`, `sub_91FABF` đều gọi `sub_64FB07`) | `18` (`IconMan.ITEM_TYPE_FANFARE = 18`, `g_coupon_shop_dlg.gd:41`, `time_limit_shop_dlg.gd:42`) | `[XÁC NHẬN]` | **`Lệch`** |
| Các `item_type` lân cận trong `sub_840959` / `sub_7F95F9` | `3` = `sub_64FCB0`/`sub_64FC87` (Emotion), **`4` = `sub_64FB07` (Fanfare)**, `5` = `sub_64FAF8`, `6` = `sub_64FCDD`, `10` = `sub_64FD24`, `12` = `sub_64FCEC`, `19` = AvatarDeco (`sub_8D49E8`/`sub_58F557`), `59` = `sub_650998` | `4` bị gán nhầm thành `ITEM_TYPE_SLOT_DECO` (`slot_decorator.set_slot_layer`) | `[XÁC NHẬN]` | **`Lệch`** |
| Định tuyến Icon (`sub_889FC1` → `sub_5AC618`) | `"Icon/Fanfare%03dicon"` | `icon_man.gd:77`: `ITEM_TYPE_FANFARE (18)` → `"emote/Icon/%sicon"` | `[XÁC NHẬN]` | **`Lệch`** |
| `CosmeticRegistry` item `6103` ("Kèn Hiệu Chào Mừng") | Tách biệt hoàn toàn khỏi `Slot00` và `GradeDeco`/`LadderDeco` | `cosmetic_registry.gd:137-138` gán `SLOT_SLOT_BG, KIND_SLOT_BG`; `:622-627` gộp `"Fanfare"` chung với `"LadderDeco"` thành `SLOT_FLAG` / `"Cờ hiệu"`; `:1001-1019` ép về layer `0` (`Slot00`) | `[XÁC NHẬN]` | **`Lệch`** |

---

## 3. Logic lõi `CGOFanfareActor` & Format đường dẫn

| Thành phần | Hàm gốc / Địa chỉ | Quy tắc / Hằng số IDB | Nhãn | Trạng thái |
|---|---|---|---|---|
| Format tên kèn | `sub_5AC43F @0x5AC43F` | `"Fanfare%03d"` (`0xc354a8`) | `[XÁC NHẬN]` | `Khớp` |
| Format icon | `sub_5AC618 @0x5AC618` (caller `sub_889FC1 @0x889FC1`) | `"Icon/%sicon"` → `"Icon/Fanfare%03dicon"` | `[XÁC NHẬN]` | `Khớp` (lưu ý sai `item_type` ở `IconMan`) |
| Format ObjectTable | `sub_5AC679 @0x5AC679` | `"ObjectTable/%s"` (`0xc3381c`) | `[XÁC NHẬN]` | `Thiếu` |
| Format sprite | `sub_5AC6DA @0x5AC6DA`, `sub_5AC73B @0x5AC73B` | `"Fanfare/%s"` (`0xc35548`) | `[XÁC NHẬN]` | `Khớp` (`"emote/Fanfare/Fanfare%03d"`) |
| Format âm thanh | `sub_5AC9B8 @0x5ACB3E..0x5ACB89` | `"Wave/Fanfare%03d"` (`0xc35574`), phát qua `sub_675048(dword_E6083C, ..., 1, 0)` **chỉ khi `a5 (play_sound) != 0`**. Trên đĩa có 30 thư mục (`Fanfare000..028`, `Fanfare101`), riêng `Wave/Fanfare014/` chỉ có `raw.bin` 0 byte (không có `sound.ogg`), sprite `Fanfare/Fanfare014/` vẫn đầy đủ | `[XÁC NHẬN]` | `Khớp` (skip `Fanfare014` do asset rỗng trên đĩa, không phải logic binary) |
| Kiểm tra biên `fanfare_id` | `sub_5AC9B8 @0x5AC9C9..0x5AC9D6` | `(unsigned int)(fanfare_id + 1) <= 0x3E7` → hợp lệ **`-1 <= fanfare_id <= 998`**. Ngoài biên trả `0` (`xor eax, eax` tại `0x5ACA3D`) | `[XÁC NHẬN]` | `Lệch` (`go_fanfare_actor.gd` chỉ kiểm `< 0`) |
| Dừng / Xoá kèn | `sub_5AC9B8 @0x5AC9EB` → `sub_5AC53E @0x5AC53E` | Nếu `fanfare_id == -1`: `this+0x1C = 0`, `sub_58D517(this, 0)`, `sub_58D4EA(this, 0)` | `[XÁC NHẬN]` | `Một phần` |
| Cờ `loop_flag` (`a4`) | `sub_5AC9B8 @0x5AC9E1`, `sub_5AC7BA @0x5AC7BA` | Lưu `a4` tại `this + 0x9C` (`156`). Trong tick `sub_5AC7BA`: gọi `v3 = sub_58DF45(this)`; nếu **`v3 <= 2 && loop_flag == 0`** thì tắt `active` (`this + 0x1C = 0`) | `[XÁC NHẬN]` | `Thiếu` |
| Tham số `play_sound` (`a5`) | `sub_5AC9B8 @0x5ACB66` | Chỉ gọi `sub_675048` khi `a5 != 0` | `[XÁC NHẬN]` | `Thiếu` |
| Kiểm tra đang chạy | `sub_5AC55F @0x5AC55F` | `active` (`this + 0x1C`) != 0 **và** sprite handle (`sub_58D719`) != NULL | `[XÁC NHẬN]` | `Một phần` |

---

## 4. Điểm kích hoạt (`sub_64FB07` → `sub_5AC9B8`)

| Caller | Class gốc (RTTI) | Địa chỉ | Tham số `(loop, play_sound)` | Ngữ cảnh / Hành vi | Nhãn |
|---|---|---|---|---|---|
| `sub_4FF7A9` ← `sub_500232` | `CTimeLimitShopDlg` (`??_7CTimeLimitShopDlg@@6B@`) | `0x4FF7D2` | `(loop=0, play_sound=1)` | Slot preview (`this + 8532`), kiểm tra `item_type == 4` | `[XÁC NHẬN]` |
| `sub_7F95F9` | `CSlotList` / `CSlotListMain` (`??_7CSlotList@@6B@`, `??_7CSlotListMain@@6B@`) | `0x7F9888` | **`(loop=1, play_sound=0)`** | Shop preview (`"PreviewSlot%d"`), lặp liên tục **không phát tiếng** | `[XÁC NHẬN]` |
| `sub_840959` | `CExchangeStage` (`??_7CExchangeStage@@6B@` @ `0xC7132C`, caller `0x844871` = slot 14 `0xC71364`) | `0x840B3E` | `(loop=0, play_sound=1)` | Áp dụng item vào `CGameSlot` khi `item_type == 4` | `[XÁC NHẬN]` |
| `sub_7FFD1F` ← `sub_802111` | `CShopContext` (`??_7CShopContext@@6B@`) | `0x7FFD39` | `(loop=0, play_sound=1)` | Áp dụng item vào slot `this + 19140` (có gọi `sub_64FFE7` trước) khi `item_type == 4` | `[XÁC NHẬN]` |
| `sub_91EBCD` ← `sub_91FABF` | `CGCouponShopDlg` (`??_7CGCouponShopDlg@@6B@`) | `0x91EBE7` | `(loop=0, play_sound=1)` | Áp dụng item vào slot `this + 1248` (có gọi `sub_64FFE7` trước) khi `item_type == 4` | `[XÁC NHẬN]` |
| `sub_651ADC` (`CGameSlotFanfare::Update`) | `CGameSlotFanfare` (`??_7CGameSlotFanfare@@6B@`) | `0x651B42` | `(loop=0, play_sound=1)` | Tự phát kèn `this[1053]` khi `game_type != 17 && this[1050] != 0 && stage_alpha >= 128 && this[1053] >= -1` | `[XÁC NHẬN]` |

---

## 5. Giải nghĩa các điều kiện `[UNKNOWN]` cũ

1. **`sub_8E78DB(dword_E60884) != 17`** (`sub_651ADC @0x651AEA`) `[XÁC NHẬN]`:
   - `sub_8E78DB(dword_E60884)` trả về **`game_type` hiện tại** (`this[228]`).
   - Đối chiếu `CGameStage::CreateStrategy` (`0x700F05 @0x700F34`): `game_type == 17` là **chế độ RPG** (`sub_7E6E28` → `RPGGameStrategy`, dùng nền chat `"RPG/RPG_ChatBg"`).
   - → Không tự phát kèn hiệu trong chế độ RPG.

2. **`sub_6519AE() >= 128`** (`sub_651ADC @0x651B06`) `[XÁC NHẬN]`:
   - `sub_6519AE()` = `sub_692828(sub_8F88C5(dword_E60838))` = **`current_stage->alpha` (độ sáng fade-in màn hình, thang `0..256`)**.
   - Đối chiếu `sub_8F2C97 @0x8F2D6C`: khi `alpha <= 256`, mỗi frame tăng `alpha` (`sub_69282F`) và truyền vào `sub_A26D20()` để fade màn hình.
   - Đối chiếu `sub_7120F6 @0x712129`: khóa input bàn phím khi `alpha < 256`.
   - → Đợi màn hình **fade-in đạt tối thiểu 50% (`128 / 256`)** rồi mới reset cờ `this[1050] = 0` và phát hoạt cảnh + âm thanh kèn hiệu.

3. **Ý nghĩa tham số `a4` (`this + 0x9C`)** (`sub_5AC9B8 @0x5AC9E1`, `sub_5AC7BA @0x5AC7E1`) `[XÁC NHẬN]`:
   - Là cờ **`loop_flag`**: `0` = chạy 1 lần rồi tự tắt khi `sub_58DF45 <= 2`; `1` = lặp liên tục (dùng ở `sub_7F95F9` `PreviewSlot%d`).

---

## 6. Quy tắc ẩn toàn bộ trang trí khi Fanfare đang chạy

| Hàm `CGameSlot` | Địa chỉ | Bị ẩn khi `sub_5AC55F(this + 12) == true` | `Client/sim/hud/game_slot.gd` | Trạng thái |
|---|---|---|---|---|
| `sub_65056A` | `0x650574` | Chỉ vẽ mỗi Fanfare (`this[3]->vfunc+7`), bỏ qua `sub_6503F7`, `sub_6504EC`, `sub_64FB6D` | `build_render_passes()` Pass 4 vẫn cho `grade_deco` và `level_icon` hiển thị nếu `not slot00_cover` | **`Lệch`** |
| `sub_6503F7` | `0x650400` | Ẩn `Slot00` (`this+180`) và 3 layer `this+348` (stride `168`) | `slot_background` vẫn truyền `layers` | **`Lệch`** |
| `sub_650483` | `0x65048C` | Ẩn 4 layer `this+1020`, `sub_9049A5`, `sub_64FB34` | `grade_deco` / `level_icon` chưa ẩn | **`Lệch`** |
| `sub_6504EC` | `0x6504F5` | Ẩn `this+852` / `PRE_Img` `(57, 46)` | `pre_img` chưa kiểm `not fanfare_active` | **`Lệch`** |
| `sub_650712` | `0x650744`, `0x65080C` | Ẩn `this+1988` (lớp vẽ trước/sau avatar) | Avatar ẩn ở Pass 2 | `Khớp` (avatar) |
| `sub_64FE34` | `0x64FE4F` | Dừng/ẩn avatar body `this+3912` (`vfunc+12(0)`, timer `this+4056 = 0`) | Pass 2 `show_avatar = not fanfare_active` | `Khớp` |
| `sub_651B4B` | `0x651B54` | Bỏ qua `sub_650483` và couple ring phụ khi Fanfare đang chạy (`CGameSlotFanfare`) | `couple_ring` lại hiện **khi** `fanfare_active and couple_ring_active` | **`Lệch`** |

### 6.1. Đối chiếu trực tiếp `Client/view/gfx/ca_game_slot_view.gd` (dòng `515..685`)

| Thành phần trên `ca_game_slot_view.gd` | Dòng | Hành vi hiện tại khi `fanfare_on == true` | Đúng theo `sub_65056A` / `sub_651B4B` | Trạng thái |
|---|---|---|---|---|
| `_tier2_clip`, `_avatar_renderer` | `525..527` | Ẩn (`not fanfare_on`) | Ẩn | `Khớp` |
| `_pet_sprite` | `548..549` | Ẩn (`_pet_sprite.visible = false`) | Ẩn | `Khớp` |
| `emotion_on` (`_emotion_static_res`/`_adjust`) | `516, 612` | Ẩn (`not fanfare_on`) | Ẩn | `Khớp` |
| `couple_ring` (`Item/ItemCoupleRing_S`) | `559..562` | **Bật vẽ** khi `fanfare_on and couple_ring_active` | **Ẩn** (`sub_651B4B @0x651B54`) | **`Lệch`** |
| `slot_deco_0..4`, `pre_shadow` | `567..585` | **Không kiểm tra `not fanfare_on` → vẫn vẽ** | **Ẩn** (`sub_65056A`, `sub_6503F7`, `sub_6504EC`) | **`Lệch`** |
| `level_icon_bg/pips/emblem` | `587..596` | **Không kiểm tra `not fanfare_on` → vẫn vẽ** | **Ẩn** (`sub_65056A`, `sub_650483`) | **`Lệch`** |
| `slot_deco_5..8` | `602..608` | **Không kiểm tra `not fanfare_on` → vẫn vẽ** | **Ẩn** (`sub_650483`) | **`Lệch`** |
| `grade_icon_tab` (`LadderDeco` + `GradeDeco`) | `622..667` | **Không kiểm tra `not fanfare_on` → vẫn vẽ** | **Ẩn** (`sub_650483` → `sub_9049A5`) | **`Lệch`** |
| `_id_deco_clip` (`IDDeco`) | `681` | **Không kiểm tra `not fanfare_on` → vẫn vẽ** | Ẩn nếu thuộc vùng slot bị phủ | **`Lệch`** |

---

## 7. Kiểm chứng Unicorn (`emu-mcp`, session `emu-4`, `ca_unpacked.exe`)

| Hàm | Input | Actual (`PC` / `EAX`) | Kết luận |
|---|---|---|---|
| `sub_4FF7A9` (`0x4FF7A9`) | `item_type = 4` (`2E 2A 00 00 AE D3`) | `pc = 0x4FF7BF`, `eax = 0x4` (`push 1; push 0; call sub_64FB07`) | `[XÁC NHẬN]` |
| `sub_4FF7A9` (`0x4FF7A9`) | `item_type = 18` (`38 2A 00 00 B8 D3`) | `pc = 0x4FF7D7`, `eax = 0x12` (bỏ qua, `ret 4`) | `[XÁC NHẬN]` |
| `sub_5AC9B8` (`0x5AC9C4`) | `fanfare_id = -2` (`0xFFFFFFFE`) | `pc = 0x5ACA3D` (`xor eax, eax` → trả `0`) | `[XÁC NHẬN]` |
| `sub_5AC9B8` (`0x5AC9C4`) | `fanfare_id = 998` (`0x3E6`) | `pc = 0x5AC9D8` (hợp lệ, vào nhánh play) | `[XÁC NHẬN]` |
| `sub_5AC9B8` (`0x5AC9C4`) | `fanfare_id = 999` (`0x3E7`) | `pc = 0x5ACA3D` (`xor eax, eax` → trả `0`) | `[XÁC NHẬN]` |

---

## 8. Trạng thái hoàn thành
- **Đã hoàn tất** sửa và gắn theo matrix: `IconMan` (`ITEM_TYPE_FANFARE = 4`), `GCouponShopDlg`, `TimeLimitShopDlg`, `ShopSpecialMarketDlgView`, `ShopStageView` (`loop=true, play_sound=false`), `ProfilePartySystemDlgView` (resolve `fanfare_id`), `CosmeticRegistry` (item `6103` → `SLOT_FLAG, KIND_FLAG`, tách `label_prefix = "Kèn hiệu"`, bỏ ép layer `0`), `GOFanfareActor`, `GameSlotFanfare`, `GameSlot`, và `CAGameSlotView` (ẩn toàn bộ trang trí + auto-trigger `sub_651ADC` khi `game_type != 17` và `stage_alpha >= 128`).
- Lưu ý: giữ `Fanfare` chung `SLOT_FLAG` / tab `deco_flag` với `LadderDeco` để tương thích UI shop/túi đồ hiện có; chưa tạo file `CFanfareMan` riêng vì helper `format_object_table_path` đã nằm sẵn trong `GOFanfareActor`.
