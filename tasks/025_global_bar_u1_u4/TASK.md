# TASK 025: Áp dụng kết quả giải `U1–U4` cho `CACtrlGlobalBar`

## Mục tiêu
Cập nhật `CACtrlGlobalBar` và `Client/data/global_bar_events.json` theo đúng kết quả assembly đã xác nhận 100% từ `AnalizeVNClient/ca_unpacked.exe.i64` (chi tiết đầy đủ trong `spec.md`, `code.c`, `types.h`, `cases.json`):
1. **`U1`**: Áp dụng công thức `v5 = 0.0 if (is_glob and not ch_130) else 43.0` (`sub_5E1C29` @ `0x005E228B`) và điền tọa độ thật VN cho cả 9 nút giữa (`6006`, `6017`, `6018`, `6019`, `6023`, `6029`, `6031`, `6033`, `6034`).
2. **`U2`**: Bổ sung đầy đủ luật ẩn/hiện theo `ecx` target đã xác nhận trong `sub_5E3BD9` và `sub_5DF7C6`:
   - `6017 BtMagic` / `6018 BtMagicMarket` theo stage `11 / 14(sub_stage==11) / 21` và chặn `!ch80/81/82/120`.
   - Khi `6017` hiện -> ẩn `6022 SnowyChamp`, `6023 IamBoss`, `6028 AttendKing`.
   - Khi `6018` hiện -> ẩn `6006 CouponShop`.
   - Khi `(ch80 || ch81) && stage != 10` -> ẩn Promo Box (`6007..6009/6024/6025`) & `6006`; `6016 Tournament` chỉ hiện khi `ch80` (ẩn khi `ch81`).
   - Khi `ch82` -> ẩn Promo Box, `6017`, `6018`, `6006` và tắt `shop`, `market`, `quest`, `myitem`, `profile`, `guild`.
   - `6029 BigEvent` tại `(v5 + 212, 3)` hiện ở `stage == 11` khi **cả** `big_event` và `dynamic_img_ctx` cùng bật (`sub_5DF7C6`).
3. **`U3`**: Giữ nguyên `pos: null` và **ẩn** các slot stripped/dead trong binary VN (`confused_fight_alt_6021`, `sea_champion`, `bnb_olympic`, `funfun_binggo`, `slot_3257`).
4. **`U4`**: Tắt mục menu `"guide"` (`Help`, index `8`, `sub_4AD22E` @ `+0x1D58`) khi `is_hidden_catch_channel_200_sub_8DAF47` hoặc `is_hidden_catch_lobby_strategy` bật.

## Class sẵn có (BẮT BUỘC tái sử dụng, KHÔNG tạo class mới trùng)
- `CACtrlGlobalBar` (`Client/view/ui/ca_ctrl_global_bar.gd`)
- `EventConfigManager` (`Client/sim/runtime/event_config_manager.gd`) — KHÔNG cần sửa file này
- `CACtrlButton` (`Client/view/ui/ca_ctrl_button.gd`)
- `CACtrlImage` (`Client/view/ui/ca_ctrl_image.gd`)

## Phạm vi file ĐƯỢC phép sửa/tạo (CHỈ 4 file, CẤM sửa file khác)
1. `Client/data/global_bar_events.json`
2. `Client/view/ui/ca_ctrl_global_bar.gd`
3. `Client/tests/ui/test_ui_framework.gd`
4. `tasks/025_global_bar_u1_u4/RESULT.md` (tạo mới)

## Yêu cầu chi tiết từng file

### 1. `Client/data/global_bar_events.json`
Điền `pos` thật cho 9 event `U1` (giữ `enabled` hiện tại không đổi):
- `coupon_shop` (`6006`): `"pos": [262, 6]`
- `magic_box` (`6017`): `"pos": [259, 6]`
- `magic_market` (`6018`): `"pos": [323, 6]`
- `plant_tree` (`6019`): `"pos": [255, 4]`
- `iam_boss` (`6023`): `"pos": [255, 0]`
- `big_event` (`6029`): `"pos": [255, 3]`
- `quest_marble` (`6031`): `"pos": [255, 4]`
- `level_bar` (`6033`): `"pos": [255, 3]`
- `capoint_bar` (`6034`): `"pos": [255, 3]`

Cập nhật trường `x_expr` / `notes` ngắn gọn phản ánh `v5 = 43` (VN) / `0` (Global không `ch130`), `dynamic_img_ctx` điều khiển `6029 BigEvent` qua `sub_5DF7C6`, và 5 slot `U3` (`confused_fight_alt_6021`, `sea_champion`, `bnb_olympic`, `funfun_binggo`, `slot_3257`) giữ `"pos": null` vì đã bị strip/dead trong binary VN.

### 2. `Client/view/ui/ca_ctrl_global_bar.gd`
- Trong `configure_for_stage(p_stage_key: String)`:
  - Đọc thêm `ch_200 := _get_flag("is_hidden_catch_channel_200_sub_8DAF47", false)` và `hc_lobby := _get_flag("is_hidden_catch_lobby_strategy", false)`.
  - Khi `ch_82` bật: tắt cả `shop`, `market`, `quest`, `myitem`, `profile`, `guild` (giữ tương thích logic cũ).
  - Gọi `set_action_enabled("guide", not (ch_200 or hc_lobby))` (`sub_5E3BD9:0x5e4044..0x5e4057` -> `sub_4AD22E(0)` index `8`).
