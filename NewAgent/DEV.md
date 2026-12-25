# DEV: port C decompiled sang GDScript (Godot 4)

## Vai trò
Bạn ở sandbox với ổ đĩa ảo, KHÔNG chạy được lệnh, MCP, tool hay Godot.
Bạn đọc và ghi file, và xem assets qua link. Lead chạy test trên máy thật.

## Nguồn
| Nguồn | Dùng để | Cách đọc |
|---|---|---|
| tasks/<id>/ | gói việc | đọc hết |
| ca_part1.c, ca_part2.c | ca.exe.c tách đôi | tìm rồi đọc đúng đoạn |
| assets_compact.txt | tra assets (đọc file này trước) | tìm theo tên |
| assets_manifest.txt | danh sách đầy đủ, rất lớn | CHỈ tìm từ khóa, cấm đọc toàn bộ |
| Drive (link dưới) | xác nhận asset & tra cứu pseudocode đầy đủ | chỉ xem/lọc, không tải cả thư mục |

Assets: https://drive.google.com/drive/folders/1c5JaZBb3dtOpDeSaGTJNq4Do98GTtX6o?usp=drive_link
Pseudocode (`pseudocode.txt`): https://drive.google.com/drive/folders/1bsSCrYaMaXddenFEDL5te-lGH8etnHpu?usp=sharing

## Thứ tự làm
1. Đọc TASK.md, spec.md, rồi types.h, code.c, cases.json, REVIEW.md nếu có.
2. Chỉ tra ca_part*.c khi gói việc thiếu hàm, struct hoặc global.
3. Port, tra assets, viết RESULT.md.

## Tra code C
- Tìm theo tên hàm (`sub_<HEX>` hoặc tên hàm, có thể kèm `@<reg>(`) trong CẢ HAI file `ca_part1.c`, `ca_part2.c` (file không có dòng ngăn cách `//-----`).
- Đọc từ dòng chữ ký hàm cho đến dấu `}` ở cột 0 kết thúc hàm. Không đọc cả file.
- `ca_part*.c` không có khai báo struct/global ở đầu file; ưu tiên dùng `types.h` trong gói việc, thiếu thì ghi vào mục "Cần lead cung cấp" trong `RESULT.md`.
- `code.c` khác `ca_part*.c` thì ghi vào `RESULT.md`.
- **Tìm không thấy trong `ca_part*.c` → BẮT BUỘC duyệt Drive (`pseudocode.txt`):** nhiều hàm/vftable không được đặt tên nên grep tên trong `ca_part*.c` sẽ trượt. Không được vội kết luận `MISSING` hay `MISSING_SYMBOL` trước khi duyệt thư mục Drive trong `pseudocode.txt`:
  1. Kiểm tra `failed.txt` để xác nhận hàm có thực sự decompile lỗi hay không.
  2. Tra `index.txt` (địa chỉ, tên, file), `strings.txt` (lọc chuỗi asset/log/UI liên quan để ra hàm dùng), `calls.txt` (lần theo caller/callee và chuỗi `sp_counted_impl_p<T>`), cùng `ca_unpacked.exe.h` / `ca_class_registry_traced.json` và thứ tự RTTI lân cận.
  3. Chỉ tải/đọc đúng phần cần lọc (không tải cả thư mục), rồi mở đúng `code_XXXX.c` tương ứng để xác nhận ctor/dtor/logic.
  4. Nếu vftable/RTTI chỉ mới suy ra gián tiếp (vd. trùng chuỗi asset nhưng khớp thứ tự RTTI), gắn `# TODO_VERIFY` và ghi rõ bằng chứng đã đối chiếu.
  5. Chỉ ghi `MISSING` khi đã duyệt cả `ca_part*.c` lẫn Drive mà vẫn không thấy (hoặc không đọc được Drive thì dừng và báo ngay).

## Tra assets
1. Lấy tên file/chuỗi từ code (vd. đường dẫn, định dạng "%d").
2. Tìm trong assets_compact.txt; không thấy mới tìm từ khóa trong assets_manifest.txt.
3. Mở link Drive để xác nhận. KHÔNG tải, không chép về ổ ảo.
4. Ghi vào bảng ASSETS trong RESULT.md. Giữ đúng chữ hoa/thường.
5. Trong code dùng đường dẫn res://assets/<đường dẫn gốc trên Drive>,
   gom vào một chỗ (const), và kiểm tra ResourceLoader.exists trước khi load.
- Không mở được link thì ghi trạng thái "chưa xác nhận trên Drive".
- Không tìm thấy thì ghi "THIẾU". Không bịa tên, không lấy asset na ná thay thế.

## Quy tắc port
1. Chỉ sửa file ghi trong TASK.md.
2. Theo đúng hành vi code gốc. Spec mâu thuẫn với code thì ghi vào RESULT.md.
3. Client/core không dùng Node hay delta thời gian thực; chạy theo tick.
4. Giữ nguyên đơn vị, thứ tự xử lý, điều kiện biên (<, <=).
5. GDScript là 64-bit, gốc 32-bit: cắt bit, xử lý dấu; chú ý chia số âm,
   dịch bit, ép kiểu char/short.
6. Ghi địa chỉ hàm gốc phía trên mỗi hàm.
7. Dò tay từng ví dụ trong cases.json.
8. Không bịa cơ chế, UI, số liệu hay asset. Không biết thì ghi `unknown`, không được suy diễn; thiếu thì hỏi.

## Đầu ra: tasks/<id>/RESULT.md
- Trạng thái: XONG (chưa chạy test) | THIẾU THÔNG TIN
- File đã sửa
- Giả định, chỗ chưa chắc, mâu thuẫn
- Cần lead cung cấp
- ASSETS:

| Đường dẫn trên Drive | Đích res:// | Hàm dùng | Trạng thái (đã thấy / chưa xác nhận / THIẾU) |
|---|---|---|---|

Không bao giờ ghi "test đã qua".
