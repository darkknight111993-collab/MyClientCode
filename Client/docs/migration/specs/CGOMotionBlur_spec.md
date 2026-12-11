# `CGOMotionBlur` (Binary `CMotionBlurFloorEffect` & `CGOBomber` Trail System)

## Behavior summary
**Binary Disambiguation Finding:** `CGOMotionBlur` in `Client/Assets/ca_class_registry_traced.json` (`addr: null`, `confidence: "inferred"`) does NOT exist as `.?AVCGOMotionBlur@@` in `ca_unpacked.exe.i64`.
Tracing `"MotionBlur/ShinyBlur%02d"` (`0x00C35120`) and `MotionBlur` RTTI in IDA proves the binary implements motion-blur trails through two concrete mechanisms on `CGOBomber`:
1. **`CMotionBlurFloorEffect`** (`sizeof = 160` bytes / `0xA0`, primary vtable `0x00C23194`, secondary vtable `0x00C2318C`, RTTI `.?AVCMotionBlurFloorEffect@@` at `0x00CAD03C` -> `CGameObject`): A 10-slot circular pool (`this+10596`, `sub_592BFA` at `0x005A4863`) of `"MotionBlur/FloorEffect%d_%d"` floor afterimage sprites triggered via `0x004C6AD1` that fade out `alpha -= 15` per tick (`0x004C69D4`) and auto-reset (`0x004C6942`) when `alpha <= 0` (`0x004C6963`) or non-looping `ANIM_END`.
2. **`CGOBomber` 12-Slot Shiny Trail (`0x005A7C19`):** Maps motion-blur IDs `4..22` (including `4 -> "MotionBlur/ShinyBlur%02d"`, `5 -> "HeartBlur%02d"`, ..., `22 -> "GalagaBlur%02d"`) into 12 `CGameObject` slots (`this+920`, stride `36` dwords = `144` bytes, indices `00..11` formatted via `sub_A205F0` at `0x005A82DF..0x005A8307`).

## Class / state (`CGOMotionBlur` -> `GOMotionBlur` in `Client/sim/bomber/go_motion_blur.gd`)

Extends `GameObject` (`Client/sim/game_object.gd`).
Evidence: `CMotionBlurFloorEffect` ctor `0x004C6890`, dtor `0x004C68E8`, `Draw` `0x004C6913`, `StepAnim` `0x004C69D4`, `Reset` `0x004C696E`, `Trigger` `0x004C6AD1`, `PoolCtor` `0x00592BFA`, vtable `0x00C23194`; `CGOBomber` trail setup `0x005A7C19` (`"MotionBlur/ShinyBlur%02d"` `0x00C35120`).

Fields from binary `CMotionBlurFloorEffect` (`0x004C6890`):

| Offset | Original Field | Type | Default (`0x004C6890`) | Godot Property | Evidence |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `this+0x90` (`[36]`) | `m_bFadeFinished` | `int` (`bool`) | `1` (`0` in `Trigger`) | `fade_finished: bool = true` | `0x004C68B7`, `0x004C6942`, `0x004C6BDA` |
| `this+0x94` (`[37]`) | `m_nAlpha` | `int` (`0..255`) | `255` | `alpha: int = 255` | `0x004C68C1`, `0x004C69E6` |
| `this+0x98` (`[38]`) | `m_nFadeSpeed` | `int` | `15` | `fade_speed: int = 15` | `0x004C68CB`, `0x004C69E6` |
| `this+0x9C` (`+156`) | `m_bLoopAnim` | `uint8` | `0` (`sub_5C54F0 == 1`) | `loop_anim: bool = false` | `0x004C68D5`, `0x004C6B91..9C` |

## Formulas and constants (with addresses)
1. **Constructor (`0x004C6890`):**
   - `CGameObject::CGameObject(this)`, `fade_finished = true` (`1`), `alpha = 255`, `fade_speed = 15`, `loop_anim = false` (`0`).
2. **StepAnim (`0x004C69D4` — vtable `+0x54`):**
   ```c
   if (IsValid(this)) {                                    // 0x4c69d7
     alpha -= fade_speed;                                  // 0x4c69e6 (alpha -= 15)
     if ((CGameObject::StepAnim(this) == 2 && !loop_anim)  // 0x4c69fa
         || alpha <= 0) {                                  // 0x4c6a17 (sub_4C6963)
       fade_finished = 1;                                  // 0x4c6a04 (sub_4C6942)
       SetValid(this, 0);                                  // 0x4c6a0e
       return 0;
     }
   }
   return 1;
   ```
