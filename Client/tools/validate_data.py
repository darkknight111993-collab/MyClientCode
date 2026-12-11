#!/usr/bin/env python3
"""Read-only cross-validation of Client/Assets static tables and map data."""

from __future__ import annotations

import argparse
import json
import struct
import sys
import xml.etree.ElementTree as ET
from collections import Counter
from pathlib import Path

CLIENT_ROOT = Path(__file__).resolve().parent.parent
ASSETS_ROOT = CLIENT_ROOT / "Assets"

TILE_TYPE_NAMES = {
    0: "Ground",
    1: "Static",
    2: "Box",
    3: "Passable",
    4: "Deco",
}


def load_json(path: Path):
    with path.open("r", encoding="utf-8") as f:
        return json.load(f)


def discover_object_tables(assets_root: Path) -> list[tuple[str, Path]]:
    """Discover ObjectTable JSONs in fixed priority order: fx -> charte -> fxasset -> emote/*."""
    ordered: list[tuple[str, Path]] = []
    priority_roots = [
        ("fx", assets_root / "fx" / "ObjectTable"),
        ("charte", assets_root / "charte" / "ObjectTable"),
        ("fxasset", assets_root / "fxasset" / "ObjectTable"),
        ("emote", assets_root / "emote" / "ObjectTable"),
    ]
    for group, root in priority_roots:
        if not root.exists():
            continue
        files = sorted(root.rglob("objecttable.json"))
        for fpath in files:
            rel = fpath.parent.relative_to(root).as_posix()
            tname = "main" if group == "fx" and rel == "ObjectTable" else f"{group}/{rel}"
            ordered.append((tname, fpath))
    return ordered


def build_multi_object_table(assets_root: Path) -> tuple[dict, dict, dict, list[str], list[str]]:
    by_table_id: dict[tuple[str, int], dict] = {}
    main_by_id: dict[int, dict] = {}
    by_name: dict[str, tuple[str, dict]] = {}
    infos: list[str] = []
    warnings: list[str] = []

    tables = discover_object_tables(assets_root)
    for tname, path in tables:
        entries = load_json(path)
        for entry in entries:
            oid = int(entry["id"])
            name = entry.get("name", "")
            by_table_id[(tname, oid)] = entry
            if tname == "main":
                main_by_id[oid] = entry
            if not name:
                continue
            if name not in by_name:
                by_name[name] = (tname, entry)
            else:
                prev_table, prev_entry = by_name[name]
                if prev_entry.get("states") == entry.get("states"):
                    infos.append(f"Duplicate identical ObjectTable name '{name}' in {prev_table} and {tname}")
                else:
                    warnings.append(
                        f"ObjectTable name collision with differing states/frames: '{name}' ({prev_table} vs {tname})"
                    )
    return by_table_id, main_by_id, by_name, infos, warnings


def validate_tile_data_xml(xml_path: Path) -> tuple[dict[str, dict], list[str], list[str]]:
    tiles: dict[str, dict] = {}
    warnings: list[str] = []
    errors: list[str] = []
    if not xml_path.exists():
        errors.append(f"Missing TileInfo data.xml: {xml_path}")
        return tiles, warnings, errors

    tree = ET.parse(xml_path)
    root = tree.getroot()
    type_counts: Counter[int] = Counter()
    for elem in root.findall("Tile"):
        name = elem.attrib.get("Name", "")
        hex_data = (elem.attrib.get("Data") or "").strip()
        if len(hex_data) != 104:
            errors.append(f"Tile '{name}' Data hex len={len(hex_data)} (expected 104 / 52 bytes)")
            continue
        raw = bytes.fromhex(hex_data)
        tile_type, w, h_or_push = struct.unpack_from("<III", raw, 0)
        type_counts[tile_type] += 1
        info = {"type": tile_type, "raw_u32_1": w, "raw_u32_2": h_or_push}
        if tile_type == 1 and (w == 0 or h_or_push == 0):
            warnings.append(f"Static tile '{name}' has zero dimension W={w}, H={h_or_push}")
        if tile_type not in TILE_TYPE_NAMES:
            warnings.append(f"Tile '{name}' has unexpected tile_type={tile_type}")
        tiles[name] = info
    print(
        "[validate_data] TileInfo data.xml decoded:",
        len(tiles),
        "tiles | types:",
        {TILE_TYPE_NAMES.get(k, str(k)): v for k, v in sorted(type_counts.items())},
    )
    return tiles, warnings, errors


