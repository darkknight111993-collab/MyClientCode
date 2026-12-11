# `CBombOwnerNotBomber`

## Behavior summary
`CBombOwnerNotBomber` (`sizeof = 236` bytes / `0xEC`, primary vtable `0x00C2FC1C`, `IGridBaseBombUseAbleObject` vtable `0x00C2FB44`, ctor `0x00579E9F`, dtor `0x00579EE8`, RTTI `0x00E2D6C0` -> `CBombOwner`) represents non-bomber map hazards/spawners that place bombs (e.g. `"Tile12_Static/Truck00"` in `sub_866A7C` at `0x00866B0F..6A`).
It inherits `CBombOwner` completely (`0x00579BFF`) and overrides two methods:
- **`0x0057AEFB` (`0x0057AF13`, `IGridBaseBombUseAbleObject` slot `+4`):** Updates owner grid/world `(x, y)` at `this+12/+16`, repositions attached visual object `this[9]` (`vtable+104`), and calls `sub_57AE59` (`0x0057AE59`) to recompute bounding rect `[this+20..this+32]` with a `+10` padding expansion when `0 < this[25] <= this[24]`.
- **`0x0057AF28` (`0x0057AF36`, primary vtable `+0`):** Checks `sub_8E9A84(session, owner_id)` and if valid broadcasts a non-bomber bomb-spawn network packet `8` (`sub_888592(v7, 8)`) containing stage clock byte (`sub_6FFFA0`), 64-bit owner token (`vtable+36`), and `this[24]` count/type.

## Class / state (`CBombOwnerNotBomber` -> `BombOwnerNotBomber` in `Client/sim/bomb/bomb_owner_not_bomber.gd`)

Extends `BombOwner` (`Client/sim/bomb/bomb_owner.gd`).
Evidence: Constructor `0x00579E9F`, Destructor `0x00579EE8`, `UpdatePosAndBounds` `0x0057AEFB`/`0x0057AF13`, `BroadcastHazardBomb` `0x0057AF28`/`0x0057AF36`, `RecomputeBounds` `0x0057AE59`, vtables `0x00C2FC1C` / `0x00C2FB44`.

| Offset | Original Field | Type | Default (`0x00579E9F`) | Godot Property | Evidence |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `this+0x00..0xEB` | `CBombOwner` base | `CBombOwner` | `sub_579BFF(this, a2)` | *(inherited `BombOwner`)* | `0x00579EB3` |
| `this+12, 16` (`+3, +4`) | `m_nPosX, m_nPosY` *(iface view)* | `int, int` | `0, 0` | `hazard_x: int = 0`, `hazard_y: int = 0` | `0x0057AF06..0C` |
| `this+20..32` (`+5..+8`) | `m_boundsRect` *(x, y, w, h)* | `int[4]` | computed by `sub_57AE59` | `bounds_rect: Rect2i` | `0x0057AE59` (`0x0057AEA..F4`) |

## Formulas and constants (with addresses)
1. **Bounding Rect Recomputation (`sub_57AE59` at `0x0057AE59`):**
   - Sets `pad_x = 10, pad_y = 10` if `this[25] != 0 && this[25] <= this[24]`, else `0, 0` (`0x0057AE71..79`).
   - If `this[19]` non-zero: `rect = Rect2i(pos_x + off_x - pad_x/2, pos_y + off_y - pad_y/2, pad_x + w, pad_y + h)` (`0x0057AECE..F4`).
   - Else: `rect.x = pos_x - pad_x/2 - off_x - w`, `rect.w = w + pad_x`, `rect.h = pad_y + h` (`0x0057AE8B..C0`).
2. **Packet `8` Emit (`0x0057AF28`/`0x0057AF36`):**
   - Guards `sub_8E9A84(dword_E60884, owner_id)` -> sends packet opcode `8` with `(stage_byte, u64_token, this[24])`.

## Flow / state machine
- **Update Position (`0x0057AF13`):** sets `(hazard_x, hazard_y)` -> updates child sprite (`vtable+104`) -> calls `RecomputeBounds` (`0x0057AE59`).

## Enum mappings
- Network opcode `8` (`0x0057AF52`).

## Test vectors (source: code-evidence)
1. **Construction (`0x00579E9F`):**
   - `BombOwnerNotBomber.new(null)` `is BombOwner`, `bomb_deco_id == 1`, `stage_limit == 20`.

## Functions covered (address list)
- `0x00579E9F` `CBombOwnerNotBomber::CBombOwnerNotBomber` (ctor), `0x00579EE8` `~CBombOwnerNotBomber` (dtor)
- `0x0057AEFB` (`0x0057AF13`) `UpdatePosAndBounds`, `0x0057AE59` `RecomputeBounds`
- `0x0057AF28` (`0x0057AF36`) `BroadcastHazardBomb`
- `0x00C2FC1C` `??_7CBombOwnerNotBomber@@6B@`, `0x00C2FB44` (interface vtable, RTTI `0x00E2D6C0`)

## UNKNOWN
1. **UNKNOWN:** Meaning of `this[19..25]` inside `sub_57AE59` relative to `CBombOwner` sub-object offset (note `0x0057AEFB` is called via interface `+8` so `this` in `0x0057AE59` is `CBombOwner+8` shifted by `+8` bytes!).
2. **R2 `view/` evaluation:** `No` `view/` adapter needed (pure bomb spawner).
