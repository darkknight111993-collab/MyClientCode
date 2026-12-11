# CGOTimebombDisplay

## Behavior summary
- In-game mission banner / display object shown during Timebomb mode (`"Dialog/DlgMissionTimebomb"`, formatted string `"MissionTimbombMsg"`).
- Extends `CGODisplay` (`0x0073E8C2`), which itself extends `CGameObject` (`0x0058D298`), adding display label/dialog string, mode variant (`this[44]`), duration/timer (`this[43]`), and target coordinates (`this[45..46]`).
- `Init` (`0x0074EF42`) loads `"Dialog/DlgMissionTimebomb"`, formats `"MissionTimbombMsg"` (args `64, 97, 0`), sets timer `this[43] = 35`, and selects `(175, 266)` when variant `this[44] == 2` or `(157, 86)` otherwise.
- **R2 `view/` evaluation:** `No` for `sim/` (`GOTimebombDisplay` tracks banner visibility/timer/variant in simulation; actual dialog sprite/text rendering belongs in UI/stage `view/` if displayed).

## Class / state
- **Vtable:** `0x00C5A42C` (`CGOTimebombDisplay::vftable`)
- **Base class:** `CGODisplay` (`0x0073E8C2` -> `CGameObject` `0x0058D298`)

| Offset (DWORD index / bytes) | Field | Type | Init (`0x0074EEB5` / `0x0074EF42`) | Notes |
|---|---|---|---|---|
| `+0..+143` (`this[0..35]`) | `base` | `CGameObject` | `sub_58D298` | Base game object |
| `+144..+171` (`this[36..42]`) | `m_strLabel` | `std::string` | `CGODisplay` | Banner message string (`"MissionTimbombMsg"`) |
| `+172` (`this[43]`) | `m_nDisplayDuration` | `int` | `0` -> `35` in `Init` | Frame/tick counter |
| `+176` (`this[44]`) | `m_nVariant` | `int` | ctor arg `a3` | Selects position `(175,266)` if `2` else `(157,86)` |
| `+180` (`this[45]`) | `m_nDisplayX` | `int` | `0` -> `175` or `157` | Banner screen X |
| `+184` (`this[46]`) | `m_nDisplayY` | `int` | ctor arg `a2` -> `266` or `86` | Overwritten in `Init` (owner/y slot in `CGODisplay`) |
| `+196..+207` (`this[49..51]`) | `m_nAux` | `int[3]` | `0, 0, 0` | `CGODisplay` state |

## Formulas and constants
- `Init` (`0x0074EF42`):
  - Dialog asset: `"Dialog/DlgMissionTimebomb"`
  - Localization key: `"MissionTimbombMsg"`, color/params `(64, 97, 0)`
  - Duration: `35`
  - Coordinates:
    - `variant == 2`: `(175, 266)`
    - `variant != 2`: `(157, 86)`

## Flow / state machine
- `CGOTimebombDisplay::CGOTimebombDisplay(a2, a3)` (`0x0074EEB5`): constructs `CGODisplay(a2, a3)` (`0x0073E8C2`), sets vtable `0x00C5A42C`.
- `CGOTimebombDisplay::Init()` (`0x0074EF42`): configures dialog, `"MissionTimbombMsg"`, `this[43] = 35`, and coordinates by `this[44]`.

## Enum mappings
- None.

## Test vectors
- `init(variant=2)` -> `duration = 35`, `display_x = 175`, `display_y = 266`, dialog `"Dialog/DlgMissionTimebomb"`.
- `init(variant=0)` -> `duration = 35`, `display_x = 157`, `display_y = 86`.

## Functions covered
- `0x0074EEB5`: `CGOTimebombDisplay::CGOTimebombDisplay`
- `0x0074EEF0`: `CGOTimebombDisplay::~CGOTimebombDisplay`
- `0x0074EF42`: `CGOTimebombDisplay::Init`

## UNKNOWN
- Full `CGODisplay` (`0x0073DF74`, `0x0073DEA4`, `0x0073EA78`) `StepAnim`/`Render` behavior (whether `this[43]` counts down per frame and hides the display after `35` ticks).
