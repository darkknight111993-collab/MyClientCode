# `CComponentAddOnSpecialTile`

## Behavior summary
`CComponentAddOnSpecialTile` (vtable `0x00C1BDBC`, inherits `IComponentAddOn` `0x007BD32F` with component ID `5`) is a match stage add-on component used in Olympic/special-tile game modes (`131`, `134`).
During `OnInit` (`0x00485319`), it binds the map's special-tile list (`this[4]`), resets per-bomber trigger flags/sets (`this+24`, `this+112`), and loads 5 Olympic HUD badge sprites (`"bnbolympic/Olympic_Count_Blue"`, `"_Green"`, `"_Yellow"`, `"olympic_Count_Left_Back"`, `"_Right_Back"`).
During `Step` (`0x004858DA`), it executes `CheckType1` (`0x0048552E`, type `1` -> emits packet `215` subcode `0` once per bomber) and `CheckType2` (`0x00485759`, type `2` -> deduplicates tile ID in per-bomber set `this+112` and emits packet `215` subcode `1`).
During `Draw` (`0x00484A05` -> `0x0048465B`), when stage mode is `131` or `134`, it renders the left/right Olympic panel backgrounds at `(20, 526)` / `(354, 526)` and formats each team's `CGameClock` elapsed milliseconds (`this[team + 7]`) as `MM:SS.cc` using `"Olympic_Count_Blue/Green/Yellow"` at `(119, 533)` and `(361, 533)`.

## Class / state (`CComponentAddOnSpecialTile` -> `ComponentAddOnSpecialTile` in `Client/sim/tile/component_add_on_special_tile.gd`)

Extends `RefCounted` (`IComponentAddOn` base, component ID `5` at `this[3]`).
Evidence: Constructor `0x00485A26`, Destructor `0x00485A6C`, Deleting dtor `0x00485AB9`, `OnInit` `0x00485319`, `Step` `0x004858DA`, `CheckType1` `0x0048552E`, `CheckType2` `0x00485759`, `Draw` `0x00484A05`, `InitSets` `0x004859CE`, Base ctor `0x007BD32F`, vtable `0x00C1BDBC`.

| Offset | Original Field | Type | Default (`0x00485A26`) | Godot Property | Evidence |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `this+0x0C` (`[3]`) | `m_nComponentId` | `int` | `5` (`sub_7BD32F(this, 5)`) | `component_id: int = 5` | `0x00485A26`, `0x007BD345` |
| `this+0x10` (`[4]`) | `m_pSpecialTileMap` | `void*` | `0` (`sub_723F15` in `OnInit`) | `special_tiles: Array` | `0x00485A26`, `0x00485319` |
| `this+0x14` (`[5]`) | `m_pExtraObj` | `void*` | `0` | *(optional resource)* | `0x00485A26`, `0x00485A9A` |
| `this+0x18..0x1B` (`+24`) | `m_bTriggeredType1[]` | `uint8[]` | `0` (`*(_WORD*)(this+24)=0` in `OnInit`) | `type1_triggered: Array[bool]` | `0x0048537D`, `0x00485556` |
| `this+0x1C..0x3B` (`[7..14]`) | `m_nTeamElapsedMs[8]` | `uint32[8]` | `0` (`memset(this+28, 0, 0x40)`) | `team_elapsed_ms: Array[int]` | `0x00485388`, `0x004855A5`, `0x00484A92` |
| `this+0x5C..0x6C` (`[23..27]`) | `m_pOlympicSprites[5]` | sprite ptrs | loaded in `OnInit` | *(view/HUD only)* | `0x00485319`, `0x00484A05` |
| `this+0x70..` (`this+28`) | `m_setVisitedType2[8]` | `std::set<int>[8]` | `sub_4859CE` | `type2_visited_ids: Array[Dictionary]` | `0x00485A26`, `0x004857FF` |

## Formulas and constants (with addresses)
1. **Constructor (`0x00485A26`):**
   - Calls `IComponentAddOn::IComponentAddOn(this, 5)` (`0x007BD32F`), sets `this[4] = 0`, `this[5] = 0`, initializes `std::set` array via `sub_4859CE(this + 28)`.
