# `CGOTileBox` (Registry Disambiguation & Shared Box Behavior)

## Behavior summary
**Binary Disambiguation Finding:** `Client/Assets/ca_class_registry_traced.json` lists `CGOTileBox` (`confidence: "inferred"`, `evidence: "0x00977FFB"`), along with `CGOTileBoxFixed` and `CGOTileBoxMovable`.
IDA Pro verification (`ca_unpacked.exe.i64`) proves:
1. `0x00977FFB` is **`CMapObjToTileInfo::LoadXML`** (`sub_977FFB`, parses XML `<TileInfo><Tile Name="..." Data="..."/></TileInfo>`), NOT a `CGOTileBox` constructor or class.
2. There is **no** `.?AVCGOTileBox@@` RTTI type descriptor or vtable in `ca_unpacked.exe.i64`. Instead, the original binary implements two separate concrete box classes without a common `CGOTileBox` intermediate class:
   - **`CGOTileFixedBox`** (`0x005BF25F` ctor, `0x005BF1F8` dtor, vtable `0x00C36C04`, RTTI `.?AVCGOTileFixedBox@@` at `0x00CBAD78` -> inherits **`CGOTileFixed`** -> `CGOTile` -> `CGameObject`).
   - **`CGOTileMoveAbleBox`** (`0x005C07E8`/`0x005C07F0` ctor, `0x005C0798` dtor, vtable `0x00C370FC`, RTTI `.?AVCGOTileMoveAbleBox@@` at `0x00CBB0A0` -> inherits **`CGOTile`** -> `CGameObject` directly).

Both concrete classes independently duplicate the same hidden-item, x-ray item-peek (`16`-tick reveal / fade), and break-state (`14`-tick countdown) logic.

## Class / state (`CGOTileBox` -> `GOTileBox` in `Client/sim/tile/go_tile_box.gd`)

Godot 4 target mapping per `SPEC.md` §5 M1 & `task-15-m1-tile-and-map-action.md`:
`GOTileBox` extends `GOTileFixed` (`Client/sim/tile/go_tile_fixed.gd`) as the Godot-side shared box contract/base for `GOTileBoxFixed` and `GOTileBoxMovable` (note binary inheritance divergence for `CGOTileMoveAbleBox`: see `CGOTileMoveAbleBox_spec.md`).

Shared box state verified across both `CGOTileFixedBox` (`0x005BF25F`) and `CGOTileMoveAbleBox` (`0x005C07F0`):

| FixedBox Offset | MoveAbleBox Offset | Original Role | Type | Default | Godot Property | Evidence |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `this+0xAC` (`[43]`) | `this+0xC0` (`[48]`) | `m_nItemDropSlotId` | `int` | `-1` | `item_drop_slot_id: int` | `0x005BF27A`, `0x005C082E` |
| `this+0xB0` (`[44]`) | `this+0xC4` (`[49]`) | `m_nItemTypeId` | `int` | `-1` | `item_type_id: int` | `0x005BF281`, `0x005C0835` |
| `this+0xB4` (`[45]`) | `this+0xC8` (`[50]`) | `m_bPeekVisible` | `int` (`bool`) | `0` | `peek_visible: bool` | `0x005BF29C`, `0x005C0842` |
| `this+0xB8` (`[46]`) | `this+0xCC` (`[51]`) | `m_bBroken` | `int` (`bool`) | `0` | `broken: bool` | `0x005BF2A2`, `0x005C0848` |
| `this+0xBC` (`[47]`) | `this+0xD0` (`[52]`) | `m_nPeekAlphaStep` | `int` (`0..16`) | `0` | `peek_alpha_step: int` | `0x005BF2A8`, `0x005C084E` |
| `this+0xC0` (`[48]`) | `this+0xD4` (`[53]`) | `m_nPeekPhase` | `int` (`0/1/2`) | `0` | `peek_phase: int` | `0x005BF2AE`, `0x005C0854` |
| `this+0xC4..0xD0` (`+49`) | `this+0xD8..0xE4` (`+54`) | `m_nDamageCount` | obf `int` | `0` (min `1` in `Init`) | `damage_count: int` | `0x005BF2B4`, `0x005C085A` |
| `this+0xD4..0xDC` (`+53`) | `this+0xB4..0xBC` (`+45`) | `m_strDestroyEffect` | `std::string` | `""` | `destroy_effect: String` | `0x005BF2C4`, `0x005C0825` |
| `this+0xE0..0xEC` (`+56`) | `this+0xAC..0xB8`? (`[42]`/`+68`) | `m_nBreakStyle` / flags | obf `int` | `0` | `break_style: int` | `0x005BF2D4`, `0x005BF435` |
| `this+0xD0`? (`[52]`) | `this+0xE4` (`[57]`) | `m_nBreakTimer` | `int` | `-1` | `break_timer: int` | `0x005BF3E5`, `0x005C0A36` |
| `this+0xEC` (`[59]`) | `this+0xE8` (`[58]`) | `m_pItemPreviewIcon` | `int` / handle | `0` | `item_preview_icon_id: int` | `0x005BF2DD`, `0x005C0863` |

