# `CGOShip`

## Behavior summary
`CGOShip` (`sizeof = 276` bytes, primary vtable `0x00C3661C`, secondary vtable `0x00C36614`, RTTI `.?AVCGOShip@@` at `0x00CBA9D8` -> `CGameObject`) represents rideable mounts/vehicles (`SHIP_AIRSHIP=1..16`, `item_attr.ships[]`) mounted by a `CGOBomber*` (`this[66]`).
During `Init` (`0x005BC88E`), it resolves the ship template (`sub_5BC742` appends `"%02d"` when `ship_id == 16`), extracts `ship_id`, `variant`, 2+5 attribute slots from `item_attr` (`v4+108`, `v4+132`), enters idle state `7`, and if `ship_id == 16` (Shark) instantiates `CGOShipEffectSharkEatBomb` (`0x005BC14E`, subclass of `CGOShipEffect`).
During `StepAnim` (`0x005BCA63`), it synchronizes its animation state (`0..3` rotating, `4..7` walk/ride, `8..11` mount action, `12..15` shark eat) with the owner `CGOBomber`'s state (`4..7`, `8..11`, `39..42`) and updates its child `CGOShipEffect` (`this[68]`).

## Class / state (`CGOShip` -> `GOShip` in `Client/sim/entity/go_ship.gd`)

Extends `GameObject` (`Client/sim/game_object.gd`).
Evidence: Constructor `0x005BC4E0`, Destructor `0x005BC3F4`, Deleting dtor `0x005BC5D6`, `Init` `0x005BC88E`, `BuildTemplateName` `0x005BC742`, `Draw` `0x005BC330`, `StepAnim` `0x005BCA63`, `OnActionEnd` `0x005BC7C9`, `IsMounting` `0x005BC639` / `0x005BC676`, `IsSharkEating` `0x005BC717`, vtable `0x00C3661C`.

| Offset | Original Field | Type | Default (`0x005BC4E0`) | Godot Property | Evidence |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `this+0x90..0x98` (`+36`) | `m_nShipId` | obf `int` | `0` | `ship_id: int` | `0x005BC50F`, `0x005BC939` |
| `this+0x9C..0xA4` (`+39`) | `m_nVariant` | obf `int` | `0` | `variant: int` | `0x005BC51F`, `0x005BC947` |
| `this+0xA8..0xB0` (`+42`) | `m_bDoubleFlag` | obf `int` | `0` (`v4+96 == 2`) | `is_double_mode: bool` | `0x005BC52F`, `0x005BC96E` |
| `this+0xB4..0xCB` (`+45`) | `m_attrSpeed[2]` | obf `int[2]` | `[0, 0]` | `attr_speed: Array[int]` | `0x005BC54F`, `0x005BC979..A5` |
| `this+0xCC..0x107` (`+51`) | `m_attrStats[5]` | obf `int[5]` | `[0, 0, 0, 0, 0]` | `attr_stats: Array[int]` | `0x005BC565`, `0x005BC9AD..D7` |
| `this+0x108` (`[66]`) | `m_pOwnerBomber` | `CGOBomber*` | `a2` | `owner: GameObject` | `0x005BC57A`, `0x005BCA74` |
| `this+0x10C` (`[67]`) | `m_nPrevBomberState` | `int` | `-1` | `prev_bomber_state: int = -1` | `0x005BC571`, `0x005BCB4F` |
| `this+0x110` (`[68]`) | `m_pShipEffect` | `CGOShipEffect*` | `0` (Shark eat fx if id `16`) | `ship_effect: GOShipEffect` | `0x005BC580`, `0x005BCA45` |

## Formulas and constants (with addresses)
1. **Init (`0x005BC88E(this, int ship_item_id, int variant)`):**
   - Resolves `v4 = item_db[ship_item_id]` (`0x005BC8B4`), template string via `BuildTemplateName(ship_item_id, variant)` (`0x005BC742` — appends `"%02d"` if `ship_item_id == 16`).
   - Populates `ship_id`, `variant`, `is_double_mode`, `attr_speed[0..1]`, `attr_stats[0..4]`.
   - Sets `state = 7`, `anim_frame = 0`, `valid = true`, `prev_bomber_state = -1`.
   - If `ship_id == 16`: creates `CGOShipEffectSharkEatBomb(this)` (`0x005BC14E`, `0x94` bytes) with `valid = false`.
2. **Predicates (`0x005BC639`, `0x005BC676`, `0x005BC717`):**
   - `IsSpecialMountAnim` (`0x005BC639`): `ship_id in {10, 11}` and `state in {8, 9, 10, 11}`.
   - `IsMountAnim` (`0x005BC676`): `ship_id in {12, 14, 15, 16}` and `state in {8, 9, 10, 11}`.
   - `IsSharkEatAnim` (`0x005BC717`): `ship_id == 16` and `state in {12, 13, 14, 15}`.
