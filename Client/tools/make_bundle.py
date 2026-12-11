#!/usr/bin/env python3
"""Generate a lightweight class index bundle in docs/migration/bundles/<Class>.md."""

from __future__ import annotations

import argparse
import json
import re
import sys
from pathlib import Path

CLIENT_ROOT = Path(__file__).resolve().parent.parent
REPO_ROOT = CLIENT_ROOT.parent


def find_file(filename: str, explicit: str | None = None) -> Path:
    if explicit:
        p = Path(explicit)
        if p.exists():
            return p
        raise FileNotFoundError(f"File not found: {p}")
    for c in (
        REPO_ROOT / "AnalizeVNClient" / filename,
        CLIENT_ROOT / "Assets" / filename,
    ):
        if c.exists():
            return c
    raise FileNotFoundError(f"{filename} not found in AnalizeVNClient/ or Client/Assets/")


def extract_c_function(c_path: Path, addr_hex: str, func_name: str, max_lines: int = 120) -> str | None:
    """Best-effort extraction of a single function body from ca.exe.c when --inline-c is used."""
    if not c_path.exists():
        return None
    addr_short = addr_hex.lower().replace("0x", "").lstrip("0") if addr_hex else ""
    patterns = [f"sub_{addr_short.upper()}"] if addr_short else []
    short_name = func_name.split("::")[-1]
    if short_name and short_name not in patterns:
        patterns.append(short_name)

    regex = re.compile(r"\b(" + "|".join(re.escape(p) for p in patterns) + r")\s*\(")
    lines = c_path.read_text(encoding="utf-8", errors="replace").splitlines()
    for idx, line in enumerate(lines):
        if not line.startswith((" ", "\t", "/")) and regex.search(line) and not line.rstrip().endswith(";"):
            snippet = lines[idx : idx + max_lines]
            out = []
            depth = 0
            started = False
            for sline in snippet:
                out.append(sline)
                if "{" in sline:
                    started = True
                depth += sline.count("{") - sline.count("}")
                if started and depth <= 0:
                    break
            return "\n".join(out)
    return None


def suggest_sim_path(class_name: str) -> str:
    clean = class_name[1:] if class_name.startswith("C") and len(class_name) > 1 and class_name[1].isupper() else class_name
    snake = re.sub(r"(?<!^)(?=[A-Z])", "_", clean).lower()
    snake = re.sub(r"g_o_", "go_", snake)
    return f"sim/{snake}.gd"


