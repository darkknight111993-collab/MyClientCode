# `CBombOwner`

## Behavior summary
`CBombOwner` (`sizeof = 236` bytes / `0xEC`, primary vtable `0x00C2FB24`, `IGridBaseBombUseAbleObject` sub-vtable `0x00C2FA4C`, ctor `0x00579BFF`, dtor `0x00579A67`, RTTI `0x00E225BC`) manages bomb ownership, active bomb pool (`CGOBomb*[]`), bomb count & power caps, owner skin/deco ID, and bomb-spawning logic for bombers (`CGOBomber` embeds it at `+1288`), monsters (`CBombOwnerMonster`), trucks/spawners (`CBombOwnerNotBomber`, `CGOBombSprinkler`), and domino bombs (`CBombOwnerDomino`).
- **Bomb Pool (`0x00577AD6`, `0x00577B50`, `0x00577B96`):** Allocates `pool_size` (`this[18]`) `CGOBomb` instances (`0x228` = `552` bytes each via `sub_58FFBE`), binds each bomb's stage pointer (`sub_58FA55`) and `"Bomb/BasicBomb"` template.
- **Stats & Clamping (`0x005787AE`):** Sets obfuscated `(cur_count, max_count, cur_power, max_power)` at `+26..+35` (dwords) and clamps `cur_count <= max_count` and `cur_power <= max_power`.
- **Bomb Reset (`0x005785B1`):** Zeroes active placed count `this[20]`, clears `this+23`, and calls `sub_59028D(bomb, a2)` across all `pool_size` bombs.
- **TrySpawnBomb (`0x00578A16` -> `0x00579DC0` -> `0x00579B97` + `0x005781AA`):** Scans `this[20]` (`max_active_bombs`?) slots in `this[19]` for an inactive bomb (`!IsValid(b) && !sub_59111A(b)`), populates bomb init packet/descriptor (`owner_id`, `(row, col)`, `bomb_deco_id` at `+6`, `flags` `(special ? 24 : 0) | (bomb_type == 2 ? 4 : 0) | (this[24] == 1 ? 0x20 : 0)`), initializes the bomb (`sub_5902AB`, `vtable+148`, `vtable+92` with `sub_57997C`), and plays bomb-place SFX (`334` for type `9`, `355` for type `16`, `9` otherwise).

## Class / state (`CBombOwner` -> `BombOwner` in `Client/sim/bomb/bomb_owner.gd`)

Extends `IGridBaseBombUseAbleObject` (`Client/sim/bomb/i_grid_base_bomb_use_able_object.gd`).
Evidence: Constructor `0x00579BFF`, Destructor `0x00579A67`, `AllocatePool` `0x00577AD6`, `ResetBombs` `0x005785B1`, `SetStats` `0x005787AE`, `TrySpawnBomb` `0x00578A16`, `SpawnAndPlaySfx` `0x00579DC0`/`0x00579B97`/`0x005781AA`, vtable `0x00C2FB24`.

| Offset | Original Field | Type | Default (`0x00579BFF`) | Godot Property | Evidence |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `this+0x08` (`+2`) | `IGridBaseBombUseAbleObject` | vtable `0x00C2FA4C` | base interface | *(inherited)* | `0x00579C2F` |
| `this+0x0C..0x18` (`+3, +6`) | `m_nOwnerSlot`, `m_nBombDecoId` | `obf_int` x2 | `0, 1` (`sub_4419FE`) | `owner_slot: int = 0`, `bomb_deco_id: int = 1` | `0x00579C36..44`, `0x00578B24` |
| `this+0x24..0x3C` (`+9, +12, +15`) | `m_nAuxA, m_nFlag12, m_nAuxB` | `obf_int` x3 | `0, 0, 0` | `aux_flag_a: int = 0`, `owner_flags: int = 0` | `0x00579C51..6B`, `0x00579D8E` |
| `this+0x48` (`+18`) | `m_pStage` | `CGameStage*` | `a2` | `stage: RefCounted` | `0x00579C7B` |
| `this+0x4C..0x54` (`+19, +20, +21`) | `m_ppPool, m_nPoolCap, m_nMapWidth?` | `CGOBomb**, int, int` | `0, 0, (stage ? sub_6E3D95 : 20)` | `bomb_pool: Array`, `active_cap: int = 0`, `stage_limit: int = 20` | `0x00579C7E`, `0x00579D28..3C`, `0x00578A3A` |
| `this+0x58, 0x5C` (`+22, +23`) | `m_nPlaceParamA, m_nActivePlaced` | `int, obf_int` | `0, 0` (`sub_5785BE` / `sub_579BC9`) | `place_param: int = 0`, `active_placed: int = 0` | `0x00579BC9`, `0x005785C9` |
| `this+0x60` (`+24`) | `m_bExtraFlag24` | `int` | `0` | `extra_flag_24: int = 0` | `0x00578AD2` |
| `this+0x64..0xAC` (`+25..+43`) | `cur/max bomb_count, cur/max power, etc.` | `obf_int[7]` | `0, 1, 1, 1, 1, 0, 14` | `cur_bombs: int = 1`, `max_bombs: int = 1`, `cur_power: int = 1`, `max_power: int = 1`, `default_fuse: int = 14` | `0x00579D48..85`, `0x005787AE` |
| `this+0xB8` (`+46`) | `m_timerOrCounter` | `sub_57821A` (`12B`) | `-1` | `cooldown_timer: int = -1` | `0x00579CEC` |
| `this+0xC4, 0xD0, 0xE0` (`+49, +52, +56`) | `m_ownerList, m_auxList` | timer/list structs | `sub_4450F8` / `sub_5799FC` | *(internal bomb tracking)* | `0x00579CFB..1C` |

