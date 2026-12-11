# `CGOPet`

## Behavior summary
`CGOPet` (`sizeof >= 924` bytes, primary vtable `0x00C363FC`, secondary vtable `0x00C363F0`, RTTI `.?AVCGOPet@@` at `0x00CBA848` -> `CGameObject` + `boost::enable_shared_from_this<CGOPet>`) is the player companion pet entity spawned in stage/shop/lobby setups (`0x0052404D`, `0x006509E8`, `0x006F8479`).
It owns 3 child `CGameObject` layers (`this+244`, `+388`, `+532`), an owner/AI state adapter (`this[53]`/`this+676`), a pet stat/controller pointer (`this[57]` created via `sub_95191B` in `BindMap` `0x005BB5C5`), a passable-tile concealment check (`sub_5B9B01`), alpha fade-in/out in states `13`/`14` (`Draw` `0x005BA45F`), and an AI/owner-driven state machine in `StepAnim` (`0x005BC0AF` -> `sub_5BABB4` + `sub_5BBEA2`).

## Class / state (`CGOPet` -> `GOPet` in `Client/sim/entity/go_pet.gd`)

Extends `GameObject` (`Client/sim/game_object.gd`).
Evidence: Constructor `0x005BB471`, Destructor `0x005BAA22`, `BindMap` `0x005BB5C5`, `Draw` `0x005BA45F`, `StepAnim` `0x005BC0AF`, `UpdateController` `0x005BABB4`, `UpdateAnimationStates` `0x005BBEA2`, `IsHiddenByPassableTile` `0x005B9B01`, vtable `0x00C363FC`.

| Offset | Original Field | Type | Default (`0x005BB471`) | Godot Property | Evidence |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `this+0x90` (`[36]`) | `m_nPetId` | `int` | `0` | `pet_id: int` | `0x005BB492` |
| `this+0x94` (`[37]`) | `m_nPetFlags` | `int` | `0` | `pet_flags: int` | `0x005BB497` |
| `this+0xC8` (`[50]`) | `m_pOwnerBomber` | `CGOBomber*` | `0` | `owner: GameObject` | `0x005BB4BF`, `0x005BA4D2` |
| `this+0xCC` (`[51]`) | `m_pStage` | `void*` | `0` | *(stage ref)* | `0x005BB4C4` |
| `this+0xD0` (`[52]`) | `m_pMap` | `CMap*` | `0` (`a2` in `BindMap`) | *(map ref)* | `0x005BB4D1`, `0x005BB5D6` |
| `this+0xD4` (`[53]`) | `m_pBehaviorProxy` | `IPetBehaviorProxy*` | `0` | `behavior_proxy` (`vtable+4/+8/+12`) | `0x005BB4D7`, `0x005BABBC`, `0x005BAC49`, `0x005BAC0B` |
| `this+0xDC` (`[55]`) | `m_nJumpTargetCol` | `int` | `0` | `jump_target_col: int` | `0x005BB4E9`, `0x005BAC0B`, `0x005B9964` |
| `this+0xE0` (`[56]`) | `m_nJumpTargetRow` | `int` | `0` | `jump_target_row: int` | `0x005BB4EF`, `0x005BC038`, `0x005B994E` |
| `this+0xE4` (`[57]`) | `m_spAiCtrl` | `shared_ptr<CMovable>` | `0` (`sub_95191B` in `BindMap`) | *(movement controller)* | `0x005BB612`, `0x005BA356`, `0x005BA0D6` |
| `this+0xEC` (`[59]`) | `m_spPermMask` | `shared_ptr<int[4]>` | `[1,1,1,1]` | `perm_mask: Array[int]` | `0x005BB59A..A3`, `0x005BA06F..C7` |
| `this+0xF4..0x2A3` (`+97` = `+0x184`) | `m_subLayers[3]` | `CGameObject[3]` (`+97` = `sub_layer_1`) | default ctors | `sub_layer_1` (`this+0x184`) | `0x005BB519..37`, `0x005BA09B`, `0x005B9E30`, `0x005B9ECA` |
| `this+0x37C` (`[223]`) | `m_bFadeHidePending` | `int` (`bool`) | `0` | `fade_hide_pending: int` | `0x005BB560`, `0x005BA03C`, `0x005BC007` |
| `this+0x380` (`[224]`) | `m_nSkillCooldownA` | `int` | `0` (set `20` in `0x005BA07E`, dec in `Step`) | `cooldown_a: int` | `0x005BB566`, `0x005BA07E`, `0x005BBEC0` |
| `this+0x384` (`[225]`) | `m_nSkillCooldownB` | `int` | `0` (set `20` in `0x005BA04E`, dec in `Step`) | `cooldown_b: int` | `0x005BB56C`, `0x005BA04E`, `0x005BBED1` |
| `this+0x388` (`[226]`) | `m_bActiveToggle` | `int` | `1` | `active_toggle: bool = true` | `0x005BB572` |
| `this+0x38C..` (`+227`) | `m_nOwnerSlot` | obf `int` | `-1` | `owner_slot: int = -1` | `0x005BB578` |
| `this+0x398` (`[230]`) | `m_bPlaySpawnSfx` | `int` | `0` (SFX `294` on state `0`) | `play_spawn_sfx: bool` | `0x005BB583`, `0x005BC08E` |

