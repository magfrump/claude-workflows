#!/usr/bin/env python3
"""Print the research doc's appendix tables (markdown) from the scored TSVs.

Usage: python3 -I appendix.py replay-scored.tsv recorded-rows.tsv recorded-verdicts.tsv
Claims are cut at 140 characters; the TSVs hold the full text.
"""
import csv, sys

def load(p):
    with open(p) as f:
        return list(csv.DictReader(f, delimiter="\t"))

def cell(s, n=140):
    s = " ".join(s.split()).replace("|", "\\|")
    return s if len(s) <= n else s[: n - 1] + "…"

def verdict(r):
    v = r["verdict"]
    return f"{v} ({r['wrong_extent']})" if v == "wrong" else v

replay = load(sys.argv[1])
rec_rows = {r["id"]: r for r in load(sys.argv[2])}
rec_v = load(sys.argv[3])

print("### A1. Replay rows (56)\n")
print("Source: `runs/fix-drift-replay-2026-12-15/<model>/run<N>/raw-envelope.json`; the ID names the model "
      "(H45 Haiku 4.5, H55 Haiku 5.5, S55 Sonnet 5.5), the run and the row. Scored at the range's end commit. "
      "No loop recorded an outcome for a replay row: the replay ran outside any loop. Three replay claims are "
      "the same prose as a recorded row, whose loop outcome is in A2: the 187 bytes (R36), the C18 quote (R38) "
      "and the 206 and 224 counts (R40). \"Also found by\" is filled for wrong rows only.\n")
print("| ID | Range | PATH:LINE | Claim (the finding, quoted) | Verdict | Shape | Also found by |")
print("|---|---|---|---|---|---|---|")
for r in replay:
    parsed = "" if r["parsed"] == "True" else " (unparsed)"
    print(f"| {r['id']}{parsed} | `{r['range']}` | `{cell(r['path_lines'], 80)}` | {cell(r['claim_quoted'])} | "
          f"{verdict(r)} | {r['shape']} | {cell(r['also_found_by'], 80)} |")

print("\n### A2. Recorded rows (65)\n")
print("Source: the record named (a commit, and for doc records the file:line at 73dcbd30). "
      "R60 to R65 are not labelled \"unverified claim\" in their records; their type is inferred. R01 to R65 are this doc's row numbers, not rubric rows; a rubric row is always written \"rubric R1\".\n")
print("| ID | Record | Range | Prose PATH:LINE at B | Claim (as recorded) | Loop said | Mine | Shape |")
print("|---|---|---|---|---|---|---|---|")
for v in rec_v:
    r = rec_rows[v["id"]]
    print(f"| {v['id']} | {cell(r['record'], 90)} | `{r['range']}` | `{cell(r['prose_at_B'], 80)}` | "
          f"{cell(r['claim_as_recorded'])} | {cell(v['loop_says'], 50)} | {verdict(v)} | {v['shape'] or '(text not recorded)'} |")
