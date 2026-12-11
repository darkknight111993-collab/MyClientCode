# Task 01: Reverse-Engineer `CGameObject` (`/analyst`)

## Scope
- **Target Class:** `CGameObject` (root entity for bombs, tiles, bombers, ships, monsters, pets, items, effects)
- **Bundle:** `Client/docs/migration/bundles/CGameObject.md`
- **IDB:** `AnalizeVNClient/ca_unpacked.exe.i64` (`imagebase=0x400000`)

## Target Addresses & Investigations
1. Inspect `sub_58D1C9` (`0x0058D1C9`, ctor), `sub_419E08` (`0x00419E08`, copy/assign), and `sub_58D298` (`0x0058D298`, reset/dtor) plus their helper calls (`sub_413EED`, `sub_4419FE`, `sub_6E1592`, `sub_A67880`) to map exact field offsets (`this+0x00..0x8C+`).
2. Read primary and secondary vftables `0x00C1118C` (`??_7CGameObject@@6B@`) and `0x00C11180` (`??_7CGameObject@@6B@_0`) via `ida-pro-mcp` (`get_bytes`/`get_int`/`xrefs_to`):
   - Resolve `CGameObject::SetPos` (`vftable+0x60`) and all other virtual methods (update/tick, render/draw, visibility, state/animation).
   - Resolve why `0x004409CA` failed direct decompilation (locate the real state/sprite-name setter in `.i64`).
3. Confirm coordinate anchor (`40 * col`, `40 * row + 39` or other), animation state/frame progression, and `EObjectCategory` usage.

## Allowed Files
- `Client/docs/migration/specs/CGameObject_spec.md` (create/update ONLY this file)

## Acceptance Criteria
- Complete `Client/docs/migration/specs/CGameObject_spec.md` following `.agent/skills/analyst/SKILL.md` template.
- Every field offset, formula, and vtable slot cites exact `.i64` address + short pseudocode/disasm.
- Any unresolved behavior is explicitly marked `UNKNOWN`.
- No Godot code written in this task.
