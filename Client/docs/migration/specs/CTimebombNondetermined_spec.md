# CTimebombNondetermined

## Behavior summary
- Initial idle state (index `0`) of the Timebomb mode FSM before a bomb holder is selected.
- On entry (`0x0074F682`), clears the roulette slot (`sub_74DAAF(r, -1)`), stops the roulette (`sub_74DC3E(r)`), records stage remaining time (`this[3]`), and clears the timeout-sent flag (`this[4] = 0`).
- During `Update` (`0x0074F6C4`), waits `20000` ms (`0x4E20` ms elapsed on the countdown timer); once elapsed and not yet sent, sends packet opcode `156` with sub-op `1` to request Timebomb determination, then sets `this[4] = 1`.
- On packet (`0x0074F733`), delegates to `CTimebombState::sub_74F955` (which transitions to state `1` `CTimebombDetermining` when sub-op `== 1`), or logs `"Timebomb: Nondetermined State, packet error = %d"` on unexpected sub-ops.
- **R2 `view/` evaluation:** `No` — pure simulation state logic; does not override `Render` (`0x0074F088` no-op).

## Class / state
- **Vtable:** `0x00C5A5E8` (`CTimebombNondetermined::vftable`)
- **Base class:** `CTimebombState` (`0x00C5A4E8`)
- **Size:** `0x14` (20 bytes / 5 DWORDs)

| Offset (bytes / DWORD) | Field | Type | Init (`0x0074F5F9`) | Notes |
|---|---|---|---|---|
| `+0..+8` (`this[0..2]`) | `base` | `CTimebombState` | `m_pComponent = a2` | Vtable `0x00C5A5E8` |
| `+12` (`this[3]`) | `m_dwEnterRemainingMs` | `u32` | `0` (`Enter` sets stage remaining ms) | Countdown snapshot at `Enter` |
| `+16` (`this[4]`) | `m_bTimeoutSent` | `bool` / `int` | `0` | Prevents resending pkt `156` sub-op `1` |

## Formulas and constants
- Stage timer is a **countdown** (`sub_6E1F27` remaining milliseconds), so elapsed ms since `Enter` is `m_dwEnterRemainingMs - current_remaining_ms`.
- `DETERMINE_REQUEST_DELAY_MS = 0x4E20` (`20000` ms = 20 s) (`0x0074F6C4`).
- Packet opcode `156`, sub-op `1` (`sub_88849F(v3, 156); sub_A65240(v3, 1);`).

## Flow / state machine
- **Update (`0x0074F6C4`):**
```cpp
void __thiscall sub_74F6C4(_DWORD *this)
{
  _DWORD *v2; // eax
  _DWORD v3[13]; // [esp+10h] [ebp-38h] BYREF
  int v4; // [esp+44h] [ebp-4h]

  if ( !this[4] )
  {
    v2 = (_DWORD *)sub_6FFFDB((_DWORD *)dword_E60924);
    if ( this[3] - sub_6E1F27(v2) > 0x4E20 )
    {
      sub_88849F(v3, 156);
      v4 = 0;
      sub_A65240(v3, 1);
      sub_888609(v3);
      this[4] = 1;
      v4 = -1;
      sub_8884DC(v3);
    }
  }
}
```
- **OnPacket (`0x0074F733`):** Calls `sub_74F955(this, pkt)`; if `0`, formats `"Timebomb: Nondetermined State, packet error = %d"` (`sub_74D3B5`).

## Enum mappings
- `TimebombState` index `0`.

## Test vectors
- `enter(remaining_ms=120000)` -> roulette stopped (`active=false`, `current_slot=-1`), `enter_remaining_ms=120000`, `timeout_sent=false`.
- `update(remaining_ms=100000)` -> `120000 - 100000 = 20000` (not `> 20000`), no packet emitted.
- `update(remaining_ms=99999)` -> `20001 > 20000`, emits packet `(156, sub_op=1)` once and sets `timeout_sent=true`.
- `on_packet(sub_op=1)` -> component transitions to state `1` (`CTimebombDetermining`).

## Functions covered
- `0x0074F5F9`: `CTimebombNondetermined::CTimebombNondetermined`
- `0x0074F634`: `CTimebombNondetermined::~CTimebombNondetermined`
- `0x0074F663`: `CTimebombNondetermined::`scalar deleting destructor'
- `0x0074F682`: `CTimebombNondetermined::Enter`
- `0x0074F6C4`: `CTimebombNondetermined::Update`
- `0x0074F733`: `CTimebombNondetermined::OnPacket`

## UNKNOWN
- None for core simulation behavior; `sub_74D3B5` exact error sink (client log / debug message helper) is a no-op or log hook in headless sim.