- Trong `_sync_event_buttons()`:
  - Tính:
    ```gdscript
    var ch_80: bool = _get_flag("is_channel_type_80_sub_8DAD87", false)
    var ch_81: bool = _get_flag("is_channel_type_81_sub_8DAD95", false)
    var ch_82: bool = _get_flag("is_channel_type_82_sub_8DADA3", false)
    var ch_120: bool = _get_flag("is_ladder_channel_120_sub_8DAD22", false)
    var ch_130: bool = _get_flag("is_battle_channel_130_sub_8DAF28", false)
    var shop_magic_11: bool = _get_flag("shop_magic_sub_stage_11", false)
    var v5: float = 0.0 if (is_glob and not ch_130) else 43.0
    ```
  - **Magic Box (`6017`) & Magic Market (`6018`)**:
    - `magic_gate := (not is_glob) and (not ch_80) and (not ch_81) and (not ch_82) and (not ch_120)`
    - `magic_stage_14 := (cpp_stage == 14) and shop_magic_11`
    - `magic_6017_vis := magic_gate and event_config.is_global_bar_event_enabled("magic_box") and (cpp_stage == 11 or magic_stage_14 or cpp_stage == 21)`
    - `magic_market_6018_vis := magic_gate and event_config.is_global_bar_event_enabled("magic_market") and (cpp_stage == 11 or magic_stage_14)`
    - Khi `magic_6017_vis`: `_activate_event_button(magic_gev, Vector2(v5 + 216.0, 6.0), true, true)`.
    - Khi `magic_market_6018_vis`: `_activate_event_button(mm_gev, Vector2(v5 + 280.0, 6.0), true, true)`.
  - **Promo Box (`6007..6009/6024/6025`)**: chỉ hiện nếu `not ch_82 and not ((ch_80 or ch_81) and cpp_stage != 10)`.
  - **AttendKing (`6028`) & SnowyChamp (`6022`)**: dùng `not magic_6017_vis` thay cho `not magic_on`.
  - **Tournament (`6016`)**: khi `(ch_80 or ch_81) and cpp_stage != 10`, chỉ hiện nếu `ch_80` (ẩn nếu `ch_81`); ngược lại giữ điều kiện `cpp_stage == 11`.
  - **CouponShop (`6006`)**: hiện tại `Vector2(v5 + 219.0, 6.0)` khi `not is_glob and event_config.is_global_bar_event_enabled("coupon_shop") and not magic_market_6018_vis and not (ch_80 or ch_81 or ch_82 or ch_130) and cpp_stage in [11, 14, 19, 20, 21]`. *(Không sửa `_draw()`, separator `GlobalUI/GlobalBar` tự vẽ tại `(x_6006 - 11, y_6006)` = `(251, 6)`.)*
  - **Các nút `U1` còn lại** (chỉ ở `cpp_stage == 11`):
    - `plant_tree` (`6019`): `Vector2(v5 + 212.0, 4.0)`
    - `iam_boss` (`6023`): `Vector2(v5 + 212.0, 0.0)` (ẩn nếu `magic_6017_vis`)
    - `big_event` (`6029`): `Vector2(v5 + 212.0, 3.0)` (chỉ khi `big_event` **và** `dynamic_img_ctx` cùng bật — `sub_5DF7C6`)
    - `quest_marble` (`6031`): `Vector2(v5 + 212.0, 4.0)`
    - `level_bar` (`6033`): `Vector2(v5 + 212.0, 3.0)`
    - `capoint_bar` (`6034`): `Vector2(v5 + 212.0, 3.0)`
  - Trong vòng lặp override `pos` ở bước 7, bỏ qua thêm toàn bộ 9 ID `U1` trên + `"dynamic_img_ctx"` để không kích hoạt trùng sai điều kiện stage/channel.

### 3. `Client/tests/ui/test_ui_framework.gd`
- Cập nhật assertion cũ `"keeps U1/U3 unknown-coord events hidden when pos is null"` để chỉ kiểm tra 5 slot `U3` stripped/dead (`confused_fight_alt_6021`, `sea_champion`, `bnb_olympic`, `funfun_binggo`, `slot_3257`).
- Bổ sung test kiểm chứng đủ toàn bộ case trong `tasks/025_global_bar_u1_u4/cases.json` (tọa độ VN 9 nút `U1`, `magic_6017` ẩn `6022/6023/6028`, `magic_6018` ẩn `6006`, `stage 21`, `stage 14` với `shop_magic_sub_stage_11`, `big_event` + `dynamic_img_ctx`, `ch80/ch81/ch82`, và `guide` bị tắt khi `ch200` / `is_hidden_catch_lobby_strategy`).

### 4. `tasks/025_global_bar_u1_u4/RESULT.md`
Ghi rõ danh sách file đã sửa, tóm tắt thay đổi từng mục `U1–U4`, kết quả tự kiểm tra và bảng `ASSETS` (nếu có asset mới — task này không thêm asset mới).

## Điều kiện xong
- `Client/data/global_bar_events.json` parse JSON hợp lệ, đủ 9 `pos` thật cho `U1`, 5 slot `U3` giữ `pos: null`.
- `CACtrlGlobalBar` tuân thủ đúng toàn bộ case trong `cases.json` mà không phá vỡ bất kỳ test layout/menu hiện có nào trong `test_ui_framework.gd`.
- Chỉ sửa đúng 4 file trong phạm vi; không tạo class trùng lặp; không sửa `EventConfigManager` hay `reference/`.
