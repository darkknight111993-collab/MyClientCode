# Ma Trận Reverse-Engineering: Global UI Components (Code C Gốc vs. Godot `Client/view/ui` & `Client/sim/ui`)

> **Nguồn đối chiếu:** `ca_part1.c`, `ca_part2.c`, `func_index.json`, `Client/view/ui/*.gd`, `Client/sim/ui/*.gd`.
> **Nguyên tắc:** Không tự suy diễn. Mọi tên lớp, cây kế thừa, địa chỉ `ctor`/`dtor`, vị trí dòng mã và danh sách nơi gọi (`xref`) đều trích trực tiếp từ `ca_part1.c` / `ca_part2.c`. Các khái niệm **không tồn tại thành component dùng chung** trong binary C (như `Paginator`, `CCtrlListBox`, `CCtrlComboBox`, `CSubMenu`) được ghi rõ là **`không có class chung trong C`** cùng bằng chứng lắp tay thực tế.

---

## 1. Cây Kế Thừa Thực Tế Của Thư Viện UI Gốc Trong Code C

```text
CNamedObject (sub_A67A40)
 └── CWnd (sub_A71F01 / sub_A71607)
      ├── CLoadingDlg (sub_4C83A2)                                <-- Màn hình loading (CLobbyStage, CPrepareStage, CHiddenCatch*)
      ├── CConfusedFightLoading (sub_6BD92E / sub_6BD764)         <-- Loading Loạn chiến (CPrepareStage; chiếm Active qua CWindowMan::sub_A789C9)
      ├── CDialogWnd (sub_A704A1 / sub_A70B28) [+ ICtrlEventHandler]
      │    ├── CMainWnd (sub_8F9800 / sub_8F8A4E) [+ TSingleton]  <-- Root window toàn client; giữ CStage* đang chạy & ủy quyền modal-first
      │    ├── CStage (sub_6A92FB / sub_6A588F)                   <-- Base toàn bộ màn stage (Login/Chat/Credit...)
      │    ├── CLoadingDlgEx (sub_520CDC / sub_520C6D)            <-- Loading modal của CHiddenCatchSinglePrepareStage
      │    ├── CMoveAreaLoadingDlg (sub_4C1183 / sub_4C1233)      <-- Loading chuyển khu vực của CLobbySquareStage
      │    ├── CNoticeDlg (sub_5F9C57, vftable off_C3CD24)        <-- Popup thông báo OK/Cancel dùng chung
      │    │    ├── CStringDlg (sub_636DE2)                       <-- Popup nhập chuỗi dùng chung
      │    │    └── (CAskBanPlayerDialog, CAskChatIgnoreDlg, CShopTypeDlg, ...)
      │    ├── CNoticeDlgImgBack (sub_5FB59C), CNoticeDlgWithoutButton (sub_5FEA40), CTimerNoticeDlg (sub_5FA119)
      │    ├── CNumberEnterDlg (sub_8471DD)                       <-- Popup nhập số (CLucciEnterDlg, CQuantityEnterDlg)
      │    ├── CLayerPopupDlg (sub_5E77EC / sub_5E78F6)           <-- Popup phân lớp dùng chung
      │    ├── COneClickBaseDlg (sub_9687D4)                      <-- Base dialog 1-click (Confirm/Select)
      │    ├── CSelectUserDlg (sub_606320)                        <-- Popup chọn người chơi dùng chung (16 xrefs)
      │    ├── CWebWnd (sub_A85B1C) / CWebDlg (sub_A861A2)        <-- Cửa sổ/dialog nhúng web (nhúng CWebControl)
      │    ├── CDropDownListDlg (sub_518CC0 / sub_518D3E)
      │    │    └── CScrollDropDownListDlg (sub_518DA1 / sub_518DFA) [nhúng CCtrlPosition]
      │    └── Dialog & popup riêng từng màn hình (CGlobalButtonDlg, CGlobalButtonMenuDlg,
      │         CGuildPopUpMenuDlg, CSquareSelfMenuDlg, CSquareOtherMenuDlg, CSelectServerDlg, ...)
      └── CScrollViewWnd (sub_A7ECCC / sub_A7EB15)
           ├── CViewWnd (sub_A81611 / sub_A81520) [+ ICtrlEventHandler]
           │    ├── CSlotWndViewer (sub_94416B)                   <-- Base khung lưới slot (cha của CInvenItemView)
           │    ├── CQuestAttachWnd (sub_4EE062)                  <-- Base panel gắn kèm (CAutoMatchingWnd, COlympic*Wnd)
           │    ├── CBnbNaviWnd (sub_4BBFC5) / CNaviContentListWnd (sub_4BB439)
           │    └── View container từng màn hình (CMyPageWnd, CUserPageWnd, ...) [nhiều view gắn kèm mixin CWndSubclass]
           └── CCtrlWnd (sub_A7278E / sub_A72294)
                ├── CCtrlButton (sub_A7BFDD / sub_A7BF1C)
                │    ├── CCtrlButton2 (sub_51CF17)
                │    ├── CCtrlButtonWithImage (sub_A7C16B / sub_A7BFD2)
                │    └── CCtrlButtonWithText (sub_A7C10E / sub_A7BF7F)
                ├── CCtrlStaticText (sub_A7454B / sub_A7458D)
                ├── CCtrlImage (sub_A802EC / sub_A80346)
                ├── CRadioButton (sub_A73078)
                ├── CCtrlPosition (sub_A7295C / sub_A7244B)       <-- Scrollbar / Slider dùng chung
                │    └── CCtrlBar (sub_5DAC39)                    <-- Thanh kéo trong CGameOptionDlg
                ├── CCtrlMsgView (sub_A7CDCC / sub_A7CE4E)        <-- Khung danh sách dòng text/chat (nhúng CCtrlPosition)
                │    └── CBnbNaviContentCtrl (sub_4B93AE)         <-- Item điều hướng thông báo (7 lớp con *NaviContent)
                ├── CCtrlEditORG / CCtrlEditIME / CCtrlMultiEdit* / CCtrlTempChatEdit*
                └── CCtrlInner (sub_A8E99E / sub_A8EB16) [+ ICtrlEventHandler]
                     ├── CCtrlTab (sub_A84D6F / sub_A84D8B)
                     └── CCtrlTabExt (sub_A84DA0 / sub_A84DE9)

Helper & Mixin độc lập (không kế thừa CWnd):
 ├── CButtonList (sub_907796 / sub_907536)
 │    └── CTabList (sub_9077FD / sub_907589)                      <-- Nhóm nút tab dùng chung
 ├── CButtonWithTextList (sub_907848 / sub_907670)
 │    └── CTabWithTextList (sub_9078AF / sub_9076E5)              <-- Nhóm nút tab/sub-tab có chữ dùng chung
 ├── CRadioButtonGroup (sub_A76B66 / sub_A760A8)
 ├── CCtrletTooltip (sub_A75F0D / sub_A75F93)
 ├── CWndSubclass (ca_part1.c:446029–446467)                      <-- Mixin/hook gắn cùng CViewWnd
 ├── CAdminMsgViewBase / ORG / IME (ca_part2.c:482113–482433)     <-- Khung tin nhắn hệ thống/GM
 ├── CWindowMan (sub_A78F6E / sub_A78E7B) [TSingleton]
 └── CUIConfig (sub_963AC5 / sub_963ED2)
```

---

## 2. Ma Trận Đầy Đủ Global UI Components Trong Code C vs. Godot

### 2.1. Khung Cửa Sổ, Quản Lý & Control Nguyên Tử (`CCtrlWnd`)

