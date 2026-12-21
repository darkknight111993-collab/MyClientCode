"""Cat ham tu file Hex-Rays .c thanh goi viec nho.
  python pack.py find ca.exe.c Bomb               # ham co ten/noi dung chua 'Bomb'
  python pack.py task ca.exe.c 001 sub_401000 --depth 1
"""
import argparse, pathlib, re, sys

MARK = re.compile(r"^//----- \(([0-9A-Fa-f]+)\) -+", re.M)
NAME = re.compile(r"([A-Za-z_~?$][\w:~?$]*)(?:@<[^>]+>)?\s*\(")
WORD = re.compile(r"[A-Za-z_]\w*")
SKIP = {"__declspec", "__spoils", "__usercall", "__userpurge",
        "__cdecl", "__stdcall", "__thiscall", "__fastcall"}
SUB_EA = re.compile(r"^sub_([0-9A-Fa-f]+)$")


def _first_name(text):
    return next((n for n in NAME.findall(text) if n not in SKIP), None)


def load(path):
    src = pathlib.Path(path).read_text(encoding="utf-8", errors="replace")
    marks = list(MARK.finditer(src))
    funcs = {}
    if marks:
        for i, m in enumerate(marks):
            end = marks[i + 1].start() if i + 1 < len(marks) else len(src)
            body = src[m.end():end].strip()
            head = next((l for l in body.splitlines() if "(" in l and not l.startswith("//")), "")
            n = _first_name(head)
            if n:
                funcs[n] = (m.group(1), body)
        return src[:marks[0].start()], funcs

    lines = src.splitlines()
    first_start = None
    i = 0
    while i < len(lines):
        if lines[i] == "{":
            start = i - 1
            while (start > 0 and lines[start - 1].strip()
                   and not lines[start - 1].startswith(("#", "//"))
                   and lines[start - 1] != "}"):
                start -= 1
            end = i + 1
            while end < len(lines) and lines[end] != "}":
                end += 1
            if end < len(lines) and start >= 0:
                sig = " ".join(lines[start:i])
                n = _first_name(sig)
                if n:
                    if first_start is None:
                        first_start = start
                    ea_m = SUB_EA.match(n)
                    ea = ea_m.group(1) if ea_m else "?"
                    funcs[n] = (ea, "\n".join(lines[start:end + 1]))
            i = end + 1
            continue
        i += 1
    if not funcs:
        sys.exit("Khong thay ham nao (ca marker '//----- (addr) ---' lan khoi ham top-level)")
    return "\n".join(lines[:first_start or 0]), funcs


def collect(funcs, roots, depth):
    seen, todo = [], [(r, 0) for r in roots]
    while todo:
        name, d = todo.pop(0)
        if name in seen or name not in funcs:
            continue
        seen.append(name)
        if d < depth:
            todo += [(c, d + 1) for c in NAME.findall(funcs[name][1])]
    return seen


def types_for(header, code):
    """Lay struct/enum va khai bao global duoc code nhac toi."""
    used, out = set(WORD.findall(code)), []
    blocks = {}
    for m in re.finditer(r"^(?:struct|union|enum)\b([^\n{;]*)\n\{.*?^\};", header, re.M | re.S):
        words = WORD.findall(m.group(1).split(":")[0])
        if words:
            blocks[words[-1]] = m.group(0)
    queue, done = [w for w in used if w in blocks], set()
    while queue:
        t = queue.pop()
        if t not in done:
            done.add(t)
            out.append(blocks[t])
            queue += [w for w in WORD.findall(blocks[t]) if w in blocks]
    for line in header.splitlines():
        m = re.match(r"^[A-Za-z_][^(){}]*?\b(\w+)(\[[^\]]*\])*\s*(=[^;]*)?;", line)
        if m and m.group(1) in used:
            out.append(line)
    return "\n\n".join(out)


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("cmd", choices=["find", "task"])
    ap.add_argument("cfile")
    ap.add_argument("args", nargs="+")
    ap.add_argument("--depth", type=int, default=1)
    a = ap.parse_args()
    header, funcs = load(a.cfile)
    if a.cmd == "find":
        key = a.args[0].lower()
        for n, (ea, body) in funcs.items():
            if key in body.lower():
                print(ea, n, len(body.splitlines()), "dong")
        return
    tid, roots = a.args[0], a.args[1:]
    missing = [r for r in roots if r not in funcs]
    if not roots or missing:
        sys.exit("Thieu ten ham hoac khong tim thay: %s" % missing)
    names = collect(funcs, roots, a.depth)
    code = "\n\n".join("// %s\n%s" % (funcs[n][0], funcs[n][1]) for n in names)
    d = pathlib.Path("tasks") / tid
    d.mkdir(parents=True, exist_ok=True)
    (d / "code.c").write_text(code, encoding="utf-8")
    (d / "types.h").write_text(types_for(header, code), encoding="utf-8")
    print("%s: %d ham, ~%d token code" % (d, len(names), len(code) // 4))


if __name__ == "__main__":
    main()
