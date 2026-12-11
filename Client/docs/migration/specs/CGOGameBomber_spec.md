# `CGOGameBomber`

## Behavior summary
`CGOGameBomber` (primary vtable `0x00C359AC`, ctor `0x005B231F`, dtor `0x005AF829`, RTTI `.?AVCGOGameBomber@@` -> `CGOBomber`) extends `CGOBomber` with match/in-game HUD overlays and player guide state:
- Owns a child indicator/effect `CGameObject` at `this+12428` (`+3107`), a helper component at `this+12412` (`+3103`, `sub_482ACF`), a `32`-byte zeroed block `this+12584..12615` (`+3146`, `sub_413A80`), an AI/guide ref `this[3148]`, and a hidden/suppressed byte flag at `this+12581` (`*(u8*)(this+12581)`).
- During `StepAnim` (`0x005B1472`, `vtable+0x54`): hides `this[603]` if `this+12581` is set; resets `this[520]` (`is_snapping`) when `!vtable+388(this)` (`!is_normal_alive()`); advances `this+12428` animation (`ANIM_END == 2` hides it); syncs position `(x - 20, y + 15)` from `guide_ctrl` (`0x005B1521..36`) and ticks `this[3148]` (`sub_4AEF7F`, `sub_5B0BEC`); and calls `CGOBomber::StepAnim` (`0x005A6244`).
- During `Draw` (`0x005AFA39`, `vtable+0x1C`): skips rendering when `*(u8*)(this+12581)` is set; otherwise calls `CGOBomber::Draw` (`0x005A700B`), draws child `this+12428`, and calls `sub_5AED7E` (overhead UI/nameplate).
- Item pickup (`vtable+380`) inherits `CGOBomber::OnItemPickup` (`0x0059AF45`, while `vtable+492` `0x00594E78` is `nullsub_1208`), while `0x005AEE4F`/`0x005AEE60` positions the child indicator at `(-55, -170)` (`a2 != 0`) or `(-55, -160)` (`a2 == 0`) with visibility enabled.

## Class / state (`CGOGameBomber` -> `GOGameBomber` in `Client/sim/bomber/go_game_bomber.gd`)

Extends `GOBomber` (`Client/sim/bomber/go_bomber.gd`).
Evidence: Constructor `0x005B231F`, Destructor `0x005AF829`, `Draw` `0x005AFA39`, `StepAnim` `0x005B1472`, vtable `0x00C359AC`.

| Offset | Original Field | Type | Default (`0x005B231F`) | Godot Property | Evidence |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `this+12412` (`+3103`) | `m_gameOverlayComp` | `sub_482ACF` | ctor `sub_482ACF` | *(internal sub-component)* | `0x005B231F` |
| `this+12428` (`+3107`) | `m_overheadIndicator` | `CGameObject` | ctor `CGameObject` | `overhead_indicator: GameObject` | `0x005B231F`, `0x005B1472`, `0x005AEE4F` |
| `this+12576` (`+3144`) | `m_nGameStateFlags` | `int` | `0` | `game_state_flags: int = 0` | `0x005B231F` |
| `this+12580` (`+3145` low u16) | `m_bRenderReady, m_bHideBomber` | `uint8[2]` | `0, 0` | `hide_bomber: bool = false` | `0x005B231F`, `0x005AFA39`, `0x005B1472` |
| `this+12584..12615` (`+3146..+3153`) | `m_pGuideCtrl` (`[3148]`) + `32B` block | `int[8]` | `0` (`sub_413A80`) | `guide_ctrl: RefCounted` | `0x005B231F`, `0x005B1472` |

## Formulas and constants (with addresses)
1. **StepAnim (`0x005B1472` — vtable `+0x54`):**
   - If `hide_bomber` (`*(u8*)(this+12581)`): sets `this[603]` hidden.
   - If `is_snapping && !vtable+388(this)` (`!is_normal_alive()` at `0x005B14AD`): resets `is_snapping = false` (`this[520] = 0` at `0x005B14BE`).
   - Steps `overhead_indicator` (`this+12428`); on `ANIM_END` (`2`), hides `overhead_indicator`.
   - If `guide_ctrl != null` (`this[3148]` at `0x005B1502`): queries `guide_ctrl.vtable+4(&pt, pos_x + 20, pos_y - 15)` (`sub_59C4F4` / `sub_59C500` at `0x005B1511..21`), syncs `SetPos(pt[0] - 20, pt[1] + 15)` (`0x005B1536`), then checks `sub_4AEF7F(guide_ctrl)` (`0x005B153F`) and ticks `sub_5B0BEC` (`0x005B1560`).
   - Delegates to `CGOBomber::StepAnim` (`0x005A6244`).
2. **Overhead Indicator Offset (`0x005AEE4F` / `0x005AEE60`):**
   - Skips if headless (`sub_40176C()`).
   - `a2 != 0`: `overhead_indicator.set_pos(-55, -170)`, `set_dir_or_anim(0)`, `set_valid(1)`.
   - `a2 == 0`: `overhead_indicator.set_pos(-55, -160)`, `set_dir_or_anim(1)`, `set_valid(1)`.

## Flow / state machine
- **Visible Active Match Bomber (`hide_bomber == false`):** steps `overhead_indicator` (auto-hides at `ANIM_END`) -> updates `guide_ctrl` -> runs `CGOBomber::StepAnim` (`0x005A6244`).
- **Hidden/Spectator Suppress (`hide_bomber == true`):** skips `Draw` (`0x005AFA39`) and hides `this[603]` (`0x005B1472`).

## Enum mappings
- Inherits `CGOBomber` enums (`EDirection`, `ECharacterId`, `EBomberState`, `EItemCode`).

## Test vectors (source: code-evidence)
1. **Default Construction (`0x005B231F`):**
   - `GOGameBomber.new()` -> `is GOBomber`, `hide_bomber == false`, `game_state_flags == 0`, `overhead_indicator != null`.
2. **Indicator Auto-Hide (`0x005B1472`):**
   - When `overhead_indicator.step_anim() == 2` (`ANIM_END`), `overhead_indicator.is_valid` becomes `false` (`hidden`).
3. **Non-Normal-Alive Clears Snap & Guide Sync (`0x005B14AD`, `0x005B1521..36`):**
   - With `trap_bubble_state = 0` (`is_normal_alive() == false`) and `is_snapping = true`, `step_anim()` clears `is_snapping` to `false`.
   - With `guide_ctrl` returning `(120, 85)`, `step_anim()` syncs `pos` to `(100, 100)` (`120 - 20, 85 + 15`) before `sub_4AEF7F`.

## Functions covered (address list)
- `0x005B231F` `CGOGameBomber::CGOGameBomber` (ctor), `0x005AF829` `~CGOGameBomber` (dtor)
- `0x005AFA39` `CGOGameBomber::Draw` (`vftable+0x1C`), `0x005B1472` `CGOGameBomber::StepAnim` (`vftable+0x54`)
- `0x005AEE4F` (`0x005AEE60`) `SetOverheadIndicatorState`
- `0x00C359AC` `??_7CGOGameBomber@@6B@` (vtable)

## UNKNOWN
1. **UNKNOWN:** Exact contents of `sub_5AED7E` (overhead UI render in `Draw`), `sub_5B0BEC` (guide control tick in `StepAnim`), and `vtable+484` `0x005AEE60` slot mapping differences vs `CGOBomber::vtable+484`.
2. **R2 `view/` evaluation:** `No` separate `view/` file needed — handled via `view/bomber/go_bomber_view.gd` when `CGOBomberBase`/`CGOBomber` visual adapter is built.
