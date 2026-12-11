# CIamBossBomberState

## Behavior summary
- Abstract base state class for IamBoss mode bomber roles (`CGOIamBossBomber`).
- Holds a back-pointer to its owning `CGOIamBossBomber` (`this[1] = owner`) and provides the virtual state interface in vtable `0x00C1EEE4` (deleting destructor `0x004A6D63`, `Update` at `vtable+8` called by `CGOIamBossBomber::StepAnim` `0x004A6249`).
- Concrete subclasses allocated by `CGOIamBossBomber` (`0x004A3E40`): `CHumanStateIamBoss` (`0x004A6C86`, 8 bytes), `CInfecteeStateIamBoss` (`0x004A6F61`, 20 bytes), `CIamBossState` (`0x004A6FD2`, 152 bytes), and `CSeedIamBossState` (`0x004A714D`, 152 bytes -> extends `CIamBossState`).
- **R2 `view/` evaluation:** `No` — pure simulation state base class.

## Class / state
- **Vtable:** `0x00C1EEE4` (`CIamBossBomberState::vftable`)
- **Base class:** None (root C++ polymorphic class -> `RefCounted` in GDScript)
- **Size:** `0x08` (8 bytes / 2 DWORDs)

| Offset (DWORD index / bytes) | Field | Type | Init (`0x004A6C11`) | Notes |
|---|---|---|---|---|
| `this[0]` (`+0`) | `vftptr` | `void*` | `0x00C1EEE4` | Base vtable |
| `this[1]` (`+4`) | `m_pOwner` | `CGOIamBossBomber*` | `a2` | Owner bomber |

## Formulas and constants
- 4 state slots on `CGOIamBossBomber` (`0x004A3E40`):
  - `slot 0`: `CHumanStateIamBoss` (`0x004A6C86`, 8 bytes)
  - `slot 1`: `CInfecteeStateIamBoss` (`0x004A6F61`, 20 bytes)
  - `slot 2`: `CIamBossState` (`0x004A6FD2`, 152 bytes)
  - `slot 3`: `CSeedIamBossState` (`0x004A714D`, 152 bytes, extends `CIamBossState`)

## Flow / state machine
- **Constructor (`0x004A6C11`) & Destructor (`0x004A6C7F`):**
```cpp
_DWORD *__thiscall sub_4A6C11(_DWORD *this, int a2)
{
  _DWORD *result; // eax

  result = this;
  *this = &CIamBossBomberState::`vftable';
  this[1] = a2;
  return result;
}

void __thiscall sub_4A6C7F(_DWORD *this)
{
  *this = &CIamBossBomberState::`vftable';
}
```

## Enum mappings
- Role indices `0..3` correspond to `HumanIamBoss`, `InfecteeIamBoss`, `IamBoss`, `SeedIamBoss`.

## Test vectors
- `IamBossBomberState.new(owner)` -> `owner_bomber == owner`.

## Functions covered
- `0x004A6C11`: `CIamBossBomberState::CIamBossBomberState`
- `0x004A6C7F`: `CIamBossBomberState::~CIamBossBomberState`
- `0x004A6D63`: `CIamBossBomberState::`scalar deleting destructor'
- `0x004A6C86` / `0x004A6F61` / `0x004A6FD2` / `0x004A714D`: concrete state ctors

## UNKNOWN
- Exact virtual slot stubs in `0x00C1EEE4` (`0x004A6C26..0x004A6C48`) and per-subclass overrides inside `CHumanStateIamBoss`, `CInfecteeStateIamBoss`, `CIamBossState`, and `CSeedIamBossState`.
