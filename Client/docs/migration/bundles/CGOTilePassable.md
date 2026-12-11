# Class Bundle: `CGOTilePassable`

- **Family:** `GameObject (Tile)` | **Confidence:** `proven`
- **Description:** Walk-under/passable tile (roofs, tents, bushes) with 16-byte passability mask and per-frame overlap fade.
- **Target Godot File:** `sim/go_tile_passable.gd`

## 1. Current Port Status
- **Status:** `not_started`
- **Already ported methods (0):** None
- **Missing:** None listed

## 2. Hierarchy & Struct Layout
- **Base Classes:** `CGOTileFixed`, `CGOTile`, `CGameObject`
- **Derived Classes:** None

| Offset | Field | Type | Size | Evidence | Description |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `this+0x00 (+0)` | `m_vftable` | `void**` | 4 | vtable | Vftable pointer &CGOTileFixed::`vftable' assigned in sub_5BEE39. |
| `TileInfo+0x04 (+4)` | `m_passableFlags` | `uint8_t[16]` | 16 | note | Passable bush/roof visibility mask bytes (u8[16] at TileInfo+0x04..0x13). |
| `this+0x08 (+8)` | `m_field_0x08` | `uint32_t` | 4 | decompile | Accessed as _DWORD at +0x08 inside sub_5BEE39. |
| `this+0xA8 (+168)` | `m_field_0xA8` | `uint8_t` | 1 | decompile | Accessed as _BYTE at +0xA8 inside sub_5BEE39. |
| `this+0xB4 (+180)` | `m_field_0xB4` | `uint8_t` | 1 | decompile | Accessed as _BYTE[180] (+0xB4) inside sub_5C12BF. |
| `None` | `m_alpha` | `uint8_t` | 1 | note | Fade opacity when any of 8 players overlaps this cell. |
| `None` | `m_animFrame` | `int32_t` | 4 | guess | Current sprite frame counter within active state. |
| `None` | `m_objectId` | `uint32_t` | 4 | note | ObjectTable definition ID bound to this entity. |
| `None` | `m_posX` | `int32_t` | 4 | note | World X coordinate (tile col anchor: 40 * col). |
| `None` | `m_posY` | `int32_t` | 4 | note | World Y coordinate (tile row bottom anchor: 40 * row + 39). |
| `None` | `m_stateIndex` | `int32_t` | 4 | note | Current animation state index in ObjectTable. |
| `None` | `m_tileCol` | `int32_t` | 4 | note | Grid column index on 40x40 map. |
| `None` | `m_tileRow` | `int32_t` | 4 | note | Grid row index on 40x40 map. |
| `None` | `m_visible` | `bool` | 1 | guess | Render visibility toggle. |

## 3. Target Methods (5)
| Addr | Name | Kind | Signature |
| :--- | :--- | :--- | :--- |
| `N/A` | `CGOTilePassable::CGOTilePassable` | `ctor` | `CGOTilePassable()` |
| `N/A` | `CGOTilePassable::~CGOTilePassable` | `dtor` | `virtual ~CGOTilePassable()` |
| `0x005C12BF` | `sub_5C12BF` | `method` | `_DWORD *__thiscall sub_5C12BF(_DWORD *this)` |
| `0x005C132C` | `sub_5C132C` | `method` | `int __thiscall sub_5C132C(_DWORD *this)` |
| `0x0045EAA6` | `CGOTilePassable::sub_45EAA6` | `method` | `` |

## 4. Related Enums (1)
- **`ETileType`** (`Tile & Map`): Discriminant at TileInfo+0x00 selecting the concrete CGOTile subclass.
  - Members: `TILE_GROUND=0`, `TILE_STATIC=1`, `TILE_BOX=2`, `TILE_PASSABLE=3`, `TILE_DECORATOR=4`

## 5. Events & Related Classes
- **Event `OnPlayerOverlap`** (`0x0045EAA6`): Any of 8 players enters passable roof/bush cell -> `CGOTilePassable::sub_45EAA6`
- **Event `OnSetPos`** (`vftable+0x60`): Object moved on 40×40 tile grid -> `CGameObject::SetPos (vftable+0x60)`
- **Event `OnStateChange`** (`0x004409CA`): ObjectTable animation state switch -> `CGameObject::sub_4409CA`
- **Related `CGOTileFixed`** (base): Direct parent class
- **Related `CGOBomber`** (collaborator): Checks 8 player positions per frame in sub_45EAA6
- **Related `CGOTile`** (sibling): Related class name prefix
