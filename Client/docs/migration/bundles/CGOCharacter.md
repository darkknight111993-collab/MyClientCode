# Class Bundle: `CGOCharacter`

- **Family:** `GameObject (Bomber)` | **Confidence:** `inferred`
- **Description:** Prefix-inferred character sprite binding for Character/* entries in ObjectTable (concrete C++ class name unverified).
- **Target Godot File:** `sim/go_character.gd`

## 1. Current Port Status
- **Status:** `not_started`
- **Already ported methods (0):** None
- **Missing:** None listed

## 2. Hierarchy & Struct Layout
- **Base Classes:** `CGOBomberBase`, `CGameObject`
- **Derived Classes:** None

| Offset | Field | Type | Size | Evidence | Description |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `this+0x00 (+0)` | `m_vftable` | `void**` | 4 | vtable | Primary CGameObject vftable (SetPos at vftable+0x60). |
| `this+0x08 (+8)` | `m_field_0x08` | `uint32_t` | 4 | decompile | Accessed as _DWORD[2] (+0x08) inside sub_58D1C9. |
| `None` | `m_animFrame` | `int32_t` | 4 | guess | Current sprite frame counter within active state. |
| `None` | `m_bomberAttr` | `CBomberAttr*` | 4 | guess | Pointer to character base/max attribute table record. |
| `None` | `m_direction` | `int32_t` | 4 | guess | Facing direction (Up/Down/Left/Right). |
| `None` | `m_isAlive` | `bool` | 1 | guess | False after bubble pop / elimination. |
| `None` | `m_isTrapped` | `bool` | 1 | guess | True while bomber is trapped inside water bubble. |
| `None` | `m_moveSpeed` | `float` | 4 | guess | Current movement speed scalar. |
| `None` | `m_objectId` | `uint32_t` | 4 | note | ObjectTable definition ID bound to this entity. |
| `None` | `m_posX` | `int32_t` | 4 | note | World X coordinate (tile col anchor: 40 * col). |
| `None` | `m_posY` | `int32_t` | 4 | note | World Y coordinate (tile row bottom anchor: 40 * row + 39). |
| `None` | `m_stateIndex` | `int32_t` | 4 | note | Current animation state index in ObjectTable. |
| `None` | `m_visible` | `bool` | 1 | guess | Render visibility toggle. |

## 3. Target Methods (2)
| Addr | Name | Kind | Signature |
| :--- | :--- | :--- | :--- |
| `N/A` | `CGOCharacter::CGOCharacter` | `ctor` | `CGOCharacter()` |
| `N/A` | `CGOCharacter::~CGOCharacter` | `dtor` | `virtual ~CGOCharacter()` |

## 4. Related Enums (1)
- **`ECharacterId`** (`Gameplay`): Character model codes (C00..C18 + special B01/Bula/Z01) present in data/objecttable.json.
  - Members: `CHAR_C00=0`, `CHAR_C01=1`, `CHAR_C02=2`, `CHAR_C03=3`, `CHAR_C04=4`, `CHAR_C05=5`, `CHAR_C06=6`, `CHAR_C07=7` ...

## 5. Events & Related Classes
- **Event `OnWalk`** (`N/A`): Directional movement input on tile grid -> `CGOBomberBase::OnWalk`
- **Event `OnBubbleTrap`** (`N/A`): Hit by water balloon blast stream -> `CGOBomberBase::OnBubbleTrap`
- **Event `OnDie`** (`N/A`): Bubble popped by enemy or trap timer expires -> `CGOBomberBase::OnDie`
- **Event `OnSetPos`** (`vftable+0x60`): Object moved on 40×40 tile grid -> `CGameObject::SetPos (vftable+0x60)`
- **Event `OnStateChange`** (`0x004409CA`): ObjectTable animation state switch -> `CGameObject::sub_4409CA`
- **Related `CGOBomberBase`** (base): Direct parent class
- **Related `CGOBomber`** (sibling): Runtime player controller vs Character/* sprite table
- **Related `CGOMotionBlur`** (collaborator): MotionBlur/* afterimage sprites
