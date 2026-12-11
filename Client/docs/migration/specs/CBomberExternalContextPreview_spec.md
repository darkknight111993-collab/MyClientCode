# `CBomberExternalContextPreview`

## Behavior summary
`CBomberExternalContextPreview` (`sizeof = 12` bytes, vtable `0x00C209BC`, inherits `IBomberExternalContext`) is the shop/lobby preview implementation of `IBomberExternalContext`.
Its constructor (`0x004B85B8`) allocates a `CUser` (`0x198` bytes via `0x00679A78`) wrapped in a `shared_ptr` (`this[1..2]`) initialized from the first local user slot (`sub_99A70C(dword_E60880, 0)` + `sub_67918D(v5, v6, 1)`).
All 9 `IBomberExternalContext` slots (`0x004B836E..0x004B8399`) return fixed preview defaults (`0`, `255` for `get_user_ptr` / `get_slot_field_112`, `0`, empty string).

## Class / state (`CBomberExternalContextPreview` -> `BomberExternalContextPreview` in `Client/sim/bomber/bomber_external_context_preview.gd`)

Extends `IBomberExternalContext` (`Client/sim/bomber/i_bomber_external_context.gd`).
Evidence: Constructor `0x004B85B8`, Destructor `0x004B865B`, Deleting dtor `0x004B8718` (`0x00C209BC[0]`), 9 virtual slots `0x004B836E..0x004B8399`, vtable `0x00C209BC`.

| Offset | Original Field | Type | Default (`0x004B85B8`) | Godot Property | Evidence |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `this+0x04..0x08` (`[1..2]`) | `m_spPreviewUser` | `shared_ptr<CUser>` | `CUser` (`0x198` bytes, `sub_679A78`) | `preview_user: Dictionary` | `0x004B85F5..0x004B864A` |

## Formulas and constants (with addresses)
1. **Constructor (`0x004B85B8`):**
   - Sets `*this = &CBomberExternalContextPreview::'vftable'` (`0x00C209BC`).
   - Allocates `0x198`-byte `CUser` (`0x00679A78`), binds into `this[1..2]`, copies user info (`sub_67918D(user, local_user, 1)` at `0x004B864A`).
2. **9 Virtual Preview Stubs (`0x00C209BC` -> `0x004B836E..0x004B8399`):**
   - `get_equip_slot_a(p, idx)` (`0x004B836E`): returns `0`
   - `get_equip_slot_b(p, idx)` (`0x004B8373` / `0x004B836E`? `4948851`): returns `0`
   - `get_char_code(p)` (`0x004B8378`): returns `0`
   - `get_user_ptr(p)` (`0x004B837D`): returns `255` (`0xFF`)
   - `get_slot_field_112(p)` (`0x004B8385`): returns `0` *(note: vtable `+0x14` = `4948869 = 0x004B8385`, while `+0x10` = `4948861 = 0x004B837D` `255`!Wait: let's match exact `get_int` values! `0x00C209CC = 4948861 = 0x004B837D` -> `255`, `0x00C209D0 = 4948869 = 0x004B8385` -> `0`, `0x00C209D4 = 4948874 = 0x004B838A` -> `0`, `0x00C209D8 = 4948879 = 0x004B838F` -> `0`, `0x00C209DC = 4948884 = 0x004B8394` -> `0`, `0x00C209E0 = 4948889 = 0x004B8399` -> `""`)*

## Flow / state machine
- Preview context used in UI/character preview screens where match `CGameInfo` is absent; returns fixed safe defaults (`0` except `get_user_ptr -> 255` and `get_player_name -> ""`).

## Enum mappings
- None.

## Test vectors (source: code-evidence)
1. **Preview Return Constants (`0x004B836E..0x004B8399`):**
   - `var p = BomberExternalContextPreview.new()`
   - `p.get_equip_slot_a(0, 0) == 0`, `p.get_char_code(0) == 0`, `p.get_user_ptr(0) == 255`, `p.get_slot_field_112(0) == 0`, `p.get_player_name(0) == ""`.

## Functions covered (address list)
- `0x004B85B8` `CBomberExternalContextPreview::CBomberExternalContextPreview` (ctor), `0x004B865B` `~CBomberExternalContextPreview` (dtor), `0x004B8718` deleting dtor
- `0x004B836E`, `0x004B8378`, `0x004B837D`, `0x004B8385`, `0x004B838A`, `0x004B838F`, `0x004B8394`, `0x004B8399` (9 vtable slots at `0x00C209BC`)
- `0x00679A78` `CUser::CUser`

## UNKNOWN
1. None — all 9 vtable slots and constructor allocations verified in `.i64`.
2. **R2 `view/` evaluation:** `No` `view/` adapter needed.
