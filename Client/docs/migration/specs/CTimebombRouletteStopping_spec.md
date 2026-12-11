# CTimebombRouletteStopping

## Behavior summary
- Roulette deceleration / landing state (index `2`) after the server picks a holder slot.
- On entry (`0x0074F80D`), keeps/starts the roulette (`sub_74DBE1`), fetches the target slot from `CTimebombComponent::GetHolderSlot` (`sub_74D403`) into `this[3]`, and resets `m_dwLandedRemainingMs = 0`, `m_bLanded = 0`.
- During `Update` (`0x0074F86C`), while `!m_bLanded`, ticks `CTimebombRoulette::Step` (`sub_74DB09`). As soon as `Step` returns `m_nTargetSlot` (`this[3]`), sets `m_bLanded = 1` and snapshots `m_dwLandedRemainingMs = current_remaining_ms`. Once `m_dwLandedRemainingMs - current_remaining_ms > 200` ms (`0xC8`), clears `m_bLanded = 0` and transitions to state `3` (`CTimebombDetermined`).
- On packet (`0x0074F8DE`), delegates to `sub_74F955`; if unhandled, logs `"Roulette stoping State, packet error = %d"`.
- **R2 `view/` evaluation:** `No` — pure timing/FSM logic; roulette highlight rendering is handled by `CTimebombRoulette` / `CGOTimebombBomber`.

## Class / state
- **Vtable:** `0x00C5A640` (`CTimebombRouletteStopping::vftable`)
- **Base class:** `CTimebombState` (`0x00C5A4E8`)
- **Size:** `0x18` (24 bytes / 6 DWORDs)

| Offset (bytes / DWORD) | Field | Type | Init (`0x0074F7A0`) | Notes |
|---|---|---|---|---|
| `+0..+8` (`this[0..2]`) | `base` | `CTimebombState` | `m_pComponent = a2` | Vtable `0x00C5A640` |
| `+12` (`this[3]`) | `m_nTargetSlot` | `int` | `-1` | Set in `Enter` from `sub_74D403(comp)` |
| `+16` (`this[4]`) | `m_dwLandedRemainingMs` | `u32` | `0` | Snapshot when roulette reaches `m_nTargetSlot` |
| `+20` (`this[5]`) | `m_bLanded` | `bool` / `int` | `0` | `1` while waiting `200` ms pause |

## Formulas and constants
- `ROULETTE_LANDED_HOLD_MS = 0xC8` (`200` ms) (`0x0074F86C`).

## Flow / state machine
- **Update (`0x0074F86C`):**
```cpp
void __thiscall sub_74F86C(_DWORD *this)
{
  _DWORD *v2; // ecx
  _DWORD *v3; // eax
  _DWORD *v4; // eax
  _DWORD *v5; // eax
  _DWORD *v6; // ecx

  v2 = (_DWORD *)this[2];
  if ( v2 )
  {
    v3 = (_DWORD *)sub_74D414(v2);
    if ( v3 )
    {
      if ( this[5] )
      {
        v5 = (_DWORD *)sub_6FFFDB((_DWORD *)dword_E60924);
        if ( this[4] - sub_6E1F27(v5) > 0xC8 )
        {
          v6 = (_DWORD *)this[2];
          this[5] = 0;
          sub_74D384(v6, 3u);
        }
      }
      else if ( sub_74DB09(v3) == this[3] )
      {
        this[5] = 1;
        v4 = (_DWORD *)sub_6FFFDB((_DWORD *)dword_E60924);
        this[4] = sub_6E1F27(v4);
      }
    }
  }
}
```

## Enum mappings
- `TimebombState` index `2`.

## Test vectors
- `enter()` with `component.holder_slot = 5` -> `target_slot = 5`, `landed = false`.
- `update()` while `roulette.step()` returns `4` -> remains in state `2`, `landed = false`.
- `update(remaining_ms=60000)` when `roulette.step()` returns `5` -> `landed = true`, `landed_remaining_ms = 60000`.
- `update(remaining_ms=59799)` (`201 > 200` ms) -> transitions `component` to state `3` (`CTimebombDetermined`).

## Functions covered
- `0x0074F7A0`: `CTimebombRouletteStopping::CTimebombRouletteStopping`
- `0x0074F7DF`: `CTimebombRouletteStopping::~CTimebombRouletteStopping`
- `0x0074F84D`: `CTimebombRouletteStopping::`scalar deleting destructor'
- `0x0074F80D`: `CTimebombRouletteStopping::Enter`
- `0x0074F86C`: `CTimebombRouletteStopping::Update`
- `0x0074F8DE`: `CTimebombRouletteStopping::OnPacket`

## UNKNOWN
- None.
