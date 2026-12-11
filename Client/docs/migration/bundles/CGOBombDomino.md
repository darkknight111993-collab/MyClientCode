# Class Bundle: `CGOBombDomino`

- **Family:** `GameObject (Bomb)` | **Confidence:** `proven`
- **Description:** Class extracted directly from decompile scan (ca.exe.c:83007-83024).
- **Target Godot File:** `sim/go_bomb_domino.gd`

## 1. Current Port Status
- **Status:** `not_started`
- **Already ported methods (0):** None
- **Missing:** None listed

## 2. Hierarchy & Struct Layout
- **Base Classes:** None
- **Derived Classes:** None
- **Owned / Embedded Children:**
  - `CDominoText` (embedded, offset=this+0x228 (+552)): Embedded vftable written inside sub_875FE9

| Offset | Field | Type | Size | Evidence | Description |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `this+0x00 (+0)` | `m_vftable` | `void**` | 4 | vtable | Vftable pointer &CGOBombDomino::`vftable' assigned in sub_875FE9. |
| `this+0x08 (+8)` | `m_field_0x08` | `uint32_t` | 4 | decompile | Accessed as _DWORD at +0x08 inside sub_875FE9. |
| `this+0x90 (+144)` | `m_field_0x90` | `uint32_t` | 4 | decompile | Accessed as _DWORD at +0x90 inside sub_875FE9. |
| `this+0x228 (+552)` | `m_dominotext_0x228` | `CDominoText` | 4 | decompile | Embedded vftable written inside sub_875FE9 |
| `this+0x22C (+556)` | `m_field_0x22C` | `uint8_t` | 1 | decompile | Accessed as _BYTE at +0x22C inside sub_875FE9. |
| `this+0x23C (+572)` | `m_field_0x23C` | `uint32_t` | 4 | decompile | Accessed as _DWORD at +0x23C inside sub_875FE9. |
| `this+0x240 (+576)` | `m_field_0x240` | `uint32_t` | 4 | decompile | Accessed as _DWORD at +0x240 inside sub_875FE9. |
| `this+0x248 (+584)` | `m_field_0x248` | `uint32_t` | 4 | decompile | Accessed as _DWORD at +0x248 inside sub_875FE9. |
| `this+0x24C (+588)` | `m_field_0x24C` | `uint32_t` | 4 | decompile | Accessed as _DWORD at +0x24C inside sub_875FE9. |

## 3. Target Methods (3)
| Addr | Name | Kind | Signature |
| :--- | :--- | :--- | :--- |
| `0x00875FE9` | `sub_875FE9` | `ctor` | `int __thiscall sub_875FE9(int this)` |
| `N/A` | `CGOBombDomino::~CGOBombDomino` | `dtor` | `virtual ~CGOBombDomino()` |
| `0x008760A3` | `sub_8760A3` | `method` | `int __thiscall sub_8760A3(_DWORD *this)` |

## 4. Related Enums (0)

## 5. Events & Related Classes
- **Related `CDominoText`** (collaborator): Co-assigned vftable in sub_875FE9
- **Related `CGOBomb`** (sibling): Related class name prefix
