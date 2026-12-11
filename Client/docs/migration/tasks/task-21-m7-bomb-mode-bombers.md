# Task 21: Milestone M7 — `GameObject (Bomb)` Part 4: Mode, Hero, Square, Captain & RPG Bombers (19 Classes)

## Scope & Sequential Class Order (`R4`)
Port all 19 classes of Milestone **M7** in strict topological dependency order (disjoint from M1–M6 files). IDA verification (`session_id: "9a95e716"`) confirmed 5 distinct base-class branches across M7 (`CGOAvatar`, `CGOBomber`, `CGOBomberEffect`, `CGOGameBomber`, `CGOMonGameBomber` + `CSkillCharacter`), so base classes MUST be ported before their subclasses:

- **Batch M7a (7 classes — `CGOAvatar` / `CGOBomber` / `CGOSquareBomber` / `CGOBomberEffect` derivatives):**
  1. `CGODisplayBomber` (`0x0044ECDE`) -> `GODisplayBomber` (`sim/bomb/go_display_bomber.gd`) *(extends `GameObject` / `GOAvatar` `0x0058EC45` inline; NOT `GOGameBomber`)*
  2. `CGOCAHeroDlgBomber` (`0x0041DDFE`) -> `GOCAHeroDlgBomber` (`sim/bomb/goca_hero_dlg_bomber.gd`) *(extends `GameObject` / `GOAvatar` `0x0058EC45` inline)*
  3. `CGONaviBomber` (`0x00451FCE`) -> `GONaviBomber` (`sim/bomb/go_navi_bomber.gd`) *(extends `GameObject` / `GOAvatar` `0x0058EC45` inline)*
  4. `CGOShopBomber` (`0x007EEA58`) -> `GOShopBomber` (`sim/bomb/go_shop_bomber.gd`) *(extends `GOBomber` `0x005A2D93` / `GOGameBomber` base if `GOBomber` is not standalone)*
  5. `CSquareGOBomberEffect` (`0x00576209`) -> `SquareGOBomberEffect` (`sim/bomb/square_go_bomber_effect.gd`) *(extends `GOBomberEffect` `0x00576189`)*
  6. `CGOLobbySquareBomber` (`0x004D45EB`) -> `GOLobbySquareBomber` (`sim/bomb/go_lobby_square_bomber.gd`) *(extends `CGOSquareBomber` `0x008651F6` -> `CGOBomber` `0x005A3F7D`)*
  7. `CGOSquareNPCGuideBomber` (`0x008665C5`) -> `GOSquareNPCGuideBomber` (`sim/bomb/go_square_npc_guide_bomber.gd`) *(extends `CGOSquareBomber` `0x008651F6`)*

