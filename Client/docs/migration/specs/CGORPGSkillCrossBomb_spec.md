# `CGORPGSkillCrossBomb`

## Behavior summary
`CGORPGSkillCrossBomb` (`sizeof = 180` bytes / `0xB4`, primary vtable `0x00C2EF9C`, `IEffectRegister` sub-vtable `0x00C2EF94`, ctor `0x00576A1B`, dtor `0x00575BEC` / `0x00575C1F`, deleting dtor `0x00576034` / `0x00576053` / `0x00575C4A`, RTTI `0x00E21DFC` -> `CGOBomberEffect` -> `CGameObject`) is the visual caster-overlay effect played on a bomber/boss when triggering the RPG Cross Bomb skill (`"RPG/SkillCrossBomb"`).
- **Inheritance (`0x00576A1B`):** Calls `CGOBomberEffect::CGOBomberEffect(this, owner, "RPG/SkillCrossBomb", 0)` (`0x00576189`), binding `"RPG/SkillCrossBomb"` (`0x00C2F83C`) with `persist_on_end = false` (`0`).
- **Virtual Behavior (`0x00C2EF9C`):** Inherits `CGOBomberEffect::Draw` (`0x00575295` at `+0x1C`) and `CGOBomberEffect::StepAnim` (`0x0057494E` at `+0x54`) directly — follows `owner` (`this+172`) each tick until `ANIM_END` (`2`), then deactivates (`SetValid(0)`).
- **Instantiation (`0x004449DA`, `0x004A3864`, `0x007B0093`, `0x007BC440`, `0x007CD9FB`):** Allocated across bomber variants when the Cross Bomb skill activates (`CGOBomber` / RPG / Boss / Zzolman bombers).

## Class / state (`CGORPGSkillCrossBomb` -> `GORPGSkillCrossBomb` in `Client/sim/bomb/gorpg_skill_cross_bomb.gd`)

Extends `GOBomberEffect` (`Client/sim/bomber/go_bomber_effect.gd`, which extends `GameObject`). Zero additional fields beyond `CGOBomberEffect` (`180` bytes).
Evidence: `0x00576A1B` (ctor), `0x00575BEC` / `0x00575C1F` (dtor), `0x00576034` / `0x00576053` / `0x00575C4A` (deleting dtors), `0x00576189` (`CGOBomberEffect`), `0x00C2EF9C` (vtable).

| Offset | Original Field | Type | Default (`0x00576A1B`) | Godot Property | Evidence |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `this+0x00..0xB3` | `CGOBomberEffect` (`CGameObject` + `effect_template`, `owner`, `persist_on_end`) | base (`180B`) | `sub_576189(this, a2, "RPG/SkillCrossBomb", 0)` | *(inherited)* | `0x00576A48` |

## Formulas and constants (with addresses)
1. **Constructor (`0x00576A1B`):**
   ```c
   std::string tpl("RPG/SkillCrossBomb");       // 0x576a34
   CGOBomberEffect::CGOBomberEffect(this, owner, tpl, 0); // 0x576a48
   *this = &CGORPGSkillCrossBomb::`vftable';    // 0x576a5d (0x00C2EF9C)
   ```
2. **Vtable (`0x00C2EF9C`):**
   - `+0x1C` (`Draw`): `0x00575295` (`CGOBomberEffect::Draw`).
   - `+0x54` (`StepAnim`): `0x0057494E` (`CGOBomberEffect::StepAnim`, follows `owner`, sets `valid = false` on `ANIM_END == 2`).

## Flow / state machine
- **Init -> Follow -> Deactivate:** Identical to `GOBomberEffect` (`effect_template = "RPG/SkillCrossBomb"`, `persist_on_end = false`).

## Enum mappings
- None.
- **R2 `view/` evaluation:** `No` `view/` adapter needed (`0x00575295` uses `CGameObject::Draw` with camera offset).

## Test vectors (source: code-evidence)
1. **Defaults (`0x00576A1B`):**
   - `var fx := GORPGSkillCrossBomb.new(owner)` -> `fx is GOBomberEffect == true`, `fx.effect_template == "RPG/SkillCrossBomb"`, `fx.persist_on_end == false`, `fx.owner == owner`.

## Functions covered (address list)
- `0x00576A1B` `CGORPGSkillCrossBomb::CGORPGSkillCrossBomb` (ctor)
- `0x00575BEC` / `0x00575C1F` `~CGORPGSkillCrossBomb` (dtor), `0x00576034` / `0x00576053` / `0x00575C4A` deleting dtors
- `0x00576189`, `0x00575295`, `0x0057494E` (inherited `CGOBomberEffect` methods)
- `0x00C2EF9C`, `0x00C2EF94` (vtables)

## UNKNOWN
- None (all fields and vtable slots verified in `.i64`).
