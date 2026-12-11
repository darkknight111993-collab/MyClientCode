# `CRPGBombDecoItem`

## Behavior summary
`CRPGBombDecoItem` (`sizeof = 184` bytes / `0xB8`, primary vtable `0x00C78E3C`, ctor `0x008C8A78`, deleting dtor `0x008C8E44`, RTTI `0x00E4893C` -> `CRPGDecoItem` -> `CRPGItem`) represents an RPG inventory item that equips/unlocks a custom bomb skin (`bomb_deco_id` / item param stored at `this[45]`, `+180` in `CRPGDecoItem` `0x008C89BC`).
*(Note: `sub_14C2E78` in the bundle is a relocated copy above `0x01400000` — ignored per `R4`; primary code is `0x008C8A78` / `0x008C8E44` / `0x008CBEB1`.)*
- Instantiated by RPG item factory `sub_8CBEB1` (`0x008CBEB1`) when item category (`sub_414625(a1 + 20)`) equals `14` (`BOMB_DECO`), passing `(item_id, deco_param)` to `CRPGBombDecoItem(a2, a3)` (`0x008C8A78`).
- Inherits `CRPGItem` (`0x008C7C98`, storing `item_id` at `this[1]`, 3x `std::string` at `+8/+36/+64`, `this[23..35]`, and string at `+152`) and `CRPGDecoItem` (`0x008C89BC`, storing `deco_param` at `this[45]`).
- Virtual getters `0x008C8F2B` (`vtable+0x04`) and `0x008C8F5D` (`vtable+0x08`) return `this + 2` (`std::string` name/icon at `+8`) and `this + 9` (`std::string` resource/desc at `+36`).

## Class / state (`CRPGBombDecoItem` -> `RPGBombDecoItem` in `Client/sim/bomb/rpg_bomb_deco_item.gd`)

Extends `RefCounted` (`CRPGDecoItem`/`CRPGItem` fields inlined cleanly until `CRPGItem` base is ported in RPG milestone).
Evidence: Constructor `0x008C8A78`, `CRPGDecoItem` ctor `0x008C89BC`, `CRPGItem` ctor `0x008C7C98`, Deleting dtor `0x008C8E44`, `GetName` `0x008C8F2B`, `GetDesc` `0x008C8F5D`, Factory `0x008CBEB1`, vtable `0x00C78E3C`.

| Offset | Original Field | Type | Default (`0x008C7C98` / `0x008C89BC` / `0x008C8A78`) | Godot Property | Evidence |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `this+0x04` (`+1`) | `m_nItemId` | `int` | `a2` | `item_id: int = 0` | `0x008C7CA9`, `0x008CBEB1` |
| `this+0x08` (`+2..+8`) | `m_strName` | `std::string` | `""` | `item_name: String = ""` | `0x008C7CB7..C0`, `0x008C8F2B` |
| `this+0x24` (`+9..+15`) | `m_strResource` | `std::string` | `""` | `resource_key: String = ""` | `0x008C7CC6..CC`, `0x008C8F5D` |
| `this+0x40` (`+16..+22`) | `m_strExtra` | `std::string` | `""` | `extra_str: String = ""` | `0x008C7CD3..D9` |
| `this+0x6C..0x84` (`+27..+33`) | `m_obfAttrs[3]` | `obf_int[3]` | `0, 0, 0` | `attr_a: int = 0`, `attr_b: int = 0`, `attr_c: int = 0` | `0x008C7D05..22` |
| `this+0x98` (`+38..+44`) | `m_strTag` | `std::string` | `""` | `tag_str: String = ""` | `0x008C7D3D..4D` |
| `this+0xB4` (`+45`) | `m_nDecoId` | `int` | `a3` | `deco_id: int = 0` | `0x008C89E2`, `0x008CBEF3` |

## Formulas and constants (with addresses)
- Factory category discriminator (`0x008CBECA`): `category == 14` creates `184`-byte (`0xB8`) `CRPGBombDecoItem(item_id, deco_id)`.
- `get_name()` (`0x008C8F2B` `vtable+4`) returns `item_name` (`this+8`); `get_resource_key()` (`0x008C8F5D` `vtable+8`) returns `resource_key` (`this+36`).

## Flow / state machine
- **Factory Construction (`0x008CBEB1`):** category `14` -> `RPGBombDecoItem.new(item_id, deco_id)`.

## Enum mappings
- RPG item category `14` (`0x008CBECA`).

## Test vectors (source: code-evidence)
1. **Construction (`0x008C8A78`, `0x008CBEB1`):**
   - `RPGBombDecoItem.new(1001, 7)` -> `item_id == 1001`, `deco_id == 7`, `item_name == ""`, `resource_key == ""`.

## Functions covered (address list)
- `0x008C8A78` `CRPGBombDecoItem::CRPGBombDecoItem` (ctor), `0x008C8E44` deleting dtor
- `0x008C89BC` `CRPGDecoItem::CRPGDecoItem` (base ctor), `0x008C7C98` `CRPGItem::CRPGItem` (root ctor)
- `0x008C8F2B` `GetName` (`vftable+4`), `0x008C8F5D` `GetResourceKey` (`vftable+8`), `0x008CBEB1` `CreateRPGBombDecoItem`
- `0x00C78E3C` `??_7CRPGBombDecoItem@@6B@` (vtable, RTTI `0x00E4893C`)

## UNKNOWN
1. **UNKNOWN:** Additional virtual methods beyond slot `+0x08` on `0x00C78E3C` / `0x00C78DCC` (`CRPGDecoItem`) and whether `CRPGItem` (`this+23..26` `sub_A20910` 16-byte struct) stores equip timestamps or slot bounds.
2. **R2 `view/` evaluation:** `No` `view/` adapter needed (pure inventory item data).
