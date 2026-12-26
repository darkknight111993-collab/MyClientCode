# Parity Matrix

Track C-to-Godot porting parity against IDA Pro / Frida evidence.

| ID | Godot File & Method | C Symbol / Address | Evidence File | Parity Test | Status | Notes |
| --- | --- | --- | --- | --- | --- | --- |
| CORE-001 | `Client/sim/game_stage.gd` (strategy factory) | `CGameStage::CreateStrategy` / `sub_700F05` | `parity_workspace/evidence/CORE-001.md` | `tests/parity/test_core_001.gd` | VERIFIED | Branch order & HUD rects match `sub_700F05` (`0x00700F05`); vtable `+4` init owned by `MODE-001`..`004` |
| CORE-002 | `Client/sim/mode/game_component.gd` (component factory) | `sub_73D4B0` (27-case `CComponent` factory) | `parity_workspace/evidence/CORE-002.md` | `tests/parity/test_core_002.gd` | TODO | Verify full case 0..33 mapping returned to `sub_70C275` |
| CORE-003 | `Client/sim/game_stage.gd` (`OnEnter`) | `CGameStage::OnEnter` / `sub_71B519` | `parity_workspace/evidence/CORE-003.md` | `tests/parity/test_core_003.gd` | TODO | Initializes stage, `CreateStrategy` (`+584`), `AddComponent` (`+648`) |
| CORE-004 | `Client/sim/game_stage.gd` (`OnMatchTick`) | `CGameStage::OnMatchTick` / `sub_71BF9A` | `parity_workspace/evidence/CORE-004.md` | `tests/parity/test_core_004.gd` | TODO | Tick order: Strategy -> Component -> PlayMap -> Context -> Bomber |
| CORE-005 | `Client/sim/stage/play_map.gd` (`LoadMap`) | `CPlayMap::LoadMap` / `sub_7354FD` | `parity_workspace/evidence/CORE-005.md` | `tests/parity/test_core_005.gd` | TODO | Header `<1000` vs `>=1000`, `40x40` grid, 2/3 layers, XML MapScript (`sub_72BD92`) |
| RULE-001 | `Client/sim/hud/game_context.gd` (`QueryInteraction`) | `CGameContext::QueryInteraction` / `sub_6E413C` | `parity_workspace/evidence/RULE-001.md` | `tests/parity/test_rule_001.gd` | TODO | Calls `sub_900317` -> `sub_6EC9E0` for collision/interaction queries |
| RULE-002 | `Client/sim/game_stage.gd` (rescue / pop bubble) | `sub_716B75` (`sub_70B993` / `sub_7172E7`) | `parity_workspace/evidence/RULE-002.md` | `tests/parity/test_rule_002.gd` | TODO | Teammate rescue vs enemy bubble pop via vtable `+604` / `+600` |
| RULE-003 | `Client/sim/bomber/go_bomber.gd` (tick) | `CGOBomber` vtable `+112` / `sub_593A75` | `parity_workspace/evidence/RULE-003.md` | `tests/parity/test_rule_003.gd` | TODO | Bomber movement and state tick |
| RULE-004 | `Client/sim/bomber/go_bomber.gd` (hit / explosion) | `CGOBomber` vtable `+484` / `sub_5A5F74` | `parity_workspace/evidence/RULE-004.md` | `tests/parity/test_rule_004.gd` | TODO | Checks `*this+704` (packet 17 vs `+332` / `+280`) |
| MODE-001 | `Client/sim/hud/normal_game_strategy.gd` | `CNormalGameStrategy` / `sub_7E9613` (`0xC6BD24`) | `parity_workspace/evidence/MODE-001.md` | `tests/parity/test_mode_001.gd` | TODO | Factory `sub_7E6DF2` / `sub_7E6DBD` |
| MODE-002 | `Client/sim/modes/confused_fight_game_strategy.gd` | `CConfusedFightGameStrategy` / `sub_7E6807` (`0xC6B8AC`) | `parity_workspace/evidence/MODE-002.md` | `tests/parity/test_mode_002.gd` | TODO | Factory `sub_7E6E90` |
| MODE-003 | `Client/sim/hud/rpg_game_strategy.gd` | `CRPGGameStrategy` / `sub_7EBA6D` (`0xC6BEBC`) | `parity_workspace/evidence/MODE-003.md` | `tests/parity/test_mode_003.gd` | TODO | Factory `sub_7E6E28` |
| MODE-004 | `Client/sim/monster/mon_season2_game_strategy.gd` | `CMonSeason2GameStrategy` / `sub_7E7BA1` (`0xC6BB3C`) | `parity_workspace/evidence/MODE-004.md` | `tests/parity/test_mode_004.gd` | TODO | Factory `sub_7E6E5C` |
| MODE-005 | `Client/sim/modes/survival_component.gd` | `CComponent` case from `sub_73D4B0` | `parity_workspace/evidence/MODE-005.md` | `tests/parity/test_mode_005.gd` | TODO | Resolve exact ctor/vtable from `CORE-002` |
| MODE-006 | `Client/sim/modes/zombie_component.gd` | `CComponent` case from `sub_73D4B0` | `parity_workspace/evidence/MODE-006.md` | `tests/parity/test_mode_006.gd` | TODO | Resolve exact ctor/vtable from `CORE-002` |
| MODE-007 | `Client/sim/modes/iam_boss_component.gd` | `CComponent` case from `sub_73D4B0` | `parity_workspace/evidence/MODE-007.md` | `tests/parity/test_mode_007.gd` | TODO | Resolve exact ctor/vtable from `CORE-002` |
| MODE-008 | `Client/sim/modes/captain_component.gd` | `CComponent` case from `sub_73D4B0` | `parity_workspace/evidence/MODE-008.md` | `tests/parity/test_mode_008.gd` | TODO | Resolve exact ctor/vtable from `CORE-002` |

## Status Legend

- `TODO`: Not yet ported or awaiting evidence capture.
- `BLOCKED`: Missing symbol, formula, magic number, or struct offset; noted in `Notes`.
- `VERIFIED`: Field-by-field parity asserted with 0 parse errors, 0 runtime errors, and 0 null-reference warnings in full Godot console output.
