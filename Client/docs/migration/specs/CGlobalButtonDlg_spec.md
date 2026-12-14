# `CGlobalButtonDlg` & `CGlobalButtonMenuDlg`

## Behavior summary
`CGlobalButtonDlg` is the shared bottom navigation bar (`"Global Button Dialog"`) instantiated and managed by `CStageMan::EnsureGlobalDlg` (`0x00694E38`) across all lobby/pre-game stages (`stage_id >= 10`: `SelectServer` `10`, `Lobby` `11`, `Prepare` `12`, `Shop` `14`, `UserMarket` `19`, `LobbySquare` `20`, `MagicBookMarket` `21`).

Key original behaviors verified directly from `AnalizeVNClient/ca_unpacked.exe.i64` / `ca_part1.c`:
- **Feature-Flag Stub (`0x0040176C`, `ca_part1.c:475-478`):** `char sub_40176C() { return 0; }` ALWAYS returns `0` in this VN binary (MSVC `/OPT:ICF` folded disabled-feature getters).
  - Therefore `if ( !sub_40176C() && sub_40176C() )` in `sub_5E1C29` (`ca_part1.c:399220`) is **dead code (`1 && 0 == 0`)**: **`6003` (`GlobalUI/BtSquare`) and `6004` (`GlobalUI/BtLobby`) are NEVER created**, `v53` remains `0`, and **`6005` (`GlobalUI/BtUserMarket`) sits at `(212, 6)`** (NOT `(296, 6)`).
- **Dialog Rect & Background (`0x00E30CD8`, `0x005E4572`, `ca_part1.c:401091-401097`):**
  - Fixed screen rect `(0, 566, 800, 34)`.
  - Loads `LobbySquare/GlobalButtonDlg_Img_BG` (since `sub_40176C() == 0`; `GlobalUI/Dlg_Back` is the alternate branch) as its own `800x34` bar backdrop drawn by `CUIDialog::OnDraw` (`sub_A70510`).
  - `this[52]` loads `GlobalUI/GlobalBar`, which is a **`2x14`** (`offset: [-4, -6]`) vertical divider/separator sprite drawn next to `6006` (`BtCouponShop`), **NOT** the bar background.
- **Exact Core Always-Shown Button Count = 9 (`0x005E50CD`):**
  - `sub_5E316B` (`6035` `ToggleUI` at `(2, 4)`), `sub_5E1C29` (`6000`, `6001`, `6002`, `6005`), `sub_5E2E93` (`6011` `BtQuest` at `(551, 6)`), and `sub_5E229A` (`6012`, `6013`, `6014`).
  - All 9 buttons remain **visible** across every stage; stage transitions (`sub_5E3BD9`, `sub_5E01AA`, `sub_5DF8BA`, `sub_5DF916`, `sub_5DE026`) only toggle enabled/disabled state.
  - The empty middle span (`x = 250..551`) is reserved exclusively for conditional server-driven promo/event buttons (`6006`, `6007..6010`, `6016..6034`, `6037..6041`) which default to hidden (`sub_A71989(0)`). No non-C custom buttons are added in `LobbyStageView`.
- **Popup Menu (`CGlobalButtonMenuDlg`, `0x005DE0D8`, `0x004AD886`, `0x004ADE07`, `0x004AD4E5`, `0x004AD651`):**
  - Clicking `6000` (`GlobalUI/BtMenu`) toggles `CGlobalButtonMenuDlg` anchored at bottom-left (`x = 0`, directly above `y = 566`) with **exact 11 items (`0..10`)**:
    `0` Shop, `1` MyItem, `2` MyInfo (`profile`), `3` MyGuild (`guild`), `4` MyQuest (`quest`), `5` UserMarket (`market`), `6` Messenger, `7` Option, `8` Help (`guide`), `9` Back, `10` Exit.
  - `6009` (`GlobalUI/Bt_IconHelp`) is **NOT** placed on the bottom bar.

## Class / state (`CGlobalButtonDlg` -> `CACtrlGlobalBar` in `Client/view/ui/ca_ctrl_global_bar.gd`)

Evidence: Constructor `0x005E4572`, Destructor `0x005E49C9`, `OnInit` `0x005E568C`, `InitButtons` `0x005E50CD`, `InitLeftButtons` `0x005E1C29`, `InitRightButtons` `0x005E229A`, `InitQuestBtn` `0x005E2E93`, `InitToggleUIBtn` `0x005E316B`, `OnCommand` `0x005E1755`, `UpdateStageState` `0x005E3BD9`.

