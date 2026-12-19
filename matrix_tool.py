#!/usr/bin/env python3
"""
matrix_tool.py (v3.3)
Asset manifest search, compaction, and JSON registry auditing tool.
Supports both full `assets_manifest.txt` and compact `assets_compact.txt` ([FIMST] flags).
"""

from __future__ import annotations

import argparse
import json
import os
import re
import sys
from collections import defaultdict
from pathlib import Path
from typing import Any, Dict, Iterable, List, Optional, Set, Tuple

ROOT_PREFIXES = ("fx/", "charte/", "emote/", "fxasset/")
ASSET_EXTS = (".png", ".ogg", ".jpg", ".jpeg", ".json", ".xml", ".tres", ".bin", ".txt")
COMPACT_LINE_RE = re.compile(r"^(.+?)/\s+\[([A-Z]+)\]$")
FRAME_NUM_RE = re.compile(r"(\d+)\.png$", re.IGNORECASE)


class ManifestIndex:
    def __init__(self) -> None:
        self.files: Set[str] = set()
        self.folders: Dict[str, Set[str]] = {}
        self.is_compact: bool = False
        self.raw_lines: List[str] = []

    def has_path(self, raw_path: str) -> Tuple[bool, str]:
        """
        Validate an asset path (file or folder) against the loaded manifest.
        Returns (is_valid, reason).
        """
        path = raw_path.strip().replace("\\", "/").lstrip("/")
        if path.startswith("res://"):
            # Strip res://Assets/ or res://Client/Assets/ if present
            for marker in ("Client/Assets/", "Assets/"):
                if marker in path:
                    path = path.split(marker, 1)[1]
                    break
            else:
                path = path[len("res://"):]

        # 1. Exact file match
        if path in self.files:
            return True, "exact_file"

        # 2. Folder path match (e.g. "fx/Bomb/Bomb00" or "fx/Bomb/Bomb00/")
        folder_key = path.rstrip("/")
        if folder_key in self.folders:
            return True, f"folder[{''.join(sorted(self.folders[folder_key]))}]"

        # 3. Compact manifest virtual file resolution
        if self.is_compact:
            parts = path.rsplit("/", 1)
            if len(parts) == 2:
                parent, name = parts
                if parent in self.folders:
                    flags = self.folders[parent]
                    if name == "meta.json" and "M" in flags:
                        return True, "compact_flag[M]"
                    if name == "sprite.json" and "S" in flags:
                        return True, "compact_flag[S]"
                    if name == "frames.tres" and "T" in flags:
                        return True, "compact_flag[T]"

            # Check <folder>/frames/*.png or <folder>/images/*.png
            parts2 = path.rsplit("/", 2)
            if len(parts2) == 3:
                parent, sub, name = parts2
                if parent in self.folders and name.lower().endswith(".png"):
                    flags = self.folders[parent]
                    if sub == "frames" and "F" in flags:
                        return True, "compact_flag[F]"
                    if sub == "images" and "I" in flags:
                        return True, "compact_flag[I]"

        return False, "not_found"


def load_manifest(manifest_path: str | Path) -> ManifestIndex:
    path = Path(manifest_path)
    if not path.is_file():
        raise FileNotFoundError(f"Manifest not found: {path}")

    index = ManifestIndex()
    with path.open("r", encoding="utf-8-sig") as f:
        for line in f:
            stripped = line.strip()
            if not stripped or stripped.startswith("#"):
                continue
            stripped = stripped.replace("\\", "/")
            index.raw_lines.append(stripped)

            m = COMPACT_LINE_RE.match(stripped)
            if m:
                index.is_compact = True
                folder_path = m.group(1).rstrip("/")
                flags = set(m.group(2))
                index.folders[folder_path] = flags
            else:
                index.files.add(stripped)
                # Register parent folder prefixes for full manifest folder-level lookups
                parts = stripped.split("/")
                if len(parts) >= 2:
                    parent = "/".join(parts[:-1])
                    if parent not in index.folders:
                        index.folders[parent] = set()
                    # Also register grandparent when inside frames/ or images/
                    if len(parts) >= 3 and parts[-2] in ("frames", "images"):
                        grandparent = "/".join(parts[:-2])
                        if grandparent not in index.folders:
                            index.folders[grandparent] = set()
                        index.folders[grandparent].add("F" if parts[-2] == "frames" else "I")

    return index


