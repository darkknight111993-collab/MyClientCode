# Task 10: Reverse-Engineer `CGameStage` Core Lifecycle & Round State (`/analyst`)

## Scope
- **Target Class:** `CGameStage` (inherits `CStage` -> `GameStage` in `Client/sim/game_stage.gd`)
- **Bundle:** `Client/.venv/Scripts/python.exe Client/tools/make_bundle.py --class CGameStage`
- **IDB:** `AnalizeVNClient/ca_unpacked.exe.i64` (`imagebase=0x400000`)

## Target Investigations
1. Inspect `CGameStage::CGameStage` (`0x0070CBAF`), `CGameStage::~CGameStage` (`0x0070D0FC`), and vtable `0x00C5556C` overrides:
   - `OnEnter`: `0x0071B519` (`vftable+0xB0`)
   - `OnUpdate`: `0x0070572A` (`vftable+0xB8`)
   - `OnLeave`: `0x00718C5A` (`vftable+0xC0`)
   - `OnPacket`: `0x0070147B` (`vftable+0xC4`) — summary of round-state packet triggers only.
2. Trace `StageEnums.EGameRoundState` (`ROUND_INTRO`, `ROUND_PLAYING`, `ROUND_SUDDEN_DEATH`, `ROUND_RESULT`), round timer/hurry-up thresholds, and `EGameMode` / `EGameResult` transitions.
3. Keep `CGOGameBomber`, `CGOBomb`, and `CGOTile` internal mechanics out of scope (document delegation points only).

## Allowed Files
- `Client/docs/migration/specs/CGameStage_spec.md` (create/update ONLY this file)

## Acceptance Criteria
- Complete `Client/docs/migration/specs/CGameStage_spec.md` following `.agent/skills/analyst/SKILL.md` template.
- Every field offset, formula, threshold, and round state transition cites exact `.i64` address + short pseudocode.
- Mark unresolved UI/network-only details as `UNKNOWN`. No Godot code written.
