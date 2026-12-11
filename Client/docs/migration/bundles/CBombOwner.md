# Class Bundle: `CBombOwner`

- **Family:** `GameObject (Bomb)` | **Confidence:** `proven`
- **Description:** Bomb ownership tracking class noted in CGOBomb_notes.md.
- **Target Godot File:** `sim/bomb_owner.gd`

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
| `N/A` | `CBombOwner::CBombOwner` | `ctor` | `CBombOwner()` |
| `N/A` | `CBombOwner::~CBombOwner` | `dtor` | `virtual ~CBombOwner()` |
| `0x00579A67` | `sub_579A67` | `method` | `int __thiscall sub_579A67(_DWORD *this)` |
| `0x00579BFF` | `sub_579BFF` | `method` | `_DWORD *__thiscall sub_579BFF(_DWORD *this, int a2)` |

## 4. Related Enums (0)

## 5. Events & Related Classes
- **Related `CGOBomb`** (collaborator): Links placed bombs back to owning bomber
- **Related `CGOBomber`** (collaborator): Player bomb capacity & range owner
- **Related `IGridBaseBombUseAbleObject`** (collaborator): Co-assigned vftable in sub_579A67
- **Related `CBombOwnerNotBomber`** (sibling): Related class name prefix
- **Related `CBombOwnerMonster`** (sibling): Related class name prefix
- **Related `CBombOwnerDomino`** (sibling): Related class name prefix
