# Class Bundle: `CGOTileBoxMovable`

- **Family:** `GameObject (Tile)` | **Confidence:** `inferred`
- **Description:** Pushable breakable box tile (TileInfo type 2, u8@12 = 1).
- **Target Godot File:** `sim/go_tile_box_movable.gd`

## 1. Current Port Status
- **Status:** `not_started`
- **Already ported methods (0):** None
- **Missing:** None listed

## 2. Hierarchy & Struct Layout
- **Base Classes:** `CGOTileBox`, `CGOTileFixed`, `CGOTile`, `CGameObject`
- **Derived Classes:** None

| Offset | Field | Type | Size | Evidence | Description |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `this+0x00 (+0)` | `m_vftable` | `void**` | 4 | vtable | Vftable pointer &CGOTileFixed::`vftable' assigned in sub_5BEE39. |
| `this+0x08 (+8)` | `m_field_0x08` | `uint32_t` | 4 | decompile | Accessed as _DWORD at +0x08 inside sub_5BEE39. |
| `TileInfo+0x0C (+12)` | `m_isMovable` | `uint8_t` | 1 | note | Box movability flag (u8@12: 0 = fixed, 1 = pushable/movable). |
| `this+0xA8 (+168)` | `m_field_0xA8` | `uint8_t` | 1 | decompile | Accessed as _BYTE at +0xA8 inside sub_5BEE39. |
| `None` | `m_animFrame` | `int32_t` | 4 | guess | Current sprite frame counter within active state. |
| `None` | `m_hiddenItemId` | `int32_t` | 4 | guess | CGOItem code spawned when this box is destroyed. |
| `None` | `m_objectId` | `uint32_t` | 4 | note | ObjectTable definition ID bound to this entity. |
| `None` | `m_posX` | `int32_t` | 4 | note | World X coordinate (tile col anchor: 40 * col). |
| `None` | `m_posY` | `int32_t` | 4 | note | World Y coordinate (tile row bottom anchor: 40 * row + 39). |
| `None` | `m_stateIndex` | `int32_t` | 4 | note | Current animation state index in ObjectTable. |
| `None` | `m_tileCol` | `int32_t` | 4 | note | Grid column index on 40x40 map. |
| `None` | `m_tileRow` | `int32_t` | 4 | note | Grid row index on 40x40 map. |
| `None` | `m_visible` | `bool` | 1 | guess | Render visibility toggle. |

## 3. Target Methods (2)
| Addr | Name | Kind | Signature |
| :--- | :--- | :--- | :--- |
| `N/A` | `CGOTileBoxMovable::CGOTileBoxMovable` | `ctor` | `CGOTileBoxMovable()` |
| `N/A` | `CGOTileBoxMovable::~CGOTileBoxMovable` | `dtor` | `virtual ~CGOTileBoxMovable()` |

## 4. Related Enums (2)
- **`EDirection`** (`Gameplay`): 4-way cardinal grid direction indexing delta lookup table dword_91D7BC[2*dir].
  - Members: `DIR_UP=0`, `DIR_DOWN=1`, `DIR_LEFT=2`, `DIR_RIGHT=3`
- **`EBoxMovability`** (`Tile & Map`): Movability flag at TileInfo+0x0C (u8@12) distinguishing fixed vs pushable boxes.
  - Members: `BOX_FIXED=0`, `BOX_MOVABLE=1`

## 5. Events & Related Classes
- **Event `OnPush`** (`N/A`): Bomber pushes against movable box (u8@12 = 1) -> `CGOTileBoxMovable::OnPush`
- **Event `OnBombHit`** (`N/A`): Water balloon blast stream reaches box tile -> `CMapActionBomb -> CGOTileBoxMovable`
- **Event `OnSetPos`** (`vftable+0x60`): Object moved on 40×40 tile grid -> `CGameObject::SetPos (vftable+0x60)`
- **Event `OnStateChange`** (`0x004409CA`): ObjectTable animation state switch -> `CGameObject::sub_4409CA`
- **Related `CGOTileBox`** (base): Direct parent class
- **Related `CGOTileBoxFixed`** (sibling): Static box counterpart (u8@12 = 0)
- **Related `CGOTile`** (sibling): Related class name prefix
