# Task 12: Reverse-Engineer `CMap` Core Grid, Tile Flags & Bounds (`/analyst`)

## Scope
- **Target Class:** `CMap` (note: `CMap` is absent from `ca_class_registry_traced.json`; query `ida-pro-mcp` directly on `AnalizeVNClient/ca_unpacked.exe.i64` instead of `make_bundle.py`)
- **IDB:** `AnalizeVNClient/ca_unpacked.exe.i64` (`imagebase=0x400000`)
- **Static Data:** `Client/Assets/fx/TileInfo/TileInfoList/data.xml` & `Client/Assets/fx/Map/*/map.json` (read-only)

## Target Investigations
1. Trace `CMap` via `xrefs_to` `0x006E206E` (`CGameContext::GetMap`) and functions around `0x0071FA91..0x007291A3`:
   - `0x00726BBD` (`CMap::IsInBounds(col, row)`) and `cols`/`rows` field offsets.
   - Grid cell lookup (`get_tile(col, row)` / `pixel_to_grid(x, y)` / `grid_to_pixel(col, row)` `40*col, 40*row+39`).
   - Walkability / solid / destructible box / passable bush queries against `TileInfo/data.xml` 52-byte flags (`0=Ground, 1=Static, 2=Box, 3=Passable, 4=Deco`, `MapEnums.ETileType` if present).
2. Keep `CMapAction*` script execution and `CGOBomb` explosion propagation out of scope (document delegation points only).

## Allowed Files
- `Client/docs/migration/specs/CMap_spec.md` (create/update ONLY this file)

## Acceptance Criteria
- Complete `Client/docs/migration/specs/CMap_spec.md` following `.agent/skills/analyst/SKILL.md` template.
- Every field offset, formula, and 52-byte `data.xml` offset cites exact `.i64` address + short pseudocode.
- Mark unresolved behavior as `UNKNOWN`. No Godot code written.
