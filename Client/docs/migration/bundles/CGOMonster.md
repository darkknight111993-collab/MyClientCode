# Class Bundle: `CGOMonster`

- **Family:** `GameObject (Entity)` | **Confidence:** `inferred`
- **Description:** Prefix-inferred class for Monster2nd/* and RPG/* enemy entities (vtable unverified).
- **Target Godot File:** `sim/go_monster.gd`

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
| `this+0x08 (+8)` | `m_field_0x08` | `uint32_t` | 4 | decompile | Accessed as _DWORD[2] (+0x08) inside sub_58D1C9. |
| `None` | `m_aiState` | `int32_t` | 4 | guess | Monster behavior/attack state machine. |
| `None` | `m_hp` | `int32_t` | 4 | guess | Current monster health points. |
| `None` | `m_maxHp` | `int32_t` | 4 | guess | Maximum monster health points. |
| `None` | `m_moveSpeed` | `float` | 4 | guess | Monster grid movement speed. |
| `None` | `m_animFrame` | `int32_t` | 4 | guess | Current sprite frame counter within active state. |
| `None` | `m_objectId` | `uint32_t` | 4 | note | ObjectTable definition ID bound to this entity. |
| `None` | `m_posX` | `int32_t` | 4 | note | World X coordinate (tile col anchor: 40 * col). |
| `None` | `m_posY` | `int32_t` | 4 | note | World Y coordinate (tile row bottom anchor: 40 * row + 39). |
| `None` | `m_stateIndex` | `int32_t` | 4 | note | Current animation state index in ObjectTable. |
| `None` | `m_visible` | `bool` | 1 | guess | Render visibility toggle. |

## 3. Target Methods (2)
| Addr | Name | Kind | Signature |
| :--- | :--- | :--- | :--- |
| `N/A` | `CGOMonster::CGOMonster` | `ctor` | `CGOMonster()` |
| `N/A` | `CGOMonster::~CGOMonster` | `dtor` | `virtual ~CGOMonster()` |

## 4. Related Enums (0)

## 5. Events & Related Classes
- **Event `OnSetPos`** (`vftable+0x60`): Object moved on 40×40 tile grid -> `CGameObject::SetPos (vftable+0x60)`
- **Event `OnStateChange`** (`0x004409CA`): ObjectTable animation state switch -> `CGameObject::sub_4409CA`
- **Related `CGameObject`** (base): Direct parent class
- **Related `CGOSealBomb`** (collaborator): Seal boss spawns CGOSealBomb
- **Related `CGOMonsterStopEffect`** (sibling): Related class name prefix
