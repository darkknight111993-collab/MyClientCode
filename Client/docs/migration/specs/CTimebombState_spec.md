# CTimebombState

## Behavior summary
- Abstract base state class for the Timebomb mode finite state machine (`CTimebombComponent`).
- Stores a back-pointer to its owning `CTimebombComponent` (`this[2]`) and defines the virtual lifecycle interface (`Enter`, `Exit`, `OnPacket`, `Update`, `Render`) used by `CTimebombComponent::SetState` (`0x0074D384`), packet dispatch (`0x0074D270`), and rendering (`0x0074D24F`? Wait: `0x0074D24F` is Update and `0x0074D270` is Render).
- Provides a shared default packet helper (`sub_74F955`): if packet sub-op (`*(pkt + 28)`) equals `1`, transitions `CTimebombComponent` to state `1` (`CTimebombDetermining`) and returns `1`.
- **R2 `view/` evaluation:** `No` — pure FSM base class; `Render` at `0x0074F088` (`vtable+0x1C`) is a no-op stub, and any HUD texture rendering belongs to concrete subclass `CTimebombDetermined`.

## Class / state
- **Vtable:** `0x00C5A4E8` (`CTimebombState::vftable`)
- **Base class:** `0x00A67870` (`RefCounted` / lightweight base object with vftable at `+0`, ref/pad at `+4`)
- **Size:** `0x0C` (12 bytes / 3 DWORDs)

| Offset (bytes / DWORD) | Field | Type | Init (`0x0074F033`) | Notes |
|---|---|---|---|---|
| `+0` (`this[0]`) | `vftptr` | `void*` | `0x00C5A4E8` | Base vtable |
| `+4` (`this[1]`) | `_base` | `int` | via `sub_A67870` | Base class field |
| `+8` (`this[2]`) | `m_pComponent` | `CTimebombComponent*` | `0` | Owner component back-pointer |

### Vtable slots (`0x00C5A4E8`)
| Slot | Address | Role |
|---|---|---|
| `+0x00` | `0x0074F08B` | Scalar deleting dtor |
| `+0x0C` | `_purecall` | `Enter()` |
| `+0x10` | `_purecall` | `Exit()` |
| `+0x14` | `0x0074F955` | `OnPacket(pkt)` (or shared sub-op `1` transition helper) |
| `+0x18` | `0x0074F087` | `Update()` (no-op) |
| `+0x1C` | `0x0074F088` | `Render(ctx)` (no-op) |

## Formulas and constants
- Timebomb FSM state indices (`CTimebombComponent::SetState` at `0x0074D384`):
  - `0` -> `CTimebombNondetermined`
  - `1` -> `CTimebombDetermining`
  - `2` -> `CTimebombRouletteStopping`
  - `3` -> `CTimebombDetermined`
- Shared start-determining packet sub-op (`0x0074F955`): `*(int*)(pkt + 28) == 1` -> `SetState(1)`.

## Flow / state machine
- **Shared sub-op `1` handler (`0x0074F955`):**
```cpp
int __thiscall sub_74F955(_DWORD *this, int a2)
{
  _DWORD *v2; // ecx

  v2 = (_DWORD *)this[2];
  if ( !v2 || *(_DWORD *)(a2 + 28) != 1 )
    return 0;
  sub_74D384(v2, 1u);
  return 1;
}
```
- **Component dispatch (`0x0074D24F` Update, `0x0074D270` Render):**
  - `sub_74D24F` invokes `(*(cur_state) + 24)(cur_state)` (`+0x18` `Update`).
  - `sub_74D270` invokes `(*(cur_state) + 28)(cur_state, ctx)` (`+0x1C` `Render`).

## Enum mappings
- No dedicated `Client/data/enums/*.gd` enum needed; `sim/bomb/timebomb_component.gd` state index constants `0..3` cover the 4 concrete states.

## Test vectors
- Calling `on_packet(sub_op=1)` with non-null `component` calls `component.set_state(1)` and returns `true`/`1`.
- Calling `on_packet(sub_op=2)` on base returns `false`/`0` with no state transition.
- Calling `on_packet(sub_op=1)` with null `component` returns `false`/`0`.

## Functions covered
- `0x0074F033`: `CTimebombState::CTimebombState`
- `0x0074F063`: `CTimebombState::~CTimebombState`
- `0x0074F08B`: `CTimebombState::`scalar deleting destructor'
- `0x0074F087`: `CTimebombState::Update` (no-op)
- `0x0074F088`: `CTimebombState::Render` (no-op)
- `0x0074F955`: `CTimebombState::HandleTransitionToDetermining` (`+0x14`)

## UNKNOWN
- Exact symbol name of base `0x00A67870` (lightweight 2-DWORD `RefCounted`-equivalent base object in client runtime).
