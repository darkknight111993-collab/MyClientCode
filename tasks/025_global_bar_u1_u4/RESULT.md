# RESULT 025: Áp dụng kết quả giải `U1–U4` cho `CACtrlGlobalBar`

## Danh sách file đã sửa / tạo (đúng phạm vi 4 file trong `TASK.md`)
1. `Client/data/global_bar_events.json`
2. `Client/view/ui/ca_ctrl_global_bar.gd`
3. `Client/tests/ui/test_ui_framework.gd`
4. `tasks/025_global_bar_u1_u4/RESULT.md` (file này)

Không chỉnh sửa `EventConfigManager` (`Client/sim/runtime/event_config_manager.gd`), `reference/`, hay bất kỳ file nào khác ngoài phạm vi.

## Tóm tắt thay đổi theo `U1–U4`
- **`U1` (`sub_5E1C29` @ `0x005E228B`)**:
  - Áp dụng `v5 = 0.0 if (is_glob and not ch_130) else 43.0` trong `CACtrlGlobalBar._sync_event_buttons()`.
  - Điền tọa độ thật VN cho đủ 9 event trong `Client/data/global_bar_events.json` (giữ nguyên toàn bộ cờ `enabled` hiện có) và kích hoạt theo đúng công thức `v5` trong `ca_ctrl_global_bar.gd`:
    - `coupon_shop` (`6006`): `[262, 6]` (`v5 + 219, 6`)
    - `magic_box` (`6017`): `[259, 6]` (`v5 + 216, 6`)
    - `magic_market` (`6018`): `[323, 6]` (`v5 + 280, 6`)
    - `plant_tree` (`6019`): `[255, 4]` (`v5 + 212, 4`)
    - `iam_boss` (`6023`): `[255, 0]` (`v5 + 212, 0`)
    - `big_event` (`6029`): `[255, 3]` (`v5 + 212, 3`)
    - `quest_marble` (`6031`): `[255, 4]` (`v5 + 212, 4`)
    - `level_bar` (`6033`): `[255, 3]` (`v5 + 212, 3`)
    - `capoint_bar` (`6034`): `[255, 3]` (`v5 + 212, 3`)
  - Bỏ qua đủ 9 ID `U1` + `"dynamic_img_ctx"` ở vòng lặp override bước 7 để tránh kích hoạt trùng sai stage/channel.
- **`U2` (`sub_5E3BD9`, `sub_5DF7C6`)**:
  - `6017 BtMagic` / `6018 BtMagicMarket` lọc theo `magic_gate` (`!is_glob && !ch80 && !ch81 && !ch82 && !ch120`) và stage (`11`, `14` khi `shop_magic_sub_stage_11`, `21` chỉ `6017`).
  - `6017` ẩn `6022 SnowyChamp`, `6023 IamBoss`, `6028 AttendKing`.
  - `6018` ẩn `6006 CouponShop`; ở stage `21` (`magic_market`), `6018` ẩn nên `6006` vẫn hiện.
  - `(ch80 || ch81) && stage != 10`: ẩn Promo Box (`6007..6009/6024/6025`) & `6006`; `6016 Tournament` chỉ hiện khi `ch80` (ẩn khi `ch81`).
  - `ch82`: ẩn Promo Box, `6017`, `6018`, `6006` và tắt `shop`, `market`, `quest`, `myitem`, `profile`, `guild`.
  - `6029 BigEvent`: chỉ hiện ở `stage == 11` khi cả `big_event` và `dynamic_img_ctx` cùng bật (`sub_5DF7C6`).
- **`U3` (`nullsub_1289` / `nullsub_1290` / 0 creator)**:
  - Giữ nguyên `"pos": null` và luôn ẩn cho 5 slot stripped/dead: `confused_fight_alt_6021`, `sea_champion`, `bnb_olympic`, `funfun_binggo`, `slot_3257`.
- **`U4` (`sub_5E3BD9:0x5e4044..0x5e4057` → `sub_4AD22E(0)` index `8`)**:
  - Trong `configure_for_stage()`, tắt mục menu `"guide"` (`Help`) khi `is_hidden_catch_channel_200_sub_8DAF47` hoặc `is_hidden_catch_lobby_strategy` bật.
- **Test (`Client/tests/ui/test_ui_framework.gd`)**:
  - Cập nhật assertion cũ để chỉ kiểm tra 5 slot `U3` stripped/dead (`u3_dead_ids`).
  - Thêm đủ unit test cho 11 case trong `tasks/025_global_bar_u1_u4/cases.json` (`u1_vn_coords_lobby`, `u1_global_v5_zero`, `u2_magic_6017_suppresses_6022_6023_6028`, `u2_magic_6018_hides_coupon_6006`, `u2_magic_stage_21_only_6017`, `u2_magic_stage_14_requires_substage_11`, `u2_big_event_6029_dynamic_ctx`, `u2_ch80_and_ch81_promo_coupon_tournament`, `u2_ch82_disables_and_hides`, `u3_dead_slots_always_hidden`, `u4_menu_help_guide_disabled_on_ch200_or_hidden_catch`).

## Kết quả kiểm tra
- **Kiểm tra tĩnh Python (PASS)**:
  - `Client/data/global_bar_events.json`: parse JSON hợp lệ (`32` event, `12` flag), đủ `9/9` `pos` `U1` khớp `TASK.md`, `5/5` slot `U3` giữ `pos: null`.
  - `Client/view/ui/ca_ctrl_global_bar.gd`: ngoặc cân bằng, `47` `func` / `52` `const` không trùng, `11/11` flag key tồn tại trong JSON (`missing=[]`).
  - `Client/tests/ui/test_ui_framework.gd`: ngoặc cân bằng, `5` `func` không trùng, `9/9` flag key tồn tại trong JSON (`missing=[]`), đã gỡ bỏ assertion `unk_id` cũ và phủ đủ `11/11` case từ `cases.json`.
  - `STAGE_KEY_TO_CPP_ID` khớp đúng: `server=10`, `lobby=11`, `prepare=12`, `shop=14`, `user_market=19`, `lobby_square=20`, `magic_market=21`, `square=22`.
- **Chạy Godot headless**: **Chưa chạy được trong môi trường này** (container không cài `godot` / `godot4`); cần chạy `test_ui_framework.gd` hoặc `start_client.bat` trên máy local để xác nhận runtime.

## ASSETS
| File / Sprite | Trạng thái | Ghi chú |
| --- | --- | --- |
| *(Không thêm asset mới)* | N/A | Task này chỉ cập nhật tọa độ/logic `U1–U4` và giữ nguyên toàn bộ sprite có sẵn. |
