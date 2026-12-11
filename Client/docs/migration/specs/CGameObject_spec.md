# `CGameObject`

## Behavior summary
`CGameObject` (`sizeof = 0x90` / 144 bytes) is the base world/scene entity for bombers, bombs, tiles, ships, monsters, pets, items, and effects.
It stores:
- Grid/pixel coordinates (`m_nX`, `m_nY`) and previous-tick coordinates (`m_nLastUpdateX`, `m_nLastUpdateY`) for 30 ms sub-tick linear interpolation.
- Animation/lifecycle state (`m_nState`, `m_nIndex`, `m_nCounter`, `m_fValid`, `m_nDoNotRepeatFlag`).
- A weak/shared reference to a `CGameObjectTemplate` (`m_pTemplate`, resolved by `(name, id)` from `CGameObjectTemplateLib` / `ObjectTable`) to which rendering, frame advancement, and template queries are delegated.

In the original binary, all 10 `int32` fields are wrapped in a 12-byte XOR-obfuscated anti-cheat container (`SecureInt`, ctor `0x004419FE`, set `0x00413F32`, get `0x00414543`). In Godot (`Client/sim/game_object.gd`), these map directly to plain `int` fields (preserving 32-bit signed behavior where applicable), without anti-cheat obfuscation.

## Class / state (`CGameObject` -> `GameObject` in `Client/sim/game_object.gd`)

Evidence: Constructor `0x0058D298` (`sub_58D298`), Destructor `0x0058D1C9` (`sub_58D1C9`), Debug dump `0x0058DF92` (`sub_58DF92`).

| Offset | Original Field | Type | Default (`0x0058D298`) | Godot Property | Evidence |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `this+0x00` | `m_vftable` (`CObject`) | `void**` | `0x00C1118C` | *(implicit)* | `0x0058D2C3` |
| `this+0x08` | `m_vftable_effect` (`IEffectRegister`) | `void**` | `0x00C11180` | *(implicit)* | `0x0058D2C9` |
| `this+0x10` | `m_nDoNotRepeatFlag` | `SecureInt` (`int32`) | `0` | `do_not_repeat_flag: int` | `0x0058D2D0`, `0x0058DFB9` |
| `this+0x1C` | `m_fValid` | `SecureInt` (`int32`/`bool`) | `0` | `is_valid: bool` (or `int`) | `0x0058D2DD`, `0x0058DFDD` |
| `this+0x28` | `m_nState` | `SecureInt` (`int32`) | `0` | `state: int` | `0x0058D2EA`, `0x0058E001` |
| `this+0x34` | `m_nIndex` | `SecureInt` (`int32`) | `0` | `anim_index: int` | `0x0058D2F7`, `0x0058E025` |
| `this+0x40` | `m_nCounter` | `SecureInt` (`int32`) | `0` | `anim_counter: int` | `0x0058D304`, `0x0058E049` |
| `this+0x4C` | `m_nX` | `SecureInt` (`int32`) | `-1` | `pos_x: int` | `0x0058D312`, `0x0058E06D` |
| `this+0x58` | `m_nY` | `SecureInt` (`int32`) | `-1` | `pos_y: int` | `0x0058D320`, `0x0058E091` |
| `this+0x64` | `m_field_0x64` | `SecureInt` (`int32`) | `0` | `UNKNOWN` | `0x0058D32D` (not in `sub_58DF92`) |
| `this+0x70` | `m_nLastUpdateX` | `SecureInt` (`int32`) | `0` | `last_update_x: int` | `0x0058D33F`, `0x0058E0B5` |
| `this+0x7C` | `m_nLastUpdateY` | `SecureInt` (`int32`) | `0` | `last_update_y: int` | `0x0058D34C`, `0x0058E0D9` |
| `this+0x88` | `m_pTemplate` | `weak_ptr` (8 bytes) | `0, 0` | `template_name: String` / `template_id: int` | `0x0058D35B..60`, `0x0058D36F`, `0x0058D76E` |

## Formulas and constants (with addresses)
1. **Default Position Sentinel (`0x0058D298`):**
   - `m_nX = -1`, `m_nY = -1` (`sub_4419FE(this + 19, -1)` at `0x0058D312`, `sub_4419FE(this + 22, -1)` at `0x0058D320`).
2. **Interpolation Sentinel & Formula (`0x0058D66D`, called by `vftable+0x80` `0x0058D710`):**
   ```c
   if (m_nLastUpdateX == 0x80000000) // INT32_MIN (-2147483648)
       *out_x = m_nX;
   else
       *out_x = m_nLastUpdateX + dword_EA7058 * (m_nX - m_nLastUpdateX) / 30;
   ```
   - Same formula for `out_y` using `m_nLastUpdateY` and `m_nY` (`0x0058D6CD..0x0058D709`).
   - Uses C signed 32-bit integer division (`/` truncates toward zero) with denominator `30` (ms per tick) and global elapsed sub-tick `dword_EA7058`.
