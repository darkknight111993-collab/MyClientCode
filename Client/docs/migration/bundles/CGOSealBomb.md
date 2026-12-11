# Class Bundle: `CGOSealBomb`

- **Family:** `GameObject (Bomb)` | **Confidence:** `proven`
- **Description:** Monster Seal bomb variant noted in CGOBomb_notes.md.
- **Target Godot File:** `sim/go_seal_bomb.gd`

## 1. Current Port Status
- **Status:** `not_started`
- **Already ported methods (0):** None
- **Missing:** None listed

## 2. Hierarchy & Struct Layout
- **Base Classes:** `CGOBomb`, `CGameObject`, `CSensorTrigger`
- **Derived Classes:** None

| Offset | Field | Type | Size | Evidence | Description |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `this+0x00 (+0)` | `m_vftable` | `void**` | 4 | vtable | Vftable pointer &CGOSealBomb::`vftable' assigned in sub_769A44. |
| `this+0x08 (+8)` | `m_field_0x08` | `uint32_t` | 4 | decompile | Accessed as _DWORD at +0x08 inside sub_769A44. |
| `this+0x49 (+73)` | `m_slidePhase` | `uint8_t` | 1 | note | Kicked/sliding bomb state machine phase (0..4; snaps to 40x40 grid at phase 4). |
| `this+0x50 (+80)` | `m_sensortrigger_0x50` | `CSensorTrigger` | None | note | Embedded secondary base subobject (vftable at +80) |
| `this+0x5F (+95)` | `m_sensorSuppressFlag` | `uint8_t` | 1 | note | Suppresses CSensorTrigger when 1 or 2 (during throw/slide). |
| `this+0x90 (+144)` | `m_field_0x90` | `uint32_t` | 4 | decompile | Accessed as _DWORD at +0x90 inside sub_58FBC6. |
| `this+0xB8 (+184)` | `m_field_0xB8` | `uint32_t` | 4 | decompile | Accessed as _DWORD at +0xB8 inside sub_769AE4. |
| `this+0xBC (+188)` | `m_field_0xBC` | `uint32_t` | 4 | decompile | Accessed as _DWORD at +0xBC inside sub_769AE4. |
| `this+0xC0 (+192)` | `m_field_0xC0` | `uint32_t` | 4 | decompile | Accessed as _DWORD at +0xC0 inside sub_769AE4. |
| `this+0xC4 (+196)` | `m_field_0xC4` | `uint32_t` | 4 | decompile | Accessed as _DWORD at +0xC4 inside sub_769AE4. |
| `this+0xC8 (+200)` | `m_field_0xC8` | `uint32_t` | 4 | decompile | Accessed as _DWORD at +0xC8 inside sub_769AE4. |
| `None` | `m_animFrame` | `int32_t` | 4 | guess | Current sprite frame counter within active state. |
| `None` | `m_bombDecoId` | `int32_t` | 4 | note | BombDeco skin ID ("Bomb%03d" -> "BombDeco/%s" or fallback "Bomb/Bomb"). |
| `None` | `m_bombPower` | `int32_t` | 4 | guess | Blast stream length in tiles. |
| `None` | `m_fuseTimer` | `float` | 4 | guess | Countdown ticks/seconds until detonation. |
| `None` | `m_objectId` | `uint32_t` | 4 | note | ObjectTable definition ID bound to this entity. |
| `None` | `m_ownerId` | `int32_t` | 4 | note | Player/owner ID that dropped this bomb. |
| `None` | `m_posX` | `int32_t` | 4 | note | World X coordinate (tile col anchor: 40 * col). |
| `None` | `m_posY` | `int32_t` | 4 | note | World Y coordinate (tile row bottom anchor: 40 * row + 39). |
| `None` | `m_stateIndex` | `int32_t` | 4 | note | Current animation state index in ObjectTable. |
| `None` | `m_throwStep` | `int32_t` | 4 | note | Current step in 15-step parabolic throw arc (dword_9150C0..9151F8). |
| `None` | `m_visible` | `bool` | 1 | guess | Render visibility toggle. |

## 3. Target Methods (3)
| Addr | Name | Kind | Signature |
| :--- | :--- | :--- | :--- |
| `0x00769A44` | `sub_769A44` | `ctor` | `int __thiscall sub_769A44(int this)` |
| `0x00769AE4` | `sub_769AE4` | `ctor` | `int __thiscall sub_769AE4(int this)` |
| `N/A` | `CGOSealBomb::~CGOSealBomb` | `dtor` | `virtual ~CGOSealBomb()` |

## 4. Related Enums (0)

## 5. Events & Related Classes
- **Event `OnBombSpawn`** (`0x00443625`): Bomb placed on map cell -> `CGOBomb::sub_443625 / CGameObject::sub_4409CA`
- **Event `OnBombThrow`** (`0x00442FF7`): Bomb thrown by Glove/Punch item -> `CGOBomb::sub_442FF7 -> CGOBomb::sub_443339`
- **Event `OnBombSlideSnap`** (`0x00442BF1`): Kicked/sliding bomb reaches phase 4 grid alignment -> `CGOBomb::sub_442BF1`
- **Event `OnBombExplode`** (`N/A`): Fuse expires or chain-reaction wave hits bomb -> `CMapActionBomb (delegated from map)`
- **Event `OnSetPos`** (`vftable+0x60`): Object moved on 40×40 tile grid -> `CGameObject::SetPos (vftable+0x60)`
- **Event `OnStateChange`** (`0x004409CA`): ObjectTable animation state switch -> `CGameObject::sub_4409CA`
- **Event `OnSensorTrigger`** (`N/A`): Entity enters trigger tile (suppressed when this+95 is 1 or 2) -> `CSensorTrigger (vftable+0x50)`
- **Related `CGOBomb`** (base): Parent bomb class
- **Related `CGOMonster`** (collaborator): Spawned by Seal boss monster (Wave/M_SealBomb #111)
