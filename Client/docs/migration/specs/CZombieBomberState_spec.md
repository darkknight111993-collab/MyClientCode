# CZombieBomberState

## Behavior summary
- Abstract base state class for Zombie mode bomber roles (`CGOZombieBomber`).
- Holds an obfuscated `SecureInt` role/timer counter (`this[1..3]`, initialized to `0` in `0x007A7C3F`) and a back-pointer to its owning `CGOZombieBomber` (`this[4] = owner`).
- Defines lightweight virtual state hooks in vtable `0x00C62464`: scalar deleting destructor (`0x007A7C78`), virtual `Update` (`0x007A7A41` no-op in base, called at `vtable+8` by `CGOZombieBomber::StepAnim` `0x007ABBF9`), identity/pass-through helper (`0x007A7A52`), and `CanAction` / flag query (`0x007A7A63` returning `0` in base).
- Concrete subclasses allocated by `CGOZombieBomber` (`0x007AB992`): `CHumanState` (`0x007A7C97`), `CInfecteeState` (`0x007A7CF1`), `CZombieState` (`0x007A7D6F`), and `CSeedZombieState` (`0x007A7EDB` -> extends `CZombieState`).
- **R2 `view/` evaluation:** `No` — pure simulation state base class.

## Class / state
- **Vtable:** `0x00C62464` (`CZombieBomberState::vftable`)
- **Base class:** None (root C++ polymorphic class -> `RefCounted` in GDScript)
- **Size:** `0x14` (20 bytes / 5 DWORDs)

| Offset (DWORD index / bytes) | Field | Type | Init (`0x007A7C3F`) | Notes |
|---|---|---|---|---|
| `this[0]` (`+0`) | `vftptr` | `void*` | `0x00C62464` | Base vtable |
| `this[1..3]` (`+4..+15`) | `m_secCounter` | `SecureInt` | `0` (`sub_4419FE`) | `CHumanState` sets to `6` (`0x007A7C97`) |
| `this[4]` (`+16`) | `m_pOwner` | `CGOZombieBomber*` | `a2` | Owner bomber |

## Formulas and constants
- `CHumanState` (`0x007A7C97`) initializes `m_secCounter = 6`.
- Base `vtable+8` (`0x007A7A41`): no-op `Update()`; `0x007A7A52`: returns arg `a1`; `0x007A7A63`: returns `0`.

## Flow / state machine
- **Constructor (`0x007A7C3F`) & Destructor (`0x007A7A1A`):**
```cpp
_DWORD *__thiscall sub_7A7C3F(_DWORD *this, int a2)
{
  *this = &CZombieBomberState::`vftable';
  sub_4419FE(this + 1, 0);
  this[4] = a2;
  return this;
}

int __thiscall sub_7A7A1A(_DWORD *this)
{
  *this = &CZombieBomberState::`vftable';
  return sub_413EED(this + 1);
}
```
- **Role state slots on `CGOZombieBomber` (`0x007AB992`):**
  - `slot 0`: `CHumanState` (`0x007A7C97`, 20 bytes)
  - `slot 1`: `CInfecteeState` (`0x007A7CF1`, 32 bytes)
  - `slot 2`: `CZombieState` (`0x007A7D6F`, 152 bytes)
  - `slot 3`: `CSeedZombieState` (`0x007A7EDB`, 152 bytes, extends `CZombieState`)

## Enum mappings
- Role indices `0..3` correspond to `Human`, `Infectee`, `Zombie`, `SeedZombie`.

## Test vectors
- `ZombieBomberState.new(owner)` -> `owner_bomber == owner`, `counter == 0`, `update()` is a no-op, default query returns `0`.

## Functions covered
- `0x007A7C3F`: `CZombieBomberState::CZombieBomberState`
- `0x007A7A1A`: `CZombieBomberState::~CZombieBomberState`
- `0x007A7C78`: `CZombieBomberState::`scalar deleting destructor'
- `0x007A7A41` / `0x007A7A52` / `0x007A7A63`: `CZombieBomberState` virtual base stubs
- `0x007A7C97` / `0x007A7CF1` / `0x007A7D6F` / `0x007A7EDB`: concrete state ctors (`CHumanState`, `CInfecteeState`, `CZombieState`, `CSeedZombieState`)

## UNKNOWN
- Full per-subclass virtual overrides inside `CHumanState`, `CInfecteeState`, `CZombieState`, and `CSeedZombieState` (not enumerated in M6; `M6` only lists `CZombieBomberState`).
