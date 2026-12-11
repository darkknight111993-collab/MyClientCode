# Class Bundle: `CGOPet`

- **Family:** `GameObject (Entity)` | **Confidence:** `proven`
- **Description:** Prefix-inferred class for Pet/* companion entities (vtable unverified).
- **Target Godot File:** `sim/go_pet.gd`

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
| `this+0x08 (+8)` | `m_field_0x08` | `uint32_t` | 4 | decompile | Accessed as _DWORD at +0x08 inside sub_5BAA22. |
| `this+0xCC (+204)` | `m_field_0xCC` | `uint32_t` | 4 | decompile | Accessed as _DWORD at +0xCC inside sub_5BAA22. |
| `this+0xD8 (+216)` | `m_field_0xD8` | `uint32_t` | 4 | decompile | Accessed as _DWORD at +0xD8 inside sub_5BAA22. |
| `this+0xE8 (+232)` | `m_field_0xE8` | `uint32_t` | 4 | decompile | Accessed as _DWORD at +0xE8 inside sub_5BAA22. |
| `this+0xF0 (+240)` | `m_field_0xF0` | `uint32_t` | 4 | decompile | Accessed as _DWORD at +0xF0 inside sub_5BAA22. |
| `None` | `m_ownerPlayerId` | `int32_t` | 4 | guess | Owner bomber player slot. |
| `None` | `m_petId` | `int32_t` | 4 | guess | Equipped pet archetype ID. |
| `None` | `m_animFrame` | `int32_t` | 4 | guess | Current sprite frame counter within active state. |
| `None` | `m_objectId` | `uint32_t` | 4 | note | ObjectTable definition ID bound to this entity. |
| `None` | `m_posX` | `int32_t` | 4 | note | World X coordinate (tile col anchor: 40 * col). |
| `None` | `m_posY` | `int32_t` | 4 | note | World Y coordinate (tile row bottom anchor: 40 * row + 39). |
| `None` | `m_stateIndex` | `int32_t` | 4 | note | Current animation state index in ObjectTable. |
| `None` | `m_visible` | `bool` | 1 | guess | Render visibility toggle. |

## 3. Target Methods (4)
| Addr | Name | Kind | Signature |
| :--- | :--- | :--- | :--- |
| `N/A` | `CGOPet::CGOPet` | `ctor` | `CGOPet()` |
| `N/A` | `CGOPet::~CGOPet` | `dtor` | `virtual ~CGOPet()` |
| `0x005BAA22` | `sub_5BAA22` | `method` | `int __thiscall sub_5BAA22(int this)` |
| `0x005BB471` | `sub_5BB471` | `method` | `int *__thiscall sub_5BB471(int *this)` |

## 4. Related Enums (0)

## 5. Events & Related Classes
- **Event `OnSetPos`** (`vftable+0x60`): Object moved on 40×40 tile grid -> `CGameObject::SetPos (vftable+0x60)`
- **Event `OnStateChange`** (`0x004409CA`): ObjectTable animation state switch -> `CGameObject::sub_4409CA`
- **Related `CGameObject`** (base): Direct parent class
- **Related `CGOBomber`** (collaborator): Companion pet following player bomber
