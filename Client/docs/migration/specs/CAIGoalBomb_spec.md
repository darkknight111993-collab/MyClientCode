# `CAIGoalBomb`

## Behavior summary
`CAIGoalBomb` (`sizeof = 24` bytes / `6 * DWORD`, primary vtable `0x00C60938`, ctor `0x0078B323`, dtor `0x0078B356`, deleting dtor `0x0078B37A`, RTTI `0x00E41F78`) is the AI Behavior-Tree / Goal-Oriented leaf goal that attempts to place a water balloon for an AI bomber (`CAIAgent` / `CGOAIBattleBomber` / `CGOAIBomber`).
- **Inheritance (`0x0078B323` -> `0x007888EE`):** Inherits **`CAIGoal`** (`sub_7888EE(this, 14, a2)`), passing `goal_type = 14` (`this[4]`) and `owner_agent = a2` (`this[5]`). (`CAIGoal` is a `"Decompile Scan"` class, so `AIGoalBomb` extends `RefCounted` with the `CAIGoal` base fields inline.)
- **Instantiation (`0x0078B1CA`, `0x0078DA4B`):** Allocated (`24` bytes) inside AI composite attack/escape goals (`sub_78B1CA`, `sub_78DA4B`) as a subgoal pushed onto the goal queue (`sub_789A2C`).
- **Lifecycle (`0x0078B399` `Activate`, `0x0078B43B` `Process`):**
  - `Activate()` (`0x0078B399`, `vftable+0x04`): calls `CAIGoal::Activate` (`0x0078891B`, sets status active) and fetches `agent.get_pos()` (`vftable+40`).
  - `Process(out_action_flags)` (`0x0078B43B`, `vftable+0x0C`): calls `ActivateIfInactive` (`0x00788A3C`). When `goal_status == 1` (`ACTIVE`), queries the owner's `IGridBaseBombUseAbleObject` interface (`dynamic_cast<IGridBaseBombUseAbleObject*>(agent)` at `0x0078B46B`), checks `active_bomb_count < max_bomb_count` (`vtable+136 < vtable+132` at `0x0078B47A..8A`), and if `can_place_bomb_at_pos()` (`0x0078B3E6` -> `sub_79942D(pos, agent, map)`), sets bit `0x10` (`ACTION_PLACE_BOMB`) in `*out_action_flags` (`0x0078B49A`), then transitions `goal_status = 3` (`COMPLETED` at `0x0078B49D`).

## Class / state (`CAIGoalBomb` -> `AIGoalBomb` in `Client/sim/bomb/ai_goal_bomb.gd`)

Extends `RefCounted` (includes `CAIGoal` `24`-byte base layout inline).
Evidence: `0x0078B323` (ctor), `0x0078B356` (dtor), `0x0078B37A` (deleting dtor), `0x0078B399` (`Activate`), `0x0078B3E6` (`CanPlaceBomb`), `0x0078B43B` (`Process`), `0x007888EE` (`CAIGoal::CAIGoal`), `0x00C60938` (vtable).

| Offset | Original Field | Type | Default (`0x0078B323`) | Godot Property | Evidence |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `this+0x00` (`+0`) | `m_vftable` | `void**` | `0x00C60938` | *(implicit)* | `0x0078B342` |
| `this+0x04..0x08` (`+1, +2`) | `m_subGoalList?` | `int32, int32` | `0, 0` | `aux_1: int = 0`, `aux_2: int = 0` | `0x007888F5..F8` |
| `this+0x0C` (`+3`) | `m_nStatus` | `int32` | `0` (`0=INACTIVE, 1=ACTIVE, 3=COMPLETED`) | `status: int = 0` | `0x007888FB`, `0x0078B44C`, `0x0078B49D` |
| `this+0x10` (`+4`) | `m_nGoalType` | `int32` | `14` | `goal_type: int = 14` | `0x00788901`, `0x0078B339` |
| `this+0x14` (`+5`) | `m_pOwnerAgent` | `IAIAbleObject*` | `a2` | `owner_agent: RefCounted = null` | `0x0078890D` |

## Formulas and constants (with addresses)
1. **Goal Type & Action Bit (`0x0078B339`, `0x0078B49A`):**
   - `goal_type = 14` (`0x0078B339`).
   - Action output flag for bomb placement: `*out_action_flags |= 0x10` (`0x0078B49A`).
2. **Bomb Count & Placement Gate (`0x0078B47A..9D`):**
   ```c
   if (status == 1) {
     IGridBaseBombUseAbleObject *bomb_iface = cast(owner_agent);
     if (bomb_iface->GetActiveBombs() < bomb_iface->GetMaxBombs()) { // +136 < +132
       if (sub_79942D(pos, owner_agent, grid_man))
         *out_action_flags |= 0x10;
       status = 3; // COMPLETED
     }
   }
   return status;
   ```

## Flow / state machine
- **Inactive (`0`)** -> `activate()` (`status = 1`) -> `process(action_flags)`: if `active_bombs < max_bombs`, tests grid placement safety (`can_place_bomb`), emits `0x10` flag if true, and transitions to `status = 3` (`COMPLETED`).

## Enum mappings
- None (`goal_type = 14` and `status in {0, 1, 3}` are `CAIGoal` constants; `0x10` is the AI input action mask).
- **R2 `view/` evaluation:** `No` `view/` adapter needed (pure AI decision goal).

## Test vectors (source: code-evidence)
1. **Constructor (`0x0078B323`):**
   - `var g := AIGoalBomb.new(agent)` -> `g.goal_type == 14`, `g.status == 0`, `g.owner_agent == agent`.
2. **Process With Capacity & Safe Cell (`0x0078B43B`):**
   - Given `status = 1`, `active_bombs = 0`, `max_bombs = 2`, and `can_place == true`: `process()` returns `status == 3` and sets `action_flags & 0x10 == 0x10`.
3. **Process At Bomb Cap (`0x0078B47A..8A`):**
   - Given `status = 1`, `active_bombs = 2`, `max_bombs = 2`: `process()` leaves `status == 1` and `action_flags & 0x10 == 0`.

## Functions covered (address list)
- `0x0078B323` `CAIGoalBomb::CAIGoalBomb` (ctor), `0x0078B356` `~CAIGoalBomb` (dtor), `0x0078B37A` deleting dtor
- `0x0078B399` `Activate` (`vftable+0x04`)
- `0x0078B3E6` `CanPlaceBomb`
- `0x0078B43B` `Process` (`vftable+0x0C`)
- `0x007888EE` `CAIGoal::CAIGoal`, `0x00788A3C` `CAIGoal::ActivateIfInactive`, `0x00789278` `CAIGoal::GetTargetPos`
- `0x0078B1CA`, `0x0078DA4B` (callers allocating `24` bytes)
- `0x00C60938` `??_7CAIGoalBomb@@6B@` (vtable, RTTI `0x00E41F78`)

## UNKNOWN
1. **UNKNOWN:** Exact grid safety/escape heuristic inside `sub_79942D` (`CGridMan`, ported in M9) and `CAIAgent` vtable slots (`+36`, `+40`) beyond `IGridBaseBombUseAbleObject` (`+132` `GetMaxBombs`, `+136` `GetActiveBombs`).
