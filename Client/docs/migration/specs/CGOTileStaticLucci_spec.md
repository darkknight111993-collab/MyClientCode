# `CGOTileStaticLucci`

## Behavior summary
`CGOTileStaticLucci` (`sizeof = 584` bytes / `0x248` allocated at `0x0072E75C`/`0x0072E7AC` for `"Tile17_Static/"` and `"Tile22_Static/"`, vtable `0x00C5A904`, inherits `CGOTileStatic` -> `CGOTileFixed` -> `CGOTile` -> `CGameObject`) is an interactive static tile that drops Lucci coins (`LucciBronze`, `LucciSilver`, `LucciGold`) when triggered by nearby players/actions (`0x007528A6`).
It builds a 100-entry weighted loot table (`this[46..145]`) from `TileInfo+28/+32/+36` counts (`0x00752743`), selects a random entry (`0x00752705`), emits network packet `144` + SFX `146` on trigger (`0x007528A6`), and transitions between states `0`, `1`, `2` (`0x007526AC`).

## Class / state (`CGOTileStaticLucci` -> `GOTileStaticLucci` in `Client/sim/tile/go_tile_static_lucci.gd`)

Extends `GOTileStatic` (`Client/sim/tile/go_tile_static.gd`).
Evidence: Constructor `0x00752606`, Destructor `0x00752643`, Deleting dtor `0x00752724`, `StepAnim` `0x007526AC`, `SetStateAndReset` `0x007526F2`, `RollLucciItemId` `0x00752705`, `BuildLootTable` `0x00752743`, `InitLucci` `0x00752827`, `TriggerLucciDrop` `0x007528A6`, vtable `0x00C5A904`.

| Offset | Original Field | Type | Default (`0x00752606`) | Godot Property | Evidence |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `this+0xB0` (`this[44]`) | `m_bLucciReadyFlag` | `int32_t` (`bool`) | `1` (set `1` on `SetStateAndReset`) | `lucci_ready_flag: int` | `0x0075262D`, `0x007526F5`, `0x007526D7` |
| `this+0xB4` (`this[45]`) | `m_nReturnState` | `int32_t` | *(uninit/0)* | `return_state: int` | `0x007526EA` |
| `this+0xB8..0x244` (`this[46..145]`) | `m_lootTable[100]` | `int32_t[100]` | `LucciBronze` ID | `loot_table: Array[int]` (100 entries) | `0x00752786..0x0075281E` |

## Formulas and constants (with addresses)
1. **Weighted 100-Entry Loot Table (`0x00752743` `BuildLootTable(bronze_cnt, silver_cnt, gold_cnt)`):**
   - Resolves item IDs from `CItemAttr` (`0x0089EE86`): `"LucciBronze"`, `"LucciSilver"`, `"LucciGold"`.
   - Pre-fills all 100 slots (`this+46..145`) with `bronze_id`.
   - `c0 = min(bronze_cnt, 100)` (fills `[0 .. c0)` with `bronze_id` if `c0 > 0`).
   - `c1 = min(c0 + silver_cnt, 100)` (fills `[c0 .. c1)` with `silver_id` if `c0 < c1`).
   - `c2 = min(c1 + gold_cnt, 100)` (fills `[c1 .. c2)` with `gold_id` if `c1 < c2`).
2. **InitLucci (`0x00752827`):**
   - Calls `CGOTileStatic::InitStatic(...)`, sets `this[44] = 1` (`0x0075285F`).
   - If `TileInfo+24 == 1` (`*(u8*)(v8+24) == 1`): sets `state = 0` and calls `BuildLootTable(TileInfo+28, TileInfo+32, TileInfo+36)` (`0x00752873..91`).
3. **SetStateAndReset Override (`0x007526F2`, `vftable+0x5C`):**
   - Sets `this[44] = 1`, then delegates to `CGameObject::SetStateAndReset(a2)`.
