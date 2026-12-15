# CSelectServerStage UI & Asset Specification

> Ground-truth port specification extracted directly from `ca_part2.c` (`CSelectServerStage`, `CCtrlTabExt`, `CCtrlButton`, `CCtrlButtonWithNumber`, `CWaitForConnSvrDlg`, `CFailedToConnSvrDlg`).

## 1. Button Frame Mapping (`CCtrlButton::UpdateFrame`)
- **S1.1 Push Button (`(flags & 0xD0) == 0`)**: `0=Idle`, `1=Pressed`, `2=Disabled`, `3..N-1=Hover` (`sub_A7A804 @0x00A7A804`, `ca_part2.c:476440-476560`).
- **S1.2 Radio / Tab / Page Button (`(flags & 0x40) != 0`)**: `0=Idle`, `1=Pressed`, `2=Disabled`, `3=Selected (state=4)`, `4..N-1=Hover` (`sub_A7A804 @0x00A7A804`, `ca_part2.c:476561-476640`). With `sub_A854D6(1)` (`ca_part2.c:11777`), hover animates `4..N-1` and holds last frame.
- **S1.3 Toggle / Banner Page Button (`(flags & 0x10) != 0`)**: `0=Idle`, `1=Pressed`, `2=SelPressed`, `3=Selected (state=4)`, `4=Disabled` (`sub_A7A804 @0x00A7A804`, `ca_part2.c:476641-476688`).
- **S1.4 Unstretched Native Drawing**: `CCtrlButton::OnDraw` (`sub_A7ADEF @0x00A7ADEF`, `ca_part2.c:476836-476961`) draws frame `this[82]` at `(btn.x, btn.y) + frame_offset` with native texture dimensions (no stretching into hitbox).

## 2. Stage Background & Mode Switcher (Renew Only)
- **S2.1 Stage Background**: `SelectServerStage/CAStage_Renew` (Renew) or `SelectServerStage/CAStage` (Classic) (`sub_8555F3 @0x008555F3`, `ca_part2.c:9378-9385`).
- **S2.2 Mode Left/Right Arrows (`3001`, `3002`)**: `SelectServerStage/CH_bt_GameModeSelectLeftArrow` at `(249, 43)` and `SelectServerStage/CH_bt_GameModeSelectRightArrow` at `(472, 43)`, push style (`sub_858AB4 @0x00858AB4`, `ca_part2.c:11898-11931`).
- **S2.3 Mode Center Banner**: `SelectServerStage/CH_GameMode_{Blur,Poping,Normal}_{CA,HC}` sequence at `(249, 0)` (`sub_859747 @0x00859747`, `ca_part2.c:12242-12295`; `sub_856010 @0x00856010`, `ca_part2.c:9907`).
- **S2.4 Mode Side Cards (`3003`, `3004`)**: at `(135, 0)` and `(548, 0)` — draws animated `CH_GameMode_Back_{CA,HC}` when unhovered (`sub_A7A169 != 0`) and `CH_GameMode_BackBtn_{CA,HC}` when hovered (`sub_856010 @0x00856010`, `ca_part2.c:9908-9951`; `sub_858AB4`, `ca_part2.c:11937-11981`).
- **S2.5 Mode Logo**: `SelectServerStage/CH_Logo_{CA,HC}` at `(11, 102)` drawn last on top (`sub_856010 @0x00856010`, `ca_part2.c:10087-10092`).

## 3. Category Tabs (`CCtrlTabExt`), `CH_ChBar`, Balloon & New Tooltip
- **S3.1 Tab Container (`900`)**: `(401, 122, 388, 102)` Renew / `(401, 63, 388, 102)` Classic; `sub_A84E05(71, 33)` + `sub_A84E26(77, 25)` + `sub_A854D6(1)` (`sub_858AB4 @0x00858AB4`, `ca_part2.c:11753-11777`).
- **S3.2 Tab Items (`1000..1004`, `CH_Tab_{Novice,Free,Ladder,Special,Event}`)**: flags `|= 0x40` (`sub_857C23 @0x00857C23`, `ca_part2.c:11138-11156`). Selected tab `sel` expands to `(401 + 71*sel, tab_y, 104, 102)` with `state=4` -> frame `3` (`sub_A84E68 @0x00A84E68`, `ca_part2.c:485879-485932`); tabs `i < sel` sit at `(401 + 71*i, tab_y, 71, 102)`; tabs `i > sel` shift right by `+33px` to `(401 + 33 + 71*i, tab_y, 71, 102)` (`sub_A84FDC @0x00A84FDC`, `ca_part2.c:485935-485994`). In HC mode (`this[6460] == 1`), only tab `1` (`Free`) is enabled (`sub_8585B8 @0x008585B8`, `ca_part2.c:11518-11523`). Clicking already-selected tab is ignored (`sub_859233 @0x00859233`, `ca_part2.c:12038`).
- **S3.3 Classic Tab Balloon**: `SelectServer/ChannelBalloon{Key}` at `(366 + 71*active_tab, 25)` drawn **only in Classic mode** (`if (sub_40176C())`, `sub_856010 @0x00856010`, `ca_part2.c:9974-9982`).
- **S3.4 Channel Explain Bar & Text**: `SelectServerStage/CH_ChBar_{Key}` at `(401, 224)` Renew / `(401, 165)` Classic drawn after tabs; explain text at `(420, chbar_y + 12)` in exact per-tab RGB (`(144,48,0)`, `(138,0,0)`, `(80,0,114)`, `(138,0,46)`, `(6,91,0)`) (`sub_857C23`, `ca_part2.c:11164-11203`; `sub_856010`, `ca_part2.c:9988-10002`).
- **S3.5 Ladder New Tooltip**: `SelectServerStage/Tab_Img_NewTooltip` (`SelectServer/TabNewTooltip`) drawn in Renew when `active_tab != 2` at `(tab2_x + 19, chbar_y + 6)` where `tab2_x` is dynamic via `sub_A85577(&v36, 2)` (`sub_856010`, `ca_part2.c:10008-10016`).