- **Batch M7b (7 classes — `GOGameBomber` & `CGOAIBattleBomber` hierarchy):**
  8. `CGOAIBattleBomber` (`0x00786F97` / `0x0078727A`) -> `GOAIBattleBomber` (`sim/bomb/goai_battle_bomber.gd`) *(extends `GOGameBomber` `0x005B231F`; base for #9 and #10)*
  9. `CGOCAHeroGameBomber` (`0x0041E579`) -> `GOCAHeroGameBomber` (`sim/bomb/goca_hero_game_bomber.gd`) *(extends `GOAIBattleBomber` per `sub_78727A`)*
  10. `CGOFighterOfLegendBomber` (`0x00488D21`) -> `GOFighterOfLegendBomber` (`sim/bomb/go_fighter_of_legend_bomber.gd`) *(extends `GOAIBattleBomber` per `sub_78727A`)*
  11. `CGOCaptainBomber` (`0x00748B78`) -> `GOCaptainBomber` (`sim/bomb/go_captain_bomber.gd`) *(extends `GOGameBomber`)*
  12. `CGONpcCaptainBomber` (`0x00441913`) -> `GONpcCaptainBomber` (`sim/bomb/go_npc_captain_bomber.gd`) *(extends `GOGameBomber`)*
  13. `CGOCloverBomber` (`0x007AEED2`) -> `GOCloverBomber` (`sim/bomb/go_clover_bomber.gd`) *(extends `GOGameBomber`)*
  14. `CGOHedgehogBomber` (`0x0074A690`) -> `GOHedgehogBomber` (`sim/bomb/go_hedgehog_bomber.gd`) *(extends `GOGameBomber`)*

- **Batch M7c (5 classes — Monster / StageClear / RPG bombers & damage glyph effect):**
  15. `CGOMonGameBomber` (`0x007B5887` / `0x007B5910`) -> `GOMonGameBomber` (`sim/bomb/go_mon_game_bomber.gd`) *(extends `GOGameBomber`; base for #16, #17, #18)*
  16. `CGOOlympicShootingBomber` (`0x0048B559`) -> `GOOlympicShootingBomber` (`sim/bomb/go_olympic_shooting_bomber.gd`) *(extends `GOMonGameBomber` with `CGOStageClearBomber` `0x0076A0BA` fields inline)*
  17. `CGOMonSeason2Bomber` (`0x007D55DA`) -> `GOMonSeason2Bomber` (`sim/bomb/go_mon_season2_bomber.gd`) *(extends `GOMonGameBomber`; composes `CSkillCharacter` `0x007EE95C` at `+12616`)*
  18. `CGORPGBomber` (`0x007B164F`) -> `GORPGBomber` (`sim/bomb/gorpg_bomber.gd`) *(extends `GOMonGameBomber`; composes `CSkillCharacter` `0x007EE95C` at `+12616`)*
  19. `CGORPGDamageEffectBomber` (`0x009BF65D`) -> `GORPGDamageEffectBomber` (`sim/bomb/gorpg_damage_effect_bomber.gd`) *(extends `GameObject` with `TCGONumericGlyphEffect` `0x009BE92E` fields inline)*

## Multiple-Inheritance & Base-Class Notes for `/analyst` & `/porter`
1. **`CGOAvatar` (`0x0058EC45`), `CGOBomber` (`0x005A3F7D`), `CGOSquareBomber` (`0x008651F6`), `CGOStageClearBomber` (`0x0076A0BA`), `CSkillCharacter` (`0x007EE95C`), `TCGONumericGlyphEffect` (`0x009BE92E`):** These are `"Decompile Scan"` / unscheduled helper bases. Do NOT create separate M7 `# @orig_class:` files for them; instead, verify their exact fields/methods in IDA during `/analyst` and embed their fields/helpers inline (or via composition for `CSkillCharacter` on `CGOMonSeason2Bomber` / `CGORPGBomber`) inside the listed M7 classes.
2. **True inheritance chains verified by IDA ctors (`session_id: "9a95e716"`):**
   - `CGOCAHeroGameBomber` (`0x0041E579`) and `CGOFighterOfLegendBomber` (`0x00488D21`) call `sub_78727A` (`CGOAIBattleBomber` ctor), so both MUST extend `GOAIBattleBomber` (`sim/bomb/goai_battle_bomber.gd`).
   - `CGOMonSeason2Bomber` (`0x007D55DA`) and `CGORPGBomber` (`0x007B164F`) call `sub_7B5910` (`~CGOMonGameBomber`), so both MUST extend `GOMonGameBomber` (`sim/bomb/go_mon_game_bomber.gd`).
   - `CGOOlympicShootingBomber` (`0x0048B559`) calls `sub_76A0BA` (`CGOStageClearBomber`), which calls `sub_7B5887` (`CGOMonGameBomber`), so it MUST extend `GOMonGameBomber` with `CGOStageClearBomber` fields inline.
3. **R2 `view/` evaluation:** Every `/analyst` spec must inspect `Render`/`Draw` in IDA and state explicitly whether a thin `Client/view/` adapter is needed (e.g., `CGODisplayBomber` / `CGOCAHeroDlgBomber` / `CGONaviBomber` / `CGORPGDamageEffectBomber` / `CSquareGOBomberEffect` / `CGOShopBomber` UI/avatar rendering).

## Allowed Files
- **Bundles (`/analyst`):**
  - `Client/docs/migration/bundles/*.md` (via `Client/.venv/Scripts/python.exe Client/tools/make_bundle.py --class <ClassName>`)
- **Specs (`/analyst`):**
  - `Client/docs/migration/specs/CGODisplayBomber_spec.md`
  - `Client/docs/migration/specs/CGOCAHeroDlgBomber_spec.md`
  - `Client/docs/migration/specs/CGONaviBomber_spec.md`
  - `Client/docs/migration/specs/CGOShopBomber_spec.md`
  - `Client/docs/migration/specs/CSquareGOBomberEffect_spec.md`
  - `Client/docs/migration/specs/CGOLobbySquareBomber_spec.md`
  - `Client/docs/migration/specs/CGOSquareNPCGuideBomber_spec.md`
  - `Client/docs/migration/specs/CGOAIBattleBomber_spec.md`
  - `Client/docs/migration/specs/CGOCAHeroGameBomber_spec.md`
  - `Client/docs/migration/specs/CGOFighterOfLegendBomber_spec.md`
  - `Client/docs/migration/specs/CGOCaptainBomber_spec.md`
  - `Client/docs/migration/specs/CGONpcCaptainBomber_spec.md`
  - `Client/docs/migration/specs/CGOCloverBomber_spec.md`
  - `Client/docs/migration/specs/CGOHedgehogBomber_spec.md`
  - `Client/docs/migration/specs/CGOMonGameBomber_spec.md`
  - `Client/docs/migration/specs/CGOOlympicShootingBomber_spec.md`
  - `Client/docs/migration/specs/CGOMonSeason2Bomber_spec.md`
  - `Client/docs/migration/specs/CGORPGBomber_spec.md`
  - `Client/docs/migration/specs/CGORPGDamageEffectBomber_spec.md`
- **Simulation (`/porter`):**
  - `Client/sim/bomb/go_display_bomber.gd`
  - `Client/sim/bomb/goca_hero_dlg_bomber.gd`
  - `Client/sim/bomb/go_navi_bomber.gd`
  - `Client/sim/bomb/go_shop_bomber.gd`
  - `Client/sim/bomb/square_go_bomber_effect.gd`
  - `Client/sim/bomb/go_lobby_square_bomber.gd`
  - `Client/sim/bomb/go_square_npc_guide_bomber.gd`
  - `Client/sim/bomb/goai_battle_bomber.gd`
  - `Client/sim/bomb/goca_hero_game_bomber.gd`
  - `Client/sim/bomb/go_fighter_of_legend_bomber.gd`
  - `Client/sim/bomb/go_captain_bomber.gd`
  - `Client/sim/bomb/go_npc_captain_bomber.gd`
  - `Client/sim/bomb/go_clover_bomber.gd`
  - `Client/sim/bomb/go_hedgehog_bomber.gd`
  - `Client/sim/bomb/go_mon_game_bomber.gd`
  - `Client/sim/bomb/go_olympic_shooting_bomber.gd`
  - `Client/sim/bomb/go_mon_season2_bomber.gd`
  - `Client/sim/bomb/gorpg_bomber.gd`
  - `Client/sim/bomb/gorpg_damage_effect_bomber.gd`
  - `Client/sim/sim_enums.gd` (only if an IDA-proved mode/skill/AI enum is needed)
- **Tests (`/qa-parity`):**
  - `Client/tests/bomb/test_*.gd` (one per ported M7 class)
  - `Client/tests/run_tests.gd` (register all M7 suites)

## Acceptance Criteria
1. Every spec in `Client/docs/migration/specs/` follows `.agent/skills/analyst/SKILL.md`, cites exact `.i64` (`session_id: "9a95e716"`) primary addresses (`< 0x00C00000`) + pseudocode excerpts, evaluates R2 `view/` gating, and explicitly marks unverified details as `UNKNOWN`.
2. Each `sim/bomb/*.gd` class extends its IDA-verified base (`GameObject` / `GOBomberEffect` / `GOGameBomber` / `GOAIBattleBomber` / `GOMonGameBomber`), carries a single `# @orig_class:` header matching `SPEC.md` §5 M7, uses `u8`/`s16`/`s32`/`u32` where bit-width matters, and has zero `Node`/`SceneTree` dependencies.
3. `Client/.venv/Scripts/python.exe Client/tools/sync_port_status.py` reports all 19 M7 classes `done` (or IDA-proved `skipped`) with `missing: []`.
4. `Godot_v4.7.2-stable_win64_console.exe --headless --path Client --script res://tests/run_tests.gd` exits `0` with all suites passing.
5. `/review` against IDA + `git diff` passes with zero Critical or Major findings.
