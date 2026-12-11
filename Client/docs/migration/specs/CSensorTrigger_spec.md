# `CSensorTrigger`

## Behavior summary
`CSensorTrigger` (`sizeof = 12` bytes / `3 * DWORD`, vftable `0x00C77DF4`) is a lightweight mixin/interface embedded in interactive map entities (such as `CGOBomb` at `+0x90` / `this+36` via `0x0058FFE1`, and `CGOTimebombBomber` at `this+3150` via `0x0074E3E3`).
It stores a `trigger_type` (`this+0x08`, e.g. `1` for `CGOBomb`, `2` for `CGOTimebombBomber`) and defines 3 pure-virtual sensor query slots (`+0x0C`, `+0x10`, `+0x14`) overridden by host classes. Host entities gate `GetTriggerType()` (`0x0089FC1B`) through `ESensorSuppressFlag` (`0x00591B38`), returning `0` when suppressed (`1` or `2`).

## Class / state (`CSensorTrigger` -> `SensorTrigger` in `Client/sim/sensor_trigger.gd`)

Evidence: `0x0089FBC3` (ctor), `0x0089FBF7` (dtor), `0x0089FC1B` (`GetTriggerType`), `0x00C77DF4` (vftable), `0x00591B38` (suppression gate).

| Offset | Original Field | Type | Default (`0x0089FBC3`) | Godot Property | Evidence |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `this+0x00` | `m_vftable` | `void**` | `0x00C77DF4` | *(implicit)* | `0x0089FBE0` |
| `this+0x08` | `m_nTriggerType` | `int32_t` | `a2` (`1` in `CGOBomb`, `2` in `CGOTimebombBomber`) | `trigger_type: int` | `0x0089FBE6`, `0x0089FC1B` |
| *(host)* | `m_sensorSuppressFlag` | `ESensorSuppressFlag` (`int32`) | `SENSOR_ACTIVE` (`0`) | `suppress_flag: int` | `0x0059114D`, `0x0059115F`, `0x00591B38` |

### Virtual Table (`0x00C77DF4`) vs `CGOBomb` Override (`0x00C3391C`)
| Slot | Base (`0x00C77DF4`) | `CGOBomb` (`0x00C3391C`) | Semantics |
| :--- | :--- | :--- | :--- |
| `+0x00` | `0x0089FC1F` | `0x0058FDB5` | Deleting destructor |
| `+0x0C` | `0x009DBF23` (`_purecall`) | `0x0059107C` -> `0x00591045` | **`GetGridRow()`** (`m_nRow` at `CGOBomb+428`; proved by `40 * row + 39` at `0x00591337`) |
| `+0x10` | `0x009DBF23` (`_purecall`) | `0x00591087` -> `0x00591050` | **`GetGridCol()`** (`m_nCol` at `CGOBomb+440`; proved by `40 * col` at `0x0059133A`) |
| `+0x14` | `0x009DBF23` (`_purecall`) | `0x00591092` | **`GetPower()`** (`m_nPower`, reads `SecureInt` at `CGOBomb+180` / `this+45`, populated at `0x005926A9` from `a2+48`, used as blast-ray length `v40` in `0x0072B007..0x0072B161`) |
| `+0x18` | `0x0089FC1B` | `0x0089FC1B` | `GetTriggerType()` -> returns `m_nTriggerType` (`this[2]`) |

## Formulas and constants (with addresses)
1. **Trigger Type Constants:**
   - `CGOBomb` passes `a2 = 1` (`0x0058FFE1`: `sub_89FBC3(this + 36, 1)`).
   - `CGOTimebombBomber` passes `a2 = 2` (`0x0074E3E3`: `sub_89FBC3(this + 3150, 2)`).
2. **Suppression Gate (`0x00591B38`, `0x0059114D`, `0x0059115F`):**
   ```c
   if (suppress_flag == 1 || suppress_flag == 2)
       return 0; // suppressed
   return sensor.GetTriggerType(); // 0x0089FC1B -> this[2]
   ```

