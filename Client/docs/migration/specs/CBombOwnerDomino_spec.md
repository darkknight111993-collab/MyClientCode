# `CBombOwnerDomino`

## Behavior summary
`CBombOwnerDomino` (`sizeof = 240` bytes / `0xF0`, primary vtable `0x00C75F9C`, `IGridBaseBombUseAbleObject` vtable `0x00C75EC4`, ctor `0x008742DF`, dtor `0x00874317`, deleting dtor `0x00874478`, RTTI `0x00E47B5C` -> `CBombOwner`) extends `CBombOwner` (`0x00579BFF`) as the domino-mode bomb owner (allocated as `0xF0` bytes in `sub_866A7C` at `0x00866B7B..9E`, initialized with pool capacity `200` via interface `+12` `0x00866BC6` and `"Tile12_Static/Truck00"` / domino stats `(-1, -1, -1, 7, 6)` at `0x00866BE2`).
It reuses `CBombOwner`'s pool & stat methods (`0x005785B1`, `0x005787AE`, `0x00579E1A`) while storing domino-specific ownership/pool config (`4` bytes beyond `CBombOwner`'s `0xEC` base).

## Class / state (`CBombOwnerDomino` -> `BombOwnerDomino` in `Client/sim/bomb/bomb_owner_domino.gd`)

Extends `BombOwner` (`Client/sim/bomb/bomb_owner.gd`).
Evidence: Constructor `0x008742DF`, Destructor `0x00874317`, Deleting dtor `0x00874478`, Stage allocator `0x00866A7C` (`0x00866B7B..E2`), vtables `0x00C75F9C` / `0x00C75EC4`.

| Offset | Original Field | Type | Default (`0x008742DF` / `0x00866BC6`) | Godot Property | Evidence |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `this+0x00..0xEB` | `CBombOwner` base | `CBombOwner` | `sub_579BFF(this, a2)` (`pool_cap = 200` in stage) | *(inherited `BombOwner`)* | `0x008742F3`, `0x00866BC6` |

## Formulas and constants (with addresses)
- Allocation size (`0x00866B7B`): `0xF0` (`240` bytes).
- Stage initialization (`0x00866BC6..E2`): `allocate_bomb_pool(200)` (`+12`), `reset_bombs(-1, -1, -1, 7, 6, ...)`.

## Flow / state machine
- Lazily constructed once on stage (`this[490721]`) by `0x00866A7C` / `0x00866BE8`, allocates a `200`-bomb pool for domino chain bombs, and delegates bomb spawning to `CBombOwner` (`0x00579E1A`).

## Enum mappings
- None.

## Test vectors (source: code-evidence)
1. **Default & Domino Pool Setup (`0x008742DF`, `0x00866BC6`):**
   - `BombOwnerDomino.new(null)` `is BombOwner`, and `allocate_bomb_pool(200)` produces `bomb_pool.size() == 200`.

## Functions covered (address list)
- `0x008742DF` `CBombOwnerDomino::CBombOwnerDomino` (ctor), `0x00874317` `~CBombOwnerDomino` (dtor), `0x00874478` deleting dtor
- `0x00866A7C` / `0x00866BE8` (stage lazy allocator & `200`-slot pool setup)
- `0x00C75F9C` `??_7CBombOwnerDomino@@6B@`, `0x00C75EC4` (interface vtable, RTTI `0x00E47B5C`)

## UNKNOWN
1. **UNKNOWN:** Purpose of the extra `4` bytes (`0xEC..0xF0`) and any specialized slots beyond `+8` on `0x00C75EC4` (deferred to `CGOBombDomino` M4b inspection if needed).
2. **R2 `view/` evaluation:** `No` `view/` adapter needed (pure ownership controller).
