# Class Bundle: `CGOBomber`

- **Family:** `GameObject (Bomber)` | **Confidence:** `proven`
- **Description:** Core bomber character controller handling movement, bomb placement, bubble trap/rescue, and mount riding (vtable/ctor awaiting CA.exe.c scan).
- **Target Godot File:** `sim/go_bomber.gd`

## 1. Current Port Status
- **Status:** `not_started`
- **Already ported methods (0):** None
- **Missing:** None listed

## 2. Hierarchy & Struct Layout
- **Base Classes:** `CGOBomberBase`, `CGameObject`
- **Derived Classes:** `CGOGameBomber`, `CGOSquareBomber`
- **Owned / Embedded Children:**
  - `CBomberAttr` (owned, offset=None): Character base/current bomber stats (speed, range, count)
  - `CGOShip` (pointer, offset=None): Active mounted vehicle/ship pointer when riding
  - `CGOPet` (pointer, offset=None): Equipped companion pet reference
  - `CBombOwner` (owned, offset=None): Bomb placement/count ownership subobject or reference

| Offset | Field | Type | Size | Evidence | Description |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `this+0x00 (+0)` | `m_vftable` | `void**` | 4 | vtable | Primary CGameObject vftable (SetPos at vftable+0x60). |
| `this+0x08 (+8)` | `m_field_0x08` | `uint32_t` | 4 | decompile | Accessed as _DWORD[2] (+0x08) inside sub_58D1C9. |
| `None` | `m_activeBombs` | `int32_t` | 4 | guess | Count of currently placed unexploded bombs. |
| `None` | `m_bombRange` | `int32_t` | 4 | guess | Current water balloon blast length. |
| `None` | `m_canKick` | `bool` | 1 | guess | Shoe item flag allowing bomb kick/slide. |
| `None` | `m_canThrow` | `bool` | 1 | guess | Glove item flag allowing 6-cell bomb throw. |
| `None` | `m_maxBombs` | `int32_t` | 4 | guess | Current bomb capacity after item pickups. |
| `None` | `m_mountedShip` | `CGOShip*` | 4 | guess | Currently mounted rideable ship/pet (null if on foot). |
| `None` | `m_playerIndex` | `int32_t` | 4 | note | Match slot index (0..7). |
| `None` | `m_teamId` | `int32_t` | 4 | guess | Team color / faction ID. |
| `None` | `m_trapTimer` | `float` | 4 | guess | Remaining seconds before trapped bubble pops. |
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

## 3. Target Methods (4)
| Addr | Name | Kind | Signature |
| :--- | :--- | :--- | :--- |
| `N/A` | `CGOBomber::CGOBomber` | `ctor` | `CGOBomber()` |
| `N/A` | `CGOBomber::~CGOBomber` | `dtor` | `virtual ~CGOBomber()` |
| `0x005A2D93` | `sub_5A2D93` | `method` | `int __thiscall sub_5A2D93(char *this)` |
| `0x005A3F7D` | `sub_5A3F7D` | `method` | `int __thiscall sub_5A3F7D(int this, int a2)` |

## 4. Related Enums (7)
- **`EItemCode`** (`Audio & Assets`): All 269 pickup item codes decoded from data/item_attr.json.
  - Members: `ITEM_BOMB=0`, `ITEM_FIRE=1`, `ITEM_ROLLER=2`, `ITEM_SHOE=3`, `ITEM_PUNCH=4`, `ITEM_MAX_POWER=5`, `ITEM_HOLLOW=6`, `ITEM_SKELETON0=7` ...
- **`EShipId`** (`Audio & Assets`): All 16 rideable ship/mount IDs decoded from data/item_attr.json.
  - Members: `SHIP_AIRSHIP=1`, `SHIP_OWL=2`, `SHIP_TURTLE0=3`, `SHIP_TURTLE1=4`, `SHIP_AIRSHIP_BROKEN=5`, `SHIP_OCTOPUS0=6`, `SHIP_OCTOPUS1=7`, `SHIP_RAIL_CAR=8` ...
