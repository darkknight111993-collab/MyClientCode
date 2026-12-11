# Task 05: Port `GameClock` & `timeGetTime` Wrapper (`/porter`)

## Prerequisites
- `Client/docs/migration/specs/Time_spec.md` completed and reviewed for `UNKNOWN`s.

## Allowed Files
- `Client/sim/game_clock.gd` (`class_name GameClock`, `extends RefCounted`)
- `Client/tests/test_game_clock.gd`
- `Client/tests/run_tests.gd` (register `TestGameClock.new()`)

## Requirements
- Follow `.agent/rules/01-c-to-godot4-porting-standards.md`:
  - Provide `time_get_time() -> int` using `Time.get_ticks_msec()` masked to 32-bit unsigned (`u32()`) by default, **plus** an injectable `clock_source: Callable` (or `set_mock_time_ms()`) so unit tests run deterministically without sleeping.
  - Implement `CGameClock` / `CServerSyncTimer` logic strictly from `Time_spec.md`, including 32-bit unsigned wrap-around on `now - prev`.
  - Mandatory tags: `# @orig_class:`, `# @status:`, `# @missing:`, `# @orig_method:`.
- Zero `TODO`, `FIXME`, or `pass` stubs.

## Acceptance Criteria
- `Client/.venv/Scripts/python.exe Client/tools/sync_port_status.py` updates `Client/specs/port_manifest.json` and `Client/specs/PORT_STATUS.md` cleanly.
- `Godot_v4.7.2-stable_win64_console.exe --headless --path Client --script res://tests/run_tests.gd` exits `0` with both `TestGameObject` and `TestGameClock` passing (including live `Time.get_ticks_msec()` smoke check + wrap-around vectors).
