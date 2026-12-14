# Architecture Mapping: Original Client -> Godot 4.7

- **Analysis source (read-only):** `AnalizeVNClient/` (`ca_unpacked.exe.i64`, `ca.exe.c`) and `Client/Assets/` (`ca_class_registry_traced.json`, `ca_list_of_enums.json`)
- **Assets & Static Tables (read-only):** `res://Assets/` (`fx`, `charte`, `fxasset`, `emote`)
  - *Note:* `Client/Assets/.gdignore` is present so Godot does not import 334k+ raw assets into `.godot/`. Load JSON/XML/PNG/OGG directly at runtime via `FileAccess`, `Image.load_from_file()`, and `AudioStreamOggVorbis.load_from_file()`.
- **Target project:** `Client/project.godot` (Godot `4.7.2.stable`, `GL Compatibility`, nearest-neighbor filter); **language:** GDScript (static typing)

## Binary Provenance Check (2026-12-08)
- **IDB:** `AnalizeVNClient/ca_unpacked.exe.i64` (`imagebase=0x400000`, Hex-Rays ready, `strings_cache_size=13982`)
- **Verified matches across all 8 non-"Decompile Scan" families (`ca_class_registry_traced.json`, 304 classes total):**
  - `GameObject (Core)` (2): `0x0058D298` -> `sub_58D298` (`CGameObject` ctor, `??_7CGameObject@@6B@` `0x00C1118C`), `0x0089FBC3` (`CSensorTrigger` ctor, `0x00C77DF4`)
  - `GameObject (Tile)` (19): `0x005BEC86` -> `sub_5BEC86` (`CGOTile` ctor, `??_7CGOTile@@6B@` `0x00C369AC`, `off_C369A0`)
  - `GameObject (Entity)` (12): `0x005B6003` -> `sub_5B6003` (`CGOItem` ctor, `??_7CGOItem@@6B@` `0x00C35F64`, `off_C35F58`)
  - `GameObject (Bomber)` (15): `0x005A2D93` -> `sub_5A2D93` (`CGOBomber` ctor), `0x00971B9A` -> `sub_971B9A` (`CBomberAttr` ctor, `??_7CBomberAttr@@6B@` `0x00C83AEC`)
  - `GameObject (Bomb)` (88): `0x0058FFBE` / `0x0058FBC6` -> `CGOBomb` ctor/dtor (`??_7CGOBomb@@6B@` `0x00C33944`), `0x00579A67` (`CBombOwner` dtor, `??_7CBombOwner@@6B@` `0x00C2FB24`)
  - `Manager / System` (102): `0x0089EBDE` -> `sub_89EBDE` (`CItemAttr` dtor, `??_7CItemAttr@@6B@` `0x00C77D24`)
  - `Stage / Screen` (21): `0x006B3B7E` -> `sub_6B3B7E` (`CLobbyStage` dtor, `??_7CLobbyStage@@6B@` `0x00C52594`), `0x0070CBAF` (`CGameStage` ctor)
  - `UI Framework` (45): `0x00A705CC` -> `sub_A705CC` (`CUIDialog` init, `"Etc/Dlg_Opacity"`, `dword_E60810`)
- **IDA Notes for `/analyst`:**
  - `0x00442BF1` is mid-function inside `sub_44296B` (`CGOBomb`), and `0x004409CA` is `<no function>` (`retn 4` tail from an unpinned build note); use primary `< 0x00C00000` `.text` addresses.
  - Registry addresses `>= 0x01400000` (e.g. `0x01498FDE` in `CItemAttr`) are relocated duplicate copies referencing `MEMORY[0x100E2ED]`; always decompile the `< 0x00C00000` primary address.
  - `CGOTileBox`, `CGOTileBoxFixed`, and `CGOTileBoxMovable` share `0x00977FFB` in the registry (`CMapObjToTileInfo::LoadXML`); verify real `.i64` RTTI (`.?AVCGOTileFixedBox@@` `0x00E2FDF0`, `.?AVCGOTileMoveAbleBox@@` `0x00E30498`) instead of trusting shared registry addresses.
  - The 20 `addr: null` inferred registry entries are resolved via MSVC RTTI (`find_regex` `.?AVC...`), base-ctor inspection from derived classes, or string/UI-tag `xrefs_to` (`"CheckBox"`, `"ScrollBar"`, `"ItemSlot"`, `"MotionBlur/*"`, `"Wave/Item_CloneBomber"`, `"MapGroupVisible"`).

