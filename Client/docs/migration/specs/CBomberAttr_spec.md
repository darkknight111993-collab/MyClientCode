# `CBomberAttr`

## Behavior summary
`CBomberAttr` (singleton `dword_E60844`, primary vtable `0x00C83AEC`, secondary vtable `0x00C83AE4`, inherits `TSingleton<CBomberAttr>`, RTTI `0x00CDA2DC`) parses and stores the encrypted `Attr/BomberAttr` table (`0x0097124A`) plus 5 game-mode stat progression tables (`0x0097CD2A`).
For each of up to `43` character slots (`stride = 412` bytes / `103` dwords at `this+36..+4464`), `Load` (`0x0097124A`) reads resource prefixes (`"Prepare/%s"` skipping `"Char/"` prefix, while `"<raw_name>_Display"`, `"<raw_name>_Portrait"`, `"<raw_name>_Emotion"` copy full `raw_name`), character category (`1..6`), and obfuscated `(base_bomb_count, max_bomb_count, base_water_len, max_water_len, base_speed, max_speed)` with `max_water_len` clamped `<= 10` (`0x009714CF`).
*(Note: `sub_156BF9A` / `sub_156C0D5` in the bundle are relocated copies above `0x01400000` — ignored per `R4`; primary code is `0x00971B9A` / `0x00971CD5` / `0x0097124A` / `0x0097CD2A`.)*

## Class / state (`CBomberAttr` -> `BomberAttr` in `Client/sim/bomber/bomber_attr.gd`)

Extends `RefCounted`.
Evidence: Constructor `0x00971B9A`, Destructor `0x00971CD5`, `Load` `0x0097124A`, `InitModeTables` `0x0097CD2A`, `InitSlotTable` `0x009710C1`, `InitExtraTables` `0x0097111F`, `InitUpgradeHelper` `0x0096EEFB`, vtable `0x00C83AEC`.

| Offset | Original Field | Type | Default (`0x00971B9A` / `0x0097124A`) | Godot Property | Evidence |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `this+0x0C..0x8F` (`+3..+33`) | `m_categoryCounts[7]`, `m_categoryStarts[4]` | obf `int[11]` | `0` x7, `-1` x4 (`+16`, `10`, `20`, `8` defaults) | `category_counts: Array[int]`, `category_starts: Array[int]` | `0x0097125E..BE`, `0x00971553..BA` |
| `this+0x90..` (`+36`, `43 * 412B`) | `m_charAttrs[43]` | `BomberSlot[43]` | zeroed in `Load` (`stride 103 dwords`) | `char_attrs: Array[Dictionary]` | `0x009710C1`, `0x009713E2..50D` |
| `char+52..+100` (dwords) | `prepare/display/portrait/emotion` | `std::string[4]` | `"Prepare/<after_slash>"`, `"<raw>_Display"`, `"<raw>_Portrait"`, `"<raw>_Emotion"` | `prepare_path`, `display_path`, `portrait_path`, `emotion_path` | `0x00971401..67` |
| `char+116` (dword) | `m_nCategory` | `int` (`1..6`) | `0` | `category: int` | `0x00971472`, `0x00971520` |
| `char+117..+132` (dwords) | `base/max bomb, water, speed` | `obf int[6]` | `0` (`max_water <= 10`) | `base_bomb_count`, `max_bomb_count`, `base_water_len`, `max_water_len`, `base_speed`, `max_speed` | `0x00971485..ED` |
| `char+135..+137` (dwords) | `m_nExtra[3]` | `int[3]` | `0` | `extra_fields: Array[int]` | `0x009714F5..507` |
| `char+138` (dword) | `m_bLoaded` | `int` (`bool`) | `0` (`1` when parsed) | `loaded: bool` | `0x00971315`, `0x0097150D` |
| `this+0x45C4..` (`+4465`, `+4852`) | `m_extraPairTables[2][43]` | `36B * 43` | zeroed in `Load` | `extra_pair_tables: Array` | `0x0097111F`, `0x00971317..28` |
| `this+0x51DC..` (`+5239`) | `m_modeStatTables[5]` | `5 * 912B` + thresholds | `[100, 1000, 5000, 7000, 4]` | `mode_tables: Array`, `tier_thresholds: Array[int]` | `0x0097CD2A`, `0x0097D5CF..D9` |
| `this+0x63C0` (`[6384]`) | `m_pUpgradeData` | `6048B` struct | `sub_96EEFB` (`20..39` slots) | *(upgrade table ref)* | `0x00971CA1..BB`, `0x0096EEFB` |

