# `CBomberAttrEvent`

## Behavior summary
`CBomberAttrEvent` (`sizeof = 192` bytes / `0xC0` allocated at `0x009BA2BA`, vtable `0x00C89D64`, inherits `CGameEvent` `0x009B9C97`) is an event object instantiated by `sub_9BA27D` to dispatch bomber attribute/stat change notifications (event type `6` at `this+12`).
It stores four `uint16` attribute fields at `this+184, +186, +188, +190`, registers with the global event dispatcher (`dword_E60A20` via `sub_9B9EFD` in ctor / `sub_9B9B20` in dtor), and formats its event payload string via `sub_9BA2F5` (`vtable+0x0C`).
*(Note: `sub_15B4603` / `sub_15B4593` in the bundle are relocated copies above `0x01400000`; primary addresses are `0x009BA203` / `0x009BA193` / `0x009BA27D` / `0x009BA2F5`.)*

## Class / state (`CBomberAttrEvent` -> `BomberAttrEvent` in `Client/sim/bomber/bomber_attr_event.gd`)

Extends `RefCounted` (`CGameEvent` base `0x009B9C97`).
Evidence: Constructor `0x009BA203`, Destructor `0x009BA193`, Factory `0x009BA27D`, `FormatPayload` `0x009BA2F5`, `RegisterEvent` `0x009B9EFD`, `UnregisterEvent` `0x009B9B20`, Base ctor `0x009B9C97`, Base dtor `0x009B9C4C`, vtable `0x00C89D64`.

| Offset | Original Field | Type | Default (`0x009BA203` / `0x009B9C97`) | Godot Property | Evidence |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `this+0x0C` (`[3]`) | `m_nEventType` | `int` | `6` (`-1` in `CGameEvent`) | `event_type: int = 6` | `0x009BA259`, `0x009B9CB2` |
| `this+0x10..0x24` (`+4`) | `m_strTargetName` | `std::string` | `a7` (`""` in `CGameEvent`) | `target_name: String` | `0x009BA260`, `0x009B9CC6` |
| `this+0xB8` (`+184`) | `m_wParamA` | `uint16` | `a3` | `param_a: int` (`u16`) | `0x009BA221`, `0x009BA354` |
| `this+0xBA` (`+186`) | `m_wParamB` | `uint16` | `a4` | `param_b: int` (`u16`) | `0x009BA22C`, `0x009BA354` |
| `this+0xBC` (`+188`) | `m_wParamC` | `uint16` | `a5` | `param_c: int` (`u16`) | `0x009BA23E`, `0x009BA354` |
| `this+0xBE` (`+190`) | `m_wParamD` | `uint16` | `a6` | `param_d: int` (`u16`) | `0x009BA252`, `0x009BA354` |

## Formulas and constants (with addresses)
1. **Constructor (`0x009BA203(this, a2, uint16 a3, uint16 a4, uint16 a5, uint16 a6, std::string a7)`):**
   - Calls `CGameEvent::CGameEvent(this)` (`0x009B9C97`), sets `event_type = 6`, copies `a3..a6` as 16-bit values (`this+184..+190`), copies `target_name = a7`, registers with event bus (`sub_9B9EFD(this, a2)`).
2. **Factory Parameter Reordering (`0x009BA27D(a1, struct *a2)`):**
   - Reads `v2 = *(u16*)(a2+12)`, `v3 = *(u16*)(a2+16)`, `v5 = *(u16*)(a2+20)`, `v6 = *(u16*)(a2+24)`, `v7 = *(string*)(a2+28)`.
   - Constructs `CBomberAttrEvent(a1, a3=v6, a4=v2, a5=v3, a6=v5, a7=v7)` (`0x009BA2DA`).
3. **FormatPayload (`0x009BA2F5` — vtable `+0x0C`):**
   - Formats `(param_a, param_b, param_c, param_d, target_name)` with format string at `dword_C89D88` (`0x009BA354`).

## Flow / state machine
- Constructed & auto-registered with event dispatcher (`0x009B9EFD`), formats payload via `0x009BA2F5`, unregisters on destruction (`0x009BA193` -> `0x009B9B20`).

## Enum mappings
- `event_type = 6` (`CGameEvent` subtype).

## Test vectors (source: code-evidence)
1. **Constructor & 16-bit Truncation (`0x009BA203`):**
   - `BomberAttrEvent.new(1, 2, 3, 4, "Dao")` -> `event_type == 6`, `param_a == 1`, `param_b == 2`, `param_c == 3`, `param_d == 4`, `target_name == "Dao"`.
   - Values wrapped via `u16` (`0x10005 -> 5`).

## Functions covered (address list)
- `0x009BA203` `CBomberAttrEvent::CBomberAttrEvent` (ctor), `0x009BA193` `~CBomberAttrEvent` (dtor)
- `0x009BA27D` `CreateBomberAttrEvent`, `0x009BA2F5` `FormatPayload` (`vftable+0x0C`)
- `0x009B9EFD` `RegisterEvent`, `0x009B9B20` `UnregisterEvent`, `0x009B9C97` `CGameEvent::CGameEvent`, `0x009B9C4C` `~CGameEvent`
- `0x00C89D64` `??_7CBomberAttrEvent@@6B@` (vtable)

## UNKNOWN
1. **UNKNOWN:** Exact format template string pointed to by `dword_C89D88` (`0x009BA354`) and semantic names of the 4 `uint16` fields `param_a..param_d`.
2. **R2 `view/` evaluation:** `No` `view/` adapter needed (pure event record).