def find_asset(
    keyword: str,
    manifest_path: str | Path = "assets_compact.txt",
    folder: Optional[str] = None,
    ext: Optional[str] = None,
    limit: int = 50,
) -> List[str]:
    index = load_manifest(manifest_path)
    kw = keyword.lower()
    folder_prefix = folder.strip("/").lower() + "/" if folder else None
    ext_suffix = ("." + ext.lstrip(".")).lower() if ext else None

    results: List[str] = []
    for line in index.raw_lines:
        low = line.lower()
        if kw not in low:
            continue
        if folder_prefix and not low.startswith(folder_prefix):
            continue
        if ext_suffix:
            # Strip trailing compact flags before checking extension
            clean = line.split(" [", 1)[0].lower()
            if not clean.endswith(ext_suffix):
                continue
        results.append(line)
        if len(results) >= limit:
            break
    return results


def _looks_like_asset_path(val: str) -> bool:
    s = val.strip().replace("\\", "/")
    if not s or " " in s and not s.startswith(ROOT_PREFIXES):
        return False
    if s.startswith("res://"):
        for marker in ("Client/Assets/", "Assets/"):
            if marker in s:
                s = s.split(marker, 1)[1]
                break
    if s.startswith(ROOT_PREFIXES):
        return True
    if "/" in s and s.lower().endswith(ASSET_EXTS):
        return True
    return False


def _extract_strings(obj: Any, path_prefix: str = "") -> Iterable[Tuple[str, str]]:
    if isinstance(obj, dict):
        for k, v in obj.items():
            sub = f"{path_prefix}.{k}" if path_prefix else str(k)
            yield from _extract_strings(v, sub)
    elif isinstance(obj, list):
        for i, item in enumerate(obj):
            sub = f"{path_prefix}[{i}]"
            yield from _extract_strings(item, sub)
    elif isinstance(obj, str):
        if _looks_like_asset_path(obj):
            yield path_prefix, obj


def audit_assets(
    data_dir: str | Path,
    manifest_path: str | Path = "assets_manifest.txt",
    fail_on_error: bool = False,
) -> int:
    index = load_manifest(manifest_path)
    target = Path(data_dir)
    if not target.exists():
        print(f"[ERROR] Path does not exist: {target}", file=sys.stderr)
        return 1

    json_files = [target] if target.is_file() else sorted(target.rglob("*.json"))
    total_checked = 0
    total_failed = 0

    for jf in json_files:
        try:
            with jf.open("r", encoding="utf-8-sig") as f:
                data = json.load(f)
        except Exception as exc:
            print(f"[ERROR] Failed to parse {jf}: {exc}", file=sys.stderr)
            total_failed += 1
            continue

        for key_path, asset_val in _extract_strings(data):
            total_checked += 1
            ok, reason = index.has_path(asset_val)
            if not ok:
                total_failed += 1
                print(f"[FAIL] {jf} :: {key_path} -> {asset_val} ({reason})")

    mode = "compact" if index.is_compact else "full"
    print(f"[AUDIT] Checked {total_checked} asset references across {len(json_files)} JSON file(s) using {mode} manifest.")
    print(f"[AUDIT] Passed: {total_checked - total_failed} | Failed: {total_failed}")

    if fail_on_error and total_failed > 0:
        return 1
    return 0


