# Class Bundle: `CTimebombDetermining`

- **Family:** `GameObject (Bomb)` | **Confidence:** `proven`
- **Description:** Class extracted directly from decompile scan (ca.exe.c:27793-27801).
- **Target Godot File:** `sim/timebomb_determining.gd`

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

## 3. Target Methods (4)
| Addr | Name | Kind | Signature |
| :--- | :--- | :--- | :--- |
| `N/A` | `CTimebombDetermining::CTimebombDetermining` | `ctor` | `CTimebombDetermining()` |
| `N/A` | `CTimebombDetermining::~CTimebombDetermining` | `dtor` | `virtual ~CTimebombDetermining()` |
| `0x0074F420` | `sub_74F420` | `method` | `_DWORD *__thiscall sub_74F420(_DWORD *this, int a2)` |
| `0x0074F45B` | `sub_74F45B` | `method` | `int __thiscall sub_74F45B(_DWORD *this)` |

## 4. Related Enums (0)

## 5. Events & Related Classes
- **Related `CTimebombState`** (collaborator): Co-assigned vftable in sub_74F45B
