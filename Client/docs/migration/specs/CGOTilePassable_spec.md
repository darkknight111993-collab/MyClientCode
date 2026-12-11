# `CGOTilePassable`

## Behavior summary
`CGOTilePassable` (vtable `0x00C371D4`, inherits `CGOTileFixed` -> `CGOTile` -> `CGameObject`) represents walk-under passable tiles (`TileInfo` type `3`, such as `"Tent"`, `"Herb"`, `"Plant"`, `"BasicBlock_pass"`, `"Z_PassA"`, `"MonS2_Pass"`).
It stores a pointer to the 52-byte `TileInfo` data (`this[43]`), directional enter/exit passability flags (`TileInfo+8..+15`), a single-frame flag (`this[44]`), the tile asset name (`this+45` `std::string`), and an `EventCounter` (`this+52` at `+0xD0`) that automatically restores the tile to state `3` (`translucent/open`) after a timed delay. When bombers enter/leave or overlap, `SetPassState` (`0x005C1175`) and `StepAnim` (`0x005C1380`) manage rustle (`state 1/2`), translucent (`state 3`), and idle (`state 0`) states plus rustle SFX (`158` Tent, `63` Herb/Plant/Pass).

*Note on bundle address `0x0045EAA6`:* IDA proves `0x0045EAA6` is inside `sub_458940` (HiddenCatch XML UI loader), NOT a `CGOTilePassable` method. Real `CGOTilePassable` methods are at `0x005C1030..0x005C1572` via vtable `0x00C371D4`.

## Class / state (`CGOTilePassable` -> `GOTilePassable` in `Client/sim/tile/go_tile_passable.gd`)

Extends `GOTileFixed` (`Client/sim/tile/go_tile_fixed.gd`).
Evidence: Constructor `0x005C12BF`, Destructor `0x005C132C`, Deleting dtor `0x005C1481`, `InitPassable` `0x005C14A0`, `StepAnim` `0x005C1380`, `SetPassState` `0x005C1175`, `CanEnterDir` `0x005C107A`/`0x005C1030`, `CanExitOrBlastDir` `0x005C1136`/`0x005C10E1`/`0x005C116C`, vtable `0x00C371D4`.

| Offset | Original Field | Type | Default (`0x005C12BF` / `0x005C14A0`) | Godot Property | Evidence |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `this+0xAC` (`this[43]`) | `m_pTileInfo` | `TileInfo*` | `0` (`v9 + 56` in `Init` `0x005C1505`) | `pass_in_mask: PackedByteArray` (`+8..11`), `pass_out_mask: PackedByteArray` (`+12..15`), `tile_attr_19: int` (`*(uint8*)(tile_info + 19)`), `tile_sub_type: int` (`+36`), `rehide_ms: int` (`+40`) | `0x005C12E7`, `0x005C1505`, `0x005C1539..53`, `0x005B9B49` |
| `this+0xB0` (`this[44]`) | `m_bSingleState` | `int32_t` (`bool`) | `0` (`1` if `state_count == 1 && frames <= 1`?) | `is_single_state: bool` | `0x005C12ED`, `0x005C13D5` |
| `this+0xB4` (`this+45`) | `m_strTileName` | `std::string` | `""` (`a3` in `Init`) | `tile_name: String` | `0x005C1303`, `0x005C1526` |
| `this+0xD0` (`this+52`) | `m_rehideCounter` | `EventCounter` (`16 B`) | `{active=0, count=0, target=0}` | `counter_active: bool`, `counter_ticks: int`, `counter_target: int` | `0x005C1313`, `0x005C1553..6D`, `0x009903D7` |

## Formulas and constants (with addresses)
1. **Directional Passability (`0x005C1030` `CanPassIn(dir)`, `0x005C107A` `CanEnterDir(dir)`, `0x005C10E1` `CanPassOut(dir)`, `0x005C1136` `CanExitDir(dir)`, `0x005C116C` `CanBlastPassDir(dir)`):**
   - Direction remapping in `0x005C107A` & `0x005C1136`:
     - input `0` -> internal `2` (`TileInfo+10` / `+14`)
     - input `1` -> internal `3` (`TileInfo+11` / `+15`)
     - input `2` -> internal `0` (`TileInfo+8` / `+12`)
     - input `3` -> internal `1` (`TileInfo+9` / `+13`)
     - otherwise -> `false` (`0`; `0x005C10E1` also logs error).
   - `0x005C116C` (`CanBlastPassDir`, called by `CMap::RegisterBombSensor` `0x0072B1D7`) calls `0x005C10E1` directly without remapping.
2. **Pass-State Transition & Rustle SFX (`0x005C1175` `SetPassState(new_state, play_sfx)`):**
   ```c
   if (new_state > 0 && new_state <= 2 && GetState() == 3) return false; // 0x5c1197
   if (GetTemplateStateCount() <= new_state) return false;                // 0x5c11b8
   SetStateAndReset(new_state);                                           // 0x5c11d4
   if (play_sfx && new_state != 0) {
       if (contains(tile_name, "Tent")) PlaySound(158);
       else if (contains_any(tile_name, ["Herb","BasicBlock_pass","Plant","Z_PassA","MonS2_Pass"]))
           PlaySound(63);
   }
   return true;
   ```