| Nhóm | Class C gốc | Ctor / Dtor (File:Lines) | Vai trò thực tế trong C++ | Đối ứng Godot (`Client/`) | Trạng thái port thực tế |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **Window Base** | `CWnd` | `sub_A71F01` (`ca_part2.c:467955`) / `sub_A71607` (`467308`) | Cửa sổ nền gốc của toàn bộ UI | `view/ui/ca_wnd_view.gd` (`CAWndView`) | **Đã port** (khớp khái niệm) |
| **Dialog Base** | `CDialogWnd` | `sub_A704A1` (`ca_part2.c:466137`) / `sub_A70B28` (`466480`) | Base cho mọi dialog/popup (`CWnd` + `ICtrlEventHandler`); điều khiển vòng đời modal `DoModal` (`sub_A707F2`), dim backdrop `fx/Etc/Dlg_Opacity` (`sub_A705CC`, opacity `51`), ESC/cancel (`sub_A706E5` + `sub_A39570`), drag & click-to-front (`sub_A709EE`) | `view/ui/ca_wnd_view.gd`, `sim/ui/ui_dialog.gd` | **Đã port** *(chưa nối trọn bộ vòng đời `DoModal`/focus restore vào `CAWindowManagerView`)* |
| **Scroll / View Base** | `CScrollViewWnd` | `sub_A7ECCC` (`ca_part2.c:480124`) / `sub_A7EB15` (`480040`) | Base của cả `CViewWnd` lẫn `CCtrlWnd`; đồng thời là khung cuộn item tùy biến (`IScrollViewItem`; kích thước cell đọc động từ sprite, virtual size `cols*cell_w × rows*cell_h`) | `view/ui/ca_scroll_view_wnd.gd` (`CAScrollViewWnd`) | **Đã port** |
| **View Base** | `CViewWnd` | `sub_A81611` (`ca_part2.c:482586`) / `sub_A81520` (`482443`) | Base cho view container (`CMyPageWnd`, `CUserPageWnd`, `CInvenItemView`, ...) | `view/ui/ca_wnd_view.gd` | **Đã port** |
| **Control Base** | `CCtrlWnd` | `sub_A7278E` (`ca_part2.c:468658`) / `sub_A72294` (`468142`) | Base cho mọi UI control (`CScrollViewWnd` subclass) | `view/ui/ca_wnd_view.gd` | **Đã port** |
| **Inner Container** | `CCtrlInner` | `sub_A8E99E` (`ca_part2.c:494404`) / `sub_A8EB16` (`494485`) | Control chứa tập control con + `ICtrlEventHandler` (cha của `CCtrlTab` / `CCtrlTabExt`) | `view/ui/ca_ctrl_inner.gd` (`CACtrlInner`) | **Đã port** |
| **Window Manager** | `CWindowMan` | `sub_A78F6E` (`ca_part2.c:474615`) / `sub_A78E7B` (`474562`) | Singleton (`dword_E60810`) giữ root `CMainWnd*` (`this[19]`), modal override (`this[4]`), danh sách Z-order modal (`this[5..6]`), active/focus/hover/wheel (`this[8..11]`), bản đồ ID→`CWnd*` (`this[20..22]`), điều phối chuột/phím/ESC/render tập trung | `sim/system/window_man.gd`, `view/ui/ca_window_manager_view.gd` | **Đã port (nâng cấp đủ stack/focus/dim `Etc/Dlg_Opacity`/ESC top-only/loading layer)** *(di chuyển caller từ `StageFlowUI`/`MetaOverlayUI` tùy chọn)* |
| **UI Config** | `CUIConfig` | `sub_963AC5` (`ca_part2.c:239038`) / `sub_963ED2` (`239287`) | Cấu hình UI toàn cục | `view/ui/ca_ui_config_view.gd`, `sim/ui/ui_config.gd` | **Đã port** |
| **Tooltip** | `CCtrletTooltip` | `sub_A75F0D` (`ca_part2.c:471579`) / `sub_A75F93` (`471620`) | Tooltip gắn trong `CCtrlButton` (`this + 384`) và các control | `view/ui/ca_ctrl_tooltip.gd` | **Đã port** |
| **Button** | `CCtrlButton`, `CCtrlButton2`, `CCtrlButtonWithImage`, `CCtrlButtonWithText` | `sub_A7BFDD` (`477606`), `sub_51CF17` (`ca_part1.c:234644`), `sub_A7C16B` (`477668`), `sub_A7C10E` (`477656`) | Nút 4 trạng thái (và cả checkbox kiểu toggle), nút kèm ảnh/chữ | `view/ui/ca_ctrl_button.gd`, `view/ui/ca_ctrl_toggle.gd`, `sim/ui/ui_button.gd`, `sim/ui/ui_check_box.gd` | **Đã port** *(lưu ý: C không có `CCtrlCheckBox` riêng)* |
| **Button Group** | `CButtonList`, `CButtonWithTextList` | `sub_907796`/`sub_907536` (`ca_part2.c:160491`), `sub_907848`/`sub_907670` (`160557`) | Quản lý danh sách nút chung (`CSlotList`, `CSlotListMain`, `CItemWnd`, cha của `CTabList`/`CTabWithTextList`) | `view/ui/ca_button_list.gd`, `view/ui/ca_button_with_text_list.gd` | **Đã port** |
| **Radio** | `CRadioButton`, `CRadioButtonGroup` | `sub_A73078` (`ca_part2.c:468993`), `sub_A76B66`/`sub_A760A8` (`472295`/`471712`) | Nút chọn đơn + nhóm chọn độc quyền (caller thực tế trong binary: `CHiddenCatchPrepareStage`) | `view/ui/ca_radio_button_group.gd` (`CARadioButtonGroup`), `view/ui/ca_ctrl_toggle.gd`, `sim/ui/ui_radio_button.gd` | **Đã port** |
| **Label / Image** | `CCtrlStaticText`, `CCtrlImage` | `sub_A7454B` (`ca_part2.c:469957`), `sub_A802EC` (`481491`) | Nhãn văn bản tĩnh và ảnh/sprite control | `view/ui/ca_ctrl_label.gd`, `view/ui/ca_ctrl_image.gd` | **Đã port** |
| **Scrollbar / Slider** | `CCtrlPosition`, `CCtrlBar` | `sub_A7295C`/`sub_A7244B` (`ca_part2.c:468743–469836`), `sub_5DAC39` (`ca_part1.c:393682`) | `CCtrlPosition` là scrollbar/slider dùng chung (`Etc/VScroll_*`, `Etc/HScroll_BtLeft/BtRight/Ball`); `CCtrlBar` là thanh kéo trong `CGameOptionDlg` | `view/ui/ca_ctrl_position.gd` (`CACtrlPosition`), `view/ui/ca_ctrl_bar_slider.gd`, `view/ui/ca_ctrl_scroll_bar.gd` | **Đã port** |
| **Text Input** | `CCtrlEdit*`, `CCtrlMultiEdit*`, `CCtrlTempChatEdit*` | `ca_part2.c:128880–128999`, `488521–496308` | Ô nhập 1 dòng, nhiều dòng, chat (factory ORG / IME / J) | `view/ui/ca_ctrl_edit.gd`, `view/ui/ca_ctrl_multi_edit.gd`, `view/ui/ca_ctrl_chat_edit.gd` | **Đã port** |
| **Message List** | `CCtrlMsgView` | `sub_A7CDCC`/`sub_A7CE4E` (`ca_part2.c:478468`) | Danh sách dòng text/chat có cuộn (nhúng `CCtrlPosition`) | `view/ui/ca_ctrl_msg_view.gd` | **Đã port** |
| **Dropdown List** | `CDropDownListDlg`, `CScrollDropDownListDlg`, `IDropDownListItem` | `sub_518CC0`/`sub_518D3E` (`ca_part1.c:230209–230931`), `sub_518DA1`/`sub_518DFA` | Danh sách thả xuống đa hình (`GetHeight` theo item, list bắt đầu `Y=2`, scrollbar `(241,5)`, wheel `-delta/120`) | `view/ui/ca_drop_down_list_dlg.gd`, `view/ui/ca_scroll_drop_down_list_dlg.gd` | **Đã port** |
| **Tab & Sub-tab** | `CCtrlTab`, `CCtrlTabExt`, `CTabList`, `CTabWithTextList`, `CGradeIconTab` | `sub_A84D6F` (`485798`), `sub_A84DA0` (`485817`), `sub_9077FD` (`160651`), `sub_9078AF` (`160691`), `sub_904DEA` (`157472–157813`) | Bộ component tab & sub-tab dùng chung; `CGradeIconTab` là badge thụ động (alpha `127`, icon offset `(-3,6)`) | `view/ui/ca_ctrl_tab.gd`, `view/ui/ca_tab_list.gd`, `view/ui/ca_tab_with_text_list.gd`, `view/ui/ca_grade_icon_tab.gd`, `sim/meta/avatar/grade_icon_tab.gd` | **Đã port** |

### 2.2. Dialog, View, Stage, Mixin & Helper Dùng Chung Dưới `CWnd`

