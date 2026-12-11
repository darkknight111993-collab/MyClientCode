# Class Bundle: `CGOItem`

- **Family:** `GameObject (Entity)` | **Confidence:** `proven`
- **Description:** Prefix-inferred class for Item/* pickups and item effects (vtable unverified).
- **Target Godot File:** `sim/go_item.gd`

## 1. Current Port Status
- **Status:** `not_started`
- **Already ported methods (0):** None
- **Missing:** None listed

## 2. Hierarchy & Struct Layout
- **Base Classes:** `CGameObject`
- **Derived Classes:** None

| Offset | Field | Type | Size | Evidence | Description |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `this+0x00 (+0)` | `m_vftable` | `void**` | 4 | vtable | Vftable pointer &CGOItem::`vftable' assigned in sub_5B6003. |
| `this+0x08 (+8)` | `m_field_0x08` | `uint32_t` | 4 | decompile | Accessed as _DWORD at +0x08 inside sub_5B6003. |
| `this+0x90 (+144)` | `m_field_0x90` | `uint32_t` | 4 | decompile | Accessed as _DWORD at +0x90 inside sub_5B6003. |
| `this+0x94 (+148)` | `m_field_0x94` | `uint32_t` | 4 | decompile | Accessed as _DWORD at +0x94 inside sub_5B6003. |
| `this+0xBC (+188)` | `m_field_0xBC` | `uint32_t` | 4 | decompile | Accessed as _DWORD at +0xBC inside sub_5B6003. |
| `this+0xC0 (+192)` | `m_field_0xC0` | `uint32_t` | 4 | decompile | Accessed as _DWORD at +0xC0 inside sub_5B6003. |
| `this+0xC4 (+196)` | `m_field_0xC4` | `uint8_t` | 1 | decompile | Accessed as _BYTE at +0xC4 inside sub_5B6003. |
| `this+0xD4 (+212)` | `m_field_0xD4` | `uint32_t` | 4 | decompile | Accessed as _DWORD at +0xD4 inside sub_5B6003. |
| `this+0xD8 (+216)` | `m_field_0xD8` | `uint32_t` | 4 | decompile | Accessed as _DWORD at +0xD8 inside sub_5B6003. |
| `this+0xE0 (+224)` | `m_field_0xE0` | `uint32_t` | 4 | decompile | Accessed as _DWORD at +0xE0 inside sub_5B6003. |
| `this+0xEC (+236)` | `m_field_0xEC` | `uint8_t` | 1 | decompile | Accessed as _BYTE at +0xEC inside sub_5B6003. |
| `this+0x108 (+264)` | `m_field_0x108` | `uint32_t` | 4 | decompile | Accessed as _DWORD at +0x108 inside sub_5B6003. |
| `this+0x110 (+272)` | `m_field_0x110` | `uint8_t` | 1 | decompile | Accessed as _BYTE at +0x110 inside sub_5B6003. |
| `this+0x120 (+288)` | `m_field_0x120` | `uint32_t` | 4 | decompile | Accessed as _DWORD at +0x120 inside sub_5B6003. |
| `this+0x124 (+292)` | `m_field_0x124` | `uint32_t` | 4 | decompile | Accessed as _DWORD at +0x124 inside sub_5B6003. |
| `None` | `m_attrValues` | `int32_t[8]` | 32 | note | Eight attribute parameters from item_attr.items[code].values[0..7]. |
| `None` | `m_isCollected` | `bool` | 1 | guess | True once picked up or destroyed by blast. |
| `None` | `m_itemCode` | `int32_t` | 4 | note | Item code indexing item_attr.items. |
| `None` | `m_animFrame` | `int32_t` | 4 | guess | Current sprite frame counter within active state. |
| `None` | `m_objectId` | `uint32_t` | 4 | note | ObjectTable definition ID bound to this entity. |
| `None` | `m_posX` | `int32_t` | 4 | note | World X coordinate (tile col anchor: 40 * col). |
| `None` | `m_posY` | `int32_t` | 4 | note | World Y coordinate (tile row bottom anchor: 40 * row + 39). |
| `None` | `m_stateIndex` | `int32_t` | 4 | note | Current animation state index in ObjectTable. |
| `None` | `m_visible` | `bool` | 1 | guess | Render visibility toggle. |

## 3. Target Methods (3)
| Addr | Name | Kind | Signature |
| :--- | :--- | :--- | :--- |
| `0x005B6003` | `sub_5B6003` | `ctor` | `int __thiscall sub_5B6003(int this)` |
| `0x005B60E7` | `sub_5B60E7` | `ctor` | `int __thiscall sub_5B60E7(int this)` |
| `N/A` | `CGOItem::~CGOItem` | `dtor` | `virtual ~CGOItem()` |

## 4. Related Enums (2)
- **`EItemCode`** (`Audio & Assets`): All 269 pickup item codes decoded from data/item_attr.json.
  - Members: `ITEM_BOMB=0`, `ITEM_FIRE=1`, `ITEM_ROLLER=2`, `ITEM_SHOE=3`, `ITEM_PUNCH=4`, `ITEM_MAX_POWER=5`, `ITEM_HOLLOW=6`, `ITEM_SKELETON0=7` ...
- **`EItemEffectType`** (`Gameplay`): Core pickup & active item effect behaviors applied to CGOBomber.
  - Members: `ITEM_EFFECT_BOMB_COUNT=0`, `ITEM_EFFECT_WATER_LEN=1`, `ITEM_EFFECT_SPEED=2`, `ITEM_EFFECT_KICK=3`, `ITEM_EFFECT_THROW=4`, `ITEM_EFFECT_NEEDLE=5`, `ITEM_EFFECT_SHIELD=6`, `ITEM_EFFECT_MINE=7` ...

## 5. Events & Related Classes
- **Event `OnSetPos`** (`vftable+0x60`): Object moved on 40×40 tile grid -> `CGameObject::SetPos (vftable+0x60)`
- **Event `OnStateChange`** (`0x004409CA`): ObjectTable animation state switch -> `CGameObject::sub_4409CA`
- **Related `CGameObject`** (base): Direct parent class
- **Related `CGOBomber`** (collaborator): Picked up by player bomber
- **Related `CGOItemEffect`** (sibling): Related class name prefix
