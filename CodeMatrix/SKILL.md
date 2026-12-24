---
name: ca-decompile-port
description: Dùng khi cần tìm logic hoặc giao diện trong ca_part1.c / ca_part2.c (decompile Hex-Rays) và port sang Godot (GDScript). Không cần MCP hay IDA.
---

# Phân tích decompile và port sang Godot

## Nguyên tắc
- Không bao giờ mở hay đọc toàn bộ `ca_part1.c`, `ca_part2.c`. Chỉ tra qua `cfn.py`.
- Mỗi lần làm **một** màn hình hoặc **một** cơ chế.
- Mỗi khẳng định phải có bằng chứng: `tên_hàm @địa_chỉ` hoặc `file_dữ_liệu:dòng`.
- Không tìm thấy thì ghi `UNKNOWN`. Không suy từ "game kiểu này thường làm thế".

## Lệnh (chạy tại thư mục chứa hai file .c)
    python .agents/skills/ca-decompile-port/cfn.py find "<chuỗi|hằng|tên>"
    python .agents/skills/ca-decompile-port/cfn.py show <tên|địa chỉ>
    python .agents/skills/ca-decompile-port/cfn.py callers <tên>
    python .agents/skills/ca-decompile-port/cfn.py callees <tên>

## Registry class (ca_class_registry_traced.json)
Không mở file JSON trực tiếp (9 MB). Tra bằng:

    python .agents/skills/ca-decompile-port/reg.py find "<regex>"
    python .agents/skills/ca-decompile-port/reg.py show CLobbyStage
    python .agents/skills/ca-decompile-port/reg.py addr sub_6B3B7E
    python .agents/skills/ca-decompile-port/reg.py asset "lobby"

- Registry chỉ để **định vị**. Bằng chứng là code đọc được bằng `cfn.py show <địa chỉ>`.
- Chỉ dùng method có trạng thái `KHỚP`. `LỆCH` hoặc `KHÔNG CÓ`: ghi UNKNOWN.
- Không dùng số dòng trong `source_ref`: nó chỉ tới ca.exe.c, không phải các part.
- `description`, `events`, tên class gán cho hàm có thể là suy đoán, kể cả khi ghi `proven`. Kiểm lại trong code.
- Asset: chỉ dùng đường dẫn do lệnh `asset` in ra. File có tên liên quan chưa chứng minh là màn hình đó dùng nó; phải thấy tên đó trong code hoặc file dữ liệu.

## Quy trình
0. **Khoanh vùng.** `reg.py show <Class>` để lấy địa chỉ hàm của màn hình.
1. **Tìm điểm vào.** Nếu registry không có, `cfn.py find` theo chuỗi có thật: tên ảnh, tên file dữ liệu, text thông báo. Lấy tên từ thư mục asset, đừng tự nghĩ ra.
2. **Lần theo.** `show` hàm khớp, rồi `callers` / `callees`. Tối đa 3 tầng, sau đó dừng và báo cáo.
3. **Ghi spec** vào `specs/<tên>.md` theo mẫu dưới. Chưa viết GDScript.
4. **Chờ người dùng duyệt spec.**
5. **Code** đúng theo spec đã duyệt. Mỗi khối logic kèm comment `# src: sub_XXXX @ADDR`.
6. **Đối chiếu** từng dòng spec với code, liệt kê chỗ lệch.

## Mẫu spec
    # <Màn hình / cơ chế>
    ## Phần tử giao diện
    | id | loại | asset | x | y | w | h | bằng chứng |
    ## Hành vi
    | sự kiện | điều kiện | kết quả | bằng chứng |
    ## UNKNOWN
    - <cái chưa biết> | đã tìm bằng: <lệnh đã chạy>

## Đọc code Hex-Rays
- `v1`, `a2`, `dword_XXXX` chưa rõ nghĩa: giữ nguyên tên, chỉ đặt tên mới khi nêu được bằng chứng.
- `*(this + N)`: kiểm tra kiểu của `this`. Nếu là `_DWORD *` thì offset byte là 4*N.
- Lời gọi dạng `(*(...)(*this + N))(...)` là vtable: ghi `UNKNOWN`, không đoán hàm đích.
- Chú ý phép chia số nguyên, tràn số, signed/unsigned khi chuyển sang GDScript.
