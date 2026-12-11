# Class Bundle: `CBombUseAble`

- **Family:** `GameObject (Bomb)` | **Confidence:** `proven`
- **Description:** Class extracted directly from decompile scan (ca.exe.c:36417-36429).
- **Target Godot File:** `sim/bomb_use_able.gd`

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

## 3. Target Methods (3)
| Addr | Name | Kind | Signature |
| :--- | :--- | :--- | :--- |
| `N/A` | `CBombUseAble::CBombUseAble` | `ctor` | `CBombUseAble()` |
| `N/A` | `CBombUseAble::~CBombUseAble` | `dtor` | `virtual ~CBombUseAble()` |
| `0x00758A27` | `sub_758A27` | `method` | `_DWORD *__thiscall sub_758A27(_DWORD *this)` |

## 4. Related Enums (0)

## 5. Events & Related Classes
- **Related `IGridBaseBombUseAbleObject`** (collaborator): Co-assigned vftable in sub_758A27
