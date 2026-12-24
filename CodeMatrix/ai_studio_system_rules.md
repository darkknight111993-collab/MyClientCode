# AI Studio System Rules (Crazy Arcade / Godot 4 Port)

## 1. Quy tắc sử dụng Asset Manifest
- **Trên Google AI Studio:** Luôn dùng **`assets_compact.txt`** (~0,98 MB) để tra cứu đường dẫn tài nguyên. **Không** nạp thẳng `assets_manifest.txt` (18,21 MB / 335.446 dòng) vào prompt để tránh tràn context window.
- **Ở máy local:** Giữ nguyên **`assets_manifest.txt`** để chạy kiểm tra đầy đủ bằng `matrix_tool.py`.
- **Cờ trạng thái `[FIMST]` trong `assets_compact.txt`:**
  - `F` = có thư mục `frames/*.png`
  - `I` = có thư mục `images/*.png`
  - `M` = có `meta.json`
  - `S` = có `sprite.json`
  - `T` = có `frames.tres`
  - `G` *(tùy chọn khi tạo bằng `--mark-gaps`)* = số thứ tự frame không bắt đầu từ `0` hoặc bị nhảy cóc ở giữa.
- **Cảnh báo thư mục `[MS]`:** Có 624 thư mục chỉ có `meta.json` + `sprite.json` nhưng **không có ảnh PNG** (riêng `fx/Character/` có 243 thư mục). Không trỏ sprite trực tiếp vào thư mục `[MS]` mà chưa kiểm tra fallback.

## 2. Quy tắc viết Registry JSON (`Client/data/*.json`)
- **Trỏ theo thư mục asset** thay vì liệt kê từng file ảnh lẻ:
  - Đúng: `"fx/Bomb/Bomb00"`
  - Tránh: `"fx/Bomb/Bomb00/frames/frame_0000.png"`
- **Không dùng `load()` cho `.tres` nằm trong thư mục có `.gdignore`:** Vì `Client/Assets/` có `.gdignore`, mọi tài nguyên hình ảnh/âm thanh/JSON/XML phải được nạp qua `AssetLoader` (đọc file trực tiếp từ đĩa bằng `FileAccess` / `Image.load_from_file` / `AudioStreamOggVorbis.load_from_file`).
- **Tuyệt đối không tự đoán số thứ tự frame (`frame_0000.png` → `frame_N.png`):** Dữ liệu gốc có 174 thư mục không bắt đầu từ `0` và 483 thư mục bị khuyết frame ở giữa. `AssetLoader` bắt buộc đọc danh sách frame từ `sprite.json` / `meta.json` hoặc quét file thực tế trong thư mục `frames/`.

## 3. Quy tắc đính kèm file dữ liệu trên AI Studio
`assets_compact.txt` chỉ chứa **đường dẫn**, không chứa **nội dung/schema**. Khi port từng tính năng, chỉ đính kèm thêm đúng 1–2 file JSON/XML nhỏ liên quan:
- **Gameplay & chỉ số:** `fx/Attr/BomberAttr/bomber_attr.json`, `fx/Attr/ItemAttr/item_attr.json`, `fx/Attr/MapGroup/map_group.json`
- **Âm thanh:** `fx/SoundTable/sound_table.json`
- **Bảng Object:** `fx/ObjectTable/ObjectTable/objecttable.json` (hoặc bảng tương ứng trong `charte/`, `emote/`, `fxasset/`)
- **Mẫu animation / map:** 1 bộ `sprite.json` + `meta.json` hoặc 1 bộ `map.json` + `script.xml` khi viết loader.

## 4. Quy trình kiểm tra bằng `matrix_tool.py` (v3.3)
- **Tra cứu nhanh đường dẫn:**
  ```bash
  python matrix_tool.py find-asset bomb --manifest assets_compact.txt --folder fx --ext ogg
  ```
- **Kiểm tra toàn bộ JSON trong dự án (hỗ trợ cả đường dẫn thư mục và `[FIMST]`):**
  ```bash
  python matrix_tool.py audit-assets Client/data --manifest assets_manifest.txt --fail-on-error
  ```
- **Tạo lại `assets_compact.txt` (có gắn cờ `G` cho frame nhảy cóc):**
  ```bash
  python matrix_tool.py compact-manifest --input assets_manifest.txt --output assets_compact.txt --mark-gaps
  ```