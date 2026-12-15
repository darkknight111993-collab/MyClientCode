# Agent Guidelines — Original Assets Reference

## Original Assets Source (Google Drive)

- **Drive Folder URL:** https://drive.google.com/drive/folders/1c5JaZBb3dtOpDeSaGTJNq4Do98GTtX6o
- **Purpose:** Reference source for original Crazy Arcade / Boom Online asset folders, sprite names, and directory structures when mapping assets (`Client/Assets/fx/...`, `Client/Assets/charte/...`, `Client/Assets/emote/...`, etc.) to GDScript UI/stages/entities and `ca_part1.c` / `ca_part2.c`.

## Runtime & Implementation Rules for Agents

1. **Assets Copied at Runtime:** Many unpacked asset folders (such as most of `Client/Assets/fx/Lobby` and other stages/dialogs) are omitted from the workspace snapshot and will be copied into `Client/Assets/` by the user when running the client locally.
2. **Always Map Original Asset Names:** Do not invent fake local paths or replace missing sprites with hand-drawn fallback rectangles (`StyleBoxFlat`, `draw_rect`, `draw_circle`, etc.). Bind directly to the original C asset paths via `CAUISkinRegistry` / `CAImageLib` and check the Drive archive above whenever verifying exact folder or sprite names.
3. **Graceful Missing-Asset Behavior:** When an asset PNG is not yet present on disk in the workspace, keep labels, hitboxes, and C-aligned coordinates intact while hiding fallback box/backdrop drawing cleanly so everything renders identically once the user copies the assets folder in.
4. **Unpacked Sprite Folder Layout (`bnb-sprite-v2`):** Every unpacked sprite folder under `Client/Assets/{fx,charte,fxasset,emote}/<Group>/<Name>/` contains `sprite.json`, `frames.tres`, `frames/frame_XXXX.png`, and `images/image_XXXX.png` (ignore `meta.json`, which is converter metadata only). Always load frames through `CatalogDB` / `CAImageLib` (which parses `sprite.json` → `frames[i].file` and applies negated `offset` `(-ox, -oy)`), never hardcode raw `images/` paths or ignore `sprite.json` frame offsets/indices.
5. **ObjectTable Logical Names vs. Disk Folder Names:** `ObjectTable` maps logical template names to real disk folders (e.g. `Bomb/BasicBomb` → `fx/Bomb/Bomb00`, `Flame/Flame` → `fx/Bomb/Fire00`). For `Character/*` entries, `ObjectTable` omits the `LayerStatic` / `LayerAdjust` suffixes — resolve `sprite_rel + "LayerStatic"` and `sprite_rel + "LayerAdjust"` on disk without overwriting real disk-indexed folder names in `CatalogDB`.
6. **Exact Frame Index & Multi-Frame Semantics:** Always verify `sprite.json` before choosing frame `0` — some sprites pack distinct UI sizes or letter glyphs into frames (e.g. `Theme/<Key>` frame `0` is 148×128 Map Select preview while frame `1` is the 12×12 GameStage mini icon; `Game/Start` frames `0..6` are the 7 individual letter glyphs of `"BẮT ĐẦU !!"`, not a single-sprite animation).
7. **Valid Fallbacks & Disk Verification:** Never invent nonexistent fallback names (e.g. `"Bomb/Normal"` does not exist — use `"Bomb/BasicBomb"` / `"Bomb/Bomb00"`). Before claiming an asset folder is missing or empty, verify the exact folder contents (`sprite.json`, `frames.tres`, `frames/`, `images/`) on disk.

## AI Studio Assistant & GitHub Sync Workflow

- **AI Studio App URL:** https://aistudio.google.com/apps/0ccacdc6-48b6-4ee2-9698-6675fa61038c?showAssistant=true&showPreview=true
- **AI Studio Asset Reference:** When instructing the AI Studio Assistant, remind it that it can read/reference original unpacked asset folders and sprite names directly from Google Drive: https://drive.google.com/drive/folders/1c5JaZBb3dtOpDeSaGTJNq4Do98GTtX6o?usp=drive_link
- **Local C / Binary Reference (Fast Lookup):** On the local machine, use the **IDA Pro MCP** (`ida-pro`) with `AnalizeVNClient\ca_unpacked.exe.i64` and `AnalizeVNClient\ca.exe.c` (alongside `ca_part1.c` / `ca_part2.c` and `GameStage/` screenshots) to cross-check exact C logic, coordinates, and asset paths quickly.
- **Original Class Hierarchy Registry:** Use `Client/Assets/ca_class_registry_traced.json` (1,684 traced C++ classes) to trace the original C++ class tree, inheritance relationships, and family mappings—always verify which ported class already exists in `Client/sim/` before instructing AI Studio so it never invents duplicate classes.
- **Compare & Instruct Only (Do Not Edit Directly):** Compare the app on AI Studio against `GameStage` and the local C source code / IDB on this machine, then use **Playwright** to control the web Assistant on the AI Studio page and tell it exactly what needs to be fixed to match the local C code. Do **not** modify the project files directly yourself.
- **Sync Back via GitHub:** Once the AI Studio Assistant confirms all errors/mismatches are fixed, use the sync & push button on the AI Studio page to push to GitHub, then pull/sync the updated code back to the local repository.
- **Visual Verification Loop (Headless / Screenshot Compare):** After pulling updates locally, create or run a headless/automated Godot test script when needed to capture screenshots of the rendered screens, then compare those screenshots directly against the original game screenshots in `GameStage/`. If any visual or behavioral mismatch remains, repeat the IDA MCP cross-check → Playwright instruction to AI Studio → GitHub push & local pull loop until it matches.
- **Low-Token Playwright MCP Rules:**
  1. **Avoid Full Snapshots & Screenshots:** Never `read_file` an entire `.playwright-mcp/*.yml` snapshot and never screenshot the AI Studio page unless debugging a login/UI blocker. When a snapshot is needed, filter only the needed ref lines via `Select-String` (e.g. `Close panel|Make changes|button "Send"|Push changes`).
  2. **Use `browser_evaluate` for Status Checks & Clicks:** Prefer a tiny `browser_evaluate` script (returning `{generating, canPush, lastReply}` or clicking `"Send"` / `"Push changes to GitHub"` / `"Close panel"` directly via DOM) instead of repeated `browser_snapshot` calls.
  3. **No Tight Polling:** Use `schedule` (30–60s) while AI Studio is generating; use `browser_wait_for` (3–8s) only for short transitions (loading diff / pushing to GitHub).
  4. **Batch Prompts & Reuse Existing Sim Classes:** Group all verified mismatches for a screen into one concise prompt (listing existing `Client/sim/` classes to reuse so AI Studio does not invent new ones) instead of multiple small turns.
  5. **Reuse the Open Tab:** Keep using the already signed-in AI Studio tab; do not re-navigate or reload unless the page is broken.