- **`EBomberState`** (`Gameplay`): Character animation and lifecycle state values bound to ObjectTable Character/* states.
  - Members: `BOMBER_IDLE=0`, `BOMBER_WALK=1`, `BOMBER_TRAPPED=2`, `BOMBER_DIE=3`, `BOMBER_WIN=4`, `BOMBER_LOSE=5`, `BOMBER_RIDE=6`
- **`ECharacterId`** (`Gameplay`): Character model codes (C00..C18 + special B01/Bula/Z01) present in data/objecttable.json.
  - Members: `CHAR_C00=0`, `CHAR_C01=1`, `CHAR_C02=2`, `CHAR_C03=3`, `CHAR_C04=4`, `CHAR_C05=5`, `CHAR_C06=6`, `CHAR_C07=7` ...
- **`EDirection`** (`Gameplay`): 4-way cardinal grid direction indexing delta lookup table dword_91D7BC[2*dir].
  - Members: `DIR_UP=0`, `DIR_DOWN=1`, `DIR_LEFT=2`, `DIR_RIGHT=3`
- **`EItemEffectType`** (`Gameplay`): Core pickup & active item effect behaviors applied to CGOBomber.
  - Members: `ITEM_EFFECT_BOMB_COUNT=0`, `ITEM_EFFECT_WATER_LEN=1`, `ITEM_EFFECT_SPEED=2`, `ITEM_EFFECT_KICK=3`, `ITEM_EFFECT_THROW=4`, `ITEM_EFFECT_NEEDLE=5`, `ITEM_EFFECT_SHIELD=6`, `ITEM_EFFECT_MINE=7` ...
- **`ETeamColor`** (`Gameplay`): Player / squad team color identifiers used in CPrepareStage and CGameStage.
  - Members: `TEAM_NONE=0`, `TEAM_RED=1`, `TEAM_BLUE=2`, `TEAM_YELLOW=3`, `TEAM_GREEN=4`, `TEAM_PURPLE=5`, `TEAM_ORANGE=6`, `TEAM_PINK=7` ...

## 5. Events & Related Classes
- **Event `OnPlaceBomb`** (`N/A`): Spacebar / drop bomb action -> `CGOBomber::OnPlaceBomb`
- **Event `OnItemPickup`** (`N/A`): Bomber walks onto CGOItem cell -> `CGOBomber::OnItemPickup`
- **Event `OnMountShip`** (`N/A`): Bomber collects rideable CGOShip item -> `CGOBomber::OnMountShip`
- **Event `OnWalk`** (`N/A`): Directional movement input on tile grid -> `CGOBomberBase::OnWalk`
- **Event `OnBubbleTrap`** (`N/A`): Hit by water balloon blast stream -> `CGOBomberBase::OnBubbleTrap`
- **Event `OnDie`** (`N/A`): Bubble popped by enemy or trap timer expires -> `CGOBomberBase::OnDie`
- **Event `OnSetPos`** (`vftable+0x60`): Object moved on 40×40 tile grid -> `CGameObject::SetPos (vftable+0x60)`
- **Event `OnStateChange`** (`0x004409CA`): ObjectTable animation state switch -> `CGameObject::sub_4409CA`
- **Related `CGOBomberBase`** (base): Shared bomber base class
- **Related `CGOGameBomber`** (derived): In-match gameplay bomber subclass
- **Related `CGOSquareBomber`** (derived): Square / lobby social hub bomber subclass
- **Related `CBomberAttr`** (collaborator): Character attribute parameters
- **Related `CGOBomb`** (collaborator): Spawns and kicks/throws water balloons
- **Related `CGOShip`** (collaborator): Mounts vehicle with speed/ability overrides
- **Related `CGOPet`** (collaborator): Follows player bomber
- **Related `CGOItem`** (collaborator): Collects field items (Bomb, Fire, Roller, Shoe, Punch)
- **Related `IAbilityObject`** (collaborator): Co-assigned vftable in sub_5A2D93
- **Related `CGOBomberEffect`** (sibling): Related class name prefix
- **Related `CGOBomberIconEffect`** (sibling): Related class name prefix
