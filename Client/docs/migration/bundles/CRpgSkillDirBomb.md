# Class Bundle: `CRpgSkillDirBomb`

- **Family:** `GameObject (Bomb)` | **Confidence:** `proven`
- **Description:** Class extracted directly from decompile scan (ca.exe.c:74110-74115).
- **Target Godot File:** `sim/rpg_skill_dir_bomb.gd`

## 1. Current Port Status
- **Status:** `not_started`
- **Already ported methods (0):** None
- **Missing:** None listed

## 2. Hierarchy & Struct Layout
- **Base Classes:** None
- **Derived Classes:** None

| Offset | Field | Type | Size | Evidence | Description |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `this+0x00 (+0)` | `m_vftable` | `void**` | 4 | vtable | Vftable pointer &CRpgSkillDirBomb::`vftable' assigned in sub_7EDA4A. |
| `this+0x2C (+44)` | `m_field_0x2C` | `uint8_t` | 1 | decompile | Accessed as _BYTE at +0x2C inside sub_7EDA4A. |
| `this+0x30 (+48)` | `m_field_0x30` | `uint32_t` | 4 | decompile | Accessed as _DWORD at +0x30 inside sub_7EDA4A. |
| `this+0x34 (+52)` | `m_field_0x34` | `uint32_t` | 4 | decompile | Accessed as _DWORD at +0x34 inside sub_7EDA4A. |
| `this+0x38 (+56)` | `m_field_0x38` | `uint32_t` | 4 | decompile | Accessed as _DWORD at +0x38 inside sub_7EDA4A. |

## 3. Target Methods (4)
| Addr | Name | Kind | Signature |
| :--- | :--- | :--- | :--- |
| `0x007EDA4A` | `sub_7EDA4A` | `ctor` | `int __thiscall sub_7EDA4A(int this)` |
| `N/A` | `CRpgSkillDirBomb::~CRpgSkillDirBomb` | `dtor` | `virtual ~CRpgSkillDirBomb()` |
| `0x007ED6D4` | `sub_7ED6D4` | `method` | `int __thiscall sub_7ED6D4(_DWORD *this)` |
| `0x007EDFA8` | `sub_7EDFA8` | `method` | `_DWORD *__thiscall sub_7EDFA8(_DWORD *this, _DWORD *a2)` |

## 4. Related Enums (0)

## 5. Events & Related Classes
- **Related `CRpgSkill`** (sibling): Related class name prefix
