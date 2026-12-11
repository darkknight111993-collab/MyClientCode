# Class Bundle: `CGOIamBossBomber`

- **Family:** `GameObject (Bomb)` | **Confidence:** `proven`
- **Description:** Class extracted directly from decompile scan (ca.exe.c:33311-33344).
- **Target Godot File:** `sim/go_iam_boss_bomber.gd`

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
| `N/A` | `CGOIamBossBomber::CGOIamBossBomber` | `ctor` | `CGOIamBossBomber()` |
| `N/A` | `CGOIamBossBomber::~CGOIamBossBomber` | `dtor` | `virtual ~CGOIamBossBomber()` |
| `0x004A2DB0` | `sub_4A2DB0` | `method` | `int __thiscall sub_4A2DB0(_DWORD *this)` |
| `0x004A3E40` | `sub_4A3E40` | `method` | `_DWORD *__thiscall sub_4A3E40(_DWORD *this, int a2)` |

## 4. Related Enums (0)

## 5. Events & Related Classes
- **Related `CSkillCharacter`** (collaborator): Co-assigned vftable in sub_4A3E40
