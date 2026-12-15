# CPrepareStage UI Specification (Crazy Arcade / Boom Online)

Nguồn đối chiếu trực tiếp từ decompile C++ gốc (`ca_part1.c`, `ca_part2.c`):
- `CPrepareStage::CPrepareStage` — `sub_6CF82B @0x006CF82B` (`ca_part1.c:L579942-580325`)
- `CPrepareStage::CreateControls` — `sub_6CA170 @0x006CA170` (`ca_part1.c:L576723-577493`)
- `CPrepareStage::OnEnter` — `sub_6CBE14 @0x006CBE14` (`ca_part1.c:L577818-578340`)
- `CPrepareStage::OnDraw` — `sub_6D25C2 @0x006D25C2` (`ca_part1.c:L581772-581902`)
- `CPrepareStage::DrawRoomInfo` — `sub_6C1B9E @0x006C1B9E` (`ca_part1.c:L570647-570852`)
- `CPrepareStage::DrawSlots` — `sub_6CE9B8 @0x006CE9B8` (`ca_part1.c:L579337-579724`)
- `CPrepareStage::DrawSlotStatus` — `sub_6C2E81 @0x006C2E81` (`ca_part1.c:L571411-571546`)
- `CPrepareStage::CreateHeartButtons` — `sub_6C9F86 @0x006C9F86` (`ca_part1.c:L576610-576720`)
- `CPrepareStage::DrawMapInfo` — `sub_6D0E43 @0x006D0E43` (`ca_part1.c:L580981-581769`)
- `CPrepareStage::UpdateTeamButtons` — `sub_6C1063 @0x006C1063` (`ca_part1.c:L570111-570442`)
- `CPrepareStage::UpdateCharCheckOverlays` — `sub_6BFF82 @0x006BFF82` (`ca_part1.c:L569078-569156`)
- `CPrepareStage::GetBackgroundPath` — `sub_6C3C22 @0x006C3C22` (`ca_part1.c:L572147-572213`)
- `CPrepareStage::LoadCharInfoSprite` — `sub_6BF406 @0x006BF406` (`ca_part1.c:L568621-568667`)
- `CPrepareStage::DrawSuperFighterLogo` — `sub_6BE439 @0x006BE439` (`ca_part1.c:L567821-567832`)
- `CPrepareStrategyTutorial` — `sub_6D679F / sub_6D6A76` (`ca_part1.c:L585558-585794`)
- `CCtrlButton` checkbox frame logic — `sub_A7A804` (`ca_part2.c:L476656-476687`)
- Bảng sprite nhân vật — `sub_6528F6 / sub_652952` (`ca_part1.c:L483579-483887`)

---

## 1. Nền Stage (`CPrepareStage::GetBackgroundPath`)

- **L1 — PvP thường / Mặc định:** `Prepare/CAStage1` (không phải `Prepare/CAStage`; `Prepare/CAStage` là overlay dùng trong AI Battle tại `(129, 301)`). (`sub_6C3C22`, `ca_part1.c:L572147-572213`)
- **L2 — Monster / Monster S2 / AI Battle:** `Prepare/CAStageMonster` (`sub_6C3C22`, `ca_part1.c:L572158-572176`)
- **L3 — Ladder:** `Prepare/CAStageLadder1` (`sub_6C3C22`, `ca_part1.c:L572177-572185`)
- **L4 — Practice / Square / Guild:** `Prepare/CAStageSquare1` (`sub_6C3C22`, `ca_part1.c:L572186-572202`)
- **L5 — RPG:** `RPG/CAStagePrepare` (`sub_6C3C22`, `ca_part1.c:L572203-572208`)
- **L6 — Hidden Catch:** `Prepare_HC/CAStageHiddenCatch` (`sub_6C3C22`, `ca_part1.c:L572209-572213`)

---

## 2. Thanh Thông Báo & Thông Tin Phòng

- **L7 — Notice Ticker (`_notice_lbl`):** `(30, 9, 402, 12)` — `sub_67BE81`, `sub_6CBE14` (`ca_part1.c:L578019-578023`).
- **L8 — Số Phòng (`Etc/Room_Num` trên `_fg_overlay` + fallback text `_room_num_lbl`):** `(29, 68)` / RPG `(29, 57)` — `sub_6C1B9E` (`ca_part1.c:L570680-570715`).
- **L9 — Tên Phòng (`_room_title_lbl`):** `(77, 68)` / RPG `(77, 57)`, chữ trắng viền xanh `RGB(0, 92, 164)` — `sub_6C1B9E` (`ca_part1.c:L570720-570758`).
- **L10 — Icon trạng thái phòng (`_room_icon_lock`, `_room_icon_mode`, `_room_icon_team`):** `Prepare/PRE_Img` frames `13` (khóa tại `(277, 61)` / RPG `(653, 50)`), `16` (mode tại `(300, 61)`), `18` (team/speed tại `(323, 61)`) — `sub_6C1B9E` (`ca_part1.c:L570760-570848`).
- **L11 — Nút RoomInfo (`_btn_roominfo`, ID `3003`):** `Prepare/PRE_Bt_Roominfo` tại `(344, 61)` / RPG `RPG/RPG_Pre_Bt_Roominfo` tại `(674, 49)`, `MODE_CA_PUSH`, hover `Bt_r_Default`, click `Bt_c_Pop` (sound 23) — `sub_6CA170` (`ca_part1.c:L577091-577124`).

