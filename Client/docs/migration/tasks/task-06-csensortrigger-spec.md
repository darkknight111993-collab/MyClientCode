# Task 06: Reverse-Engineer `CSensorTrigger` (`/analyst`)

## Scope
- **Target Class:** `CSensorTrigger` (mixin/component used by `CGOBomb` at `+0x90` / `this+36` and other sensor entities)
- **Bundle:** `Client/.venv/Scripts/python.exe Client/tools/make_bundle.py --class CSensorTrigger`
- **IDB:** `AnalizeVNClient/ca_unpacked.exe.i64` (`imagebase=0x400000`)

## Target Investigations
1. Inspect `CSensorTrigger::CSensorTrigger` (`0x0089FBC3`), `CSensorTrigger::~CSensorTrigger` (`0x0089FBF7`), and vtable `0x00C77DF4` (`??_7CSensorTrigger@@6B@`) via `ida-pro-mcp`.
2. Inspect `xrefs_to` `0x0089FBC3` and `0x00C77DF4` (including `CGOBomb` overrides in `0x00C3391C` and `ESensorSuppressFlag` in `GameplayEnums`) to document all virtual methods, fields (`this+0x08` / `this[2]`), and trigger/suppress rules.

## Allowed Files
- `Client/docs/migration/specs/CSensorTrigger_spec.md` (create/update ONLY this file)

## Acceptance Criteria
- Complete `Client/docs/migration/specs/CSensorTrigger_spec.md` following `.agent/skills/analyst/SKILL.md` template.
- Every field, vtable slot, and rule cites exact `.i64` address + short pseudocode.
- Mark any unresolved behavior as `UNKNOWN`. No Godot code written.