| Nhóm | Class C gốc | Kế thừa | Ctor / Dtor (File:Lines) | Vai trò & Mức tái sử dụng trong C++ | Đối ứng Godot hiện tại (`Client/`) | Trạng thái port thực tế |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| **Main Root / Stage Orchestrator** | `CMainWnd` | `CDialogWnd + TSingleton` | `sub_8F9800` (`ca_part2.c:147376`) / `sub_8F8A4E` (`146690`) | Root window toàn client (`dword_E60838`), đăng ký vào `CWindowMan::this[19]` (`sub_A78466`); quản lý vòng đời & chuyển đổi `CStage*` (`this[53]`, getter `sub_8F88C5`, chuyển stage `sub_8F8EEC` với đầy đủ bảng 12 stage ID `1/3/10/11/12/13/14/16/17/19/20/21` + `23` giải mã từ `0x8F8FE3..0x8F92E6`), nhúng `CCommandQueue` (`this[56]`, `sub_941D4E`), ủy quyền modal-first qua `CWindowMan::sub_A78462` và điều phối gói tin (`sub_8F995D`/`sub_8F939A`) | `view/ui/ca_main_wnd.gd` (`CAMainWnd`) | **Đã port** |
| **Stage Base** | `CStage` | `CDialogWnd` | `sub_6A92FB` (`ca_part1.c:551318`) / `sub_6A588F` (`548647`) | Base cho toàn bộ màn hình stage (`CLoginStage`, `CLoginStageChina`, `CChatStage`, `CCreditStage`) | `view/stage/ca_stage_base_view.gd` | **Đã port** |
| **Loading** | `CLoadingDlg` | `CWnd` | `sub_4C83A2` (`ca_part1.c:164358–164492`) | Màn hình loading dùng chung (`Ladder_loading` `+(110,48)`, 0..8 `Ladder_loadingBar` `+(129+14*i,90)`, `step_ms = duration >> 3`, HiddenCatch `5000ms`, Ladder `10400ms`; nhúng trong `CLobbyStage`, `CPrepareStage`, `CHiddenCatch*`) | `view/ui/ca_loading_dlg.gd` (`CALoadingDlg`) | **Đã port** |
| **Loading (HC Single)** | `CLoadingDlgEx` | `CDialogWnd` | `sub_520CDC` (`ca_part1.c:237890`) / `sub_520C6D` (`237869`) | Loading modal của `CHiddenCatchSinglePrepareStage` (`sub_4B320A`), dùng `HiddenCatch/HC_loading`, `Ladder/Ladder_loading` `(110,48)`, `Ladder/Ladder_loadingBar`, bước `625ms` | `view/ui/ca_loading_dlg_ex.gd` (`CALoadingDlgEx`) | **Đã port** |
| **Loading (Square)** | `CMoveAreaLoadingDlg` | `CDialogWnd` | `sub_4C1183` (`ca_part1.c:157977`) / `sub_4C1233` (`158000`) | Loading chuyển khu vực của `CLobbySquareStage` (`this+83866`), dùng `LobbySquare/LoadingDlg_Img_BG`, `LoadingDlg_Object_Progress` `(94,91)`, 2 `CCtrlButton` (`Retry`/`Cancel`), máy 5 trạng thái, gói `407`/`408` | `view/ui/ca_move_area_loading_dlg.gd` (`CAMoveAreaLoadingDlg`) | **Đã port** |
| **Loading (ConfusedFight)** | `CConfusedFightLoading` | `CWnd` | `sub_6BD92E` (`ca_part1.c:567141`) / `sub_6BD764` (`567083`) | Loading Loạn chiến nhúng trong `CPrepareStage` (`this+56424`), `ConfusedFight/LoadingBG` `(0,0)`, `LoadingAni` 4 frame/40 tick `(207,0)`, `LoadingFail` `(99,201)`, gọi `CWindowMan::sub_A789C9` chiếm Active Window | `view/ui/ca_confused_fight_loading.gd` (`CAConfusedFightLoading`) | **Đã port** |
| **Notice / Confirm** | `CNoticeDlg` *(vftable `off_C3CD24`)* | `CDialogWnd` | `sub_5F9C57` (`ca_part1.c:417625`) / `sub_5F9CD3` | Hộp thoại thông báo / xác nhận OK–Cancel chuẩn toàn game (`Etc/Dlg_Notice`, `Etc/Dlg_Notice_Ret`, MsgView `1234`, căn giữa `< 7` dòng; mode `2` trong `sub_5FD638` dùng `Etc/BtReceive`/`Etc/BtDelete` — VN `fx.idx` lược bỏ 2 sprite không dùng này) | `view/ui/ca_notice_dlg.gd` (`CANoticeDlg`) | **Đã port** |
| **Notice Variants** | `CNoticeDlgImgBack`, `CNoticeDlgWithoutButton`, `CTimerNoticeDlg` | `CDialogWnd` / `CNoticeDlg` | `sub_5FB59C` (`ca_part1.c:418734`), `sub_5FEA40` (`421245`), `sub_5FA119` (`417793`) | `ImgBack` (`sub_5FB728`): 2 ảnh overlay caller truyền + text `RGB(0,76,161)`; `WithoutButton`: `Etc/Dlg_Notice_NoBt`; `Timer`: đếm lùi theo tick (`-1/frame`), kết quả `1` (1 nút) / `2` (2 nút) | `view/ui/ca_notice_dlg_img_back.gd`, `view/ui/ca_notice_dlg_without_button.gd`, `view/ui/ca_timer_notice_dlg.gd` | **Đã port** |
| **String Input** | `CStringDlg` | `CNoticeDlg` | `sub_636DE2` (`ca_part1.c:463447`) / `sub_63C81C` (`466987`) | Popup nhập chuỗi (`Etc/Dlg_Notice_Ret`, `CCtrlMultiEdit` ID `4646` rect `(35,86,220,95)`, max `35/320`; Z-Order single-line `(48,140,228,12)`, max `16`) | `view/ui/ca_string_dlg.gd` (`CAStringDlg`), `sim/meta/social/string_dlg.gd` | **Đã port** |
| **Number Input** | `CNumberEnterDlg` | `CDialogWnd` | `sub_8471DD` (`ca_part1.c:899482`) / `sub_84863E` (`ca_part2.c:41`) | Popup nhập số: OK `8000` `(19,100)` (mặc định disabled), Cancel `2` `(135,100)`, Edit `8001` `(111,62,147,17)` `max_len=9`, Lucci prompt `(33,34)` `RGB(0,73,147)` | `view/ui/ca_number_enter_dlg.gd` (`CANumberEnterDlg`) | **Đã port** |
| **Layer Popup** | `CLayerPopupDlg` | `CDialogWnd` | `sub_5E77EC` (`ca_part1.c:402408–403612`) | Popup overlay 4 pha (`DELAY 0` / `FADE_IN 26` / `HOLD 33` / `FADE_OUT 26` ms, alpha tuyến tính, SFX `253` ở pha `1`, nút đóng tùy chọn ID `2`) | `view/ui/ca_layer_popup_dlg.gd` (`CALayerPopupDlg`) | **Đã port** |
| **One-Click Dialog** | `COneClickBaseDlg` | `CDialogWnd` | `sub_9687D4` (`ca_part2.c:241914–243035`) | Hộp thoại 1-click (`MsgView 6911`: chuẩn `(35,112,390,120)`, reward `(53,127,390,120)`, icon `x=128+108*i, y=201`, nút `6910`/`6930`/`6931`) | `view/ui/ca_one_click_base_dlg.gd` (`CAOneClickBaseDlg`) | **Đã port** |
| **Select User** | `CSelectUserDlg` | `CDialogWnd` | `sub_606320` (`ca_part1.c:426595–426881`) | Popup chọn người chơi (`Etc/Dlg_SelectUser`, IDs `2`/`8000`/`8001`, prompt `(32,76)`, tên user `(144,109)`/`(144,136)` max 12 ký tự) | `view/ui/ca_select_user_dlg.gd` (`CASelectUserDlg`), `view/stage/lobby/lobby_utility_dialogs.gd` | **Đã port** |
| **Web Embed** | `CWebWnd`, `CWebDlg`, `CWebControl` | `CDialogWnd` | `sub_A85B1C` (`ca_part2.c:486736`), `sub_A861A2` (`487105`), `sub_A86D9D` (`487600`) | Cửa sổ / dialog nhúng web (`Etc/WebScreen`, `Etc/WebLoading`, `Etc/BtWebExit` ID `2010` tại `(679,572)`, `CWebDlg` `2010`/`2011`; `CWebControl` giữ 5 vtable COM Win32 `0xC9AE74..0xC9ADAC` bọc `IWebBrowser2`, dọn qua `sub_A86F74` `Stop`/`Quit`/`Release`) | `view/ui/ca_web_control.gd`, `view/ui/ca_web_wnd.gd`, `view/ui/ca_web_dlg.gd` | **Đã port** *(bề mặt COM Win32 `IWebBrowser2` đặc thù HĐH được cầu nối qua signal)* |
| **Slot Viewer Base** | `CSlotWndViewer` | `CViewWnd` | `sub_94416B` (`ca_part2.c:212894–212968`) | Base khung hiển thị lưới slot (không hardcode kích thước; lớp con đăng ký rect từng ô qua `sub_944245` / `set_slot_rect`) | `view/ui/ca_slot_wnd_viewer.gd` (`CASlotWndViewer`), `sim/meta/avatar/slot_wnd_viewer.gd` | **Đã port** |
| **Attach Panel Base** | `CQuestAttachWnd` | `CViewWnd` | `sub_4EE062` (`ca_part1.c:195072–195228`) | Base trừu tượng gắn cạnh (`CAttachWnd`), 2 struct slot 48 byte (`sub_4EDFC7` clamp `slot_index > 1 → 0`), hình học do lớp con cung cấp | `view/ui/ca_quest_attach_wnd.gd` (`CAQuestAttachWnd`), `sim/meta/quest/quest_attach_wnd.gd` | **Đã port** |
| **View Mixin / Hook** | `CWndSubclass` | Mixin (gắn cùng `CViewWnd`) | `ca_part1.c:446029–446467` | Hook/mixin gắn kèm vào `CViewWnd` (`CRPGInventoryView`, `CMagicBox*View`, `CSecondaryPwdAuth*View`) | `view/ui/ca_ui_panel.gd` (`install_subclass_hook`) | **Đã port (bridge)** |
| **Navi Banner / List** | `CBnbNaviWnd`, `CNaviContentListWnd`, `CBnbNaviContentCtrl` | `CViewWnd` / `CCtrlMsgView` | `sub_4BBFC5` (`ca_part1.c:151114–154252`) | Main `(553,30)`, Hide/Show `140610000`/`140610001` `(141,0)`, VScroll `140610002` `(229,21,w=15)`; List Fold/Unfold `(6,2)`, VScroll `(203,24,w=15)`; Tooltip BG `mouse+(-14,-84)`, icon `+(+16,+72)` | `view/ui/ca_bnb_navi_wnd.gd`, `view/ui/ca_navi_content_list_wnd.gd`, `view/ui/ca_bnb_navi_content_ctrl.gd` | **Đã port** |
| **Admin Msg View** | `CAdminMsgViewBase`, `CAdminMsgViewORG`, `CAdminMsgViewIME` | Helper core UI | `sub_A80F64` / `sub_A8109B` / `sub_A81160` (`ca_part2.c:482113–482440`) | `Game/ChatBalloon` tĩnh căn giữa (không phải marquee), 60 ký tự/dòng, `10000ms`; ORG căn giữa toàn màn hình (`font_id`), IME căn giữa `screen_w - 150` (`font 0`) | `view/ui/ca_admin_msg_view.gd`, `view/ui/ca_admin_msg_view_org.gd`, `view/ui/ca_admin_msg_view_ime.gd` | **Đã port** |
| **Character Registry** | `CCharacterNameMan` | `CObject + TSingleton` | `sub_652CD6` (ctor) / `sub_652D7E` (init, `ca_part1.c:483102–483889`) | Singleton tên nhân vật (ID `0="Dao"`, `2="Mos"`, `6="Uni"`), bảng 20 key AI NPC `20..39` = `"AIBattleNpcName00".."AIBattleNpcName19"` (`.rdata 0xC48C94..0xC48B18`), và 4 bảng sprite (`Etc/SelChara*`, `Shop/S_SelChara*`, `Shop/S_Chara*`, `Etc/ChaInfo_*`) | `sim/system/character_name_man.gd` (`CharacterNameMan`) | **Đã port** |

