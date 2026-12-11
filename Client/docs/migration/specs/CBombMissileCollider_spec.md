# `CBombMissileCollider`

## Behavior summary
`CBombMissileCollider` (`sizeof = 8` bytes, primary vtable `0x00C5783C`, ctor `0x0073F4F3`, deleting dtor `0x00740218`, RTTI `0x00E3F380` -> `CNpcCollideStrategy` `0x00C576DC`) is the local collision strategy class instantiated inside `CNpcCollideStrategyFactory::CreateForBombMissile` (`0x0073F4F3`) for `CGONpcBombMissile*` (`this[1]`).
Its collision resolution method (`0x0073F521` at `vtable+0x10`) writes collision-result flag `*out_handled = 1`, checks `sub_76001C(missile)` (`IsValid/CanExplodeOnHit`), and if true triggers `sub_75C793(missile)` (missile detonation/hit handler). Vtable slots `+0x04`, `+0x08`, and `+0x0C` (`0x00952297`, `0x009522A6`, `0x009522B3` -> `9773747` = `0x009522B3`) are no-op stubs setting `*out = 0`.

## Class / state (`CBombMissileCollider` -> `BombMissileCollider` in `Client/sim/bomb/bomb_missile_collider.gd`)

Extends `RefCounted`.
Evidence: Constructor `0x0073F4F3`, Deleting dtor `0x00740218`, `OnCollide` `0x0073F521`, No-op stubs `0x00952297` / `0x009522A6`, vtable `0x00C5783C` (RTTI `0x00E3F380`).

| Offset | Original Field | Type | Default (`0x0073F4F3`) | Godot Property | Evidence |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `this+0x00` | `m_vftable` | `void**` | `0x00C5783C` | *(implicit)* | `0x0073F50C` |
| `this+0x04` (`[1]`) | `m_pMissile` | `CGONpcBombMissile*` | `missile` | `missile: RefCounted = null` | `0x0073F512`, `0x0073F533` |

## Formulas and constants (with addresses)
1. **Missile Collision Resolution (`0x0073F521` — vtable `+0x10`):**
   ```c
   int __thiscall OnCollide(CBombMissileCollider *this, int *out_handled, int target) {
     *out_handled = 1;                  // 0x73f52a
     int can_hit = sub_76001C(missile); // 0x73f533
     if (can_hit)
       return sub_75C793(missile);      // 0x73f53f
     return can_hit;
   }
   ```
2. **No-op Strategy Hooks (`0x00952297`, `0x009522A6`):**
   - `vtable+0x04`, `+0x08`: zero `*out` (`*a1 = 0`) and return.

## Flow / state machine
- **Factory (`0x0073F4F3`):** binds `missile` -> on tile/entity collision (`vtable+0x10` `0x0073F521`), sets `handled = true` and invokes missile hit/explode if `missile.can_detonate()` (`sub_76001C`).

## Enum mappings
- None.

## Test vectors (source: code-evidence)
1. **Missile Collision (`0x0073F521`):**
   - With `missile` where `can_detonate() == true`: `on_collide(target)` sets `handled == true` and calls `missile.on_impact()` (`sub_75C793`) once.
   - With `missile` where `can_detonate() == false`: `on_collide(target)` still marks `handled == true` without calling `on_impact()`.

## Functions covered (address list)
- `0x0073F4F3` `CBombMissileCollider::CBombMissileCollider` (`CreateForBombMissile` factory)
- `0x00740218` `~CBombMissileCollider` (deleting dtor, calls `0x00952290`)
- `0x0073F521` `CBombMissileCollider::OnCollide` (`vftable+0x10`)
- `0x00952297` / `0x009522A6` (base no-op strategy hooks)
- `0x00C5783C` `??_7CBombMissileCollider@...` (vtable, RTTI `0x00E3F380`)

## UNKNOWN
1. **UNKNOWN:** Exact condition inside `sub_76001C` and detonation effect inside `sub_75C793` on `CGONpcBombMissile` (covered in M5 `CGONpcBombMissile_spec.md`).
2. **R2 `view/` evaluation:** `No` `view/` adapter needed (pure collision strategy).
