# Class Bundle: `CTimebombState`

- **Family:** `GameObject (Bomb)` | **Confidence:** `proven`
- **Description:** Class extracted directly from decompile scan (ca.exe.c:27538-27544).
- **Target Godot File:** `sim/timebomb_state.gd`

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
| `N/A` | `CTimebombState::CTimebombState` | `ctor` | `CTimebombState()` |
| `N/A` | `CTimebombState::~CTimebombState` | `dtor` | `virtual ~CTimebombState()` |
| `0x0074F033` | `sub_74F033` | `method` | `_DWORD *__thiscall sub_74F033(_DWORD *this)` |
| `0x0074F063` | `sub_74F063` | `method` | `int __thiscall sub_74F063(_DWORD *this)` |
| `0x0074F08B` | `sub_74F08B` | `method` | `_DWORD *__thiscall sub_74F08B(_DWORD *this, char a2)` |
| `0x0074F119` | `sub_74F119` | `method` | `int __thiscall sub_74F119(_DWORD *this)` |
| `0x0074F45B` | `sub_74F45B` | `method` | `int __thiscall sub_74F45B(_DWORD *this)` |
| `0x0074F634` | `sub_74F634` | `method` | `int __thiscall sub_74F634(_DWORD *this)` |
| `0x0074F7DF` | `sub_74F7DF` | `method` | `int __thiscall sub_74F7DF(_DWORD *this)` |

## 4. Related Enums (0)

## 5. Events & Related Classes
- **Related `CTimebombDetermined`** (collaborator): Co-assigned vftable in sub_74F119
- **Related `CTimebombDetermining`** (collaborator): Co-assigned vftable in sub_74F45B
- **Related `CTimebombNondetermined`** (collaborator): Co-assigned vftable in sub_74F634
- **Related `CTimebombRouletteStopping`** (collaborator): Co-assigned vftable in sub_74F7DF