3. **State Switch Rules:**
   - `sub_58D3E9` (`0x0058D3E9`, `vftable+0x5C`): sets `m_nState = a2`, and resets `m_nIndex = 0`, `m_nCounter = 0`.
   - `sub_58D416` (`0x0058D416`, `vftable+0x60`): sets `m_nState = a2` **without** resetting `m_nIndex` or `m_nCounter`.
4. **Valid Flag Reset (`0x0058D3BA`, `vftable+0x0C`):**
   - Sets `m_fValid = a2`, and resets `m_nLastUpdateX = 0`, `m_nLastUpdateY = 0`.
5. **Animation Frame Advancement (`0x0058DF45` -> `0x005C3175`):**
   Given current `state` (`states[state]`) and `frames = state.frames`:
   - If `!has_template`: return `-1`.
   - If `state < 0` or `state >= len(states)` or `anim_index < 0` or `anim_index >= len(frames)`: return `0`.
   - `frame_delay = frames[anim_index].delay` (`*(v7 + 4)` in `0x005C3208`).
   - If `frame_delay == -1` (static/infinite frame): `anim_counter += 1`, return `1`.
   - `anim_counter += 1`; if `anim_counter < frame_delay`: return `5`.
   - Else: `anim_counter = 0`; `anim_index += 1`.
   - If `anim_index < len(frames)`: return `4`.
   - Else if `do_not_repeat_flag != 0`: `anim_index = len(frames) - 1`, return `3` (clamped at last frame).
   - Else: `anim_index = 0`, return `2` (looped).

## Flow / state machine
- **Construction (`0x0058D298`):** Sets `m_nX = -1`, `m_nY = -1`, all other `SecureInt` fields `= 0`, `m_pTemplate = null`.
- **Template Binding (`0x0058D9BA`, `vftable+0x14`):** Calls `CGameObjectTemplateLib::Find(a2, a3)` (`sub_5C8694`), stores template handle via `vftable+0x10` (`0x0058D36F`), returns `has_template()` (`0x0058D76E`).
- **Tick / Interpolation Lifecycle:**
  1. Before logic step: `sync_last_update_pos()` (`0x0058D5EC`) copies `m_nLastUpdateX = m_nX`, `m_nLastUpdateY = m_nY`.
  2. Logic step updates `m_nX`, `m_nY` via `set_pos(x, y)` (`0x0058D42B`).
  3. Render step queries `get_interpolated_pos(elapsed_ms)` (`0x0058D66D`). If `m_nLastUpdateX == -2147483648` (`0x80000000`), snapping occurs (no interpolation).

## Enum mappings
- `EObjectCategory` (`AssetEnums.EObjectCategory` in `Client/data/enums/asset_enums.gd`): used when binding/grouping `ObjectTable` templates (`OBJ_CHARACTER=0` .. `OBJ_EFFECT=7`).
- No `ESwitch_*` enums require promotion for `CGameObject`.

## Test vectors (source: code-evidence)
1. **Default Constructor (`0x0058D298`):**
   - Input: `GameObject.new()`
   - Expected: `pos_x == -1`, `pos_y == -1`, `state == 0`, `anim_index == 0`, `anim_counter == 0`, `last_update_x == 0`, `last_update_y == 0`, `is_valid == false` (`0`), `do_not_repeat_flag == 0`.
2. **State Change With vs. Without Reset (`0x0058D3E9` vs `0x0058D416`):**
   - Input: `anim_index = 3`, `anim_counter = 12`; call `set_state(2)` (`0x0058D416`) -> `state == 2`, `anim_index == 3`, `anim_counter == 12`.
   - Input: then call `set_state_and_reset(4)` (`0x0058D3E9`) -> `state == 4`, `anim_index == 0`, `anim_counter == 0`.
3. **SetPos & SyncLastUpdatePos (`0x0058D42B`, `0x0058D5EC`):**
   - Input: `set_pos(160, 239)` -> `get_pos() == Vector2i(160, 239)`.
   - Input: `sync_last_update_pos()` -> `last_update_x == 160`, `last_update_y == 239`.
4. **Interpolated Position (`0x0058D66D`):**
   - Input: `last_update_x = 100, pos_x = 140, elapsed_ms = 15` -> `100 + 15 * (140 - 100) / 30 == 120`.
   - Input: `last_update_x = 100, pos_x = 135, elapsed_ms = 10` -> `100 + int(10 * 35 / 30) == 111` (integer truncation toward zero).
   - Input (sentinel): `last_update_x = -2147483648` (`0x80000000`), `pos_x = 200, elapsed_ms = 15` -> `200` (snaps directly to `pos_x`).
5. **SetValid Reset (`0x0058D3BA`):**
   - Input: `last_update_x = 160, last_update_y = 239`; call `set_valid(true)` -> `is_valid == true`, `last_update_x == 0`, `last_update_y == 0`.
