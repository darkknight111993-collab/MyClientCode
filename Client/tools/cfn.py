#!/usr/bin/env python3
"""Tra cứu ca_part1.c + ca_part2.c (Hex-Rays) mà không cần đọc cả file.

  python cfn.py find <regex>        hàm nào chứa chuỗi/hằng số/tên này
  python cfn.py show <tên|địa chỉ>  in một hàm (--from N: đọc tiếp từ dòng N của hàm)
  python cfn.py callers <tên>       ai gọi hàm này
  python cfn.py callees <tên>       hàm này gọi những hàm nào
Tuỳ chọn: --files a.c b.c (mặc định ca_part1.c ca_part2.c, ĐÚNG THỨ TỰ cắt)
"""
import argparse
import re
import sys

SEP = re.compile(r"^//----- \(([0-9A-Fa-f]+)\)")
NAME = re.compile(r"([A-Za-z_?~][\w:~?@$]*)\s*\(")
SKIP = {"__declspec", "__spoils", "__usercall", "__userpurge", "if", "sizeof"}
MAX_LINES = 200


def load(paths):
    """Nối các part thành một dòng chảy, để hàm bị cắt ở ranh giới vẫn liền."""
    lines = []
    for p in paths:
        with open(p, encoding="utf-8", errors="replace") as f:
            lines += [(p, n, t.rstrip("\r\n")) for n, t in enumerate(f, 1)]
    return lines


def index(lines):
    starts = [i for i, (_, _, t) in enumerate(lines) if SEP.match(t)]
    if not starts:
        sys.exit("Không thấy dòng '//----- (ADDR)'. File không còn header Hex-Rays.")
    funcs = []
    for s, e in zip(starts, starts[1:] + [len(lines)]):
        addr = SEP.match(lines[s][2]).group(1).upper()
        name = "sub_" + addr.lstrip("0")
        for _, _, t in lines[s + 1:e]:
            if t.startswith("//") or not t.strip():
                continue
            found = [n for n in NAME.findall(t) if n not in SKIP]
            if found:
                name = found[0]
                break
        funcs.append((addr, name, s, e))
    return funcs


def label(lines, f):
    path, n, _ = lines[f[2]]
    return f"{f[1]} @{f[0]} ({path}:{n})"


def lookup(funcs, key):
    k = key.upper().removeprefix("0X").lstrip("0")
    hit = [f for f in funcs if f[1] == key] or [f for f in funcs if f[0].lstrip("0") == k]
    if not hit:
        sys.exit(f"KHÔNG TÌM THẤY: {key}. Không được đoán nội dung hàm này.")
    return hit


def body(lines, f):
    return "\n".join(t for _, _, t in lines[f[2]:f[3]])


def word(name):
    return re.compile(r"(?<![\w:])" + re.escape(name) + r"(?![\w:])")


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("cmd", choices=["find", "show", "callers", "callees"])
    ap.add_argument("key")
    ap.add_argument("--from", dest="start", type=int, default=1)
    ap.add_argument("--files", nargs="+", default=["ca_part1.c", "ca_part2.c"])
    a = ap.parse_args()
    sys.stdout.reconfigure(encoding="utf-8", errors="replace")
    lines = load(a.files)
    funcs = index(lines)

    if a.cmd == "find":
        rx = re.compile(a.key)
        total = 0
        for f in funcs:
            hits = [(p, n, t) for p, n, t in lines[f[2]:f[3]] if rx.search(t)]
            if not hits:
                continue
            total += 1
            if total <= 30:
                print(label(lines, f))
                for p, n, t in hits[:3]:
                    print(f"    {p}:{n}: {t.strip()[:140]}")
        print(f"-- {total} hàm khớp" + (" (chỉ in 30, hãy thu hẹp)" if total > 30 else ""))
    elif a.cmd == "show":
        for f in lookup(funcs, a.key)[:3]:
            chunk = lines[f[2]:f[3]]
            print(label(lines, f))
            first = max(a.start, 1) - 1
            for i, (_, _, t) in enumerate(chunk[first:first + MAX_LINES], first + 1):
                print(f"{i:5} {t}")
            if first + MAX_LINES < len(chunk):
                print(f"-- CÒN TIẾP: thêm --from {first + MAX_LINES + 1}")
    elif a.cmd == "callers":
        for target in lookup(funcs, a.key):
            rx = word(target[1])
            found = [f for f in funcs if f != target and rx.search(body(lines, f))]
            for f in found:
                print(label(lines, f))
            print(f"-- {len(found)} nơi gọi/tham chiếu {target[1]} (không thấy được lời gọi qua vtable)")
    else:
        by_name = {f[1]: f for f in funcs}
        for target in lookup(funcs, a.key):
            names = dict.fromkeys(NAME.findall(body(lines, target)))
            for n in names:
                if n in by_name and n != target[1]:
                    print(label(lines, by_name[n]))


if __name__ == "__main__":
    main()
