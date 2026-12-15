#!/usr/bin/env python3
"""Tra ca_class_registry_traced.json, lọc bỏ phần đoán, đối chiếu với ca_part*.c.

  python reg.py find <regex>    class nào khớp tên/mô tả/tên method
  python reg.py show <Class>    class: kế thừa, UI con, method có địa chỉ
  python reg.py addr <hex|sub_X> địa chỉ này thuộc class nào
  python reg.py check           tỉ lệ chữ ký JSON khớp với ca_part*.c
  python reg.py asset <regex>   tìm file trong assets/ theo đường dẫn
"""
import argparse
import json
import os
import re
import sys

import cfn

squash = lambda s: re.sub(r"\s+", "", s or "")


def source(files):
    """địa chỉ (int) -> chữ ký đọc từ file .c"""
    lines = cfn.load(files)
    out = {}
    for addr, _, s, e in cfn.index(lines):
        sig = []
        for _, _, t in lines[s + 1:e]:
            if t.startswith("{"):
                break
            if not t.startswith("//"):
                sig.append(t)
        out[int(addr, 16)] = squash("".join(sig))
    return out


def status(m, src):
    got = src.get(int(m["addr"], 16))
    if got is None:
        return "KHÔNG CÓ"
    return "KHỚP" if squash(m.get("signature")) == got else "LỆCH"


def real(items):
    return [x for x in items if x.get("evidence") != "guess"]


def with_addr(c):
    return [m for m in real(c["methods"]) if re.fullmatch(r"0x[0-9A-Fa-f]+", m.get("addr") or "")]


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("cmd", choices=["find", "show", "addr", "check", "asset"])
    ap.add_argument("key", nargs="?", default="")
    ap.add_argument("--json", default="ca_class_registry_traced.json")
    ap.add_argument("--files", nargs="+", default=["ca_part1.c", "ca_part2.c"])
    ap.add_argument("--assets", default="assets")
    a = ap.parse_args()
    sys.stdout.reconfigure(encoding="utf-8", errors="replace")

    if a.cmd == "asset":
        if not os.path.isdir(a.assets):
            sys.exit(f"Không thấy thư mục {a.assets}")
        rx = re.compile(a.key, re.I)
        hits = sorted(p for d, _, fs in os.walk(a.assets) for f in fs
                      if rx.search(p := os.path.join(d, f).replace("\\", "/")))
        print("\n".join(hits[:100]))
        print(f"-- {len(hits)} file" + (" (chỉ in 100)" if len(hits) > 100 else ""))
        return

    with open(a.json, encoding="utf-8-sig") as f:
        classes = json.load(f)["classes"]

    if a.cmd == "find":
        rx = re.compile(a.key, re.I)
        hits = [c for c in classes if rx.search(c["name"]) or rx.search(c["description"])
                or any(rx.search(m["name"]) for m in with_addr(c))]
        for c in hits[:40]:
            print(f"{c['name']} [{c['family']}] {c['description'][:100]}")
        print(f"-- {len(hits)} class")
    elif a.cmd == "show":
        hits = [c for c in classes if c["name"] == a.key]
        if not hits:
            sys.exit(f"KHÔNG CÓ class {a.key}. Dùng find.")
        src = source(a.files)
        for c in hits:
            print(f"{c['name']} : {', '.join(c['baseClasses']) or '-'}")
            print(f"mô tả (chỉ là gợi ý, chưa phải bằng chứng): {c['description']}")
            for u in real(c["children"]):
                print(f"  con: {u.get('className')} [{u.get('evidence')}] {u.get('note', '')}")
            for m in with_addr(c):
                print(f"  {m['addr']} {m['name']}  [{status(m, src)}]")
    elif a.cmd == "addr":
        k = int(a.key.lower().removeprefix("sub_"), 16)
        for c in classes:
            for m in with_addr(c):
                if int(m["addr"], 16) == k:
                    print(f"{c['name']} :: {m['name']}  {m.get('signature', '')}")
    else:
        src = source(a.files)
        seen = {m["addr"]: status(m, src) for c in classes for m in with_addr(c)
                if m.get("signature")}
        for s in ("KHỚP", "LỆCH", "KHÔNG CÓ"):
            n = sum(v == s for v in seen.values())
            print(f"{s}: {n}/{len(seen)}")


if __name__ == "__main__":
    main()
