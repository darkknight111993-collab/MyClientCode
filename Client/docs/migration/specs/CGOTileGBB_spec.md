# `CGOTileGBB`

## Behavior summary
`CGOTileGBB` (`sizeof = 248` bytes / `0xF8` allocated at `0x0072E9E7`, primary vtable `0x00C36C9C`, secondary vtable `0x00C36C90`, inherits `CGOTileGround` -> `CGOTile` -> `CGameObject`) is the Square Rock-Paper-Scissors (GBB = Gawi-Bawi-Bo) ground pad tile instantiated for `"TileSquare_Ground/SquareGroundGBB"` (`0x0072E9F8`).
It reads an `int16` metadata value from `CGOTTile+98` during `Init` (`0x005BF98B`), initializes `this[54]` (`+0xD8`) to `1`, and drives a multi-state animation machine in `StepAnim` (`0x005BF8E2`): when state `2` animation ends, it transitions to state `4`; when state `3` or `5` animation ends, it returns to `this[61]` (`+0xF4`).

## Class / state (`CGOTileGBB` -> `GOTileGBB` in `Client/sim/tile/go_tile_gbb.gd`)

Extends `GOTileGround` (`Client/sim/tile/go_tile_ground.gd`).
Evidence: Constructor `0x005BF877`, Destructor `0x005BF8B7`, Deleting dtor `0x005BF964` (`0x005BF96C`), `StepAnim` `0x005BF8E2`, `Init` `0x005BF98B`, `GetField44` `0x005BFBFE`, `GetField54` `0x005BFC05`, vtable `0x00C36C9C`.

| Offset | Original Field | Type | Default (`0x005BF877`) | Godot Property | Evidence |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `this+0xD8` (`[54]`) | `m_nGbbActiveFlag` | `int` | uninit (`1` in `0x005BF9F8`) | `gbb_active_flag: int` | `0x005BF9F8`, `0x005BFC05` |
| `this+0xEC` (`[59]`) | `m_nPadIndex` | `int` (`int16` from `tpl+98`) | `0` | `pad_index: int` | `0x005BF8A2`, `0x005BF9F2` |
| `this+0xF0` (`[60]`) | `m_nReserved` | `int` | `*(dword)` *(not zeroed in ctor)* | *(unused)* | `sizeof = 0xF8` (`0x0072E9E7`) |
| `this+0xF4` (`[61]`) | `m_nReturnState` | `int` | `0` | `return_state: int` | `0x005BF8A8`, `0x005BF945` |

*(Note: `CGOTileGround` already defines `this[44]` (`+0xB0`, `sub_5BFBFE`), `this[53]` (`+0xD4`), etc.; `CGOTileGBB` adds `0x0C` bytes `this[59..61]` over `CGOTileGround`'s `0xEC` bytes -> `0xF8` bytes.)*

## Formulas and constants (with addresses)
1. **Init (`0x005BF98B` — vtable `+0x84`):**
   ```c
   CGOTileGround::Init(this, a2..a7); // 0x5bf9ab (sub_5C02AA)
   // RTTI cast template -> CGOTTile (0x5bf9d0)
   if (tile_tpl) this[59] = *(__int16 *)(tile_tpl + 98); // 0x5bf9ee..0x5bf9f2
   this[54] = 1; // 0x5bf9f8
   ```
2. **StepAnim (`0x005BF8E2` — vtable `+0x54`):**
   ```c
   v2 = GetState(this);                    // 0x5bf8ef
   v3 = CGameObject::StepAnim(this);       // 0x5bf8fa (sub_58DF45)
   if (v2 == 2 && v3 == 2)                 // 0x5bf90c
     SetStateAndReset(this, 4);            // 0x5bf915 (vtable +0x5C)
   else if ((v2 == 3 || v2 == 5) && v3 == 2) // 0x5bf93a
     SetStateAndReset(this, this[61]);     // 0x5bf945 (return_state)
   return v3;
   ```
3. **Factory Selection (`sub_72E942` at `0x0072E9D0..0x0072E9F8`):**
   - Instantiated (`0xF8` bytes via `sub_5BF877`) when `!flag_lap && name.begins_with("TileSquare_Ground/SquareGroundGBB")`.

## Flow / state machine
- **Animation State Transitions (`0x005BF8E2`):**
  - State `2` + `ANIM_END (2)` -> transitions to state `4`.
  - State `3` or `5` + `ANIM_END (2)` -> transitions to `return_state` (`this[61]`, default `0`).
  - All other states / animation steps -> unchanged by `CGOTileGBB`.

## Enum mappings
- `MapEnums.ETileType.TILE_GROUND` (`0`).
- No `ESwitch_*` enums require promotion.

## Test vectors (source: code-evidence)
1. **Default Constructor (`0x005BF877`):**
   - `var g = GOTileGBB.new()` -> `pad_index == 0`, `return_state == 0`, `gbb_active_flag == 0`.
2. **Init (`0x005BF98B`):**
   - `g.init_gbb_tile(..., {"gbb_pad_index": 2})` -> `pad_index == 2`, `gbb_active_flag == 1`.
3. **StepAnim Transitions (`0x005BF8E2`):**
   - State `2` when base `step_anim()` returns `2` (`ANIM_END`) -> `state == 4`.
   - State `3` or `5` with `return_state = 1` when base `step_anim()` returns `2` (`ANIM_END`) -> `state == 1`.

## Functions covered (address list)
- `0x005BF877` `CGOTileGBB::CGOTileGBB` (ctor)
- `0x005BF8B7` `CGOTileGBB::~CGOTileGBB` (dtor), `0x005BF964` (`0x005BF96C`) deleting dtor
- `0x005BF8E2` `CGOTileGBB::StepAnim` (`vftable+0x54`)
- `0x005BF98B` `CGOTileGBB::Init` (`vftable+0x84`)
- `0x005BFBFE` (`this[44]`), `0x005BFC05` (`this[54]`) getters
- `0x00C36C9C` `??_7CGOTileGBB@@6B@` (vtable: `+0x1C = 0x005BFC2F` `CGOTileGround::Draw`)
- Factory xref: `0x0072E9F8` (`sub_72E942`)

## UNKNOWN
1. **UNKNOWN:** External GBB minigame controller code that writes `this[61]` (`return_state`) and triggers states `2`, `3`, `5` (and reads `this[59]` `pad_index` / `this[54]`), as `0x00C36C9C` vtable contains no custom packet methods.
2. **R2 `view/` evaluation:** Uses `CGOTileGround::Draw` (`0x005BFC2F`); `No` dedicated `view/` adapter needed.
