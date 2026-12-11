# Class Bundle: `CHiddenCatchBomb`

- **Family:** `GameObject (Bomb)` | **Confidence:** `proven`
- **Description:** Class extracted directly from decompile scan (ca.exe.c:49216-49224).
- **Target Godot File:** `sim/hidden_catch_bomb.gd`

## 1. Current Port Status
- **Status:** `not_started`
- **Already ported methods (0):** None
- **Missing:** None listed

## 2. Hierarchy & Struct Layout
- **Base Classes:** None
- **Derived Classes:** None

| Offset | Field | Type | Size | Evidence | Description |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `this+0x00 (+0)` | `m_vftable` | `void**` | 4 | vtable | Vftable pointer &CHiddenCatchBomb::`vftable' assigned in sub_43E876. |
| `this+0x08 (+8)` | `m_field_0x08` | `uint32_t` | 4 | decompile | Accessed as _DWORD at +0x08 inside sub_43E876. |
| `this+0x90 (+144)` | `m_field_0x90` | `uint32_t` | 4 | decompile | Accessed as _DWORD at +0x90 inside sub_43E876. |
| `this+0x228 (+552)` | `m_field_0x228` | `uint8_t` | 1 | decompile | Accessed as _BYTE at +0x228 inside sub_43E876. |

## 3. Target Methods (2)
| Addr | Name | Kind | Signature |
| :--- | :--- | :--- | :--- |
| `0x0043E876` | `sub_43E876` | `ctor` | `int __thiscall sub_43E876(int this)` |
| `N/A` | `CHiddenCatchBomb::~CHiddenCatchBomb` | `dtor` | `virtual ~CHiddenCatchBomb()` |

## 4. Related Enums (0)

## 5. Events & Related Classes
- **Related `CHiddenCatchBombOperator`** (sibling): Related class name prefix
