# Class Bundle: `CGOTileStaticButton`

- **Family:** `GameObject (Tile)` | **Confidence:** `proven`
- **Description:** Class extracted directly from decompile scan (ca.exe.c:77426-77435).
- **Target Godot File:** `sim/go_tile_static_button.gd`

## 1. Current Port Status
- **Status:** `not_started`
- **Already ported methods (0):** None
- **Missing:** None listed

## 2. Hierarchy & Struct Layout
- **Base Classes:** None
- **Derived Classes:** None
- **Owned / Embedded Children:**
  - `CUIButton` (ui_child, offset=None): Called sub_A7BFDD inside sub_5C189F

| Offset | Field | Type | Size | Evidence | Description |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `this+0x00 (+0)` | `m_vftable` | `void**` | 4 | vtable | Vftable pointer &CGOTileStaticButton::`vftable' assigned in sub_5C189F. |
| `this+0x08 (+8)` | `m_field_0x08` | `uint32_t` | 4 | decompile | Accessed as _DWORD at +0x08 inside sub_5C189F. |
| `this+0xB0 (+176)` | `m_field_0xB0` | `uint32_t` | 4 | decompile | Accessed as _DWORD at +0xB0 inside sub_5C189F. |
| `this+0xB4 (+180)` | `m_field_0xB4` | `uint8_t` | 1 | decompile | Accessed as _BYTE at +0xB4 inside sub_5C189F. |
| `this+0xC4 (+196)` | `m_field_0xC4` | `uint32_t` | 4 | decompile | Accessed as _DWORD at +0xC4 inside sub_5C189F. |
| `this+0xC8 (+200)` | `m_field_0xC8` | `uint32_t` | 4 | decompile | Accessed as _DWORD at +0xC8 inside sub_5C189F. |
| `this+0xD0 (+208)` | `m_field_0xD0` | `uint32_t` | 4 | decompile | Accessed as _DWORD at +0xD0 inside sub_5C189F. |
| `this+0xD4 (+212)` | `m_field_0xD4` | `uint32_t` | 4 | decompile | Accessed as _DWORD at +0xD4 inside sub_5C189F. |
| `this+0x45C (+1116)` | `m_field_0x45C` | `uint32_t` | 4 | decompile | Accessed as _DWORD at +0x45C inside sub_5C189F. |
| `this+0x460 (+1120)` | `m_field_0x460` | `uint32_t` | 4 | decompile | Accessed as _DWORD at +0x460 inside sub_5C189F. |
| `this+0x464 (+1124)` | `m_field_0x464` | `uint32_t` | 4 | decompile | Accessed as _DWORD at +0x464 inside sub_5C189F. |

## 3. Target Methods (3)
| Addr | Name | Kind | Signature |
| :--- | :--- | :--- | :--- |
| `0x005C189F` | `sub_5C189F` | `ctor` | `int __thiscall sub_5C189F(int this, int *a2)` |
| `N/A` | `CGOTileStaticButton::~CGOTileStaticButton` | `dtor` | `virtual ~CGOTileStaticButton()` |
| `0x005C1802` | `sub_5C1802` | `method` | `int __thiscall sub_5C1802(_DWORD *this)` |

## 4. Related Enums (0)

## 5. Events & Related Classes
- **Related `CGOTile`** (sibling): Related class name prefix
- **Related `CGOTileStatic`** (sibling): Related class name prefix
