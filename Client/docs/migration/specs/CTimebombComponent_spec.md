# CTimebombComponent

## Behavior summary
- Stage component (`CComponent` type ID `13`) orchestrating Timebomb mode across 4 FSM states (`Nondetermined`, `Determining`, `RouletteStopping`, `Determined`), a `CTimebombRoulette`, and bomber overlap / slot lookups.
- On construction (`0x0074D842`), initializes `CComponent` with ID `13`, creates `CTimebombRoulette`, allocates the 4 `CTimebombState` subclasses, sets initial `m_nHolderSlot = -1`, and initializes `m_pCurState` (transitioned to state `0` on `Init`/`Reset` calls `0x0074D428` / `0x0074D430` / `0x0074D43A`).
- `SetState(idx)` (`0x0074D384`) checks `idx <= 3`, calls `m_pCurState->Exit()`, updates `m_pCurState = m_pStates[idx]`, and calls `m_pCurState->Enter()`.
- `Update` (`0x0074D24F`) steps `m_pRoulette->StepSlotAnim()` (`0x0074DA4A`) and `m_pCurState->Update()`. `Render` (`0x0074D270`) renders `m_pRoulette` (`0x0074DA5B`) and `m_pCurState->Render(ctx)`.
- `FindFirstOverlap(slot)` (`0x0074D59C`) finds the first alive `CGOTimebombBomber` (`other_slot != slot`) whose position overlaps `holder.CanPassTimebombTo(other)` (`0x0074DF01`), returning `-1` if none (or `0` if `holder` itself is missing/invalid in stage).
- **R2 `view/` evaluation:** `No` — component controller logic in `sim/`.

## Class / state
- **Vtable:** `0x00C59D14` (`CTimebombComponent::vftable`)
- **Base class:** `CComponent` (`0x0073D1FF(this, 13)`, `0x0073D26E` dtor)
- **Layout (partial `CComponent` + `CTimebombComponent` fields):**

| Offset (DWORD index / bytes) | Field | Type | Init (`0x0074D842`) | Notes |
|---|---|---|---|---|
| `this[0..17]` (`+0..+71`) | `base` | `CComponent` | `id = 13` | `CComponent` base fields |
| `this[18]` (`+72`) | `m_nHolderSlot` | `int` | `-1` | Target/current holder slot (`0x0074D403` / `0x0074D407`) |
| `this[19]` (`+76`) | `m_pRoulette` | `CTimebombRoulette*` | `new CTimebombRoulette(this)` | `0x0074D414` getter |
| `this[20]` (`+80`) | `m_pCurState` | `CTimebombState*` | `0` / `SetState(0)` | Active FSM state |
| `this[21]` (`+84`) | `m_pStates[0]` | `CTimebombNondetermined*` | allocated | State `0` |
| `this[22]` (`+88`) | `m_pStates[1]` | `CTimebombDetermining*` | allocated | State `1` |
| `this[23]` (`+92`) | `m_pStates[2]` | `CTimebombRouletteStopping*` | allocated | State `2` |
| `this[24]` (`+96`) | `m_pStates[3]` | `CTimebombDetermined*` | allocated | State `3` |
| `this[25..31]` (`+100..+127`) | `m_strErrorLog` | `std::string` | empty | Written by `sub_74D3B5` |
| `this[32..33]` (`+128..+135`) | `m_nPad32_33` | `int[2]` | `0, 0` | Unknown auxiliary flags/counters |

## Formulas and constants
- `COMPONENT_ID = 13` (`0x0073D1FF(this, 13)`).
- State indices `0..3` enforced by unsigned check `if ( a2 <= 3 )` in `0x0074D384`.

## Flow / state machine
- **SetState (`0x0074D384`):**
```cpp
int __thiscall sub_74D384(_DWORD *this, unsigned int a2)
{
  int v3; // ecx
  int result; // eax
  int v5; // ecx

  if ( a2 <= 3 )
  {
    v3 = this[20];
    if ( v3 )
      result = (*(int (__thiscall **)(int))(*(_DWORD *)v3 + 16))(v3);
    v5 = this[a2 + 21];
    this[20] = v5;
    if ( v5 )
      return (*(int (__thiscall **)(int))(*(_DWORD *)v5 + 12))(v5);
  }
  return result;
}
```
- **FindFirstOverlap (`0x0074D59C`):**
```cpp
  v3 = (_DWORD *)sub_6E5C2B(v2, a2);
  if ( !v3 || !sub_58D4DA(v3) )
    return 0;
  v10 = dynamic_cast<CGOTimebombBomber*>(v3);
  for ( i = begin; i != end; i += 4 )
  {
    v9 = bomber->GetSlot();
    if ( v9 != a2 )
    {
      v8 = dynamic_cast<CGOTimebombBomber*>(*i);
      if ( v8 && sub_74DD52(v8) && sub_74DF01(v10, (int)v8) )
        return v9;
    }
  }
  return -1;
```

## Enum mappings
- `TimebombState`: `0 = Nondetermined`, `1 = Determining`, `2 = RouletteStopping`, `3 = Determined`.

## Test vectors
- `set_state(1)` when in state `0` -> calls `states[0].exit()`, sets `cur_state = states[1]`, calls `states[1].enter()`.
- `set_state(4)` -> ignored (`4 > 3`).
- `find_first_overlap(holder_slot=0)` when bomber `1` is alive and within `[x-32, y-14, 64, 28]` of holder `0` (in `tb_phase` `2` or `3`) -> returns `1`; if none overlap -> returns `-1`.

## Functions covered
- `0x0074D24F`: `CTimebombComponent::Update`
- `0x0074D270`: `CTimebombComponent::Render`
- `0x0074D34D`: `CTimebombComponent::GetBomberBySlot`
- `0x0074D384`: `CTimebombComponent::SetState`
- `0x0074D3B5`: `CTimebombComponent::SetLastError`
- `0x0074D403`: `CTimebombComponent::GetHolderSlot`
- `0x0074D407`: `CTimebombComponent::SetHolderSlot`
- `0x0074D414`: `CTimebombComponent::GetRoulette`
- `0x0074D428` / `0x0074D430` / `0x0074D43A`: lifecycle hooks calling `SetState(0)`
- `0x0074D59C`: `CTimebombComponent::FindFirstOverlap`
- `0x0074D6DA`: `CTimebombComponent::~CTimebombComponent`
- `0x0074D784`: `CTimebombComponent::`scalar deleting destructor'
- `0x0074D842`: `CTimebombComponent::CTimebombComponent`

## UNKNOWN
- Exact `CComponent` (`0x0073D1FF`) vtable/packet routing wrapper connecting network opcode `156` to `m_pCurState->OnPacket(pkt)` (and exact semantics of `this[32..33]`).
