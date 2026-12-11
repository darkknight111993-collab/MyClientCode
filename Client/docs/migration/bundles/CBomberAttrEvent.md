# Class Bundle: `CBomberAttrEvent`

- **Family:** `GameObject (Bomber)` | **Confidence:** `proven`
- **Description:** Class extracted directly from decompile scan (ca.exe.c:78102-78107).
- **Target Godot File:** `sim/bomber_attr_event.gd`

## 1. Current Port Status
- **Status:** `not_started`
- **Already ported methods (0):** None
- **Missing:** None listed

## 2. Hierarchy & Struct Layout
- **Base Classes:** None
- **Derived Classes:** None

| Offset | Field | Type | Size | Evidence | Description |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `this+0x00 (+0)` | `m_vftable` | `void**` | 4 | vtable | Vftable pointer &CBomberAttrEvent::`vftable' assigned in sub_9BA203. |
| `this+0x0C (+12)` | `m_field_0x0C` | `uint32_t` | 4 | decompile | Accessed as _DWORD at +0x0C inside sub_9BA203. |
| `this+0xB8 (+184)` | `m_field_0xB8` | `uint16_t` | 2 | decompile | Accessed as _WORD at +0xB8 inside sub_9BA203. |
| `this+0xBA (+186)` | `m_field_0xBA` | `uint16_t` | 2 | decompile | Accessed as _WORD at +0xBA inside sub_9BA203. |
| `this+0xBC (+188)` | `m_field_0xBC` | `uint16_t` | 2 | decompile | Accessed as _WORD at +0xBC inside sub_9BA203. |
| `this+0xBE (+190)` | `m_field_0xBE` | `uint16_t` | 2 | decompile | Accessed as _WORD at +0xBE inside sub_9BA203. |

## 3. Target Methods (5)
| Addr | Name | Kind | Signature |
| :--- | :--- | :--- | :--- |
| `0x015B4603` | `sub_15B4603` | `ctor` | `int __thiscall sub_15B4603(int this, int a2, __int16 a3, __int16 a4, __int16 a5, __int16 a6, int a7)` |
| `0x009BA203` | `sub_9BA203` | `ctor` | `int __thiscall sub_9BA203(int this, int a2, __int16 a3, __int16 a4, __int16 a5, __int16 a6, int *a7)` |
| `N/A` | `CBomberAttrEvent::~CBomberAttrEvent` | `dtor` | `virtual ~CBomberAttrEvent()` |
| `0x015B4593` | `sub_15B4593` | `method` | `int __thiscall sub_15B4593(_DWORD *this)` |
| `0x009BA193` | `sub_9BA193` | `method` | `int __thiscall sub_9BA193(_DWORD *this)` |

## 4. Related Enums (0)

## 5. Events & Related Classes
- **Related `CBomberAttr`** (sibling): Related class name prefix