3. **Owner State Sync in `StepAnim` (`0x005BCA63`):**
   - Updates child `ship_effect` (`this[68]`) if valid (`0x005BCA86..97`).
   - Let `base_dir = owner.GetMountDir()` (`vtable+248`, `0..3`):
   - **Mount / SharkEat branches (`0x005BCA9C..0x005BCAE7`):**
     - If `IsSpecialMountAnim || IsMountAnim`: runs `v10 = CGameObject::StepAnim(this)` (`sub_58DF45`) **BEFORE** calling `SetState(base_dir + 8)` (`vtable+96` = `sub_58D416`, sets `state` without resetting frame/counter).
     - Else if `IsSharkEatAnim`: runs `v10 = CGameObject::StepAnim(this)` **BEFORE** calling `SetState(base_dir + 12)` (`vtable+96` = `sub_58D416`).
     - In both branches: if `v10 != 2` (`ANIM_END`), returns `v10` immediately (`0x005BCAE0`); if `v10 == 2`, calls `OnActionEnd()` (`0x005BC7C9`) and **falls through to `LABEL_12`** (`0x005BCAEC` owner state sync, returning `0`).
   - **Owner State Sync (`LABEL_12`, `0x005BCAEC..0x005BCBB0`):**
     - Reads `bomber_state = owner.GetState()`, `v13 = owner.GetAnimFrame()` (`sub_58D534` at `0x005BCB0A`), `v17 = owner.GetAnimCounter()` (`sub_58D507` on `this + 0x40` at `0x005BCB11`):
     - `39 <= bomber_state <= 42`: sets `SetStateAndReset((v13 + bomber_state - 35) % 4)` (`0x005BCB32`), `SetAnimFrame(0)` (`sub_58D517(this, 0)` at `0x005BCB37`), copies `SetAnimCounter(v17)` (`sub_58D4EA` on `this + 0x40` at `0x005BCB9E`), and returns `0`.
     - `8 <= bomber_state <= 11`: if `prev_bomber_state == bomber_state` calls `CGameObject::StepAnim(this)` (`0x005BCB6C`); else sets `prev_bomber_state = bomber_state` and `SetStateAndReset(base_dir + 4)` (`0x005BCB65`); in both cases returns `0` immediately (`0x005BCB68`) **WITHOUT** copying `anim_counter`.
     - `4 <= bomber_state <= 7`: sets `SetStateAndReset(base_dir)` (`0x005BCB8E`), `SetAnimFrame(v13)` (`0x005BCB94`), copies `SetAnimCounter(v17)` (`sub_58D4EA` on `this + 0x40` at `0x005BCB9E`), and returns `0`.
     - Otherwise: sets `SetStateAndReset(7)` (`0x005BCBAB`) and returns `0` immediately **WITHOUT** copying `anim_counter`.
4. **OnActionEnd (`0x005BC7C9`):**
   - When `ship_id == 16`, computes target variant `v3 = (owner_tier == 0) ? 0 : (owner_tier >= 3 ? 2 : 1)` (`0x005BC7F1..816`), reloads `"%s%02d"` template preserving `state` and `frame`, and resets `prev_bomber_state = -1`.

## Flow / state machine
- **Idle (`state = 7`) <-> Walking/Riding (`4..7` -> `base_dir`) <-> Action (`8..11` -> `base_dir + 4`) <-> Spin (`39..42` -> `0..3`) <-> Mount/SharkEat (`8..15` -> `OnActionEnd` -> reset).**

## Enum mappings
- `AssetEnums.EShipId` (`SHIP_AIRSHIP=1..16`).

## Test vectors (source: code-evidence)
1. **Default Constructor (`0x005BC4E0`):**
   - `GOShip.new(owner)` -> `prev_bomber_state == -1`, `ship_id == 0`, `ship_effect == null`.
2. **State Mapping & `anim_counter` (`0x005BCA63`):**
   - `owner.state = 5` (`4..7`), `base_dir = 2`, `owner.anim_frame = 3`, `owner.anim_counter = 4` -> `ship.state == 2`, `ship.anim_frame == 3`, `ship.anim_counter == 4`, returns `0`.
   - `owner.state = 40` (`39..42`), `owner.anim_frame = 1`, `owner.anim_counter = 2` -> `(1 + 40 - 35) % 4 = 2` -> `ship.state == 2`, `ship.anim_frame == 0`, `ship.anim_counter == 2`, returns `0`.
   - `owner.state = 9` (`8..11`), `owner.anim_counter = 6`, `ship.anim_counter = 1`: returns `0` without copying `owner.anim_counter` (`ship.anim_counter` stays `1` on state transition).
   - `owner.state = 0` -> `ship.state == 7`, returns `0` without copying `owner.anim_counter`.
   - `IsSharkEatAnim` (`ship_id == 16, state == 12`) when `CGameObject::StepAnim` returns `2` (`ANIM_END`): runs `OnActionEnd()`, falls through to `LABEL_12` owner state sync (`owner.state = 5, base_dir = 1` -> `ship.state == 1`), and returns `0`.

## Functions covered (address list)
- `0x005BC4E0` `CGOShip::CGOShip` (ctor), `0x005BC3F4` `~CGOShip` (dtor), `0x005BC5D6` deleting dtor
- `0x005BC88E` `Init`, `0x005BC742` `BuildTemplateName`, `0x005BC330` `Draw` (`vftable+0x1C`), `0x005BCA63` `StepAnim` (`vftable+0x54`)
- `0x005BC639` `IsSpecialMountAnim`, `0x005BC676` `IsMountAnim`, `0x005BC717` `IsSharkEatAnim`, `0x005BC7C9` `OnActionEnd`
- `0x00C3661C` `??_7CGOShip@@6B@` (vtable)

## UNKNOWN
1. None for M2 `sim/` scope.
2. **R2 `view/` evaluation:** `No` dedicated `view/` adapter required in `SPEC.md` §5 M2.