---

## 3. Ô Người Chơi (`CASlotViewerView`, ID `3400..3407`)

- **L12 — Toạ độ 8 layout slot (`_slot_views[0..7]`):** `sub_6CF82B` (`ca_part1.c:L580102-580230`):
  - PvP 8 slot: `(27/133/239/345, 94)` & `(27/133/239/345, 239)`
  - Monster 4 slot / HC 4 slot: `(27/133/239/345, 113)`
  - AI Battle 8 slot: `(27/133/239/345, 113)` & `(27/133/239/345, 239)`
  - RPG 4 slot: `(39/228/417/606, 116)`
  - Ladder 3 slot: `(54/186/318, 113)`
  - Practice / Square 2 slot: `(54/318, 113)`
  - HC Single 1 slot: `(54, 113)`
- **L13 — Nút Đóng/Mở Slot (`_toggle_btn`, ID `3400+i`):** đặt tại đúng `(0, 0)` bên trong slot (không dịch sang phải), gắn `Prepare/PRE_Bt_Slot-Open` / `PRE_Bt_Slot-Close` (và biến thể RPG / AI Battle), `MODE_CA_PUSH`, hover `Bt_r_Default`, click `Bt_c_Pop` — `sub_6CA170` (`ca_part1.c:L576955-576992`).
- **L14 — Khung Team, Nickname, Trạng Thái Slot:** `sub_6CE9B8` (`ca_part1.c:L579337-579724`) & `sub_6C2E81` (`ca_part1.c:L571411-571546`):
  - Biểu tượng team: `Prepare/PRE_Img` frame `12` cắt theo chỉ số team tại `(12, 94)`.
  - Tên nhân vật căn giữa 86px tại `(6, 107)` (RPG: `Lv.X` + tên phía trên).
  - Thanh trạng thái `Prepare/PRE_Img` frames `0/1/2/3` tại `(2, 122)` (RPG: `RPG/RPG_Pre_Img` tại `(0, 151)`).
- **L15 — Nút Heart (`_heart_btn`, ID `3600+i`):** `Prepare/HeartPoint` tại `(3, 123)`, `MODE_CA_PUSH`, hover `Bt_r_Default`, ẩn mặc định — `sub_6C9F86` (`ca_part1.c:L576610-576720`).
- **L16 — Nút Tăng/Giảm cấp AI Practice (`_btn_lv_up` ID `4008+i`, `_btn_lv_down` ID `4000+i`):** `PraticePrepare/LevelUp` và `LevelDown` (`+44px` Y), `MODE_CA_PUSH`, chỉ hiện trên slot AI ở chế độ Practice — `sub_6D6A76` (`ca_part1.c:L585690-585794`).

---

## 4. Chọn Nhân Vật & Chọn Đội

- **L17 — Thẻ Thông Tin Nhân Vật (`_char_info_img`):** `Etc/ChaInfo_CharaXX` / `Etc/ChaInfo_Random` tại `(490, 22)` — `sub_6BF406` (`ca_part1.c:L568621-568667`), `sub_6D25C2` (`ca_part1.c:L581804`).
- **L18 — Lưới 10 Nhân Vật (`_char_btns[0..9]`, ID `3100..3109`) + Random (`_char_rand_btn`, ID `3200`):**
  - 10 ô `72x47` tại `(487/559/631/703, 113/160/207)` và Random tại `(631, 207)` — `sub_6CF82B` (`ca_part1.c:L580236-580317`).
  - Sprite: `Shop/S_SelChara00..07, 14, 15` (fallback `Etc/SelCharaXX`), Random `Prepare/S_SelRand` / `PRE_SelCharRand` (`sub_6528F6`, `ca_part1.c:L483579-483887`).
  - `MODE_CA_RADIO_TAB` + `hover_hold_last_frame = true` (`sub_A7A177(1)`), hover `Bt_r_Default`, click `Bt_c_Pop`.
- **L19 — Dấu Check Nhân Vật (`_char_check_1p/2p/both`, ID `3050..3052`):** `Prepare/PRE_Img` frames `4, 5, 6` tại `(cell_x + 43, cell_y - 8)` — `sub_6BFF82` (`ca_part1.c:L569078-569156`).
- **L20 — Thanh Chọn Đội 8/4 (`_team_btns_8`, ID `3300..3307`; `_team_btns_4`, ID `3350..3353`):**
  - 8 đội `Prepare/PRE_SelTeam-Basic00..07` (HC ghi đè 6/7) tại `(487 + i*36, 294)`.
  - 4 đội `Prepare/PRE_SelTeam-4_00..03` (HC ghi đè 1) tại `(487 + i*72, 294)`.
  - `MODE_CA_RADIO_TAB`, hover `Bt_r_Default`, click `Bt_c_Pop` — `sub_6CA170` (`ca_part1.c:L576993-577060`), `sub_6C1063` (`ca_part1.c:L570351-570438`).
