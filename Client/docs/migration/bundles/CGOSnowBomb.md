# Class Bundle: `CGOSnowBomb`

- **Family:** `GameObject (Bomb)` | **Confidence:** `proven`
- **Description:** Class extracted directly from decompile scan (ca.exe.c:73764-73791).
- **Target Godot File:** `sim/go_snow_bomb.gd`

## 1. Current Port Status
- **Status:** `not_started`
- **Already ported methods (0):** None
- **Missing:** None listed

## 2. Hierarchy & Struct Layout
- **Base Classes:** None
- **Derived Classes:** None
- **Owned / Embedded Children:**
  - `CUITexture` (ui_child, offset=None): Called sub_A28C50 inside sub_5BD6AF

| Offset | Field | Type | Size | Evidence | Description |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `this+0x00 (+0)` | `m_vftable` | `void**` | 4 | vtable | Virtual method table pointer (scan CA.exe.c to prove exact struct layout). |

## 3. Target Methods (3)
| Addr | Name | Kind | Signature |
| :--- | :--- | :--- | :--- |
| `N/A` | `CGOSnowBomb::CGOSnowBomb` | `ctor` | `CGOSnowBomb()` |
| `N/A` | `CGOSnowBomb::~CGOSnowBomb` | `dtor` | `virtual ~CGOSnowBomb()` |
| `0x005BD6AF` | `sub_5BD6AF` | `method` | `_DWORD *__thiscall sub_5BD6AF(_DWORD *this)` |

## 4. Related Enums (0)

## 5. Events & Related Classes
- **Related `CGOSnowBomberHpEffect`** (sibling): Related class name prefix