2. **CheckType1 (`0x0048552E`):**
   - Loops `idx = 0 .. bomber_count - 1` (`sub_99AEE3(dword_E60880)` at `0x00485546`):
   - Skips if `type1_triggered[idx] != 0` (`0x00485556`).
   - Fetches bomber (`sub_6E5C77`), reads `team = (*(bomber + 1524) + 40)()` (`0x0048558B`), and stores `CGameClock` elapsed ms `sub_6E1F1C(host)` (`0x006E1F1C` -> `sub_6E19F6(host + 490519)` at `0x00485595`) into `this[team + 7]` (`team_elapsed_ms[team]` at `0x004855A5`).
   - Computes bomber grid coordinates `(grid_row, grid_col)` via `sub_58D585(bomber)` (`0x0058D585`: `sub_414543(bomber + 88) / 40 = m_nY / 40`) and `sub_58D594(bomber)` (`0x0058D594`: `sub_414543(bomber + 76) / 40 = m_nX / 40`) at `0x004855B2..BD`.
   - Iterates 16-byte special-tile entries `{int row, int col, int type, int id}` from `sub_484C13(sub_402123(this[4]))` (`v21 += 16` at `0x00485665`) where `entry[2] == 1` (`0x004855EA`), testing exact grid `(row, col)` equality via `sub_A21090(&pt, entry)` (`0x00A21090`: `*this == *a2 && this[1] == a2[1]`, `0x004855F0`).
   - On hit: reads `elapsed_ms = this[team + 7]` (`0x0048560C`), sets `type1_triggered[idx] = 1` (`0x0048561A`), and emits packet `215`:
     `[opcode = 215, subcode = 0 (byte), bomber_slot_id (byte), elapsed_ms (int)]` (`0x0048561F..0x00485660`).
3. **CheckType2 (`0x00485759`):**
   - Loops `idx = 0 .. bomber_count - 1` (`0x00485774`).
   - Computes bomber grid `(grid_row, grid_col)` via `sub_58D585` (`m_nY / 40`) and `sub_58D594` (`m_nX / 40`) at `0x004857B3..BE`, and tests exact `(row, col)` equality via `sub_A21090` (`0x004857EC`) against 16-byte `{row, col, type, id}` entries where `entry[2] == 2`.
   - If `tile_id = entry[3]` (`0x004857FF`) is NOT in `type2_visited_ids[idx]` (`0x00485817`):
     - Inserts `tile_id` into `type2_visited_ids[idx]` (`0x0048582F`).
     - Emits packet `215`: `[opcode = 215, subcode = 1 (byte), bomber_slot_id (byte), tile_id (int), grid_row (int), grid_col (int)]` (`0x0048583C..0x00485893`; `0x00485869..7F` writes `v22 = tile_id`, `v17 = grid_row`, `v18 = grid_col`).
4. **OnInit (`0x00485319`) & Draw (`0x00484A05` -> `0x0048465B`):**
   - `OnInit` (`0x0048538A..0x004853F2`) loads 5 sprites: `this[23]` `"bnbolympic/Olympic_Count_Blue"`, `this[24]` `"bnbolympic/Olympic_Count_Green"`, `this[25]` `"bnbolympic/Olympic_Count_Yellow"`, `this[26]` `"bnbolympic/olympic_Count_Left_Back"`, `this[27]` `"bnbolympic/olympic_Count_Right_Back"`.
   - `Draw` (`0x00484A05`, vtable `+0x10`): only draws when stage mode (`sub_8E9982`) is `131` or `134` (`0x00484A24..30`). For `v12 = 0 .. bomber_count - 1`:
     - `v12 == 0`: draws `this[26]` (`"bnbolympic/olympic_Count_Left_Back"`) at `(20, 526)` (`0x00484A81..8B`), then calls `sub_48465B(this, surface, 119, 533, this[team + 7], 0)` (`0x00484A90..99`).
     - `v12 != 0`: draws `this[27]` (`"bnbolympic/olympic_Count_Right_Back"`) at `(354, 526)` (`0x00484A9B..A8`), then calls `sub_48465B(this, surface, 361, 533, this[team + 7], 1)` (`0x00484AAD..BE`).
   - `DrawTimerDigits` (`0x0048465B(this, surface, x, y, elapsed_ms, color_idx)`):
     - Selects digit sprite: `color_idx == 0` -> `this[23]` (`Olympic_Count_Blue`), `1` -> `this[24]` (`Olympic_Count_Green`), `2` -> `this[25]` (`Olympic_Count_Yellow`).
     - Formats `elapsed_ms`: `total_sec = elapsed_ms / 1000`, `ms_rem = elapsed_ms % 1000`, `minutes = total_sec / 60`, `seconds = total_sec % 60`.
     - Draws 9 sprite frames at `y`: `(x, 0)`, `(x, minutes / 10)`, `(x + 22, minutes % 10)`, `(x + 41, 10)`, `(x + 61, seconds / 10)`, `(x + 83, seconds % 10)`, `(x + 103, 11)`, `(x + 122, ms_rem / 100)`, `(x + 144, (ms_rem % 100) / 10)` (`0x00484697..0x00484769`).