## Formulas and constants (with addresses)
1. **Stat Clamping (`0x005787AE`):**
   - `cur_bombs = min(cur_bombs, max_bombs)` (`0x005787FA..811`).
   - `cur_power = min(cur_power, max_power)` (`0x00578820..836`).
2. **Spawn Descriptor Bitmask (`0x00578AAF..D4`):**
   - `flags = 0`
   - `if is_special_flag(): flags = 24` (`0x18`)
   - `if bomb_type == 2: flags |= 4`
   - `if extra_flag_24 == 1: flags |= 0x20`
3. **Bomb Place SFX Selection (`0x005781AA`):**
   - Requires `owner_id >= 0`: `bomb_type == 9` -> SFX `334`; `bomb_type == 16` -> SFX `355`; else -> SFX `9`.
4. **Overlap / Placement Rect Check (`0x0057AE0A` / `0x0057AE30` `vtable+12`):**
   - Tests intersection of `(int(pos_x), int(pos_y))` against `this+60` (`+15` dwords).

## Flow / state machine
- **Init (`0x00579BFF`):** defaults `(cur_bombs=1, max_bombs=1, cur_power=1, max_power=1, bomb_deco_id=1, fuse=14)`, binds `stage`.
- **Allocate (`0x00577AD6`):** allocates `a2` `GOBomb` instances (`0x228` bytes each), attaches `"Bomb/BasicBomb"`.
- **Spawn (`0x00579DC0` -> `0x00578A16`):** finds first free slot (`!is_valid && !sub_59111A`), configures spawn struct `v6`, activates bomb (`0x00579B97`), plays SFX (`0x005781AA`).

## Enum mappings
- `GameplayEnums.ESoundId` (`9`, `334`, `355` in `0x005781AA`).

## Test vectors (source: code-evidence)
1. **Default Constructor (`0x00579BFF`):**
   - `BombOwner.new(null)` -> `bomb_deco_id == 1`, `cur_bombs == 1`, `max_bombs == 1`, `cur_power == 1`, `max_power == 1`, `stage_limit == 20`.
2. **Stat Clamp (`0x005787AE`):**
   - `set_bomb_stats(5, 3, 8, 6)` -> `cur_bombs == 3`, `max_bombs == 3`, `cur_power == 6`, `max_power == 6`.
3. **Pool Allocation (`0x00577AD6`):**
   - `allocate_bomb_pool(4)` -> `bomb_pool.size() == 4`.

## Functions covered (address list)
- `0x00579BFF` `CBombOwner::CBombOwner` (ctor), `0x00579A67` `~CBombOwner` (dtor)
- `0x00577AD6` `AllocateBombPool`, `0x00577B50` `FreeBombPool`, `0x00577B96` `GetBombPool`
- `0x005785B1` `ResetAllBombs`, `0x005787AE` `SetBombStats`, `0x00578A16` `FindAndFillFreeBombSlot`
- `0x00579DC0` (`0x00579E1A`) `TryPlaceBomb`, `0x00579B97` `ActivateBomb`, `0x005781AA` `PlayPlaceSfx`
- `0x0057AE0A` (`0x0057AE30`) `HitTest`, `0x00578DD5` (`0x00578DEA`) `HasActiveCooldown`
- `0x00C2FB24` `??_7CBombOwner@@6B@` (vtable), `0x00C2FA4C` (interface sub-vtable)

## UNKNOWN
1. **UNKNOWN:** Exact fields inside `sub_5798A2` (`+208`, called by `sub_57997C`) and `sub_57821A` (`+184`, obfuscated timer at `+46`), plus exact meaning of `sub_59111A` (`!IsExploding()` or `!IsPending()`).
2. **R2 `view/` evaluation:** `No` `view/` adapter needed (pure ownership controller).