def validate_sound_table(fx_root: Path) -> tuple[list[str], list[str], list[str]]:
    infos: list[str] = []
    warnings: list[str] = []
    errors: list[str] = []
    st_path = fx_root / "SoundTable" / "sound_table.json"
    if not st_path.exists():
        return infos, warnings, [f"Missing SoundTable: {st_path}"]

    data = load_json(st_path)
    vol_table = data.get("volume_table", [])
    max_vol_idx = len(vol_table) - 1

    # Build case-insensitive directory index for Wave/ and MP3/
    ci_dirs: dict[str, Path] = {}
    for top in fx_root.iterdir():
        if top.is_dir() and top.name.lower() in {"wave", "mp3"}:
            for sub in top.iterdir():
                rel = f"{top.name}/{sub.name}".lower()
                ci_dirs[rel] = sub

    total_entries = 0
    clamped_count = 0
    missing_audio = 0
    for section in ("wave", "mp3"):
        sec_dict = data.get(section, {})
        for key_str, entry in sec_dict.items():
            total_entries += 1
            try:
                _ = int(key_str)
            except ValueError:
                errors.append(f"SoundTable.{section} non-integer key: {key_str}")
                continue
            vol_level = entry.get("vol_level")
            vol = entry.get("volume")
            if vol is None and vol_level is not None and vol_level > max_vol_idx:
                clamped_count += 1
                infos.append(
                    f"SoundTable.{section}[{key_str}] has volume=null (vol_level={vol_level} > {max_vol_idx}); clamp to min(vol_level, {max_vol_idx})={vol_table[max_vol_idx]}"
                )
            elif vol is None:
                warnings.append(f"SoundTable.{section}[{key_str}] has unexpected volume=null (vol_level={vol_level})")

            rel_path = (entry.get("path") or "").replace("\\", "/").strip("/")
            if rel_path:
                found = ci_dirs.get(rel_path.lower())
                if found is None:
                    missing_audio += 1
                elif found.is_dir() and not any(found.iterdir()):
                    missing_audio += 1

    if missing_audio:
        warnings.append(f"SoundTable: {missing_audio}/{total_entries} entries have no matching folder in Assets/fx/")
    print(f"[validate_data] SoundTable checked: {total_entries} entries | clamped_null_vol={clamped_count} | missing_paths={missing_audio}")
    return infos, warnings, errors


def validate_skill_table(fx_root: Path) -> tuple[list[str], list[str]]:
    warnings: list[str] = []
    errors: list[str] = []
    sk_path = fx_root / "RPG" / "SkillTable" / "data.xml"
    if not sk_path.exists():
        return warnings, [f"Missing SkillTable: {sk_path}"]

    raw_lines = sk_path.read_text(encoding="utf-8", errors="replace").splitlines()
    comment_lines = 0
    cleaned_lines = []
    for line in raw_lines:
        if line.lstrip().startswith("#"):
            comment_lines += 1
            continue
        cleaned_lines.append(line)

    try:
        root = ET.fromstring("\n".join(cleaned_lines))
    except ET.ParseError as exc:
        return warnings, [f"SkillTable XML parse error after stripping '#' comments: {exc}"]

    types_found: list[int] = []
    levels_found: set[int] = set()
    for skill in root.findall("Skill"):
        stype = int(skill.attrib["Type"])
        types_found.append(stype)
        for prop in skill.findall("Property"):
            for stat in prop.findall("Stat"):
                levels_found.add(int(stat.attrib["Level"]))

    print(
        f"[validate_data] SkillTable parsed: {len(types_found)} skills (stripped {comment_lines} '#' lines) "
        f"| types={sorted(types_found)} | levels={sorted(levels_found)}"
    )
    return warnings, errors


