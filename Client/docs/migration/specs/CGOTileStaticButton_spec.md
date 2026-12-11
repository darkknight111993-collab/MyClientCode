# `CGOTileStaticButton`

## Behavior summary
`CGOTileStaticButton` (`sizeof = 1128` bytes / `0x468` allocated at `0x0072E84E` and `0x004D9FD8`, primary vtable `0x00C37304`, secondary vtable `0x00C372FC`, inherits `CGOTileStatic` -> `CGOTileFixed` -> `CGOTile` -> `CGameObject`) is a static lobby/square tile that embeds an interactive `CUIButton` (`this+54`) and tooltip widget (`this+232`).
Before `SetupButton` (`0x005C1A6C`) activates `m_bButtonActive` (`this[44] = 1`), it draws as a normal `CGOTileFixed` (`0x005BEF4E`). Once activated, `StepAnim` advances state `1 -> 2` when animation completes (`v2 == 2`), `UpdateButtonLayout` (`0x005C16DC`) positions the button and tooltip from tile world coordinates + camera offset + `(offset_x, offset_y)`, and `Draw` (`0x005C1770`) renders the `CUIButton` + tooltip unless button state `== 1` (fallback to `CGOTileFixed::Draw`).

## Class / state (`CGOTileStaticButton` -> `GOTileStaticButton` in `Client/sim/tile/go_tile_static_button.gd`)

Extends `GOTileStatic` (`Client/sim/tile/go_tile_static.gd`).
Evidence: Constructor `0x005C189F`, Destructor `0x005C1802`, Deleting dtor `0x005C1878` (`0x005C1880`), `StepAnim` `0x005C168E`, `UpdateButtonLayout` `0x005C16DC`, `Draw` `0x005C1770`, `SetupButton` `0x005C1A6C`, vtable `0x00C37304`.

| Offset | Original Field | Type | Default (`0x005C189F`) | Godot Property | Evidence |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `this+0xB0` (`this[44]`) | `m_bButtonActive` | `int` (`bool`) | `0` (`1` in `0x005C1A6C`) | `button_active: bool` | `0x005C189F`, `0x005C1C10` |
| `this+0xB4..0xCC` (`this+45`) | `m_strButtonRes` | `std::string` | `""` (`"Square/%sBt"` / `"LobbySquare/%sBt"`) | `button_res: String` | `0x005C189F` |
| `this+0xD0` (`this[52]`) | `m_nOffsetX` | `int` | `0` (`a3` in `0x005C1A6C`) | `offset_x: int` | `0x005C189F`, `0x005C1BFF` |
| `this+0xD4` (`this[53]`) | `m_nOffsetY` | `int` | `0` (`a4` in `0x005C1A6C`) | `offset_y: int` | `0x005C189F`, `0x005C1C0A` |
| `this+0xD8..` (`this+54`) | `m_uiButton` | `CUIButton` | `sub_A7BFDD(this+54)` | `button_id: int` / `button_state: int` (headless state) | `0x005C189F`, `0x005C1B05` |
| `this+0x3A0..` (`this+232`) | `m_uiTooltip` | `CUIToolTip` | `sub_A7605C(this+232)` | `tooltip_enabled: bool`, `tooltip_key: String` | `0x005C189F`, `0x005C1B67` |
| `this+0x45C` (`this[279]`) | `m_nActionCode` | `int` | `-1` (`208` or `77`) | `action_code: int` | `0x005C189F`, `0x005C1A45` |
| `this+0x460` (`this[280]`) | `m_nTipOffsetX` | `int` | `0` (`-2` if tooltip set) | `tooltip_offset_x: int` | `0x005C189F`, `0x005C1BDA` |
| `this+0x464` (`this[281]`) | `m_nTipOffsetY` | `int` | `0` (`-5` if tooltip set) | `tooltip_offset_y: int` | `0x005C189F`, `0x005C1BE4` |

## Formulas and constants (with addresses)
1. **Constructor (`0x005C189F(this, int *a2)`):**
   - Calls `CGOTileStatic::CGOTileStatic(this)` (`0x005C157A`).
   - Searches template/source string `a2`: checks `"TileSquare/"` (`"Square/%sBt"`) and `"TileLobbySquare/"` (`"LobbySquare/%sBt"`).
   - Action code detection: `this[279] = 208` if `"SquareStaticBtFriendSearch"` found; `this[279] = 77` if `"SquareStaticBtGamePlay"` found (`0x005C1A43..0x005C1A45`).
2. **StepAnim (`0x005C168E` — vtable `+0x54`):**
   ```c
   v3 = sub_5BEF0C(this); // CGOTileFixed::StepAnimWithCounter (0x5c1692)
   if (this[44] && v3 == 2 && GetState() == 1) // 0x5c16b1
     SetStateAndReset(2); // 0x5c16b8 (vtable +0x5C)
   return v3;
   ```
3. **UpdateButtonLayout (`0x005C16DC`):**
   ```c
   sub_58D544(this, &pos); // tile world pos (v6, v7) (0x5c16ea)
   sub_6E3D50(this[36], edx, &cam); // camera offset (v8, v9) (0x5c16f9)
   bx = v6 + v8 + this[52];
   by = v7 + v9 + this[53];
   SetRect(this + 54, bx, by, w, h); // 0x5c1736
   SetPos(this + 232, bx + this[280], by + this[281]); // 0x5c176c
   ```
