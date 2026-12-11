# Class Bundle: `CGOBomb`

- **Family:** `GameObject (Bomb)` | **Confidence:** `proven`
- **Description:** Water balloon entity (40×40 grid anchor at bottom-left, 15-step throw arc, sliding/kicked state machine this+73). Explosion logic is delegated to map/CMapAction*.
- **Target Godot File:** `sim/go_bomb.gd`

## 1. Current Port Status
- **Status:** `not_started`
- **Already ported methods (0):** None
- **Missing:** None listed

## 2. Hierarchy & Struct Layout
- **Base Classes:** `CGameObject`, `CSensorTrigger`
- **Derived Classes:** `CGOBombSprinkler`, `CGOSealBomb`
- **Owned / Embedded Children:**
  - `CSensorTrigger` (embedded, offset=this+0x50 (+80)): Embedded secondary base subobject (vftable at +80)
  - `CBombOwner` (pointer, offset=None): Owner reference tracking who placed the bomb

| Offset | Field | Type | Size | Evidence | Description |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `this+0x00 (+0)` | `m_vftable` | `void**` | 4 | vtable | Vftable pointer &CGOBomb::`vftable' assigned in sub_58FBC6. |
| `this+0x08 (+8)` | `m_field_0x08` | `uint32_t` | 4 | decompile | Accessed as _DWORD at +0x08 inside sub_58FBC6. |
| `this+0x49 (+73)` | `m_slidePhase` | `uint8_t` | 1 | note | Kicked/sliding bomb state machine phase (0..4; snaps to 40x40 grid at phase 4). |
| `this+0x50 (+80)` | `m_sensortrigger_0x50` | `CSensorTrigger` | None | note | Embedded secondary base subobject (vftable at +80) |
| `this+0x5F (+95)` | `m_sensorSuppressFlag` | `uint8_t` | 1 | note | Suppresses CSensorTrigger when 1 or 2 (during throw/slide). |
| `this+0x90 (+144)` | `m_field_0x90` | `uint32_t` | 4 | decompile | Accessed as _DWORD at +0x90 inside sub_58FBC6. |
| `None` | `m_bombDecoId` | `int32_t` | 4 | note | BombDeco skin ID ("Bomb%03d" -> "BombDeco/%s" or fallback "Bomb/Bomb"). |
| `None` | `m_bombPower` | `int32_t` | 4 | guess | Blast stream length in tiles. |
| `None` | `m_fuseTimer` | `float` | 4 | guess | Countdown ticks/seconds until detonation. |
| `None` | `m_ownerId` | `int32_t` | 4 | note | Player/owner ID that dropped this bomb. |
| `None` | `m_throwStep` | `int32_t` | 4 | note | Current step in 15-step parabolic throw arc (dword_9150C0..9151F8). |
| `None` | `m_animFrame` | `int32_t` | 4 | guess | Current sprite frame counter within active state. |
| `None` | `m_objectId` | `uint32_t` | 4 | note | ObjectTable definition ID bound to this entity. |
| `None` | `m_posX` | `int32_t` | 4 | note | World X coordinate (tile col anchor: 40 * col). |
| `None` | `m_posY` | `int32_t` | 4 | note | World Y coordinate (tile row bottom anchor: 40 * row + 39). |
| `None` | `m_stateIndex` | `int32_t` | 4 | note | Current animation state index in ObjectTable. |
| `None` | `m_visible` | `bool` | 1 | guess | Render visibility toggle. |

## 3. Target Methods (7)
| Addr | Name | Kind | Signature |
| :--- | :--- | :--- | :--- |
| `0x0058FBC6` | `sub_58FBC6` | `ctor` | `int __thiscall sub_58FBC6(int this)` |
| `N/A` | `CGOBomb::~CGOBomb` | `dtor` | `virtual ~CGOBomb()` |
| `0x0058FFBE` | `sub_58FFBE` | `method` | `_DWORD *__thiscall sub_58FFBE(_DWORD *this)` |
| `0x00442BF1` | `CGOBomb::sub_442BF1` | `method` | `` |
| `0x00442FF7` | `CGOBomb::sub_442FF7` | `method` | `` |
| `0x00443339` | `CGOBomb::sub_443339` | `method` | `` |
| `0x00443625` | `CGOBomb::sub_443625` | `method` | `` |

## 4. Related Enums (4)
- **`ESoundId`** (`Audio & Assets`): All 143 client sound indices mapped to Wave/* paths in off_917F70.
  - Members: `SOUND_BOMBER_WALK=0`, `SOUND_BOMB_EXPLODE=1`, `SOUND_BOMB_IGNITE=2`, `SOUND_BLOCK_DOWN=3`, `SOUND_BUTTON_DOWN_0=4`, `SOUND_BUTTON_DOWN_1=5`, `SOUND_BUTTON_DOWN_2=6`, `SOUND_CLOSE=7` ...
- **`EBombSlidePhase`** (`Gameplay`): Kicked/sliding water balloon state machine stored at CGOBomb::this+0x49 (+73).
  - Members: `SLIDE_IDLE=0`, `SLIDE_INIT=1`, `SLIDE_MOVING=2`, `SLIDE_DECEL=3`, `SLIDE_SNAP_GRID=4`
- **`EDirection`** (`Gameplay`): 4-way cardinal grid direction indexing delta lookup table dword_91D7BC[2*dir].
  - Members: `DIR_UP=0`, `DIR_DOWN=1`, `DIR_LEFT=2`, `DIR_RIGHT=3`
- **`ESensorSuppressFlag`** (`Gameplay`): Sensor suppression flag at this+0x5F (+95) checked by CSensorTrigger.
  - Members: `SENSOR_ACTIVE=0`, `SENSOR_SUPPRESSED_1=1`, `SENSOR_SUPPRESSED_2=2`

## 5. Events & Related Classes
- **Event `OnBombSpawn`** (`0x00443625`): Bomb placed on map cell -> `CGOBomb::sub_443625 / CGameObject::sub_4409CA`
- **Event `OnBombThrow`** (`0x00442FF7`): Bomb thrown by Glove/Punch item -> `CGOBomb::sub_442FF7 -> CGOBomb::sub_443339`
- **Event `OnBombSlideSnap`** (`0x00442BF1`): Kicked/sliding bomb reaches phase 4 grid alignment -> `CGOBomb::sub_442BF1`
- **Event `OnBombExplode`** (`N/A`): Fuse expires or chain-reaction wave hits bomb -> `CMapActionBomb (delegated from map)`
- **Event `OnSetPos`** (`vftable+0x60`): Object moved on 40×40 tile grid -> `CGameObject::SetPos (vftable+0x60)`
- **Event `OnStateChange`** (`0x004409CA`): ObjectTable animation state switch -> `CGameObject::sub_4409CA`
- **Event `OnSensorTrigger`** (`N/A`): Entity enters trigger tile (suppressed when this+95 is 1 or 2) -> `CSensorTrigger (vftable+0x50)`
- **Related `CGameObject`** (base): Direct parent class
- **Related `CSensorTrigger`** (mixin): Secondary vftable at offset +80 (+0x50)
- **Related `CGOBombSprinkler`** (derived): Sprinkler bomb variant
- **Related `CGOSealBomb`** (derived): Monster seal bomb variant
- **Related `CBombOwner`** (collaborator): Tracks bomb owner & limits
- **Related `CBombDecoMan`** (manager): Resolves custom BombDeco/%s sprite skins
- **Related `CMapActionBomb`** (collaborator): Map-level detonation / blast stream / damage logic
- **Related `CSoundMan`** (collaborator): Audio manager (IDs 1/2 guessed in notes)
- **Related `CGOBomberBase`** (sibling): Related class name prefix
- **Related `CGOBomber`** (sibling): Related class name prefix
- **Related `CGOBomberEffect`** (sibling): Related class name prefix
- **Related `CGOBombExplosionEffect`** (sibling): Related class name prefix
- **Related `CGOBomberIconEffect`** (sibling): Related class name prefix
- **Related `CGOBombDomino`** (sibling): Related class name prefix
