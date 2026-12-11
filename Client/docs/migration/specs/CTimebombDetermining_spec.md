# CTimebombDetermining

## Behavior summary
- Roulette spinning state (index `1`) while awaiting the server's chosen Timebomb holder slot.
- On entry (`0x0074F4A9`), starts `CTimebombRoulette` (`sub_74DBE1`), records `m_dwEnterRemainingMs`, and resets `m_bTimeoutSent = 0`.
- During `Update` (`0x0074F4DE`), ticks `CTimebombRoulette::Step` (`sub_74DB09`). Once `m_dwEnterRemainingMs - current_remaining_ms > 3000` ms (`0xBB8`) and not yet sent, transmits packet `156` sub-op `2` and sets `m_bTimeoutSent = 1`.
- On packet (`0x0074F564`), when `*(pkt + 28) == 2`, stores target slot `*(pkt + 32)` on `CTimebombComponent` (`sub_74D407`) and transitions to state `2` (`CTimebombRouletteStopping`); otherwise logs `"Timebomb: determining State, packet error = %d, this is unpredicted condition. but go ahead!-_-;"` and delegates to `sub_74F955`.
- **R2 `view/` evaluation:** `No` — pure FSM state; roulette visuals are delegated to `CTimebombRoulette` / `CGOTimebombBomber`.

## Class / state
- **Vtable:** `0x00C5A560` (`CTimebombDetermining::vftable`)
- **Base class:** `CTimebombState` (`0x00C5A4E8`)
- **Size:** `0x14` (20 bytes / 5 DWORDs)

| Offset (bytes / DWORD) | Field | Type | Init (`0x0074F420`) | Notes |
|---|---|---|---|---|
| `+0..+8` (`this[0..2]`) | `base` | `CTimebombState` | `m_pComponent = a2` | Vtable `0x00C5A560` |
| `+12` (`this[3]`) | `m_dwEnterRemainingMs` | `u32` | `0` (`Enter` sets stage remaining ms) | Countdown snapshot |
| `+16` (`this[4]`) | `m_bTimeoutSent` | `bool` / `int` | `0` | Prevents resending pkt `156` sub-op `2` |

## Formulas and constants
- `ROULETTE_MIN_SPIN_MS = 0xBB8` (`3000` ms = 3 s) (`0x0074F4DE`).
- Packet opcode `156`, sub-op `2` (`0x0074F4DE` outbound request; `0x0074F564` inbound with `int32 target_slot` at `pkt + 32`).

## Flow / state machine
- **Update (`0x0074F4DE`):**
```cpp
void __thiscall sub_74F4DE(_DWORD *this)
{
  _DWORD *v2; // ecx
  _DWORD *v3; // eax
  _DWORD *v4; // eax
  _DWORD v5[13]; // [esp+10h] [ebp-38h] BYREF
  int v6; // [esp+44h] [ebp-4h]

  v2 = (_DWORD *)this[2];
  if ( v2 )
  {
    v3 = (_DWORD *)sub_74D414(v2);
    if ( v3 )
      sub_74DB09(v3);
  }
  if ( !this[4] )
  {
    v4 = (_DWORD *)sub_6FFFDB((_DWORD *)dword_E60924);
    if ( this[3] - sub_6E1F27(v4) > 0xBB8 )
    {
      sub_88849F(v5, 156);
      v6 = 0;
      sub_A65240(v5, 2);
      sub_888609(v5);
      this[4] = 1;
      v6 = -1;
      sub_8884DC(v5);
    }
  }
}
```
- **OnPacket (`0x0074F564`):**
```cpp
  v4 = (_DWORD *)a1[2];
  if ( v4 )
  {
    if ( *(_DWORD *)(a3 + 28) == 2 )
    {
      sub_74D407(v4, *(_DWORD *)(a3 + 32));
      sub_74D384((_DWORD *)a1[2], 2u);
    }
    else
    {
      // formats "Timebomb: determining State, packet error = %d..." -> sub_74D3B5 -> sub_74F955(a1, a3)
    }
  }
```

## Enum mappings
- `TimebombState` index `1`.

## Test vectors
- `enter(remaining_ms=90000)` -> starts roulette, `enter_remaining_ms=90000`, `timeout_sent=false`.
- `update(remaining_ms=86999)` -> steps roulette and emits packet `(156, sub_op=2)` once (`3001 > 3000`).
- `on_packet(sub_op=2, slot=3)` -> sets `component.holder_slot = 3` and transitions to state `2` (`CTimebombRouletteStopping`).

## Functions covered
- `0x0074F420`: `CTimebombDetermining::CTimebombDetermining`
- `0x0074F45B`: `CTimebombDetermining::~CTimebombDetermining`
- `0x0074F48A`: `CTimebombDetermining::`scalar deleting destructor'
- `0x0074F4A9`: `CTimebombDetermining::Enter`
- `0x0074F4DE`: `CTimebombDetermining::Update`
- `0x0074F564`: `CTimebombDetermining::OnPacket`

## UNKNOWN
- None.
