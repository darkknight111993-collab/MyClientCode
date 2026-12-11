# CGOTimebombBomber

## Behavior summary
- Player bomber avatar specialized for **Timebomb mode**.
- Uses **multiple inheritance**: extends `CGOGameBomber` (`0x005B231F` / `0x005AF829`) AND embeds `CSensorTrigger` (`sub_89FBF7`, `trigger_type = 2`) at byte offset `+12600` (`this[3150]`).
- Manages 5 Timebomb holder phases (`tb_phase` `0..4`):
  - `0`: Not holding Timebomb.
  - `1` (`> 1000` ms -> `2`): Grace/lockdown phase on `AcquireTimebomb` (`0x0074E899`). Saves original speed/bombs/power, forces speed `1`, maxes bombs (`sub_578979`), switches costume variant (`"%s_modified"` item `19`), plays SFX `161`. Restores speed when transitioning to `2`.
  - `2` (`5000 - elapsed < 1000` ms -> `3`): Passable phase; updates `CSensorTrigger` tile position on stage grid every tick (`0x0074EA6E`).
  - `3` (`> 5000` ms -> `4`): Critical warning phase (`sub_74E53B(this, 1)`).
  - `4` (`> 5500` ms): Calls `Detonate` (`0x0074E76F`, plays SFX `162`, spawns explosion if local player via `sub_6EFD24` and sends packet `156` sub-op `4`) and `ClearTimebomb` (`0x0074E943`, restores stats, stops SFX `161`, clears costume).
- `CanPassTimebombTo(other)` (`0x0074DF01`) returns `true` iff `tb_phase in {2, 3}` and `other.pos` lies inside `[x - 32, y - 14, 64, 28]`.
- `Render` (`0x0074E059`) calls `CGOGameBomber::Draw`, `RenderIndicator` (`0x0074DCCB` `"Game/TimebombIndicator"` when `tb_phase == 1`), and `RenderRoulette` (`0x0074DF72` `"Game/TimebombRoulette"` when roulette highlight is active and bomber is alive/untrapped, shifting `y -= 25` if mounted on vehicle `+2104`).
- **R2 `view/` evaluation:** `Yes` (optional thin view hooks / `view/` parity for `"Game/TimebombIndicator"` and `"Game/TimebombRoulette"` overlays + `"%s_modified"` item `19` visual), while `GOTimebombBomber` in `sim/` exposes `tb_phase`, `roulette_highlighted`, and `is_mounted` for the renderer.

## Class / state
- **Primary Vtable:** `0x00C5A10C` (`CGOTimebombBomber::vftable`)
- **Embedded `CSensorTrigger` Vtable (`+12600` / `this[3150]`):** `0x00C59E18`
- **Base class:** `CGOGameBomber` (`0x005B231F` ctor, `0x005AF829` dtor) + `CSensorTrigger` (`0x0089FBF7`, `trigger_type = 2` at `+12600`)

| Offset (DWORD index / bytes) | Field | Type | Init / Notes |
|---|---|---|---|
| `this[0..3149]` (`+0..+12599`) | `base` | `CGOGameBomber` | `sub_5B231F` |
| `this[3150..3152]` (`+12600`) | `m_sensorTrigger` | `CSensorTrigger` | `vtable 0x00C59E18`; `+0x14` `GetPower` (`0x0074DD4E`) returns constant `2` |
| `this[3153]` (`+12612`) | `m_nTimebombPhase` | `int` (`0..4`) | `0=None`, `1=Acquired(1s)`, `2=Passable`, `3=Warning(4s+)`, `4=Detonating` |
| `this[3154]` (`+12616`) | `m_nPrevTimebombPhase` | `int` | Tracks tile sensor add/remove transitions (`0x0074EA6E`) |
| `this[3155..3156]` (`+12620..+12624`) | `m_nLastSensorX/Y` | `int[2]` | Cached px coords for 40x40 grid `sub_72AFC1` / `sub_72F1AD` |
| `this[3157]` (`+12628`) | `m_dwAcquireRemainingMs` | `u32` | Countdown ms snapshot at `AcquireTimebomb` |
| `this[3158..3160]` (`+12632`) | `m_secSavedSpeed` | `SecureInt` | Saved `this+406` speed |
| `this[3161..3163]` (`+12644`) | `m_secSavedBombMax` | `SecureInt` | Saved `this+331` |
| `this[3164..3166]` (`+12656`) | `m_secSavedBombPower` | `SecureInt` | Saved `this+325` |
| `this[3171]` (`+12684`) | `m_nBombLoopSfxId` | `int` | `161` when active, `-1` cleared |
| `this[3172]` (`+12688`) | `m_bRouletteActive` | `bool` / `int` | Set by `CTimebombRoulette` (`sub_74DD28`) |
| `this[3173]` (`+12692`) | `m_bRouletteHighlighted` | `bool` / `int` | Set by `CTimebombRoulette` (`sub_74DD18`) |
| `this[3176]` (`+12704`) | `m_pRouletteObj` | `CGameObject*` | `"Game/TimebombRoulette"` overlay |

