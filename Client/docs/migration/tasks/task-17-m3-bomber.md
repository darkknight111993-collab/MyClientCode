# Task 17: Milestone M3 — `GameObject (Bomber)` + `IBomberExternalContext` Base (15 Classes)

## Scope & Sequential Class Order (`R4`)
Port all 15 classes of Milestone **M3** in strict topological dependency order (disjoint from M1 `sim/tile/`, `sim/system/`, and M2 `sim/entity/`):
- **Batch M3a (8 classes):**
  1. `IBomberExternalContext` (`0x004B81AB`) -> `IBomberExternalContext` (`sim/bomber/i_bomber_external_context.gd`)
  2. `CBomberAttr` (`0x00971B9A`) -> `BomberAttr` (`sim/bomber/bomber_attr.gd`)
  3. `CBomberAttrEvent` (`0x009BA193` / `0x009BA203`) -> `BomberAttrEvent` (`sim/bomber/bomber_attr_event.gd`)
  4. `CBomberExternalContextFC` (`0x004B81DB`) -> `BomberExternalContextFC` (`sim/bomber/bomber_external_context_fc.gd`)
  5. `CBomberExternalContextPreview` (`0x004B85B8`) -> `BomberExternalContextPreview` (`sim/bomber/bomber_external_context_preview.gd`)
  6. `CGOBomberEffect` (`0x00576189`) -> `GOBomberEffect` (`sim/bomber/go_bomber_effect.gd`)
  7. `CGOBomberIconEffect` (`0x0058A712` / `0x0058BAEB`) -> `GOBomberIconEffect` (`sim/bomber/go_bomber_icon_effect.gd`)
  8. `CGOMotionBlur` (`null` inferred -> `CMotionBlurFloorEffect` `0x004C6890` + `0x005A7C19`) -> `GOMotionBlur` (`sim/bomber/go_motion_blur.gd`)
- **Batch M3b (7 classes):**
  9. `CGOBomberBase` (`0x00592A2B`) -> `GOBomberBase` (`sim/bomber/go_bomber_base.gd`)
  10. `CGOCharacter` (`null` IDA xref) -> `GOCharacter` (`sim/bomber/go_character.gd`)
  11. `CGOBomber` (`0x005A2D93`) -> `GOBomber` (`sim/bomber/go_bomber.gd`)
  12. `CGOGameBomber` (`0x005AF829`) -> `GOGameBomber` (`sim/bomber/go_game_bomber.gd`)
  13. `CGOAIBomber` (`null` IDA xref) -> `GOAIBomber` (`sim/bomber/goai_bomber.gd`)
  14. `CGOCloneBomber` (`null` IDA xref) -> `GOCloneBomber` (`sim/bomber/go_clone_bomber.gd`)
  15. `CGOSquareBomber` (`0x008651F6`) -> `GOSquareBomber` (`sim/bomber/go_square_bomber.gd`)

## Allowed Files
- **Specs (`/analyst`):**
  - `Client/docs/migration/specs/IBomberExternalContext_spec.md`
  - `Client/docs/migration/specs/CBomberAttr_spec.md`
  - `Client/docs/migration/specs/CBomberAttrEvent_spec.md`
  - `Client/docs/migration/specs/CBomberExternalContextFC_spec.md`
  - `Client/docs/migration/specs/CBomberExternalContextPreview_spec.md`
  - `Client/docs/migration/specs/CGOBomberEffect_spec.md`
  - `Client/docs/migration/specs/CGOBomberIconEffect_spec.md`
  - `Client/docs/migration/specs/CGOMotionBlur_spec.md`
  - `Client/docs/migration/specs/CGOBomberBase_spec.md`
  - `Client/docs/migration/specs/CGOCharacter_spec.md`
  - `Client/docs/migration/specs/CGOBomber_spec.md`
  - `Client/docs/migration/specs/CGOGameBomber_spec.md`
  - `Client/docs/migration/specs/CGOAIBomber_spec.md`
  - `Client/docs/migration/specs/CGOCloneBomber_spec.md`
  - `Client/docs/migration/specs/CGOSquareBomber_spec.md`
- **Simulation (`/porter`):**
  - `Client/sim/bomber/*.gd` (one `# @orig_class:` per file as listed above)
  - `Client/sim/sim_enums.gd` (only if an IDA-proved engine/promoted enum is needed)
- **View Adapters (Gated on `/analyst` R2 parity proof):**
  - `Client/view/bomber/go_bomber_view.gd` (gated on `CGOBomberBase` / `CGOBomber` R2 parity proof)
  - `Client/view/bomber/go_motion_blur_view.gd` (gated: see `CGOMotionBlur_spec.md` R2 verdict)
- **Tests (`/qa-parity`):**
  - `Client/tests/bomber/test_*.gd` (one per ported bomber class)
  - `Client/tests/run_tests.gd` (register all M3 suites)

## Acceptance Criteria
1. Every spec in `Client/docs/migration/specs/` follows `.agent/skills/analyst/SKILL.md`, cites exact `.i64` (`session_id: "9a95e716"`) primary addresses (`< 0x00C00000`) + pseudocode excerpts, evaluates R2 `view/` gating (`CGOBomberBase`, `CGOMotionBlur`), and explicitly marks unverified details as `UNKNOWN`.
2. Each `sim/bomber/*.gd` class extends `RefCounted` (`GameObject` / `IBomberExternalContext` / `GOBomberBase` / `GOBomber` hierarchy), uses exact bit-width helpers (`u8`, `s16`, `s32`, `u32`), and has zero `Node`/`SceneTree` dependencies.
3. `Client/.venv/Scripts/python.exe Client/tools/sync_port_status.py` reports all 15 M3 classes `done` (or IDA-proved `skipped` if redundant/abstract) with `missing: []`.
4. `Godot_v4.7.2-stable_win64_console.exe --headless --path Client --script res://tests/run_tests.gd` exits `0` with all suites passing.
5. `/review` against IDA + `git diff` passes with zero Critical or Major findings.
