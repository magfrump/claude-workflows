#!/usr/bin/env python3
"""Join the replay rows with their verdicts into replay-scored.tsv.

Usage: python3 -I build-replay-table.py replay-rows.json VERDICTS.tsv > replay-scored.tsv
VERDICTS.tsv: id, verdict, shape, evidence note (tab-separated, no header).
The two dicts below hold the judgments made on the wrong rows (see the research doc).
"""
import csv, json, sys

# How much of the claim is false, for wrong rows only.
SEVERITY = {
    "H55-r2-1": "minor", "S55-r2-3": "minor", "H55-r3-1": "minor", "S55-r3-3": "minor",
    "S55-r2-6": "minor", "H55-r4-4": "minor", "H55-r7-1": "minor",
    "H55-r4-5": "material", "S55-r4-3": "material", "S55-r5-1": "material",
    "H55-r5-4": "material", "H55-r8-1": "material", "S55-r8-1": "material",
}
# Who else found the same false prose (a later full or loop pass's rubric row, or the
# loop's own fix-drift run); "none" means nothing on main records it.
ALSO_FOUND = {
    "H55-r2-1": "rubric A17 (report-fixtures)", "S55-r2-3": "rubric A17 (report-fixtures)",
    "H55-r3-1": "rubric A25 (report-fixtures)", "S55-r3-3": "rubric A25 (report-fixtures)",
    "S55-r2-6": "rubric A15 (report-fixtures)",
    "H55-r4-4": "none: the sentence is unchanged on main (research-2026-11-26-egress-android-review-fix-loop.md:117)",
    "H55-r4-5": "rubric A14 (egress)", "S55-r4-3": "rubric A14 (egress)", "S55-r5-1": "rubric A14 (egress)",
    "H55-r5-4": "the loop's own fix-drift run (recorded row R38)",
    "H55-r7-1": "rubric A44 (questions-feedback-guard)",
    "H55-r8-1": "rubric R1 (code-review-every-pass)", "S55-r8-1": "rubric R1 (code-review-every-pass)",
}
SHAPES = {"contents": "other file's contents", "order": "other file's order",
          "line": "line number", "list": "list includes", "other": "other"}

rows = {r["id"]: r for r in json.load(open(sys.argv[1]))}
verdicts = {}
with open(sys.argv[2]) as f:
    for line in f:
        if line.strip():
            i, v, s, note = line.rstrip("\n").split("\t", 3)
            verdicts[i] = (v, SHAPES[s], note)
missing = set(rows) ^ set(verdicts)
if missing:
    sys.exit(f"ids without a match: {sorted(missing)}")
w = csv.writer(sys.stdout, delimiter="\t", lineterminator="\n")
w.writerow(["id", "replay_file", "range", "path_lines", "parsed", "claim_quoted", "verdict",
            "severity", "shape", "also_found_by", "evidence"])
for i, r in rows.items():
    v, s, note = verdicts[i]
    w.writerow([i, f"runs/fix-drift-replay-2026-12-15/{r['model']}/run{r['run']}/raw-envelope.json",
                r["range"], f"{r['path']}:{r['lines']}", r["parsed"], r["claim"].replace("\t", " "),
                v, SEVERITY.get(i, "") if v == "wrong" else "", s,
                ALSO_FOUND.get(i, "") if v == "wrong" else "", note])
