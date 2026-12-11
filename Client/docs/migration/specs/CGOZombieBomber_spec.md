# CGOZombieBomber

## Behavior summary
- Player bomber avatar specialized for **Zombie mode**.
- Extends `CGOGameBomber` (`sub_5B231F` ctor, `sub_5AF829` dtor) and composes 4 `CZombieBomberState` role instances (`this[3151..3154]`: `CHumanState`, `CInfecteeState`, `CZombieState`, `CSeedZombieState`) with active state pointer `this[3150]` defaulting to `CHumanState` (`this[3151]`).
- Embeds 4 visual/mode child effects (`CGameObject` subclasses) initialized invalid in ctor (`0x007AB992`):
  - `this[3165]`: `CLiquidMedicineEffect` (`0x00581318`)
  - `this[3205]`: anonymous effect (`0x00581468`, vtable `off_C318DC`)
  - `this[3244]`: `CGOInfectionEffect` (`0x00581510`)
  - `this[3280]`: `CGOSeedZombieEffect` (`0x00581649`)
- `StepAnim` (`0x007ABBF9`) increments `this[3318]`, calls active state `vtable+8` (`Update`), steps whichever of the 4 child effects are valid (`sub_58D4DA`), steps timers at `+3161`, `+3319`, `+3322` via `sub_4A44AD` if active (`sub_44B21E`), and calls `CGOGameBomber::StepAnim` (`sub_5B1472`).
- `Render` (`0x007AB305`) calls `CGOGameBomber::Draw` (`sub_5AFA39`), then if visible (`vtable+468`) renders the first valid effect among `CLiquidMedicineEffect`, `off_C318DC` (skipped on state `2`; shifted `x - 10` on bomber states `12, 20` and `x + 10` on `14, 22`), or `CGOInfectionEffect`, followed independently by `CGOSeedZombieEffect` if valid.
- **R2 `view/` evaluation:** `Yes` (optional `view/` parity for `CLiquidMedicineEffect`, directional `x +/- 10` effect `+3205`, `CGOInfectionEffect`, and `CGOSeedZombieEffect` overlays), while `sim/` (`GOZombieBomber`) holds role states, `tick_count`, and child effect validity/step updates.

## Class / state
- **Vtable:** `0x00C62A94` (`CGOZombieBomber::vftable`)
- **Base class:** `CGOGameBomber` (`0x005B231F` ctor, `0x005AF829` dtor)

| Offset (DWORD index / bytes) | Field | Type | Init (`0x007AB992`) | Notes |
|---|---|---|---|---|
| `this[0..3149]` (`+0..+12599`) | `base` | `CGOGameBomber` | `sub_5B231F` | Base game bomber |
| `this[3150]` (`+12600`) | `m_pCurState` | `CZombieBomberState*` | `this[3151]` (`CHumanState`) | Active Zombie role state |
| `this[3151..3154]` (`+12604..+12619`) | `m_pStates[4]` | `CZombieBomberState*[4]` | `CHuman`, `CInfectee`, `CZombie`, `CSeedZombie` | Owned and freed in `0x007AB5DA` |
| `this[3155..3160]` (`+12620..+12643`) | `m_secRoleFlags` | `SecureInt[2]` | `1`, `0` | Mode flags (`sub_4419FE`) |
| `this[3161..3163]` (`+12644..+12655`) | `m_timerPrimary` | `Timer` (`sub_4A3C82`) | `0` | Stepped in `StepAnim` if `sub_44B21E` |
| `this[3165..3204]` (`+12660`) | `m_effLiquidMedicine` | `CLiquidMedicineEffect` | `SetValid(0)` | Stepped/drawn first if valid |
| `this[3205..3243]` (`+12820`) | `m_effDirectional` | `CGameObject` (`off_C318DC`) | `SetValid(0)` | Skipped if `state == 2`; `x -= 10` (`12,20`), `x += 10` (`14,22`) |
| `this[3244..3279]` (`+12976`) | `m_effInfection` | `CGOInfectionEffect` | `SetValid(0)` | Mutually exclusive draw with above two (`else if`) |
| `this[3280..3315]` (`+13120`) | `m_effSeedZombie` | `CGOSeedZombieEffect` | `SetValid(0)` | Drawn independently if valid |
| `this[3316..3318]` (`+13264..+13275`) | `m_nCounters` | `int[3]` | `0, 1, 0` | `this[3318]` incremented each `StepAnim` |
| `this[3319..3324]` (`+13276..+13299`) | `m_timersAux[2]` | `Timer[2]` (`sub_4A3C82`) | `0, 0` | Stepped in `StepAnim` if `sub_44B21E` |

## Formulas and constants
- `Render` (`0x007AB305`) horizontal offset for `m_effDirectional` (`+3205`):
  - `state == 2`: hidden (not rendered)
  - `state == 12 || state == 20`: `x -= 10`
  - `state == 14 || state == 22`: `x += 10`

## Flow / state machine
- **StepAnim (`0x007ABBF9`):**
```cpp
  v2 = this[3150];
  ++this[3318];
  (*(void (__thiscall **)(int))(*(_DWORD *)v2 + 8))(v2);
  if ( sub_58D4DA(this + 3165) )
    (*(void (__thiscall **)(_DWORD *))(this[3165] + 84))(this + 3165);
  if ( sub_58D4DA(this + 3205) )
    (*(void (__thiscall **)(_DWORD *))(this[3205] + 84))(this + 3205);
  if ( sub_58D4DA(this + 3244) )
    (*(void (__thiscall **)(_DWORD *))(this[3244] + 84))(this + 3244);
  if ( sub_58D4DA(this + 3280) )
    (*(void (__thiscall **)(_DWORD *))(this[3280] + 84))(this + 3280);
  if ( sub_44B21E((int)(this + 3161)) )
    sub_4A44AD(this + 3161);
  if ( sub_44B21E((int)(this + 3319)) )
    sub_4A44AD(this + 3319);
  if ( sub_44B21E((int)(this + 3322)) )
    sub_4A44AD(this + 3322);
  return sub_5B1472(this);
```

## Enum mappings
- Role states `0..3` (`Human`, `Infectee`, `Zombie`, `SeedZombie`).

## Test vectors
- `GOZombieBomber.new()` -> creates 4 states (`Human`, `Infectee`, `Zombie`, `SeedZombie`), `cur_state = states[0]`, all 4 child effects initially invalid.
- `step_anim()` -> increments `step_counter` (`this[3318]`), ticks `cur_state.update()`, ticks valid child effects and active timers, delegates to `super.step_anim()`.
- `render()` with `eff_directional` valid and bomber `state == 12` -> renders at `(x - 10, y)`; `state == 14` -> `(x + 10, y)`; `state == 2` -> skipped.

## Functions covered
- `0x007AB992`: `CGOZombieBomber::CGOZombieBomber`
- `0x007AB5DA`: `CGOZombieBomber::~CGOZombieBomber`
- `0x007AB305`: `CGOZombieBomber::Render`
- `0x007ABBF9`: `CGOZombieBomber::StepAnim`

## UNKNOWN
- Exact packet / role-transition triggers switching `this[3150]` between `states[0..3]` and activating each of the 4 child effects (other methods in `0x00C62A94` vtable not inspected).
