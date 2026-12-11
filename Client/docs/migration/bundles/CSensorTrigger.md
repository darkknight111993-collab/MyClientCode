# Class Bundle: `CSensorTrigger`

- **Family:** `GameObject (Core)` | **Confidence:** `proven`
- **Description:** Sensor/trigger interface inherited by interactive map entities such as CGOBomb (secondary vftable at offset +80).
- **Target Godot File:** `sim/sensor_trigger.gd`

## 1. Current Port Status
- **Status:** `not_started`
- **Already ported methods (0):** None
- **Missing:** None listed

## 2. Hierarchy & Struct Layout
- **Base Classes:** None
- **Derived Classes:** None

| Offset | Field | Type | Size | Evidence | Description |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `this+0x00 (+0)` | `m_vftable` | `void**` | 4 | vtable | Virtual method table pointer (scan CA.exe.c to prove exact struct layout). |
| `this+0x50 (+80)` | `m_sensorVftable` | `void**` | 4 | note | Secondary CSensorTrigger mixin vftable at +0x50. |
| `this+0x5F (+95)` | `m_sensorSuppressFlag` | `uint8_t` | 1 | note | Suppresses sensor/trigger firing when value is 1 or 2. |

## 3. Target Methods (5)
| Addr | Name | Kind | Signature |
| :--- | :--- | :--- | :--- |
| `N/A` | `CSensorTrigger::possible_ctor_or_dtor_0` | `ctor` | `` |
| `N/A` | `CSensorTrigger::~CSensorTrigger` | `dtor` | `virtual ~CSensorTrigger()` |
| `0x01499FF7` | `sub_1499FF7` | `method` | `int __thiscall sub_1499FF7(_DWORD *this)` |
| `0x0089FBC3` | `sub_89FBC3` | `method` | `_DWORD *__thiscall sub_89FBC3(_DWORD *this, int a2)` |
| `0x0089FBF7` | `sub_89FBF7` | `method` | `int __thiscall sub_89FBF7(_DWORD *this)` |

## 4. Related Enums (1)
- **`ESensorSuppressFlag`** (`Gameplay`): Sensor suppression flag at this+0x5F (+95) checked by CSensorTrigger.
  - Members: `SENSOR_ACTIVE=0`, `SENSOR_SUPPRESSED_1=1`, `SENSOR_SUPPRESSED_2=2`

## 5. Events & Related Classes
- **Event `OnSensorTrigger`** (`N/A`): Entity enters trigger tile (suppressed when this+95 is 1 or 2) -> `CSensorTrigger (vftable+0x50)`
- **Related `CGOBomb`** (derived): Secondary base vftable at CGOBomb+0x50 (+80)
