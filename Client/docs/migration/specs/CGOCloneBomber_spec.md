# `CGOCloneBomber`

## Behavior summary
**IDA Verification Finding:** `CGOCloneBomber` does **NOT** exist as a C++ class, RTTI symbol, or vtable in `AnalizeVNClient/ca_unpacked.exe.i64`:
- `entity_query` on RTTI/names matching `\\?AV.*(Bomber|CGOChar)` returns zero `.?AVCGOCloneBomber@@` entries.
- `entity_query` on strings matching `CloneBomber|Item_Clone|Clone` returns only `"CSpecialTileAttrList::Clone"` (`0x00C105D8`) and `"Wave/Item_CloneBomber"` (`0x00C4C3F0`).
- `xrefs_to 0x00C4C3F0` has a single caller: `sub_BF8CAF` (`0x00BF8CAF`), the global sound-bank registration table.

Because `CGOCloneBomber` has no binary class or methods in `.i64` (and `Client/specs/port_manifest.json` lists `CGOCloneBomber` from earlier static scaffold discovery), `/porter` should keep `Client/sim/bomber/go_clone_bomber.gd` strictly as a documented minimal stub extending `GOGameBomber` (or mark `skipped` in `PORT_STATUS` via tag if appropriate — keeping `GOCloneBomber extends GOGameBomber` satisfies `port_manifest.json` cleanly without inventing unverified clone-bomber mechanics).

## Class / state (`CGOCloneBomber` -> `GOCloneBomber` in `Client/sim/bomber/go_clone_bomber.gd`)

Extends `GOGameBomber` (`Client/sim/bomber/go_game_bomber.gd`).
Evidence: Zero RTTI/vtables in `.i64`; single sound string `"Wave/Item_CloneBomber"` at `0x00C4C3F0` referenced in `0x00BF8CAF`.

| Offset | Original Field | Type | Default | Godot Property | Evidence |
| :--- | :--- | :--- | :--- | :--- | :--- |
| *(none in binary)* | — | — | — | *(inherits `GOGameBomber`)* | `0x00C4C3F0`, `0x00BF8CAF` |

## Formulas and constants (with addresses)
- None (`"Wave/Item_CloneBomber"` `0x00C4C3F0` is registered as a sound asset in `0x00BF8CAF`; no dedicated `CGOCloneBomber` simulation class exists in `.i64`).

## Flow / state machine
- Minimal pass-through extending `GOGameBomber` (no invented clone behavior).

## Enum mappings
- `ESoundId` audio asset `"Wave/Item_CloneBomber"` (`0x00C4C3F0`, registered in `0x00BF8CAF`).

## Test vectors (source: code-evidence)
1. **Stub Inheritance:**
   - `GOCloneBomber.new()` `is GOGameBomber` and `is GOBomber`.

## Functions covered (address list)
- `0x00BF8CAF` `RegisterSoundTable` (references `0x00C4C3F0` `"Wave/Item_CloneBomber"`)

## UNKNOWN
1. **UNKNOWN / Non-Existent Binary Class:** `.?AVCGOCloneBomber@@` is absent from `ca_unpacked.exe.i64`. If clone-bomber behavior is implemented server-side or via an `EItemCode` state flag on `CGOBomber`/`CGOGameBomber`, no binary client subclass exists for it in this `.i64`.
2. **R2 `view/` evaluation:** `No` `view/` adapter needed.
