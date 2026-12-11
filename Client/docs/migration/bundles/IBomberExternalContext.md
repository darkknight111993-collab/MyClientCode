# Class Bundle: `IBomberExternalContext`

- **Family:** `GameObject (Bomb)` | **Confidence:** `proven`
- **Description:** Class extracted directly from decompile scan (ca.exe.c:51314-51321).
- **Target Godot File:** `sim/i_bomber_external_context.gd`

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

## 3. Target Methods (10)
| Addr | Name | Kind | Signature |
| :--- | :--- | :--- | :--- |
| `N/A` | `IBomberExternalContext::IBomberExternalContext` | `ctor` | `IBomberExternalContext()` |
| `N/A` | `IBomberExternalContext::~IBomberExternalContext` | `dtor` | `virtual ~IBomberExternalContext()` |
| `0x004B81AB` | `sub_4B81AB` | `method` | `_DWORD *__thiscall sub_4B81AB(_DWORD *this)` |
| `0x004B81B4` | `sub_4B81B4` | `method` | `void __thiscall sub_4B81B4(_DWORD *this)` |
| `0x004B81BB` | `sub_4B81BB` | `method` | `_DWORD *__thiscall sub_4B81BB(_DWORD *this, char a2)` |
| `0x004B81DB` | `sub_4B81DB` | `method` | `_DWORD *__thiscall sub_4B81DB(_DWORD *this, int a2)` |
| `0x004B820E` | `sub_4B820E` | `method` | `void __thiscall sub_4B820E(_DWORD *this)` |
| `0x004B840C` | `sub_4B840C` | `method` | `_DWORD *__thiscall sub_4B840C(_DWORD *this, char a2)` |
| `0x004B85B8` | `sub_4B85B8` | `method` | `int *__thiscall sub_4B85B8(int *this)` |
| `0x004B865B` | `sub_4B865B` | `method` | `int __thiscall sub_4B865B(_DWORD *this)` |

## 4. Related Enums (0)

## 5. Events & Related Classes
- **Related `CBomberExternalContextFC`** (collaborator): Co-assigned vftable in sub_4B81DB
- **Related `CBomberExternalContextPreview`** (collaborator): Co-assigned vftable in sub_4B85B8