4. **StepAnim Override (`0x007526AC`, `vftable+0x54`):**
   ```c
   int ret = CGOTileFixed::StepAnimWithCounter(this); // 0x7526b5
   if (ret == 2) { // looped
       if (*(uint8_t *)(this[43] + 24) == 1 && GetState() == 2) // 0x7526d1
           SetStateAndReset(1); // active/ready state
       else if (!this[44])
           SetStateAndReset(this[45]);
   }
   return ret;
   ```
5. **Trigger Drop (`0x007528A6`):**
   - Requires `TileInfo+24 == 1` and `GetState() == 1` (`0x007528CC`).
   - Transitions to `state = 2` (`SetStateAndReset(2)`), rolls `item_id = loot_table[rand() % 100]` (`0x00752705`), emits network packet `144` (with `item_id`, `pos_x`, `pos_y`, and nearby empty spawn cells from `0x006ED146`) when host (`sub_8EA9B0`), and emits SFX `146` (`0x007529EC`).

## Flow / state machine
- **Init (`0x00752606`):** `lucci_ready_flag = 1`, `return_state = 0`, 100-entry `loot_table`.
- **States:** `0` (initial/dormant), `1` (ready/active), `2` (triggered drop animation -> loops back to `1` in `StepAnim`).

## Enum mappings
- `AssetEnums.ESoundId`: emits SFX ID `146` on drop trigger (`0x007529EC`).
- Item code strings: `"LucciBronze"`, `"LucciSilver"`, `"LucciGold"`.
- No `ESwitch_*` enums require promotion.

## Test vectors (source: code-evidence)
1. **Default Constructor (`0x00752606`):**
   - `GOTileStaticLucci.new()` -> `lucci_ready_flag == 1`.
2. **Weighted Loot Table (`0x00752743`):**
   - `build_loot_table(50, 35, 15, 101, 102, 103)` -> 50 entries `== 101`, 35 entries `== 102`, 15 entries `== 103` (total 100).
   - Overflow clamp: `build_loot_table(80, 40, 20, 1, 2, 3)` -> 80 entries `== 1`, 20 entries `== 2`, 0 entries `== 3`.
3. **Trigger & Loop Reset (`0x007528A6`, `0x007526AC`):**
   - With `has_lucci_drop = true` (`TileInfo+24 == 1`), `state = 1`: `trigger_lucci_drop()` transitions `state` to `2` and emits SFX `146`.
   - On `step_anim()` returning `2` (loop) while `state == 2`: transitions `state` back to `1`.

## Functions covered (address list)
- `0x00752606` `CGOTileStaticLucci::CGOTileStaticLucci` (ctor)
- `0x00752643` `CGOTileStaticLucci::~CGOTileStaticLucci` (dtor), `0x00752724` `scalar_deleting_dtor`
- `0x007526AC` `CGOTileStaticLucci::StepAnim` (`vftable+0x54`)
- `0x007526F2` `CGOTileStaticLucci::SetStateAndReset` (`vftable+0x5C`)
- `0x00752705` `CGOTileStaticLucci::RollLucciItemId`
- `0x00752743` `CGOTileStaticLucci::BuildLootTable`
- `0x00752827` `CGOTileStaticLucci::InitLucci`
- `0x007528A6` `CGOTileStaticLucci::TriggerLucciDrop`
- `0x00C5A904` `??_7CGOTileStaticLucci@@6B@` (vtable)

## UNKNOWN
1. What transitions `CGOTileStaticLucci` from `state == 0` to `state == 1` initially (and when `this[44] == 0` triggers `return_state = this[45]`) was not observed in `0x00752606..0x007529EC` (likely set externally by `CMapAction` or round-start script).
2. **R2 `view/` evaluation:** Uses `CGOTileFixed::Draw` (`0x005BEF4E`) and standard `ObjectTable` states `0..2`; `No` dedicated `view/` adapter needed.
