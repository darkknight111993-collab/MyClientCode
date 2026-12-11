# Task 15: Milestone M1 — `GameObject (Tile)` + `CMapAction` Base (20 Classes)

## Scope & Sequential Class Order (`R4`)
Port all 20 classes of Milestone **M1** in strict topological inheritance order:
- **Batch M1a (10 classes):**
  1. `CMapAction` (`0x007DF4EE`) -> `MapAction` (`sim/system/map_action.gd`)
  2. `CGOTile` (`0x005BEC86`) -> `GOTile` (`sim/tile/go_tile.gd`)
  3. `CGOTileFixed` (`0x005BEE39`) -> `GOTileFixed` (`sim/tile/go_tile_fixed.gd`)
  4. `CGOTileGround` (`0x005BFE3A`) -> `GOTileGround` (`sim/tile/go_tile_ground.gd`)
  5. `CGOTileLap` (`0x005C0424`) -> `GOTileLap` (`sim/tile/go_tile_lap.gd`)
  6. `CGOTileDecorator` (`0x005BEF8F`) -> `GOTileDecorator` (`sim/tile/go_tile_decorator.gd`)
  7. `CGOTilePassable` (`0x005C12BF`) -> `GOTilePassable` (`sim/tile/go_tile_passable.gd`)
  8. `CGOTileStatic` (`0x005C157A`) -> `GOTileStatic` (`sim/tile/go_tile_static.gd`)
  9. `CGOTileStaticLucci` (`0x00752606`) -> `GOTileStaticLucci` (`sim/tile/go_tile_static_lucci.gd`)
  10. `CGOTileStaticReactive` (`0x005C1D0A`) -> `GOTileStaticReactive` (`sim/tile/go_tile_static_reactive.gd`)
- **Batch M1b (10 classes):**
  11. `CGOTileStaticButton` (`0x005C1802`) -> `GOTileStaticButton` (`sim/tile/go_tile_static_button.gd`)
  12. `CGOTileStaticFishing` (`0x004529F2`) -> `GOTileStaticFishing` (`sim/tile/go_tile_static_fishing.gd`)
  13. `CGOTileBox` (disambiguate `0x00977FFB` / `.?AVCGOTileFixedBox@@`) -> `GOTileBox` (`sim/tile/go_tile_box.gd`)
  14. `CGOTileBoxFixed` -> `GOTileBoxFixed` (`sim/tile/go_tile_box_fixed.gd`)
  15. `CGOTileBoxMovable` -> `GOTileBoxMovable` (`sim/tile/go_tile_box_movable.gd`)
  16. `CGOTileMoveAbleBox` (`0x005C0798`) -> `GOTileMoveAbleBox` (`sim/tile/go_tile_move_able_box.gd`)
  17. `CGOTileEntrance` (`0x005BF068`) -> `GOTileEntrance` (`sim/tile/go_tile_entrance.gd`)
  18. `CGOTileGBB` (`0x005BF877`) -> `GOTileGBB` (`sim/tile/go_tile_gbb.gd`)
  19. `CComponentAddOnSpecialTile` (`0x00485A26`) -> `ComponentAddOnSpecialTile` (`sim/tile/component_add_on_special_tile.gd`)
  20. `CMapActionTileControl` (`0x00776DA9`) -> `MapActionTileControl` (`sim/tile/map_action_tile_control.gd`)

## Allowed Files
- **Specs (`/analyst`):**
  - `Client/docs/migration/specs/CMapAction_spec.md`
  - `Client/docs/migration/specs/CGOTile_spec.md`
  - `Client/docs/migration/specs/CGOTileFixed_spec.md`
  - `Client/docs/migration/specs/CGOTileGround_spec.md`
  - `Client/docs/migration/specs/CGOTileLap_spec.md`
  - `Client/docs/migration/specs/CGOTileDecorator_spec.md`
  - `Client/docs/migration/specs/CGOTilePassable_spec.md`
  - `Client/docs/migration/specs/CGOTileStatic_spec.md`
  - `Client/docs/migration/specs/CGOTileStaticLucci_spec.md`
  - `Client/docs/migration/specs/CGOTileStaticReactive_spec.md`
  - `Client/docs/migration/specs/CGOTileStaticButton_spec.md`
  - `Client/docs/migration/specs/CGOTileStaticFishing_spec.md`
  - `Client/docs/migration/specs/CGOTileBox_spec.md`
  - `Client/docs/migration/specs/CGOTileBoxFixed_spec.md`
  - `Client/docs/migration/specs/CGOTileBoxMovable_spec.md`
  - `Client/docs/migration/specs/CGOTileMoveAbleBox_spec.md`
  - `Client/docs/migration/specs/CGOTileEntrance_spec.md`
  - `Client/docs/migration/specs/CGOTileGBB_spec.md`
  - `Client/docs/migration/specs/CComponentAddOnSpecialTile_spec.md`
  - `Client/docs/migration/specs/CMapActionTileControl_spec.md`
- **Simulation (`/porter`):**
  - `Client/sim/system/map_action.gd`
  - `Client/sim/tile/*.gd` (one `# @orig_class:` per file as listed above)
  - `Client/sim/sim_enums.gd` (only if an IDA-proved engine/promoted enum is needed)
- **View Adapters (Gated on `/analyst` R2 parity proof):**
  - `Client/view/tile/go_tile_passable_view.gd` (only if `CGOTilePassable` spec proves mask/alpha rendering parity exceeds `GameObjectView`)
  - `Client/view/tile/go_tile_static_reactive_view.gd` (only if `CGOTileStaticReactive` spec proves render parity exceeds `GameObjectView`)
- **Tests (`/qa-parity`):**
  - `Client/tests/system/test_map_action.gd`
  - `Client/tests/tile/test_*.gd` (one per ported tile class)
  - `Client/tests/run_tests.gd` (register all M1 suites)

## Acceptance Criteria
1. Every spec in `Client/docs/migration/specs/` follows `.agent/skills/analyst/SKILL.md`, cites exact `.i64` (`session_id: "9a95e716"`) addresses + pseudocode excerpts, explicitly evaluates R2 `view/` gating (`CGOTilePassable`, `CGOTileStaticReactive`), and records any unverified items as `UNKNOWN` without guessing.
2. Each `sim/` class extends `RefCounted` (or its `GameObject` / `GOTile*` / `MapAction` parent), uses exact bit-width helpers (`u8`, `s16`, `s32`, `u32`), and has zero `Node`/`SceneTree` dependencies.
3. `Client/.venv/Scripts/python.exe Client/tools/sync_port_status.py` reports all 20 M1 classes `done` (or IDA-proved `skipped` if redundant/abstract) with `missing: []`.
4. `Godot_v4.7.2-stable_win64_console.exe --headless --path Client --script res://tests/run_tests.gd` exits `0` with all suites passing.
5. `/review` against IDA + `git diff` passes with zero Critical or Major findings.
