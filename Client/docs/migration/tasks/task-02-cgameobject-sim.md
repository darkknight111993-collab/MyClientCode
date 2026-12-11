# Task 02: Port `CGameObject` Simulation Logic (`/porter`)

## Prerequisites
- `Client/docs/migration/specs/CGameObject_spec.md` completed and reviewed for `UNKNOWN`s.

## Allowed Files
- `Client/sim/game_object.gd` (`class_name GameObject`, `extends RefCounted`)
- `Client/tests/run_tests.gd` (headless test runner entrypoint)
- `Client/tests/test_game_object.gd` (unit tests from `CGameObject_spec.md` test vectors)

## Requirements
- Follow `.agent/rules/01-c-to-godot4-porting-standards.md`:
  - Pure `RefCounted` logic, zero `Node` / `SceneTree` dependency.
  - Static typing everywhere; preserve exact integer width/signedness and coordinate math from spec.
  - Mandatory tags: `# @orig_class: CGameObject`, `# @status: ...`, `# @missing: ...`, and `# @orig_method: 0xADDR ...` on every ported method.
- No `TODO`, `FIXME`, or `pass` stubs in methods marked `done`.

## Acceptance Criteria
- `Client/.venv/Scripts/python.exe Client/tools/sync_port_status.py` updates `Client/specs/port_manifest.json` and `Client/specs/PORT_STATUS.md` cleanly.
- `Godot_v4.7.2-stable_win64_console.exe --headless --path Client --script res://tests/run_tests.gd` exits `0` with all `test_game_object.gd` assertions passing.