3. **Draw (`0x004C6913` — vtable `+0x1C`):**
   - If `IsValid(this)`: calls `CGameObject::DrawWithAlpha(this, a2, alpha)` (`0x0058DC70` at `0x004C692D`).
4. **Reset (`0x004C696E`) & Trigger (`0x004C6AD1`):**
   - `Reset`: sets `alpha = 255`, `fade_finished = true`, `state = 0`, `valid = false`, `loop_anim = false`.
   - `Trigger`: loads `"MotionBlur/FloorEffect%d_%d"`, binds state `frame_idx`, advances cyclic frame `frame_idx = (frame_idx + 1) % state_count`, sets `fade_finished = false`, `alpha = 255`, `valid = true`.
5. **19 Motion Blur Template IDs (`0x005A7C19`, IDs `4..22`):**
   - `4: ShinyBlur%02d`, `5: HeartBlur%02d`, `6: CloverBlur%02d`, `7: StarBlur%02d`, `8: BigStarBlur%02d`, `9: RoseBlur%02d`, `10: FireBlur%02d`, `11: SnowBlur%02d`, `12: FortuneStarBlur%02d`, `13: FireKingBlur%02d`, `14: BublefishBlur%02d`, `15: LegendaryBlur%02d`, `16: DarkDustBlur%02d`, `17: BubbleBlur%02d`, `18: BinggleBlur%02d`, `19: MaridBubbleBlur%02d`, `20: BazziBubbleBlur%02d`, `21: UniBubbleBlur%02d`, `22: GalagaBlur%02d`.

## Flow / state machine
- **Inactive (`fade_finished = true, valid = false`) -> `trigger()` (`fade_finished = false, alpha = 255, valid = true`) -> `step_anim()` (`alpha -= 15` each tick) -> `fade_finished = true, valid = false` when `alpha <= 0` (tick 17: `255 - 17*15 = 0`) or non-looping `ANIM_END (2)`.**

## Enum mappings
- None in `Client/data/enums/`.

## Test vectors (source: code-evidence)
1. **Default Constructor (`0x004C6890`):**
   - `var mb = GOMotionBlur.new()` -> `mb.fade_finished == true`, `mb.alpha == 255`, `mb.fade_speed == 15`, `mb.loop_anim == false`.
2. **Alpha Fade Completion (`0x004C69D4`, `0x004C6963`):**
   - Activated (`is_valid = true`, `fade_finished = false`, `loop_anim = true`, `alpha = 255`):
     - After 16 ticks: `alpha == 15`, `is_valid == true`, `fade_finished == false`, returns `1`.
     - Tick 17: `alpha == 0 <= 0` -> `fade_finished == true`, `is_valid == false`, returns `0`.
3. **MotionBlur Template Lookup (`0x005A7C19`):**
   - `get_motion_blur_pattern(4) == "MotionBlur/ShinyBlur%02d"`, `get_motion_blur_pattern(22) == "MotionBlur/GalagaBlur%02d"`.

## Functions covered (address list)
- `0x004C6890` `CMotionBlurFloorEffect::CMotionBlurFloorEffect` (ctor), `0x004C68E8` dtor
- `0x004C6913` `Draw` (`vftable+0x1C`), `0x004C69D4` `StepAnim` (`vftable+0x54`)
- `0x004C6942` `SetFadeFinished`, `0x004C6963` `IsAlphaDepleted`, `0x004C696E` `Reset`, `0x004C6AD1` `Trigger`, `0x004C6A25` `FormatName`
- `0x00592BFA` `CGOBomber` 10-slot floor effect pool ctor (`sizeof = 160` bytes each)
- `0x005A7C19` `CGOBomber::InitMotionBlurTrails` (IDs `4..22`, `0x00C35120`)
- `0x00C23194` `??_7CMotionBlurFloorEffect@@6B@` (vtable)

## UNKNOWN
1. None — both `CMotionBlurFloorEffect` and `CGOBomber::InitMotionBlurTrails` (`0x005A7C19`) verified in `.i64`.
2. **R2 `view/` evaluation (`view/bomber/go_motion_blur_view.gd`):** **`No` (keep gated OFF)** — `.?AVCGOMotionBlur@@` does not exist in `.i64`, and `CMotionBlurFloorEffect::Draw` (`0x004C6913`) delegates directly to `CGameObject::DrawWithAlpha(this, a2, alpha)` (`0x0058DC70`), which uses standard `Sprite2D` alpha modulation (`alpha / 255.0`) rather than custom shader/viewport behavior.
