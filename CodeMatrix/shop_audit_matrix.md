# Shop Audit & Rebuild Matrix (`CShopStageNew` / `CSlotListNormal` / `CSlotListMain`)

Đối chiếu trực tiếp giữa:
- Ảnh game gốc: `GameStage/Shop.png`
- Binary gốc qua IDA Pro MCP: `AnalizeVNClient/ca_unpacked.exe.i64`
- Asset gốc: `Client/Assets/fx/Shop/`
- Code Godot hiện tại: `Client/view/stage/shop/shop_stage_view.gd`

---

## 1. Bảng Matrix các bước làm lại Siêu Thị

| Bước | Hạng mục | Nguồn chuẩn (IDA / Ảnh gốc) | Hiện trạng trước khi sửa | Hành động | Trạng thái |
|---|---|---|---|---|---|
| 1 | Nền Stage | `sub_80150F` (`0x80150F`): `!sub_40176C()` -> `Shop/StageMagicBox` (khớp `VÀNG / XU / BẠC` trong `GameStage/Shop.png`) | Đã load `Shop/StageMagicBox` | Giữ nguyên | ✅ Đạt |
| 2 | Xóa `Shop/S_CouponBack` bị vẽ đè | `sub_806B85` load `S_CouponBack` cho nhánh KR; **0 matches** string `"Shop/S_CouponBack"`, **không hiện** trong `GameStage/Shop.png` | Bị vẽ ở `(621, 362)` đè lên ô LCD `VÀNG` | **XÓA BỎ** khỏi `shop_stage_view.gd` | ✅ Đã sửa |
| 3 | Xóa `Shop/S_ItemBack` bịa | **0 matches** `"Shop/S_ItemBack"` trong `ca_unpacked.exe.i64` | Bị vẽ 52×52 ở `(8, 12)` trong mọi ô 2×5 | **XÓA BỎ** khỏi `shop_stage_view.gd` | ✅ Đã sửa |
| 4 | Sửa vị trí Sub-tab & Filter tiền tệ | `sub_7F59A0`: origin `(dword_E44C64, E44C68) = (18, 83)`; Cash `4900` `(408, 82)` (`S_BtCash` = nút `XU` cam); Lucci `4901` `(449, 82)` (`S_BtLucci` = nút `VÀNG` xanh) | Sai toạ độ: sub-tab `(30, 86)`, Cash `(408, 88)`, Lucci `(452, 88)` | Sửa đúng `(18, 83)`, `(408, 82)`, `(449, 82)` | ✅ Đã sửa |
| 5 | Sửa lưới 2×5 `CSlotListNormal` | `sub_C0242C` (`dword_E44DB0`) + `sub_7FEC22` (`dword_E44D60`): nền thật là **`Shop/S_BtItemSlot03`** (`frame 0`: `221×76`, `frame 1`: `229×84` viền vàng khi chọn); cột 0 `x=27`, cột 1 `x=256`; hàng `y=124..444` (`dy=80`) | Nhầm sang `S_BtItemSlot01` (nút của `CSlotListMain`), sau đó nhầm là nền `StageMagicBox` | Bind **`Shop/S_BtItemSlot03`** (`frame 0` thường, `frame 1` chọn tại `(-4, -4)`) + bỏ viền vàng fallback | ✅ Đã sửa |
| 6 | Sửa `Shop/S_EmptyItem` & `Shop/S_ItemSlot_CP` | `S_EmptyItem` (`0xc02406`, `dword_E44D44`) là **ảnh xe tải 450×396** `"SẢN PHẨM ĐANG ĐƯỢC CHUẨN BỊ"` cho cả trang trống. `S_ItemSlot_CP` là **badge nhỏ `BẠC`** trên card. | Thu nhỏ `S_EmptyItem` nhét vào từng ô trống; dùng `S_ItemSlot_CP` làm nền full card | Hiện 1 ảnh `S_EmptyItem` khi `filtered_items.is_empty()`. Hiện `S_ItemSlot_CP` đúng vai trò badge nhỏ. | ✅ Đã sửa |
| 7 | Sửa nút `MUA` / `Thuê` trên ô thường | `sub_7FEC22`: Buy `5450..5459` ở `slot + (172, 52)` (`S_BtBuy` = nút `MUA`). Rent `5650..5659` ở `slot + (82, 52)` (`S_BtRent`), **ẩn mặc định** (`sub_906E4A(this + 40, 0)`). | Nút `Thuê` luôn hiện trên mọi item kể cả đồ không thuê được | Ẩn `rent_btn` khi `si.duration_days <= 0` | ✅ Đã sửa |
| 8 | Sửa hiển thị giá trên ô thường | `GameStage/Shop.png`: `Tiền XU 349 → 314`, `10%↓`, `10 CÁI 40%↓`, `Tiền XU 0`, icon mũi tên `Shop/S_Arrow` (`this[104]` trong `sub_7FEC22`) | Hiện `"349 Cash"` / `"100 Lucci"` không giống VN | Hiển thị `"Tiền XU %d"` / `"Tiền Vàng %d"` + giá gốc `→` giá giảm & `%↓` khi `sale_percent > 0` | ✅ Đã sửa |
| 9 | Sửa toạ độ `CSlotListMain` | `sub_7FF4A7` + `dword_E44F18`: 6 ô nhỏ `0..5` tại `(33 + i*75, 295)`; 4 ô lớn `6..9` tại `(25 + (i-6)*114, 407)` | Lệch nặng: `y=232` (lệch 63px!) và `y=368` (lệch 39px!) | Sửa đúng `dword_E44F18` | ✅ Đã sửa |
| 10 | Sửa `Main Tabs` (`5000..5004`) dùng chung `CATabList` + `MODE_CA_RADIO_TAB` như Cá Nhân (`ProfilePartySystemDlgView`) | `sub_7F59A0` (`v129[16..19] = (2, 36, 446, 40)`): `frame_0003` active `118×40` (`y=36`), `frame_0000` inactive `82×30` (`y=46`); tổng rộng `118 + 4×82 = 446px` | Dùng `MODE_LEGACY_4STATE` nên 5 tab đều bằng nhau `80×34` và lệch sang phải `x=36` | Bật `MODE_CA_RADIO_TAB` + hàm `_layout_main_tabs()` reflow đúng `x=2`, `118×40` active / `82×30` inactive, `move_child` lên trên cùng | ✅ Đạt |
| 11 | Đối chiếu lại danh sách Sub-tab `ĐẶC BIỆT` (`5050..`) | `GameStage/Shop.png`: `Ưa dùng \| Mới \| Hot \| B.Bing \| Đ.trứng \| Gấu \| Hộp quà \| Tiệm net \| Vàng` | `shop_group_item.json` hiện chỉ có 4 sub-tab (`Nổi Bật`, `New & Hot`, `Sự Kiện`, `Đ.Trứng`) | Cần trace `sub_7F3982` / `sub_4F794B` trong IDA để xác nhận bảng sub-tab gốc | ⬜ Chưa làm |
| 12 | Popup `"BẢNG THÔNG BÁO"` khi mua thành công | `GameStage/Shop.png`: hộp xanh có thanh cuộn, `"Đã mua Hộp quà lớn"`, nút `"ĐÓNG LẠI"` | Đang dùng `ShopBuyPresentDlgView` có text tiếng Anh/tên class `(CItemBuyDlg)` | Cần rà soát & dọn `shop_buy_present_dlg_view.gd` | ⬜ Chưa làm |
| 13 | Dọn `FALLBACK_SHOP_GROUPS` & các text bịa trong `shop_special_market_dlg_view.gd` | Kiểm tra xem có chỗ nào còn bịa nhãn/logic | Chưa rà hết | Chờ bước tiếp theo | ⬜ Chưa làm |
| 14 | Chạy Godot headless test & chụp screenshot đối chiếu `GameStage/Shop.png` | `Client/tests/capture_shop_stage.gd` -> `screenshots/shop_01_normal_grid.png`, `shop_02_featured_main.png`, `shop_03_char_tab.png` | Chưa chạy | Đã chụp 3 màn hình 800×600; đã phát hiện & sửa thêm lỗi `THUÊ` đè `MUA` ở `CSlotListMain` và `Cánh/H.Ứng` chạm nút `XU` ở tab `NHÂN VẬT` | ✅ Đạt |

---

## 2. Danh sách code bịa / sai đã xóa khỏi `shop_stage_view.gd`
- `_coupon_back_img` + `Shop/S_CouponBack` (đè lên ô `VÀNG` LCD).
- `item_back_img` + `Shop/S_ItemBack` (**không tồn tại** trong `ca_unpacked.exe.i64`).
- Việc bind `Shop/S_BtItemSlot01` (nút của `CSlotListMain`) làm nền cho ô 2×5 `CSlotListNormal`.
- Việc bind `Shop/S_EmptyItem` (ảnh nền 450×396) nhét vào từng ô trống nhỏ.
- Việc bind `Shop/S_ItemSlot_CP` (badge nhỏ `BẠC`) làm nền full card.
- Việc hiện nút `Thuê` (`S_BtRent`) mặc định trên mọi item (trái với `sub_906E4A(this + 40, 0)`).
