# CORE-001 Evidence: `CGameStage::CreateStrategy` (`sub_700F05`)

- **ID:** `CORE-001`
- **Target C Symbol:** `CGameStage::CreateStrategy` @ `0x00700F05`
- **IDB:** `AnalizeVNClient/ca_unpacked.exe.i64` (imagebase `0x400000`)
- **Godot Target:** `Client/sim/game_stage.gd` (`create_strategy_c`, `is_mon_season2_theme`)
- **Parity Test:** `Client/tests/parity/test_core_001.gd`

## Recovered Pseudocode Summary (`0x00700F05`)

1. Calls `sub_8EA0E1((_DWORD *)dword_E60884)` (`0x00700F19`), which sets `dword_E60884[79] = 0` and invokes `sub_8EA0A4(this, 0..2)`.
2. Sets local flag `v9 = 0` (`0x00700F26`).
3. Checks `sub_8E78DB(dword_E60884) == 17` (`dword_E60884[228]`, `cpp_game_type`):
   - `this[5417] = sub_7E6E28()` -> `CRPGGameStrategy` (alloc `3100`, ctor `sub_7EBA6D`)
   - `sub_683272(this, 25, 413, 442, 66, ..., 27, 481, 570, 12, ...)` -> `chat_rect = (25, 413, 442, 66)`, `chat_input_rect = (27, 481, 570, 12)`
   - `sub_67BE81(this, 145, 7, 565, 12)` -> `notice_rect = (145, 7, 565, 12)`
   - `this[5473] = sub_A28C50(..., "RPG/RPG_ChatBg", 0, 0, 0)` -> `chat_bg_asset = "RPG/RPG_ChatBg"`
   - Sets `v9 = 1` and jumps to `LABEL_18`.
4. Otherwise reads map theme:
   - `v3 = sub_6DC025(dword_E60930)` (map index via `sub_414543((int)this + 84)`)
   - `v8 = sub_6DC339(dword_E60930, v3)` (`*(uint8 *)(entry + 41)`, or `0` if out of bounds)
5. Checks `sub_8E7E3F(dword_E60884)` (`dword_E60884[84]`, `is_bonus_stage`):
   - If non-zero: `strategy = sub_7E6DBD()` -> `CNormalGameStrategy(0)` (alloc `2356`, ctor `sub_7E9613(v0, 0)`), `v9 = 0`.
6. Else checks `cpp_game_type == 18 || cpp_game_type == 21 || cpp_game_type == 25`:
   - `strategy = sub_7E6DF2()` -> `CNormalGameStrategy(1)` (alloc `2356`, ctor `sub_7E9613(v0, 1)`), `v9 = 0`.
7. Else checks `sub_988CCC(v8)` (`0x00988CCC`: `return a1 == 113 || a1 == 115;`):
   - `this[5417] = sub_7E6E5C()` -> `CMonSeason2GameStrategy` (alloc `4304`, ctor `sub_7E7BA1`)
   - If `sub_99AEE3(dword_E60880) <= 1` (`local_player_count <= 1`):
     - `chat_rect = (25, 457, 442, 66)`, `chat_input_rect = (27, 525, 570, 12)`
   - Else:
     - `chat_rect = (25, 442, 442, 66)`, `chat_input_rect = (27, 500, 570, 12)`
   - `sub_67BE81(this, 145, 7, 462, 12)` -> `notice_rect = (145, 7, 462, 12)`
   - Does not assign `this[5473]` (`chat_bg_asset = ""`)
   - Sets `v9 = 1` and jumps to `LABEL_18`.
8. Else checks `v8 == 114`:
   - `strategy = sub_7E6E90()` -> `CConfusedFightGameStrategy` (alloc `2408`, ctor `sub_7E6807`), `v9 = 0`.
9. Else:
   - `strategy = sub_7E6DBD()` -> `CNormalGameStrategy(0)`, `v9 = 0`.
10. `LABEL_18` (`0x007011B1`):
    - Calls `strategy->vtable[1](strategy, this)` (offset `+4`):
      - `CNormalGameStrategy` (`0xC6BD28`): `0x7EA6C9`
      - `CConfusedFightGameStrategy` (`0xC6B8B0`): `0x7EA6C9`
      - `CRPGGameStrategy` (`0xC6BEC0`): `0x7EC880`
      - `CMonSeason2GameStrategy` (`0xC6BB40`): `0x7E87BF`
11. If `!v9`:
    - `sub_683272(this, 25, 463, 442, 66, ..., 25, 539, 438, 12, ...)` -> `chat_rect = (25, 463, 442, 66)`, `chat_input_rect = (25, 539, 438, 12)`
    - `sub_67BE81(this, 647, 38, 140, 12)` -> `notice_rect = (647, 38, 140, 12)`

## Callees Verified

| Symbol | Address | Purpose |
| --- | --- | --- |
| `sub_8EA0E1` | `0x8EA0E1` | Clears `dword_E60884[79]` and loops `sub_8EA0A4(this, 0..2)` |
| `sub_8E78DB` | `0x8E78DB` | Returns `dword_E60884[228]` (`cpp_game_type`) |
| `sub_8E7E3F` | `0x8E7E3F` | Returns `dword_E60884[84]` (`is_bonus_stage`) |
| `sub_6DC025` | `0x6DC025` | Current map index on `dword_E60930` (`+84`) |
| `sub_6DC339` | `0x6DC339` | Reads map theme byte at `*(uint8 *)(entry + 41)`, `0` if out of range |
| `sub_988CCC` | `0x988CCC` | `a1 == 113 || a1 == 115` (`IsMonSeason2Theme`) |
| `sub_99AEE3` | `0x99AEE3` | Local player count on `dword_E60880` (`+12`) |
| `sub_7E6E28` | `0x7E6E28` | Factory for `CRPGGameStrategy` (`sub_7EBA6D`, size `3100`) |
| `sub_7E6DF2` | `0x7E6DF2` | Factory for `CNormalGameStrategy(1)` (`sub_7E9613`, size `2356`) |
| `sub_7E6DBD` | `0x7E6DBD` | Factory for `CNormalGameStrategy(0)` (`sub_7E9613`, size `2356`) |
| `sub_7E6E5C` | `0x7E6E5C` | Factory for `CMonSeason2GameStrategy` (`sub_7E7BA1`, size `4304`) |
| `sub_7E6E90` | `0x7E6E90` | Factory for `CConfusedFightGameStrategy` (`sub_7E6807`, size `2408`) |
| `sub_683272` | `0x683272` | Sets chat box (`this[3570..3577]`) and chat input box (`this[4014..4017]`) rects |
| `sub_67BE81` | `0x67BE81` | Sets notice rect (`this[4045..4048]`) and `this[4044] = width` |

## Cross-References

- `0x00700F05` referenced at `0x00C557B4` (data/vtable entry of `CGameStage`).

## Gaps / Out-of-Scope Notes

- No `MISSING_SYMBOL` or `UNKNOWN_FIELD` blocks `create_strategy_c` factory selection or HUD layout rects.
- `sub_8EA0E1` global reset on `dword_E60884` is external global state not owned by `GameStage.create_strategy_c`.
- Strategy vtable `+4` init methods (`0x7EA6C9`, `0x7EC880`, `0x7E87BF`) are owned by `MODE-001`..`MODE-004`.
- `sub_683272` widget styling flags (`0x400000`, `dword_EEEBD8`, `dword_EEEBDC`, etc.) are UI rendering parameters outside `GameStage`'s headless simulation state.
