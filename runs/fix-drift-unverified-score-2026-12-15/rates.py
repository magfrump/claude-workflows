#!/usr/bin/env python3
"""Rates for the scored unverified-claim rows: overall, by source, by shape, by model, and
the derived numbers the research doc's Rates, Proposal and Choices sections quote (the
strict rates, the uncaught wrong claims, the per-shape distinct rates, the line-number
shares, the weekly rates and the cost of more data). A few counts in the doc's "What was
counted" section (the 61 runs, the 19 commit-body rows' commits) come from reading records.

Usage: python3 -I rates.py replay-scored.tsv recorded-rows.tsv recorded-verdicts.tsv > rates.txt
A rate is holds / scored, where scored = holds + wrong (cannot-tell rows are listed apart).
The input checks at the top exit before anything is printed, so a bad edit cannot
regenerate rates.txt quietly.
"""
import csv, sys
from collections import Counter, defaultdict
from datetime import date
from fractions import Fraction

def load(p):
    with open(p) as f:
        return list(csv.DictReader(f, delimiter="\t"))

replay = load(sys.argv[1])
recorded_rows = load(sys.argv[2])
recorded = load(sys.argv[3])
rows = [dict(r, source="replay") for r in replay] + [dict(r, source="recorded") for r in recorded]
ids = {r["id"] for r in rows}

# The cycle's tally: the 19 rows whose outcome a fix-drift commit body records.
cycle = {"R03", "R04", "R06", "R07", "R08", "R09", "R31", "R32", "R33", "R38",
         "R51", "R52", "R53", "R54", "R55", "R56", "R57", "R58", "R59"}
# Rows about the same prose at the same commit (several models, or a replay row and a
# recorded row) count once in "distinct claims"; a row not listed is its own claim.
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
    # H55-r9-1 also names the override-log row (H45-r9-5's subject); grouping it with H45-r9-2 is a
    # judgment call. Either way the distinct denominator moves by at most 1, and all three rows hold.
    {"H45-r9-2", "H55-r9-1"},                 # rubric A11's build-loop-check.bats line cites at 6c431b84
    {"H45-r9-4", "R40"},                      # 206 and 224 at 6c431b84
]

# --- input checks -------------------------------------------------------------------
def fail(msg):
    sys.exit(f"rates.py: {msg}")

SHAPE_NAMES = {"another file's contents", "another file's order", "a line number",
               "what a list includes", "other"}
NO_TEXT = {"R26", "R27", "R28", "R29"}   # notes whose text no record keeps
if len(ids) != len(rows) or len({r["id"] for r in recorded_rows}) != len(recorded_rows):
    fail("an id appears twice")
if {r["verdict"] for r in rows} - {"holds", "wrong", "cannot tell"}:
    fail(f"unknown verdicts: {sorted({r['verdict'] for r in rows})}")
for r in rows:
    if (r["wrong_extent"] in {"minor", "material"}) != (r["verdict"] == "wrong"):
        fail(f"{r['id']}: wrong_extent {r['wrong_extent']!r} does not fit verdict {r['verdict']!r}")
    if (r["caught_elsewhere"] in {"yes", "no"}) != (r["verdict"] == "wrong"):
        fail(f"{r['id']}: caught_elsewhere {r['caught_elsewhere']!r} does not fit verdict {r['verdict']!r}")
    if not (r["shape"] in SHAPE_NAMES or (r["shape"] == "" and r["id"] in NO_TEXT)):
        fail(f"{r['id']}: unknown shape {r['shape']!r}")
for r in recorded:
    if r["agree"] not in {"yes", "no", "open"} or (r["agree"] == "open") != (r["verdict"] == "cannot tell"):
        fail(f"{r['id']}: agree {r['agree']!r} does not fit verdict {r['verdict']!r}")
if {r["id"] for r in recorded_rows} != {r["id"] for r in recorded}:
    fail("recorded-rows.tsv and recorded-verdicts.tsv hold different ids")
if len(cycle) != 19 or not cycle <= {r["id"] for r in recorded}:
    fail("the cycle set is not 19 recorded ids")
by_id = {r["id"]: r for r in rows}
for g in SAME:
    if not g <= ids:
        fail(f"SAME names unknown ids: {sorted(g - ids)}")
    if len({(by_id[i]["verdict"], by_id[i]["wrong_extent"], by_id[i]["shape"], by_id[i]["caught_elsewhere"])
            for i in g}) != 1:
        fail(f"SAME group disagrees on verdict, extent, shape or caught_elsewhere: {sorted(g)}")

# --- rates --------------------------------------------------------------------------
def line(label, rs):
    c = Counter(r["verdict"] for r in rs)
    h, w, t = c["holds"], c["wrong"], c["cannot tell"]
    assert h + w + t == len(rs)
    mat = sum(1 for r in rs if r["verdict"] == "wrong" and r["wrong_extent"] == "material")
    scored = h + w
    pct = f"{100 * h / scored:.0f}%" if scored else "-"
    return (f"{label:<36} rows {len(rs):>3}  holds {h}/{scored} ({pct})  wrong {w}/{scored} "
            f"(material {mat})  cannot tell {t}")

