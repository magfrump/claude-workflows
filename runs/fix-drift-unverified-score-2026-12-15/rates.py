#!/usr/bin/env python3
"""Rates for the scored unverified-claim rows: overall, by source, by shape, by model.

Usage: python3 -I rates.py replay-scored.tsv recorded-verdicts.tsv > rates.txt
A rate is holds / scored, where scored = holds + wrong (cannot-tell rows are listed apart).
"""
import csv, sys
from collections import Counter, defaultdict
from fractions import Fraction

def load(p):
    with open(p) as f:
        return list(csv.DictReader(f, delimiter="\t"))

replay = load(sys.argv[1])
recorded = load(sys.argv[2])
rows = [dict(r, source="replay") for r in replay] + [dict(r, source="recorded") for r in recorded]

def line(label, rs):
    c = Counter(r["verdict"] for r in rs)
    h, w, t = c["holds"], c["wrong"], c["cannot tell"]
    mat = sum(1 for r in rs if r["verdict"] == "wrong" and r["severity"] == "material")
    scored = h + w
    pct = f"{100 * h / scored:.0f}%" if scored else "-"
    return (f"{label:<34} rows {len(rs):>3}  holds {h}/{scored} ({pct})  wrong {w}/{scored} "
            f"(material {mat})  cannot tell {t}")

print(line("all", rows))
print(line("replay", [r for r in rows if r["source"] == "replay"]))
print(line("replay, parsed rows only", [r for r in rows if r["source"] == "replay" and r["parsed"] == "True"]))
print(line("recorded", [r for r in rows if r["source"] == "recorded"]))
print()
for m in ("H45", "H55", "S55"):
    print(line(f"replay, model {m}", [r for r in replay if r["id"].startswith(m)]))
print()
by = defaultdict(list)
for r in rows:
    by[r["shape"] or "(text not recorded)"].append(r)
for s in sorted(by):
    print(line(f"shape: {s}", by[s]))
    for src in ("replay", "recorded"):
        sub = [r for r in by[s] if r["source"] == src]
        if sub:
            print("  " + line(src, sub))
print()
# The cycle's tally: the 19 rows whose outcome a fix-drift commit body records.
cycle = {"R03", "R04", "R06", "R07", "R08", "R09", "R31", "R32", "R33", "R38",
         "R51", "R52", "R53", "R54", "R55", "R56", "R57", "R58", "R59"}
print(line("the cycle's 19 commit-body rows", [r for r in recorded if r["id"] in cycle]))
agree = Counter(r["agree"] for r in recorded)
print(f"recorded rows, mine against the loop's: agree {agree['yes']}, contradict {agree['no']}, "
      f"open (I cannot tell) {agree['open']}")
print()
print("wrong rows:")
for r in rows:
    if r["verdict"] == "wrong":
        print(f"  {r['id']:<10} {r['severity']:<9} {r['shape']:<22} also found by: {r['also_found_by']}")
# Rows about the same prose at the same commit (several models, or a replay row and a
# recorded row) count once here; a row not listed is its own claim.
SAME = [
    {"H55-r2-1", "S55-r2-3", "R36"},          # "187 bytes of a PNG file" at 125fe9fc
    {"H55-r3-1", "S55-r3-3"},                 # "... a PNG file's header" at 82db3ab8
    {"H45-r3-1", "H55-r3-2", "S55-r3-1"},     # "the first 14 lines" at 82db3ab8
    {"H55-r1-1", "S55-r1-1"},                 # "the guide says so" at 06cdbbec
    {"H55-r2-2", "S55-r2-1"},                 # zero-byte allowance at 125fe9fc
    {"H55-r2-4", "S55-r2-2"},                 # cowen "If relevant" at 125fe9fc
    {"H55-r4-1", "S55-r4-1"},                 # "all 79 of herald's probes" at efbaf62c
    {"H55-r4-5", "S55-r4-3"},                 # "For the dev cycle" items 1-3 at efbaf62c
    {"H55-r5-4", "R38"},                      # C18 "now quoted in the research doc" at 2fdc37e8
    {"H45-r7-1", "H55-r7-3", "S55-r7-1"},     # questions.sh entry-reader comment at 81147a4d
    {"H55-r8-1", "S55-r8-1"},                 # rubric.md new-loop triggers at 2857de7b
    {"H45-r9-2", "H45-r9-5", "H55-r9-1"},     # build-loop-check.bats line cites at 6c431b84
    {"H45-r9-4", "R40"},                      # 206 and 224 at 6c431b84
]
rep = {}
for g in SAME:
    first = sorted(g)[0]
    for i in g:
        rep[i] = first
seen, distinct = set(), []
for r in rows:
    k = rep.get(r["id"], r["id"])
    if k not in seen:
        seen.add(k)
        distinct.append(r)
print()
print(line("distinct claims (duplicates once)", distinct))
# Check the fractions as exact values (python3, not mental arithmetic).
allc = Counter(r["verdict"] for r in rows)
print()
print("exact:", "holds/scored =", Fraction(allc["holds"], allc["holds"] + allc["wrong"]))
