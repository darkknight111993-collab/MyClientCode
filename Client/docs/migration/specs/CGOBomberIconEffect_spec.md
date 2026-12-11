# `CGOBomberIconEffect`

## Behavior summary
`CGOBomberIconEffect` (`sizeof = 180` bytes / `0xB4` allocated at `0x0070FB4B`, primary vtable `0x00C33264`, secondary vtable `0x00C3325C`, RTTI `.?AVCGOBomberIconEffect@@` at `0x00CB9808` -> `CGameObject`) displays a floating status/reward icon sprite (`this[36]`, loaded from `icon_path` `this+38`, e.g., `"Game/Icon_BigReward"` at `0x0070FB86`) anchored above an owner `CGOBomber*` (`this[37]`).
It inherits `CGameObject::StepAnim` (`0x0058DF45`) and overrides `Draw` (`0x0058832B`) to render the loaded icon sprite at the owner's interpolated screen coordinates (`sub_58D66D(owner)` + camera offset) whenever both the owner and icon handle are valid.

## Class / state (`CGOBomberIconEffect` -> `GOBomberIconEffect` in `Client/sim/bomber/go_bomber_icon_effect.gd`)

Extends `GameObject` (`Client/sim/game_object.gd`).
Evidence: Constructor `0x0058BAEB`, Destructor `0x0058A712`, `Init` `0x00589A27`, `Draw` `0x0058832B`, vtable `0x00C33264`, caller `0x0070F7A3` (`0x0070FB4B..0x0070FBA6`).

| Offset | Original Field | Type | Default (`0x0058BAEB`) | Godot Property | Evidence |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `this+0x90` (`[36]`) | `m_pIconSprite` | `uint` / handle | `0` (`sub_A28C50` in `Init`) | `icon_loaded: bool` | `0x0058BB0B`, `0x00589A4B` |
| `this+0x94` (`[37]`) | `m_pOwnerBomber` | `CGOBomber*` | `a2` | `owner: GameObject` | `0x0058BB25`, `0x00588366` |
| `this+0x98..0xB3` (`+38`) | `m_strIconPath` | `std::string` | `a3` | `icon_path: String` | `0x0058BB2B`, `0x00589A2A` |

## Formulas and constants (with addresses)
1. **Constructor (`0x0058BAEB(this, owner, icon_path)`):**
   - Calls `CGameObject::CGameObject(this)` (`0x0058D298`), sets `icon_sprite = 0`, `owner = a2`, `icon_path = a3`.
2. **Init (`0x00589A27`):**
   ```c
   icon_sprite = LoadIconSprite(icon_path); // sub_A28C50 (0x589a46)
   if (icon_sprite) SetValid(this, 1);      // 0x589a53..5b
   return icon_sprite;
   ```
3. **Draw (`0x0058832B` — vtable `+0x1C`):**
   - Pushes stage camera offset (`sub_6E3D50`).
   - If `owner != null && owner.is_valid() && icon_sprite != 0`: reads interpolated owner pos `(ox, oy)` (`sub_58D66D` at `0x00588398`) and renders `icon_sprite` via `sub_A26F80(surface, ox, oy, icon_sprite, 0)` (`0x0058839D..AD` — zero pixel offset, frame `0`).
4. **StepAnim (`0x00C332B8` — vtable `+0x54`):**
   - Uses `CGameObject::StepAnim` (`0x0058DF45`) unchanged.

## Flow / state machine
- **Spawn (`0x0070FB86`):** Allocated (`0xB4` bytes), constructed with `(bomber, "Game/Icon_BigReward")`, `Init` loads sprite & sets `valid = true`.
- **Render (`0x0058832B`):** Draws at `(owner.interp_x, owner.interp_y)` while `owner` is valid and `icon_loaded == true`.

## Enum mappings
- None.

## Test vectors (source: code-evidence)
1. **Constructor & Init (`0x0058BAEB`, `0x00589A27`):**
   - `var ie = GOBomberIconEffect.new(owner, "Game/Icon_BigReward")` -> `ie.icon_path == "Game/Icon_BigReward"`, `ie.owner == owner`, `ie.icon_loaded == false`.
   - `ie.init_icon(true)` (simulating resolved sprite) -> `ie.icon_loaded == true`, `ie.is_valid == true`.
   - `ie.init_icon(false)` -> `ie.icon_loaded == false`, `ie.is_valid == false`.

## Functions covered (address list)
- `0x0058BAEB` `CGOBomberIconEffect::CGOBomberIconEffect` (ctor)
- `0x0058A712` `CGOBomberIconEffect::~CGOBomberIconEffect` (dtor)
- `0x00589A27` `CGOBomberIconEffect::Init`
- `0x0058832B` `CGOBomberIconEffect::Draw` (`vftable+0x1C`)
- `0x00C33264` `??_7CGOBomberIconEffect@@6B@` (vtable: `+0x54 = 0x0058DF45` `CGameObject::StepAnim`)
- Caller: `0x0070F7A3` (`0x0070FB4B..0x0070FBA6`)

## UNKNOWN
1. None — `sub_A26F80` call args (`(ox, oy, icon_sprite, 0)` at `0x0058839D..AD`) verified from disassembly.
2. **R2 `view/` evaluation:** `No` dedicated `view/` adapter required in `SPEC.md` §5 M3.
