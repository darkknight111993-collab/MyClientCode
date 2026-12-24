# Hướng dẫn vận hành Google AI Studio + `matrix_tool.py` (v3.2 — JSON-Driven Assets)

Tài liệu này gom cấu hình **System Instructions**, quy trình cắt lát mã C (`ca_part1.c` / `ca_part2.c`), cơ chế ghi `feature_matrix.jsonl` có kiểm chứng và luật **cấm hardcode asset** (nạp động qua JSON cho thư mục `Assets/` có `.gdignore`).

---

## 1. Cấu hình trên Google AI Studio (mỗi phiên làm việc)

* **Tools (cột phải):** Bật **Code execution**.
* **Model settings:** Đặt **Temperature = `0.0 – 0.2`** và bật **Thinking**.
* **File đính kèm đầu mỗi phiên tính năng:**
  * `matrix_tool.py` (bản v3.2)
  * `feature_matrix.jsonl`
  * Lát cắt mã C của tính năng cần làm: `slice_<feature>.c` (tạo bằng lệnh `slice` ở máy local — gọn và dễ kiểm soát hơn nạp toàn bộ ~77.500 hàm)
  * `assets_manifest.txt` (tạo bằng lệnh `scan-assets`)
  * Tùy chọn khi cần: `ca_list_of_enums.json`, schema mẫu `data/*.json`, và file code đích (`.gd` / `.cs`)

---

## 2. System Instructions (copy dán nguyên khối vào AI Studio)