## Formulas and constants
- `IsAlive` (`0x0074DD52`): `GetState() != 1 && !IsTrapped()` (`sub_594D4A`).
- `CSensorTrigger::GetPower` (`0x0074DD4E`): returns `2`.
- `AcquireTimebomb` (`0x0074E899`): sets `speed = 1`, maxes bombs/power (`sub_578979`), plays SFX `161`, avatar costume `"%s_modified"` item `19` (`0x0074EBDA`).
- Phase thresholds (`0x0074E9B9`, `elapsed = m_dwAcquireRemainingMs - current_remaining_ms`):
  - `phase 1 -> 2`: `elapsed > 1000` (`0x3E8`) -> restores `speed = saved_base_speed` (`this+403`).
  - `phase 2 -> 3`: `5000 - elapsed < 1000` (`elapsed > 4000`) -> switches indicator to critical (`sub_74E53B(this, 1)`).
  - `phase 3 -> 4`: `elapsed > 5000` (`0x1388`).
  - `phase 4 -> explode`: `elapsed > 5500` (`0x157C`) -> calls `Detonate` (`0x0074E76F`, SFX `162`, pkt `156` sub-op `4`) and `ClearTimebomb` (`0x0074E943`).
- `CanPassTimebombTo` (`0x0074DF01`): `tb_phase in {2, 3}` and `Rect(x - 32, y - 14, 64, 28).contains(other.x, other.y)`.
- `RenderRoulette` (`0x0074DF72`): `y -= 25` if `this+2104` (mounted vehicle) is valid (`sub_58D4DA`).

## Flow / state machine
- **UpdateTimebombPhase (`0x0074E9B9`):**
```cpp
    v3 = this[3157] - sub_6E1F27(v2);
    switch ( this[3153] )
    {
      case 1:
        if ( v3 > 0x3E8 ) { this[3153] = 2; /* restore speed from this+403 */ }
        break;
      case 2:
        if ( 5000 - v3 < 0x3E8 ) { this[3153] = 3; sub_74E53B(this, 1); }
        break;
      case 3:
        if ( v3 > 0x1388 ) this[3153] = 4;
        break;
      default:
        if ( this[3153] == 4 && v3 > 0x157C ) { sub_74E76F((int)this); sub_74E943(this); }
        break;
    }
```
- **CanPassTimebombTo (`0x0074DF01`):**
```cpp
  v3 = this[3153];
  if ( v3 != 2 && v3 != 3 )
    return 0;
  // v4 = { v6[0] - 32, v6[1] - 14, 64, 28 }
  return sub_A21440(v4, v5[0], v5[1]);
```

## Enum mappings
- `tb_phase`: `0..4` (Timebomb bomber local countdown phase; distinct from `CTimebombComponent` FSM state `0..3`).

## Test vectors
- `acquire_timebomb(remaining_ms=80000)` -> `tb_phase = 1`, `speed = 1`, SFX `161`.
- `update_phase(remaining_ms=78999)` (`1001 > 1000`) -> `tb_phase = 2`, speed restored; `can_pass_to` now active for `[x-32, y-14, 64, 28]`.
- `update_phase(remaining_ms=75998)` (`5000 - 4002 = 998 < 1000`) -> `tb_phase = 3`.
- `update_phase(remaining_ms=74999)` (`5001 > 5000`) -> `tb_phase = 4` (`can_pass_to` returns `false`, sensor unregistered).
- `update_phase(remaining_ms=74499)` (`5501 > 5500`) -> detonates (SFX `162`, pkt `156` sub-op `4` if local) and clears (`tb_phase = 0`, stats restored).

## Functions covered
- `0x0074DD38` / `0x0074DD43` / `0x0074DD4E`: `CSensorTrigger` thunks (`GetPower() == 2`)
- `0x0074DD52`: `CGOTimebombBomber::IsAlive`
- `0x0074DD71`: `CGOTimebombBomber::~CGOTimebombBomber`
- `0x0074DCCB`: `CGOTimebombBomber::RenderIndicator` (`"Game/TimebombIndicator"`)
- `0x0074DF01`: `CGOTimebombBomber::CanPassTimebombTo`
- `0x0074DF72`: `CGOTimebombBomber::RenderRoulette` (`"Game/TimebombRoulette"`)
- `0x0074E059`: `CGOTimebombBomber::Render`
- `0x0074E3BD`: `CGOTimebombBomber::CGOTimebombBomber`
- `0x0074E76F`: `CGOTimebombBomber::Detonate`
- `0x0074E899`: `CGOTimebombBomber::AcquireTimebomb`
- `0x0074E943`: `CGOTimebombBomber::ClearTimebomb`
- `0x0074E9B9`: `CGOTimebombBomber::UpdateTimebombPhase`
- `0x0074EA6E`: `CGOTimebombBomber::StepAnim`
- `0x0074EBDA`: `CGOTimebombBomber::ApplyModifiedCostume` (`"%s_modified"` item `19`)

## UNKNOWN
- Exact fields inside `0x0074E53B` / `0x0074E619` indicator helper (e.g., frame index or animation toggle between normal vs warning indicator), and exact `sub_74E34B` check used by `CTimebombDetermined::Render`.