6. **Animation Frame Step (`0x0058DF45` -> `0x005C3175`):**
   - Input: no template -> `step_anim() == -1`.
   - Input: 2 frames with `delays = [2, 2]`, `do_not_repeat_flag = 0`:
     - Call 1: `anim_counter == 1, anim_index == 0`, returns `5`.
     - Call 2: `anim_counter == 0, anim_index == 1`, returns `4`.
     - Call 3: `anim_counter == 1, anim_index == 1`, returns `5`.
     - Call 4: `anim_counter == 0, anim_index == 0`, returns `2` (looped).
   - Input: same 2 frames with `do_not_repeat_flag = 1`, at `anim_index = 1, anim_counter = 1`:
     - Call: `anim_counter == 0, anim_index == 1`, returns `3` (clamped at last frame).
   - Input: frame with `delay == -1`: returns `1`.

## Functions covered (address list)
- `0x0058D298` `CGameObject::CGameObject` (ctor)
- `0x0058D1C9` `CGameObject::~CGameObject` (dtor)
- `0x00419E08` `CGameObject::operator=` / copy-ctor
- `0x0058D3BA` `CGameObject::SetValid` (`vftable+0x0C`)
- `0x0058D36F` `CGameObject::BindTemplateHandle` (`vftable+0x10`)
- `0x0058D9BA` `CGameObject::SetTemplate` (`vftable+0x14`)
- `0x0058DF45` / `0x005C3175` `CGameObject::StepAnim` (`vftable+0x54` -> `CGameObjectTemplate::StepAnim`)
- `0x0058D48C` `GetDoNotRepeatFlag`, `0x0058D4E2` `IncCounter`, `0x0058D4EA` `SetCounter`, `0x0058D50F` `IncIndex`, `0x0058D517` `SetIndex`, `0x0058D534` `GetIndex`
- `0x0058D53C` `CGameObject::GetState` (`vftable+0x58`)
- `0x0058D3E9` `CGameObject::SetStateAndReset` (`vftable+0x5C`)
- `0x0058D416` `CGameObject::SetState` (`vftable+0x60`)
- `0x0058D1B7` / `0x0058D42B` `CGameObject::SetPos` (`vftable+0x64` / `vftable+0x68`)
- `0x0058D544` / `0x0058D5DA` `CGameObject::GetPos` (`vftable+0x6C`)
- `0x0058D56D` `CGameObject::GetX`, `0x0058D575` `CGameObject::GetY`
- `0x0058D5EC` `CGameObject::SyncLastUpdatePos` (`vftable+0x70`)
- `0x0058D60F` `CGameObject::SyncIndexFromCounter` (`vftable+0x74`)
- `0x0058D470` `CGameObject::ResetLastUpdateX` (`vftable+0x78`), `0x0058D47E` `CGameObject::ResetLastUpdateY` (`vftable+0x7C`)
- `0x0058D66D` / `0x0058D710` `CGameObject::GetInterpolatedPos` (`vftable+0x80`)
- `0x0058D76E` `CGameObject::HasTemplate`, `0x0058D719` `CGameObject::GetTemplate`
- `0x0058DF92` `CGameObject::DebugDump` (`vftable+0x04`)
- `0x005C332E` / `0x005C3485` / `0x005C3534` / `0x005C35FA` `CGameObjectTemplate` render/hit-test helpers (`0x00C378D4`)

## UNKNOWN
1. `this+0x64` (`m_field_0x64`, `SecureInt` initialized to `0` at `0x0058D32D`, copied at `0x00419EC1`, destroyed at `0x0058D23A`): confirmed via IDA `search_text("+64h]", 0x0058D000..0x0058E100)` and `??_7CGameObject@@6B@` (`0x00C1118C`) that it is unreferenced by any base `CGameObject` method and omitted from `DebugDump` (`0x0058DF92`). Re-check in **M3** (`CGOBomber`) / **M4** (`CGOBomb`) for subclass access at `this+25`; non-blocking for base `GameObject`.
2. *(Resolved)* `CGameObjectTemplate` (`0x00C378D4` / `0x00C37ECC`): `+0x14` (`0x005C3175`) is `StepAnim`, `+0x18`/`+0x1C`/`+0x30` (`0x005C35FA`, `0x005C332E`, `0x005C3485`) are template draw/render calls using `GetInterpolatedPos` (`0x0058D66D`), and `+0x40` (`0x005C3534`) is bounding/hit-test at interpolated pos.
3. *(Resolved)* `0x004409CA`: `disasm` confirms `<no function>` (`retn 4` tail of an unrelated `sub_4409xx` in `ca_unpacked.exe.i64`); it was an unpinned-build note artifact in `ca_class_registry_traced.json`. Actual template/state methods are `0x0058D9BA`, `0x0058D3E9`, and `0x0058D416`.
