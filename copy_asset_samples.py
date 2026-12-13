"""Copy one sample per category from Assets/<type>/<category>/<sample> to Client/Assets (same relative path).
e.g. Assets/fx/Tile00/BoxGray -> Client/Assets/fx/Tile00/BoxGray
Usage: python copy_asset_samples.py [--dry]
"""
import shutil
import sys
from pathlib import Path

ROOT = Path(__file__).parent
SRC, DST = ROOT / "Assets", ROOT / "Client" / "Assets"
dry = "--dry" in sys.argv

n = 0
for type_dir in sorted(p for p in SRC.iterdir() if p.is_dir()):
    for m in type_dir.glob("manifest.json"):
        print(("[dry] " if dry else "") + str(m.relative_to(SRC)))
        if not dry:
            (DST / type_dir.name).mkdir(parents=True, exist_ok=True)
            shutil.copy2(m, DST / m.relative_to(SRC))
    for cat in sorted(p for p in type_dir.iterdir() if p.is_dir()):
        samples = sorted(p for p in cat.iterdir() if p.is_dir())
        if not samples:
            continue
        s = samples[0]  # shortcut: first sample alphabetically, pick another by hand if needed
        rel = s.relative_to(SRC)
        print(("[dry] " if dry else "") + str(rel))
        if not dry:
            shutil.copytree(s, DST / rel, dirs_exist_ok=True)
        n += 1
print(f"{n} samples")
