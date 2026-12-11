# CTimebombDetermined

## Behavior summary
- Active bomb-holder state (index `3`) in the Timebomb FSM.
- On entry (`0x0074F247`), stops the roulette (`sub_74DC3E`), resets `m_nHolderSlot = -1`, `m_nPassCandidateSlot = -1`, `m_bHasPassCandidate = 0`, and applies `SetHolder(comp.GetHolderSlot())` (`sub_74F197`). On exit (`0x0074F27F`), calls `SetHolder(-1)`.
- `SetHolder(slot)` (`0x0074F197`) clears the prior holder (`sub_74E943`); if `slot` exists and is alive/untrapped (`sub_74DD52`), sets `m_nHolderSlot = slot` and calls `CGOTimebombBomber::AcquireTimebomb` (`sub_74E899`); otherwise resets `m_nHolderSlot = -1` and if `slot != -1` sends packet `156` sub-op `4` (holder dead/invalid notify).
- During `Update` (`0x0074F357` -> `0x0074F287`), only runs pass detection when `m_nHolderSlot` is the local player (`sub_8E9A84(dword_E60884, m_nHolderSlot)`) and alive. When `!m_bHasPassCandidate`, calls `CTimebombComponent::FindFirstOverlap` (`sub_74D59C`) and latches `m_nPassCandidateSlot` (`m_bHasPassCandidate = 1`). On subsequent ticks while `m_bHasPassCandidate == 1`, once the candidate leaves overlap (`!sub_74DF01(holder, candidate)`), transmits packet `156` sub-op `5` with `m_nPassCandidateSlot` and clears `m_bHasPassCandidate = 0`.
- On packet (`0x0074F364`), sub-op `3` sets roulette slot (`sub_74DAAF`), calls `SetHolder(*(pkt + 32))`, clears `m_bHasPassCandidate = 0`, and plays SFX `164` (`sub_6734D5`).
- `Render` (`0x0074F147`) draws `"Game/Kill_ImageNo-Revive"` (`this[6]`) when `sub_74E34B(holder, &idx)` yields `idx >= 0`.
- **R2 `view/` evaluation:** `No` for simulation (`TimebombDetermined`), optional HUD icon draw hook (`"Game/Kill_ImageNo-Revive"`) in stage/mode view if needed — keep `Render` metadata/no-op in `sim/`.

## Class / state
- **Vtable:** `0x00C5A50C` (`CTimebombDetermined::vftable`)
- **Base class:** `CTimebombState` (`0x00C5A4E8`)
- **Size:** `0x1C` (28 bytes / 7 DWORDs)

| Offset (bytes / DWORD) | Field | Type | Init (`0x0074F0C2`) | Notes |
|---|---|---|---|---|
| `+0..+8` (`this[0..2]`) | `base` | `CTimebombState` | `m_pComponent = a2` | Vtable `0x00C5A50C` |
| `+12` (`this[3]`) | `m_bHasPassCandidate` | `bool` / `int` | `0` | Updated by `sub_74F357` return of `sub_74F287` |
| `+16` (`this[4]`) | `m_nHolderSlot` | `int` | `-1` | Current Timebomb holder slot |
| `+20` (`this[5]`) | `m_nPassCandidateSlot` | `int` | `-1` | Pending overlapped bomber slot |
| `+24` (`this[6]`) | `m_pNoReviveTex` | `Texture*` | `"Game/Kill_ImageNo-Revive"` | Drawn in `0x0074F147` |

## Formulas and constants
- Packet `156` sub-op `3` (inbound): holder changed to `*(int*)(pkt + 32)`, plays SFX `164`.
- Packet `156` sub-op `4` (outbound from `SetHolder`): target slot `!= -1` is dead/trapped/missing (`!sub_74DD52`).
- Packet `156` sub-op `5` (outbound from `Update`): pass candidate `m_nPassCandidateSlot` appended via `sub_A65280` (`int32`).
- Asset: `"Game/Kill_ImageNo-Revive"` (`0x0074F0C2`). SFX ID: `164` (`0x0074F364`).

## Flow / state machine
- **SetHolder (`0x0074F197`):**
```cpp
    v4 = (int *)sub_74D34D(v3, this[4]);
    if ( v4 )
      sub_74E943(v4);
    v5 = (int *)sub_74D34D((_DWORD *)this[2], a2);
    v6 = v5;
    if ( v5 && sub_74DD52(v5) )
    {
      this[4] = a2;
      sub_74E899(v6);
    }
    else
    {
      this[4] = -1;
      if ( a2 != -1 )
      {
        sub_88849F(v7, 156);
        v8 = 0;
        sub_A65240(v7, 4);
        sub_888609(v7);
...
```
- **Update (`0x0074F357` -> `0x0074F287`):**
```cpp
  if ( this[3] )
  {
    v5 = (_DWORD *)sub_74D34D(v4, this[5]);
    if ( !sub_74DD52(v5) )
      return 0;
    if ( !sub_74DF01(v3, (int)v5) )
    {
      sub_88849F(v8, 156);
      v9 = 0;
      sub_A65240(v8, 5);
      sub_A65280(v8, this[5]);
      sub_888609(v8);
      return 0;
    }
  }
  else
  {
    if ( !v4 )
      return 0;
    v7 = sub_74D59C(v4, this[4]);
    if ( v7 < 0 )
      return 0;
    this[5] = v7;
  }
  return 1;
```
- **OnPacket (`0x0074F364`):**
```cpp
    if ( *(_DWORD *)(a3 + 28) == 3 )
    {
      v5 = (_DWORD *)sub_74D414(v4);
      if ( v5 )
        sub_74DAAF(v5, *(_DWORD *)(a3 + 32));
      sub_74F197(a1, *(_DWORD *)(a3 + 32));
      a1[3] = 0;
      sub_6734D5((int *)dword_E6083C, 164, 1, 0);
    }
```

## Enum mappings
- `TimebombState` index `3`.

## Test vectors
- `set_holder(slot=2)` with dead/trapped bomber `2` -> sets `holder_slot = -1` and emits packet `(156, sub_op=4)`.
- Local holder `0` overlaps alive bomber `1`: frame 1 latches `pass_candidate_slot = 1`, `has_pass_candidate = true`; frame 2 while still overlapping keeps `has_pass_candidate = true`; frame 3 when separated (`can_pass_to == false`) emits packet `(156, sub_op=5, target=1)` and resets `has_pass_candidate = false`.
- `on_packet(sub_op=3, slot=1)` clears bomber `0` (`ClearTimebomb`), acquires bomb on bomber `1` (`AcquireTimebomb`), resets `has_pass_candidate = false`, and triggers SFX `164`.

## Functions covered
- `0x0074F0C2`: `CTimebombDetermined::CTimebombDetermined`
- `0x0074F119`: `CTimebombDetermined::~CTimebombDetermined`
- `0x0074F228`: `CTimebombDetermined::`scalar deleting destructor'
- `0x0074F147`: `CTimebombDetermined::Render`
- `0x0074F197`: `CTimebombDetermined::SetHolder`
- `0x0074F247`: `CTimebombDetermined::Enter`
- `0x0074F27F`: `CTimebombDetermined::Exit`
- `0x0074F287`: `CTimebombDetermined::CheckPassOverlap`
- `0x0074F357`: `CTimebombDetermined::Update`
- `0x0074F364`: `CTimebombDetermined::OnPacket`

## UNKNOWN
- Exact screen coordinates of `"Game/Kill_ImageNo-Revive"` draw call inside `0x0074F147` (`sub_A26F80` arguments were elided by Hex-Rays in `0x0074F147`; requires disasm if a `view/` renderer draws it).
