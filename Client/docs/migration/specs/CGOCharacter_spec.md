# `CGOCharacter`

## Behavior summary
**IDA Verification Finding:** `CGOCharacter` does **NOT** exist in `AnalizeVNClient/ca_unpacked.exe.i64` — `entity_query` across all RTTI/names matching `\\?AV.*(Bomber|CGOChar)` returns `.?AVCGOAvatar@@`, `.?AVCGOBomberBase@@`, `.?AVCGOBomber@@`, `.?AVCGOGameBomber@@`, `.?AVCGOAIBattleBomber@@`, `.?AVCGOSquareBomber@@`, `.?AVCGOCharDecorator@@`, `.?AVCGOBomberDecorator@@`, `.?AVCGOSquareCharDecorator@@`, and `.?AVCGOBigCharDecorator@@`, with **zero** `.?AVCGOCharacter@@` RTTI or vtables.
In the real inheritance chain:
- `CGOBomberBase` (`0x00592A2B`) inherits `CGOAvatar` (`0x0058EC45`), which inherits `CGameObject` (`0x0058D298`).
- `CGOBomber` (`0x005A3F7D`) directly calls `sub_592A2B` (`CGOBomberBase::CGOBomberBase`) as its sole `CGameObject` base (`0x005A3FAF`).
- Character cosmetic accessory rendering uses `CGOCharDecorator` (`RTTI 0x00E223F4`).

Because `Client/specs/port_manifest.json` tracks `CGOCharacter` (inherited from earlier static scaffold discovery), `/porter` should keep `Client/sim/bomber/go_character.gd` either as a documented minimal compatibility shim extending `GOBomberBase` (or marked `skipped` via `sync_port_status.py` if approved — keeping a thin pass-through class `GOCharacter extends GOBomberBase` ensures `CGOBomber` inheritance chain stays backward-compatible with `port_manifest.json` without duplicating `CGOAvatar` logic).

## Class / state (`CGOCharacter` -> `GOCharacter` in `Client/sim/bomber/go_character.gd`)

Extends `GOBomberBase` (`Client/sim/bomber/go_bomber_base.gd`).
Evidence: `0x005A3F7D` (`CGOBomber` ctor calls `sub_592A2B` `CGOBomberBase` directly; `0x00592A2B` calls `sub_58EC45` `CGOAvatar`). Zero binary fields belong to a separate `CGOCharacter` class.

| Offset | Original Field | Type | Default | Godot Property | Evidence |
| :--- | :--- | :--- | :--- | :--- | :--- |
| *(none — alias/pass-through)* | *(see `CGOBomberBase` / `CGOAvatar`)* | — | — | *(inherits all `GOBomberBase` state; optionally holds `char_id: int = 255` metadata)* | `0x005A3F7D`, `0x00592A2B` |

## Formulas and constants (with addresses)
- None (binary has no `CGOCharacter` class; `CGOBomber` directly calls `CGOBomberBase::CGOBomberBase` at `0x005A3FAF` and reads `character_id` from `CGOBomber+9320` via `sub_594E1E` at `0x00594E1E`).

## Flow / state machine
- Pass-through to `GOBomberBase`.

## Enum mappings
- `GameplayEnums.ECharacterId` (`CHAR_C00=0..`, `255` unset default at `CGOBomber+9320` / `0x005A3F7D`).

## Test vectors (source: code-evidence)
1. **Pass-through Inheritance (`0x005A3FAF`, `0x00592A2B`):**
   - `GOCharacter.new()` `is GOBomberBase` and `is GameObject`, and inherits `is_aligned_to_move_axis(dir)` behavior from `GOBomberBase`.

## Functions covered (address list)
- `0x00592A2B` `CGOBomberBase::CGOBomberBase` (direct base of `CGOBomber` at `0x005A3FAF`)
- `0x0058EC45` `CGOAvatar::CGOAvatar` (real base of `CGOBomberBase`)

## UNKNOWN
1. **IDA Inferred-Class Resolution:** `.?AVCGOCharacter@@` does not exist in `ca_unpacked.exe.i64`; real hierarchy is `CGameObject -> CGOAvatar -> CGOBomberBase -> CGOBomber`. Kept as a thin pass-through `GOCharacter extends GOBomberBase` only to satisfy `port_manifest.json` class entry (`CGOCharacter`) without breaking `M3` manifest coverage.
2. **R2 `view/` evaluation:** `No` `view/` adapter needed (`GOCharacter` has no distinct rendering logic).