def main() -> int:
    parser = argparse.ArgumentParser(description="Validate Client/Assets static tables and map cross-references.")
    parser.add_argument("--assets", default=str(ASSETS_ROOT), help="Path to Client/Assets")
    parser.add_argument("--max-maps", type=int, default=0, help="Limit maps checked (0 = all)")
    args = parser.parse_args()

    assets_root = Path(args.assets)
    fx_root = assets_root / "fx"
    if not fx_root.exists():
        print(f"ERROR: Assets/fx not found at {fx_root}")
        return 1

    infos: list[str] = []
    warnings: list[str] = []
    errors: list[str] = []

    # 1. Multi-Table ObjectTable
    by_table_id, main_by_id, by_name, ot_infos, ot_warnings = build_multi_object_table(assets_root)
    infos.extend(ot_infos)
    warnings.extend(ot_warnings)
    main_names = {e["name"] for e in main_by_id.values() if e.get("name")}
    print(
        f"[validate_data] ObjectTable: {len(by_table_id)} total (table,id) entries | "
        f"main={len(main_by_id)} | unique_names={len(by_name)} | "
        f"identical_dups={len(ot_infos)} | differing_collisions={len(ot_warnings)}"
    )

    # 2. bomber_attr.json <-> main ObjectTable
    bomber_path = fx_root / "Attr" / "BomberAttr" / "bomber_attr.json"
    if bomber_path.exists():
        bomber_data = load_json(bomber_path)
        chars = bomber_data.get("characters", [])
        missing_bombers = []
        for ch in chars:
            base_name = ch.get("name", "")
            variants = [base_name, f"{base_name}_A", f"{base_name}_B", f"{base_name}_C"]
            if not any(v in main_names for v in variants):
                missing_bombers.append(base_name)
        if missing_bombers:
            warnings.append(f"bomber_attr.json: {len(missing_bombers)} characters missing from main ObjectTable (sample: {missing_bombers[:5]})")
        print(f"[validate_data] bomber_attr.json: {len(chars)} characters | missing_in_main={len(missing_bombers)}")
    else:
        errors.append(f"Missing bomber_attr.json: {bomber_path}")

    # 3. item_attr.json <-> main ObjectTable
    item_path = fx_root / "Attr" / "ItemAttr" / "item_attr.json"
    item_codes_lower: set[str] = set()
    item_codes_exact: set[str] = set()
    if item_path.exists():
        item_data = load_json(item_path)
        items = item_data.get("items", [])
        ships = item_data.get("ships", [])
        missing_item_sprites = []
        for it in items:
            code = it.get("code", "")
            name = it.get("name", "")
            if code:
                item_codes_exact.add(code)
                item_codes_lower.add(code.lower())
            if name and name not in main_names:
                missing_item_sprites.append(name)
        missing_ship_sprites = [s.get("name", "") for s in ships if s.get("name") and s["name"] not in main_names]
        if missing_item_sprites:
            warnings.append(f"item_attr.json: {len(missing_item_sprites)} items missing in main ObjectTable (sample: {missing_item_sprites[:5]})")
        if missing_ship_sprites:
            warnings.append(f"item_attr.json: {len(missing_ship_sprites)} ships missing in main ObjectTable (sample: {missing_ship_sprites[:5]})")
        print(
            f"[validate_data] item_attr.json: {len(items)} items, {len(ships)} ships | "
            f"missing_items={len(missing_item_sprites)} | missing_ships={len(missing_ship_sprites)}"
        )
    else:
        errors.append(f"Missing item_attr.json: {item_path}")

    # 4. TileInfo data.xml
    tiles, tile_warn, tile_err = validate_tile_data_xml(fx_root / "TileInfo" / "TileInfoList" / "data.xml")
    warnings.extend(tile_warn)
    errors.extend(tile_err)

    # 5. Map join checks
    map_root = fx_root / "Map"
    map_files = sorted(map_root.glob("*/map.json")) if map_root.exists() else []
    if args.max_maps > 0:
        map_files = map_files[: args.max_maps]
    bad_obj_ids: set[int] = set()
    unmatched_tile_names: set[str] = set()
    case_only_item_fixes: set[str] = set()
    unknown_map_items: set[str] = set()
    for mf in map_files:
        mdata = load_json(mf)
        for row in mdata.get("grid", []):
            for cell in row:
                for field in ("ground", "object"):
                    oid = cell.get(field, -1)
                    if oid is None or oid == -1:
                        continue
                    entry = main_by_id.get(int(oid))
                    if entry is None:
                        bad_obj_ids.add(int(oid))
                    else:
                        tname = entry.get("name", "")
                        if tname and tname not in tiles:
                            unmatched_tile_names.add(tname)
        for it in mdata.get("items", []):
            iname = it.get("name", "")
            if not iname:
                continue
            if iname not in item_codes_exact:
                if iname.lower() in item_codes_lower:
                    case_only_item_fixes.add(iname)
                else:
                    unknown_map_items.add(iname)

    if bad_obj_ids:
        errors.append(f"Maps reference {len(bad_obj_ids)} object IDs missing from main ObjectTable (sample: {sorted(bad_obj_ids)[:10]})")
    if unmatched_tile_names:
        warnings.append(f"Maps reference {len(unmatched_tile_names)} main ObjectTable names not in TileInfo data.xml (sample: {sorted(unmatched_tile_names)[:8]})")
    if case_only_item_fixes:
        infos.append(f"Maps have {len(case_only_item_fixes)} item codes matched via .lower() normalization: {sorted(case_only_item_fixes)[:10]}")
    if unknown_map_items:
        warnings.append(f"Maps reference {len(unknown_map_items)} item codes absent from item_attr.json (sample: {sorted(unknown_map_items)[:8]})")
    print(
        f"[validate_data] Maps checked: {len(map_files)} | bad_obj_ids={len(bad_obj_ids)} | "
        f"case_normalized_items={len(case_only_item_fixes)} | unknown_items={len(unknown_map_items)}"
    )

    # 6. SoundTable
    st_info, st_warn, st_err = validate_sound_table(fx_root)
    infos.extend(st_info)
    warnings.extend(st_warn)
    errors.extend(st_err)

    # 7. SkillTable
    sk_warn, sk_err = validate_skill_table(fx_root)
    warnings.extend(sk_warn)
    errors.extend(sk_err)

    print("\n=== VALIDATION SUMMARY ===")
    print(f"  INFO:     {len(infos)}")
    print(f"  WARNINGS: {len(warnings)}")
    print(f"  ERRORS:   {len(errors)}")
    for w in warnings[:15]:
        print(f"  [WARN]  {w}")
    if len(warnings) > 15:
        print(f"  ... and {len(warnings) - 15} more warnings")
    for e in errors[:20]:
        print(f"  [ERROR] {e}")

    return 1 if errors else 0


if __name__ == "__main__":
    sys.exit(main())
