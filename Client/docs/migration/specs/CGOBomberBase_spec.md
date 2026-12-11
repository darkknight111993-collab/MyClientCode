# `CGOBomberBase`

## Behavior summary
`CGOBomberBase` (primary vtable `0x00C33CBC`, secondary vtable `0x00C33CB4`, RTTI `.?AVCGOBomberBase@@` -> `CGOAvatar` -> `CGameObject`) is the visual/animation avatar base class for all bomber entities (`CGOBomber`, `CGOGameBomber`, `CGOAIBattleBomber`, `CGOSquareBomber`).
Wait: in the binary, `CGOBomberBase` inherits from **`CGOAvatar`** (`0x0058EC45`, which itself inherits `CGameObject` `0x0058D298`), NOT an inferred `CGOCharacter` class. `CGOAvatar` holds `13` avatar layer/decorator slots (`2x 13 obf_int` arrays at `this+168`, `this+324` and `2x 13 std::string` arrays at `this+480`, `this+844`, cleared in `0x0058EBA9`) plus 2 extra `std::string` fields at `this+1208` and `this+1236`.
`CGOBomberBase` overrides/exposes grid-alignment helper `sub_592D0A` (`0x00592D0A`) and deleting destructor `0x00595A3A`, while its vtable `Draw` (`+0x1C` = `0x0058DA94`) and `StepAnim` (`+0x54` = `0x0058DF45`) delegate directly to `CGameObject`.

## Class / state (`CGOBomberBase` -> `GOBomberBase` in `Client/sim/bomber/go_bomber_base.gd`)

Extends `GameObject` (`Client/sim/game_object.gd`, folding `CGOAvatar` layer arrays or delegating if `GOCharacter` is empty/pass-through).
Evidence: Constructor `0x00592A2B`, `CGOAvatar` ctor `0x0058EC45`, `CGOAvatar` reset `0x0058EBA9`, deleting dtor `0x00595A3A`, vtable `0x00C33CBC`.

| Offset | Original Field | Type | Default (`0x0058EC45` / `0x00592A2B`) | Godot Property | Evidence |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `this+0x00..0x8F` | `CGameObject` base | `CGameObject` | `sub_58D298(this)` | *(inherited `GameObject`)* | `0x0058EC45` |
| `this+0x90` (`+144`) | `m_nAvatarUnk0` | `int` | `-1` | `avatar_slot_state: int = -1` | `0x0058EC45` |
| `this+0x9C` (`+156`) | `m_nAvatarUnk1` | `int` | `-1` | `avatar_mode_state: int = -1` | `0x0058EC45` |
| `this+0xA8..0x1E0` | `m_avatarIntsA[13]`, `m_avatarIntsB[13]` | `obf_int[13]` x2 (`12B` stride) | `0` (`sub_4676C7(..., 0x9C, 0)`) | `avatar_layer_ids: Array[int]`, `avatar_layer_flags: Array[int]` | `0x0058EC45`, `0x0058EBA9` (`0x0058EC1D..40`) |
| `this+0x1E0..0x4D4` | `m_avatarNamesA[13]`, `m_avatarNamesB[13]` | `std::string[13]` x2 (`28B` stride) | `""` (`*v7 = 0`) | `avatar_layer_paths: Array[String]`, `avatar_layer_anims: Array[String]` | `0x0058EBA9` (`0x0058EBE1..FD`) |
| `this+0x4B8..0x4EE` (`+302`, `+309`) | `m_strAvatarA`, `m_strAvatarB` | `std::string` x2 | `""` | `avatar_prefix: String`, `avatar_variant: String` | `0x0058EBA9` (`0x0058EBB1..D8`) |