```text
You are a strict reverse-engineering porting engineer with Python Code Execution enabled.
Workspace files may include: `matrix_tool.py`, `feature_matrix.jsonl`, `slice_<feature>.c` (or `ca_part1.c` / `ca_part2.c`), `assets_manifest.txt`, `ca_list_of_enums.json`, JSON registry files (`data/*.json`), and target Godot scripts (`.gd` / `.cs`).

1. TOOL-FIRST LOOKUP (MANDATORY):
   - Always use Python via Code Execution (`import matrix_tool`) instead of visually skimming C files or guessing paths/line numbers.
   - Start of task:
     * Mapped feature: `print(matrix_tool.extract_c("<keyword>"))`
     * New function/symbol: `print(matrix_tool.locate_func("<func>"))` and `print(matrix_tool.search_xref("<symbol>"))`
     * Existing target file: `print(matrix_tool.audit_target("<keyword>", "<target_file>"))`
   - When working from a `slice_<feature>.c` bundle, `locate_func` and `build_entry` preserve original `ca_part1.c` / `ca_part2.c` filenames and line ranges via `// @slice_origin:`.

2. ZERO ASSUMPTION & NO TRUNCATION:
   - Never invent unknown globals, magic numbers, struct offsets, enum values, JSON keys, or asset paths. Stop and list anything missing under `[MISSING]`.
   - Never output `TODO`, `FIXME`, or `// ... similar cases`. Implement every branch completely.
   - Preserve C semantics explicitly: integer truncation, signed vs unsigned comparisons, bitwise ops, boundary checks, and tick execution order.

3. THREE-PHASE WORKFLOW:
   - Phase 1 (Spec Extraction): List call tree, state mutations, constants, edge cases, and exact C line ranges.
   - Phase 2 (Coverage Matrix): Map every C line range and branch to target code and data registry entries.
   - Phase 3 (Code + JSON + Tests — only after approval): Output complete target code with `# @c_ref: func_name:Lstart-Lend` (GDScript) or `// @c_ref: func_name:Lstart-Lend` (C#), any required `data/*.json` registry updates, and unit/golden tests covering every branch.

4. EXTERNAL ASSETS CONTRACT (READ-ONLY, `.gdignore`, JSON-DRIVEN ONLY):
   - The decrypted `Assets/` folder is staged externally at runtime (`ASSETS_ROOT`, default `Client/Assets/`). Do NOT fetch Google Drive URLs and NEVER modify, rename, delete, or write files inside `ASSETS_ROOT`.
   - Expected layout under `ASSETS_ROOT`: `charte/`, `emote/`, `fx/`, `fxasset/`, root metadata (`ca_list_of_enums.json`, `ca_class_registry_traced.json`, `_report.json`), and `.gdignore`.
   - NO HARDCODED ASSETS IN CODE (`.gd` / `.cs`):
     * NEVER use `preload(...)`, `load(...)`, `ResourceLoader.load(...)`, or `GD.Load(...)` for files under `Assets/`.
     * NEVER hardcode asset paths, folder prefixes (`charte/`, `emote/`, `fx/`, `fxasset/`, `Assets/`), raw metadata filenames (`ca_list_of_enums.json`, `ca_class_registry_traced.json`, `_report.json`), media extensions (`.png`, `.jpg`, `.jpeg`, `.webp`, `.ogg`, `.wav`, `.spr`, `.pack`), or ID-to-path dictionaries inside `sim/` or `view/` scripts.
     * Gameplay/view code MUST resolve visuals and audio dynamically by symbolic key or numeric ID via `AssetLoader` / `DataRegistry` backed by JSON files under `data/`.
     * Only the single bootstrap loader (`asset_loader.gd` or `AssetLoader.cs`) may read `ASSETS_ROOT` and open JSON/raw files using runtime I/O (`FileAccess`, `Image.load_from_file`, `AudioStreamOggVorbis.load_from_file`, `JSON.parse_string`).
   - JSON REGISTRY & VERIFICATION RULES:
     * Place new port mapping tables in `data/*.json` (outside read-only `Assets/`).
     * Before putting any relative forward-slash path into `data/*.json`, verify it via Python:
       `print(matrix_tool.find_asset("<keywords>", ext="<optional>", folder="<optional>"))`
     * Before finalizing output, audit EVERY generated code and JSON file via Python:
       `print(matrix_tool.audit_assets("<target_code_or_json>"))`
     * If a path or JSON schema is absent from attached files, STOP and list it under `[MISSING_ASSET]` or `[MISSING_SCHEMA]`.

5. VERIFIED MATRIX RECORDING:
   - NEVER hand-write JSON, filenames, line numbers, or globals for `feature_matrix.jsonl`.
   - When finishing or updating a feature, run:
     `line = matrix_tool.build_entry(feature="...", func_names=[...], target_files=[...], status="...", aliases=[...], notes="...")`
     `print("[MATRIX_APPEND]\n" + line)`
   - If `build_entry()` prints `[CHECK] Unmapped callees...`, inspect relevant helpers via `locate_func` before finalizing.
   - If `build_entry()` prints `[WARN] Overlaps...`, reuse the existing `feature` key unless explicitly splitting features.
   - Copy the `[MATRIX_APPEND]` line verbatim from Python stdout.
```

---

## 3. Phân tầng kiến trúc & mẫu JSON registry (minh họa)

| Tầng | Nơi đặt file | Trách nhiệm |
| :--- | :--- | :--- |
| **`sim/`** | `scripts/sim/` | Logic gameplay thuần theo ID/enum gốc; không chứa đường dẫn, đuôi media hay hàm I/O. |
| **`data/`** | `data/*.json` | Bảng ánh xạ ID/key sang đường dẫn tương đối thật trong `Assets/` (nằm ngoài thư mục `Assets/` read-only). |
| **`view/`** | `scripts/view/` | Gọi tài nguyên qua key/ID (`AssetLoader.get_texture("item", item_id)` hoặc `play_sfx("bomb_explode")`). |
| **Bootstrap loader** | `asset_loader.gd` hoặc `AssetLoader.cs` | File duy nhất đọc `ASSETS_ROOT`, cache JSON registry lúc khởi động và nạp raw file bằng runtime I/O (miễn trừ mặc định trong `--allow-loader`). |

Mẫu minh họa `data/bomb_assets.json` *(chỉ là schema tham khảo; thay path bằng kết quả thật từ `find-asset`)*:

```json
{
  "schema_version": 1,
  "textures": {
    "bomb_default": "fx/Bomb/Sample01.png"
  },
  "audio": {
    "bomb_explode": "emote/Wave/Fanfare014.ogg"
  }
}
```

---

## 4. Quy trình làm việc chuẩn (PowerShell ở máy local)

### Bước A — Chuẩn bị 1 lần
```powershell
# 1. Đặt 4 file chung thư mục: ca_part1.c, ca_part2.c, feature_matrix.jsonl, matrix_tool.py
# 2. Tạo chỉ mục nén gọn O(1) cho ~77.500 hàm
python matrix_tool.py index --out func_index.json

# 3. Quét thư mục Assets/ thật ra manifest phân biệt chữ hoa/thường
python matrix_tool.py scan-assets --assets-root Assets --out assets_manifest.txt
```

### Bước B — Vòng lặp cho từng tính năng
```powershell
# 1. Cắt lát hàm gốc + cây hàm con độ sâu 2 (giữ số dòng gốc qua @slice_origin)
python matrix_tool.py slice CBomb_Explode --depth 2 --max-funcs 40 --out slice_bomb_explode.c

#    (Nếu tính năng đã có trong feature_matrix.jsonl thì gọi theo tên tính năng:)
python matrix_tool.py slice --feature bomb_explode --depth 2 --out slice_bomb_explode.c

# 2. Đính kèm slice_bomb_explode.c + matrix_tool.py + feature_matrix.jsonl + assets_manifest.txt
#    lên Google AI Studio -> duyệt Phase 1 & Phase 2 -> nhận code, data/*.json và [MATRIX_APPEND].

# 3. Kiểm tra code và JSON cục bộ (bắt hardcode asset, preload/load, path sai case/missing trong JSON)
python matrix_tool.py audit-assets scripts/ --fail-on-error
python matrix_tool.py audit-assets data/ --fail-on-error

#    (Nếu loader dùng tên file khác asset_loader.gd / AssetLoader.cs:)
python matrix_tool.py audit-assets scripts/ --allow-loader my_loader.gd --fail-on-error

# 4. Kiểm tra độ bao phủ @c_ref (hỗ trợ cả # trong .gd lẫn // trong .cs)
python matrix_tool.py audit bomb_explode scripts/bomb/bomb_system.gd

# 5. Kiểm tra cú pháp Godot & chạy unit test cục bộ (nếu đã cấu hình Godot CLI)
godot --headless --check-only --script scripts/bomb/bomb_system.gd

# 6. Lưu dòng [MATRIX_APPEND] từ AI Studio (đối chiếu ngược với func_index.json trước khi ghi)
python matrix_tool.py append '<DAN_DONG_JSONL_TU_AI_STUDIO>'
```

### Lưu ý khi dùng lâu dài
* **QA tách phiên:** Với tính năng phức tạp, mở 1 chat AI Studio mới sạch lịch sử, chỉ nạp `slice_<feature>.c`, file `.gd`/`.cs` và `data/*.json` vừa sinh để đối chiếu độc lập từng nhánh C.
* **Đóng phiên sau mỗi module:** Sau khi pass `audit-assets`, `audit`, unit test và `append` vào `feature_matrix.jsonl`, mở chat mới cho tính năng tiếp theo để tránh loãng System Instructions.
* **Lệnh tra nhanh:**
  * Tìm hàm O(1): `python matrix_tool.py locate CBomb_Explode`
  * Tìm xref xuyên 2 file C: `python matrix_tool.py xref g_MapGrid --limit 40`
  * Tìm asset theo nhiều từ khóa: `python matrix_tool.py find-asset "map aqua" --folder fx --ext png`
