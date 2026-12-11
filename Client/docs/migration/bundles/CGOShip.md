# Class Bundle: `CGOShip`

- **Family:** `GameObject (Entity)` | **Confidence:** `proven`
- **Description:** Prefix-inferred class for Ship/* rideable vehicles matched to data/item_attr.json ships[] (vtable unverified).
- **Target Godot File:** `sim/go_ship.gd`

## 1. Current Port Status
- **Status:** `not_started`
- **Already ported methods (0):** None
- **Missing:** None listed

## 2. Hierarchy & Struct Layout
- **Base Classes:** `CGameObject`
- **Derived Classes:** None

| Offset | Field | Type | Size | Evidence | Description |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `this+0x00 (+0)` | `m_vftable` | `void**` | 4 | vtable | Primary CGameObject vftable (SetPos at vftable+0x60). |
| `this+0x08 (+8)` | `m_field_0x08` | `uint32_t` | 4 | decompile | Accessed as _DWORD at +0x08 inside sub_5BC3F4. |
| `None` | `m_attrValues` | `int32_t[8]` | 32 | note | Eight numeric attribute slots from item_attr.ships[id].values[0..7]. |
| `None` | `m_hitPoints` | `int32_t` | 4 | guess | Hits absorbed before mount is destroyed. |
| `None` | `m_shipId` | `int32_t` | 4 | note | Rideable ship/mount ID. |
| `None` | `m_animFrame` | `int32_t` | 4 | guess | Current sprite frame counter within active state. |
| `None` | `m_objectId` | `uint32_t` | 4 | note | ObjectTable definition ID bound to this entity. |
| `None` | `m_posX` | `int32_t` | 4 | note | World X coordinate (tile col anchor: 40 * col). |
| `None` | `m_posY` | `int32_t` | 4 | note | World Y coordinate (tile row bottom anchor: 40 * row + 39). |
| `None` | `m_stateIndex` | `int32_t` | 4 | note | Current animation state index in ObjectTable. |
| `None` | `m_visible` | `bool` | 1 | guess | Render visibility toggle. |

## 3. Target Methods (4)
| Addr | Name | Kind | Signature |
| :--- | :--- | :--- | :--- |
| `N/A` | `CGOShip::CGOShip` | `ctor` | `CGOShip()` |
| `N/A` | `CGOShip::~CGOShip` | `dtor` | `virtual ~CGOShip()` |
| `0x005BC3F4` | `sub_5BC3F4` | `method` | `int __thiscall sub_5BC3F4(int this)` |
| `0x005BC4E0` | `sub_5BC4E0` | `method` | `_DWORD *__thiscall sub_5BC4E0(_DWORD *this, int a2)` |

## 4. Related Enums (1)
- **`EShipId`** (`Audio & Assets`): All 16 rideable ship/mount IDs decoded from data/item_attr.json.
  - Members: `SHIP_AIRSHIP=1`, `SHIP_OWL=2`, `SHIP_TURTLE0=3`, `SHIP_TURTLE1=4`, `SHIP_AIRSHIP_BROKEN=5`, `SHIP_OCTOPUS0=6`, `SHIP_OCTOPUS1=7`, `SHIP_RAIL_CAR=8` ...

## 5. Events & Related Classes
- **Event `OnSetPos`** (`vftable+0x60`): Object moved on 40×40 tile grid -> `CGameObject::SetPos (vftable+0x60)`
- **Event `OnStateChange`** (`0x004409CA`): ObjectTable animation state switch -> `CGameObject::sub_4409CA`
- **Related `CGameObject`** (base): Direct parent class
- **Related `CGOBomber`** (collaborator): Mounted by players using Ride states
- **Related `CGOShipEffect`** (sibling): Related class name prefix
- **Related `CGOShipEffectSharkEatBomb`** (sibling): Related class name prefix
