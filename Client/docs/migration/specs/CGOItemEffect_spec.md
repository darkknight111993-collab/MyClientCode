# `CGOItemEffect`

## Behavior summary
`CGOItemEffect` (vtable `0x00C3319C`, RTTI `.?AVCGOItemEffect@@` at `0x00CB97A0` -> `CGameObject`) is a transient item/reward visual effect attached to a `CGOBomber*` (`this[45]`) for mode `0..9` (`a4` in ctor `0x0058BA7C`).
During `Init` (`0x005898BB`), it maps `effect_kind` (`0..9`) to an ObjectTable `"Item/*"` effect template, optionally loads an icon sprite via `sub_A28C50`, sets `pos = (bomber.x, bomber.y - 10)`, `rise_speed = 10` (`this[46]`), `rise_offset = 0` (`this[47]`), `phase = 0` (`this[48]`), and `scale` (`1.0` default, or `0x3F2AAAAB = 2.0/3.0` for `effect_kind == 6` with `use_rect_draw = 1`).
During `StepAnim` (`0x00580EA3`), it rises upward in two acceleration/deceleration phases while tracking the owner bomber's `(x, y)`, and deactivates itself when the owner becomes null or `CGameObject::StepAnim` returns `2` (`ANIM_END`).

## Class / state (`CGOItemEffect` -> `GOItemEffect` in `Client/sim/entity/go_item_effect.gd`)

Extends `GameObject` (`Client/sim/game_object.gd`).
Evidence: Constructor `0x0058BA7C`, Destructor `0x0058A62D`, `Init` `0x005898BB`, `Draw` `0x00587F87`, `StepAnim` `0x00580EA3`, vtable `0x00C3319C`.

| Offset | Original Field | Type | Default (`0x0058BA7C`) | Godot Property | Evidence |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `this+0x90` (`[36]`) | `m_nEffectKind` | `int` (`0..9`) | `a4` | `effect_kind: int` | `0x0058BAAF`, `0x005898EF` |
| `this+0x94..0xAC` (`+37`) | `m_strIconPath` | `std::string` | `a3` (`""` if empty) | `icon_path: String` | `0x0058BAB5`, `0x0058997B` |
| `this+0xB0` (`[44]`) | `m_pIconSprite` | `void*` | `0` (`sub_A28C50` in `Init`) | `has_icon_sprite: bool` | `0x0058BAC9`, `0x005899A1` |
| `this+0xB4` (`[45]`) | `m_pOwnerBomber` | `CGOBomber*` | `a2` | `owner: GameObject` | `0x0058BAD7`, `0x00580EA6` |
| `this+0xB8` (`[46]`) | `m_nRiseStep` | `int` | `10` in `Init` | `rise_step: int = 10` | `0x005899CD`, `0x00580ECF..F1` |
| `this+0xBC` (`[47]`) | `m_nRiseOffsetY` | `int` | `0` in `Init` | `rise_offset_y: int = 0` | `0x005899D7`, `0x00580ECF..F7` |
| `this+0xC0` (`[48]`) | `m_nRisePhase` | `int` (`0` or `1`) | `0` in `Init` | `rise_phase: int = 0` | `0x005899DD`, `0x00580EBC..08` |
| `this+0xC4` (`[49]`) | `m_fScale` | `float` | `1.0` (`2.0/3.0` if kind `6`) | `draw_scale: float = 1.0` | `0x0058BAC3`, `0x0058993F` |
| `this+0xC8` (`[50]`) | `m_bUseRectDraw` | `int` (`bool`) | `0` (`1` if kind `6`) | `use_rect_draw: bool = false` | `0x0058BAD0`, `0x00589945` |

## Formulas and constants (with addresses)
1. **Owner Guard & Effect Kind -> Template Switch (`0x005898C1..0x00589968`):**
   - First checks `if (!owner) return SetValid(0);` (`0x005898C1` -> `0x005899F6`) before evaluating `effect_kind`.
   - `0`: `"Item/BattleRewardEffect"`, `state = 0`
   - `1, 4, 7, 9`: `"Item/AIBattleE_RewardEffect"`, `state = 0`
   - `2`: `"Item/LiquidMedicine"`, `state = 1` (`0x0058990F`)
   - `3`: `"Item/MonsterEventReward_Effect"`, `state = 0`
   - `5`: `"Item/BonusBigE_RewardEffect"`, `state = 0`
   - `6`: `"Item/BattleRewardEffect"`, `state = 0`, `draw_scale = 2.0 / 3.0` (`0x3F2AAAAB` at `0x00C330F0`), `use_rect_draw = true` (`0x00589945`)
   - `8`: `"Item/DarkHeroRewardEffect"`, `state = 0`
   - Any other `effect_kind`: sets `valid = false`, aborts `Init`.