def compact_manifest(
    input_path: str | Path = "assets_manifest.txt",
    output_path: str | Path = "assets_compact.txt",
    mark_gaps: bool = False,
) -> None:
    inp = Path(input_path)
    out = Path(output_path)

    standalone_files: List[str] = []
    folder_flags: Dict[str, Set[str]] = defaultdict(set)
    folder_frame_nums: Dict[str, List[int]] = defaultdict(list)

    with inp.open("r", encoding="utf-8-sig") as f:
        for raw in f:
            line = raw.strip().replace("\\", "/")
            if not line or line.startswith("#"):
                continue

            parts = line.split("/")
            if len(parts) >= 3 and parts[-2] == "frames" and parts[-1].lower().endswith(".png"):
                parent = "/".join(parts[:-2])
                folder_flags[parent].add("F")
                if mark_gaps:
                    m = FRAME_NUM_RE.search(parts[-1])
                    if m:
                        folder_frame_nums[parent].append(int(m.group(1)))
                continue

            if len(parts) >= 3 and parts[-2] == "images" and parts[-1].lower().endswith(".png"):
                parent = "/".join(parts[:-2])
                folder_flags[parent].add("I")
                continue

            if len(parts) >= 2 and parts[-1] == "meta.json":
                parent = "/".join(parts[:-1])
                folder_flags[parent].add("M")
                continue

            if len(parts) >= 2 and parts[-1] == "sprite.json":
                parent = "/".join(parts[:-1])
                folder_flags[parent].add("S")
                continue

            if len(parts) >= 2 and parts[-1] == "frames.tres":
                parent = "/".join(parts[:-1])
                folder_flags[parent].add("T")
                continue

            standalone_files.append(line)

    standalone_files.sort()
    with out.open("w", encoding="utf-8", newline="\n") as f:
        f.write("# COMPACT ASSET MANIFEST (generated from assets_manifest.txt)\n")
        f.write("# Flags on folder lines: F=frames/*.png, I=images/*.png, M=meta.json, S=sprite.json, T=frames.tres")
        if mark_gaps:
            f.write(", G=non-zero-start or gapped frame numbers")
        f.write("\n")
        for sf in standalone_files:
            f.write(f"{sf}\n")
        for folder in sorted(folder_flags.keys()):
            flags = set(folder_flags[folder])
            if mark_gaps and folder in folder_frame_nums:
                nums = sorted(set(folder_frame_nums[folder]))
                if nums and (nums[0] != 0 or nums != list(range(nums[0], nums[-1] + 1))):
                    flags.add("G")
            flag_str = "".join(sorted(flags))
            f.write(f"{folder}/ [{flag_str}]\n")

    print(f"[COMPACT] Wrote {len(standalone_files)} standalone files and {len(folder_flags)} folders to {out}")


def main(argv: Optional[List[str]] = None) -> int:
    parser = argparse.ArgumentParser(description="Matrix Tool v3.3 - Asset Manifest Utility")
    sub = parser.add_subparsers(dest="command", required=True)

    p_find = sub.add_parser("find-asset", help="Search assets in manifest")
    p_find.add_argument("keyword", help="Substring to search for")
    p_find.add_argument("--manifest", default="assets_compact.txt", help="Manifest file path")
    p_find.add_argument("--folder", default=None, help="Filter by top-level folder (e.g. fx)")
    p_find.add_argument("--ext", default=None, help="Filter by file extension (e.g. ogg)")
    p_find.add_argument("--limit", type=int, default=50, help="Max results")

    p_audit = sub.add_parser("audit-assets", help="Audit JSON data files against manifest")
    p_audit.add_argument("data_dir", help="Directory or JSON file to audit")
    p_audit.add_argument("--manifest", default="assets_manifest.txt", help="Manifest file path")
    p_audit.add_argument("--fail-on-error", action="store_true", help="Exit with code 1 if any asset is missing")

    p_compact = sub.add_parser("compact-manifest", help="Generate assets_compact.txt from assets_manifest.txt")
    p_compact.add_argument("--input", default="assets_manifest.txt", help="Full manifest path")
    p_compact.add_argument("--output", default="assets_compact.txt", help="Compact manifest output path")
    p_compact.add_argument("--mark-gaps", action="store_true", help="Add 'G' flag for gapped/non-zero-start frames")

    args = parser.parse_args(argv)

    if args.command == "find-asset":
        matches = find_asset(args.keyword, args.manifest, args.folder, args.ext, args.limit)
        for m in matches:
            print(m)
        print(f"--- {len(matches)} result(s) ---")
        return 0

    if args.command == "audit-assets":
        return audit_assets(args.data_dir, args.manifest, args.fail_on_error)

    if args.command == "compact-manifest":
        compact_manifest(args.input, args.output, args.mark_gaps)
        return 0

    return 0


if __name__ == "__main__":
    raise SystemExit(main())