3. **InitPassable & `tile_attr_19` (`0x005C14A0`):**
   - At `0x005C1505`, stores `this[43] = v9 + 56` (`TileInfo*`, 52-byte struct inside `CGOTTile`).
   - Byte `*(uint8*)(tile_info + 19)` (`tile_attr_19`) is read by `CGOPet::IsHiddenByPassableTile` (`0x005B9B01` at `0x005B9B49` & `0x005B9B82`): if a valid `CGOTilePassable` occupies either of the pet's footprint cells and `tile_attr_19 == 0`, the pet is concealed (`IsHiddenByPassableTile` returns `true`).
   - When `TileInfo.tile_type == 3` and `0 < TileInfo.u32@36 < 2`: configures `EventCounter` (`0x009903F2`) with `target = TileInfo.u32@40 / 30` ticks and enables it (`active = true` at `0x005C156D`).
4. **StepAnim (`0x005C1380`, `vftable+0x54`):**
   - Calls `CGOTileFixed::StepAnimWithCounter` (`0x005BEF0C`).
   - If `state == 3`: if `ret == 2` (looped), resets to `state = 0`.
   - Else if `(state == 1 || state == 2) && ret == 2 && !is_single_state`:
     - If `TileInfo.u32@32 == 100` (`0x5c13e7`) and any valid hidden/camouflaged bomber (`sub_599C5D`) shares `(grid_row, grid_col)`: keeps `ret = 2` without resetting to `0` (`0x5c147e`).
     - Otherwise resets to `state = 0`.
   - Finally steps `EventCounter` (`0x00990775`): when `counter_active` and `++counter_ticks >= counter_target`, resets counter and calls `SetStateAndReset(3)` (`0x5c1471`).

## Flow / state machine
- **Init:** Calls `GOTileFixed._init()`, sets `tile_name = ""`, `is_single_state = false`, `pass_in_mask = [1,1,1,1]`, `pass_out_mask = [1,1,1,1]`, `counter_active = false`.
- **States:** `0` (idle/opaque), `1`/`2` (player enter/exit rustle animation + SFX `158`/`63`), `3` (translucent/open, blocks rustle `1/2` until looped or re-triggered by `EventCounter`).

## Enum mappings
- `MapEnums.ETileType.TILE_PASSABLE` (`3`).
- `AssetEnums.ESoundId`: emits SFX `63` (`Herb`/`Plant`/`BasicBlock_pass`/`Z_PassA`/`MonS2_Pass`) or `158` (`Tent`).
- No `ESwitch_*` enums require promotion.

## Test vectors (source: code-evidence)
1. **Direction Mapping (`0x005C107A`, `0x005C1136`):**
   - `pass_in_mask = [1, 0, 0, 1]` (internal `0..3` at `TileInfo+8..11`): `can_enter_dir(0)` checks internal `2` (`false`), `can_enter_dir(2)` checks internal `0` (`true`), `can_enter_dir(1)` checks internal `3` (`true`), `can_enter_dir(4)` returns `false`.
2. **SetPassState & Rustle SFX (`0x005C1175`):**
   - With `tile_name = "Tile02_Pass/Tent01"` and `4` template states: `set_pass_state(1, true)` -> returns `true`, `state == 1`, emits SFX `158`.
   - With `tile_name = "Tile01_Pass/Herb01"`: `set_pass_state(2, true)` -> emits SFX `63`.
   - When `state == 3`: `set_pass_state(1, true)` -> returns `false` (`0x5c1197` guard).
3. **EventCounter Rehide (`0x005C1553`, `0x00990775`, `0x005C1471`):**
   - `tile_sub_type = 1, rehide_ms = 90` -> `counter_target == 3` (`90 / 30`), `counter_active == true`; after 3 `step_anim()` ticks, `state` transitions to `3`.
4. **TileInfo + 19 Storage (`0x005C1505`, `0x005B9B01`):**
   - `init_passable` with `tile_attr_19 = 0` -> `tile.tile_attr_19 == 0` (conceals overlapping `GOPet`); with `tile_attr_19 = 1` -> `tile.tile_attr_19 == 1` (does not conceal `GOPet`).

## Functions covered (address list)
- `0x005C12BF` `CGOTilePassable::CGOTilePassable` (ctor)
- `0x005C132C` `CGOTilePassable::~CGOTilePassable` (dtor), `0x005C1481` `scalar_deleting_dtor`
- `0x005C14A0` `CGOTilePassable::InitPassable`
- `0x005C1030` `CanPassInRaw`, `0x005C107A` `CanEnterDir`
- `0x005C10E1` `CanPassOutRaw`, `0x005C1136` `CanExitDir`, `0x005C116C` `CanBlastPassDir`
- `0x005C1175` `CGOTilePassable::SetPassState`
- `0x005C1380` `CGOTilePassable::StepAnim` (`vftable+0x54`)
- `0x009903D7` / `0x00990775` `EventCounter` init & step
- `0x00C371D4` `??_7CGOTilePassable@@6B@` (vftable)

## UNKNOWN
1. `sub_5C13E7` (`TileInfo+32 == 100`) and `sub_599C5D` (bomber camouflage/overlap check inside `CGOTilePassable::StepAnim`) — exact bomber flag meaning deferred to **M3** (`CGOBomber`); `GOTilePassable` exposes `has_overlapping_bomber: bool` / callback hook for M3 wiring.
2. **R2 `view/` evaluation (`No` adapter needed):** `0x00C371D4` vtable slot `+0x1C` (`Draw`) is literally `CGOTileFixed::Draw` (`0x005BEF4E`) with no custom shader, mask, or alpha override on `CGOTilePassable`. All walk-under visibility/rustle transitions operate by switching `GameObject.state` (`0..3`), which `GameObjectView` (`view/game_object_view.gd`, with `z_index = ipos.y`) already renders directly from `ObjectTable`. `view/tile/go_tile_passable_view.gd` is **not needed**.
