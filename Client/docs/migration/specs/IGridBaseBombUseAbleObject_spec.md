# `IGridBaseBombUseAbleObject`

## Behavior summary
`IGridBaseBombUseAbleObject` (primary vtable `0x00C2F93C`, ctor `0x00577A2E`, dtor `0x00577A37`, deleting dtor `0x00577A3E`, RTTI `0x00E225D8`) is the abstract grid bomb-user interface inherited/embedded by bomb-placing entities (`CBombOwner` at `+8` via `0x00579BFF` and `CBombUseAble` via `0x00758A27`).
Base vtable `0x00C2F93C` binds `0x00577A3E` (deleting dtor) at `+0x00` and purecall (`0x009DC003` / `sub_9DC003` -> `10338083` = `0x009DBE23` `_purecall`) at `+0x04` and `+0x08`, while concrete implementers (`CBombOwner`, `CBombUseAble`) override grid query, bomb-pool allocation (`+0x0C`..`+0x54`), placement coords, and power/capacity queries.

## Class / state (`IGridBaseBombUseAbleObject` -> `IGridBaseBombUseAbleObject` in `Client/sim/bomb/i_grid_base_bomb_use_able_object.gd`)

Extends `RefCounted`.
Evidence: Constructor `0x00577A2E`, Destructor `0x00577A37`, Deleting dtor `0x00577A3E`, vtable `0x00C2F93C` (RTTI `0x00E225D8`).

| Offset | Original Field | Type | Default (`0x00577A2E`) | Godot Property | Evidence |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `this+0x00` | `m_vftable` | `void**` | `0x00C2F93C` | *(virtual method contract)* | `0x00577A30` |

## Formulas and constants (with addresses)
1. **Virtual Interface Contract (`0x00C2F93C` + concrete `CBombOwner` `0x00C2FA4C` / `CBombUseAble` `0x00C5ADF4` callers):**
   - `+0x00`: Deleting destructor (`0x00577A3E` in base, `0x00758C87` in `CBombUseAble`, `0x00579DC0`/`0x00579A67` in `CBombOwner`).
   - `+0x04`: `ResetOrInitBombs(bomb_type, ...)` (`0x005785B1` in `CBombOwner`, forwards to `this[1]+8` `+4` in `0x00758183`).
   - `+0x08`: `SetBombStats(cur_count, max_count, cur_power, max_power)` (`0x005787AE` in `CBombOwner`, forwards to `+8` in `0x00758A5E`).
   - `+0x0C`: `AllocateBombPool(pool_size)` (`0x00577AD6` in `CBombOwner`, forwards to `+12` in `0x00758192`).
   - `+0x14`: `GetBombPoolPtr()` (`0x00577B96` in `CBombOwner`).
   - Additional slots called by `CBombOwner::TryPlaceBomb` (`0x00578A16`): `+28` (`get_bomb_slot(idx)`), `+44` (`get_grid_pos(&row, &col)`), `+48`, `+68` (`is_special_flag`), `+84` (`get_owner_id`), `+124` (`get_owner_type`).

## Flow / state machine
- Pure abstract interface; concrete subclasses implement bomb pool, stats, and grid placement callbacks.

## Enum mappings
- None.

## Test vectors (source: code-evidence)
1. **Interface Surface (`0x00C2F93C`, `0x00578A16`):**
   - `IGridBaseBombUseAbleObject` instantiates as a `RefCounted` interface base exposing overridable virtual stubs (`reset_bombs`, `set_bomb_stats`, `allocate_bomb_pool`, `get_bomb_pool`, `get_grid_pos`, `get_owner_id`).

## Functions covered (address list)
- `0x00577A2E` `IGridBaseBombUseAbleObject::IGridBaseBombUseAbleObject` (ctor)
- `0x00577A37` `~IGridBaseBombUseAbleObject` (dtor), `0x00577A3E` deleting dtor
- `0x00C2F93C` `??_7IGridBaseBombUseAbleObject@@6B@` (vtable, RTTI `0x00E225D8`)

## UNKNOWN
1. **UNKNOWN:** Exact signatures for mid-vtable slots between `+0x1C` and `+0x78` on `0x00C2FA4C` not directly called from `0x00578A16` or `0x00866A7C` (implementers can add stubs as downstream bomb/AI classes call them).
2. **R2 `view/` evaluation:** `No` `view/` adapter needed (pure interface).
