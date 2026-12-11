# CGOIamBossBomber

## Behavior summary
- Player / boss bomber avatar specialized for **IamBoss mode**.
- Uses **multiple inheritance**: extends `CGOGameBomber` (`sub_5B231F` ctor, `sub_5AF829` dtor) AND embeds `CSkillCharacter` (`0x007EE95C` / `off_C157C4`) at byte offset `+12600` (`this[3150]`).
- Composes 4 `CIamBossBomberState` role instances (`this[3152..3155]`: `CHumanStateIamBoss`, `CInfecteeStateIamBoss`, `CIamBossState`, `CSeedIamBossState`) with active state pointer `this[3151]` defaulting to `CHumanStateIamBoss`, plus 2 child effects (`CGOInfectionEffect` at `this[3163]`, `CGOSeedZombieEffect` at `this[3199]`), a timer (`this[3238]`), boss HP/gauge fields (`m_nMaxHp = this[3245]`, `m_nHp = this[3246]`, `m_bShowGauge = this[3258]`), and 3 textures (`"IamBoss/B01_gaugebar"`, `"Game/BonusLife"`, `"Game/BonusLife_Bg"`).
- `StepAnim` (`0x004A6249`) increments `tick_count` (`this[3237]`), ticks active `CIamBossBomberState::Update()` (`vtable+8`), steps valid `CGOInfectionEffect` / `CGOSeedZombieEffect` and timer `+3238`; when in boss form (`vtable+180` -> `IsBoss()`), clamps position to stage bounds (`sub_4A2F3C`: right bound `40 * map_cols - 40`, top `<= 40` or bottom `>= 40 * map_rows`), updates boss skill ticks (`sub_4A40E0`), and if not moving (`this[381]+132`), runs boss tile damage/crush (`sub_4A6075`, destroying crushable blocks via packet `115` and `sub_7324C0`), then calls `CGOGameBomber::StepAnim` (`sub_5B1472`).
- `Render` (`0x004A30F8`) renders `CGOGameBomber::Draw` (`sub_5AFA39`), optional infection/seed effects, and when `IsBoss()` + `m_bShowGauge` (`this[3258]`), draws the boss HP gauge bar (`width = 86` at full HP, else `round((hp * 100.0 / max_hp) * 86.0 / 100.0)` clamped to `>= 1` if `hp > 0`).
- Also overrides center/UI anchor offsets when `IsBoss()` (`0x004A2704`: `x += 40, y -= 20`; `0x004A2886`: `x += 40, y -= 34`).
- **R2 `view/` evaluation:** `Yes` (boss HP gauge bar `"IamBoss/B01_gaugebar"` of max width `86` px, bonus life `"Game/BonusLife"` / `"Game/BonusLife_Bg"`, boss sprite offset `(x + 40, y - 34)` / `(x + 40, y - 20)`, and `CGOInfectionEffect` / `CGOSeedZombieEffect` overlays), while `sim/` (`GOIamBossBomber`) exposes `hp`, `max_hp`, `show_gauge`, `is_boss`, `cur_state`, and skill character data.

## Class / state
- **Primary Vtable:** `0x00C1EAB4` (`CGOIamBossBomber::vftable`)
- **Embedded `CSkillCharacter` (`+12600` / `this[3150]`):** `0x00C1E78C` (`CSkillCharacter::vftable` at `0x007EE95C`)
- **Base class:** `CGOGameBomber` (`0x005B231F` ctor, `0x005AF829` dtor) + `CSkillCharacter` (`+12600`)

| Offset (DWORD index / bytes) | Field | Type | Init (`0x004A3E40`) | Notes |
|---|---|---|---|---|
| `this[0..3149]` (`+0..+12599`) | `base` | `CGOGameBomber` | `sub_5B231F` | Base game bomber |
| `this[3150]` (`+12600`) | `m_skillCharacter` | `CSkillCharacter` | `off_C157C4` -> `0x00C1E78C` | MI skill interface (`sub_7EE95C`) |
| `this[3151]` (`+12604`) | `m_pCurState` | `CIamBossBomberState*` | `this[3152]` | Active state |
| `this[3152..3155]` (`+12608..+12623`) | `m_pStates[4]` | `CIamBossBomberState*[4]` | `Human`, `Infectee`, `Boss`, `Seed` | Freed in `0x004A2DB0` |
| `this[3156..3161]` (`+12624..+12647`) | `m_secBossFlags` | `SecureInt[2]` | `0, 0` | `sub_4419FE` |
| `this[3163..3198]` (`+12652`) | `m_effInfection` | `CGOInfectionEffect` | `SetValid(0)` | `sub_581510` |
| `this[3199..3234]` (`+12796`) | `m_effSeedZombie` | `CGOSeedZombieEffect` | `SetValid(0)` | `sub_581649` |
| `this[3235..3237]` (`+12940..+12951`) | `m_nCounters` | `int[3]` | `0, 1, 0` | `this[3237]` = `tick_count` |
| `this[3238..3240]` (`+12952`) | `m_timerSkill` | `Timer` (`sub_4A3C82`) | `0` | Stepped in `StepAnim` |
| `this[3245..3246]` (`+12980..+12987`) | `m_nMaxHp` / `m_nHp` | `int[2]` | `0, 0` | Read by `0x004A27EC` / `0x004A27F3` |
| `this[3247..3249]` (`+12988..+12999`) | `m_pGaugeTextures` | `Texture*[3]` | `"IamBoss/B01_gaugebar"`, `"Game/BonusLife"`, `"Game/BonusLife_Bg"` | HUD/world textures |
| `this[3257]` (`+13028`) | `m_nGaugeYOffsetOrAux` | `int` | `0` | Read by `0x004A2835` in `Render` |
| `this[3258]` (`+13032`) | `m_bShowGauge` | `bool` / `int` | `1` | Enables HP bar draw in `0x004A30F8` |

