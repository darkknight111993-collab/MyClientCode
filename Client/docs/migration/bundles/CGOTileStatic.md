# Class Bundle: `CGOTileStatic`

- **Family:** `GameObject (Tile)` | **Confidence:** `proven`
- **Description:** Indestructible static obstacle tile (TileInfo type 1: i32@4..@16, u8@20..@24, i32@28..@48).
- **Target Godot File:** `sim/go_tile_static.gd`

## 1. Current Port Status
- **Status:** `not_started`
- **Already ported methods (0):** None
- **Missing:** None listed

## 2. Hierarchy & Struct Layout
- **Base Classes:** `CGOTileFixed`, `CGOTile`, `CGameObject`
- **Derived Classes:** `CGOTileStaticReactive`, `CGOTileStaticLucci`

| Offset | Field | Type | Size | Evidence | Description |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `this+0x00 (+0)` | `m_vftable` | `void**` | 4 | vtable | Vftable pointer &CGOTileFixed::`vftable' assigned in sub_5BEE39. |
| `this+0x08 (+8)` | `m_field_0x08` | `uint32_t` | 4 | decompile | Accessed as _DWORD at +0x08 inside sub_5BEE39. |
| `this+0xA8 (+168)` | `m_field_0xA8` | `uint8_t` | 1 | decompile | Accessed as _BYTE at +0xA8 inside sub_5BEE39. |
| `None` | `m_animFrame` | `int32_t` | 4 | guess | Current sprite frame counter within active state. |
| `None` | `m_objectId` | `uint32_t` | 4 | note | ObjectTable definition ID bound to this entity. |
| `None` | `m_posX` | `int32_t` | 4 | note | World X coordinate (tile col anchor: 40 * col). |
| `None` | `m_posY` | `int32_t` | 4 | note | World Y coordinate (tile row bottom anchor: 40 * row + 39). |
| `None` | `m_stateIndex` | `int32_t` | 4 | note | Current animation state index in ObjectTable. |
| `None` | `m_tileCol` | `int32_t` | 4 | note | Grid column index on 40x40 map. |
| `None` | `m_tileRow` | `int32_t` | 4 | note | Grid row index on 40x40 map. |
| `None` | `m_visible` | `bool` | 1 | guess | Render visibility toggle. |

## 3. Target Methods (4)
| Addr | Name | Kind | Signature |
| :--- | :--- | :--- | :--- |
| `N/A` | `CGOTileStatic::CGOTileStatic` | `ctor` | `CGOTileStatic()` |
| `N/A` | `CGOTileStatic::~CGOTileStatic` | `dtor` | `virtual ~CGOTileStatic()` |
| `0x005C157A` | `sub_5C157A` | `method` | `_DWORD *__thiscall sub_5C157A(_DWORD *this)` |
| `0x005C15B4` | `sub_5C15B4` | `method` | `int __thiscall sub_5C15B4(_DWORD *this)` |

## 4. Related Enums (1)
- **`ETileType`** (`Tile & Map`): Discriminant at TileInfo+0x00 selecting the concrete CGOTile subclass.
  - Members: `TILE_GROUND=0`, `TILE_STATIC=1`, `TILE_BOX=2`, `TILE_PASSABLE=3`, `TILE_DECORATOR=4`

## 5. Events & Related Classes
- **Event `OnSetPos`** (`vftable+0x60`): Object moved on 40×40 tile grid -> `CGameObject::SetPos (vftable+0x60)`
- **Event `OnStateChange`** (`0x004409CA`): ObjectTable animation state switch -> `CGameObject::sub_4409CA`
- **Related `CGOTileFixed`** (base): Direct parent class
- **Related `CGOTileStaticReactive`** (derived): Multi-state reactive animation variant
- **Related `CGOTileStaticLucci`** (derived): Lucci coin-spawning static variant
- **Related `CGOTile`** (sibling): Related class name prefix
- **Related `CGOTileStaticFishing`** (sibling): Related class name prefix
- **Related `CGOTileStaticButton`** (sibling): Related class name prefix
