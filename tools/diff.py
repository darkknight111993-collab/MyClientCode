"""python diff.py expected.json actual.json  -> chi in cho lech dau tien."""
import json, sys

exp = json.load(open(sys.argv[1], encoding="utf-8"))
act = {r["name"]: r for r in json.load(open(sys.argv[2], encoding="utf-8"))}
if not exp:
    sys.exit("expected rong")
bad = []
for e in exp:
    a = act.get(e["name"], {})
    keys = [k for k in e if k != "name" and e[k] != a.get(k)]
    if keys:
        bad.append((e, a, keys[0]))
if bad:
    e, a, k = bad[0]
    print("LECH %d/%d. Dau tien: %s, truong '%s'" % (len(bad), len(exp), e["name"], k))
    print("  expected:", str(e[k])[:200])
    print("  actual  :", str(a.get(k))[:200])
    sys.exit(1)
print("KHOP %d/%d" % (len(exp), len(exp)))
