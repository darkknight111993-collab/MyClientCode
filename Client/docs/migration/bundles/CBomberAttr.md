# Class Bundle: `CBomberAttr`

- **Family:** `GameObject (Bomber)` | **Confidence:** `proven`
- **Description:** Bomber stat/attribute record backing encrypted table Attr/BomberAttr (base & max bomb count, blast range, movement speed). Binary field layout awaiting Attr/BomberAttr decryption or CA.exe.c scan.
- **Target Godot File:** `sim/bomber_attr.gd`

## 1. Current Port Status
- **Status:** `not_started`
- **Already ported methods (0):** None
- **Missing:** None listed

## 2. Hierarchy & Struct Layout
- **Base Classes:** None
- **Derived Classes:** None

| Offset | Field | Type | Size | Evidence | Description |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `this+0x00 (+0)` | `m_vftable` | `void**` | 4 | vtable | Virtual method table pointer (scan CA.exe.c to prove exact struct layout). |
| `None` | `m_baseBombCount` | `int32_t` | 4 | guess | Starting maximum simultaneous water balloons. |
| `None` | `m_baseSpeed` | `int32_t` | 4 | guess | Starting movement speed tier. |
| `None` | `m_baseWaterLen` | `int32_t` | 4 | guess | Starting blast stream length in tiles. |
| `None` | `m_charId` | `int32_t` | 4 | guess | Character archetype ID (Dao, Bazzi, Marid, etc.). |
| `None` | `m_maxBombCount` | `int32_t` | 4 | guess | Hard cap for water balloon count stat. |
| `None` | `m_maxSpeed` | `int32_t` | 4 | guess | Maximum movement speed tier. |
| `None` | `m_maxWaterLen` | `int32_t` | 4 | guess | Hard cap for blast stream length. |

## 3. Target Methods (6)
| Addr | Name | Kind | Signature |
| :--- | :--- | :--- | :--- |
| `N/A` | `CBomberAttr::CBomberAttr` | `ctor` | `CBomberAttr()` |
| `N/A` | `CBomberAttr::~CBomberAttr` | `dtor` | `virtual ~CBomberAttr()` |
| `0x0156BF9A` | `sub_156BF9A` | `method` | `_DWORD *__thiscall sub_156BF9A(_DWORD *this)` |
| `0x0156C0D5` | `sub_156C0D5` | `method` | `int __thiscall sub_156C0D5(_DWORD *this)` |
| `0x00971B9A` | `sub_971B9A` | `method` | `_DWORD *__thiscall sub_971B9A(_DWORD *this)` |
| `0x00971CD5` | `sub_971CD5` | `method` | `int __thiscall sub_971CD5(_DWORD *this)` |

## 4. Related Enums (1)
- **`ECharacterId`** (`Gameplay`): Character model codes (C00..C18 + special B01/Bula/Z01) present in data/objecttable.json.
  - Members: `CHAR_C00=0`, `CHAR_C01=1`, `CHAR_C02=2`, `CHAR_C03=3`, `CHAR_C04=4`, `CHAR_C05=5`, `CHAR_C06=6`, `CHAR_C07=7` ...

## 5. Events & Related Classes
- **Related `CGOBomberBase`** (collaborator): Provides base & max bomber stats (bomb count, power, speed)
- **Related `CGOBomber`** (collaborator): Active bomber attribute struct backing Attr/BomberAttr
- **Related `CGOGameBomber`** (collaborator): Gameplay stat caps and item upgrades
- **Related `CItemAttr`** (sibling): Companion Attr/* table (Attr/ItemAttr)
- **Related `CBomberAttrEvent`** (sibling): Related class name prefix
