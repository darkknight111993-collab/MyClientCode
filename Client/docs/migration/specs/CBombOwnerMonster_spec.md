# `CBombOwnerMonster`

## Behavior summary
`CBombOwnerMonster` (`sizeof = 268` bytes / `0x10C`, primary vtable `0x00C545FC`, `IGridBaseBombUseAbleObject` vtable `0x00C54524`, ctor `0x006E390C`, deleting dtor `0x006E39DB`, RTTI `0x00E3E65C` -> `CBombOwner`) extends `CBombOwner` (`0x00579BFF`) for monster-owned bombs (instantiated via `sub_6ED5A1` at `0x006ED5DD..FE` when monster slot `>= 0` and stored by monster ID in stage manager `this+8`).
It appends `8` dwords (`+59..+66`, `32` bytes) for monster owner IDs/timers initialized to `[0, -1, 0, 0, -1, -1, 0, 0]`, while sharing `CBombOwner`'s pool & stat logic (`0x005785B1`, `0x005787AE`, `0x00579DC0`).

## Class / state (`CBombOwnerMonster` -> `BombOwnerMonster` in `Client/sim/bomb/bomb_owner_monster.gd`)

Extends `BombOwner` (`Client/sim/bomb/bomb_owner.gd`).
Evidence: Constructor `0x006E390C`, Deleting dtor `0x006E39DB`, Allocator `0x006ED5A1` (`0x10C` bytes), vtables `0x00C545FC` / `0x00C54524`.

| Offset | Original Field | Type | Default (`0x006E390C`) | Godot Property | Evidence |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `this+0x00..0xEB` | `CBombOwner` base | `CBombOwner` | `sub_579BFF(this, a2)` | *(inherited `BombOwner`)* | `0x006E3920` |
| `this+0xEC..0xF8` (`+59..+62`) | `m_nMonsterUnk0, m_nMonsterSlot, m_nMonA, m_nMonB` | `int[4]` | `0, -1, 0, 0` | `monster_slot: int = -1`, `monster_flags_a: int = 0` | `0x006E393A..4C` |
| `this+0xFC..0x108` (`+63..+66`) | `m_nTargetRow, m_nTargetCol, m_nMonC, m_nMonD` | `int[4]` | `-1, -1, 0, 0` | `monster_target_row: int = -1`, `monster_target_col: int = -1` | `0x006E3952..64` |

## Formulas and constants (with addresses)
- Allocation size (`0x006ED5DD`): `0x10C` (`268` bytes = `236`B `CBombOwner` + `32`B monster fields).
- Vtable `0x00C545FC` delegates `TryPlaceBomb` (`0x00579E1A`) and destructor (`0x006E39DB` -> `0x00579A67`); interface vtable `0x00C54524` shares `0x005785B1` (`ResetBombs`) and `0x005787AE` (`SetBombStats`).

## Flow / state machine
- Constructed on demand by stage monster-bomb registry (`sub_6ED5A1` `0x006ED5A1`) whenever `monster_idx >= 0`.

## Enum mappings
- None.

## Test vectors (source: code-evidence)
1. **Default Construction (`0x006E390C`):**
   - `BombOwnerMonster.new(null)` `is BombOwner`, `monster_slot == -1`, `monster_target_row == -1`, `monster_target_col == -1`.

## Functions covered (address list)
- `0x006E390C` `CBombOwnerMonster::CBombOwnerMonster` (ctor), `0x006E39DB` deleting dtor
- `0x006ED5A1` `GetOrCreateMonsterBombOwner`
- `0x00C545FC` `??_7CBombOwnerMonster@@6B@`, `0x00C54524` (interface vtable, RTTI `0x00E3E65C`)

## UNKNOWN
1. **UNKNOWN:** Exact read/write sites of `+59..+66` (`this+0xEC..0x108`) across monster bomb-drop methods (`+0x0C..+0x78` on `0x00C54524`).
2. **R2 `view/` evaluation:** `No` `view/` adapter needed (pure ownership data).