## Formulas and constants (with addresses)
1. **Alpha Fade in `Draw` (`0x005BA498..0x005BA4D0`):**
   - Default `alpha = 255`.
   - If `state == 13` (disappear/fade-out): `alpha = clamp((255 - 50 * anim_frame) / 2 + 122, 0, 255)`.
   - If `state == 14` (appear/fade-in): `alpha = clamp((50 * anim_frame) / 2 + 122, 0, 255)`.
   - If owner bomber (`this[50]`) exists (`0x005BA4DA`):
     - If `owner.vtable+36() == 0` (`0x005BA4DE`): returns early (pet not drawn).
     - Else if `owner.vtable+44() != 0 || owner.vtable+48() != 0` (`0x005BA500`, cloaked or ghosted):
       - If `sub_4C6C6F(this + 152) != 0 || owner.vtable+48() != 0` (`0x005BA52B`): caps `if (alpha >= 128) alpha = 128` (`0x005BA53E..40`).
       - Else (`owner.vtable+44() != 0` and `!sub_4C6C6F && !owner.vtable+48()`): sets `alpha = 8` (`0x005BA534`).
     - Else: calls `sub_8DE246(dword_E60928)` (`0x005BA50D`).
2. **Passable-Tile Concealment (`0x005B9B01`):**
   - Checks `CGOTilePassable*` at two pet footprint cells (`sub_5B9994`, `sub_5B99BB`): if either passable tile is valid and its `tpl+19 == 0`, returns `true` (suppresses `Draw`).
3. **State Transitions & Cooldowns in `UpdateAnimationStates` (`0x005BBEA2`):**
   - **Owner Guard (`0x005BBEAB`):** Entire function executes ONLY when `owner != null` (`this[50] != 0`).
   - **Single-Cooldown Decrement (`0x005BBEB7..D1`):** Uses `else if` so at most ONE cooldown decrements per tick:
     `if (sub_5B9BA1(this)) --cooldown_a; else if (sub_5B9BAD(this)) --cooldown_b;`.
   - State `1` + `ANIM_END (2)`: sets `valid = false` (`0x005BC055`).
   - States `5..8` + `ANIM_END (2)`: returns to `state = 2` (`0x005BC012`).
   - State `13` + `ANIM_END (2)`: teleports (`0x005BC038`) and transitions to `state = 14` (`0x005BC03F`).
   - State `14` + `ANIM_END (2)`: returns to `state = 2` (`0x005BC00D..12`).
   - State `0` (`0x005BC069..A6`):
     - When `!sub_4C6C6B(this + 152) && play_spawn_sfx != 0`: if `!owner.vtable+32()`, plays SFX `294` (`0x005BC08E`), and clears `play_spawn_sfx = 0` (`0x005BC093`) **regardless of `anim_res == 2`**.
     - Separately, if `anim_res == 2` (`0x005BC09E`), transitions to `state = 8` (`0x005BC0A6`).