| Offset / Symbol | Original Field / Constant | Type | Value / Default | Godot Property (`CACtrlGlobalBar`) | Evidence |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `0x00E30CD8` | `dword_E30CD8` (dialog rect) | `RECT` | `(0, 566, 800, 34)` | `BAR_POS = Vector2(0, 566)`, `BAR_SIZE = Vector2(800, 34)` | `0x005E4572` (`ca_part1.c:401097`) |
| `0x005E4572` | Dialog BG sprite | `CSprite*` | `LobbySquare/GlobalButtonDlg_Img_BG` (fallback `GlobalUI/Dlg_Back`) | `_bg_sprite_res: CAImageResource` | `ca_part1.c:401091-401093` |
| `this+0xD0` (`this[52]`) | `m_pSprGlobalBar` | `CSprite*` | `GlobalUI/GlobalBar` (`2x14` separator) | *(not used as bar height or full background)* | `0x005E56B1`, `ca_part1.c:396948` |
| `this+0x2748` (`this[2514]`) | `m_pMenuDlg` | `CGlobalButtonMenuDlg*` | Created in `OnInit`, 11 entries, toggled by `6000` | `_menu_popup: PanelContainer` | `0x005E568C`, `0x005DE0D8`, `0x004ADE07` |

## Exact 9 Core Buttons (`0x005E50CD`)

| # | Control ID | Action Key | Original Sprite | Local Pos `(x, y)` | Screen Rect `(x, y, w, h)` | Evidence |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| 1 | `6035` | `"toggle_ui"` | `LobbySquare/GlobalButtonDlg_Bt_ToggleUI` | `(2, 4)` | `(2, 570, 14, 26)` (`2..16`) | `sub_5E316B` (`ca_part1.c:400049-400104`), `sub_5E020D` |
| 2 | `6000` | `"option"` (Menu) | `GlobalUI/BtMenu` | `(17, 6)` | `(17, 572, 72, 24)` (`17..89`) | `sub_5E1C29`, toggles `CGlobalButtonMenuDlg` (`0x005DE0D8`) |
| 3 | `6001` | `"back"` | `GlobalUI/BtBack` | `(101, 6)` | `(101, 572, 31, 24)` (`101..132`) | `sub_5E1C29` |
| 4 | `6002` | `"shop"` | `GlobalUI/BtShop` | `(144, 6)` | `(144, 572, 66, 24)` (`144..210`) | `sub_5E1C29` |
| 5 | `6005` | `"market"` | `GlobalUI/BtUserMarket` | `(212, 6)` | `(212, 572, 38, 24)` (`212..250`) | `sub_5E1C29` (`v53 + 212`, `v53 == 0` since `sub_40176C() == 0`) |
| 6 | `6011` | `"quest"` | `GlobalUI/BtQuest` | `(551, 6)` | `(551, 572, 66, 24)` (`551..617`) | `sub_5E2E93` (`ca_part1.c:399904-399962`) |
| 7 | `6012` | `"myitem"` | `GlobalUI/BtMyitem` | `(627, 6)` | `(627, 572, 67, 24)` (`627..694`) | `sub_5E229A` |
| 8 | `6013` | `"messenger"` | `GlobalUI/BtMessenger` | `(706, 6)` | `(706, 572, 31, 24)` (`706..737`) | `sub_5E229A` |
| 9 | `6014` | `"exit"` | `GlobalUI/BtExit` | `(749, 6)` | `(749, 572, 31, 24)` (`749..780`) | `sub_5E229A`, `sub_5E127D` (`WannaExitGame`) |

## Stage Enable Matrix (`0x005E3BD9`, `0x005E01AA`, `0x005DF8BA`, `0x005DF916`, `0x005DE026`)

All **9** core buttons remain **visible** on every stage below:

| Stage (`stage_key` / `stage_id`) | `toggle_ui` (`6035`) | `option` (`6000`) | `back` (`6001`) | `shop` (`6002`) | `market` (`6005`) | `quest` (`6011`) | `myitem` (`6012`) | `messenger` (`6013`) | `exit` (`6014`) |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `"server"` (`10`) | Disabled | Enabled | Enabled | Disabled | Disabled | Disabled | Disabled | Enabled | Enabled |
| `"lobby"` (`11`) | **Enabled** | Enabled | Enabled | Enabled | Enabled | Enabled | Enabled | Enabled | Enabled |
| `"lobby_square"` (`20`) | **Enabled** | Enabled | Enabled | Enabled | Enabled | Enabled | Enabled | Enabled | Enabled |
| `"prepare"` (`12`) | Disabled | Enabled | Enabled | Disabled | Disabled | Enabled | Enabled | Enabled | Enabled |
| `"shop"` (`14`) | Disabled | Enabled | Enabled | Disabled | Enabled | Enabled | Enabled | Enabled | Enabled |

## Test vectors (source: code-evidence)
1. **Dialog Geometry (`0x00E30CD8`, `0x005E568C`):**
   - `CACtrlGlobalBar.new("server")` -> `position == Vector2(0, 566)`, `size == Vector2(800, 34)` before and after `bind_assets()`.
