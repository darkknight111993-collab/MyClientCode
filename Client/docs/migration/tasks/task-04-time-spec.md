# Task 04: Reverse-Engineer `CGameClock`, `CServerSyncTimer`, and `timeGetTime` (`/analyst`)

## Scope
- **Target Classes:** `CGameClock` (`0x006E1999`), `CServerSyncTimer` (`0x00944419`)
- **Bundles:**
  - `Client/.venv/Scripts/python.exe Client/tools/make_bundle.py --class CGameClock`
  - `Client/.venv/Scripts/python.exe Client/tools/make_bundle.py --class CServerSyncTimer`
- **IDB:** `AnalizeVNClient/ca_unpacked.exe.i64` (`imagebase=0x400000`)

## Target Investigations
1. Trace `CGameClock` (`0x006E1999`, `0x006E19D2`, vtable `0x00C54444` -> `0x006E1AD8`+) and xrefs to `CGameClock` to document all fields (`this+0x08`, `this+0x0C`, `this+0x28`, `this+0x30`, etc.) and methods.
2. Trace `CServerSyncTimer` (`0x00944419`, `0x0094445F`, vtable `0x00C80AF0`) and its calls to `dword_C0F408` / `dword_C0F1FC` (resolve which IAT slot is `winmm!timeGetTime` or `kernel32!GetTickCount` via xrefs/PE import or string/constant evidence).
3. Trace `dword_EA7058` (sub-tick ms used in `CGameObject::GetInterpolatedPos` `0x0058D66D`) to confirm the exact main-loop tick interval (e.g., 30 ms) and how `timeGetTime()` drives it.

## Allowed Files
- `Client/docs/migration/specs/Time_spec.md` (create/update ONLY this file)

## Acceptance Criteria
- Complete `Client/docs/migration/specs/Time_spec.md` following `.agent/skills/analyst/SKILL.md` template.
- Cite exact `.i64` addresses + pseudocode for every field, constant, and formula (`u32` wrap-around for `timeGetTime()`).
- Mark any unresolved IAT/method detail as `UNKNOWN`. No Godot code written.
