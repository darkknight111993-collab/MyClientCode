# Task 22: Fix Shared Bottom Navigation Bar (`CGlobalButtonDlg` -> `CACtrlGlobalBar`)

## Scope (IDA Pro `ca_unpacked.exe.i64`)
- `CGlobalButtonDlg`: `0x005E4572` (ctor), `0x005E49C9` (dtor), `0x005E568C` (`OnInit`), `0x005E50CD` (`InitButtons`), `0x005E1C29` (left core buttons), `0x005E229A` (right core buttons), `0x005E1755` (`OnCommand`), `0x005E3BD9` (`UpdateStageState`), `0x005DE026` (`EnableShopBtn`), `0x005DF8BA` (`EnableMyItemBtn`), `0x005DF916` (`EnableMarketBtn`), `0x005E0EB5` (lobby middle buttons), `0x00E30CD8` (dialog rect `(0, 566, 800, 34)`).

## Allowed Files to Edit
- `Client/view/ui/ca_ctrl_global_bar.gd`
- `Client/view/stage/server/select_server_stage_view.gd`
- `Client/view/stage/lobby/lobby_stage_view.gd`
- `Client/view/stage/shop/shop_stage_view.gd`
- `Client/tests/ui/test_ui_framework.gd`

## Expected Spec File
- `Client/docs/migration/specs/CGlobalButtonDlg_spec.md`

## Root Causes to Fix
1. **Bar position & height (`ca_ctrl_global_bar.gd`):** Do NOT set `_bar_height` or `position.y` from `GlobalUI/GlobalBar` (`2x14` sprite). Keep `position = Vector2(0.0, 566.0)` and `size = Vector2(800.0, 34.0)` matching `0x00E30CD8`. Only draw fallback bar rect when no stage background is present.
2. **Button layout & overlap (`ca_ctrl_global_bar.gd`):**
   - Remove `6009` (`guide` / `GlobalUI/Bt_IconHelp`) from `x = 662.0` where it overlaps `6012` (`BtMyitem`, `x = 627..694`). Update `myitem` `fallback_size` to `Vector2(67.0, 24.0)`.
   - Align `BUTTON_SPECS` to IDA (`y = 6.0` inside bar, i.e. screen `y = 572`): `option` (`6000`, `x=17`), `back` (`6001`, `x=101`), `shop` (`6002`, `x=144`), `square` (`6003`, `x=222`, hidden/disabled outside lobby if needed), `market` (`6005`, `x=296`), `myitem` (`6012`, `x=627`), `messenger` (`6013`, `x=706`), `exit` (`6014`, `x=749`).
3. **Stage wiring (`select_server_stage_view.gd`, `lobby_stage_view.gd`, `shop_stage_view.gd`):**
   - `lobby_stage_view.gd`: Remove duplicate `_btn_mid_square` (or route `square` through `_global_bar`) and constrain `_relayout_mid_global_bar()` to `x = 340..620`, `y = 569` so it never collides with `market` (`296..334`) or `myitem` (`627..694`).
   - `select_server_stage_view.gd` & `shop_stage_view.gd`: Ensure `configure_for_stage("server")` / `configure_for_stage("shop")` matches `sub_5E3BD9` (`shop`/`myitem`/`market` disabled on `server`; `shop` disabled on `shop`; `square` hidden on `server`/`shop`) without clipping or overlapping buttons.

## Acceptance Criteria
1. `CACtrlGlobalBar` has `position == Vector2(0, 566)` and `size == Vector2(800, 34)` both before and after `bind_assets(img_lib)`.
2. No two visible buttons in `CACtrlGlobalBar` (or in `LobbyStageView`'s middle bar) have intersecting `Rect2`s on `"server"`, `"lobby"`, or `"shop"`.
3. Every visible button's screen rect fits strictly inside `Rect2(0, 566, 800, 34)` (`y >= 566`, `y + h <= 600`).
4. Headless tests pass:
   ```powershell
   Godot_v4.7.2-stable_win64_console.exe --headless --path Client --script res://tests/run_tests.gd
   ```

## Golden Test Cases Needed
- Record 3 screenshots / button-rect dumps from the original client (`ca_unpacked.exe`) at `y = 566..600` into `Client/docs/migration/golden/`:
  - `global_bar_select_server.json` (or `.png`)
  - `global_bar_lobby.json` (or `.png`)
  - `global_bar_shop.json` (or `.png`)
