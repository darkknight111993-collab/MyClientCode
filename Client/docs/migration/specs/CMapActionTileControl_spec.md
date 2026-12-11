# `CMapActionTileControl`

## Behavior summary
`CMapActionTileControl` (vtable `0x00C5F458`, inherits `CMapAction` `0x007DF4EE`) is a scriptable map action that parses `<... tiletype="..." col="..." row="..." state="..." repeat="..." />` XML attributes (`0x00776F14`) and, when executed (`0x00776E2D`), emits network packet opcode `125` (subcode `36`) carrying the owning `CGONpcObject`'s ID and the 5 integer control fields to update a target tile's state on the stage/server.

## Class / state (`CMapActionTileControl` -> `MapActionTileControl` in `Client/sim/tile/map_action_tile_control.gd`)

Extends `MapAction` (`Client/sim/tile/map_action.gd`).
Evidence: Constructor `0x00776DA9`, Destructor `0x00776DE7`, `ParseXML` `0x00776F14`, `Execute` `0x00776E2D`, `Update` `0x00776E0B`, vtable `0x00C5F458`.

| Offset | Original Field | Type | Default (`0x00776DA9`) | Godot Property | Evidence |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `this+0x1C` (`[7]`) | `m_nTileType` | `int` | `-1` (`1` if `"static"`) | `tile_type: int` | `0x00776DA9`, `0x00777287..A8` |
| `this+0x20` (`[8]`) | `m_nCol` | `int` | `-1` | `col: int` | `0x00776DA9`, `0x00776F14` |
| `this+0x24` (`[9]`) | `m_nRow` | `int` | `-1` | `row: int` | `0x00776DA9`, `0x00776F14` |
| `this+0x28` (`[10]`) | `m_nState` | `int` | `-1` | `target_state: int` | `0x00776DA9`, `0x00776F14` |
| `this+0x2C` (`[11]`) | `m_nRepeat` | `int` | `0` | `repeat: int` | `0x00776DA9`, `0x00776F14` |

## Formulas and constants (with addresses)
1. **Constructor (`0x00776DA9`):**
   ```c
   CMapAction::CMapAction(this); // sub_7DF4EE
   this[11] = 0;                 // repeat = 0
   *this = &CMapActionTileControl::`vftable'; // 0x00C5F458
   this[7] = -1; this[8] = -1; this[9] = -1; this[10] = -1;
   ```
2. **ParseXML (`0x00776F14` — vtable `+0x0C`, returns `bool`):**
   - Calls `CMapAction::ParseXML(this, a2, a3)` (`0x007DF557`); if false, immediately returns `false` (`0`, `xor eax, eax` at `0x00776F36`).
   - Parses XML attributes: `"tiletype"` (`sub_7DF876`), `"col"` (`this[8]`), `"row"` (`this[9]`), `"state"` (`this[10]`, all 3 via `sub_7DF63C` at `0x007771FF`), and optional `"repeat"` (`this[11]` via `sub_7DF7CD`, defaults to `0` at `0x0077727F`). If any of `"tiletype"`, `"col"`, `"row"`, `"state"` fails to parse, cleans up and returns `false` (`0` at `0x0077709A..0x00777105`).
   - Tile type check (`0x00777287..0x007772B0`): if `tiletype == "static"` -> `this[7] = 1`; else `this[7] = -1`.
   - **Return value (`0x007772AC..0x0077738E`):** Returns `true` (`1`, `mov esi, ebx` at `0x0077738E`) **ONLY** when all 4 required attributes parse AND `tiletype == "static"` (`this[7] == 1`). When `this[7] == -1` (`tiletype != "static"`), sets `eax = 0` (`mov eax, esi` at `0x00777324`) and returns `false`.
3. **Execute (`0x00776E2D` — vtable `+0x10`):**
   - RTTI-casts `this[2]` (`CScriptObject` -> `CGONpcObject`).
   - Packs struct `[this[7], this[8], this[9], this[10], this[11]]`.
   - If running as host/authority: sends packet opcode `125` with `(npc_id, subcode = 36, packed_tile_control_struct)`.
4. **Update (`0x00776E0B` — vtable `+0x14`):**
   - Returns `0` (`return 0`).

## Flow / state machine
- **Parse:** `parse_xml(attrs)` populates `tile_type` (`"static" -> 1`, else `-1`), `col`, `row`, `target_state`, `repeat`, returning `true` only when `"tiletype"`, `"col"`, `"row"`, `"state"` parse and `tiletype == "static"` (`false` otherwise).
- **Execute:** If host & owner NPC valid, returns/emits `{opcode: 125, npc_id, subcode: 36, tile_type, col, row, target_state, repeat}`; `update()` returns `0`.

## Enum mappings
- `tiletype == "static"` -> `1` (`MapEnums.ETileType.TILE_STATIC`), otherwise `-1`.

## Test vectors (source: code-evidence)
1. **Default Constructor (`0x00776DA9`):**
   - `var a = MapActionTileControl.new()` -> `tile_type == -1, col == -1, row == -1, target_state == -1, repeat == 0`.
2. **ParseXML (`0x00776F14`):**
   - `a.parse_attributes({"tiletype": "static", "col": "5", "row": "3", "state": "2", "repeat": "1"})` -> returns `true`, `tile_type == 1, col == 5, row == 3, target_state == 2, repeat == 1`.
   - `a.parse_attributes({"tiletype": "other", "col": "1", "row": "2", "state": "0"})` -> returns `false`, `tile_type == -1, repeat == 0`.
   - `a.parse_attributes({"tiletype": "static", "col": "1", "row": "2"})` (missing `"state"`) -> returns `false`.
3. **Execute & Update (`0x00776E2D`, `0x00776E0B`):**
   - `a.execute(npc_id=42, is_host=true)` -> emits `{opcode: 125, subcode: 36, npc_id: 42, tile_type: 1, col: 5, row: 3, target_state: 2, repeat: 1}`.
   - `a.execute(npc_id=42, is_host=false)` -> emits `null` (no packet).
   - `a.update()` -> `0`.

## Functions covered (address list)
- `0x00776DA9` `CMapActionTileControl::CMapActionTileControl` (ctor)
- `0x00776DE7` `CMapActionTileControl::~CMapActionTileControl` (dtor)
- `0x00776E0B` `CMapActionTileControl::Update` (`vftable+0x14`)
- `0x00776E2D` `CMapActionTileControl::Execute` (`vftable+0x10`)
- `0x00776F14` `CMapActionTileControl::ParseXML` (`vftable+0x0C`)
- `0x00C5F458` `??_7CMapActionTileControl@@6B@` (vtable)

## UNKNOWN
1. None — all vtable slots and packet `125` subcode `36` payload fields verified in `.i64`.
2. **R2 `view/` evaluation:** `No` `view/` adapter needed (pure scriptable action in `sim/`).
