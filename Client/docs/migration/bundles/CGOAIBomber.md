# Class Bundle: `CGOAIBomber`

- **Family:** `GameObject (Bomber)` | **Confidence:** `inferred`
- **Description:** AI/bot-controlled gameplay bomber subclass for practice/CPU matches (exact class name & vtable awaiting CA.exe.c scan).
- **Target Godot File:** `sim/go_a_i_bomber.gd`

## 1. Current Port Status
- **Status:** `not_started`
- **Already ported methods (0):** None
- **Missing:** None listed

## 2. Hierarchy & Struct Layout
- **Base Classes:** `CGOGameBomber`, `CGOBomber`, `CGOBomberBase`, `CGameObject`
- **Derived Classes:** None

| Offset | Field | Type | Size | Evidence | Description |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `this+0x00 (+0)` | `m_vftable` | `void**` | 4 | vtable | Primary CGameObject vftable (SetPos at vftable+0x60). |
| `this+0x08 (+8)` | `m_field_0x08` | `uint32_t` | 4 | decompile | Accessed as _DWORD at +0x08 inside sub_5AF829. |
| `this+0x508 (+1288)` | `m_field_0x508` | `uint32_t` | 4 | decompile | Accessed as _DWORD at +0x508 inside sub_5AF829. |
| `this+0x510 (+1296)` | `m_field_0x510` | `uint32_t` | 4 | decompile | Accessed as _DWORD at +0x510 inside sub_5AF829. |
| `this+0x5F4 (+1524)` | `m_field_0x5F4` | `uint32_t` | 4 | decompile | Accessed as _DWORD at +0x5F4 inside sub_5AF829. |
| `this+0x5F8 (+1528)` | `m_field_0x5F8` | `uint32_t` | 4 | decompile | Accessed as _DWORD at +0x5F8 inside sub_5AF829. |
| `this+0x5FC (+1532)` | `m_field_0x5FC` | `uint32_t` | 4 | decompile | Accessed as _DWORD at +0x5FC inside sub_5AF829. |
| `this+0x600 (+1536)` | `m_field_0x600` | `uint32_t` | 4 | decompile | Accessed as _DWORD at +0x600 inside sub_5AF829. |
| `this+0x307C (+12412)` | `m_field_0x307C` | `uint32_t` | 4 | decompile | Accessed as _DWORD at +0x307C inside sub_5AF829. |
| `this+0x3124 (+12580)` | `m_field_0x3124` | `uint16_t` | 2 | decompile | Accessed as _WORD[6290] (+0x3124) inside sub_5B231F. |
| `this+0x312C (+12588)` | `m_field_0x312C` | `uint32_t` | 4 | decompile | Accessed as _DWORD at +0x312C inside sub_5AF829. |
| `this+0x3134 (+12596)` | `m_field_0x3134` | `uint32_t` | 4 | decompile | Accessed as _DWORD at +0x3134 inside sub_5AF829. |
| `None` | `m_aiDifficulty` | `int32_t` | 4 | guess | Bot AI skill tier. |
| `None` | `m_aiTargetCellX` | `int32_t` | 4 | guess | Current pathfinding target tile column. |
| `None` | `m_aiTargetCellY` | `int32_t` | 4 | guess | Current pathfinding target tile row. |
| `None` | `m_activeBombs` | `int32_t` | 4 | guess | Count of currently placed unexploded bombs. |
| `None` | `m_animFrame` | `int32_t` | 4 | guess | Current sprite frame counter within active state. |
| `None` | `m_bomberAttr` | `CBomberAttr*` | 4 | guess | Pointer to character base/max attribute table record. |
| `None` | `m_bombRange` | `int32_t` | 4 | guess | Current water balloon blast length. |
| `None` | `m_canKick` | `bool` | 1 | guess | Shoe item flag allowing bomb kick/slide. |
| `None` | `m_canThrow` | `bool` | 1 | guess | Glove item flag allowing 6-cell bomb throw. |
| `None` | `m_direction` | `int32_t` | 4 | guess | Facing direction (Up/Down/Left/Right). |
| `None` | `m_invincibleTimer` | `float` | 4 | guess | Shield / spawn invulnerability countdown. |
| `None` | `m_isAlive` | `bool` | 1 | guess | False after bubble pop / elimination. |
| `None` | `m_isTrapped` | `bool` | 1 | guess | True while bomber is trapped inside water bubble. |
| `None` | `m_killCount` | `int32_t` | 4 | guess | Enemy eliminations scored in match. |
| `None` | `m_maxBombs` | `int32_t` | 4 | guess | Current bomb capacity after item pickups. |
| `None` | `m_mountedShip` | `CGOShip*` | 4 | guess | Currently mounted rideable ship/pet (null if on foot). |
| `None` | `m_moveSpeed` | `float` | 4 | guess | Current movement speed scalar. |
| `None` | `m_objectId` | `uint32_t` | 4 | note | ObjectTable definition ID bound to this entity. |
| `None` | `m_playerIndex` | `int32_t` | 4 | note | Match slot index (0..7). |
| `None` | `m_posX` | `int32_t` | 4 | note | World X coordinate (tile col anchor: 40 * col). |
| `None` | `m_posY` | `int32_t` | 4 | note | World Y coordinate (tile row bottom anchor: 40 * row + 39). |
| `None` | `m_saveCount` | `int32_t` | 4 | guess | Teammate bubble rescues scored in match. |
| `None` | `m_stateIndex` | `int32_t` | 4 | note | Current animation state index in ObjectTable. |
| `None` | `m_teamId` | `int32_t` | 4 | guess | Team color / faction ID. |
| `None` | `m_trapTimer` | `float` | 4 | guess | Remaining seconds before trapped bubble pops. |
| `None` | `m_visible` | `bool` | 1 | guess | Render visibility toggle. |

## 3. Target Methods (2)
| Addr | Name | Kind | Signature |
| :--- | :--- | :--- | :--- |
| `N/A` | `CGOAIBomber::CGOAIBomber` | `ctor` | `CGOAIBomber()` |
| `N/A` | `CGOAIBomber::~CGOAIBomber` | `dtor` | `virtual ~CGOAIBomber()` |

## 4. Related Enums (0)

## 5. Events & Related Classes
- **Event `OnPlaceBomb`** (`N/A`): Spacebar / drop bomb action -> `CGOBomber::OnPlaceBomb`
- **Event `OnItemPickup`** (`N/A`): Bomber walks onto CGOItem cell -> `CGOBomber::OnItemPickup`
- **Event `OnMountShip`** (`N/A`): Bomber collects rideable CGOShip item -> `CGOBomber::OnMountShip`
- **Event `OnWalk`** (`N/A`): Directional movement input on tile grid -> `CGOBomberBase::OnWalk`
- **Event `OnBubbleTrap`** (`N/A`): Hit by water balloon blast stream -> `CGOBomberBase::OnBubbleTrap`
- **Event `OnDie`** (`N/A`): Bubble popped by enemy or trap timer expires -> `CGOBomberBase::OnDie`
- **Event `OnSetPos`** (`vftable+0x60`): Object moved on 40×40 tile grid -> `CGameObject::SetPos (vftable+0x60)`
- **Event `OnStateChange`** (`0x004409CA`): ObjectTable animation state switch -> `CGameObject::sub_4409CA`
- **Related `CGOGameBomber`** (base): Parent gameplay bomber class
- **Related `CGOCloneBomber`** (sibling): Clone item bomber variant