## Formulas and constants (with addresses)
1. **Binary Record Stride (`0x00971397..0x0097151D` in `Load`):**
   - Each `"Attr/BomberAttr"` entry has `name_len` (`u32`, must be `1..53`), `raw_name` (`char[name_len]`), followed by `11` `int32` values (`44` bytes): `[char_id, category, base_bomb, max_bomb, base_water, max_water, base_speed, max_speed, extra0, extra1, extra2]`.
   - Path formatting (`0x009713D0..0x00971467`): ONLY `prepare_path` skips `"Char/"` (`v24 = strchr(raw_name, '/')`, formats `"Prepare/%s"` with `v24 + 1` -> `"Prepare/C00"` at `0x00971401`); `emotion_path`, `display_path`, and `portrait_path` copy full `raw_name` + suffix (`"Char/C00_Emotion"`, `"Char/C00_Display"`, `"Char/C00_Portrait"` at `0x00971422..67`).
   - `max_water_len` clamp (`0x009714C5..CF`): `if (max_water_len > 10) max_water_len = 10;`.
2. **Category Start & Total Counts (`0x00971520..0x009715D2`):**
   - `category == 1`: if `category_starts[0] < 0`, sets `category_starts[0] = category_counts[1] + 16` (`0x009715BA`) **BEFORE** incrementing `category_counts[1] += 1` (`sub_445516(this + 6)` at `0x009715C2`) — so the first category-1 entry sets `category_starts[0] = 16` and `category_counts[1] = 1`.
   - `category == 2`: increments `category_counts[2]` (`this+9`); if `category_starts[1] < 0`, sets `category_starts[1] = 10` (`0x00971598`).
   - `category == 3`: increments `category_counts[3]` (`this+12`); if `category_starts[2] < 0`, sets `category_starts[2] = 20` (`0x0097157D`).
   - `category == 4`: increments `category_counts[4]` (`this+15`, `0x0097155F`).
   - `category == 5`: increments `category_counts[5]` (`this+18`); if `category_starts[3] < 0`, sets `category_starts[3] = 8` (`0x0097155D`).
   - `category == 6`: increments `category_counts[6]` (`this+21`, `0x00971536`).
   - For **every** parsed record (`0x009715C7`), increments `category_counts[0] += 1` (`this+3`) as the total record count.
3. **Mode Thresholds (`0x0097D5CF..D9` in `sub_97CD2A`):**
   - `tier_thresholds = [100, 1000, 5000, 7000]` with count `4`.
   - Stat cell defaults (`sub_97CA23` at `0x0097CA23`): `(slot_idx, min_val, max_val, cap=0|32)`.

## Flow / state machine
- **Singleton Init (`0x00971B9A`):** Constructs `43` char slots, two `43`-entry aux arrays, `5` mode tables (`sub_97CD2A`), and `6048`-byte upgrade struct (`sub_96EEFB`).
- **Load (`0x0097124A`):** Resets counters/arrays, parses `"Attr/BomberAttr"` records into `char_attrs[char_id]` (for `0 <= char_id < 43`).

## Enum mappings
- `GameplayEnums.ECharacterId` (`CHAR_C00=0..`, up to `43` character slots).

## Test vectors (source: code-evidence)
1. **Default Constructor (`0x00971B9A`):**
   - `BomberAttr.new()` -> `char_attrs.size() == 43`, `tier_thresholds == [100, 1000, 5000, 7000]`.
2. **Max Water Length Clamp, Paths & Category Counts (`0x009713D0..0x009715D2`):**
   - Loading record `[name="Char/C00", char_id=0, category=1, base_bomb=1, max_bomb=6, base_water=1, max_water=15, base_speed=5, max_speed=9, 0, 0, 0]` -> `max_water_len == 10`, `prepare_path == "Prepare/C00"`, `display_path == "Char/C00_Display"`, `portrait_path == "Char/C00_Portrait"`, `emotion_path == "Char/C00_Emotion"`, `category_starts[0] == 16`, `category_counts[1] == 1`, `category_counts[0] == 1`, `loaded == true`.

## Functions covered (address list)
- `0x00971B9A` `CBomberAttr::CBomberAttr` (ctor), `0x00971CD5` `~CBomberAttr` (dtor)
- `0x0097124A` `CBomberAttr::Load` (`"Attr/BomberAttr"`)
- `0x009710C1` `InitSlotTable`, `0x0097111F` `InitExtraTables`, `0x0097CD2A` `InitModeTables`, `0x0097CA23` `InitStatEntry`, `0x0096EEFB` `InitUpgradeTable`
- `0x00C83AEC` `??_7CBomberAttr@@6B@` (vtable)

## UNKNOWN
1. **UNKNOWN:** Decrypted production rows of `Attr/BomberAttr` (not yet present as JSON under `Client/data/`); `BomberAttr` implements the exact `0x0097124A` parser/storage schema and default mode tables `0x0097CD2A`.
2. **R2 `view/` evaluation:** `No` `view/` adapter needed (pure data table).
