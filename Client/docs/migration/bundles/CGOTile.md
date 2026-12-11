# Class Bundle: `CGOTile`

- **Family:** `GameObject (Tile)` | **Confidence:** `proven`
- **Description:** Root map tile class in CA.exe.c (SPEC_tile_info.md:22).
- **Target Godot File:** `sim/go_tile.gd`

## 1. Current Port Status
- **Status:** `not_started`
- **Already ported methods (0):** None
- **Missing:** None listed

## 2. Hierarchy & Struct Layout
- **Base Classes:** `CGameObject`
- **Derived Classes:** `CGOTileFixed`

| Offset | Field | Type | Size | Evidence | Description |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `TileInfo+0x00 (+0)` | `m_tileType` | `void**` | 4 | vtable | TileInfo discriminant (0=Ground, 1=Static, 2=Box, 3=Passable, 4=Decorator). |
| `this+0x08 (+8)` | `m_field_0x08` | `uint32_t` | 4 | decompile | Accessed as _DWORD at +0x08 inside sub_5BECC0. |
| `None` | `m_tileCol` | `int32_t` | 4 | note | Grid column index on 40x40 map. |
| `None` | `m_tileRow` | `int32_t` | 4 | note | Grid row index on 40x40 map. |
| `None` | `m_animFrame` | `int32_t` | 4 | guess | Current sprite frame counter within active state. |
| `None` | `m_objectId` | `uint32_t` | 4 | note | ObjectTable definition ID bound to this entity. |
| `None` | `m_posX` | `int32_t` | 4 | note | World X coordinate (tile col anchor: 40 * col). |
| `None` | `m_posY` | `int32_t` | 4 | note | World Y coordinate (tile row bottom anchor: 40 * row + 39). |
| `None` | `m_stateIndex` | `int32_t` | 4 | note | Current animation state index in ObjectTable. |
| `None` | `m_visible` | `bool` | 1 | guess | Render visibility toggle. |

## 3. Target Methods (3)
| Addr | Name | Kind | Signature |
| :--- | :--- | :--- | :--- |
| `0x005BECC0` | `sub_5BECC0` | `ctor` | `int __thiscall sub_5BECC0(int this)` |
| `N/A` | `CGOTile::~CGOTile` | `dtor` | `virtual ~CGOTile()` |
| `0x005BEC86` | `sub_5BEC86` | `method` | `_DWORD *__thiscall sub_5BEC86(_DWORD *this)` |

## 4. Related Enums (2)
- **`EMapTheme`** (`Tile & Map`): Map theme & tileset families indexed in manifests/fx_manifest.json (Theme/* and Tile00..Tile33).
  - Members: `THEME_RANDOM=0`, `THEME_VILLAGE=1`, `THEME_FOREST=2`, `THEME_PATRIT=3`, `THEME_FACTORY=4`, `THEME_CAMP=5`, `THEME_MINE=6`, `THEME_CEMETERY=7` ...
- **`ETileType`** (`Tile & Map`): Discriminant at TileInfo+0x00 selecting the concrete CGOTile subclass.
  - Members: `TILE_GROUND=0`, `TILE_STATIC=1`, `TILE_BOX=2`, `TILE_PASSABLE=3`, `TILE_DECORATOR=4`

## 5. Events & Related Classes
- **Event `OnSetPos`** (`vftable+0x60`): Object moved on 40×40 tile grid -> `CGameObject::SetPos (vftable+0x60)`
- **Event `OnStateChange`** (`0x004409CA`): ObjectTable animation state switch -> `CGameObject::sub_4409CA`
- **Related `CGameObject`** (base): Direct parent class
- **Related `CGOTileFixed`** (derived): Primary map tile intermediate base class
- **Related `CMapObjToTileInfo`** (manager): Provides 52-byte TileInfo metadata by ObjectTable Name
- **Related `CGOTileGround`** (sibling): Related class name prefix
- **Related `CGOTileLap`** (sibling): Related class name prefix
- **Related `CGOTileStatic`** (sibling): Related class name prefix
- **Related `CGOTileStaticReactive`** (sibling): Related class name prefix
- **Related `CGOTileStaticLucci`** (sibling): Related class name prefix
- **Related `CGOTileBox`** (sibling): Related class name prefix
- **Related `CGOTileBoxFixed`** (sibling): Related class name prefix
- **Related `CGOTileBoxMovable`** (sibling): Related class name prefix
- **Related `CGOTilePassable`** (sibling): Related class name prefix
- **Related `CGOTileDecorator`** (sibling): Related class name prefix
- **Related `CGOTileStaticFishing`** (sibling): Related class name prefix
- **Related `CGOTileEntrance`** (sibling): Related class name prefix
- **Related `CGOTileGBB`** (sibling): Related class name prefix
- **Related `CGOTileMoveAbleBox`** (sibling): Related class name prefix
- **Related `CGOTileStaticButton`** (sibling): Related class name prefix