---

## 3. Ma Trận Tái Sử Dụng Bộ Component Tab (`CCtrlTabExt` / `CTabList` / `CTabWithTextList`)

> **Ghi chú:** Trong binary VN, `CCtrlTab` (`sub_A84D6F`) có **0 caller trực tiếp** — toàn bộ màn hình đều khởi tạo lớp mở rộng **`CCtrlTabExt`** (`sub_A84DA0`), kết hợp hoặc đứng độc lập với **`CTabList`** (`sub_9077FD`) và **`CTabWithTextList`** (`sub_9078AF`).

| Màn hình / Class C gốc | Vị trí C (`ctor` / `dtor`) | `CCtrlTabExt` | `CTabList` | `CTabWithTextList` | Cách tổ chức thực tế trong code C |
| :--- | :--- | :---: | :---: | :---: | :--- |
| **Siêu thị (`CShopSlotWnd`)** | `ca_part1.c:839898` / `839766` | **Có (1)** (`+164`) | **Có (1)** | **Có (5)** (`+251..+303`) | Tab chính dùng `CTabList` + `CCtrlTabExt`; 5 thanh sub-tab con dưới các danh mục dùng 5 `CTabWithTextList`. |
| **Siêu thị — Lưới slot (`CSlotList`, `CSlotListMain`, `CShopStageNew`)** | `ca_part1.c:843474`, `845024`, `852497` | Không | **Có** | Không | `CSlotList` / `CSlotListMain` dùng `CTabList` + nhiều `CButtonList`; `CShopStageNew` giữ 1 `CTabList`. |
| **Dialog Cá Nhân (`CMyPageWnd`)** | `ca_part2.c:232219` / `231833` | **Có (1)** (`+1567`) | **Có (1)** | **Có (3)** (`+1654, +1667, +1858`) | **Dùng lại đầy đủ bộ Tab của siêu thị**: `CCtrlTabExt` cho tab chính (`4650`: MyInfo/MyItem/MyGuild), `CTabList`, và 3 `CTabWithTextList` cho 3 thanh sub-tab (`MP_BarMyInfo`, `MP_BarMyItem`, `MP_BarMyguild`). |
| **Dialog Xem Hồ Sơ Người Khác (`CUserPageWnd`)** | `ca_part2.c:236176` / `236238` | **Có (1)** (`+1164`) | Không | **Có (3)** (`+1251, +1264, +1455`) | Dùng lại `CCtrlTabExt` + 3 `CTabWithTextList`. |
| **Thông Tin RPG (`CRPGMyInfoDlg`)** | `ca_part1.c:868927` / `868821` | **Có (1)** | Không | Không | Dùng lại `CCtrlTabExt`. |
| **Màn Chọn Server (`CSelectServerStage`)** | `ca_part2.c:11370` / `10846` | **Có (1)** (`+7656`) | Không | Không | **Chỉ dùng lại `CCtrlTabExt`**; danh sách nút server/kênh còn lại là mảng `CCtrlButton` (`10` + `9` nút) và `CCtrlButtonWithImage` (`5` nút). |
| **Popup Chọn Server (`CSelectServerDlg`)** | `ca_part2.c:31520` | **Không** | **Không** | **Không** | Không dùng component tab nào; ghép trực tiếp bằng mảng `CCtrlButton` (`8` + `2`) và `CCtrlButtonWithImage` (`5`). |
| **Chợ Người Chơi (`CMarketSlotWnd`)** | `ca_part2.c:15583` / `15347` | **Có** | **Có** | **Có** | Dùng lại đủ 3 lớp tương tự `CShopSlotWnd`. |
| **Chợ Sách Phép (`CMagicBookMarketSlotWnd`)** | `ca_part2.c:42828` / `42872` | **Có** | **Có** | **Có** | Dùng lại đủ 3 lớp tương tự `CShopSlotWnd`. |
| **Danh Hiệu (`CTitleMissionView`, `CTitleWordView`)** | `ca_part1.c:221128`, `224841` | **Có** | Không | Không | Dùng lại `CCtrlTabExt` (riêng `CTitleWordView` có nhúng thêm `CCtrlPosition`). |
| **Bang Hội (`CFindGuildDlg`, `CGuildInfoWnd`, `CUserAdminWnd`, `CGuildMarkEditorDlg`)** | `ca_part1.c:881149`, `891605`, `886185`; `ca_part2.c:335656` | Không | **Có** | **Có** *(chỉ `CFindGuildDlg`)* | Dùng `CTabList` (và `CTabWithTextList` ở `CFindGuildDlg`). |
| **Hộp Phép / Coupon / Cường Hóa / Xác Thực (`CMagicBoxDlg`, `CGCouponShopDlg`, `CRPGItemStrengthenDlg`, `CSecondaryPwdWebAuthDlg`)** | `ca_part2.c:216564`, `180548`; `ca_part1.c:867078`, `448217` | **Có** *(`CMagicBoxDlg`, `CSecondaryPwdWebAuthDlg`)* | **Có** *(`CGCouponShopDlg`, `CRPGItemStrengthenDlg`)* | Không | Tái sử dụng tùy loại tab (ảnh hay nút). |
| **Ô Nhân Vật (`CGameSlot`)** | `ca_part1.c:480944` | Không | Không | Không | Dùng lớp tab riêng `CGradeIconTab` (`sub_904DEA`). |

---

## 4. Các Thành Phần UI **KHÔNG** Được Dựng Thành Component Dùng Chung Trong Code C

| Loại UI thường gặp | Có component chung trong C? | Cách code C thực sự triển khai (Bằng chứng) | Lưu ý cho phía Godot |
| :--- | :---: | :--- | :--- |
| **Thanh phân trang (Paginator / Page Bar)** | **KHÔNG** | Mỗi màn hình **tự lắp tay** bằng `CCtrlButton` (nút trái/phải) + mảng `CCtrlButtonWithImage` (các nút số trang):<br>- `CShopSlotWnd` (`ca_part1.c:839600–839666`): 2 `CCtrlButton` (`aShopSBtscrleft` ID `4000` `(130,528)`, `aShopSBtscrrigh` ID `4001` `(354,528)`) + mảng 5 `CCtrlButtonWithImage` (`this+672`, ID `4005..4009`, bước `x+=34`, sprite `aShopSScrnumbac`/`aShopSScrnum`).<br>- `CInvenItemView` (`ca_part2.c:116816–116830`): 3 `CCtrlButton` + mảng 10 `CCtrlButtonWithImage` (`this+630`).<br>- `CSelectServerStage` (`ca_part2.c:11390`) & `CSelectServerDlg` (`31528`): mảng 5 `CCtrlButtonWithImage` lắp trực tiếp. | `ca_ctrl_paginator.gd` là **tiện ích tự gom của Godot** để tái sử dụng; nhãn `@orig_class: CSelectServerStage_Paginator, CCtrlPaginator` là tên giả lập (không có trong C). |
| **Popup Submenu (Menu ngữ cảnh)** | **KHÔNG** | Không có lớp `CSubMenu` chung; mỗi nơi tự kế thừa `CDialogWnd` thành dialog riêng: `CGlobalButtonMenuDlg` (`ca_part1.c:141127`), `CGuildPopUpMenuDlg` (`883211`), `CSquareSelfMenuDlg` (`ca_part2.c:32697`), `CSquareOtherMenuDlg` (`32712`). *(Còn sub-tab trong shop/MyInfo thì dùng `CTabWithTextList` như Mục 3.)* | Tách rõ giữa **Sub-tab bar** (`CTabWithTextList`) và **Popup menu dialog** (dựng theo từng màn hình). |
| **ListBox / ComboBox tổng quát** | **KHÔNG** | Không có `CCtrlListBox` hay `CCtrlComboBox` trong họ `CCtrlWnd`. Thay vào đó chia theo nhu cầu:<br>- Dropdown thả xuống: `CDropDownListDlg` / `CScrollDropDownListDlg` (`ca_part1.c:230871–230931`).<br>- Danh sách cuộn item tùy biến: `CScrollViewWnd` (`ca_part2.c:480124`).<br>- Danh sách dòng text/chat: `CCtrlMsgView` (`ca_part2.c:478468`).<br>- Danh sách/lưới đặc thù: `CSlotList`, `CSlotListMain`, `CUserListUIWnd`, `CGuildUserListWnd`, `CNaviContentListWnd`. | `ca_ctrl_list_combo.gd` & `sim/ui/ui_list_box.gd`, `ui_combo_box.gd` là lớp trừu tượng phía Godot; không nhầm rằng C có `CUIListBox`/`CUIComboBox`. |
| **CheckBox riêng** | **KHÔNG** | Không có class `CCtrlCheckBox` trong bảng vftable; checkbox (ví dụ ID `4501`, `4502` trong `CMyPageWnd`, dùng `fx/Etc/BtCheckBox`) khởi tạo qua `CCtrlButton` kèm cờ trạng thái. | Giữ `CACtrlToggle` / `CACtrlButton` nhưng chú thích rõ nguồn C là `CCtrlButton`. |
| **Popup / Ngăn kéo chọn nhân vật (Siêu thị vs. Trang cá nhân)** | **KHÔNG** *(chỉ dùng chung `CTabList` + `CCharacterNameMan`)* | Không phải dialog popup `CDialogWnd` dùng chung mà là **inline drawer** tự code đóng/mở trực tiếp trong từng màn, chỉ dùng chung `CTabList` (`sub_9077FD` / `sub_906E89`) và singleton `CCharacterNameMan` (`dword_E608AC`, `sub_652D7E` `ca_part1.c:483184`):<br>- **`CShopStageNew`** (`sub_801029` `ca_part1.c:847822`, `sub_802640` `848938`, `sub_804C7E` `850853`): `CTabList` tại `this+5899` (ID nút `6000+i`), nút gạt ID `6100` (`190×23`, đóng `(557,5)` → mở `(557,149)`, `aShopSBtselecch`/`_0`), lấy icon qua `sub_6528F6` (`fx/Shop/S_SelChara*`).<br>- **`CMyPageWnd`** (`sub_956202` `ca_part2.c:228298`, `sub_959D15` `231195`, `sub_95AF99` `231975`): `CTabList` tại `this+28177` (ID nút `4600+i`), nút gạt ID `4504` (`204×38`, đóng `(21,73)` → mở `(21,445)`, `MP_BtSelChaDown`/`Up`), nền 3-slice `MP_BarSelCha` (`(21,73)` → `202×367`) + `Cha_memo` + `Selzero`, lấy icon qua `sub_65286E` (`fx/Etc/SelChara*`).<br>- **`CGCouponShopDlg`** (`sub_91EEAE` `ca_part2.c:179685`, `sub_920F32` `181354`): copy gần giống `CMyPageWnd` (`CTabList` tại `this+241`, nút `202×36` từ `(505,89)` → `(505,456)`, dùng chung bộ `MP_BarSelCha` / `MP_BtSelCha*` / `Cha_memo` / `Selzero`). | Có thể tách widget drawer tái sử dụng bên Godot nhưng phải tách riêng skin/layout giữa **Shop** (`S_SelChara*`, ngăn kéo ngắn) và **MyInfo / CouponShop** (`Etc/SelChara*`, `MP_BarSelCha`, `Cha_memo`, `Selzero`). |

