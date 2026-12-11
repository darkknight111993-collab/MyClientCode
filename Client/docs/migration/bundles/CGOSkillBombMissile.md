# Class Bundle: `CGOSkillBombMissile`

- **Family:** `GameObject (Bomb)` | **Confidence:** `proven`
- **Description:** Class extracted directly from decompile scan (ca.exe.c:22907-22926).
- **Target Godot File:** `sim/go_skill_bomb_missile.gd`

## 1. Current Port Status
- **Status:** `not_started`
- **Already ported methods (0):** None
- **Missing:** None listed

## 2. Hierarchy & Struct Layout
- **Base Classes:** None
- **Derived Classes:** None

| Offset | Field | Type | Size | Evidence | Description |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `this+0x00 (+0)` | `m_vftable` | `void**` | 4 | vtable | Vftable pointer &CGOSkillBombMissile::`vftable' assigned in sub_7B4279. |
| `this+0x08 (+8)` | `m_field_0x08` | `uint32_t` | 4 | decompile | Accessed as _DWORD at +0x08 inside sub_7B4279. |
| `this+0x90 (+144)` | `m_field_0x90` | `uint32_t` | 4 | decompile | Accessed as _DWORD at +0x90 inside sub_7B4279. |

## 3. Target Methods (3)
| Addr | Name | Kind | Signature |
| :--- | :--- | :--- | :--- |
| `0x007B4279` | `sub_7B4279` | `ctor` | `int __thiscall sub_7B4279(int this)` |
| `N/A` | `CGOSkillBombMissile::~CGOSkillBombMissile` | `dtor` | `virtual ~CGOSkillBombMissile()` |
| `0x007B46A2` | `sub_7B46A2` | `method` | `_DWORD *__thiscall sub_7B46A2(_DWORD *this, char a2, int a3)` |

## 4. Related Enums (0)

## 5. Events & Related Classes
