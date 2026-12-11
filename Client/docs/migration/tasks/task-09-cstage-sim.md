# Task 09: Port `CStage` Base Simulation/Flow Logic (`/porter`)

## Prerequisites
- `Client/docs/migration/specs/CStage_spec.md` completed and reviewed for `UNKNOWN`s.

## Allowed Files
- `Client/sim/stage.gd` (`class_name Stage`, `extends RefCounted`)
- `Client/tests/test_stage.gd`
- `Client/tests/run_tests.gd` (register `TestStage.new()`)

## Requirements
- Follow `.agent/rules/01-c-to-godot4-porting-standards.md`:
  - Pure `RefCounted` logic, zero `Node` / `SceneTree` dependency.
  - Use `StageEnums` where applicable.
  - Mandatory tags: `# @orig_class: CStage`, `# @status:`, `# @missing:`, `# @orig_method: 0xADDR ...`.
- Zero `TODO`, `FIXME`, or `pass` stubs.

## Acceptance Criteria
- `Client/.venv/Scripts/python.exe Client/tools/sync_port_status.py` updates `Client/specs/port_manifest.json` and `Client/specs/PORT_STATUS.md` cleanly.
- `Godot_v4.7.2-stable_win64_console.exe --headless --path Client --script res://tests/run_tests.gd` exits `0` with all test suites passing.