def main() -> int:
    parser = argparse.ArgumentParser(description="Build lightweight class bundle for /analyst.")
    parser.add_argument("--class", dest="class_name", required=True, help="Original class name (e.g. CGOBomb)")
    parser.add_argument("--methods", default="", help="Comma-separated method name/address filter")
    parser.add_argument("--inline-c", action="store_true", help="Inline matching C bodies from ca.exe.c")
    parser.add_argument("--out", default="", help="Output Markdown path")
    args = parser.parse_args()

    reg_path = find_file("ca_class_registry_traced.json")
    enum_path = find_file("ca_list_of_enums.json")
    manifest_path = CLIENT_ROOT / "specs" / "port_manifest.json"

    reg = json.loads(reg_path.read_text(encoding="utf-8"))
    enums = json.loads(enum_path.read_text(encoding="utf-8")).get("enums", [])
    manifest = json.loads(manifest_path.read_text(encoding="utf-8")) if manifest_path.exists() else {"classes": {}}

    classes_list = reg.get("classes", [])
    by_name = {c["name"]: c for c in classes_list} if isinstance(classes_list, list) else classes_list
    cls = by_name.get(args.class_name)
    if cls is None:
        print(f"ERROR: Class '{args.class_name}' not found in {reg_path}", file=sys.stderr)
        return 1

    m_entry = manifest.get("classes", {}).get(args.class_name, {})
    ported_methods = m_entry.get("methods", {})
    missing_items = m_entry.get("missing", [])
    method_filter = [m.strip().lower() for m in args.methods.split(",") if m.strip()]

    methods = cls.get("methods", [])
    if method_filter:
        methods = [
            m for m in methods
            if any(
                flt in str(m.get("name", "")).lower() or flt in str(m.get("addr", "")).lower()
                for flt in method_filter
            )
        ]

    method_addrs = {str(m.get("addr", "")).lower() for m in cls.get("methods", []) if m.get("addr")}
    method_names = {str(m.get("name", "")).lower() for m in cls.get("methods", []) if m.get("name")}

    related_enums = []
    for e in enums:
        used = e.get("usedByClasses") or []
        crefs = e.get("codeRefs") or []
        hit = args.class_name in used
        if not hit:
            for ref in crefs:
                rstr = str(ref).lower()
                if any(a in rstr for a in method_addrs if a) or any(n in rstr for n in method_names if n):
                    hit = True
                    break
        if hit:
            related_enums.append(e)

    c_path = REPO_ROOT / "AnalizeVNClient" / "ca.exe.c"
    out_path = Path(args.out) if args.out else CLIENT_ROOT / "docs" / "migration" / "bundles" / f"{args.class_name}.md"
    out_path.parent.mkdir(parents=True, exist_ok=True)

    lines: list[str] = [
        f"# Class Bundle: `{args.class_name}`",
        "",
        f"- **Family:** `{cls.get('family', 'unknown')}` | **Confidence:** `{cls.get('confidence', 'unknown')}`",
        f"- **Description:** {cls.get('description') or 'N/A'}",
        f"- **Target Godot File:** `{m_entry.get('godot_file') or suggest_sim_path(args.class_name)}`",
        "",
        "## 1. Current Port Status",
        f"- **Status:** `{m_entry.get('status', 'not_started')}`",
        f"- **Already ported methods ({len(ported_methods)}):** {', '.join(f'`{k}`' for k in sorted(ported_methods)) or 'None'}",
        f"- **Missing:** {', '.join(f'`{x}`' for x in missing_items) or 'None listed'}",
        "",
        "## 2. Hierarchy & Struct Layout",
        f"- **Base Classes:** {', '.join(f'`{b}`' for b in cls.get('baseClasses', [])) or 'None'}",
        f"- **Derived Classes:** {', '.join(f'`{d}`' for d in cls.get('derivedClasses', [])) or 'None'}",
    ]
    children = cls.get("children", [])
    if children:
        lines.append("- **Owned / Embedded Children:**")
        for ch in children:
            lines.append(f"  - `{ch.get('className')}` ({ch.get('kind')}, offset={ch.get('memberOffset')}): {ch.get('note', '')}")

    lines.extend([
        "",
        "| Offset | Field | Type | Size | Evidence | Description |",
        "| :--- | :--- | :--- | :--- | :--- | :--- |",
    ])
    for fld in cls.get("fields", []):
        desc = str(fld.get("description", "")).replace("|", "\\|").replace("\n", " ")
        lines.append(
            f"| `{fld.get('offset', '')}` | `{fld.get('name', '')}` | `{fld.get('type', '')}` | {fld.get('size', '')} | {fld.get('evidence', '')} | {desc} |"
        )

    lines.extend([
        "",
        f"## 3. Target Methods ({len(methods)})",
        "| Addr | Name | Kind | Signature |",
        "| :--- | :--- | :--- | :--- |",
    ])
    for m in methods:
        sig = str(m.get("signature", "")).replace("|", "\\|")
        lines.append(f"| `{m.get('addr') or 'N/A'}` | `{m.get('name', '')}` | `{m.get('kind', '')}` | `{sig}` |")

    if args.inline_c:
        lines.extend(["", "### Inlined C Bodies (`--inline-c`)"])
        for m in methods:
            body = extract_c_function(c_path, str(m.get("addr") or ""), str(m.get("name") or ""))
            if body:
                lines.append(f"#### `{m.get('name')}` (`{m.get('addr')}`)")
                lines.append("```c")
                lines.append(body)
                lines.append("```")

    lines.extend(["", f"## 4. Related Enums ({len(related_enums)})"])
    for e in related_enums:
        lines.append(f"- **`{e.get('name')}`** (`{e.get('category')}`): {e.get('description', '')}")
        sample_m = ", ".join(f"`{m['name']}={m['value']}`" for m in e.get("members", [])[:8])
        if sample_m:
            lines.append(f"  - Members: {sample_m}" + (" ..." if len(e.get("members", [])) > 8 else ""))

    lines.extend(["", "## 5. Events & Related Classes"])
    for ev in cls.get("events", []):
        lines.append(f"- **Event `{ev.get('name')}`** (`{ev.get('addr') or 'N/A'}`): {ev.get('trigger', '')} -> `{ev.get('handler', '')}`")
    for rel in cls.get("relatedClasses", []):
        lines.append(f"- **Related `{rel.get('className')}`** ({rel.get('relation', '')}): {rel.get('note', '')}")

    out_path.write_text("\n".join(lines).rstrip() + "\n", encoding="utf-8")
    print(f"[make_bundle] wrote {out_path} ({len(methods)} methods, {len(related_enums)} enums)")
    return 0


if __name__ == "__main__":
    sys.exit(main())