## Formulas and constants (with addresses)
1. **XML Loader Misattributed in Registry (`0x00977FFB` — `CMapObjToTileInfo::LoadXML`):**
   ```c
   v2 = sub_AA7F99(a2, "TileInfo");
   v3 = sub_AA7F99(v2, "Tile");
   v11 = sub_AA88DB(v3, "Name");
   v4 = sub_AA88DB(v3, "Data");
   sub_977FDD(this, v16, v8); // binds tile name -> TileInfo mapping
   ```
2. **Shared Box Damage / Break Countdown (`0x005BF5BD` / `0x005C0A24`):**
   - `break_timer == 14`: `next_state = (state < 1) ? 2 : ((state & 0x80000001) ? state + 1 : state)` (`0x005BF1B3` / `0x005C0753`).
   - `break_timer == 0`: `next_state = max(1 - 2 * damage_count + template_state_count, 1)`.
   - When `state == 0` and `CGameObject::StepAnim` returns `2` (`ANIM_END`), clears `m_boxBlockGrid[row][col]` (`sub_729573`) and sets `valid = false` (`vtable+0x0C(0)`).
3. **Shared X-Ray Item Peek (`0x005BF104` / `0x005C0634`, `0x005BF6A9` / `0x005C0B81`):**
   - Triggered in `sub_5A77B0` (`0x005A77E4`/`0x005A77F4`) when bomber has item-peek lens active within `+/-2` tiles.
   - `peek_phase == 1`: increments `peek_alpha_step` up to `16`, then sets `peek_visible = false`, `peek_phase = 2`.
   - `peek_phase == 2`: decrements `peek_alpha_step` down to `0`, then sets `peek_phase = 0`.

## Flow / state machine
- Shared box damage, peek-overlay, and break state machine; concrete behavior lives in `CGOTileFixedBox` (`CGOTileBoxFixed_spec.md`) and `CGOTileMoveAbleBox` (`CGOTileMoveAbleBox_spec.md`).

## Enum mappings
- `MapEnums.ETileType.TILE_BOX` (`2`).
- `MapEnums.EBoxMovability.BOX_FIXED` (`0`), `MapEnums.EBoxMovability.BOX_MOVABLE` (`1`).

## Test vectors (source: code-evidence)
1. **Binary Provenance Check:** `0x00977FFB` is `CMapObjToTileInfo::LoadXML`, not a `CGOTileBox` constructor; concrete box classes are `CGOTileFixedBox` (`0x005BF25F`) and `CGOTileMoveAbleBox` (`0x005C07F0`).
2. **State Helper (`0x005BF1B3` / `0x005C0753`):**
   - `step_hit_state(0) -> 2`; `step_hit_state(1) -> 2`; `step_hit_state(2) -> 2`; `step_hit_state(3) -> 4`.

## Functions covered (address list)
- `0x00977FFB` `CMapObjToTileInfo::LoadXML` (registry evidence clarification)
- `0x005BF1B3` / `0x005C0753` Shared hit-state transition helper
- `0x005A77B0` (`0x005A77A2..0x005A77F4`) Bomber item-peek caller

## UNKNOWN
1. None — disambiguation resolved against `ca_unpacked.exe.i64` RTTI (`0x00CBAD78`, `0x00CBB0A0`) and `0x00977FFB`.
2. **R2 `view/` evaluation:** `No` dedicated `view/` adapter (pure `sim/` box base; peek alpha rendering is standard `Sprite2D` modulate in view if rendered).