2. **Initial Placement (`0x005899BE..E3`):**
   - `pos = (owner.pos_x, owner.pos_y - 10)`
   - `rise_step = 10`, `rise_offset_y = 0`, `rise_phase = 0`, `anim_frame = 0` (`sub_58D4EA(this, 0)`), `valid = true`.
3. **StepAnim (`0x00580EA3` — vtable `+0x54`):**
   ```c
   if (!this[45]) { SetValid(0); return 0; } // 0x580eae..eb5
   if (rise_phase == 0) {
     rise_offset_y += rise_step;
     rise_step -= 1;
     if (rise_step <= 0) rise_phase = 1; // 0x580ef1..f08
   } else if (rise_phase == 1) {
     rise_offset_y -= rise_step;
     rise_step += 1;
     if (rise_offset_y < -20) rise_offset_y = -20; // 0x580ecb..ee9
   }
   SetPos(owner.pos_x, owner.pos_y); // 0x580f12..f2d
   v9 = CGameObject::StepAnim(this); // 0x580f32
   if (v9 == 2) SetValid(0);         // 0x580f3e..f46
   return v9;
   ```
4. **Draw Offset & Fade Visibility (`0x00587F87` — vtable `+0x1C`):**
   - Renders icon above owner at `(pos_x, pos_y - rise_offset_y - 20)` scaled by `draw_scale` (or centered at `pos_x - half_w` when `use_rect_draw == false`).
   - In both `use_rect_draw != 0` (`0x00588025`) and `use_rect_draw == 0` (`0x005880E5`), when `rise_phase == 1`, draws ONLY if `(uint32_t)(10 * rise_step) <= 0xFF || 10 * rise_step == 0` (`this+184` = `this[46]` = `rise_step`, NOT `anim_frame`; skips drawing once `rise_step >= 26` or `< 0`).

## Flow / state machine
- **Rise Phase 0 (`rise_step: 10 -> 0`):** `rise_offset_y` increases `0 -> 10 -> 19 -> ... -> 55`, then flips to `rise_phase = 1`.
- **Rise Phase 1 (`rise_step: 0 -> ...`):** `rise_offset_y` decreases until clamped at `-20`.
- **Lifetime:** Ends (`valid = false`) on `owner == null` or `CGameObject::StepAnim() == 2` (`ANIM_END`).

## Enum mappings
- None in `Client/data/enums/`.

## Test vectors (source: code-evidence)
1. **Init Switch (`0x005898BB`):**
   - `effect_kind = 6` -> `template_name == "Item/BattleRewardEffect"`, `state == 0`, `use_rect_draw == true`, `is_equal_approx(draw_scale, 0.6666667)`.
   - `effect_kind = 2` -> `template_name == "Item/LiquidMedicine"`, `state == 1`, `draw_scale == 1.0`.
   - `effect_kind = 10` -> `is_valid == false`.
   - `owner == null` (even with `effect_kind = 0`) -> `is_valid == false` (`0x005898C1` guard).
2. **Rise Kinematics & Draw Fade (`0x00580EA3`, `0x00587F87`):**
   - Tick 1 (`phase 0`): `rise_offset_y == 10`, `rise_step == 9`, `rise_phase == 0`.
   - Tick 10 (`phase 0 -> 1`): `rise_offset_y == 55`, `rise_step == 0`, `rise_phase == 1`.
   - `rise_phase == 1` Draw check (`0x00588025`/`0x005880E5`): visible when `rise_step == 25` (`10 * 25 = 250 <= 255`), skipped when `rise_step == 26` (`260 > 255`) or `rise_step == -1` (`(u32)(-10) > 255`).
   - When `owner == null`: `step_anim()` sets `is_valid == false` and returns `0`.

## Functions covered (address list)
- `0x0058BA7C` `CGOItemEffect::CGOItemEffect` (ctor), `0x0058A62D` `~CGOItemEffect` (dtor)
- `0x005898BB` `Init`, `0x00587F87` `Draw` (`vftable+0x1C`), `0x00580EA3` `StepAnim` (`vftable+0x54`)
- `0x00C3319C` `??_7CGOItemEffect@@6B@` (vtable)

## UNKNOWN
1. None for M2 `sim/` scope.
2. **R2 `view/` evaluation:** `No` dedicated `view/` adapter required in `SPEC.md` §5 M2.
