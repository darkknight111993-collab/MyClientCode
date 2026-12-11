# Task 11: Port `CGameStage` Round/Match Lifecycle (`/porter`)

## Prerequisites
- `Client/docs/migration/specs/CGameStage_spec.md` completed and reviewed for `UNKNOWN`s.

## Allowed Files
- `Client/sim/game_stage.gd` (`class_name GameStage`, `extends Stage`)
- `Client/tests/test_game_stage.gd`
- `Client/tests/run_tests.gd` (register `TestGameStage.new()`)

## Requirements
- Follow `.agent/rules/01-c-to-godot4-porting-standards.md`:
  - Pure `RefCounted` logic extending `Stage`, zero `Node` / `SceneTree` dependency.
  - Use `StageEnums.EStageId`, `StageEnums.EGameRoundState`, `GameplayEnums.EGameMode`, `GameplayEnums.EGameResult`, and `AssetEnums.ESoundId` (emit sound/event IDs, never play audio directly).
  - Mandatory tags: `# @orig_class: CGameStage`, `# @status:`, `# @missing:`, `# @orig_method: 0xADDR ...`.
- Zero `TODO`, `FIXME`, or `pass` stubs.

## Acceptance Criteria
- `Client/.venv/Scripts/python.exe Client/tools/sync_port_status.py` updates `Client/specs/port_manifest.json` and `Client/specs/PORT_STATUS.md` cleanly.
- `Godot_v4.7.2-stable_win64_console.exe --headless --path Client --script res://tests/run_tests.gd` exits `0` with all test suites passing.
