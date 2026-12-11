# Class Bundle: `CGOShipEffect`

- **Family:** `GameObject (Entity)` | **Confidence:** `proven`
- **Description:** Class extracted directly from decompile scan (ca.exe.c:72583-72590).
- **Target Godot File:** `sim/go_ship_effect.gd`

## 1. Current Port Status
- **Status:** `not_started`
- **Already ported methods (0):** None
- **Missing:** None listed

## 2. Hierarchy & Struct Layout
- **Base Classes:** None
- **Derived Classes:** None

| Offset | Field | Type | Size | Evidence | Description |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `this+0x00 (+0)` | `m_vftable` | `void**` | 4 | vtable | Vftable pointer &CGOShipEffect::`vftable' assigned in sub_5BC11A. |
| `this+0x08 (+8)` | `m_field_0x08` | `uint32_t` | 4 | decompile | Accessed as _DWORD at +0x08 inside sub_5BC11A. |

## 3. Target Methods (3)
| Addr | Name | Kind | Signature |
| :--- | :--- | :--- | :--- |
| `0x005BC11A` | `sub_5BC11A` | `ctor` | `int __thiscall sub_5BC11A(int this)` |
| `N/A` | `CGOShipEffect::~CGOShipEffect` | `dtor` | `virtual ~CGOShipEffect()` |
| `0x005BC0DC` | `sub_5BC0DC` | `method` | `_DWORD *__thiscall sub_5BC0DC(_DWORD *this, int a2)` |

## 4. Related Enums (0)

## 5. Events & Related Classes
- **Related `CGOShip`** (sibling): Related class name prefix
- **Related `CGOShipEffectSharkEatBomb`** (sibling): Related class name prefix
