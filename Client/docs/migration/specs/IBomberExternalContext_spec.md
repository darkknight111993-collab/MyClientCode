# `IBomberExternalContext`

## Behavior summary
`IBomberExternalContext` (`sizeof = 4` bytes, vtable `0x00C208AC`, RTTI `.?AVIBomberExternalContext@@` at `0x00CABE30`) is the pure-virtual interface injected into `CGOBomber` to decouple player/match external queries (equipped slot codes, team/level/skin overrides, player names) from `CGameInfo` (in-game `CBomberExternalContextFC`) vs lobby/shop preview (`CBomberExternalContextPreview`).

## Class / state (`IBomberExternalContext` -> `IBomberExternalContext` in `Client/sim/bomber/i_bomber_external_context.gd`)

Extends `RefCounted`.
Evidence: Constructor `0x004B81AB`, Destructor `0x004B81B4`, Deleting dtor `0x004B81BB`, Helper dtor `0x004B820E`, vtable `0x00C208AC`.

- Pure interface (`m_vftable` at `this+0x00` only; concrete subclasses hold `CGameInfo*` or `CUser` preview data).

## Formulas and constants (with addresses)
1. **Constructor (`0x004B81AB`):**
   ```c
   *this = &IBomberExternalContext::`vftable'; // 0x00C208AC
   return this;
   ```
2. **Vtable Interface Contract (`0x00C208AC`, 10 slots, purecall `0x009DBB23` on slots `+0x04..+0x24`):**
   - `+0x00`: `~IBomberExternalContext(char a2)` (`0x004B81BB`, deleting dtor)
   - `+0x04`: `get_equip_slot_a(int player_idx, int slot_idx) -> int` (`0x004B822D` in FC; `0` in Preview)
   - `+0x08`: `get_equip_slot_b(int player_idx, int slot_idx) -> int` (`0x004B8239` in FC; `0` in Preview)
   - `+0x0C`: `get_char_code(int player_idx) -> int` (`0x004B8245` in FC; `0` in Preview)
   - `+0x10`: `get_user_ptr(int player_idx) -> int/ptr` (`0x004B8251` in FC; `255` at `0x004B837D` in Preview)
   - `+0x14`: `get_slot_field_112(int player_idx) -> int` (`0x004B825D` in FC; `0` at `0x004B8385` in Preview)
   - `+0x18`: `get_slot_field_496(int player_idx) -> int` (`0x004B8269` in FC; `0` at `0x004B8385` in Preview)
   - `+0x1C`: `get_slot_field_508(int player_idx) -> int` (`0x004B8275` in FC; `0` at `0x004B838A` in Preview)
   - `+0x20`: `get_slot_field_520(int player_idx) -> int` (`0x004B8281` in FC; `0` at `0x004B838F` in Preview)
   - `+0x24`: `get_player_name(int player_idx) -> String` (`0x004B828D` in FC; `""` at `0x004B8399` in Preview)

## Flow / state machine
- Stateless pure virtual interface implemented by `BomberExternalContextFC` and `BomberExternalContextPreview`.

## Enum mappings
- None.

## Test vectors (source: code-evidence)
1. **Default Pure-Interface Instantiation (`0x004B81AB`):**
   - `var ctx = IBomberExternalContext.new()` -> exposes all 9 virtual query methods (`get_equip_slot_a` .. `get_player_name`) returning safe base stubs (`0` / `""`).

## Functions covered (address list)
- `0x004B81AB` `IBomberExternalContext::IBomberExternalContext` (ctor)
- `0x004B81B4` `~IBomberExternalContext` (dtor), `0x004B81BB` deleting dtor, `0x004B820E` base dtor
- `0x00C208AC` `??_7IBomberExternalContext@@6B@` (vtable)

## UNKNOWN
1. **UNKNOWN:** Semantic domain names for the 3 player-slot fields `+496`, `+508`, `+520` (`sub_8E9C81`, `sub_8E9CA3`, `sub_8E9CC5`) until `CGOBomber` / `CGameInfo` callers are analyzed in M3b.
2. **R2 `view/` evaluation:** `No` `view/` adapter needed (pure interface).