---

## 5. Rà Soát Nhãn `@orig_class` Trong `Client/view/ui/*.gd` (Phát Hiện Tên Không Có Trong C)

| File Godot | `@orig_class` hiện tại | Tình trạng đối chiếu binary C |
| :--- | :--- | :--- |
| `Client/view/ui/ca_ctrl_paginator.gd` | `CSelectServerStage_Paginator, CCtrlPaginator` | **Không tồn tại trong C** — là pattern ghép tay `CCtrlButton` + `CCtrlButtonWithImage[]` |
| `Client/view/ui/ca_ctrl_list_combo.gd` | `CUIScrollBar, CUIListBox, CUIComboBox` | **Không tồn tại trong C** — lớp C thật là `CDropDownListDlg`, `CScrollDropDownListDlg`, `CScrollViewWnd`, `CCtrlPosition` |
| `Client/view/ui/ca_ctrl_scroll_bar.gd` | `CUIScrollBar, CCtrlScrollBar` | **Không tồn tại trong C** — lớp C thật là `CCtrlPosition` (`sub_A7295C` → đã port riêng `ca_ctrl_position.gd`) |
| `Client/view/ui/ca_ctrl_bar_slider.gd` | `CCtrlBar, CUIProgressBar, CUISlider` | Chỉ `CCtrlBar` có thật (`sub_5DAC39`, con của `CCtrlPosition`); `CUIProgressBar` / `CUISlider` không có trong C |
| `Client/view/ui/ca_ctrl_tab.gd` | `CCtrlTab, CCtrlTabExt, CUITab` | `CCtrlTab`, `CCtrlTabExt` có thật; `CUITab` không có trong C; đã bổ sung riêng `ca_tab_list.gd` và `ca_tab_with_text_list.gd` |
| `Client/view/ui/ca_ctrl_button.gd` | `CCtrlButton, CCtrlButton2, CCtrlButtonWithImage, CCtrlButtonWithText, CUIButton` | 4 lớp `CCtrlButton*` có thật; `CUIButton` không có trong C |
| `Client/view/ui/ca_ctrl_label.gd` | `CCtrlStaticText, CUILabel, CUITextBox` | `CCtrlStaticText` có thật; `CUILabel` / `CUITextBox` không có trong C |
| `Client/view/ui/ca_ctrl_image.gd` | `CCtrlImage, CUIImage, CNoticeDlgImgBack, CScrollImage` | `CCtrlImage` và `MapUIScript::CScrollImage` có thật; `CNoticeDlgImgBack` đã tách riêng sang `ca_notice_dlg_img_back.gd` |
| `Client/view/ui/ca_ui_panel.gd` | `CUIPanel, CWndSubclass, CDlgMoveNormal, CDlgMoveSpring` | `CWndSubclass` có thật (`ca_part1.c:446034`); `CUIPanel` không có trong C |

---

## 6. Tổng Hợp Trạng Thái Port Thực Tế (Đã Hoàn Thành Toàn Bộ Global Components)

| Nhóm trạng thái | Danh sách class C gốc | Ghi chú kiểm toán |
| :--- | :--- | :--- |
| **Đã port đầy đủ (`ported` — 41 mục)** | `CWnd`, `CDialogWnd`, `CScrollViewWnd`, `CViewWnd`, `CCtrlWnd`, `CCtrlInner`, `CWndSubclass`, `CStage`, `CWindowMan`, `CUIConfig`, `CCtrletTooltip`, `CCtrlButton`/`2`/`WithImage`/`WithText`, `CButtonList`, `CButtonWithTextList`, `CCtrlTab`/`CCtrlTabExt`, `CTabList`, `CTabWithTextList`, `CGradeIconTab`, `CRadioButton`, `CRadioButtonGroup`, `CCtrlStaticText`, `CCtrlImage`, `CCtrlPosition`/`CCtrlBar`, `CCtrlMsgView`, `CCtrlEdit*`/`MultiEdit*`/`TempChatEdit*`, `CDropDownListDlg`/`CScrollDropDownListDlg`, `CLoadingDlg`, `CLoadingDlgEx`, `CMoveAreaLoadingDlg`, `CConfusedFightLoading`, `CNoticeDlg`, `CNoticeDlgImgBack`/`CNoticeDlgWithoutButton`/`CTimerNoticeDlg`, `CStringDlg`, `CNumberEnterDlg`, `CLayerPopupDlg`, `COneClickBaseDlg`, `CSelectUserDlg`, `CWebWnd`/`CWebDlg`/`CWebControl`, `CSlotWndViewer`, `CQuestAttachWnd`, `CBnbNaviWnd`/`CNaviContentListWnd`/`CBnbNaviContentCtrl`, `CAdminMsgViewBase`/`ORG`/`IME`, `CCharacterNameMan`, `CMainWnd` | Toàn bộ 41 class C dùng chung đã xác minh trực tiếp từ IDA `AnalizeVNClient/ca_unpacked.exe.i64`, `ca_part1.c`/`ca_part2.c` và `assets_compact.txt` (không còn `unknown` nào); có unit test trong `Client/tests/ui/test_global_components.gd` và `test_ui_framework.gd`. *(Ghi chú ranh giới ngoài C: VN `fx.idx` lược bỏ 2 sprite không dùng `Etc/BtReceive`/`Etc/BtDelete` của `CNoticeDlg` mode 2; `CWebControl` COM `IWebBrowser2` Win32 được cầu nối qua signal; tên hiển thị bản địa hóa của key `AIBattleNpcName00..19` do `CSysStr`/gói server `2` cung cấp lúc chạy.)* |
| **Còn `unknown` (`ported_with_unknowns` — 0 mục)** | *(Không còn)* | Đã giải toàn bộ 5 mục `unknown` trước đây (`CCtrletTooltip` base_class=`none`, `CNoticeDlg` dtor `sub_5F9CD3` + chuỗi `Etc/BtReceive`/`Etc/BtDelete`, `CWebControl` 5 vtable COM `sub_A86F74`, `CCharacterNameMan` key `AIBattleNpcName00..19`, `CMainWnd` bảng switch 12 stage tại `0x8F8FE3..0x8F92E6`). |
| **Không có class chung trong C (`pattern_only` — 4 mục)** | Manual Paginator (`CShopSlotWnd`/`CInvenItemView`/`CSelectServer*`), Per-screen Popup Submenu, Per-screen Specialized Lists, Inline Character-Select Drawer | Không tồn tại class chung trong binary C gốc; các màn hình lắp trực tiếp từ `CTabList`, `CButtonList`, `CCtrlButton`, `CCharacterNameMan`. |
| **Chưa port (`not_ported` — 0 mục)** | *(Không còn)* | Tổng **45 mục** trong matrix: **`ported = 41`**, **`ported_with_unknowns = 0`**, **`pattern_only = 4`**, **`not_ported = 0`**. |

---

## 7. Kiến Trúc Điều Phối Màn Hình & Dialog (`CMainWnd` + `CWindowMan` + `CDialogWnd`) vs. Godot Hiện Tại

> **Mục tiêu:** Xác minh chính xác điểm gom điều khiển toàn bộ màn hình (`CStage`) và hộp thoại (`CDialogWnd`) trong mã C gốc, đối chiếu với thực tế triển khai phía Godot (`Client/view/runtime/*`, `Client/sim/runtime/*`, `Client/view/ui/ca_window_manager_view.gd`, `Client/sim/system/window_man.gd`), làm bản thiết kế chuẩn khi hợp nhất tầng điều phối (`CAMainWnd` + nâng cấp `CAWindowManagerView`).

### 7.1. Phân Vai Thực Tế Trong Mã C Gốc (`ca_part2.c`)

