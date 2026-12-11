# Class Bundle: `IGridBaseBombUseAbleObject`

- **Family:** `GameObject (Bomb)` | **Confidence:** `proven`
- **Description:** Class extracted directly from decompile scan (ca.exe.c:14694-14701).
- **Target Godot File:** `sim/i_grid_base_bomb_use_able_object.gd`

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

## 3. Target Methods (9)
| Addr | Name | Kind | Signature |
| :--- | :--- | :--- | :--- |
| `N/A` | `IGridBaseBombUseAbleObject::IGridBaseBombUseAbleObject` | `ctor` | `IGridBaseBombUseAbleObject()` |
| `N/A` | `IGridBaseBombUseAbleObject::~IGridBaseBombUseAbleObject` | `dtor` | `virtual ~IGridBaseBombUseAbleObject()` |
| `0x00577A2E` | `sub_577A2E` | `method` | `_DWORD *__thiscall sub_577A2E(_DWORD *this)` |
| `0x00577A37` | `sub_577A37` | `method` | `void __thiscall sub_577A37(_DWORD *this)` |
| `0x00577A3E` | `sub_577A3E` | `method` | `_DWORD *__thiscall sub_577A3E(_DWORD *this, char a2)` |
| `0x00579A67` | `sub_579A67` | `method` | `int __thiscall sub_579A67(_DWORD *this)` |
| `0x00579BFF` | `sub_579BFF` | `method` | `_DWORD *__thiscall sub_579BFF(_DWORD *this, int a2)` |
| `0x007586AB` | `sub_7586AB` | `method` | `int __thiscall sub_7586AB(_DWORD *this)` |
| `0x00758A27` | `sub_758A27` | `method` | `_DWORD *__thiscall sub_758A27(_DWORD *this)` |

## 4. Related Enums (0)

## 5. Events & Related Classes
- **Related `CBombOwner`** (collaborator): Co-assigned vftable in sub_579A67
- **Related `CBombUseAble`** (collaborator): Co-assigned vftable in sub_758A27
