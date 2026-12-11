# Class Bundle: `CGOBomberBase`

- **Family:** `GameObject (Bomber)` | **Confidence:** `proven`
- **Description:** Base bomber actor class for shared grid locomotion, avatar rendering, bubble-trap states, and bomber attributes (C++ vtable awaiting CA.exe.c scan).
- **Target Godot File:** `sim/go_bomber_base.gd`

## 1. Current Port Status
- **Status:** `not_started`
- **Already ported methods (0):** None
- **Missing:** None listed

## 2. Hierarchy & Struct Layout
- **Base Classes:** `CGameObject`
- **Derived Classes:** `CGOBomber`, `CGOCharacter`
- **Owned / Embedded Children:**
  - `CBomberAttr` (owned, offset=None): Base bomber stats record (bomb count, power, speed)

| Offset | Field | Type | Size | Evidence | Description |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `this+0x00 (+0)` | `m_vftable` | `void**` | 4 | vtable | Primary CGameObject vftable (SetPos at vftable+0x60). |
| `this+0x08 (+8)` | `m_field_0x08` | `uint32_t` | 4 | decompile | Accessed as _DWORD[2] (+0x08) inside sub_58D1C9. |
| `None` | `m_bomberAttr` | `CBomberAttr*` | 4 | guess | Pointer to character base/max attribute table record. |
| `None` | `m_direction` | `int32_t` | 4 | guess | Facing direction (Up/Down/Left/Right). |
| `None` | `m_isAlive` | `bool` | 1 | guess | False after bubble pop / elimination. |
| `None` | `m_isTrapped` | `bool` | 1 | guess | True while bomber is trapped inside water bubble. |
| `None` | `m_moveSpeed` | `float` | 4 | guess | Current movement speed scalar. |
| `None` | `m_animFrame` | `int32_t` | 4 | guess | Current sprite frame counter within active state. |
| `None` | `m_objectId` | `uint32_t` | 4 | note | ObjectTable definition ID bound to this entity. |
| `None` | `m_posX` | `int32_t` | 4 | note | World X coordinate (tile col anchor: 40 * col). |
| `None` | `m_posY` | `int32_t` | 4 | note | World Y coordinate (tile row bottom anchor: 40 * row + 39). |
| `None` | `m_stateIndex` | `int32_t` | 4 | note | Current animation state index in ObjectTable. |
| `None` | `m_visible` | `bool` | 1 | guess | Render visibility toggle. |

## 3. Target Methods (3)
| Addr | Name | Kind | Signature |
| :--- | :--- | :--- | :--- |
| `N/A` | `CGOBomberBase::CGOBomberBase` | `ctor` | `CGOBomberBase()` |
| `N/A` | `CGOBomberBase::~CGOBomberBase` | `dtor` | `virtual ~CGOBomberBase()` |
| `0x00592A2B` | `sub_592A2B` | `method` | `_DWORD *__thiscall sub_592A2B(_DWORD *this)` |

## 4. Related Enums (4)
- **`ESoundId`** (`Audio & Assets`): All 143 client sound indices mapped to Wave/* paths in off_917F70.
  - Members: `SOUND_BOMBER_WALK=0`, `SOUND_BOMB_EXPLODE=1`, `SOUND_BOMB_IGNITE=2`, `SOUND_BLOCK_DOWN=3`, `SOUND_BUTTON_DOWN_0=4`, `SOUND_BUTTON_DOWN_1=5`, `SOUND_BUTTON_DOWN_2=6`, `SOUND_CLOSE=7` ...
- **`EBomberState`** (`Gameplay`): Character animation and lifecycle state values bound to ObjectTable Character/* states.
  - Members: `BOMBER_IDLE=0`, `BOMBER_WALK=1`, `BOMBER_TRAPPED=2`, `BOMBER_DIE=3`, `BOMBER_WIN=4`, `BOMBER_LOSE=5`, `BOMBER_RIDE=6`
- **`ECharacterId`** (`Gameplay`): Character model codes (C00..C18 + special B01/Bula/Z01) present in data/objecttable.json.
  - Members: `CHAR_C00=0`, `CHAR_C01=1`, `CHAR_C02=2`, `CHAR_C03=3`, `CHAR_C04=4`, `CHAR_C05=5`, `CHAR_C06=6`, `CHAR_C07=7` ...
- **`EDirection`** (`Gameplay`): 4-way cardinal grid direction indexing delta lookup table dword_91D7BC[2*dir].
  - Members: `DIR_UP=0`, `DIR_DOWN=1`, `DIR_LEFT=2`, `DIR_RIGHT=3`

## 5. Events & Related Classes
- **Event `OnWalk`** (`N/A`): Directional movement input on tile grid -> `CGOBomberBase::OnWalk`
- **Event `OnBubbleTrap`** (`N/A`): Hit by water balloon blast stream -> `CGOBomberBase::OnBubbleTrap`
- **Event `OnDie`** (`N/A`): Bubble popped by enemy or trap timer expires -> `CGOBomberBase::OnDie`
- **Event `OnSetPos`** (`vftable+0x60`): Object moved on 40×40 tile grid -> `CGameObject::SetPos (vftable+0x60)`
- **Event `OnStateChange`** (`0x004409CA`): ObjectTable animation state switch -> `CGameObject::sub_4409CA`
- **Related `CGameObject`** (base): Direct parent class
- **Related `CGOBomber`** (derived): Playable bomber entity extending base bomber state/movement
- **Related `CGOGameBomber`** (derived): In-match playable bomber subclass
- **Related `CGOSquareBomber`** (derived): Lobby/Square hub bomber avatar subclass
- **Related `CBomberAttr`** (collaborator): Bomber stat table (Attr/BomberAttr)
- **Related `CGOCharacter`** (sibling): Character sprite/avatar state binding
- **Related `CGOShip`** (collaborator): Rideable mount attached via Ride states
- **Related `CBombOwner`** (collaborator): Bomb count/power ownership interface
- **Related `CSoundMan`** (collaborator): Sound ID 0 (Wave/BomberWalk), 26 (LockedIn), 28 (Die)
- **Related `CGOBomb`** (sibling): Related class name prefix