print(line("all", rows))
print(line("replay", [r for r in rows if r["source"] == "replay"]))
print(line("replay, parsed rows only", [r for r in rows if r["source"] == "replay" and r["parsed"] == "True"]))
print(line("recorded", [r for r in rows if r["source"] == "recorded"]))
print()
for m in ("H45", "H55", "S55"):
    print(line(f"replay, model {m}", [r for r in replay if r["id"].startswith(m)]))
print()
NOT_RECORDED = "(text not recorded)"
by = defaultdict(list)
for r in rows:
    by[r["shape"] or NOT_RECORDED].append(r)
for s in sorted(by):
    print(line(f"shape: {s}", by[s]))
    for src in ("replay", "recorded"):
        sub = [r for r in by[s] if r["source"] == src]
        if sub:
            print("  " + line(src, sub))
print()
print(line("the cycle's 19 commit-body rows", [r for r in recorded if r["id"] in cycle]))
agree = Counter(r["agree"] for r in recorded)
print(f"recorded rows, mine against the loop's: agree {agree['yes']}, contradict {agree['no']}, "
      f"open (I cannot tell) {agree['open']}")
print()
print("wrong rows:")
for r in rows:
    if r["verdict"] == "wrong":
        print(f"  {r['id']:<10} {r['wrong_extent']:<9} {r['shape']:<24} caught elsewhere: {r['caught_elsewhere']:<4}"
              f"also found by: {r['also_found_by']}")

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
print(line("distinct claims (repeats once)", distinct))
dw = [r for r in distinct if r["verdict"] == "wrong"]
members = {}
for g in SAME:
    members[sorted(g)[0]] = sorted(g)
def name(i):
    return f"{i} (= {', '.join(m for m in members[i] if m != i)})" if i in members else i
unc = [r["id"] for r in dw if r["caught_elsewhere"] == "no"]
print(f"distinct wrong claims caught by no other pass: {len(unc)} of {len(dw)}: {', '.join(name(i) for i in unc)}")
print("distinct claims by shape (the brief's keep rule):")
dby = defaultdict(list)
for r in distinct:
    dby[r["shape"] or NOT_RECORDED].append(r)
for sh in sorted(dby):
    u = [name(r["id"]) for r in dby[sh] if r["verdict"] == "wrong" and r["caught_elsewhere"] == "no"]
    print("  " + line(sh, dby[sh]) + f"  uncaught: {', '.join(u) or 'none'}")

# --- strict readings ----------------------------------------------------------------
c = Counter(r["verdict"] for r in rows)
h, w = c["holds"], c["wrong"]
mat = sum(1 for r in rows if r["verdict"] == "wrong" and r["wrong_extent"] == "material")
print()
print(f"material only, minor-wrong rows dropped: holds {h}/{h + mat} ({100 * h / (h + mat):.0f}%)")
print(f"material only, minor-wrong rows counted as holding: {h + w - mat}/{h + w} ({100 * (h + w - mat) / (h + w):.0f}%)")
print("exact: holds/scored =", Fraction(h, h + w))

# --- what more line-number data would cost ------------------------------------------
LINE = "a line number"
line_all = sum(1 for r in rows if r["shape"] == LINE)
line_dist = sum(1 for r in distinct if r["shape"] == LINE)
need = 30 - line_all
print()
print(f"line-number rows: {line_all} of {len(rows)} rows ({100 * line_all / len(rows):.1f}%); "
      f"{line_dist} of {len(distinct)} distinct claims ({100 * line_dist / len(distinct):.1f}%)")
print(f"more line-number rows to reach 30: {need}; findings needed at the all-row share: "
      f"{need * len(rows) / line_all:.0f}")
# Replay cost per call: mean total_cost_usd of each model's ten envelopes (2026-12-15 replay).
COST = {"H45": 0.1353, "H55": 0.0124, "S55": 0.1951}
for m in ("H45", "H55", "S55"):
    mr = [r for r in replay if r["id"].startswith(m)]
    ml = sum(1 for r in mr if r["shape"] == LINE)
    if ml:
        runs = need / (ml / 10)
        print(f"  replay on {m}: {ml} line-number rows in 10 runs; {runs:.0f} runs, about ${runs * COST[m]:.2f}")
    else:
        print(f"  replay on {m}: 0 line-number rows in 10 runs ({len(mr)} unverified rows); no estimate")
# Recorded rows span decision-log row 77 (2026-10-25) to dispatch (2026-12-15).
weeks = (date(2026, 12, 15) - date(2026, 10, 25)).days / 7
rec_line = sum(1 for r in recorded if r["shape"] == LINE)
print(f"recorded rows: {len(recorded)} in {weeks:.2f} weeks, {len(recorded) / weeks:.1f} a week; "
      f"line-number rows {rec_line}, {rec_line / weeks:.2f} a week, {need / (rec_line / weeks):.1f} weeks to {need} more")
