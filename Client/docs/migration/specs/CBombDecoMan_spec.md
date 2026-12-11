# `CBombDecoMan`

## Behavior summary
`CBombDecoMan` (primary vtable `0x00C338FC`, ctor `0x0058F7B6`, dtor `0x0058F7E2`, deleting dtor `0x0058FB8F`, RTTI `0x00E2E45C`, inherits `TSingleton`-style base `sub_A67870`) resolves and caches custom decorative water-balloon and explosion asset keys (`"Bomb%03d"` at `0x00C33A08`, `"BombDeco/%s"` at `0x00C33A14`, `"Icon/Bomb%03dicon"` at `0x00C77364`).
When loading/checking a custom bomb skin (`deco_id`) in `sub_59200F` (`0x0059200F`, referencing `"CBombDecoMan::HasBombDecoObjTbl"`) and explosion skin in `sub_5922C9` (`0x005922C9`, referencing `"CBombDecoMan::HasBombExplosionObjTbl"`):
- Formats `"BombDeco/Bomb%03d"` via `0x00591EEF` + `0x00591F35`.
- Checks the preloaded sprite object table (`dword_E60948` via `sub_5C6D04`) and failure/cache set (`dword_EFAC40` via `sub_A392F0`).
- If missing from both and `allow_report != 0`, logs `"<prefix>Bomb%03d"` via `sub_9A0875` (`dword_E609CC`) and marks the key in `dword_EFAC40`.

## Class / state (`CBombDecoMan` -> `BombDecoMan` in `Client/sim/bomb/bomb_deco_man.gd`)

Extends `RefCounted`.
Evidence: Constructor `0x0058F7B6`, Destructor `0x0058F7E2`, Deleting dtor `0x0058FB8F`, `FormatBombId` `0x00591EEF`, `FormatBombDecoPath` `0x00591F35`, `CheckBombDecoTable` `0x0059200F`, `CheckExplosionTable` `0x005922C9`, vtable `0x00C338FC` (RTTI `0x00E2E45C`).

| Offset | Original Field | Type | Default (`0x0058F7B6`) | Godot Property | Evidence |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `this+0x00` | `m_vftable` | `void**` | `0x00C338FC` | *(singleton controller)* | `0x0058F7D0` |

## Formulas and constants (with addresses)
1. **Skin Name Formatting (`0x00591EEF`, `0x00591F35`, `0x00C77364`):**
   - `format_bomb_key(deco_id)` -> `"Bomb%03d" % deco_id` (`0x00591F25`, e.g. `1` -> `"Bomb001"`, `12` -> `"Bomb012"`).
   - `format_bomb_deco_path(deco_id)` -> `"BombDeco/" + format_bomb_key(deco_id)` (`0x00591F85`, e.g. `"BombDeco/Bomb001"`).
   - `format_bomb_icon_path(deco_id)` -> `"Icon/Bomb%03dicon" % deco_id` (`0x00C77364`).
2. **Table Lookup & Missing-Skin Guard (`0x0059200F`, `0x005922C9`):**
   - Checks registered object table (`sub_5C6D04 > -1`); if absent, checks negative cache (`sub_A392F0`); if still absent and `allow_report`, logs/records missing entry so missing skin lookups only report once.

## Flow / state machine
- **Lookup:** `deco_id` -> format `"BombDeco/Bomb%03d"` -> check loaded sprite/deco registry -> fallback to negative cache -> report once & cache if missing.

## Enum mappings
- None.

## Test vectors (source: code-evidence)
1. **Formatting (`0x00591EEF`, `0x00591F35`):**
   - `format_bomb_key(1)` == `"Bomb001"`.
   - `format_bomb_deco_path(1)` == `"BombDeco/Bomb001"`.
   - `format_bomb_deco_path(25)` == `"BombDeco/Bomb025"`.

## Functions covered (address list)
- `0x0058F7B6` `CBombDecoMan::CBombDecoMan` (ctor), `0x0058F7E2` `~CBombDecoMan` (dtor), `0x0058FB8F` deleting dtor
- `0x00591EEF` `FormatBombKey` (`"Bomb%03d"`), `0x00591F35` `FormatBombDecoPath` (`"BombDeco/%s"`)
- `0x0059200F` `CheckBombDecoTable` (`"CBombDecoMan::HasBombDecoObjTbl"`), `0x005922C9` `CheckBombExplosionTable` (`"CBombDecoMan::HasBombExplosionObjTbl"`)
- `0x00C338FC` `??_7CBombDecoMan@@6B@` (vtable, RTTI `0x00E2E45C`)

## UNKNOWN
1. **UNKNOWN:** `sub_591FA2`, `sub_5921A9`, `sub_5921EF`, and `sub_59225C` (explosion-string formatter variants used inside `0x0059200F` / `0x005922C9`) and singleton global pointer address for `CBombDecoMan` (`0x0058F7B6` had zero direct xrefs in `.i64`, possibly inlined).
2. **R2 `view/` evaluation:** `No` `view/` adapter needed (pure asset key resolver / table cache).
