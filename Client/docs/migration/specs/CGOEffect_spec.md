# `CGOEffect` (Inferred Registry Base / Binary `CGOBomberEffect` Reference)

## Behavior summary
**Binary Disambiguation Finding:** `CGOEffect` in `Client/Assets/ca_class_registry_traced.json` has `confidence: "inferred"` and `addr: null` ("Prefix-inferred class for Effect/* transient visual animations").
IDA Pro query (`entity_query` on `names` matching `\\?AV.*Effect`) proves:
1. There is **no** `.?AVCGOEffect@@` RTTI type descriptor or vtable in `ca_unpacked.exe.i64`.
2. Concrete M2 effect classes use two different binary bases:
   - **`CGOEffectShooting`** (`0x007DC4B7`) inherits **`CGameObject`** directly (RTTI `0x00CCC77C -> 0x00CA5ACC`).
   - **`CGOEffectHPRecover`** (`0x007DCDD6`), **`CGOEffectEatItem`** (`0x007DCE34`), and **`CGOEffectPowerUp`** (`0x007DCE92`) ALL inherit **`CGOBomberEffect`** (`0x00576189` ctor, `0x00488B8E` dtor, `0x0057565C` `Init`, `0x00575295` `Draw`, `0x0057494E` `StepAnim`, RTTI `0x00CAA608 -> 0x00CA5ACC` `CGameObject`).

Per `SPEC.md` §5 M2 & `task-16-m2-entity.md`, `GOEffect` (`sim/entity/go_effect.gd`, extending `GameObject`) acts as the Godot-side shared transient effect base (`template_path`, `owner_bomber`, `loop_or_persist`, auto-deactivation on `ANIM_END == 2` and owner-tracking logic from `CGOBomberEffect` `0x0057494E` / `0x0057565C`).

## Class / state (`CGOEffect` -> `GOEffect` in `Client/sim/entity/go_effect.gd`)

Extends `GameObject` (`Client/sim/game_object.gd`).
Evidence: `ca_unpacked.exe.i64` RTTI absence of `.?AVCGOEffect@@`, plus `CGOBomberEffect` (`0x00576189`, `0x00488B8E`, `0x0057565C`, `0x00575295`, `0x0057494E`).

Fields from binary `CGOBomberEffect` (`0x00576189`, used by `CGOEffectEatItem`, `CGOEffectHPRecover`, `CGOEffectPowerUp`):

| Offset | Original Field (`CGOBomberEffect`) | Type | Default (`0x00576189`) | Godot Property | Evidence |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `this+0x90..0xA8` (`+36`) | `m_strEffectTemplate` | `std::string` | `a3` | `effect_template: String` | `0x005761B9`, `0x00575672` |
| `this+0xAC` (`[43]`) | `m_pOwner` | `CGameObject*` | `a2` | `owner: GameObject` | `0x005761C5`, `0x0057498D` |
| `this+0xB0` (`[44]`) | `m_bPersistOnEnd` | `int` (`bool`) | `a4` (`0` for M2 effects) | `persist_on_end: bool = false` | `0x005761CE`, `0x0057496B` |

## Formulas and constants (with addresses)
1. **`CGOBomberEffect::Init` (`0x0057565C`):**
   - Binds `effect_template` (`vtable+20`), validates template (`sub_58D76E`) and RTTI-casts `owner` to `CGOBomber` (`0x005756A1`).
   - If invalid or owner invalid: sets `valid = false` (`0x00575686`, `0x005756DC`).
   - Otherwise calls `SetPos(owner.pos_x, owner.pos_y)` (`0x005756D0`) and `SetValid(1)` (`0x005756E1`).
2. **`CGOBomberEffect::StepAnim` (`0x0057494E` — vtable `+0x54`):**
   ```c
   v2 = CGameObject::StepAnim(this);          // 0x574956
   if (!persist_on_end && v2 == 2) {          // 0x57496b
     SetValid(this, 0);                       // 0x574972
     return 2;
   }
   if (owner && IsValid(owner))               // 0x574999..9d
     SetPos(this, owner.pos_x, owner.pos_y);  // 0x5749bc
   return v2;
   ```
3. **`CGOBomberEffect::Draw` (`0x00575295` — vtable `+0x1C`):**
   - If `IsValid(this)`: pushes stage camera offset (`sub_6E3D50`) and calls `CGameObject::Draw` (`0x005752E5`).
4. **Note on `CGameObject+0x64` (`draw_z_bias`):**
   - Verified `0x0058D298` (ctor zero-init), `0x0058D464` (setter), `0x0058D57D` (getter), used by `sub_71FAFF` as `pos_y + draw_z_bias` for Y-sort draw order across all `GameObject` entities.

## Flow / state machine
- **One-Shot (`persist_on_end == false`):** `Init` binds template & snaps to `(owner.x, owner.y)` -> `StepAnim` follows `owner` until `CGameObject::StepAnim() == 2` (`ANIM_END`) -> sets `valid = false`.

## Enum mappings
- None.

## Test vectors (source: code-evidence)
1. **CGOBomberEffect Lifecycle (`0x0057565C`, `0x0057494E`):**
   - With `owner` at `(80, 120)` and `persist_on_end = false`: `init_effect()` sets `pos == (80, 120), is_valid == true`.
   - When `owner` moves to `(120, 120)` and anim continues (`ret != 2`): `step_anim()` moves effect to `(120, 120)` with `is_valid == true`.
   - When `CGameObject::StepAnim()` returns `2` (`ANIM_END`): `step_anim()` sets `is_valid = false` and returns `2`.

## Functions covered (address list)
- `0x00576189` `CGOBomberEffect::CGOBomberEffect` (ctor), `0x00488B8E` `~CGOBomberEffect` (dtor)
- `0x0057565C` `CGOBomberEffect::Init`
- `0x00575295` `CGOBomberEffect::Draw` (`vftable+0x1C`)
- `0x0057494E` `CGOBomberEffect::StepAnim` (`vftable+0x54`)
- `0x0058D57D` / `0x0071FAFF` `CGameObject+0x64` Y-sort depth bias verification

## UNKNOWN
1. None — confirmed `.?AVCGOEffect@@` does not exist in `.i64` and documented `CGOBomberEffect` (`0x00576189`) backing `CGOEffectEatItem`/`HPRecover`/`PowerUp`.
2. **R2 `view/` evaluation (`view/entity/go_effect_view.gd`):** **`No` (keep gated OFF)** — `.?AVCGOEffect@@` does not exist in `ca_unpacked.exe.i64`, and concrete `CGOBomberEffect::Draw` (`0x00575295`) simply pushes camera offset and calls `CGameObject::Draw` (`0x0058DA94`).
