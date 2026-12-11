# Class Bundle: `CGOSquareBomber`

- **Family:** `GameObject (Bomber)` | **Confidence:** `proven`
- **Description:** Social hub / Square lobby bomber subclass used in LobbySquare/CAStage and Lobby/CAStageWithSquareUI for free walking, chatting, and emotes without match combat. Scan CA.exe.c / ca_docs.json to prove vtable.
- **Target Godot File:** `sim/go_square_bomber.gd`

## 1. Current Port Status
- **Status:** `not_started`
- **Already ported methods (0):** None
- **Missing:** None listed

## 2. Hierarchy & Struct Layout
- **Base Classes:** `CGOBomber`, `CGOBomberBase`, `CGameObject`
- **Derived Classes:** None

| Offset | Field | Type | Size | Evidence | Description |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `this+0x00 (+0)` | `m_vftable` | `void**` | 4 | vtable | Vftable pointer &CGOSquareBomber::`vftable' assigned in sub_865314. |
| `this+0x08 (+8)` | `m_field_0x08` | `uint32_t` | 4 | decompile | Accessed as _DWORD at +0x08 inside sub_865314. |
| `this+0x508 (+1288)` | `m_field_0x508` | `uint32_t` | 4 | decompile | Accessed as _DWORD at +0x508 inside sub_865314. |
| `this+0x510 (+1296)` | `m_field_0x510` | `uint32_t` | 4 | decompile | Accessed as _DWORD at +0x510 inside sub_865314. |
| `this+0x5F4 (+1524)` | `m_field_0x5F4` | `uint32_t` | 4 | decompile | Accessed as _DWORD at +0x5F4 inside sub_865314. |
| `this+0x5F8 (+1528)` | `m_field_0x5F8` | `uint32_t` | 4 | decompile | Accessed as _DWORD at +0x5F8 inside sub_865314. |
| `this+0x5FC (+1532)` | `m_field_0x5FC` | `uint32_t` | 4 | decompile | Accessed as _DWORD at +0x5FC inside sub_865314. |
| `this+0x600 (+1536)` | `m_field_0x600` | `uint32_t` | 4 | decompile | Accessed as _DWORD at +0x600 inside sub_865314. |
| `None` | `m_chatBubbleTimer` | `float` | 4 | guess | Time remaining for overhead speech bubble. |
| `None` | `m_currentEmoteId` | `int32_t` | 4 | guess | Active Square chat emote sprite ID. |
| `None` | `m_activeBombs` | `int32_t` | 4 | guess | Count of currently placed unexploded bombs. |
| `None` | `m_animFrame` | `int32_t` | 4 | guess | Current sprite frame counter within active state. |
| `None` | `m_bomberAttr` | `CBomberAttr*` | 4 | guess | Pointer to character base/max attribute table record. |
| `None` | `m_bombRange` | `int32_t` | 4 | guess | Current water balloon blast length. |
| `None` | `m_canKick` | `bool` | 1 | guess | Shoe item flag allowing bomb kick/slide. |
| `None` | `m_canThrow` | `bool` | 1 | guess | Glove item flag allowing 6-cell bomb throw. |
| `None` | `m_direction` | `int32_t` | 4 | guess | Facing direction (Up/Down/Left/Right). |
| `None` | `m_isAlive` | `bool` | 1 | guess | False after bubble pop / elimination. |
| `None` | `m_isTrapped` | `bool` | 1 | guess | True while bomber is trapped inside water bubble. |
| `None` | `m_maxBombs` | `int32_t` | 4 | guess | Current bomb capacity after item pickups. |
| `None` | `m_mountedShip` | `CGOShip*` | 4 | guess | Currently mounted rideable ship/pet (null if on foot). |
| `None` | `m_moveSpeed` | `float` | 4 | guess | Current movement speed scalar. |
| `None` | `m_objectId` | `uint32_t` | 4 | note | ObjectTable definition ID bound to this entity. |
| `None` | `m_playerIndex` | `int32_t` | 4 | note | Match slot index (0..7). |
| `None` | `m_posX` | `int32_t` | 4 | note | World X coordinate (tile col anchor: 40 * col). |
| `None` | `m_posY` | `int32_t` | 4 | note | World Y coordinate (tile row bottom anchor: 40 * row + 39). |
| `None` | `m_stateIndex` | `int32_t` | 4 | note | Current animation state index in ObjectTable. |
| `None` | `m_teamId` | `int32_t` | 4 | guess | Team color / faction ID. |
| `None` | `m_trapTimer` | `float` | 4 | guess | Remaining seconds before trapped bubble pops. |
| `None` | `m_visible` | `bool` | 1 | guess | Render visibility toggle. |

## 3. Target Methods (3)
| Addr | Name | Kind | Signature |
| :--- | :--- | :--- | :--- |
| `0x00865314` | `sub_865314` | `ctor` | `int __thiscall sub_865314(int this)` |
| `N/A` | `CGOSquareBomber::~CGOSquareBomber` | `dtor` | `virtual ~CGOSquareBomber()` |
| `0x008651F6` | `sub_8651F6` | `method` | `_DWORD *__thiscall sub_8651F6(_DWORD *this, int a2)` |

## 4. Related Enums (1)
- **`EBomberState`** (`Gameplay`): Character animation and lifecycle state values bound to ObjectTable Character/* states.
  - Members: `BOMBER_IDLE=0`, `BOMBER_WALK=1`, `BOMBER_TRAPPED=2`, `BOMBER_DIE=3`, `BOMBER_WIN=4`, `BOMBER_LOSE=5`, `BOMBER_RIDE=6`

## 5. Events & Related Classes
- **Event `OnEmote`** (`N/A`): Player triggers chat emote in Square -> `CGOSquareBomber::OnEmote`
- **Event `OnPlaceBomb`** (`N/A`): Spacebar / drop bomb action -> `CGOBomber::OnPlaceBomb`
- **Event `OnItemPickup`** (`N/A`): Bomber walks onto CGOItem cell -> `CGOBomber::OnItemPickup`
- **Event `OnMountShip`** (`N/A`): Bomber collects rideable CGOShip item -> `CGOBomber::OnMountShip`
- **Event `OnWalk`** (`N/A`): Directional movement input on tile grid -> `CGOBomberBase::OnWalk`
- **Event `OnBubbleTrap`** (`N/A`): Hit by water balloon blast stream -> `CGOBomberBase::OnBubbleTrap`
- **Event `OnDie`** (`N/A`): Bubble popped by enemy or trap timer expires -> `CGOBomberBase::OnDie`
- **Event `OnSetPos`** (`vftable+0x60`): Object moved on 40×40 tile grid -> `CGameObject::SetPos (vftable+0x60)`
- **Event `OnStateChange`** (`0x004409CA`): ObjectTable animation state switch -> `CGameObject::sub_4409CA`
- **Related `CGOBomber`** (base): Parent bomber class
- **Related `CGOGameBomber`** (sibling): In-match combat bomber counterpart
- **Related `CGOPet`** (collaborator): Companion pet rendered in Square