1. **`CMainWnd` (`gc_42`, `ca_part2.c:146478–147457`) — Điều Phối Vòng Đời `CStage` & Ủy Quyền Modal-First:**
   - **Kế thừa & Singleton:** `CDialogWnd` (`sub_A704A1`) + `TSingleton<CMainWnd>` (`this[52]`, biến toàn cục `dword_E60838`).
   - **Khởi tạo (`sub_8F9800`, `ca_part2.c:147376–147422`):** Đăng ký bản thân làm cửa sổ gốc trong `CWindowMan` qua `sub_A78466(dword_E60810, this)` (`CWindowMan::this[19]`), gọi `CDialogWnd::Create` (`sub_A705CC`) với tên `"MainWindow"`, khởi tạo `CCommandQueue` 68 byte (`sub_941D4E`, `ca_part2.c:211194`) tại `this[56]`, và đặt `stage_id = 23` (`this[54]`, `this[55]`), `enabled = 1` (`this[57]`).
   - **Các trường & getter xác minh trực tiếp:**
     - `this[53]` (`+212`): con trỏ `CStage*` đang hoạt động — getter `sub_8F88C5` (`146568`), kiểm tra tồn tại `sub_8F8855` (`146504`).
     - `this[54]` (`+216`): `stage_id` hiện tại — getter `sub_8F8893` (`146544`), reset về `23` bằng `sub_8F88EA` (`146596`).
     - `this[55]` (`+220`): `stage_id` trước/đích — getter `sub_8F889A` (`146550`).
     - `this[56]` (`+224`): `CCommandQueue*` — getter `sub_8F88CC` (`146574`).
     - `this[57]` (`+228`): cờ hoạt động — `sub_8F88D3` / `sub_8F88E3` (`146580`/`146590`).
     - `this[58]` (`+232`): cờ đang chuyển stage (`transitioning`) — getter `sub_8F88A1` (`146556`).
   - **Chuyển stage (`sub_8F8EEC`, `ca_part2.c:146991–147015` + IDA `0x8F8FCA..0x8F938C`):**
     - Nếu `a2 != this[54]`: đặt `this[58] = 1`, gọi `vtable+180` trên `this[53]` (rời stage/dọn dẹp), dọn cache/hệ thống toàn cục (`sub_A28030`, `sub_A28390(0)`, `sub_5C7CDC(dword_E60948)`, `sub_A81EE2(0)`, `*(dword_E6100C + 36) = 0`), giải phóng `this[53]`, cập nhật `this[55]`/`this[54]` qua đoạn Themida `0x138E546` rồi quay lại bảng switch thuần x86 tại `0x8F8FE3..0x8F92E6`:
       - `1` → `CLoginStage` (`sub_84F724`, `0x26CC`); `3` → `CCreditStage` (`sub_68F731`, `0x1024`); `10` → `CSelectServerStage` (`sub_85817A`, `0x7354`);
       - `11` → `CLobbySquareStage` (`sub_4E56DF`) / `CLobbyStage` (`sub_6B3EDD`) / `CLobbyStageWithSquareUI` (`sub_4C1F4D`) theo `sub_40176C(0x2E)` & `0x7B`;
       - `12` → `sub_8F8CFC` (`CPrepareStage` `sub_6CF82B` / `CHiddenCatchPrepareStage` `sub_4784F3` / `CHiddenCatchSinglePrepareStage` `sub_4B320A`);
       - `13` → `sub_8F8C88` (`CGameStage` `sub_70CBAF` / `CHiddenCatchGameStage` `sub_47C726`);
       - `14` → `CShopStageNew` (`loc_807358`, `0xAD64`); `16` → `CChattingStage` (`sub_68EE57`, `0xC134`); `17` → `CExchangeStage` (`sub_846220`, `0x8D88`);
       - `19` → `CUserMarketStage` (`sub_85E898`, guard `!sub_40176C(7)`); `20` → `CSquareStage` (`sub_86C926`, guard `!sub_40176C(8)`); `21` → `CMagicBookMarketStage` (`sub_87F942`, guard `!sub_40176C(0x3C)`); `23` → `STAGE_ID_NONE` (khớp kiểm tra `sub_97500D`).
   - **Ủy quyền ưu tiên Modal (`sub_8F8B61`, `sub_8F8B99`, `sub_8F8BEE`, `sub_8F8C5B`):**
     - Luôn gọi `sub_A78462(dword_E60810)` (`CWindowMan::this[4]`) **trước**. Nếu có cửa sổ modal/override đang hoạt động thì chuyển thẳng tới cửa sổ đó (`vtable+88`, `+156`, `+160`); nếu không mới chuyển xuống `CStage*` (`this[53]`). `sub_8F8C5B` trả về cửa sổ modal từ `CWindowMan` nếu có, ngược lại trả về `this`.
   - **Điều phối sự kiện/gói tin (`sub_8F880E`, `sub_8F882F`, `sub_8F8872`, `sub_8F995D`, `sub_8F939A`):** Chuyển gói tin qua bộ điều phối toàn cục (`dword_EA7000`, `dword_E64B18`) rồi vào `CStage*` (`sub_694646`, `vtable+204`), kèm hook chuyển stage `11 → 12` khi gặp gói `117`.

2. **`CWindowMan` (`gc_07`, `ca_part2.c:473711–474682`) — Quản Lý Tập Trung Z-Order, Modal, Focus, Capture & Input:**
   - **Trạng thái cốt lõi (đã xác minh theo offset trong `sub_A78F6E` `474615`):**
     - `this[3]` (`+12`): `HWND` (`sub_A78451`/`sub_A7845E`).
     - `this[4]` (`+16`): con trỏ modal/override window (`sub_A7838F` / `sub_A78462`).
     - `this[5..6]` (`+20..+24`): danh sách `std::list` ID các cửa sổ modal theo Z-order (trên cùng nằm ở cuối list: lấy đỉnh `sub_A78567`, đẩy lên đỉnh + gọi `vtable+44(1)` bằng `sub_A78EF9`, gỡ + gọi `vtable+44(0)` bằng `sub_A78A1A`, dọn mục hết hiệu lực bằng `sub_A78A68`).
     - `this[8]` (`+32`): **Active Window ID** (`sub_A783FD` / `sub_A789C9`, gọi `vtable+40(0/1)`).
     - `this[9]` (`+36`): **Focused Window ID** (`sub_A78401` / `sub_A78976`, gọi `vtable+36` mất focus / `vtable+32` nhận focus, khóa bằng cờ `this[28]`).
     - `this[10]` (`+40`): **Hover / Capture Window ID** (`sub_A78405`/`sub_A78409`, phát thông điệp nội bộ `1125` MouseLeave & `1124` MouseEnter).
     - `this[11]` (`+44`): **Mouse-Wheel Target Window ID** (`sub_A78416`/`sub_A7841A`, nhận `WM_MOUSEWHEEL=522`).
     - `this[12..18]` (`+48..+75`): 7 slot âm thanh UI mặc định (khởi tạo `-1` bởi `sub_A78323`, sao chép qua `sub_A784B4`/`sub_A784CA`).
     - `this[19]` (`+76`): **Root Window (`CMainWnd*`)** (`sub_A78466`/`sub_A78473`).
     - `this[20..22]`: bảng ánh xạ `std::map<id, CWnd*>` (đăng ký `sub_A78F3F`, tra cứu `sub_A78610`, hủy `sub_A785D7`, kiểm tra `sub_A78640`).
     - `this[25..27]`: trạng thái giữ chuột trái & tọa độ con trỏ `(x, y)`; `this[30]`: hook modal (`sub_A7849E`/`sub_A784AB`/`sub_A784AF`); `this[32]`: trạng thái app active (`sub_A783C5` → `CMainWnd::vtable+156`).
   - **Cơ chế phân phát tập trung:**
     - **Chuột (`sub_A78ABE` `474358` + `sub_A7877D` `474135`):** Kẹp tọa độ theo màn hình (`sub_A27480`/`sub_A27490`), ưu tiên cửa sổ đang capture (`this[10]`), tách riêng `WM_MOUSEWHEEL (522)` sang `this[11]`; còn lại duyệt hit-test ngược Z-order bắt đầu từ **modal trên cùng (`sub_A78567`)** nếu đang hiển thị, chỉ khi không có modal mới duyệt từ root `CMainWnd` (`this[19]`) — tự động chặn click xuyên xuống stage phía dưới.
     - **Bàn phím (`sub_A78CA6` → `sub_A78668` `474075`):** Đẩy về cửa sổ đang focus `this[9]` (`vtable+60`), và cho phép riêng `Tab (9)` và `ESC (27)` trên `WM_KEYDOWN (256)` đi qua kể cả khi cờ `sub_A70C95` tắt.
     - **Phím điều hướng/hành động (`sub_A78D11` `474496`):** Phím hướng `0..7` (`sub_A39410`) và nút hủy `16` gửi về `Active Window` (`this[8]`, `vtable+64`); các phím khác gửi về `Focused Window` (`this[9]`); hành động `10`/`11` tự tổng hợp click/double-click (`<= 300ms` = `0x12C`).
     - **Render/Update cây cửa sổ (`sub_A78530` `473979`):** Duyệt đệ quy danh sách con `a1[22]` gọi `vtable+68`.

