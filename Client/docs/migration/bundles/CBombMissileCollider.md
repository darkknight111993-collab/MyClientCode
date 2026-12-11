# Class Bundle: `CBombMissileCollider`

- **Family:** `GameObject (Bomb)` | **Confidence:** `proven`
- **Description:** Class extracted directly from decompile scan (ca.exe.c:13906-13915).
- **Target Godot File:** `sim/bomb_missile_collider.gd`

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
| `N/A` | `CBombMissileCollider::CBombMissileCollider` | `ctor` | `CBombMissileCollider()` |
| `N/A` | `CBombMissileCollider::~CBombMissileCollider` | `dtor` | `virtual ~CBombMissileCollider()` |
| `0x0073F4F3` | `sub_73F4F3` | `method` | `_DWORD *__thiscall sub_73F4F3(void *this, _DWORD *a2)` |

## 4. Related Enums (0)

## 5. Events & Related Classes
- **Related `CNpcCollideStrategy`** (collaborator): Co-assigned vftable in sub_73F4F3
