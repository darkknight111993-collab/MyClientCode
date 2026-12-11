# `CBomberExternalContextFC`

## Behavior summary
`CBomberExternalContextFC` (`sizeof = 8` bytes, vtable `0x00C20934`, inherits `IBomberExternalContext`) is the live match/game-room implementation of `IBomberExternalContext` wrapping a `CGameInfo*` pointer (`this[1]`).
All 9 interface methods forward `(player_idx, ...)` directly to `CGameInfo` slot records (stride `580` bytes per player slot inside `game_info[121]`).

## Class / state (`CBomberExternalContextFC` -> `BomberExternalContextFC` in `Client/sim/bomber/bomber_external_context_fc.gd`)

Extends `IBomberExternalContext` (`Client/sim/bomber/i_bomber_external_context.gd`).
Evidence: Constructor `0x004B81DB`, Deleting dtor `0x004B840C`, `CGameInfo` accessors `0x004B822D..0x004B828D`, vtable `0x00C20934`.

| Offset | Original Field | Type | Default (`0x004B81DB`) | Godot Property | Evidence |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `this+0x04` (`[1]`) | `m_pGameInfo` | `CGameInfo*` | `a2` | `game_info: Variant` (array/dict of player slots) | `0x004B81FF` |

## Formulas and constants (with addresses)
1. **Constructor (`0x004B81DB(this, CGameInfo *a2)`):**
   - Sets `*this = &CBomberExternalContextFC::'vftable'` (`0x00C20934`), `this[1] = a2`.
2. **9 Virtual Forwarding Slots (`0x00C20934`, slot stride `580` bytes at `game_info[121] + 580 * player_idx`):**
   - `get_equip_slot_a(p, idx)` (`0x004B822D` -> `0x008E9814`): reads `obf_int` at `slot + 12 * (idx + 22)` (`+264`).
   - `get_equip_slot_b(p, idx)` (`0x004B8239` -> `0x008E983C`): reads `slot` helper at `0x008E983C`.
   - `get_char_code(p)` (`0x004B8245` -> `0x008E9C5F`): reads `obf_int` at `slot + 480`.
   - `get_user_ptr(p)` (`0x004B8251` -> `0x008E7762`): reads `dword` at `slot + 492`.
   - `get_slot_field_112(p)` (`0x004B825D` -> `0x008E9BB8`): reads `obf_int` at `slot + 112`.
   - `get_slot_field_496(p)` (`0x004B8269` -> `0x008E9C81`): reads `obf_int` at `slot + 496`.
   - `get_slot_field_508(p)` (`0x004B8275` -> `0x008E9CA3`): reads `obf_int` at `slot + 508`.
   - `get_slot_field_520(p)` (`0x004B8281` -> `0x008E9CC5`): reads `obf_int` at `slot + 520`.
   - `get_player_name(p)` (`0x004B828D` -> `0x008E77B5`): reads string/wide-str pair at `slot + 532`, `slot + 536`.

## Flow / state machine
- Pure stateless delegator to `game_info` player slot table (`0 <= player_idx < slot_count`), returning default values if `game_info` is null or index out of bounds.

## Enum mappings
- None.

## Test vectors (source: code-evidence)
1. **Slot Query Delegation (`0x004B822D..0x004B828D`):**
   - `fc = BomberExternalContextFC.new([{"char_code": 2, "equip_a": [10, 11], "slot_112": 1, "name": "Bazzi"}])`
   - `fc.get_char_code(0) == 2`, `fc.get_equip_slot_a(0, 0) == 10`, `fc.get_player_name(0) == "Bazzi"`, out-of-range `fc.get_char_code(5) == 0`.

## Functions covered (address list)
- `0x004B81DB` `CBomberExternalContextFC::CBomberExternalContextFC` (ctor), `0x004B840C` deleting dtor
- `0x004B822D`..`0x004B828D` 9 virtual forwarding slots (`0x008E9814`, `0x008E983C`, `0x008E9C5F`, `0x008E7762`, `0x008E9BB8`, `0x008E9C81`, `0x008E9CA3`, `0x008E9CC5`, `0x008E77B5`)
- `0x00C20934` `??_7CBomberExternalContextFC@@6B@` (vtable)

## UNKNOWN
1. **UNKNOWN:** Exact field semantic labels for `slot + 112`, `+496`, `+508`, `+520` in `CGameInfo` (requires `CGameInfo` / `CGOBomber` analysis).
2. **R2 `view/` evaluation:** `No` `view/` adapter needed.