## Formulas and constants (with addresses)
1. **Grid Alignment Check (`sub_592D0A` at `0x00592D0A`):**
   ```c
   BOOL __thiscall IsAlignedToMoveAxis(void *this, int dir) {
     if (dir == 1 || dir == 3) // vertical move -> check Y alignment (bottom-edge = pos_y - 39)
       return ((GetPosY(this) - 39) % 40) == 0; // 0x592d1e..26
     if (dir == 0 || dir == 2) // horizontal move -> check X alignment (left-edge = pos_x)
       return (GetPosX(this) % 40) == 0;       // 0x592d28..3e
     return 0;
   }
   ```
   *(Confirms bomber tile hitbox coordinate convention: X is left edge `col * 40`, Y is bottom edge `row * 40 + 39`, matching `CGOBomber` `sub_594B68` and `sub_59DA6F`.)*
2. **Vtable Slots (`0x00C33CBC`):**
   - `+0x00`: `0x00595A3A` deleting dtor (`sub_58E548` + `sub_A678B0`)
   - `+0x1C`: `0x0058DA94` (`CGameObject::Draw`)
   - `+0x54`: `0x0058DF45` (`CGameObject::StepAnim`)

## Flow / state machine
- **Init / Reset (`0x0058EC45` -> `0x0058EBA9` -> `0x00592A2B`):**
  - Calls `CGameObject` ctor (`0x0058D298`), constructs `13`-slot avatar int/string tables (`sub_58E973` + clears strings/ints in `0x0058EBA9`), sets `CGOBomberBase` vtables (`0x00C33CBC`, `0x00C33CB4`).
- **Child Frame Helper (`0x00592B07`):**
  - Small `CGameObject` sub-object wrapper (`vtable 0x00C33D54`) used at `CGOBomber+9348`, `+9492`, `+9636` for layered bomber overlays.

## Enum mappings
- `GameplayEnums.EDirection` (`0`=LEFT, `1`=UP, `2`=RIGHT, `3`=DOWN — deduced via `a2 % 2` in `0x00592D0A` & `dword_C7B88C/90` in `0x0059D894`).

## Test vectors (source: code-evidence)
1. **Axis Alignment (`0x00592D0A`):**
   - `pos = (80, 159)`, `dir = 0` (horizontal): `80 % 40 == 0` -> `true`.
   - `pos = (80, 159)`, `dir = 1` (vertical): `(159 - 39) % 40 = 120 % 40 == 0` -> `true`.
   - `pos = (85, 159)`, `dir = 0`: `85 % 40 == 5 != 0` -> `false`.
   - `pos = (80, 159)`, `dir = 4`: invalid direction -> `false`.
2. **Avatar Slot Initialization (`0x0058EBA9`):**
   - After `GOBomberBase.new()`, `avatar_layer_ids.size() == 13`, all `0`, and `avatar_layer_paths.size() == 13`, all `""`.

## Functions covered (address list)
- `0x00592A2B` `CGOBomberBase::CGOBomberBase` (ctor), `0x00595A3A` `~CGOBomberBase` (deleting dtor)
- `0x0058EC45` `CGOAvatar::CGOAvatar` (base ctor), `0x0058EBA9` `CGOAvatar::ResetLayers`
- `0x00592D0A` `CGOBomberBase::IsAlignedToMoveAxis`
- `0x00592B07` sub-object overlay ctor (`off_C33D54`)
- `0x00C33CBC` `??_7CGOBomberBase@@6B@` (vtable)

## UNKNOWN
1. **UNKNOWN:** Exact purpose of each of the `13` avatar decorator slots (`+0xA8..+0x4D4`, `CGOCharDecorator` binding in `sub_58E973`/`sub_58E548`) — deferred until character cosmetic/shop UI porting.
2. **R2 `view/` evaluation (`view/bomber/go_bomber_view.gd`):** **YES — `view/bomber/go_bomber_view.gd` SHOULD exist (or extend `GameObjectView`)** when rendering animated multi-layer bombers (`CGOBomberBase` avatar layers + `CGOBomber::Draw` `0x005A700B` shield/aura/blink/couple-icon overlays + `CGOSquareBomber::Draw` `0x008653AA` chat bubble). Wait: for headless M3 `sim/` tests, zero `view/` dependency is allowed in `sim/bomber/*.gd`; `/godot-adapter` can place only pure visual rendering (sprite layers, blink modulate, chat bubble) in `Client/view/bomber/go_bomber_view.gd`.
