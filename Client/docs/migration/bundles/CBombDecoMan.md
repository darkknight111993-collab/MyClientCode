# Class Bundle: `CBombDecoMan`

- **Family:** `GameObject (Bomb)` | **Confidence:** `proven`
- **Description:** Manager for decorative water balloon skins ("Bomb%03d" / "BombDeco/%s").
- **Target Godot File:** `sim/bomb_deco_man.gd`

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
| `N/A` | `CBombDecoMan::CBombDecoMan` | `ctor` | `CBombDecoMan()` |
| `N/A` | `CBombDecoMan::~CBombDecoMan` | `dtor` | `virtual ~CBombDecoMan()` |
| `0x0058F7B6` | `sub_58F7B6` | `method` | `_DWORD *__thiscall sub_58F7B6(_DWORD *this)` |
| `0x0058F7E2` | `sub_58F7E2` | `method` | `int __thiscall sub_58F7E2(_DWORD *this)` |

## 4. Related Enums (0)

## 5. Events & Related Classes
- **Related `CGOBomb`** (manager): Resolves BombDeco/%s custom bomb skin sprites