4. **Draw (`0x005C1770` — vtable `+0x1C`):**
   ```c
   if (!this[44]) return sub_5BEF4E(this, a2); // 0x5c177f, 0x5c17f5
   sub_5C16DC(this); // 0x5c1782
   if (sub_A7A169(this + 54) != 1) { // 0x5c17a1
     DrawButton(this + 54, a2); // 0x5c17b3
     if (sub_A726C0(this + 232)) sub_A74B82(this + 232, a2); // 0x5c17bc..0x5c17ce
   }
   if (sub_A7A169(this + 54) == 1) // 0x5c17e8..0x5c17f1
     return sub_5BEF4E(this, a2);
   ```
5. **SetupButton (`0x005C1A6C(this, btn_id, off_x, off_y)`):**
   - Initializes `CUIButton` (`this+54`) with `"Tile Static Button"` (`0x00C37440`), `id = btn_id` (`7000` at `0x004DA038` for DailyQuest, or `6001 + i` at `0x00876C4F`).
   - Configures tooltip (`this+232`): enabled (`sub_A726C7(..., 1)`), colors `RGB(0, 55, 119)` / `RGB(0, 255, 255)` (`0x005C1B28..0x005C1B42`).
   - If `button_res != "LobbySquare/SquareBtFishingBoardBt"` (`0x00C3741C`), loads `"GlobalUI/Glob_ToolTip"` with localized string `"LobbyFishing_BoardMsg"` (`0x00C37404`) and sets `this[280] = -2`, `this[281] = -5` (`0x005C1BDA..0x005C1BE4`); else disables tooltip (`sub_A726C7(..., 0)` at `0x005C1BF7`).
   - Sets `this[52] = off_x`, `this[53] = off_y`, `this[44] = 1`, calls `sub_5C16DC(this)`.

## Flow / state machine
- **Factory (`sub_72E66B` at `0x0072E84E`):** Allocated (`0x468` bytes) when tile template name starts with `"TileSquare/SquareStaticBt"` or `"TileLobbySquare/SquareBt"` (`sub_72E6BE..0x0072E85F`).
- **Lifecycle:**
  - `INACTIVE` (`button_active == false`): behaves like `GOTileStatic` (`InitStatic` `0x005C1611`, `Draw` falls through to `CGOTileFixed::Draw`).
  - `ACTIVE` (`button_active == true`, after `setup_button(btn_id, off_x, off_y)`): `step_anim()` delegates to `CGOTileFixed::StepAnimWithCounter` (`0x005BEF0C`); if `anim_result == 2` (`ANIM_END`) while `state == 1`, transitions `state -> 2`.

## Enum mappings
- `MapEnums.ETileType.TILE_STATIC` (`1`).
- No `ESwitch_*` enums require promotion.

## Test vectors (source: code-evidence)
1. **Default Constructor (`0x005C189F`):**
   - `GOTileStaticButton.new("TileSquare/SquareStaticBtFriendSearch")` -> `button_active == false`, `action_code == 208`, `offset_x == 0`, `offset_y == 0`.
   - `GOTileStaticButton.new("TileSquare/SquareStaticBtGamePlay")` -> `action_code == 77`.
2. **SetupButton (`0x005C1A6C`):**
   - `b.setup_button(6001, 4, -8)` on `"Square/SquareStaticBtNormal"` -> `button_active == true`, `button_id == 6001`, `offset_x == 4`, `offset_y == -8`, `tooltip_enabled == true`, `tooltip_offset_x == -2`, `tooltip_offset_y == -5`.
   - `b.setup_button(6002, 0, 0)` on `"LobbySquare/SquareBtFishingBoardBt"` -> `tooltip_enabled == false`, `tooltip_offset_x == 0`, `tooltip_offset_y == 0`.
3. **StepAnim Transition (`0x005C168E`):**
   - With `button_active == true`, `state == 1`, and `StepAnimWithCounter` returning `2` (`ANIM_END`), `step_anim()` sets `state = 2`.

## Functions covered (address list)
- `0x005C189F` `CGOTileStaticButton::CGOTileStaticButton` (ctor)
- `0x005C1802` `CGOTileStaticButton::~CGOTileStaticButton` (dtor), `0x005C1878` (`0x005C1880`) deleting dtor
- `0x005C168E` `CGOTileStaticButton::StepAnim` (`vftable+0x54`)
- `0x005C16DC` `CGOTileStaticButton::UpdateButtonLayout`
- `0x005C1770` `CGOTileStaticButton::Draw` (`vftable+0x1C`)
- `0x005C1A6C` `CGOTileStaticButton::SetupButton`
- `0x00C37304` `??_7CGOTileStaticButton@@6B@` (vftable)
- Callers: `0x0072E66B` (`0x0072E85F`), `0x0044EC88` (`0x0044ECB0`), `0x004D9F82` (`0x004DA038`), `0x00876BDE` (`0x00876C4F`)

## UNKNOWN
1. **UNKNOWN:** Click event callback / packet routing from embedded `CUIButton` (`this+54`, `this[2]` secondary vtable `0x00C372FC` / `this[279]` action codes `208` / `77` vs button IDs `6001+i` / `7000`) — handled outside `0x005C1600..0x005C1D00` in Square/Lobby stage UI handlers.
2. **R2 `view/` evaluation:** `Yes` (gated) — `CGOTileStaticButton` renders an interactive `CUIButton` (`this+54`) and `CUIToolTip` (`this+232`) in screen coordinates (`0x005C16DC`, `0x005C1770`); keep state/offsets/action codes in `Client/sim/tile/go_tile_static_button.gd` and defer Godot `Button`/tooltip Control rendering to a thin `Client/view/` adapter when Square/Lobby UI is ported.
