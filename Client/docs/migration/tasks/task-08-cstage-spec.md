# Task 08: Reverse-Engineer `CStage` (`/analyst`)

## Scope
- **Target Class:** `CStage` (base screen/stage class inherited by `CLoginStage`, `CLobbyStage`, `CPrepareStage`, `CGameStage`, etc.)
- **Bundle:** `Client/.venv/Scripts/python.exe Client/tools/make_bundle.py --class CStage`
- **IDB:** `AnalizeVNClient/ca_unpacked.exe.i64` (`imagebase=0x400000`)

## Target Investigations
1. Inspect `CStage::CStage` (`0x006A92FB`), `CStage::~CStage` (`0x006A588F`), and init/cleanup helpers (`0x006A54C3`, `0x006A52F0`) to map key fields (stage ID, active/pause/exit flags, transition target, BGM/sound/UI hooks).
2. Inspect `CStage` primary vtable (`0x00C51A54`) and secondary vtables (`0x00C51A28`, `0x00C51A14`, `0x00C51A0C`, `0x00C51A00`) via `ida-pro-mcp` (`get_bytes` + `decompile` core lifecycle/update/transition slots).
3. Check `StageEnums` (`EStageId`, `EGameRoundState`, etc.) usage and `CStage` callers (`0x008F88C5` / `dword_E60838` stage manager if relevant).

## Allowed Files
- `Client/docs/migration/specs/CStage_spec.md` (create/update ONLY this file)

## Acceptance Criteria
- Complete `Client/docs/migration/specs/CStage_spec.md` following `.agent/skills/analyst/SKILL.md` template.
- Every field offset, vtable slot, and lifecycle rule cites exact `.i64` address + short pseudocode.
- Mark any unresolved UI/network-only details as `UNKNOWN`. No Godot code written.