- **L21 — Dấu Check Đội (`_team_check_1p/2p/both`, ID `3053..3055`):** `Prepare/PRE_Img` frames `7, 8, 9` lệch `(+16, -9)` (8 đội) hoặc `(+37, -10)` (4 đội) — `sub_6C1063` (`ca_part1.c:L570361-570437`).

---

## 5. Bản Đồ, Bắt Đầu & Tự Sẵn Sàng

- **L22 — Ảnh Xem Trước Map (`_map_preview_img`):** `(489, 349, 148, 128)` / RPG `(477, 342)` — `sub_6D0E43` (`ca_part1.c:L581415-581520`).
- **L23 — Chữ Thông Tin Map (`_map_name_lbl`, `_map_max_lbl`, `_map_lv_lbl`, `_map_diff_lbl`) + Sao Độ Khó (`PRE_Img` frame 11 trên `_fg_overlay`):**
  - Tên map căn giữa tại `(707, 350)` (`RGB(15, 255, 245)` viền `RGB(2, 82, 164)`).
  - `Max` `(647, 369)`, `Lv` `(647, 388)`, `Diff` `(647, 407)` + biểu tượng sao tại `(690 + 16*i, 405)` — `sub_6D0E43` (`ca_part1.c:L581530-581768`).
- **L24 — Nút Chọn Map (`_btn_map`, ID `3002`):** `Prepare/PRE_Bt_Selectmap` tại `(646, 428)` / RPG `RPG/RPG_Pre_Bt_Selectmap` tại `(636, 421)`, `MODE_CA_PUSH`, hover `Bt_r_Default`, click `Bt_c_Pop` — `sub_6CA170` (`ca_part1.c:L577061-577090`).
- **L25 — Nút Bắt Đầu / Sẵn Sàng (`_btn_start`, ID `3500`):** `Prepare/PRE_Bt_Start` / `PRE_Bt_Ready` (và biến thể RPG / HC) tại `(512, 494)` / RPG `(500, 485)`, `MODE_CA_PUSH`, hover `Bt_r_Default`, click `Bt_c_GameStart` (chủ phòng, sound 19) / `Bt_c_Pop` — `sub_6CA170` (`ca_part1.c:L576868-576905`).
- **L26 — Hộp Kiểm Tự Sẵn Sàng (`_chk_autoready`, ID `3617`):** `Prepare/PRE_Bt_CheckBox` tại `(719, 525)` / RPG `RPG/RPG_Pre_Bt_CheckBox` tại `(708, 516)`, không chữ tự bịa, checkbox frame mapping chuẩn `sub_A7A804` (`ca_part2.c:L476656-476687`), hover `Bt_r_Default`, click `Bt_c_CheckBox` — `sub_6CA170` (`ca_part1.c:L576906-576938`).

---

## 6. Khung Chat, Overlay Chế Độ & Thanh Global

- **L27 — Khung Chat (`_chat_view`, `_chat_scroll`, `_chat_edit`) & Nút Loa (`_btn_speaker`):** `sub_6CBE14` (`ca_part1.c:L577897-578030`):
  - PvP 8 slot: Msg `(28, 396, 391, 116)`, Scroll `(425, 393, 19, 120)`, Edit `(145, 526, 245, 16)`.
  - Monster / AI Battle: Msg `(28, 286, 392, 229)`, Scroll `(425, 285, 19, 228)`.
  - Practice / Ladder / Square / HC: Msg `(28, 288, 388, 227)`, Scroll `(425, 285, 19, 228)`, Edit `(142, 526, 248, 16)`.
  - RPG: Msg `(28, 306, 392, 213)`, Scroll `(425, 301, 19, 212)`.
  - Nút Loa `Etc/BtSpeaker_Speaker` tại `(398, 520)`, `MODE_CA_PUSH`, hover `Bt_r_Default`, click `Bt_c_Pop`.
- **L28 — Overlay Đặc Thù Chế Độ:**
  - `_ai_stage_overlay`: `Prepare/CAStage` tại `(129, 301)` (`sub_6D25C2`, `ca_part1.c:L581886`).
  - `_practice_banner_img`: `PraticePrepare` tại `(26, 58)` (`sub_6D679F`, `ca_part1.c:L585679`).
  - `_sf_chara_img`: `(629, 259)` & `_sf_logo_img`: `(592, 439)` (`sub_6BE439`, `ca_part1.c:L567821-567832`).
  - `_hc_level_img`: `(487, 294)` (`CHiddenCatchPrepareStage`).
- **L29 — Thanh Điều Hướng Dưới (`_global_bar`, `CACtrlGlobalBar`):** `(0, 566, 800, 34)` (`CGlobalButtonDlg`, `dword_E30CD8`, `ca_part1.c:sub_5E50CD`).
