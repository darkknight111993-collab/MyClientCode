# Class Bundle: `CGOTimebombBomber`

- **Family:** `GameObject (Bomb)` | **Confidence:** `proven`
- **Description:** Class extracted directly from decompile scan (ca.exe.c:26601-26626).
- **Target Godot File:** `sim/go_timebomb_bomber.gd`

## 1. Current Port Status
- **Status:** `not_started`
- **Already ported methods (0):** None
- **Missing:** None listed

## 2. Hierarchy & Struct Layout
- **Base Classes:** None
- **Derived Classes:** None
- **Owned / Embedded Children:**
  - `CUITexture` (ui_child, offset=None): Called sub_A28C50 inside sub_74E3BD

| Offset | Field | Type | Size | Evidence | Description |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `this+0x00 (+0)` | `m_vftable` | `void**` | 4 | vtable | Vftable pointer &CGOTimebombBomber::`vftable' assigned in sub_74DD71. |
| `this+0x08 (+8)` | `m_field_0x08` | `uint32_t` | 4 | decompile | Accessed as _DWORD at +0x08 inside sub_74DD71. |
| `this+0x508 (+1288)` | `m_field_0x508` | `uint32_t` | 4 | decompile | Accessed as _DWORD at +0x508 inside sub_74DD71. |
| `this+0x510 (+1296)` | `m_field_0x510` | `uint32_t` | 4 | decompile | Accessed as _DWORD at +0x510 inside sub_74DD71. |
| `this+0x5F4 (+1524)` | `m_field_0x5F4` | `uint32_t` | 4 | decompile | Accessed as _DWORD at +0x5F4 inside sub_74DD71. |
| `this+0x5F8 (+1528)` | `m_field_0x5F8` | `uint32_t` | 4 | decompile | Accessed as _DWORD at +0x5F8 inside sub_74DD71. |
| `this+0x5FC (+1532)` | `m_field_0x5FC` | `uint32_t` | 4 | decompile | Accessed as _DWORD at +0x5FC inside sub_74DD71. |
| `this+0x600 (+1536)` | `m_field_0x600` | `uint32_t` | 4 | decompile | Accessed as _DWORD at +0x600 inside sub_74DD71. |
| `this+0x307C (+12412)` | `m_field_0x307C` | `uint32_t` | 4 | decompile | Accessed as _DWORD at +0x307C inside sub_74DD71. |
| `this+0x3138 (+12600)` | `m_field_0x3138` | `uint32_t` | 4 | decompile | Accessed as _DWORD at +0x3138 inside sub_74DD71. |
| `this+0x31A0 (+12704)` | `m_field_0x31A0` | `uint32_t` | 4 | decompile | Accessed as _DWORD at +0x31A0 inside sub_74DD71. |

## 3. Target Methods (3)
| Addr | Name | Kind | Signature |
| :--- | :--- | :--- | :--- |
| `0x0074DD71` | `sub_74DD71` | `ctor` | `int __thiscall sub_74DD71(int this)` |
| `N/A` | `CGOTimebombBomber::~CGOTimebombBomber` | `dtor` | `virtual ~CGOTimebombBomber()` |
| `0x0074E3BD` | `sub_74E3BD` | `method` | `_DWORD *__thiscall sub_74E3BD(_DWORD *this, int a2)` |

## 4. Related Enums (0)

## 5. Events & Related Classes
