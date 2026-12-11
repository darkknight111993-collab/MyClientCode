# `CBombUseAble`

## Behavior summary
`CBombUseAble` (`sizeof = 12` bytes, primary vtable `0x00C5ADF4`, ctor `0x00758A27`, dtor `0x007586AB`, deleting dtor `0x00758C87`, RTTI `0x00E4131C` -> `IGridBaseBombUseAbleObject`) is a lightweight adapter/proxy implementing `IGridBaseBombUseAbleObject` on behalf of an owning NPC/entity (specifically embedded at `CGOAINpcBasicMon+1412` / `this[353]` via `0x0075A46E`).
It holds a raw host pointer (`this[1]`, `+4`) and a `boost::shared_ptr` control block pointer (`this[2]`, `+8`, released via `sub_401BFB` in `0x007586AB`) and forwards virtual grid/bomb slots (`+0x04`, `+0x08`, `+0x0C`, `+0x10`) to the host's `IGridBaseBombUseAbleObject` sub-interface at `this[1] + 8` (`0x00758183`, `0x00758A5E`, `0x00758192`, `0x00758A6D`).

## Class / state (`CBombUseAble` -> `BombUseAble` in `Client/sim/bomb/bomb_use_able.gd`)

Extends `IGridBaseBombUseAbleObject` (`Client/sim/bomb/i_grid_base_bomb_use_able_object.gd`).
Evidence: Constructor `0x00758A27`, Destructor `0x007586AB`, Deleting dtor `0x00758C87`, host embedding `0x0075A46E` (`CGOAINpcBasicMon`), vtable `0x00C5ADF4`.

| Offset | Original Field | Type | Default (`0x00758A27`) | Godot Property | Evidence |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `this+0x00` | `m_vftable` | `void**` | `0x00C5ADF4` | *(inherited `IGridBaseBombUseAbleObject`)* | `0x00758A46` |
| `this+0x04` (`[1]`) | `m_pHost` | `void*` (`shared_ptr.px`) | `0` | `host: RefCounted = null` | `0x00758A4C`, `0x00758A5E` |
| `this+0x08` (`[2]`) | `m_pHostRefCount` | `sp_counted_base*` | `0` (`sub_401BFB` on dtor) | *(implicit GDScript `RefCounted`)* | `0x00758A51`, `0x007586CA..D3` |

## Formulas and constants (with addresses)
1. **Virtual Forwarding (`0x00C5ADF4`):**
   - `+0x00` (`0x00758C87`): releases `this[2]` refcount if non-null (`0x007586AB`), optionally frees `this`.
   - `+0x04` (`0x00758183`): calls `(this[1] + 8)->vtable[1]()` (`+0x04`).
   - `+0x08` (`0x00758A5E`): calls `(this[1] + 8)->vtable[2]()` (`+0x08`).
   - `+0x0C` (`0x00758192`): calls `(this[1] + 8)->vtable[3]()` (`+0x0C`).
   - `+0x10` (`0x00758A6D`): calls `(this[1] + 8)->vtable[4]()` (`+0x10`).

## Flow / state machine
- **Proxy Lifecycle:** `ctor` zeroes `(host, ref)` -> host binds target -> virtual calls delegate through `host` (guarded for null in GDScript) -> `dtor` clears `host`.

## Enum mappings
- None.

## Test vectors (source: code-evidence)
1. **Default Construction & Safe Delegation (`0x00758A27`, `0x00758A5E`):**
   - `BombUseAble.new()` has `host == null`.
   - When `host` is bound to a `BombOwner` / mock `IGridBaseBombUseAbleObject`, `set_bomb_stats(...)` / `allocate_bomb_pool(...)` forwards cleanly to `host`.

## Functions covered (address list)
- `0x00758A27` `CBombUseAble::CBombUseAble` (ctor), `0x007586AB` `~CBombUseAble` (dtor), `0x00758C87` deleting dtor
- `0x00758183`, `0x00758A5E`, `0x00758192`, `0x00758A6D` (vtable forwarding thunks)
- `0x00C5ADF4` `??_7CBombUseAble@@6B@` (vtable, RTTI `0x00E4131C`)

## UNKNOWN
1. **UNKNOWN:** Exact method semantics of `CGOAINpcBasicMon`'s overrides on `0x00C5AF54` (covered when NPC monsters are ported in M8).
2. **R2 `view/` evaluation:** `No` `view/` adapter needed (pure logic proxy).
