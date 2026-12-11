# Class Bundle: `CTimebombDetermined`

- **Family:** `GameObject (Bomb)` | **Confidence:** `proven`
- **Description:** Class extracted directly from decompile scan (ca.exe.c:27576-27587).
- **Target Godot File:** `sim/timebomb_determined.gd`

## 1. Current Port Status
- **Status:** `not_started`
- **Already ported methods (0):** None
- **Missing:** None listed

## 2. Hierarchy & Struct Layout
- **Base Classes:** None
- **Derived Classes:** None
- **Owned / Embedded Children:**
  - `CUITexture` (ui_child, offset=None): Called sub_A28C50 inside sub_74F0C2

| Offset | Field | Type | Size | Evidence | Description |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `this+0x00 (+0)` | `m_vftable` | `void**` | 4 | vtable | Virtual method table pointer (scan CA.exe.c to prove exact struct layout). |

## 3. Target Methods (4)
| Addr | Name | Kind | Signature |
| :--- | :--- | :--- | :--- |
| `N/A` | `CTimebombDetermined::CTimebombDetermined` | `ctor` | `CTimebombDetermined()` |
| `N/A` | `CTimebombDetermined::~CTimebombDetermined` | `dtor` | `virtual ~CTimebombDetermined()` |
| `0x0074F0C2` | `sub_74F0C2` | `method` | `_DWORD *__thiscall sub_74F0C2(_DWORD *this, int a2)` |
| `0x0074F119` | `sub_74F119` | `method` | `int __thiscall sub_74F119(_DWORD *this)` |

## 4. Related Enums (0)

## 5. Events & Related Classes
- **Related `CTimebombState`** (collaborator): Co-assigned vftable in sub_74F119
