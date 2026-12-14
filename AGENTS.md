# Agent Guidelines — Original Assets Reference

## Original Assets Source (Google Drive)

- **Drive Folder URL:** https://drive.google.com/drive/folders/1c5JaZBb3dtOpDeSaGTJNq4Do98GTtX6o
- **Purpose:** Reference source for original Crazy Arcade / Boom Online asset folders, sprite names, and directory structures when mapping assets (`Client/Assets/fx/...`, `Client/Assets/charte/...`, `Client/Assets/emote/...`, etc.) to GDScript UI/stages/entities and `ca_part1.c` / `ca_part2.c`.

## Runtime & Implementation Rules for Agents

1. **Assets Copied at Runtime:** Many unpacked asset folders (such as most of `Client/Assets/fx/Lobby` and other stages/dialogs) are omitted from the workspace snapshot and will be copied into `Client/Assets/` by the user when running the client locally.
2. **Always Map Original Asset Names:** Do not invent fake local paths or replace missing sprites with hand-drawn fallback rectangles (`StyleBoxFlat`, `draw_rect`, `draw_circle`, etc.). Bind directly to the original C asset paths via `CAUISkinRegistry` / `CAImageLib` and check the Drive archive above whenever verifying exact folder or sprite names.
3. **Graceful Missing-Asset Behavior:** When an asset PNG is not yet present on disk in the workspace, keep labels, hitboxes, and C-aligned coordinates intact while hiding fallback box/backdrop drawing cleanly so everything renders identically once the user copies the assets folder in.
