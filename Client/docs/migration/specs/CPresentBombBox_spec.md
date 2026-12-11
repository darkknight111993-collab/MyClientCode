# `CPresentBombBox`

## Behavior summary
`CPresentBombBox` (`sizeof >= 1408` bytes, primary vtable `0x00C494B8`, ctor `0x00658BF2`, dtor `0x00658B1A`, deleting dtor `0x00658BD3`, RTTI `0x00E36914`) is the Present Bomb Box reward-progress & tooltip widget controller embedded inside `CFxContext` (`0x008ECF03`) that tracks remaining playtime/games toward unlocking a present bomb reward tier (`0..5`, `10` reward entries per tier from `dword_E347D0`).
- **Construction (`0x00658BF2`):** Initializes 7 UI text/tooltip widgets (`this+52..+1180`, `sub_A7605C` = `188` bytes each), `tier_index = -1` (`this[346]`), `active_flag = 0` (`this[344]`), `reward_vector` (`this+1388`, reserved capacity `10` via `sub_4FAB6F`), and `enabled = 1` (`byte +1404`).
- **Setup & Progress (`0x00658CD9`):**
  - `Setup(enabled, tier_index, target_count, unit_minutes, elapsed_seconds, claimed_count)`:
    - Stores `target_count` (`this[1]`), `unit_minutes` (`this[2]`), `completed_units = min(elapsed_seconds / 60 / unit_minutes, target_count)`, `claimed_count` (`this[7]` = `+28`), `remaining_claimable = completed_units - claimed_count` (`this[4]` = `+16`), and `next_tick_ms = now_ms - 1000 * (elapsed_seconds % (60 * unit_minutes))`.
    - If `!IsEnabled()` (`0x00657CDD`: requires `enabled_flag && unit_minutes && target_count`), sets `claimed_count = target_count`, `remaining_claimable = 0`, `active_flag = 0`.
    - Populates `10` reward entries for `tier_index <= 5` from `dword_E347D0[70 * tier_index + 7 * i]` (`0x00658DB4`) and refreshes `"GlobalUI/Glob_ToolTip"` (`0x00657D41`).

## Class / state (`CPresentBombBox` -> `PresentBombBox` in `Client/sim/bomb/present_bomb_box.gd`)

Extends `RefCounted`.
Evidence: `0x00658BF2` (ctor), `0x00658B1A` (dtor), `0x00658BD3` (deleting dtor), `0x00658CD9` (`Setup`), `0x00657CDD` (`IsActive`), `0x00657D41` (`RefreshTooltip`), `0x00658E3B` (`MapItemCategory`), `0x00C494B8` (vtable).

| Offset | Original Field | Type | Default (`0x00658BF2`) | Godot Property | Evidence |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `this+0x04, +0x08` (`+1, +2`) | `m_nTargetCount, m_nUnitMinutes` | `int32, int32` | `0, 0` | `target_count: int = 0`, `unit_minutes: int = 0` | `0x00658C0F..12`, `0x00658CF8..FB` |
| `this+0x0C` (`+3`) | `m_dwLastTickMs` | `uint32` | `0` | `last_tick_ms: int = 0` | `0x00658C15`, `0x00658D39` |
| `this+0x10, +0x1C` (`+4, +7`) | `m_nReadyCount, m_nClaimedCount` | `SecureInt` x2 | `0, 0` | `ready_count: int = 0`, `claimed_count: int = 0` | `0x00658C18..24`, `0x00658D0F..1B` |
| `this+0x28` (`+10`) | `m_bEnabled` | `SecureInt` (`bool`) | `0` | `is_enabled: bool = false` | `0x00658C31`, `0x00657CD1` |
| `this+0x34..0x55F` | `m_uiSlots[7]` | `CUITextBox[7]` | `sub_A7605C` x7 | `tooltip_lines: Array[String]` | `0x00658C3D..97`, `0x00657D41` |
| `this+0x560..0x568` (`+344..+346`) | `m_bBoxActive, m_nTierIndex` | `int32` | `0, -1` | `box_active: bool = false`, `tier_index: int = -1` | `0x00658CA0..AD`, `0x00658D66` |
| `this+0x56C..0x578` (`+347..+349`) | `m_rewardList` | `std::vector` (`cap 10`) | `[]` | `rewards: Array` | `0x00658CC8`, `0x00658DB4` |

## Formulas and constants (with addresses)
1. **Elapsed Progress & Remainder (`0x00658D01..39`):**
   ```c
   int completed = min(elapsed_seconds / 60 / unit_minutes, target_count); // 0x658d01..07
   claimed_count = a7;                                                      // 0x658d0f
   ready_count = completed - a7;                                            // 0x658d1b
   last_tick_ms = now_ms - 1000 * (elapsed_seconds % (60 * unit_minutes));  // 0x658d39
   ```
2. **Active Predicate (`0x00657CDD`):**
   - `is_active = is_enabled && unit_minutes != 0 && target_count != 0`.
3. **Remaining Tooltip Count (`0x00657E14`):**
   - `remaining_to_max = target_count - ready_count - claimed_count`.

## Flow / state machine
- **Setup (`0x00658CD9`):** compute `completed` units & `ready_count` -> if inactive, clamp `claimed_count = target_count, ready_count = 0, box_active = false` -> populate up to `10` tier rewards (`tier <= 5`) -> format tooltip state.

## Enum mappings
- None (`0x00658E3B` maps item IDs `{117..252}` to `0..8` category icons, helper inside `0x00658B1A..0x006590F6`).
- **R2 `view/` evaluation:** `No` `view/` adapter needed in M5 (UI tooltip strings/layout handled when UI framework M17–M19 is ported).

## Test vectors (source: code-evidence)
1. **Progress Calculation (`0x00658CD9`):**
   - `setup(enabled=true, tier=1, target=5, unit_min=10, elapsed_sec=1320, claimed=1)` (`1320s = 22m`):
     - `completed = min(1320 / 60 / 10, 5) = 2`, `claimed_count == 1`, `ready_count == 1`, `remaining_to_max == 3`.
2. **Disabled Clamp (`0x00658D3E..5C`):**
   - `setup(enabled=false, tier=0, target=4, unit_min=5, elapsed_sec=600, claimed=0)` -> `claimed_count == 4`, `ready_count == 0`, `box_active == false`.

## Functions covered (address list)
- `0x00658BF2` `CPresentBombBox::CPresentBombBox` (ctor), `0x00658B1A` (dtor), `0x00658BD3` deleting dtor
- `0x00658CD9` `Setup`, `0x00657CD1` `SetEnabled`, `0x00657CDD` `IsActive`, `0x00657D41` `RefreshTooltip`
- `0x00658E3B` `MapItemIconCategory`
- `0x00C494B8` (vtable, RTTI `0x00E36914`)

## UNKNOWN
1. **UNKNOWN:** Exact reward struct fields inside `dword_E347D0` (`28` bytes per entry, `10` entries per tier `0..5`) and UI click/claim handler in `CFxContext` (`0x008ECA91` / M17–M19 UI).
