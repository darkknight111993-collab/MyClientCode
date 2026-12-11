# Class Bundle: `CPresentBombBox`

- **Family:** `GameObject (Bomb)` | **Confidence:** `proven`
- **Description:** Class extracted directly from decompile scan (ca.exe.c:9871-9885).
- **Target Godot File:** `sim/present_bomb_box.gd`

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
| `this+0x57C (+1404)` | `m_field_0x57C` | `uint8_t` | 1 | decompile | Accessed as _BYTE[1404] (+0x57C) inside sub_658BF2. |

## 3. Target Methods (4)
| Addr | Name | Kind | Signature |
| :--- | :--- | :--- | :--- |
| `N/A` | `CPresentBombBox::CPresentBombBox` | `ctor` | `CPresentBombBox()` |
| `N/A` | `CPresentBombBox::~CPresentBombBox` | `dtor` | `virtual ~CPresentBombBox()` |
| `0x00658B1A` | `sub_658B1A` | `method` | `int __thiscall sub_658B1A(_DWORD *this)` |
| `0x00658BF2` | `sub_658BF2` | `method` | `_DWORD *__thiscall sub_658BF2(_DWORD *this)` |

## 4. Related Enums (0)

## 5. Events & Related Classes