## Flow / state machine
- **Construction:** `SensorTrigger.new(trigger_type)` sets `trigger_type` and `suppress_flag = GameplayEnums.ESensorSuppressFlag.SENSOR_ACTIVE` (`0`).
- **Evaluation:** Callers check `get_effective_trigger_type()`. When `suppress_flag` is `SENSOR_SUPPRESSED_1` (`1`) or `SENSOR_SUPPRESSED_2` (`2`), trigger is suppressed (`0`); otherwise returns `trigger_type`.
- **Virtual Queries:** In `SensorTrigger`, `get_grid_row()`, `get_grid_col()`, and `get_power()` (keeping `get_sensor_sub_state()` as a backward-compatibility alias) correspond to pure-virtual slots `+0x0C`, `+0x10`, `+0x14` (defaulting to `0` or overridden by subclasses like `GOBomb`).
- **Blast Power Proof (`0x00592609`, `0x00591092`, `0x0072AFC1`):**
  ```c
  // 0x0059269D..0x005926A9 (CGOBomb init from spawn param a2)
  v8 = sub_414543(a2 + 48);
  sub_413F32(this + 45, v8); // CGOBomb+180 (m_nPower)
  // 0x00591092 (CSensorTrigger::+0x14 on CGOBomb)
  return sub_414543((int)this + 36); // returns this[45] relative to CGOBomb base
  // 0x0072B007..0x0072B129 (CMap::RegisterBombSensor)
  v40 = (*(*a2 + 20))(a2); // +0x14 = GetPower()
  for (v7 = 1; v7 <= v40; ++v7) { /* mark 4 cardinal rays via dword_C7B88C */ }
  ```

## Enum mappings
- `ESensorSuppressFlag` (`GameplayEnums.ESensorSuppressFlag` in `Client/data/enums/gameplay_enums.gd`):
  - `SENSOR_ACTIVE = 0`
  - `SENSOR_SUPPRESSED_1 = 1`
  - `SENSOR_SUPPRESSED_2 = 2`
- No `ESwitch_*` enums require promotion.

## Test vectors (source: code-evidence)
1. **Constructor & Getter (`0x0089FBC3`, `0x0089FC1B`):**
   - `SensorTrigger.new(1)` -> `get_trigger_type() == 1`, `suppress_flag == GameplayEnums.ESensorSuppressFlag.SENSOR_ACTIVE` (`0`).
   - `SensorTrigger.new(2)` -> `get_trigger_type() == 2`.
2. **Suppression Gate (`0x00591B38`, `0x0059114D`, `0x0059115F`):**
   - `trigger_type = 1`, `suppress_flag = SENSOR_ACTIVE` (`0`) -> `get_effective_trigger_type() == 1`, `is_suppressed() == false`.
   - `suppress_flag = SENSOR_SUPPRESSED_1` (`1`) -> `get_effective_trigger_type() == 0`, `is_suppressed() == true`.
   - `suppress_flag = SENSOR_SUPPRESSED_2` (`2`) -> `get_effective_trigger_type() == 0`, `is_suppressed() == true`.
   - Non-suppressed custom value `suppress_flag = 3` -> `is_suppressed() == false`, `get_effective_trigger_type() == 1` (matches `== 1 || == 2` check at `0x0059114D`/`0x0059115F`).

## Functions covered (address list)
- `0x0089FBC3` `CSensorTrigger::CSensorTrigger`
- `0x0089FBF7` `CSensorTrigger::~CSensorTrigger`
- `0x0089FC1F` `CSensorTrigger::scalar_deleting_dtor`
- `0x0089FC1B` `CSensorTrigger::GetTriggerType` (`vftable+0x18`)
- `0x0059107C` / `0x00591045`, `0x00591087` / `0x00591050`, `0x00591092` (`CGOBomb` overrides of `+0x0C` `GetGridRow`, `+0x10` `GetGridCol`, `+0x14` `GetPower`)
- `0x00592609` (`0x005926A9` `CGOBomb` spawn init setting `m_nPower` at `+180`)
- `0x0072AFC1` (`0x0072B007..0x0072B161` `CMap::RegisterBombSensor` reading `+0x0C/+0x10/+0x14` for blast rays)
- `0x00591B38` / `0x0059114D` / `0x0059115F` (`ESensorSuppressFlag` gate)

## UNKNOWN
1. *(Resolved)* `0x00591337..0x00591345` proves `+0x0C` (`0x00591045`) is **`GetGridRow()`** and `+0x10` (`0x00591050`) is **`GetGridCol()`**; `0x005926A9`, `0x00591092`, and `0x0072B007..0x0072B161` prove `+0x14` (`CGOBomb+180`) is **`GetPower()`** (`m_nPower`, blast ray length in tiles). `SensorTrigger.get_sensor_sub_state()` is preserved as a compatibility alias for `get_power()`.
