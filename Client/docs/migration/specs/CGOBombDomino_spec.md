# `CGOBombDomino`

## Behavior summary
`CGOBombDomino` (`sizeof = 592` bytes / `0x250` per pool allocator `0x0087439E`, primary vtable `0x00C76054`, `IEffectRegister` sub-vtable `0x00C76048`, `CSensorTrigger` sub-vtable `0x00C76028`, `CDominoText` sub-vtable `0x00C76020`, ctor `0x00875FE9`, dtor `0x008760A3`, deleting dtor `0x008760F1` / `0x0087608D`, RTTI `0x00E47BE8`) is the Square/Domino minigame numbered bomb subclass of **`CGOBomb`**.
- **Multiple Inheritance (`0x00875FE9`):** Inherits **`CGOBomb`** (`sub_58FFBE(this)`, `552` bytes) and embeds **`CDominoText`** at `this+552` / `+0x228` (`this[138]`, `??_7CDominoText@@6B@` `0x00C75FE0`), plus `CBombOwnerDomino` (`0x00874342`) tracks both pointers (`this[17][i] = bomb`, `this[57][i] = bomb + 552`).
- **Domino Initialization (`0x00875FE9`):** Sets `mode_flag_100 = 0` via `sub_5902EF(this, 0)`, initializes `this+556 = 0` (`u8`), `this+572 = 0`, `this+576 = 15`, and loads two tooltip textures `"Square/SQ_DominoToolTip00"` (`this+584`) and `"Square/SQ_DominoToolTip01"` (`this+588`).
- **Domino Label Render (`0x008761FB` -> `0x00876110`):** Calls `CGOBomb::Render` (`0x00591CE3`), then queries `CDominoText` label (`sub_8744A9(this + 138)` -> `std::string`). If non-empty (`len > 0`):
  - Selects wide tooltip `"Square/SQ_DominoToolTip00"` (`this[146]`) at `(pos_x - 4, pos_y - 66)` when `len >= 4`, or narrow tooltip `"Square/SQ_DominoToolTip01"` (`this[147]`) at `(pos_x + 2, pos_y - 66)` when `len < 4`.
  - Draws centered cyan-blue text (`RGB(0, 255, 255)` via `sub_A2A5E0(0, 255, 255)`, outline `-16777216` = `0xFF000000`) at `(pos_x - text_width / 2 + 20, pos_y - 60)`.

## Class / state (`CGOBombDomino` -> `GOBombDomino` in `Client/sim/bomb/go_bomb_domino.gd`)

Extends `GOBomb` (`Client/sim/bomb/go_bomb.gd`) and composes `CDominoText` state (`domino_text: String`, tooltip assets, layout rules) inline (`CDominoText` is a `"Decompile Scan"` helper, not a standalone ported class).
Evidence: `0x00875FE9` (ctor), `0x008760A3` (dtor), `0x008760F1` (deleting dtor), `0x008761FB` (`Render`), `0x00876110` (`RenderDominoText`), `0x00874342` (pool allocator `0x250`), `0x00C76054` / `0x00C76020` (vtables).

| Offset | Original Field | Type | Default (`0x00875FE9`) | Godot Property | Evidence |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `this+0x00..0x227` | `CGOBomb` | base (`552B`) | `sub_58FFBE(this)` | *(inherited)* | `0x00875FFA` |
| `this+0x228` (`+138`) | `CDominoText::vftable` | `void**` | `0x00C76020` | *(composed text helper)* | `0x0087600A`, `0x0087603E` |
| `this+0x22C..0x243` (`+139..+144`) | `m_dominoText` | `uint8` / `std::string` | `""` (`0` at `+556`, `0` at `+572`, `15` at `+576`) | `domino_text: String = ""` | `0x00876010..1D`, `0x008744A9` |
| `this+0x248` (`+146`) | `m_pTooltipWide` | `CUITexture*` | `"Square/SQ_DominoToolTip00"` | `tooltip_wide_asset: String = "Square/SQ_DominoToolTip00"` | `0x00876061`, `0x00876166` |
| `this+0x24C` (`+147`) | `m_pTooltipNarrow` | `CUITexture*` | `"Square/SQ_DominoToolTip01"` | `tooltip_narrow_asset: String = "Square/SQ_DominoToolTip01"` | `0x00876073`, `0x00876172` |

## Formulas and constants (with addresses)
1. **Tooltip Asset & Offset Selection (`0x00876164..7C`):**
   - If `domino_text.length() < 4`: texture `"Square/SQ_DominoToolTip01"`, offset `(+2, -66)` relative to `(pos_x, pos_y)`.
   - If `domino_text.length() >= 4`: texture `"Square/SQ_DominoToolTip00"`, offset `(-4, -66)` relative to `(pos_x, pos_y)`.
2. **Text Draw Coordinates & Color (`0x0087618A..DF`):**
   - Text color: `RGB(0, 255, 255)` (`0x0087618A`), outline/shadow: `0xFF000000` (`-16777216` at `0x00876198`).
   - Draw origin: `(pos_x - text_width / 2 + 20, pos_y - 60)` (`0x008761BC..DF`).

## Flow / state machine
- **Init (`0x00875FE9`):** calls `CGOBomb` ctor -> resets `mode_flag_100 = 0` -> binds `"Square/SQ_DominoToolTip00"` & `"Square/SQ_DominoToolTip01"`.
- **Render (`0x008761FB`):** `CGOBomb::Render` (`0x00591CE3`) -> `RenderDominoText` (`0x00876110`) if `domino_text` non-empty.

## Enum mappings
- Inherits `CGOBomb` enums.
- **R2 `view/` evaluation:** `No` separate `view/` file required in M4 (`GOBombView` handles `GOBomb` hierarchy; Domino tooltip rendering is driven by `domino_text` metadata when Square/Domino mode view is wired in M10/M16).

## Test vectors (source: code-evidence)
1. **Defaults & Mode Flag (`0x00875FE9`):**
   - `var d := GOBombDomino.new()` -> `d is GOBomb == true`, `d.mode_flag_100 == 0`, `d.domino_text == ""`, `d.tooltip_wide_asset == "Square/SQ_DominoToolTip00"`, `d.tooltip_narrow_asset == "Square/SQ_DominoToolTip01"`.
2. **Tooltip Layout Rule (`0x00876164..7C`):**
   - `d.domino_text = "12"` (`len=2 < 4`) -> narrow tooltip `"Square/SQ_DominoToolTip01"`, offset `Vector2i(2, -66)`.
   - `d.domino_text = "1234"` (`len=4 >= 4`) -> wide tooltip `"Square/SQ_DominoToolTip00"`, offset `Vector2i(-4, -66)`.

## Functions covered (address list)
- `0x00875FE9` `CGOBombDomino::CGOBombDomino` (ctor), `0x008760A3` `~CGOBombDomino` (dtor), `0x008760F1` / `0x0087608D` deleting dtor
- `0x008761FB` `Render` (`vftable+0x1C`), `0x00876110` `RenderDominoText`
- `0x00875F9F` `CDominoText::~CDominoText`, `0x008744A9` `CDominoText::GetText`
- `0x00874342` (`CBombOwnerDomino` pool allocator confirming `sizeof = 0x250`)
- `0x00C76054`, `0x00C76048`, `0x00C76028`, `0x00C76020` (vtables)

## UNKNOWN
1. **UNKNOWN:** Any setter methods on `CDominoText` (`0x00C75FE0`) that populate `domino_text` from `CDominoMan` (`0x00875E27`, ported in M10).