## Family-Level `sim/` + `view/` Layout
`Client/tools/sync_port_status.py` recursively scans `Client/sim/**/*.gd` and `Client/tests/**/*.gd` and tracks **one `# @orig_class:` per `.gd` file** (do NOT add a second `# @orig_class: CServerSyncTimer` to `sim/game_clock.gd`):
- **Core (existing root files):** `sim/game_object.gd`, `sim/sensor_trigger.gd`, `sim/game_clock.gd`, `sim/stage.gd`, `sim/game_stage.gd`, `sim/tile_grid.gd`, `sim/sim_enums.gd`; `view/catalog_db.gd`, `view/game_object_view.gd`.
- **Family subdirectories (remaining 300 classes, `view/` `<GDClass>View` adapters gated on `/analyst` parity proof):**
  - `sim/tile/<snake>.gd` (`CGOTile*`, `CComponentAddOnSpecialTile`, `CMapActionTileControl`) -> `view/tile/` only if mask/reactive parity exceeds `GameObjectView`.
  - `sim/entity/<snake>.gd` (`CGOItem*`, `CGOPet`, `CGOShip*`, `CGOMonster*`, `CGOEffect*`) -> `view/entity/` only if blend/HP-bar parity needed.
  - `sim/bomber/<snake>.gd` (`IBomberExternalContext`, `CBomberAttr*`, `CGOBomber*`, `CGOCharacter`, `CGOMotionBlur`, etc.) -> `view/bomber/go_bomber_view.gd`, `go_motion_blur_view.gd`.
  - `sim/bomb/<snake>.gd` (`CGOBomb*`, `CBombOwner*`, explosion/missile/RPG skills, mode bomber variants) -> `view/bomb/go_bomb_view.gd`, `go_bomb_explosion_view.gd`.
  - `sim/system/<snake>.gd` (`C*Man`, `C*Table`, `CMapAction`, `CMapAction*`, etc.) -> `view/system/` only for hardware/OS bridges (`sound_man_view.gd`, `input_man_view.gd`, `ime_man_view.gd`, `font_man_view.gd`, `window_man_view.gd`).
  - `sim/stage/<snake>.gd` (`C*Stage`) -> `view/stage/<snake>_view.gd` for concrete screen stages (`No` for `CSessionStage`, widget helpers).
  - `sim/ui/<snake>.gd` (`CUI*`, `CShop*`, `CShopAction*`, `*Dlg`, `CLoginScreen*`) -> `view/ui/<snake>_view.gd` for `Control`/dialog widgets (`No` for pure data/action models).
- **Tests & Specs:** `tests/<family>/test_<snake>.gd` (registered in `tests/run_tests.gd`) and `docs/migration/specs/<OrigClass>_spec.md`.

## Core Subsystems
- **Static Catalog (`CatalogDB`):**
  - Multi-Table `ObjectTable` indexed by `(table_name, id)` and unified `by_name` (priority: `fx` -> `charte` -> `fxasset` -> `emote/*`).
  - `bomber_attr.json`, `item_attr.json` (lowercase code lookup), `TileInfo/TileInfoList/data.xml` (52-byte little-endian hex), `map_group.json`, `map.json`.
  - `SoundTable` (sparse dict, clamp `vol_level <= 8` for `volume: null` e.g. ID `202`, case-insensitive path resolve).
  - `RPG/SkillTable` (strip `#` comments, sparse dict by `Type`, threshold lookup by `Level`).
  - Auto-generated enums in `res://data/enums/*.gd`.