2. **Exact 9 Core Buttons & Coordinates (`0x005E50CD`):**
   - `get_visible_bar_buttons().size() == 9` across `"server"`, `"lobby"`, `"lobby_square"`, `"prepare"`, `"shop"`.
   - `6035` (`toggle_ui`) at `(2, 4)`, `6005` (`market`) at `(212, 6)`, `6011` (`quest`) at `(551, 6)`.
   - `get_button("square") == null` and `get_button("guide") == null`.
   - Zero overlapping rects; all 9 buttons strictly inside `(0, 566, 800, 34)`.
3. **Stage Permissions (`0x005E3BD9`, `0x005E01AA`, `0x005DF8BA`):**
   - `"server"`: disables `toggle_ui`, `shop`, `market`, `quest`, `myitem` (and menu `profile`/`guild`); enables `option`, `back`, `messenger`, `exit`.
   - `"lobby"` / `"lobby_square"`: enables all 9 buttons including `6035` (`toggle_ui`).
   - `"prepare"`: disables `toggle_ui`, `shop`, `market`; enables `quest`, `myitem`, `messenger`, `back`, `exit`.
   - `"shop"`: disables `toggle_ui`, `shop`; enables `market`, `quest`, `myitem`, `messenger`, `back`, `exit`.
4. **Menu Popup (`0x005DE0D8`, `0x004ADE07`):**
   - Contains all 11 entries (`shop`, `myitem`, `profile`, `guild`, `quest`, `market`, `messenger`, `option`, `guide`, `back`, `exit`).
   - Pressing `6000` (`BtMenu`) toggles popup without emitting `"option"`; clicking popup items emits their action key and closes the popup.

## Functions covered (address list)
- `0x0040176C` `sub_40176C` (returns `0`, proves `6003`/`6004` dead code & `GlobalButtonDlg_Img_BG` selection)
- `0x00E30CD8` `dword_E30CD8` (`CGlobalButtonDlg` dialog rect `(0, 566, 800, 34)`)
- `0x005E4572` `CGlobalButtonDlg::CGlobalButtonDlg` (ctor, loads `LobbySquare/GlobalButtonDlg_Img_BG`)
- `0x005E49C9` `CGlobalButtonDlg::~CGlobalButtonDlg` (dtor)
- `0x005E568C` `CGlobalButtonDlg::OnInit` (loads `GlobalUI/GlobalBar` separator, calls `InitButtons`, creates `CGlobalButtonMenuDlg`)
- `0x005E50CD` `CGlobalButtonDlg::InitButtons`
- `0x005E316B` `CGlobalButtonDlg::InitToggleUIBtn` (`6035` `LobbySquare/GlobalButtonDlg_Bt_ToggleUI` at `(2, 4)`)
- `0x005E1C29` `CGlobalButtonDlg::InitLeftButtons` (`6000`, `6001`, `6002`, `6005` at `(212, 6)`)
- `0x005E2E93` `CGlobalButtonDlg::InitQuestBtn` (`6011` `GlobalUI/BtQuest` at `(551, 6)`)
- `0x005E229A` `CGlobalButtonDlg::InitRightButtons` (`6012`, `6013`, `6014`)
- `0x005E1755` `CGlobalButtonDlg::OnCommand`
- `0x005DE0D8` `CGlobalButtonDlg::ToggleMenuDlg`
- `0x005E01AA` / `0x005E020D` `CGlobalButtonDlg::EnableToggleUIBtn` / `OnToggleUI`
- `0x005E3BD9` `CGlobalButtonDlg::UpdateStageState`
- `0x005DE026` `CGlobalButtonDlg::EnableShopBtn`
- `0x005DF8BA` `CGlobalButtonDlg::EnableMyItemAndQuestBtns` (`6011`, `6012`, menu `MyItem`/`MyInfo`/`MyQuest`)
- `0x005DF916` `CGlobalButtonDlg::EnableMarketBtn`
- `0x005E127D` `CGlobalButtonDlg::ConfirmExitGame` (`WannaExitGame`)
- `0x004AD886` `CGlobalButtonMenuDlg::CGlobalButtonMenuDlg`
- `0x004ADE07` `CGlobalButtonMenuDlg::InitButtons` (11 entries `0..10`)
- `0x004AD4E5` `CGlobalButtonMenuDlg::OnCommand`
- `0x004AD651` `CGlobalButtonMenuDlg::Show`

## UNKNOWN
- Dynamic server-driven promotional event buttons (`6006` CouponShop, `6007..6010`, `6016..6034`, `6037..6041`) are hidden by default (`sub_A71989(0)`) and only appear when live server event flags enable them; the middle span (`x = 250..551`) remains clean/empty by default.