4. **`UpdateController` (`0x005BABB4`) & Movement/State Helpers:**
   - **Behavior Proxy (`this[53]` at `this+0xD4`) Dispatch Contract:**
     - `vtable+4(pet) -> int cmd`: `0 = idle/stop`, `1 = move`, `2 = teleport/jump`.
     - `vtable+8(&dir, &dist) -> bool`: outputs `dir` (initialized to `-1`) and `dist` (initialized to `0`) when `cmd == 1`.
     - `vtable+12(&jump_target) -> bool`: outputs `this[55]` (`jump_target_col`) and `this[56]` (`jump_target_row`) when `cmd == 2`.
   - **Helper Predicates & Setters:**
     - `IsMountedOrActionState` (`0x005B9BF9`): `true` iff `15 <= state <= 18 || 19 <= state <= 22`.
     - `GetMoveDir` (`0x005B9A1C`): `state - 9` if `9 <= state <= 12`, `state - 19` if `19 <= state <= 22`, else `-1`.
     - `IsFacingOrMovingInDir(dir)` (`0x005B9E49`):
       - If `!IsMountedOrActionState()`: if `dir == -1` returns `9 <= state <= 12`; else returns `dir == state - 9`.
       - Else: if `dir == -1` returns `19 <= state <= 22`; else returns `dir == state - 19`.
     - `CanMove` (`0x005B9DCE`): `IsValid() && (state < 0 || (state > 1 && state != 4 && state != 13 && state != 14)) && cooldown_a <= 0 && cooldown_b <= 0` (`!sub_5B9BA1 && !sub_5B9BAD`).
     - `SetIdleState()` (`0x005B9E07`): `d = (GetMoveDir() as uint32 > 3) ? 3 : GetMoveDir()`:
       - If `IsMountedOrActionState()`: `pet.SetStateAndReset(d + 15)` (`15..18`) and `sub_layer_1.SetStateAndReset(d + 4)` (`4..7`, `this+0x184` at `0x005B9E30`).
       - Else: `pet.SetStateAndReset(d + 5)` (`5..8`, `0x005B9E3D..43`).
     - `SetMoveDir(dir)` (`0x005B9EAE`):
       - If `!IsMountedOrActionState()`: `pet.SetStateAndReset(dir + 9)` (`9..12`).
       - Else: `sub_layer_1.SetStateAndReset(dir)` (`0..3`) and `pet.SetStateAndReset(dir + 19)` (`19..22`).
     - `SetMountedOrHiddenMode(enable)` (`0x005BA02D`): runs only if `fade_hide_pending != enable` (`this[223] != enable`):
       - If `enable != 0`: `cooldown_a = 20`, `pet.SetStateAndReset(22)`, `sub_layer_1.SetValid(1)`, `sub_layer_1.SetStateAndReset(7)`, `perm_mask = [0, 1, 0, 1]` + `sub_9518FB(ai_ctrl, perm_mask)`.
       - Else: `cooldown_b = 20`, `pet.SetStateAndReset(8)`, `sub_layer_1.SetValid(0)`, `perm_mask = [1, 1, 0, 1]` + `sub_9518FB(ai_ctrl, perm_mask)`.
       - Sets `fade_hide_pending = enable`.
     - `StopMove()` (`0x005BA436`): if `!IsValid() || !IsFacingOrMovingInDir(-1)` returns `0`; else calls `SetIdleState()` (`0x005B9E07`) and returns `1`.
     - `MoveByController(dir, dist)` (`0x005BA356`): if `ai_ctrl == null` returns `0`; loops while `dist > 0`: checks `sub_95199B`, `sub_9517D3` (grid alignment), `sub_95181E` (bounds on `(pos_x/40 + dir_x, pos_y/40 + dir_y)` via `dword_C7B88C`/`dword_C7B890`), and `ai_ctrl.vtable+4/+8`; returns pixels moved (`initial_dist - rem_dist`).
     - `MoveStep(dir, dist)` (`0x005BAB69`): if `!IsValid() || !CanMove()` returns `0`; if `!IsFacingOrMovingInDir(dir)` calls `SetMoveDir(dir)` (`0x005B9EAE`); calls `MoveByController(dir, dist)` (`0x005BA356`) and returns `1`.
   - **`UpdateController` Flow (`0x005BABB4`):**
     ```c
     if (!behavior_proxy) return;                            // 0x5babc4
     int cmd = behavior_proxy->vtable[1](this);              // vtable+4 (0x5babd1)
     if (GetState() == 13 || GetState() == 14) return;       // 0x5babed
     if (cmd == 0) {
       StopMove();                                           // 0x5bac61 (sub_5BA436)
     } else if (cmd == 1) {
       int dir = -1, dist = 0;
       if (behavior_proxy->vtable[2](&dir, &dist))           // vtable+8 (0x5bac49)
         MoveStep(dir, dist);                                // 0x5bac58 (sub_5BAB69)
     } else if (cmd == 2) {
       if (behavior_proxy->vtable[3](&this[55])) {           // vtable+12 (0x5bac0b)
         if (IsMountedOrActionState()) SetMountedOrHiddenMode(0); // 0x5bac14..21
         SetStateAndReset(13);                               // 0x5bac2c
       }
     }
     ```

## Flow / state machine
- **Per-Tick (`StepAnim` `0x005BC0AF`):** Runs `v2 = CGameObject::StepAnim()`, if `v2 != -1`, executes `UpdateController` (`0x005BABB4`), `UpdateAnimationStates` (`0x005BBEA2`), and `sub_5B9A6A`.

## Enum mappings
- None in `Client/data/enums/`.

## Test vectors (source: code-evidence)
1. **Default Constructor (`0x005BB471`):**
   - `GOPet.new()` -> `pet_id == 0`, `owner_slot == -1`, `active_toggle == true`, `perm_mask == [1, 1, 1, 1]`.
