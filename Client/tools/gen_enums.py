#!/usr/bin/env python3
"""Generate GDScript enum files in data/enums/ from ca_list_of_enums.json."""

from __future__ import annotations

import argparse
import json
import re
import sys
from pathlib import Path

CLIENT_ROOT = Path(__file__).resolve().parent.parent
REPO_ROOT = CLIENT_ROOT.parent

EXPORT_CATEGORIES = {
    "Gameplay",
    "Tile & Map",
    "Audio & Assets",
    "Stage & Flow",
    "UI Framework",
    "Win32 / System",
}

FILE_GROUPS = [
    ("gameplay_enums.gd", "GameplayEnums", {"Gameplay"}),
    ("map_enums.gd", "MapEnums", {"Tile & Map"}),
    ("asset_enums.gd", "AssetEnums", {"Audio & Assets"}),
    ("stage_enums.gd", "StageEnums", {"Stage & Flow", "UI Framework"}),
    ("system_enums.gd", "SystemEnums", {"Win32 / System"}),
]

HEADER = "# AUTO-GENERATED from ca_list_of_enums.json. DO NOT EDIT MANUALLY.\n"


def find_enums_json(explicit: str | None) -> Path:
    if explicit:
        p = Path(explicit)
        if p.exists():
            return p
        raise FileNotFoundError(f"Enum JSON not found: {p}")
    candidates = [
        REPO_ROOT / "AnalizeVNClient" / "ca_list_of_enums.json",
        CLIENT_ROOT / "Assets" / "ca_list_of_enums.json",
    ]
    for c in candidates:
        if c.exists():
            return c
    raise FileNotFoundError(
        "ca_list_of_enums.json not found in AnalizeVNClient/ or Client/Assets/"
    )


def sanitize_ident(name: str) -> str:
    cleaned = re.sub(r"[^A-Za-z0-9_]", "_", name.strip())
    if not cleaned or cleaned[0].isdigit():
        cleaned = f"E_{cleaned}"
    return cleaned


def render_enum(enum_obj: dict) -> list[str]:
    ename = sanitize_ident(enum_obj["name"])
    desc = (enum_obj.get("description") or "").strip().replace("\n", " ")
    lines: list[str] = []
    if desc:
        lines.append(f"# {desc}")
    lines.append(f"enum {ename} {{")
    seen_members: set[str] = set()
    for m in enum_obj.get("members", []):
        mname = sanitize_ident(m["name"])
        if mname in seen_members:
            mname = f"{mname}_{m['value']}"
        seen_members.add(mname)
        val = m["value"]
        note = (m.get("note") or "").strip().replace("\n", " ")
        if note:
            lines.append(f"\t{mname} = {val}, # {note}")
        else:
            lines.append(f"\t{mname} = {val},")
    lines.append("}")
    return lines


def main() -> int:
    parser = argparse.ArgumentParser(description="Generate Godot 4 enums from ca_list_of_enums.json")
    parser.add_argument("--input", default=None, help="Path to ca_list_of_enums.json")
    parser.add_argument("--out-dir", default=str(CLIENT_ROOT / "data" / "enums"), help="Output directory")
    args = parser.parse_args()

    src = find_enums_json(args.input)
    out_dir = Path(args.out_dir)
    out_dir.mkdir(parents=True, exist_ok=True)

    with src.open("r", encoding="utf-8") as f:
        payload = json.load(f)

    enums = payload.get("enums", [])
    exported = [
        e for e in enums
        if e.get("category") in EXPORT_CATEGORIES
        and not str(e.get("name", "")).startswith("ESwitch_")
    ]

    total_enums = 0
    total_members = 0
    for filename, class_name, categories in FILE_GROUPS:
        group_enums = sorted(
            [e for e in exported if e.get("category") in categories],
            key=lambda x: x.get("name", ""),
        )
        lines = [HEADER, f"class_name {class_name}", "extends RefCounted", ""]
        for e in group_enums:
            lines.extend(render_enum(e))
            lines.append("")
            total_enums += 1
            total_members += len(e.get("members", []))

        out_path = out_dir / filename
        out_path.write_text("\n".join(lines).rstrip() + "\n", encoding="utf-8")
        print(f"[gen_enums] wrote {out_path.relative_to(CLIENT_ROOT)} ({len(group_enums)} enums)")

    skipped = len(enums) - total_enums
    print(f"[gen_enums] source={src} | exported={total_enums} enums ({total_members} members) | filtered_out={skipped}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
