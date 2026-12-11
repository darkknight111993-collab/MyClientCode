# Class Bundle: `CTimebombRouletteStopping`

- **Family:** `GameObject (Bomb)` | **Confidence:** `proven`
- **Description:** Class extracted directly from decompile scan (ca.exe.c:28023-28032).
- **Target Godot File:** `sim/timebomb_roulette_stopping.gd`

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
| `N/A` | `CTimebombRouletteStopping::CTimebombRouletteStopping` | `ctor` | `CTimebombRouletteStopping()` |
| `N/A` | `CTimebombRouletteStopping::~CTimebombRouletteStopping` | `dtor` | `virtual ~CTimebombRouletteStopping()` |
| `0x0074F7A0` | `sub_74F7A0` | `method` | `_DWORD *__thiscall sub_74F7A0(_DWORD *this, int a2)` |
| `0x0074F7DF` | `sub_74F7DF` | `method` | `int __thiscall sub_74F7DF(_DWORD *this)` |

## 4. Related Enums (0)

## 5. Events & Related Classes
- **Related `CTimebombState`** (collaborator): Co-assigned vftable in sub_74F7DF
- **Related `CTimebombRoulette`** (sibling): Related class name prefix
