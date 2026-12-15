#!/usr/bin/env python3
"""List every "unverified claim" row in the 2026-12-15 fix-drift replay replies.

Reads each run's raw-envelope.json `result` text (the model's whole reply), not only
findings.json, so rows the script's parser dropped are kept and marked parsed=False.
Usage: python3 -I extract-replay-rows.py REPLAY_DIR > replay-rows.json
It exits if a run's findings.json holds an unverified-claim row the reply text did not give,
or if a reply line that says "unverified" was not read as a row.
"""
import glob, json, os, re, sys

root = sys.argv[1]
models = {"claude-haiku-4-5-20251001": "H45", "claude-haiku-5-5": "H55", "claude-sonnet-5-5": "S55"}
rows = []
for mdir, tag in models.items():
    for n in range(1, 11):
        d = os.path.join(root, mdir, f"run{n}")
        env = json.load(open(os.path.join(d, "raw-envelope.json")))
        fj = json.load(open(os.path.join(d, "findings.json")))
        parsed_titles = {(x["path"], x["title"]) for x in fj["findings"]}
        k = 0
        start = len(rows)
        for line in env.get("result", "").splitlines():
            m = re.match(r"\s*(\d+)\.\s+(.*)", line)
            if not m:
                continue
            fields = [f.strip() for f in m.group(2).split(" | ")]
            if len(fields) < 4 or "unverified" not in fields[2].lower():
                continue
            k += 1
            loc = fields[0]
            path, _, lines = loc.partition(":")
            title = fields[3] if len(fields) >= 5 else ""
            desc = " | ".join(fields[4:]) if len(fields) >= 5 else fields[3]
            rows.append({
                "id": f"{tag}-r{n}-{k}", "model": mdir, "run": n, "range": fj["range"],
                "commit": fj["range"].split("..")[1], "path": path.strip(), "lines": lines.strip(),
                "severity": fields[1], "title": title, "claim": desc,
                "parsed": (path.strip(), title) in parsed_titles,
            })
        # Every row the parser kept must be one of the rows read here, or a layout was missed.
        kept = sum(1 for x in fj["findings"] if x.get("domain") == "unverified claim")
        found = sum(1 for r in rows[start:] if r["parsed"])
        if kept != found:
            sys.exit(f"{d}: findings.json has {kept} unverified-claim rows, the reply gave {found}")
        # Every reply line that says "unverified" must have become a row, or its layout was missed.
        raw = sum(1 for line in env.get("result", "").splitlines() if "unverified" in line.lower())
        if raw != k:
            sys.exit(f"{d}: {raw} reply lines say unverified, {k} rows were read")
json.dump(rows, sys.stdout, indent=1)
print()