- **Match Config (`ConfigLoader`):** Merges `extends` and resolves enum names/ints via `resolve_enum()`.
- **Simulation (`GameSim`, `TileGrid`, `GameObject`):** Pure `RefCounted` classes in `Client/sim/`, zero `Node`/`SceneTree` dependency.
- **Tick rate / update order:** **30 ms / tick (33.333 Hz)**, max `15` catch-up ticks per frame (`0x008E741D`, `0x008F2DE8`). Use fixed-step accumulator in `view/`.
- **Headless test command:**
  ```powershell
  Godot_v4.7.2-stable_win64_console.exe --headless --path Client --script res://tests/run_tests.gd
  ```

## Core Class Mapping
| Original class | Godot class (`sim/`) | Responsibility | Headless-testable? |
| :--- | :--- | :--- | :--- |
| `CGameObject` | `GameObject` | Position (`40*col`, `40*row+39`), `object_id`/`name`, state/frame animation, visibility | Yes |
| `CSensorTrigger` | `SensorTrigger` | Sensor/trigger mixin (`ESensorSuppressFlag`, embedded in `CGOBomb` et al.) | Yes |
| `CGameClock` / `CServerSyncTimer` | `GameClock` | `timeGetTime()` (`u32` ms) wrapper via `Time.get_ticks_msec()`, elapsed delta, server sync offset | Yes (injectable clock) |
| `CStage` | `Stage` | Base screen/stage lifecycle (`Enter`/`Exit`/`Update`, `EStageId`, modal/input/transition state) | Yes |
| `CGameStage` | `GameStage` | Active match stage lifecycle (`EGameRoundState`: Intro/Playing/SuddenDeath/Result, round timer) | Yes |
| `CMap` | `TileGrid` | 2D tile grid (`cols x rows`, `40x40` cells), `data.xml` 52-byte tile flags, walkability & box queries | Yes |
| `CGOBomber` | `GOBomber` | `CBomberAttr`, movement, bomb placement, items | Yes |
| `CGOBomb` | `GOBomb` | `owner_slot`, power, fuse ticks, explosion | Yes |

## Shared Bottom Navigation Bar (`CGlobalButtonDlg` -> `CACtrlGlobalBar`)
- **Original (`AnalizeVNClient/ca_unpacked.exe.i64`, `0x005E4572`, `0x00E30CD8`):**
  - `CGlobalButtonDlg` is a `CUIDialog` (`"Global Button Dialog"`) with rect `(0, 566, 800, 34)` (`dword_E30CD8`).
  - `GlobalUI/GlobalBar` (`0x005E56B1`) is a `2x14` (`offset: [-4, -6]`) marker sprite; the 800px bar frame art is baked into each `800x600` stage background (`SelectServerStage/CAStage_Renew`, `Lobby/CAStageRenew`, `Shop/Stage`), so `CACtrlGlobalBar` MUST keep `position = (0, 566)`, `size = (800, 34)` and NOT resize to `GlobalUI/GlobalBar`'s `14px` height.
  - Core buttons at local `y = 6` (screen `y = 572`, `h = 24`): `6000` `BtMenu` (`x=17, w=72`), `6001` `BtBack` (`x=101, w=31`), `6002` `BtShop` (`x=144, w=66`), `6003`/`6004` `BtSquare`/`BtLobby` (`x=222, w=69`), `6005` `BtUserMarket` (`x=296` or `212`, `w=38`), `6012` `BtMyitem` (`x=627, w=67`), `6013` `BtMessenger` (`x=706, w=31`), `6014` `BtExit` (`x=749, w=31`). `6009` (`Bt_IconHelp`) is inside `CGlobalButtonMenuDlg`, NOT on the bar at `x=662` (which overlaps `BtMyitem` `627..694`).
