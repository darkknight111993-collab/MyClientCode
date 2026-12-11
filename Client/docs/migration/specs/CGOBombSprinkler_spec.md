# `CGOBombSprinkler`

## Behavior summary
`CGOBombSprinkler` (`sizeof = 380` bytes / `0x17C`, primary vtable `0x00C5A874`, `IEffectRegister` sub-vtable `0x00C5A868`, `CBombOwner` sub-vtable `0x00C5A84C`, `IGridBaseBombUseAbleObject` sub-vtable `0x00C5A774`, ctor `0x0075244F`, dtor `0x007524C2`, deleting dtor `0x007525E7`/`0x007525B7`/`0x0075271C`, RTTI `0x00E40FF8`) is a **map-level bomb spawner/sprinkler entity**, NOT a subclass of `CGOBomb`.
- **Multiple Inheritance (`0x0075244F`):** Inherits **`CGameObject`** at `this+0` (`sub_58D298(this)`) and **`CBombOwner`** at `this+144` / `+0x90` (`sub_579BFF(this + 36, a2)`). *(Note: bundle note listing `CGOBomb` as base was wrong; `0x00752460` + `0x00752472` prove `CGameObject` + `CBombOwner`.)*
- **Role in Modes (`0x006E1D5E`, `0x006E5AC2`, `0x00866A7C`):** Instantiated (`0x17C` bytes) as the stage's environmental bomb-dropper (`this[4]`), with its `CBombOwner` subobject (`this + 144`) wired into `CGameStage` (`0x006E1DA4`, `0x00866AC2`), initialized via `IGridBaseBombUseAbleObject` (`+0x98`) with `owner_slot = 114` (monster mode `0x006E1DC0`) or `0` (square mode `0x00866AE3`), and bound to `"Tile12_Static/Truck00"` (`0x006E1DDB`).
- **Virtual Overrides (`0x00C5A874`, `0x00C5A84C`):**
  - `CGameObject` `+0x1C` (`0x00752562`): no-op render (`nullsub_1988`), because sprinkler bombs themselves are `CGOBomb` instances inside `bomb_owner`'s pool (`"Bomb/SprinklerBomb"`).
  - `CBombOwner` `+0x0C` (`0x00579E30`): spawns a bomb via `CBombOwner::FindAndFillFreeBombSlot` (`0x00578A16`), activates it (`0x00579B97`), and plays placement SFX (`0x005781AA`).

## Class / state (`CGOBombSprinkler` -> `GOBombSprinkler` in `Client/sim/bomb/go_bomb_sprinkler.gd`)

Extends `GameObject` (`Client/sim/game_object.gd`) and composes `var bomb_owner: BombOwner` (`Client/sim/bomb/bomb_owner.gd`), exposing `get_bomb_owner() -> BombOwner` and forwarding `try_place_bomb` / `allocate_bomb_pool` / `reset_all_bombs` / `set_bomb_stats` to `bomb_owner`.
Evidence: `0x0075244F` (ctor), `0x007524C2` (dtor), `0x006E1D5E` / `0x00866A7C` (callers), `0x00C5A874` / `0x00C5A84C` (vtables).

| Offset | Original Field | Type | Default (`0x0075244F`) | Godot Property | Evidence |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `this+0x00..0x8F` | `CGameObject` | base (`144B`) | `sub_58D298(this)` | *(inherited)* | `0x00752460` |
| `this+0x90..0x17B` (`+36..+94`) | `CBombOwner` | base (`236B`) | `sub_579BFF(this+36, a2)` | `bomb_owner: BombOwner` | `0x00752472`, `0x007524FA` |

```c
// 0x0075244F CGOBombSprinkler::CGOBombSprinkler
_DWORD *__thiscall sub_75244F(_DWORD *this, int a2) {
  sub_58D298(this);                            // 0x752460: CGameObject
  sub_579BFF(this + 36, a2);                   // 0x752472: CBombOwner at +144 (+0x90)
  *this = &CGOBombSprinkler::`vftable';        // 0x75247b (0x00C5A874)
  this[2] = &CGOBombSprinkler::`vftable';      // 0x752481 (0x00C5A868)
  this[36] = &CGOBombSprinkler::`vftable';     // 0x752488 (0x00C5A84C)
  this[38] = &CGOBombSprinkler::`vftable';     // 0x752492 (0x00C5A774)
  return this;
}
```

## Formulas and constants (with addresses)
- Total object size: `144 (CGameObject) + 236 (CBombOwner) = 380` bytes (`0x17C` at `0x006E1D7A`, `0x00866A99`).
- Stage wiring (`0x006E1DC0..DB`, `0x00866AE3..01`): sets `owner_slot` (`114` or `0`) and template `"Tile12_Static/Truck00"` via `CBombOwner`'s `IGridBaseBombUseAbleObject` interface (`+8`).

## Flow / state machine
- **Init:** `GOBombSprinkler.new(stage)` initializes `GameObject` base + `BombOwner.new(stage)`.
- **Render (`0x00752562`):** No-op (`nullsub_1988`) — visual bombs come from `bomb_owner.bomb_pool`.
- **Spawn (`0x00579E30`):** Delegates bomb placement through `bomb_owner`.

## Enum mappings
- Inherits `CBombOwner` enums (`GameplayEnums.ESoundId` via `0x005781AA`).
- **R2 `view/` evaluation:** `No` `view/` adapter needed (`0x00752562` render slot is a no-op; spawned bombs use `GOBomb` / `GOBombView`).

## Test vectors (source: code-evidence)
1. **Composition & Defaults (`0x0075244F`):**
   - `var s := GOBombSprinkler.new(null)` -> `s is GameObject == true`, `s.get_bomb_owner() is BombOwner == true`, `s.get_bomb_owner().bomb_deco_id == 1`, `s.get_bomb_owner().stage_limit == 20`.
2. **Owner Forwarding (`0x006E1D5E`, `0x00579E30`):**
   - `s.get_bomb_owner().allocate_bomb_pool(2)` -> `s.get_bomb_owner().bomb_pool.size() == 2`.

## Functions covered (address list)
- `0x0075244F` `CGOBombSprinkler::CGOBombSprinkler` (ctor), `0x007524C2` `~CGOBombSprinkler` (dtor)
- `0x007525B7` / `0x0075271C` (`0x00752724`) scalar deleting dtor thunks
- `0x00752562` `Render` (`nullsub_1988`, no-op)
- `0x00579E30` `CBombOwner::SpawnAndPlaySfx` (shared virtual slot `+0x0C` on `0x00C5A84C`)
- `0x006E1D5E`, `0x00866A7C` (stage callers allocating `0x17C` bytes and wiring `+144`)
- `0x00C5A874`, `0x00C5A868`, `0x00C5A84C`, `0x00C5A774` (vtables)

## UNKNOWN
1. **UNKNOWN:** Exact implementations of `0x00CC59E8` / `0x00CC5988` / `0x00CC594C` in `0x00C5A874`+`0x84`/`+0x8C` and `0x00C5A84C`+`0x18` (appear to be `.rdata` RTTI/pointer or pure/stub slots; non-blocking for `GameObject` + `BombOwner` forwarding).