## Formulas and constants
- **HP gauge pixel width (`0x004A30F8`):**
  - If `hp == max_hp`: `width = 86`
  - Else if `hp <= 0`: `width = 0` (not drawn)
  - Else: `pct = hp * dbl_C10618 / max_hp`; `w = round(pct * 86.0 / dbl_C10618)` (where `dbl_C1ED90 = 86.0`); clamped to minimum `1` if `w < 1`.
- **Boss position offsets when `IsBoss()` (`vtable+180 != 0`):**
  - `0x004A2704`: `(x + 40, y - 20)`
  - `0x004A2886` (when `m_bShowGauge`): `(x + 40, y - 34)`
- **Boss stage clamp (`0x004A2F3C`):**
  - If `x + 40 >= 40 * map_cols`: snaps inside `x % 40` grid alignment (`v9[0] - 40 * (rect_left / 40)`).
  - If `y <= 40 || y >= 40 * map_rows`: snaps `y` to `(rect_top % 40)`.
- **Crush/destroy blocks (`0x004A6075`):** emits packet opcode `115` (`block_id, tile_x, tile_y, 1, 0`) and clears tile (`sub_7324C0`) inside stage bounds.

## Flow / state machine
- **StepAnim (`0x004A6249`):**
```cpp
  v2 = this[3151];
  ++this[3237];
  (*(void (__thiscall **)(int))(*(_DWORD *)v2 + 8))(v2);
  if ( sub_58D4DA(this + 3163) )
    (*(void (__thiscall **)(_DWORD *))(this[3163] + 84))(this + 3163);
  if ( sub_58D4DA(this + 3199) )
    (*(void (__thiscall **)(_DWORD *))(this[3199] + 84))(this + 3199);
  if ( sub_44B21E((int)(this + 3238)) )
    sub_4A44AD(this + 3238);
  if ( (*(int (__thiscall **)(_DWORD *))(*this + 180))(this) )
  {
    sub_4A2F3C(this);
    v4 = sub_4A3019(this, -1) != 1 ? 0 : 8;
    sub_4A40E0(this, this[3237], &v4);
    if ( !(*(int (__thiscall **)(_DWORD *, int))(this[381] + 132))(this + 381, -1) )
      sub_4A6075(this);
  }
  return sub_5B1472(this);
```

## Enum mappings
- Role states `0..3` (`HumanIamBoss`, `InfecteeIamBoss`, `IamBoss`, `SeedIamBoss`).

## Test vectors
- `max_hp = 100, hp = 100` -> `gauge_width = 86`.
- `max_hp = 1000, hp = 1` -> `gauge_width = max(1, round(0.086)) = 1`.
- `max_hp = 100, hp = 0` -> `gauge_width = 0` (gauge hidden).
- `is_boss = true, show_gauge = true` at `(200, 200)` -> gauge/label anchor `(240, 166)` (`0x004A2886`), hit/center offset `(240, 180)` (`0x004A2704`).

## Functions covered
- `0x004A3E40`: `CGOIamBossBomber::CGOIamBossBomber`
- `0x004A2DB0`: `CGOIamBossBomber::~CGOIamBossBomber`
- `0x004A2704`: `CGOIamBossBomber::GetCenterOffset` (`+40, -20`)
- `0x004A27EC` / `0x004A27F3` / `0x004A2835`: `GetMaxHp` / `GetHp` / `GetGaugeAux`
- `0x004A2886`: `CGOIamBossBomber::GetUIPos` (`+40, -34`)
- `0x004A2F3C`: `CGOIamBossBomber::ClampToBossArena`
- `0x004A30F8`: `CGOIamBossBomber::Render`
- `0x004A6075`: `CGOIamBossBomber::CrushBlocksInFootprint`
- `0x004A6249`: `CGOIamBossBomber::StepAnim`

## UNKNOWN
- Exact `CSkillCharacter` virtual method table overrides at `0x00C1E78C` and `sub_4A40E0` / `sub_4A597F` boss skill/tile-footprint internals (can be inspected when porting `GOIamBossBomber` skills in detail).