## 4. Channel Slots, Pagination & Notice Banner
- **S4.1 Channel Slots (`1500..1509`)**: 8 slots (Renew, `y = 278`) / 10 slots (Classic, `y = 218`), `x = 428 / 595`, `row_step = 56`, sprites `CH_Bt_Channel` / `RPG_CH_Bt_Channel` (push style) (`sub_858AB4`, `ca_part2.c:11851-11895`).
- **S4.2 Channel Slot Overlays**: `CH_Img_LobbySquare` at `(base_x + 125, base_y + 11)` (Renew), channel name at `(base_x + 17, base_y + 18)`, 6-segment `CH_Bar_User` / `RPG_CH_Bar_User` at `(base_x + 18 + 22*seg, base_y + 34)` (frames `0..5` normal / `6..11` full), `CH_Img_New` at `(base_x - 4, base_y - 2)`, `Tutorial/CH_RecommendToolTip` at `(166*col + 428, 56*row + 208)` with 166-tick alpha fade (`sub_854E1D @0x00854E1D`, `ca_part2.c:9068-9106`; `sub_855632 @0x00855632`, `ca_part2.c:9388-9433`).
- **S4.3 Pagination (`0`, `1`, `2500..2504`)**: `CH_Bt_Left` at `(490, 516/508)`, `CH_Bt_Right` at `(676, 516/508)` (push style); 5x `CH_Bt_ChNum` at `(521 + 30*i, 519/511)` with `flags |= 0x40` (selected = frame `3`) and `CH_NuBg` digits at `(+8, +3)` with `12x10` cell (`sub_858AB4`, `ca_part2.c:11778-11850`; `sub_A7B474 @0x00A7B474`, `ca_part2.c:477056-477083`).
- **S4.4 Notice Banner & Page Buttons (`3000+`)**: Banner bitmap at `(26, 164/118)` (`sub_854B68 @0x00854B68`, `ca_part2.c:8860-8868`); `CH_Bt_BaNum01..09` centered around `x = 206`, `y = 523/478`, `27px` step, `flags |= 0x10` (selected = frame `3`), hidden when count <= 1 (`sub_857EE1 @0x00857EE1`, `ca_part2.c:11255-11310`; `sub_854C4D @0x00854C4D`, `ca_part2.c:8913-8938`).

## 5. Dialog Overlays & Global Bar
- **S5.1 `CWaitForConnSvrDlg`**: `CH_Loading_Dlg` backdrop, `CH_Loading_Msg` at `(108, 62)`, 6-frame `CH_Loading_Signal` at `(113, 107)` at `200ms/frame` (`v3 / 200 % 6`), `CCtrlMsgView` (`1235`) at `(102, 147, 130, 30)` in `RGB(0,76,161)` (`sub_859EA9 @0x00859EA9`, `sub_859F12`, `sub_859FA4`, `ca_part2.c:12591-12732`).
- **S5.2 `CFailedToConnSvrDlg`**: `CH_Loading_Failed` backdrop, `CCtrlMsgView` (`1236`) at `(55, 130, 220, 30)` in `RGB(0,76,161)`, Close button (`1237`) at `(109, 189)` using `SelectServerStage/CH_Loading_Bt_Move` (`sub_854623 @0x00854623`, `sub_8546E1 @0x008546E1`, `ca_part2.c:8565-8690`).
- **S5.3 `CGlobalButtonDlg`**: Shared 800x34 bar at `(0, 566)` with 9 core push buttons (`sub_5E50CD`, `sub_5E3BD9`).
