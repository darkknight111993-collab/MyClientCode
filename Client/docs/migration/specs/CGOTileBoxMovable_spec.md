# `CGOTileBoxMovable` (Registry Alias -> Binary `CGOTileMoveAbleBox`)

## Behavior summary
**Binary Disambiguation Finding:** `CGOTileBoxMovable` in `Client/Assets/ca_class_registry_traced.json` (`0x00977FFB`, `confidence: "inferred"`) is an inferred registry entry for the real binary class **`CGOTileMoveAbleBox`** (`0x005C07E8`/`0x005C07F0` ctor, `0x005C0798` dtor, vtable `0x00C370FC`, RTTI `.?AVCGOTileMoveAbleBox@@` base class array `0x00CBB0A0`).
No separate `.?AVCGOTileBoxMovable@@` RTTI or vtable exists in `ca_unpacked.exe.i64`.

Per `SPEC.md` §5 M1 & `task-15-m1-tile-and-map-action.md`, `GOTileBoxMovable` (`Client/sim/tile/go_tile_box_movable.gd`, extending `GOTileBox`) serves as the Godot-side abstract/shared movable-box shim inherited by `GOTileMoveAbleBox` (`CGOTileMoveAbleBox_spec.md`), holding the movable-box identity (`box_movability = BOX_MOVABLE`) and shared pushable-box contract (`box_id`, `target_row`, `target_col`, `turn_box`).

## Class / state (`CGOTileBoxMovable` -> `GOTileBoxMovable` in `Client/sim/tile/go_tile_box_movable.gd`)

Extends `GOTileBox` (`Client/sim/tile/go_tile_box.gd`).
Evidence: `0x00977FFB` (`CMapObjToTileInfo::LoadXML`), `0x00CBB0A0` (`CGOTileMoveAbleBox` RTTI base class array), `0x005C0894` (`CGOTileMoveAbleBox::Init`).

| Original Class | Godot Property | Default | Evidence |
| :--- | :--- | :--- | :--- |
| `EBoxMovability` | `box_movability: int` (`MapEnums.EBoxMovability.BOX_MOVABLE` = `1`) | `1` | `0x005C07E8` |
| `CGOTileMoveAbleBox+0x9C` (`[39]`) | `box_id: int` | `-1` | `0x005C0894` |
| `CGOTileMoveAbleBox+0xA0` (`[40]`) | `target_row: int` | `-1` | `0x005C0894` |
| `CGOTileMoveAbleBox+0xA4` (`[41]`) | `target_col: int` | `-1` | `0x005C0894` |
| `CGOTileMoveAbleBox+0xA8` (`[42]`) | `is_turn_box: bool` | `false` | `0x005C081F`, `0x005C096C` |

## Formulas and constants (with addresses)
1. **Movable-Box Grid Target Coordinate (`0x005C0AD8`):**
   - `target_px_x = 40 * target_col`
   - `target_px_y = 40 * target_row + 39`
   - (All slide, occlusion, hit, and item-drop formulas are specified in full in `CGOTileMoveAbleBox_spec.md`.)

## Flow / state machine
- Shared movable-box contract for `GOTileMoveAbleBox` (`CGOTileMoveAbleBox_spec.md`).

## Enum mappings
- `MapEnums.ETileType.TILE_BOX` (`2`).
- `MapEnums.EBoxMovability.BOX_MOVABLE` (`1`).

## Test vectors (source: code-evidence)
1. **Movability & Inheritance (`0x00CBB0A0`):**
   - `GOTileBoxMovable.new()` -> `box_movability == MapEnums.EBoxMovability.BOX_MOVABLE` (`1`), `is_turn_box == false`, `target_row == -1`, `target_col == -1`.

## Functions covered (address list)
- See `CGOTileMoveAbleBox_spec.md` (`0x005C07E8`, `0x005C0798`, `0x005C0894`, `0x005C0A24`, `0x005C0C2E`, `0x005C0D09`).

## UNKNOWN
1. None — confirmed `CGOTileBoxMovable` is a synthetic registry alias for `CGOTileMoveAbleBox`.
2. **R2 `view/` evaluation:** `No` dedicated `view/` adapter needed.