## Flow / state machine
- **Per-Tick (`Step` `0x004858DA`):** If `special_tiles != null && host != null`, runs `check_type1()` then `check_type2()`, returning emitted packet payloads (`opcode 215`) via callback/event list for headless testing.

## Enum mappings
- Game modes referenced in `0x00484A05`: `131`, `134` (Olympic modes — no enum in `Client/data/enums/` promoted here unless already present).
- Special tile entry types: `1` (one-shot capture per bomber), `2` (unique tile ID waypoint/trigger per bomber).

## Test vectors (source: code-evidence)
1. **Default Constructor (`0x00485A26`):**
   - `var c = ComponentAddOnSpecialTile.new()` -> `c.component_id == 5`.
2. **Type-1 One-Shot Capture (`0x0048552E`):**
   - Special tile `{row: 1, col: 1, type: 1, id: 10}`, bomber `0` (`team = 0`) at pixel `(50, 50)` -> grid `(row = 1, col = 1)`, `clock_ms = 12345`: first `step()` stores `team_elapsed_ms[0] = 12345`, emits `{opcode: 215, subcode: 0, slot_id: 0, elapsed_ms: 12345}`, and sets `type1_triggered[0] = true`; second `step()` at `(50, 50)` emits nothing.
3. **Type-2 Deduplicated Tile Trigger (`0x00485759`):**
   - Special tile `{row: 1, col: 2, type: 2, id: 7}`, bomber `0` at pixel `(90, 50)` -> grid `(row = 1, col = 2)`: first `step()` emits `{opcode: 215, subcode: 1, slot_id: 0, tile_id: 7, grid_row: 1, grid_col: 2}`; second `step()` at `(90, 50)` emits nothing for `tile_id = 7`.

## Functions covered (address list)
- `0x00485A26` `CComponentAddOnSpecialTile::CComponentAddOnSpecialTile` (ctor), `0x007BD32F` `IComponentAddOn` base ctor
- `0x00485A6C` `~CComponentAddOnSpecialTile` (dtor), `0x00485AB9` deleting dtor, `0x004859CE` `InitSets`
- `0x00485319` `CComponentAddOnSpecialTile::OnInit` (`vftable+0x04`)
- `0x004858DA` `CComponentAddOnSpecialTile::Step` (`vftable+0x08`)
- `0x0048552E` `CheckType1`, `0x00485759` `CheckType2`
- `0x00484A05` `CComponentAddOnSpecialTile::Draw` (`vftable+0x10`), `0x0048465B` `DrawTimerDigits`
- `0x0058D585` `GetGridRow`, `0x0058D594` `GetGridCol`, `0x00A21090` `GridPosEquals`, `0x006E1F1C` / `0x006E19F6` `CGameClock::GetElapsedMs`
- `0x00C1BDBC` `??_7CComponentAddOnSpecialTile@@6B@` (vtable)

## UNKNOWN
1. None for `CComponentAddOnSpecialTile` tile entry layout (`16`-byte `{row, col, type, id}` verified via `0x00485665`, `0x0048589B`, `0x00A21090`), `CGameClock` ms (`0x006E1F1C`), or Olympic HUD rendering (`0x00484A05`, `0x0048465B`).
2. **R2 `view/` evaluation:** `Yes` (gated) — `Draw` (`0x00484A05`) renders Olympic HUD sprites (`"bnbolympic/Olympic_Count_*"`) at `(119, 533)` and `(361, 533)`; keep special-tile collision, deduplication, and packet `215` events in `Client/sim/tile/component_add_on_special_tile.gd`, and defer HUD rendering to a `Client/view/` adapter when Olympic HUD is implemented.
