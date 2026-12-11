# Class Bundle: `CGOEffectShooting`

- **Family:** `GameObject (Entity)` | **Confidence:** `proven`
- **Description:** Class extracted directly from decompile scan (ca.exe.c:59532-59540).
- **Target Godot File:** `sim/go_effect_shooting.gd`

## 1. Current Port Status
- **Status:** `not_started`
- **Already ported methods (0):** None
- **Missing:** None listed

## 2. Hierarchy & Struct Layout
- **Base Classes:** None
- **Derived Classes:** None

| Offset | Field | Type | Size | Evidence | Description |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `this+0x00 (+0)` | `m_vftable` | `void**` | 4 | vtable | Vftable pointer &CGOEffectShooting::`vftable' assigned in sub_7DC4FE. |
| `this+0x08 (+8)` | `m_field_0x08` | `uint32_t` | 4 | decompile | Accessed as _DWORD at +0x08 inside sub_7DC4FE. |

## 3. Target Methods (3)
| Addr | Name | Kind | Signature |
| :--- | :--- | :--- | :--- |
| `0x007DC4FE` | `sub_7DC4FE` | `ctor` | `int __thiscall sub_7DC4FE(int this)` |
| `N/A` | `CGOEffectShooting::~CGOEffectShooting` | `dtor` | `virtual ~CGOEffectShooting()` |
| `0x007DC4B7` | `sub_7DC4B7` | `method` | `_DWORD *__thiscall sub_7DC4B7(_DWORD *this, int a2, int a3)` |

## 4. Related Enums (0)

## 5. Events & Related Classes
- **Related `CGOEffect`** (sibling): Related class name prefix
