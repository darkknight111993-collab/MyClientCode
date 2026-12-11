# Task 03: `CatalogDB` + `GameObject` Presentation Adapter (`/godot-adapter`)

## Prerequisites
- `Client/sim/game_object.gd` (`GameObject`) implemented and passing headless tests.

## Allowed Files
- `Client/view/catalog_db.gd` (`CatalogDB` — read-only loader for `res://Assets/` bypassing `.gdignore` via `FileAccess` / `Image.load_from_file`)
- `Client/view/game_object_view.gd` + optional `Client/view/game_object_view.tscn`

## Requirements
- Read-only access to `res://Assets/`:
  - Multi-Table `ObjectTable` priority: `fx` (main) -> `charte` -> `fxasset` -> `emote/*`, indexed by `(table_name, id)` and `by_name`.
  - Render `GameObject` position, `state_index`/`anim_frame`, and `visible` with nearest-neighbor filtering and `y-sort` / `z_index` matching spec.
- Zero game rules in `Client/view/` (presentation only, zero per-frame allocations in `_process`/`_physics_process`).

## Acceptance Criteria
- Project loads cleanly headless (`Godot_v4.7.2-stable_win64_console.exe --headless --path Client --quit`).
- Provide a short manual/visual verification checklist in the Walkthrough.
