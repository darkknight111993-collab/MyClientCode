# Rule: không tự chế giao diện (luôn áp dụng)

Đây là việc **port**, không phải thiết kế. Giao diện đúng là giao diện của bản gốc.

## Cấm
- Thêm phần tử không có trong spec đã duyệt: nút, label, popup, menu, HUD, hiệu ứng, animation, âm thanh.
- Tự chọn vị trí, kích thước, màu, font, khoảng cách, thời lượng.
- Tự vẽ hoặc tạo asset thay thế (icon, gradient, StyleBox, ảnh sinh ra).
- Dùng theme mặc định của Godot làm giao diện cuối.
- "Cải tiến", "làm đẹp", "hiện đại hoá", thêm responsive khi không được yêu cầu.

## Bắt buộc
- Mỗi node UI phải ứng với một dòng trong bảng phần tử của spec, có cột bằng chứng.
- Bằng chứng hợp lệ: hàm trong decompile, file dữ liệu/manifest, hoặc ảnh chụp bản gốc do người dùng đưa. Trí nhớ về game, mục `guess` và `description` trong registry không phải bằng chứng.
- Thiếu giá trị: dùng `ColorRect` màu magenta có tên `TODO_<id>`, ghi vào mục UNKNOWN, rồi hỏi.
- Thiếu asset: báo tên file cần có. Không thay bằng file "gần giống".
- Chỉ sửa scene và script thuộc nhiệm vụ hiện tại.

## Trước khi báo xong
In bảng `node | dòng spec | bằng chứng`. Node nào không điền đủ thì xoá node đó.
