# Class Bundle: `CTimebombRoulette`

- **Family:** `GameObject (Bomb)` | **Confidence:** `proven`
- **Description:** Class extracted directly from decompile scan (ca.exe.c:26301-26324).
- **Target Godot File:** `sim/timebomb_roulette.gd`

## 1. Current Port Status
- **Status:** `not_started`
- **Already ported methods (0):** None
- **Missing:** None listed

## 2. Hierarchy & Struct Layout
- **Base Classes:** None
- **Derived Classes:** None
- **Owned / Embedded Children:**
  - `CUITexture` (ui_child, offset=None): Called sub_A28C50 inside sub_74D977

| Offset | Field | Type | Size | Evidence | Description |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `this+0x00 (+0)` | `m_vftable` | `void**` | 4 | vtable | Virtual method table pointer (scan CA.exe.c to prove exact struct layout). |

## 3. Target Methods (4)
| Addr | Name | Kind | Signature |
| :--- | :--- | :--- | :--- |
| `N/A` | `CTimebombRoulette::CTimebombRoulette` | `ctor` | `CTimebombRoulette()` |
| `N/A` | `CTimebombRoulette::~CTimebombRoulette` | `dtor` | `virtual ~CTimebombRoulette()` |
| `0x0074D977` | `sub_74D977` | `method` | `_DWORD *__thiscall sub_74D977(_DWORD *this, int a2)` |
| `0x0074DA0D` | `sub_74DA0D` | `method` | `int __thiscall sub_74DA0D(_DWORD *this)` |

## 4. Related Enums (0)

## 5. Events & Related Classes
- **Related `CTimebombRouletteStopping`** (sibling): Related class name prefix