3. **`CDialogWnd` (`gc_02`, `ca_part2.c:466137–466530`) — Chuẩn Hóa Vòng Đời Modal, Dim Backdrop & ESC:**
   - **`Create` (`sub_A705CC`):** Lưu lại focus trước đó (`this[39] = sub_A78401`), nhận focus (`sub_A78976`), nạp sprite nền mờ `fx/Etc/Dlg_Opacity` (`aEtcDlgOpacity_0`, đã xác minh tồn tại trong `assets_compact.txt`) vào `this[50]` với byte độ mờ `this+196` mặc định `51` (`sub_A70BB2`), vẽ toàn màn hình `800×600` trong `sub_A70510`.
   - **`DoModal` (`sub_A707F2` `466313`):** Đẩy lên đỉnh Z-order qua `CWindowMan::sub_A78EF9`, tạm tắt IME/con trỏ (`dword_E60FC4`), lưu & hoán đổi Active (`this[38]`) + Wheel Target (`this[40]`), phát SFX mở `this[51]`, chạy vòng lặp thông điệp qua `CMainLoop` (`dword_F06590`, `sub_8F2B6D` `ca_part2.c:143985`) đến khi `this[41] || this[47] || this[46]`, gọi đóng (`vtable+96`), khôi phục `this[40]` và trả mã kết quả `this[41]`.
   - **`Close` (`sub_A70681`):** Gỡ khỏi Z-order `CWindowMan` (`sub_A78A1A`), khôi phục Active (`this[38]`) & Focus (`this[39]`) trước đó, rồi `CWnd::Destroy` (`sub_A71C62`).
   - **`Key/ESC` (`sub_A706E5`):** Kiểm tra `sub_A39570(a3, a4)` (`ca_part2.c:421266`: `!a4 && (a3 == 8 || a3 == 16)`) → gọi đóng `vtable+168(this, 1)`; các mã hướng `0, 3, 4, 7` di chuyển focus giữa control con.
   - **`Drag / Click-to-Front` (`sub_A709EE`):** `WM_LBUTTONDOWN (513)` đẩy dialog lên đỉnh qua `sub_A78EF9` nếu bật cờ `this[45] & 2`; `WM_MOUSEMOVE (512)` / `WM_LBUTTONUP (514)` kéo thả khung.

### 7.2. Kiểm Toán Thực Tế Phía Godot Hiện Tại & Các Khoảng Trống Phân Tán

| Trách nhiệm (theo C gốc) | Triển khai Godot hiện tại (`Client/`) | Khoảng trống / Rủi ro phân tán |
| :--- | :--- | :--- |
| **Root Window & Stage Lifecycle (`CMainWnd`)** | Tách làm 3 file: `sim/runtime/stage_router.gd` (`StageRouter`: giữ `current_stage`, `active_match`), `view/runtime/main.gd` (`MainRuntime`: nối `StageRouter` ↔ `GameStageView` ↔ `StageFlowUI` ↔ `MetaOverlayUI`, BGM, fixed tick), và `view/runtime/stage_flow_ui.gd` (`StageFlowUI`, `CanvasLayer` `layer=5`: khởi tạo sẵn & ẩn/hiện tay 7 view stage trong `refresh_for_stage()`). | Chưa có lớp `CAMainWnd` thống nhất; không có `get_active_stage()` tập trung ở tầng UI; stage view luôn nằm sống song song trong `StageFlowUI` thay vì quản lý vòng đời enter/exit thống nhất. |
| **Modal Stack, Z-Order & Backdrop (`CWindowMan` + `CDialogWnd`)** | Bị chia nhỏ thành **5+ cơ chế độc lập**:<br>1. `sim/system/window_man.gd` (`WindowMan`, 41 dòng): chỉ quản lý mảng sim `open_dialogs`, **không nối** với `CAWindowManagerView`.<br>2. `view/ui/ca_window_manager_view.gd` (`CAWindowManagerView`, 124 dòng): có `_modal_stack` + `ColorRect` mờ cứng (chưa dùng `fx/Etc/Dlg_Opacity`), nhưng bị đa số dialog bỏ qua.<br>3. `StageFlowUI._hub_dialogs` (20+ dialog) + `_modal_scrim: ColorRect` riêng (`open_feature_dialog()` luôn đóng toàn bộ sibling thay vì xếp chồng stack).<br>4. Backdrop riêng lẻ trong `StageFlowUI` (`_map_modal_backdrop` `z_index=60`, `_create_modal_backdrop`, `_room_info_dlg_view`) và modal ẩn bên trong từng stage (`_prepare_view`, `_lobby_view`, `_login_view`, `_lobby_util_dlg`).<br>5. `MetaOverlayUI` (`CanvasLayer` `layer=15`) có `_backdrop`, `_sub_scrim` và `_sub_dialogs` riêng (trùng lặp 12 dialog với `StageFlowUI._hub_dialogs`). | Trùng lặp tới 12 thực thể dialog giữa `StageFlowUI` và `MetaOverlayUI`; Z-order cứng theo `CanvasLayer` (`5` vs `15`) và `z_index=60`; không có stack modal chung hay click-to-front (`sub_A78EF9`). |
| **ESC, Focus Restore & Input Gating (`CWindowMan` `sub_A78ABE`/`sub_A78668` + `CDialogWnd` `sub_A706E5`)** | `MainRuntime._unhandled_key_input` (`main.gd:304–314`) hardcode thứ tự `ESC`: `meta_overlay.close_overlay()` → `stage_flow_ui.close_active_modal()` → `GameStage.request_exit_stage()`. | `StageFlowUI.close_active_modal()` (`stage_flow_ui.gd:404–418`) **đóng sạch mọi modal cùng lúc** thay vì chỉ pop modal trên cùng như C; `CAWindowManagerView` chưa lưu/khôi phục Active/Focus/Wheel window (`this[38..40]`) và chưa tự chặn/chuyển `ESC`/`Tab` theo stack. |

### 7.3. Phương Án Hợp Nhất Chuẩn Theo Kiến Trúc C (Bản Thiết Kế Khi Triển Khai)

1. **Port `CAMainWnd` (`CMainWnd`, `gc_42`):**
   - Đóng vai trò root window duy nhất đăng ký vào `CAWindowManagerView` (`set_root_window(self)` ~ `sub_A78466`), giữ `StageRouter` + `active_stage_view: CAStageBaseView`, cung cấp `get_active_stage()` (`sub_8F88C5`), `get_stage_id()` (`sub_8F8893`), `is_transitioning()` (`sub_8F88A1`), `change_stage(stage_id)` (`sub_8F8EEC`: gọi `on_stage_exit()`, đóng/dọn modal thuộc stage cũ nếu cần, gắn stage view mới & gọi `on_stage_enter()`).
   - Mọi luồng cập nhật/sự kiện cấp màn hình kiểm tra modal đang mở trong `CAWindowManagerView` trước (`sub_8F8B61`/`sub_8F8C5B`), sau đó mới ủy quyền cho `active_stage`.
2. **Nâng cấp `CAWindowManagerView` (+ đồng bộ `WindowMan`) thành tầng điều phối Dialog duy nhất (`CWindowMan` + `CDialogWnd`):**
   - Hợp nhất toàn bộ dialog hiện nằm rải rác trong `StageFlowUI._hub_dialogs`, `_map_modal_backdrop`, `_create_modal_backdrop`, `_room_info_dlg_view`, modal con của stage và `MetaOverlayUI._sub_dialogs` vào **một registry & modal stack duy nhất** (loại bỏ 12 dialog nhân bản giữa `StageFlowUI` và `MetaOverlayUI`).
   - Hỗ trợ đủ 4 con trỏ/ID chuẩn C (`active_wnd`, `focused_wnd`, `hover_capture_wnd`, `wheel_target_wnd`), push/pop/raise Z-order (`push_modal`, `pop_modal`, `bring_to_front` ~ `sub_A78EF9`), lưu & khôi phục focus/active khi đóng (`sub_A70681`), nền mờ dùng sprite `fx/Etc/Dlg_Opacity` (opacity mặc định `51/255`, fallback `ColorRect` khi thiếu asset), và xử lý `ESC` tập trung chỉ đóng **duy nhất modal trên cùng** trước khi nhường `ESC` cho `active_stage`.

---

## 8. Kiểm Toán Toàn Bộ Màn Hình (`CStage`), Hộp Thoại (`CDialogWnd`) & Loading Dialog (Đúng C vs. Tự Chế / Bịa)

> **Phương pháp kiểm chứng:** Quét toàn bộ **2.023 vftable class thật** trong `ca_part1.c` / `ca_part2.c` và đối chiếu trực tiếp với toàn bộ **242 file** Stage/Dialog/View trong `Client/view/` và `Client/sim/` (kiểm tra sự tồn tại của tên class trong binary C, số địa chỉ hàm C thực tế `sub_*` được tham chiếu, và cách dựng UI là port tọa độ/sprite C hay dựng `PanelContainer` tự chế).

### 8.1. Nhánh `CMainWnd` → Kiểm Toán 22 `CStage` Thật Trong C & Màn Hình Tự Chế Phía Godot

