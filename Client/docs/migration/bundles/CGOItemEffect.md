# Class Bundle: `CGOItemEffect`

- **Family:** `GameObject (Entity)` | **Confidence:** `proven`
- **Description:** Class extracted directly from decompile scan (ca.exe.c:31500-31506).
- **Target Godot File:** `sim/go_item_effect.gd`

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
| `this+0xC4 (+196)` | `m_field_0xC4` | `float` | 4 | decompile | Accessed as float[49] (+0xC4) inside sub_58BA7C. |

## 3. Target Methods (4)
| Addr | Name | Kind | Signature |
| :--- | :--- | :--- | :--- |
| `N/A` | `CGOItemEffect::CGOItemEffect` | `ctor` | `CGOItemEffect()` |
| `N/A` | `CGOItemEffect::~CGOItemEffect` | `dtor` | `virtual ~CGOItemEffect()` |
| `0x0058A62D` | `sub_58A62D` | `method` | `int __thiscall sub_58A62D(_DWORD *this)` |
| `0x0058BA7C` | `sub_58BA7C` | `method` | `_DWORD *__thiscall sub_58BA7C(_DWORD *this, int a2, int *a3, int a4)` |

## 4. Related Enums (0)

## 5. Events & Related Classes
- **Related `CGOItem`** (sibling): Related class name prefix
