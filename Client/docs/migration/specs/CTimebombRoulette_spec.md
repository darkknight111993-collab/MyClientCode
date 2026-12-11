# CTimebombRoulette

## Behavior summary
- Controls the pre-assignment slot-selection roulette animation and SFX for Timebomb mode.
- Maintains `m_nCurrentSlot` (`this[2]`, initially `15`), `m_bActive` (`this[5]`), `m_nSfxId` (`this[6]`, `163` when playing, `-1` otherwise), `m_pCrownTex` (`"Game/Kill_Crown"`), and `m_pSlotObj` (`"Game/TimebombSlot"` `CGameObject`).
- `Step` (`0x0074DB09`) advances once every `> 200` ms (`0xC8`): stops prior SFX (`163`), plays SFX `163`, scans `(slot + 1) % 16` skipping missing or dead/trapped slots (`sub_74DD52`), and notifies every `CGOTimebombBomber` in the stage of whether its slot equals `m_nCurrentSlot` (`sub_74DD18`).
- `Start` (`0x0074DBE1`) and `Stop` (`0x0074DC3E`) toggle `m_bActive` (`1` / `0`), clear `m_nSfxId = -1`, stop any playing SFX, and notify all `CGOTimebombBomber` instances via `sub_74DD28(bomber, active)`.
- `Render` (`0x0074DA5B`) draws `m_pSlotObj` at HUD coordinates `(623, 43 * slot + 85)` when `!m_bActive`, `m_nCurrentSlot < 12`, and the bomber in `m_nCurrentSlot` is alive (`sub_74DD52`).
- **R2 `view/` evaluation:** `No` in `sim/` (simulation owns slot stepping and roulette active state); a HUD/stage `view/` layer may render `"Game/TimebombSlot"` at `(623, 43 * slot + 85)` and play SFX `163` from sim events/state.

## Class / state
- **Vtable:** `0x00C59E08` (`CTimebombRoulette::vftable`)
- **Base class:** `0x00A67870` (`RefCounted` / lightweight base)
- **Size:** `0x24` (36 bytes / 9 DWORDs)

| Offset (bytes / DWORD) | Field | Type | Init (`0x0074D977`) | Notes |
|---|---|---|---|---|
| `+0..+4` (`this[0..1]`) | `base` | `RefCounted` | `sub_A67870` | Vtable `0x00C59E08` |
| `+8` (`this[2]`) | `m_nCurrentSlot` | `int` | `15` | Active roulette slot (`0..15`, or `-1` cleared) |
| `+12` (`this[3]`) | `m_pCrownTex` | `Texture*` | `"Game/Kill_Crown"` | Loaded in ctor |
| `+16` (`this[4]`) | `m_dwLastStepRemainingMs` | `u32` | `0` | Countdown ms snapshot of last step |
| `+20` (`this[5]`) | `m_bActive` | `bool` / `int` | `0` | `1` while spinning (`Start`), `0` when stopped |
| `+24` (`this[6]`) | `m_nSfxId` | `int` | `-1` | Set to `163` in `sub_74DADB`, stopped in `sub_74DAF4` |
| `+28` (`this[7]`) | `m_pSlotObj` | `CGameObject*` | `0x90`-byte `CGameObject("Game/TimebombSlot")` | Rendered at `(623, 43 * slot + 85)` |
| `+32` (`this[8]`) | `m_pComponent` | `CTimebombComponent*` | `a2` | Owner component |

## Formulas and constants
- `ROULETTE_STEP_INTERVAL_MS = 0xC8` (`200` ms) (`0x0074DB09`).
- `MAX_ROULETTE_SLOTS = 16` (`v4 = (v4 + 1) % 16`) (`0x0074DB09`).
- `ROULETTE_SFX_ID = 163` (`0x0074DADB`, `0x0074DAF4`).
- HUD slot panel position (`0x0074DA5B`): `x = 623`, `y = 43 * m_nCurrentSlot + 85` (only when `m_nCurrentSlot < 12`).
- Assets: `"Game/Kill_Crown"`, `"Game/TimebombSlot"` (`0x0074D977`).

## Flow / state machine
- **Step (`0x0074DB09`):**
```cpp
  v3 = sub_6E1F27(v2);
  if ( this[4] - v3 > 0xC8 )
  {
    v4 = this[2];
    this[4] = v3;
    while ( 1 )
    {
      sub_74DAF4(this);
      sub_74DADB(this);
      v4 = (int)(v4 + 1) % 16;
      v5 = (_DWORD *)this[8];
      if ( v5 )
      {
        v6 = (_DWORD *)sub_74D34D(v5, v4);
        if ( v6 && sub_74DD52(v6) )
          break;
      }
      if ( v4 == this[2] )
        return this[2];
    }
    this[2] = v4;
    // iterates stage bombers, calling sub_74DD18(bomber, slot == this[2])
  }
  return this[2];
```
- **Render (`0x0074DA5B`):**
```cpp
  if ( !*(_DWORD *)(this + 20) && *(_DWORD *)(this + 28) )
  {
    v3 = *(_DWORD **)(this + 32);
    if ( v3 )
    {
      v4 = (_DWORD *)sub_74D34D(v3, *(_DWORD *)(this + 8));
      if ( v4 && sub_74DD52(v4) )
      {
        v5 = *(_DWORD *)(this + 8);
        if ( v5 < 12 )
          (*(void (__thiscall **)(_DWORD, int, int, int))(**(_DWORD **)(this + 28) + 24))(
            *(_DWORD *)(this + 28), a2, 623, 43 * v5 + 85);
      }
    }
  }
```

## Enum mappings
- None.

## Test vectors
- Alive players in slots `[0, 2, 5]`; `current_slot = 15`, `last_step_remaining_ms = 50000`.
- `step(remaining_ms = 49799)` (`50000 - 49799 = 201 > 200`): advances `(15 + 1) % 16 = 0` -> valid alive bomber `0` -> `current_slot = 0`, bomber `0` receives `highlighted=true`, bombers `2, 5` receive `highlighted=false`.
- Next `step(remaining_ms = 49598)` (`201 > 200`): skips slot `1` (missing/dead), lands on `2` -> `current_slot = 2`.
- `render()` while `active=false`, `current_slot=2`, bomber `2` alive -> HUD slot position `(623, 43 * 2 + 85) = (623, 171)`.

## Functions covered
- `0x0074D977`: `CTimebombRoulette::CTimebombRoulette`
- `0x0074DA0D`: `CTimebombRoulette::~CTimebombRoulette`
- `0x0074DABC`: `CTimebombRoulette::`scalar deleting destructor' (vtable `+0x00`)
- `0x0074DA4A`: `CTimebombRoulette::StepSlotAnim`
- `0x0074DA5B`: `CTimebombRoulette::Render`
- `0x0074DAAF`: `CTimebombRoulette::SetCurrentSlot`
- `0x0074DADB`: `CTimebombRoulette::PlayTickSfx`
- `0x0074DAF4`: `CTimebombRoulette::StopTickSfx`
- `0x0074DB09`: `CTimebombRoulette::Step`
- `0x0074DBE1`: `CTimebombRoulette::Start`
- `0x0074DC3E`: `CTimebombRoulette::Stop`

## UNKNOWN
- Exact reason `m_pCrownTex` (`"Game/Kill_Crown"`) is loaded in `0x0074D977` while `0x0074DA5B` renders `m_pSlotObj` (`"Game/TimebombSlot"`), and whether `m_pCrownTex` is drawn in an uninspected helper.