| Class / Màn hình | Nguồn C (`file:line`) | Sim (`Client/sim/`) | View (`Client/view/`) | Tham chiếu `sub_*` | Kết luận kiểm toán |
| :--- | :--- | :--- | :--- | :---: | :--- |
| `CStage` (base) | `ca_part1.c:548652` | `stage.gd` | `stage/ca_stage_base_view.gd` | — | **Đúng C** (base) |
| `CLoginStage`, `CLoginStageChina` | `ca_part2.c:4973`, `1685` | `stage/login_stage.gd`, `ui/login_stage_china.gd` | `stage/login_stage_view.gd` | `4` | **Đúng C** *(nhưng gắn thừa tag giả `CLoginScreen`)* |
| `CSelectServerStage` | `ca_part2.c:10848` | `stage/select_server_stage.gd` | `stage/server/select_server_stage_view.gd` | `35` | **Đúng C** |
| `CLobbyStage`, `CLobbyStageWithSquareUI` | `ca_part1.c:559849`, `158662` | `stage/lobby_stage.gd`, `meta/lobby/lobby_stage_with_square_ui.gd` | `stage/lobby/lobby_stage_view.gd` | `36` | **Đúng C** |
| `CPrepareStage`, `CHiddenCatchPrepareStage` | `ca_part1.c:579248`, `96711` | `stage/prepare_stage.gd`, `stage/hidden_catch_prepare_stage.gd` | `stage/prepare/prepare_stage_view.gd` | `21` | **Đúng C** *(nhưng gắn thừa 2 tag giả `CPrepareStrategyBase`, `CPrepareStrategyBasic`)* |
| `CShopStageNew` | `ca_part1.c:852499` | `ui/shop_stage_new.gd` | `stage/shop/shop_stage_view.gd` | `13` | **Đúng C** *(nhưng gắn thừa 2 tag giả `CSlotListNormal`, `CShopSearchDlg`)* |
| `CGameStage` | `ca_part1.c:633724` | `game_stage.gd` | `runtime/game_stage_view.gd`, `stage/game/game_stage_hud_view.gd` | `5` | **Đúng C** |
| `CLobbySquareStage` | `ca_part1.c:187294` | `stage/lobby_square_stage.gd` | `stage/lobby/lobby_square_view.gd` | **`0`** | **View tự chế / gom sơ sài** (`PanelContainer`, gom 15 class C vào 389 dòng) |
| `CHiddenCatchGameStage` | `ca_part1.c:100401` | `stage/hidden_catch_game_stage.gd` | `stage/result/hidden_catch_stage_view.gd` | **`0`** | **View tự chế / gom sơ sài** (`PanelContainer`, gom 23 class C vào 424 dòng) |
| `CExchangeStage`, `CUserMarketStage`, `CMagicBookMarketStage` | `ca_part1.c:898613`, `ca_part2.c:16144`, `43047` | `stage/exchange_stage.gd`, `user_market_stage.gd`, `magic_book_market_stage.gd` | *(Chỉ tag trên `ca_stage_base_view.gd`)* | `0` | **Sai vai trò kiến trúc:** trong C là **Stage độc lập**, nhưng `StageFlowUI` mở thành **dialog** (`exchange`/`user_market`) |
| `CSessionStage`, `CSlotStage`, `CChatStage`, `CChattingStage`, `CCreditStage`, `CSquareStage` | `ca_part1.c:523076–530962`, `ca_part2.c:25416` | Có file sim riêng | *(Chỉ tag trên `ca_stage_base_view.gd`)* | `0` | **Chưa có màn hình View riêng** |
| `CHiddenCatchSinglePrepareStage` | `ca_part1.c:146077` | `stage/hidden_catch_single_prepare_stage.gd` | **Không có (`[]`)** | `0` | **Thiếu hoàn toàn View** |
| **`MetaOverlayUI`** *(Godot-only)* | **Không có trong C** | — | `runtime/meta_overlay_ui.gd` (`layer=15`) | `0` | **Màn hình BỊA phía Godot:** gộp 4 tab Shop/Kho đồ/Nhiệm vụ/LAN UDP + nhân bản 12 dialog đã có ở `StageFlowUI` |
| **`StageFlowUI`** *(Godot-only)* | **Không có trong C** | — | `runtime/stage_flow_ui.gd` (`layer=5`) | — | **Lớp tự chế thay `CMainWnd`:** chứa trộn lẫn stage views, `CCreateDlgRenew`, 20 hub dialog và nhiều backdrop riêng |

### 8.2. Nhánh `CWindowMan` → Kiểm Toán Hộp Thoại (`CDialogWnd` / `CWnd`)

1. **Nhóm Dialog View ĐÚNG C (có đối chiếu tọa độ/hàm `sub_*` thực tế):**
   - `stage/prepare/map_select_dlg_view.gd` (`CMapSelectDialog`, `32 sub_refs`), `social/profile_party_system_dlg_view.gd` (`CMyPageWnd`/`CUserPageWnd`, `27 sub_refs`), `stage/lobby/lobby_utility_dialogs.gd` (`CChatIgnoreDlg`/`CSelectUserDlg`/`CCreateHiddenCatchDlg`/`CPracticeDlg`/`CPresentExpDlg`, `15 sub_refs`), `stage/prepare/slot_viewer_view.gd` (`15 sub_refs`), `stage/prepare/modify_room_info_dlg_view.gd` (`9 sub_refs`), `stage/prepare/ai_battle_npc_selector_view.gd` (`3 sub_refs`), `CCreateDlgRenew` (nằm trong `stage_flow_ui.gd`), cùng toàn bộ dialog dùng chung đã kiểm chứng trong `Client/view/ui/ca_*_dlg.gd`.
   - **Neo nhẹ (chưa tách đúng từng dialog C):** `stage/login/login_find_password_dlg_view.gd` (`1 sub_ref`, gom 5 dialog C vào 1 `PanelContainer`) và `stage/login/login_register_dlg_view.gd` (`1 sub_ref`, gom 5 dialog C vào 1 `PanelContainer`).
2. **Nhóm 18 file "Mega-Wrapper" TỰ CHẾ (`0 sub_refs`, dựng `PanelContainer` tự đặt, nhồi 8–49 class C vào 1 file):**
   - `social/utility_admin_minigame_dlg_view.gd` (nhận **49 class C** / 242 dòng), `social/event_navi_wnd_view.gd` (33 class / 356 dòng), `social/guild_wnd_view.gd` (22 / 290), `social/quest_title_wnd_view.gd` (21 / 269), `social/ranking_ladder_wnd_view.gd` (21 / 209), `stage/server/guide_tutorial_dlg_view.gd` (20 / 182), `stage/shop/inventory_wnd_view.gd` (19 / 451), `stage/shop/magic_box_and_reward_dlg_view.gd` (18 / 264), `social/minigame_care_dlg_view.gd` (18 / 268), `stage/login/login_security_dlg_view.gd` (17 / 235), `social/couple_dlg_view.gd` (16 / 273), `stage/shop/exchange_and_scroll_views.gd` (16 / 339), `stage/shop/shop_buy_present_dlg_view.gd` (15 / 352), `social/social_chat_friend_dlg_view.gd` (14 / 303), `stage/shop/pet_and_companion_wnd_view.gd` (12 / 251), `stage/server/game_option_dlg_view.gd` (11 / 249), `stage/shop/shop_special_market_dlg_view.gd` (11 / 321), `stage/result/rpg_mode_views.gd` (8 / 353). *(Ngoài ra `stage/result/game_result_dlg_view.gd` cũng có `0 sub_refs`.)*
3. **Nhóm tên `@orig_class` KHÔNG TỒN TẠI trong binary C:**
   - **Bịa hoàn toàn (0 kết quả trong toàn văn `ca_part1.c` + `ca_part2.c`):** `CLoginScreen`, `CPrepareStrategyBase`, `CPrepareStrategyBasic`, `CSlotListNormal`, `CShopSearchDlg`, `CUIDialog`, `CStageSkinMan`, `CUISkinRegistry`, `CUIItemSlot`, `CUIPanel` *(cùng nhóm `CUI*` đã liệt kê ở Mục 5)*.
   - **8 file `Client/sim/meta/*` đặt tên tự đoán (không có trong bảng vftable C):** `CEventWnd` (`event_wnd.gd`, trỏ `sub_662AEF` không có RTTI), `CQuestEventView` (`quest_event_view.gd`), `CCharDecoWnd` (`char_deco_wnd.gd`), `CMyInfoWnd` (`my_info_wnd.gd`, trỏ `sub_817366` không có RTTI), `CMyPageCharaWnd` (`my_page_chara_wnd.gd`, trỏ `sub_80B4F7` không có RTTI), `CSelectBoxDlg` (`select_box_dlg.gd`), `CUserInfoDlg` (`user_info_dlg.gd`; trong C chỉ có `CRPGUserInfoDlg`), `CShopTextDialog` (`shop_text_dialog.gd`; trong C chỉ có chuỗi `aShopTextDialog` tại `ca_part1.c:462833`).

### 8.3. Kiểm Toán 4 Lớp Loading Dialog Thật Trong C & Vai Trò Điều Hành Của `CWindowMan`

| Class Loading C thật | Kế thừa | Chủ sở hữu (`CStage` embed) | Vai trò của `CWindowMan` / `CMainWnd` | Trạng thái Godot |
| :--- | :--- | :--- | :--- | :--- |
| `CLoadingDlg` (`gc_26`, `sub_4C83A2`) | `CWnd` | `CLobbyStage` (`this+20148`), `CPrepareStage` (`this+56228`), `CHiddenCatchPrepareStage`, `CHiddenCatchGameStage` | Nằm trong cây cửa sổ `CWindowMan`; `CMainWnd::this[56]` (`CCommandQueue`) có `CCmdLobbyLoadingDlg` (`sub_932204`) kích hoạt luồng loading sảnh | **Đã port** (`ca_loading_dlg.gd`) |
| `CLoadingDlgEx` (`gc_43`, `sub_520CDC`) | `CDialogWnd` | `CHiddenCatchSinglePrepareStage` (`sub_4B320A`) | Đi trực tiếp qua vòng đời modal `CDialogWnd`/`CWindowMan` (`sub_A705CC`) | **Đã port** (`ca_loading_dlg_ex.gd`) |
| `CMoveAreaLoadingDlg` (`gc_44`, `sub_4C1183`) | `CDialogWnd` | `CLobbySquareStage` (`this+83866`, `sub_4E56DF`) | Đi trực tiếp qua vòng đời modal `CDialogWnd`/`CWindowMan` (`sub_A705CC`) | **Đã port** (`ca_move_area_loading_dlg.gd`) |
| `CConfusedFightLoading` (`gc_45`, `sub_6BD92E`) | `CWnd` | `CPrepareStage` (`this+56424`, `sub_6CF82B`) | `sub_6BD90B` gọi thẳng `CWindowMan::sub_A789C9` để chiếm Active Window và khóa input stage | **Đã port** (`ca_confused_fight_loading.gd`) |



