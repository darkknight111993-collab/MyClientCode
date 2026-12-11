# Task 13: Port `CMap` Core Grid (`TileGrid`) (`/porter`)

## Prerequisites
- `Client/docs/migration/specs/CMap_spec.md` completed and reviewed for `UNKNOWN`s.

## Allowed Files
- `Client/sim/tile_grid.gd` (`class_name TileGrid`, `extends RefCounted`)
- `Client/tests/test_tile_grid.gd`
- `Client/tests/run_tests.gd` (register `TestTileGrid.new()`)

## Requirements
- Follow `.agent/rules/01-c-to-godot4-porting-standards.md`:
  - Pure `RefCounted` logic, zero `Node` / `SceneTree` dependency.
  - Parse 52-byte little-endian `TileInfo` hex records and `map.json` grid dictionaries cleanly without touching `Assets/`.
  - Use `MapEnums` where applicable.
  - Mandatory tags: `# @orig_class: CMap`, `# @status:`, `# @missing:`, `# @orig_method: 0xADDR ...`.
- Zero `TODO`, `FIXME`, or `pass` stubs.

## Acceptance Criteria
- `Client/.venv/Scripts/python.exe Client/tools/sync_port_status.py` updates `Client/specs/port_manifest.json` and `Client/specs/PORT_STATUS.md` cleanly.
- `Godot_v4.7.2-stable_win64_console.exe --headless --path Client --script res://tests/run_tests.gd` exits `0` with all test suites passing.
