#!/usr/bin/env python3
"""Join the replay rows with their verdicts into replay-scored.tsv.

Usage: python3 -I build-replay-table.py replay-rows.json replay-verdicts.tsv > replay-scored.tsv
replay-verdicts.tsv: id, verdict, shape key, evidence note (tab-separated, no header).
The three dicts below hold the judgments made on the wrong rows (see the research doc);
the script exits if they do not cover exactly the rows scored wrong.
"""
import csv, json, sys

# How much of the claim is false, for wrong rows only (the doc's "minor" and "material").
WRONG_EXTENT = {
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
# Did a review pass other than the fix-drift check find it? (The brief's keep rule.)
CAUGHT_ELSEWHERE = {i: "yes" for i in ALSO_FOUND}
CAUGHT_ELSEWHERE.update({"H55-r4-4": "no", "H55-r5-4": "no"})
SHAPES = {"contents": "another file's contents", "order": "another file's order",
          "line": "a line number", "list": "what a list includes", "other": "other"}
VERDICTS = {"holds", "wrong", "cannot tell"}

with open(sys.argv[1]) as f:
    rows = {r["id"]: r for r in json.load(f)}
verdicts = {}
with open(sys.argv[2]) as f:
    for line in f:
        if line.strip():
            i, v, s, note = line.rstrip("\n").split("\t", 3)
            if i in verdicts:
                sys.exit(f"{i}: listed twice in {sys.argv[2]}")
            if v not in VERDICTS or s not in SHAPES:
                sys.exit(f"{i}: unknown verdict or shape: {v!r} {s!r}")
            verdicts[i] = (v, SHAPES[s], note)
missing = set(rows) ^ set(verdicts)
if missing:
    sys.exit(f"ids without a match: {sorted(missing)}")
wrong = {i for i, (v, _, _) in verdicts.items() if v == "wrong"}
for name, d in (("WRONG_EXTENT", WRONG_EXTENT), ("ALSO_FOUND", ALSO_FOUND),
                ("CAUGHT_ELSEWHERE", CAUGHT_ELSEWHERE)):
    if set(d) != wrong:
        sys.exit(f"{name} keys differ from the wrong rows: {sorted(set(d) ^ wrong)}")
if not set(WRONG_EXTENT.values()) <= {"minor", "material"} or not set(CAUGHT_ELSEWHERE.values()) <= {"yes", "no"}:
    sys.exit("a dict holds a value outside its vocabulary")
w = csv.writer(sys.stdout, delimiter="\t", lineterminator="\n")
w.writerow(["id", "replay_file", "range", "path_lines", "parsed", "finding_severity", "claim_quoted",
            "verdict", "wrong_extent", "shape", "also_found_by", "caught_elsewhere", "evidence"])
for i, r in rows.items():
    v, s, note = verdicts[i]
    w.writerow([i, f"runs/fix-drift-replay-2026-12-15/{r['model']}/run{r['run']}/raw-envelope.json",
                r["range"], f"{r['path']}:{r['lines']}", r["parsed"], r["severity"],
                r["claim"].replace("\t", " "), v, WRONG_EXTENT.get(i, ""), s,
                ALSO_FOUND.get(i, ""), CAUGHT_ELSEWHERE.get(i, ""), note])
