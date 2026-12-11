# Class Bundle: `CBomberExternalContextFC`

- **Family:** `GameObject (Bomber)` | **Confidence:** `proven`
- **Description:** Class extracted directly from decompile scan (ca.exe.c:51339-51348).
- **Target Godot File:** `sim/bomber_external_context_f_c.gd`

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
| `N/A` | `CBomberExternalContextFC::CBomberExternalContextFC` | `ctor` | `CBomberExternalContextFC()` |
| `N/A` | `CBomberExternalContextFC::~CBomberExternalContextFC` | `dtor` | `virtual ~CBomberExternalContextFC()` |
| `0x004B81DB` | `sub_4B81DB` | `method` | `_DWORD *__thiscall sub_4B81DB(_DWORD *this, int a2)` |

## 4. Related Enums (0)

## 5. Events & Related Classes
- **Related `IBomberExternalContext`** (collaborator): Co-assigned vftable in sub_4B81DB