2. **Fade & Cloak/Ghost Alpha (`0x005BA498..0x005BA540`):**
   - `state == 13, anim_frame == 0` -> `(255 - 0)/2 + 122 = 249` (integer division `255 / 2 = 127`, `127 + 122 = 249`).
   - `state == 13, anim_frame == 6` -> `(255 - 300)/2 + 122 = -22 + 122 = 100`.
   - `state == 14, anim_frame == 0` -> `0/2 + 122 = 122`.
   - Owner `vtable+44 != 0` with `sub_4C6C6F == true` (or `vtable+48 != 0`): `alpha` capped to `<= 128`; with `vtable+44 != 0` and `sub_4C6C6F == false` and `vtable+48 == 0`: `alpha == 8`.
3. **State Transitions, Cooldowns & SFX 294 (`0x005BBEA2`):**
   - `owner == null`: `update_animation_states()` is a no-op (no cooldown decrements, no state change).
   - `cooldown_a = 5, cooldown_b = 5` (both active): one tick decrements ONLY `cooldown_a` to `4`, leaving `cooldown_b == 5`.
   - `state == 0, play_spawn_sfx == true, anim_res == 0` (not `2`): emits SFX `294` and clears `play_spawn_sfx == false` while staying in `state == 0`; when `anim_res == 2`, transitions `state` to `8`.
   - `state == 1` on `ANIM_END (2)` -> `is_valid = false`; `state == 13` -> `state = 14`; `state == 14` -> `state = 2`.
4. **`UpdateController` (`0x005BABB4`):**
   - `behavior_proxy` returns `cmd == 0` while `state == 10` (`dir = 1`): `StopMove()` (`0x005BA436`) transitions `state` to `6` (`1 + 5`, `0x005B9E07`).
   - `behavior_proxy` returns `cmd == 0` while `state == 20` (`IsMountedOrActionState() == true`, `dir = 1`): `StopMove()` sets `state == 16` (`1 + 15`) and `sub_layer_1.state == 5` (`1 + 4`).
   - `behavior_proxy` returns `cmd == 1` with `vtable+8` returning `true, dir = 2, dist = 4`: while `state == 2, cooldown_a == 0, cooldown_b == 0`, `MoveStep(2, 4)` sets `state == 11` (`2 + 9`) and advances movement via `MoveByController(2, 4)`; if `cooldown_a > 0`, `CanMove()` is `false` and `MoveStep` is a no-op.
   - `behavior_proxy` returns `cmd == 2` with `vtable+12` returning `true, target = (3, 4)`:
     - When `state == 2` (`!IsMountedOrActionState()`): sets `jump_target_col == 3, jump_target_row == 4, state == 13` without calling `SetMountedOrHiddenMode(0)`.
     - When `state == 16` (`IsMountedOrActionState() == true`, `fade_hide_pending == 1`): calls `SetMountedOrHiddenMode(0)` (`cooldown_b == 20, fade_hide_pending == 0, sub_layer_1.valid == false`), then sets `state == 13`.
   - When `state == 13` or `state == 14`: `UpdateController()` calls `vtable+4`, then skips all `cmd` branches (`0/1/2` early return at `0x005BABED`).

## Functions covered (address list)
- `0x005BB471` `CGOPet::CGOPet` (ctor), `0x005BAA22` `~CGOPet` (dtor)
- `0x005BB5C5` `BindMap`, `0x005BA45F` `Draw` (`vftable+0x1C`), `0x005BC0AF` `StepAnim` (`vftable+0x54`)
- `0x005BABB4` `UpdateController`, `0x005BA436` `StopMove`, `0x005BAB69` `MoveStep`, `0x005BA356` `MoveByController`
- `0x005B9BF9` `IsMountedOrActionState`, `0x005B9A1C` `GetMoveDir`, `0x005B9E49` `IsFacingOrMovingInDir`, `0x005B9DCE` `CanMove`
- `0x005B9E07` `SetIdleState`, `0x005B9EAE` `SetMoveDir`, `0x005BA02D` `SetMountedOrHiddenMode`, `0x005B9977` `TeleportToGrid`
- `0x005BBEA2` `UpdateAnimationStates`, `0x005B9B01` `IsHiddenByPassableTile`
- `0x00C363FC` `??_7CGOPet@@6B@` (vtable)

## UNKNOWN
1. **UNKNOWN:** Exact `CGOBomber` implementation of `IPetBehaviorProxy` (`this[53]` vtable slots `+4/+8/+12`, deferred to **M3**) and `sub_5B9F2A` / `sub_5B9ACC` helper semantics for pet skill/hat overlay rendering.
2. **R2 `view/` evaluation:** `No` dedicated `view/` adapter required in `SPEC.md` §5 M2.
