# Class Bundle: `CGameObject`

- **Family:** `GameObject (Core)` | **Confidence:** `proven`
- **Description:** Root scene/world entity class for bombs, tiles, bombers, ships, monsters, pets, and items.
- **Target Godot File:** `sim/game_object.gd`

## 1. Current Port Status
- **Status:** `not_started`
- **Already ported methods (0):** None
- **Missing:** None listed

## 2. Hierarchy & Struct Layout
- **Base Classes:** None
- **Derived Classes:** `CGOBomberBase`, `CGOMotionBlur`, `CGOBomb`, `CGOTile`, `CGOShip`, `CGOMonster`, `CGOPet`, `CGOItem`, `CGOEffect`

| Offset | Field | Type | Size | Evidence | Description |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `this+0x00 (+0)` | `m_vftable` | `void**` | 4 | vtable | Primary CGameObject vftable (SetPos at vftable+0x60). |
| `this+0x08 (+8)` | `m_field_0x08` | `uint32_t` | 4 | decompile | Accessed as _DWORD[2] (+0x08) inside sub_58D1C9. |
| `None` | `m_animFrame` | `int32_t` | 4 | guess | Current sprite frame counter within active state. |
| `None` | `m_objectId` | `uint32_t` | 4 | note | ObjectTable definition ID bound to this entity. |
| `None` | `m_posX` | `int32_t` | 4 | note | World X coordinate (tile col anchor: 40 * col). |
| `None` | `m_posY` | `int32_t` | 4 | note | World Y coordinate (tile row bottom anchor: 40 * row + 39). |
| `None` | `m_stateIndex` | `int32_t` | 4 | note | Current animation state index in ObjectTable. |
| `None` | `m_visible` | `bool` | 1 | guess | Render visibility toggle. |

## 3. Target Methods (6)
| Addr | Name | Kind | Signature |
| :--- | :--- | :--- | :--- |
| `0x0058D1C9` | `sub_58D1C9` | `ctor` | `int __thiscall sub_58D1C9(char *this)` |
| `N/A` | `CGameObject::~CGameObject` | `dtor` | `virtual ~CGameObject()` |
| `vftable+0x60` | `CGameObject::SetPos` | `virtual` | `virtual void SetPos(int x, int y)` |
| `0x00419E08` | `sub_419E08` | `method` | `int *__thiscall sub_419E08(int *this, _DWORD *a2)` |
| `0x0058D298` | `sub_58D298` | `method` | `_DWORD *__thiscall sub_58D298(_DWORD *this)` |
| `0x004409CA` | `CGameObject::sub_4409CA` | `method` | `void sub_4409CA(this, const char* spriteName)` |

## 4. Related Enums (1)
- **`EObjectCategory`** (`Audio & Assets`): High-level ObjectTable entity categories grouped in data/objecttable.json.
  - Members: `OBJ_CHARACTER=0`, `OBJ_BOMB=1`, `OBJ_TILE=2`, `OBJ_ITEM=3`, `OBJ_SHIP=4`, `OBJ_MONSTER=5`, `OBJ_PET=6`, `OBJ_EFFECT=7` ...

## 5. Events & Related Classes
- **Event `OnSetPos`** (`vftable+0x60`): Object moved on 40×40 tile grid -> `CGameObject::SetPos (vftable+0x60)`
- **Event `OnStateChange`** (`0x004409CA`): ObjectTable animation state switch -> `CGameObject::sub_4409CA`
- **Related `CSensorTrigger`** (collaborator): Multiple-inherited alongside CGameObject in CGOBomb (+0x50)
- **Related `CObject`** (collaborator): Co-assigned vftable in sub_419E08
- **Related `IEffectRegister`** (collaborator): Co-assigned vftable in sub_419E08
- **Related `CGOBomberBase`** (derived): Direct subclass
- **Related `CGOMotionBlur`** (derived): Direct subclass
- **Related `CGOBomb`** (derived): Direct subclass
- **Related `CGOTile`** (derived): Direct subclass
- **Related `CGOShip`** (derived): Direct subclass
- **Related `CGOMonster`** (derived): Direct subclass
- **Related `CGOPet`** (derived): Direct subclass
- **Related `CGOItem`** (derived): Direct subclass
- **Related `CGOEffect`** (derived): Direct subclass
- **Related `CGameObjectTemplateLib`** (sibling): Related class name prefix
