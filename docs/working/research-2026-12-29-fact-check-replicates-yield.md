# What the second and third fact-check runs find

Research doc for the brief `docs/working/briefs/2026-12-29-fact-check-replicates-yield.md`. Counted on 2026-12-29 at commit 5f88b7d8 (`main`). "Run" below means one of the three fact-check agents that a confirming review pass starts on the same text. (A change to instructions or documents alone gets one run a pass, and is not in this count.)

## Short answer

**Keep three runs. The second and third do find serious things that one run misses.**

- 29 red findings (must fix before merge) came from a pass with three runs whose reporters are known. **11 of the 29 were found by one run only**, 4 by two, 14 by all three. With one run, about 9 of the 29 would have been missed on average; with two runs, about 4.
- Other reviewers (the security, API-consistency and other specialist reviewers, "critic" in the script's output) also named 4 of those 11, and 2 of the 4 that two runs found. If they would have found every red they named unaided, the averages fall to about 5 and about 2.
- Among 708 amber findings (should be addressed), one run would have missed 32% and two runs 12%.
- **The reopening condition of decision-log row 63 is not met.** Row 63 (`docs/decisions/log.md`) set three runs on the last pass of a review loop. It asks for 90% agreement between the runs on code that no fix touched. The figure is 86% over 154 claims.
- Dropping to two runs would have saved about 3.8M of the 43.8M weighted tokens of the seven builds of 2026-12-29 (9%). Dropping to one would have saved about 7.7M (18%). Both are estimates.

This count cannot show a defect that all three runs missed.

## What was counted

Criterion 1. The script in the appendix walks every merge on `main` since 2026-12-02 and reads each version of a review report that the merged branch committed.

| | Reports |
|---|---|
| Builds with at least one merged fact-check report | 102 |
| Reviewed commits with such a report | 278 |
| of these, passes with three runs | 153, in 99 builds |
| of these, a **full** report: a verdict line for about every claim | 75, in 51 builds: 2,418 claims |
| a **part** report: verdict lines only for the claims that needed attention | 64: 588 claims |
| no verdict line per claim (prose, a table, or a list per run) | 14 |

- **Counted once.** 27 older versions of a report on the same commit, and one stale copy of another build's report, were left out.
- **Agreement uses the full reports only.** A part report leaves out the claims all runs verified, so its agreement rate (59%) is low by construction.
- **Full or part** is decided by size: at least 75% as many verdict lines as the middle one of the three run reports has claims, and as the report's own header states.
- **Passes with no report.** The rubrics (the findings tables) record 219 passes of three runs, with a list that a later day's rubric repeats counted once. For about 70 of them no merged report was found in the merged history. Their rows still count under "Findings" when the row says which runs reported it.
- Claims that another reviewer submitted and one agent checked have no verdict line, so they are not in the count.

## Agreement per claim

Criterion 2, over the 2,418 claims of the full reports:

| Runs that judged the claim | Same verdict | Two verdicts | Three verdicts |
|---|---|---|---|
| three | 1,751 | 320 | 18 |
| two | 147 | 25 | |
| one | 157 | | |

A run can skip a claim, or judge it inside a larger one (marked "compound"; 445 claims have such a mark). A cell that holds no readable verdict counts as skipped. That matters, so the rate is given four ways:

| How a skipped or compound claim counts | All claims | Untouched code, last pass |
|---|---|---|
| **a.** Runs that judged the claim agree; compound counts as a verdict; claims one run judged are left out | 1,898 of 2,261, 84% | 132 of 154, 86% |
| **b.** A skipped claim is a disagreement | 1,751 of 2,418, 72% | 127 of 172, 74% |
| **c.** Only claims all three judged on their own | 1,485 of 1,683, 88% | 118 of 132, 89% |
| **d.** As a, but a claim one run judged counts as agreed (how the code-review skill defines the rate) | 2,055 of 2,418, 85% | 150 of 172, 87% |

## Row 63's figure

Criterion 3. "Untouched" means that `git blame` gives none of the claim's lines to a commit made after the build's first reviewed commit. "Code" is any file outside `docs/`, so skills, workflows, guides and tests count. A claim with no line number, or in a build whose earlier pass left no report, is "unknown" and left out here. "Last pass" is the last full report of each build.

- **Last pass, untouched code:** 86% over 154 claims in 33 builds (74%, 89% and 87% by ways b, c and d).
- **Every pass with three runs, untouched code:** 85% over 228 claims (ways b and c: 71% and 88%).
- **Untouched, documents included, last pass:** 88% over 419 claims (72% and 90%).
- **Touched text, last pass:** 84% over 763 claims, so touched and untouched text differ little.
- **Spread:** of the 12 builds with 5 or more such claims, six are at 100% and six between 67% and 82%.

**Row 63's condition is not met:** on untouched code the rate is under 90% by all four ways of counting, over far more than 20 claims. The nearest figure, 90% (305 of 338), needs documents counted as code and every skipped or compound claim left out.

## Findings: how many runs reported each

Criterion 4. A run "reported" a finding when its verdict on that claim was anything but Verified. "Missed by one run" is the average over the three ways to pick one run; "by two" is the average over the three pairs.

| Rows | Counted | One run | Two | Three | Missed by one run | Missed by two |
|---|---|---|---|---|---|---|
| **Red** | 29 | 11 | 4 | 14 | 8.7 (30%) | 3.7 (13%) |
| Red, no other reviewer named it | 15 | 7 | 2 | 6 | 5.3 (36%) | 2.3 (16%) |
| Red, another reviewer named it too | 14 | 4 | 2 | 8 | 3.3 (24%) | 1.3 (10%) |
| **Amber** | 708 | 253 | 170 | 285 | 225.3 (32%) | 84.3 (12%) |
| Amber, no other reviewer named it | 534 | 194 | 136 | 204 | 174.7 (33%) | 64.7 (12%) |
| Amber, another reviewer named it too | 174 | 59 | 34 | 81 | 50.7 (29%) | 19.7 (11%) |

The other reviewers read the merged fact-check report before they start, so "named it too" does not prove that they would have found it alone. What the pass would have missed lies between the "no other reviewer" row and the total. A later pass or a test might still have caught some of it.

- **Which rows.** The rubrics hold 71 reds and 1,991 ambers, after 78 copies in a second rubric were dropped. Left out of the reds: 27 raised in a pass with one run, 10 with no fact-check source, 3 from a pass that gave each run its own files, 1 from a pass where a run hung and only two reported, 1 copy.
- **Left out of the ambers:** 556 from one-run passes, 481 with no fact-check source, 16 from passes where only two runs reported, and 230 whose runs are not known.
- **How a row got its number.** 380 of the 708 ambers say it themselves ("r1 and r3", "2 of 3"). The other 328 were matched to a claim by the claim number and shared words. All 29 reds were read by hand; the script's output names the hand only where the reading set the number.
- **A row that joins several claims** counts every run that reported any of them, so the misses are, if anything, undercounted.

By claim instead of by row, with no matching involved (full and part reports together):

| Merged verdict | Claims | One run | Two | Three | Missed by one run | Missed by two |
|---|---|---|---|---|---|---|
| Incorrect | 160 | 39 | 39 | 82 | 24% | 8% |
| Stale | 77 | 22 | 15 | 40 | 26% | 10% |
| Mostly accurate | 721 | 343 | 189 | 189 | 40% | 16% |
| Unverifiable | 156 | 59 | 32 | 65 | 32% | 13% |

Severity splits the runs more than detection does. Of the 160 Incorrect claims, 92 were called Incorrect by one run only; in most of those another run saw the problem and rated it lower. With one run, 45% would have lost the Incorrect verdict, and with two, 19%.

### The reds that one run found

| Build, row | File | What it was | Other reviewer |
|---|---|---|---|
| test-run-resume, R3 | `scripts/lib/run-log.sh` | After a killed run was resumed, the report said "Recorded 0 of N" and a re-run was refused | no |
| test-run-resume, R4 | `scripts/test-run-report.sh`, `scripts/run-tests.sh` | "Every test passed" for a log that still held unresolved lines | yes |
| auto-approve-narrowing, R4 | `hooks/auto-approve-allowed-commands.sh` | With no answer from git, a subfolder's own trust record counted, so a command could be approved | no |
| override-log-prefilter, R4 | `scripts/override-log-prefilter.py` | A git attribute hid the changed text: "0 of 4 rows", exit 0 | no |
| override-log-prefilter, R5 | same | A changed line starting `-- ` or `++ ` was read as a file header and lost, exit 0 | no |
| override-log-prefilter, R6 | same | A form feed or stray carriage return cut a changed line short, exit 0 | no |
| git-exec-state-accept-rule, R1 | `scripts/lib/git-exec-state.sh` | The baseline was written for a question that was still open | yes |
| git-exec-state-accept-rule, R3 | same | An owner's objection made before a move between files was ignored, and the baseline written | yes |
| claude-version-reprobe, R2 | `scripts/claude-version-reprobe.sh` | A write that should have been refused had landed, and the check printed `match` | no |
| memory-review-large-diff, R3 | `test/cc-memory.bats` | Two tests could not fail on what they name | no |
| memory-review-large-diff, R4 | `devcontainer-config/cc-isolated.sh` | A `head` that could not write was ignored, so unseen text could be committed | yes |

Most are false-pass faults: a check that says all is well when it is not. In both reds of `memory-review-large-diff`, the merged report says the run that found it had tried something the other two did not.

## Was the most severe verdict wrong?

Criterion 5. **The records do not say.** No rubric has a field for a verdict later refuted. A word search of the status and note cells of the rows with a fact-check source ("refuted", "false positive", "was wrong" and the like) found no case. That is weak evidence, because a loop may drop such a finding without a note.

A proxy: findings of one run were fixed as often as findings of all three (224 of 253 ambers, 89%, against 252 of 285, 88%). All 11 single-run reds were fixed (the script says 10 of 11, because one row reads "Carried" and names the fix commit). I read the notes of the 29 single-run ambers not marked fixed: they defer, accept or cannot edit (a commit message), and none calls the finding false. So the extra runs do not look like a source of false alarms.

## Verdict

Criterion 7. **Keep three runs.** One run would have missed about three reds in ten, two runs about one in eight, and seven of the eleven single-run reds had no other reviewer on them.

The price: in the seven builds of 2026-12-29, eight passes made three runs. `scripts/loop-spend.py` puts those 24 agents at 11.52M weighted tokens, 0.39M to 0.67M each.

| Runs in a confirming pass | Saved on the seven builds (estimate) | Share of 43.78M | Reds missed, of 29 |
|---|---|---|---|
| three (now) | 0 | | 0 |
| two | 3.8M | 9% | 2.3 to 3.7 |
| one | 7.7M | 18% | 5.3 to 8.7 |

At 0.48M a run, one run fewer in all 219 recorded three-run passes would have saved about 105M tokens, or 29M to 45M for each red that the pass would have missed. The estimate leaves out any later pass that a missed finding would have avoided.

**Is this enough for S7?** S7 (`docs/constraints.md`) allows a cut in the review pipeline only when it loses no findings by construction or passes a measured check. This count is that check, and both cuts fail it. It is enough to reject a cut made on the grounds that the runs agree. It is not enough to say what a cut costs in the end, because it cannot show:

- a defect that all three runs missed;
- whether a later pass, another reviewer or a test would have caught what one run missed;
- whether two runs with different instructions would do better than three identical ones.

## Checked by hand

Criterion 6. The script takes about 15 seconds.

- **Five reports, line by line** (by reviewed commit): fe2dd03 (hard to parse: each verdict carries the run's own claim number, and 15 of 37 claims were judged by one run), e347e3d (hard: some cells hold a sentence in place of a verdict), 2f6eb18, 3fa1b1b and c8e396a.
- **All 75 full reports against the agreement they state themselves** (a separate check, not in the script): 72 match. Most of those that hold a claim only one run judged count it as agreed. The other three (1163216, 3147a00, 3700664) differ by one or two claims.
- **Two ways of numbering a row:** where a row both names its runs and matches a claim, the numbers agree in 191 of 212 (90%), and the differences go both ways (averages 2.00 and 1.92).
- **24 matched ambers, picked at random:** each was matched to a claim about the same text. By rubric and row: live-verify-hook-wording-fixes A7; gate-pin-filter-drivers A8 (12-03), B5 and B6 (12-06); test-run-resume (12-08) A4, A6, A14, A21, A24; critic-report-names A16; override-log-prefilter A1 (12-15); drift-unverified-claim-score A10; refused-range-line-conflict A17; single-live-option-entries A21; loops-stuck-on-approval A14; health-check-load-and-skips A9; mod-check-at-launch A13; one-clean-pass-ends-loop A16, A19; slim-global-instructions A15; claude-version-reprobe A5; owner-entry-table-check A3; post-hoc-review-slim-global A16, A26.

What it changed:

1. 3fa1b1b lists 8 of its 28 claims. It was first taken for a full report; the header's own total is now part of the rule.
2. The reads changed 10 red rows (the output says 9, because the script's own rule now leaves out one of them). Four from one build had no number; their rubric says all three runs found them. It also left out three more, from a pass that split the files between its runs, so that they are not three runs on one text. In the compaction red of `loop-spend-count` the matching said three runs and it was two.
3. Builds whose earlier passes left no report had their text taken as untouched. It is now unknown, which moved the main figure from 158 of 181 (87%) to 132 of 154 (86%).

Not changed: three cells in e347e3d point to another claim in place of a verdict and count as skipped.

## Notes

- Choices: how to count a skipped claim, and what "untouched" means, are reported in more than one way instead of decided, so no option matrix was needed.
- No review was run and no model was called to classify findings. The build agent read the reds and the samples itself.

### Gotchas

Failure-pattern grep: FP-083, FP-088

- FP-083 (a report from another run matched by a loose file name): reports are matched by their `Commit:` line here, not by name alone.
- FP-088 (agreement overstated by a wrong denominator): the reason for the four ways of counting, and for leaving part reports out.

## Appendix: the script

Save the block as `count.py` and run `python3 -I count.py 5f88b7d8a732d8b8c99242f1f1a477951e63eae7` in the repository. It reads committed data only, through `git log`, `show`, `rev-list`, `ls-tree` and `blame`: finding what a fix touched needs more than the `git show` that the brief names.

```python
# count.py COMMIT: prints the figures of this document from the review files in git. Read-only.
import subprocess, re, collections, sys
from concurrent.futures import ThreadPoolExecutor
TIP = sys.argv[1]
V = {'verified': 0, 'unverifiable': 1, 'mostly accurate': 2, 'stale': 3, 'incorrect': 4}
def git(*a, ok=False):
    r = subprocess.run(['git', *a], capture_output=True, text=True, errors='replace')
    if r.returncode and not ok: sys.exit('git %s: %s' % (a, r.stderr))
    return r.stdout
def show(c, b): return git('show', '%s:docs/reviews/%s' % (c, b))
REPL = re.compile(r'(^|-)r[123](-|\.)')
def head(t, name):
    m = re.search(r'^\W*%s:?\**:?[ \t]*`?(.*)$' % name, t, re.M)
    return m.group(1) if m else ''
def verdicts(line):
    """{run: level}; None = the run did not judge the claim, 'odd' = cannot be read"""
    out = {}
    for m in re.finditer(r'\br([123])\W{0,3}=\s*(.*?)(?=\s*·\s*\W{0,2}r[123]\W{0,3}=|$)', line):
        s = m.group(2).lower().replace('mostly-accurate', 'mostly accurate').strip('*` ')
        k = [v for v in V if re.match(r'\W*' + v, s)]
        k = k[0] if k else {'ma': 'mostly accurate', 'v': 'verified'}.get(re.split(r'\W', s)[0])
        none = re.match(r'(—|–|-|not |none|n/a)', s)
        out[int(m.group(1))] = V[k] if k else None if none else 'odd'
    return out
def claims(t):
    out = []; sec = []
    for l in t.splitlines():
        if re.match(r'#{2,5} ', l): sec = [l]
        else: sec.append(l)
        m = re.match(r'^\W*Replicate verdicts:?\**:?\s*(.*)$', l)
        if m:
            v = verdicts(m.group(1))
            c = dict(v=v, sec=sec, raw=m.group(1), compound='compound' in m.group(1).lower())
            out.append(c)
    for c in out:
        body = '\n'.join(c['sec']); c['title'] = c['sec'][0]; c['body'] = body
        c['num'] = re.findall(r'Claims?\s+([0-9]+[a-z]?)', c['title'])[:1] or ['?']
        c['num'] = c['num'][0]; c['loc'] = head(body, 'Location'); c['conf'] = head(body, 'Confidence').lower()
    return out
# ---- 1. the reports
builds = []
for l in git('log', '--first-parent', '--merges', '--since=2026-12-02T00:00:00Z', '--format=%H|%cI|%s', TIP).splitlines():
    h, d, s = l.split('|', 2); builds.append((h, d[:10], re.sub(r"Merge branch '([^']*)'.*", r'\1', s)))
builds.reverse()
def files(b):
    c = None; n = 0; out = []
    for l in git('log', '--reverse', '--topo-order', '--format=@%H', '--name-status', '--no-renames', '--diff-filter=AM', b[0] + '^1..' + b[0] + '^2', '--', 'docs/reviews/').splitlines():
        if l.startswith('@'): c = l[1:]; n += 1
        elif l.strip():
            f = l.split('\t')[1].split('/')[-1]
            if 'fact-check-report' in f or 'rubric' in f: out.append((n, c, f, show(c, f)))
    return out
with ThreadPoolExecutor(8) as ex: allf = list(ex.map(files, builds))
owner = {}; R = []; nk = collections.Counter(); B = {}
for b, fs in zip(builds, allf):
    byc = {}; repl = {}; order = []
    for n, c, f, t in fs:
        if not f.startswith('code-fact-check-report') or 'submitted' in f: continue   # a branch name can hold the words too
        m = re.match(r'[0-9a-f]{7}', head(t, 'Commit'))
        if not m: nk['no Commit: line'] += 1; continue
        k = m.group(0)
        if owner.setdefault(k, b[0]) != b[0]: nk['copy of another build\'s report'] += 1; continue
        if REPL.search(f): repl.setdefault(k, {})[f] = len(re.findall(r'^#{2,4} .*?Claim', t, re.M)); continue
        if k in byc: nk['older version of same commit'] += 1
        else: order.append(k)
        byc[k] = dict(key=k, n=min(n, byc.get(k, dict(n=n))['n']), c=c, f=f, t=t, b=b, rep=head(t, 'Replication'), tot=head(t, 'Total claims checked'))
    for k in order:
        r = byc[k]; r['pass'] = order.index(k) + 1; r['first'] = order[0]; r['nrepl'] = sorted(repl.get(k, {}).values())
        r['k3'] = r['rep'].startswith('k=3') or not r['rep'] and len(r['nrepl']) == 3; r['cl'] = claims(r['t']) if r['k3'] else []
        R.append(r)
    B[b[0]] = dict(b=b, passes=[byc[k] for k in order], rub=[x for x in fs if 'rubric' in x[2]])
K3 = [r for r in R if r['k3']]
for r in K3:
    n = len(r['cl']); mid = r['nrepl'][len(r['nrepl']) // 2] if r['nrepl'] and r['nrepl'][-1] else 0
    m = re.match(r'(\d+)\b', r['tot']); T = int(m.group(1)) if m else 0
    r['kind'] = 'none' if n < 2 else 'full' if n >= .75 * (mid or T or 999) and n >= .75 * T else 'part'
# ---- 2. was the claim's text touched by a fix of this build before this pass?
PATH = re.compile(r'([\w.@+-]*(?:/[\w.@+-]+)+|[\w-]+\.(?:md|sh|py|bats|bash|json|js|txt))((?::\d+(?:-\d+)?)(?:, ?:?\d+(?:-\d+)?)*)?')
def state(r):
    """marks each claim: untouched, touched, or unknown (no line that can be looked up)"""
    k, base = r['key'], r['b'][0] + '^1'
    x = B[r['b'][0]]; rl = re.findall(r'\d', head(x['rub'][-1][3], 'Fact-check runs')) if x['rub'] else []
    gap = len(rl) > len(x['passes'])   # an earlier pass left no report, so an earlier fix could go unseen
    fixes = set(git('rev-list', k, '^' + r['first'], '^' + base, ok=True).split())
    tree = set(git('ls-tree', '-r', '--name-only', k).splitlines()); memo = {}
    changed = set(git('log', '--format=', '--name-only', '--no-renames', k, '^' + r['first'], '^' + base).split('\n'))
    for c in r['cl']:
        st = []; c['path'] = None
        for p, lines in PATH.findall(c['loc']):
            q = p if p in tree else next(iter([x for x in tree if x.endswith('/' + p)][:2]), None) if len([x for x in tree if x.endswith('/' + p)]) == 1 else None
            if not q: continue
            c['path'] = c['path'] or q
            if q not in changed: st.append('untouched'); continue
            if not lines: st.append('unknown'); continue
            if q not in memo: memo[q] = [l.split()[0].lstrip('^') for l in git('blame', '--no-textconv', '-s', '-l', r['first'] + '..' + k, '--', q, ok=True).splitlines()]
            for a, z in re.findall(r'(\d+)(?:-(\d+))?', lines):
                a = int(a); z = int(z or a)
                st.append('touched' if any(x in fixes for x in memo[q][a - 1:z]) else 'untouched' if z <= len(memo[q]) else 'unknown')
        c['st'] = 'touched' if 'touched' in st else 'unknown' if not st or 'unknown' in st else 'untouched'
        if c['st'] == 'untouched' and gap: c['st'] = 'unknown'
        c['code'] = bool(c['path']) and not c['path'].startswith('docs/')
with ThreadPoolExecutor(8) as ex: list(ex.map(state, K3))
# ---- 3. the red and amber rows
def rows(t):
    sec = hdr = None; out = []
    for l in t.splitlines():
        if re.match(r'#{1,4} ', l): sec = 'red' if '\U0001f534' in l else 'amber' if '\U0001f7e1' in l else None; hdr = None
        elif sec and l.lstrip().startswith('|'):
            x = [c.strip() for c in re.split(r'(?<!\\)\|', l.strip())[1:-1]]
            if hdr is None: hdr = x
            elif not set(''.join(x)) <= set('-: ') and len(x) > 3 and x[0] not in ('—', ''):
                d = dict(zip(hdr, x)); d.update(tier=sec, id=x[0].strip('*` '), text=l, find=x[1]); out.append(d)
    return out
TOK = re.compile(r'`[^`]+`|[\w./-]*[/.:_\d-][\w./:-]*|\w{5,}')
def toks(s): return {x.strip('`.:,').lower() for x in TOK.findall(s)} - {''}
rowsout = {}; dupes = 0
for h, x in B.items():
    first = {}; last = {}; prev = {}
    for n, c, f, t in x['rub']:
        rl = [int(z) for z in re.findall(r'\d', head(t, 'Fact-check runs'))]
        for d in rows(t):
            k = (f, d['id'])
            if k not in first: first[k] = (n, prev.get(f, 0))
            last[k] = d; d['runs_line'] = rl
        prev[f] = n
    for k, d in last.items():
        if k in rowsout: dupes += 1; continue
        d['n'], d['prev'] = first[k]; d['bh'] = h; d['key'] = k; rowsout[k] = d
FC = re.compile(r'fact.?check|\bFC|claim|\br[123]\b|replicate|\bM\d+\b', re.I)
NUM = re.compile(r'(?<![\w.])(\d{1,2}[a-z]?)(?![\w%])')
CRIT = re.compile(r'secur|\bapi|perform|architect|tech.?debt|test.?strat|\bsec\b|\bperf|dependency|pre-mortem', re.I)
def factpart(src):
    """the Source cell without the parts that name another reviewer"""
    return ' ; '.join(p for p in re.split(r'[;+]|, (?=[a-zA-Z-]*(?:secur|api|perf|arch|tech|test|sec\b))|\. Convergence:', src, flags=re.I) if not CRIT.search(p) or FC.search(p))
def link(d):
    x = B[d['bh']]; src = d.get('Source', ''); full = d['text']
    d['fc'] = bool(FC.search(src)); d['critic'] = bool(CRIT.search(src))
    if not d['fc']: d['how'] = 'no fact-check source'; return
    P = x['passes']; m = re.search(r'pass[ -]?(\d)', src, re.I)
    cand = [p for p in P if d['prev'] < p['n'] <= d['n']] or [p for p in P if p['n'] <= d['n']][-1:]
    if m and int(m.group(1)) <= len(P) and len(P) > 1: cand = [P[int(m.group(1)) - 1]] + [p for p in cand if p is not P[int(m.group(1)) - 1]]
    elif re.search('final', src, re.I) and cand: cand = cand[-1:] + cand[:-1]
    d['cand'] = cand
    own = re.search(r'\br[123],? (claims?|\d)', src)   # the run's own claim numbers, not the merged report's
    nums = set() if own else set(NUM.findall(re.sub(r'(pass|r|k=)[ -]?\d|\d (of|/) ?\d', '', factpart(src)))); T = toks(full); best = []
    for i, p in enumerate(cand):
        for c in p['cl']:
            W = toks(c['body']); s = len(T & W) / (len(T) ** .5 * len(W) ** .5 or 1)
            base = re.sub('[a-z]$', '', c['num'])
            hit = c['num'] in nums or base in nums
            best.append((s + (.2 if hit else 0) + (.05 if i == 0 else 0), s, hit, p, c))
    best.sort(key=lambda z: -z[0]); d['best'] = best[:3]
    good = [z for z in best if z[2] and z[1] >= .12 and best and z[3] is best[0][3]] or [z for z in best[:1] if z[1] >= .3]
    if good:
        d['pass'] = good[0][3]; d['claims'] = [z[4] for z in good]; d['how'] = 'linked by number' if good[0][2] else 'linked by text'
        d['runs'] = {i for c in d['claims'] for i, v in c['v'].items() if v not in (None, 0, 'odd')}
    elif cand and not any(p['k3'] for p in cand): d['how'] = 'raised by a single-run pass'
    elif cand and not any(p['cl'] for p in cand if p['k3']): d['how'] = 'report has no per-claim verdicts'
    else: d['how'] = 'not linked'
for d in rowsout.values(): link(d)
def stated(d):
    """the runs the row itself says reported it: a count 1-3, or None"""
    s = d.get('Source', '') + ' ' + d.get('Severity', ''); s = re.sub(r'\b[Kk]=?3', '', s)
    if re.search(r'\b(all (three|3)|(3|three) (of|/) ?(3|three)|3/3)\b', s, re.I): return 3
    sev = r'(?:incorrect|stale|mostly accurate|unverifiable)'   # "Incorrect in 1 of 3 runs" counts a severity, not who reported
    s = re.sub(sev + r' in (?:1|2|one|two) (?:of|/) ?(?:3|three)( runs)?\b|' + sev + r' \((?:one|two) replicates?\)|\b(?:1|2|one|two) (?:of|/) ?(?:3|three) ' + sev, '', s, flags=re.I)
    m = re.search(r'\b(1|2|one|two) ?(?:of|/) ?(?:3|three)\b', s, re.I)
    if m: return {'1': 1, 'one': 1, '2': 2, 'two': 2}[m.group(1).lower()]
    if re.search(r'\bone (run|replicate)\b|single[ -]replicate|replicate only', s, re.I): return 1
    if re.search(r'\btwo (runs|replicates)\b', s, re.I): return 2
    s = re.sub(r'((?:r[123][\s,/&+]*(?:and )?)+)\W{0,2}\s*(?:said |called it |gave )?(?:verified|v\b)', '', s, flags=re.I)
    s = re.sub(r'\br([123]) ?[-–] ?r?([123])\b(?! ?\d)', lambda m: ' '.join('r%d' % i for i in range(int(m.group(1)), int(m.group(2)) + 1)), s)
    got = set(re.findall(r'\b(?:r|replicate |replicates )([123])\b', s))
    m = re.search(r'replicates (\d)(?:,| and) (\d)', s)
    if m: got |= set(m.groups())
    return len(got) or None
for d in rowsout.values():
    d['said'] = stated(d) if d['fc'] else None
    m = re.search(r'pass[ -]?(\d)', d.get('Source', ''), re.I); rl = d.get('runs_line') or []
    single = d['how'] == 'raised by a single-run pass' or (m and len(rl) >= int(m.group(1)) and rl[int(m.group(1)) - 1] == 1)
    two = m and len(rl) >= int(m.group(1)) and rl[int(m.group(1)) - 1] == 2
    d['k'] = None if not d['fc'] or single or two else d['said'] or (len(d['runs']) if d.get('runs') else None)
    d['by'] = 'no fact-check source' if not d['fc'] else 'single-run pass' if single else 'only two runs of the pass reported' if two else 'stated in the row' if d['said'] else 'matched to a claim' if d['k'] else 'runs not known'
# ---- 4. read by hand: every red row with a fact-check source whose pass made three runs.
# Value: the runs that reported it, or a reason to leave it out. Key: a part of the rubric's name, row ID.
HAND = {('questions-feedback-guard', 'R1'): 'the pass gave each run its own files', ('questions-feedback-guard', 'R2'): 'the pass gave each run its own files',
        ('questions-feedback-guard', 'R3'): 'the pass gave each run its own files', ('questions-feedback-guard', 'R6'): 3,
        ('reader-test-high-stakes', 'R4'): 3, ('reader-test-high-stakes', 'R5'): 3, ('reader-test-high-stakes', 'R6'): 3, ('reader-test-high-stakes', 'R7'): 3,
        ('2026-12-09-feat-first-open-host-tool', 'R3'): 3, ('2026-12-09-feat-first-open-wiring', 'R1'): 'raised in a one-run pass',
        ('merge-entry-open-points', 'R1'): 'only two runs of the pass reported', ('2026-12-15-feat-override-log-prefilter', 'R6'): 'copy of the 2026-12-14 row',
        ('loop-spend-approval', 'R1'): 3, ('loop-spend-count', 'R1'): 2, ('spend-figures-one-meaning', 'R2'): 2}
seen = set(); D = []; hand = collections.Counter()
for d in rowsout.values():
    k = re.sub(r'\W', '', d['find'])[:80]
    if k in seen: hand['row copied into a second rubric'] += 1; continue
    seen.add(k)
    for (f, i), v in HAND.items():
        if f in d['key'][0] and i == d['id']:
            if d['k'] != v and not (isinstance(v, str) and d['k'] is None): hand['red changed by hand'] += 1
            d['k'], d['by'] = (v, 'read by hand') if isinstance(v, int) else (None, v)
    D.append(d)
# ---- 5. the tables
def pct(a, b): return '%d/%d = %.0f%%' % (a, b, 100 * a / b) if b else '0/0'
def miss(ks, unit='rows'):
    n = len(ks); one = sum(3 - k for k in ks) / 3; two = sum(k == 1 for k in ks) / 3
    return '%d %s: 1 run %d, 2 runs %d, 3 runs %d; missed by one run %.1f (%.0f%%), by two %.1f (%.0f%%)' % (n, unit, ks.count(1), ks.count(2), ks.count(3), one, 100 * one / (n or 1), two, 100 * two / (n or 1))
def agree(cl):
    """(a) runs that judged the claim agree; (b) an absent run counts as a disagreement; (c) only claims all three judged on their own; (d) as (a), but a claim one run judged counts as agreed"""
    a = [len({x for x in c['v'].values() if x is not None}) == 1 for c in cl if sum(x is not None for x in c['v'].values()) > 1]
    b = [len(set(c['v'].values())) == 1 and len(c['v']) == 3 for c in cl]
    s = [c for c in cl if len(c['v']) == 3 and None not in c['v'].values() and not c['compound']]
    return 'a %s | b %s | c %s | d %s' % (pct(sum(a), len(a)), pct(sum(b), len(b)), pct(sum(len(set(c['v'].values())) == 1 for c in s), len(s)), pct(sum(a) + len(cl) - len(a), len(cl)))
def main():
    kinds = collections.Counter(r['kind'] for r in K3)
    print('REPORTS builds with a report %d, reviewed commits %d, with three runs %d in %d builds, %s, left out %s' % (sum(bool(b['passes']) for b in B.values()), len(R), len(K3), len({r['b'][0] for r in K3}), dict(kinds), dict(nk)))
    full = [r for r in K3 if r['kind'] == 'full']; part = [r for r in K3 if r['kind'] == 'part']; F = [c for r in full for c in r['cl']]; P = [c for r in part for c in r['cl']]
    for r in K3:
        for c in r['cl']: c['v'] = {i: None if v == 'odd' else v for i, v in c['v'].items()}
    print('CLAIMS full %d in %d builds, part %d, with a (compound) verdict %d' % (len(F), len({r['b'][0] for r in full}), len(P), sum(c['compound'] for c in F)))
    t = collections.Counter()
    for c in F:
        v = [x for x in c['v'].values() if x is not None]; t['%d judged, %d different' % (len(v), len(set(v)))] += 1
    print('SPLIT', dict(sorted(t.items())))
    last = {r['b'][0]: r['key'] for r in full}
    G = [(r, c) for r in full for c in r['cl']]; fin = [(r, c) for r, c in G if last[r['b'][0]] == r['key']]
    print('AGREE all          ', agree(F)); print('AGREE part reports ', agree(P))
    for name, S in (('every pass', G), ('last pass', fin)):
        for lab, f in (('untouched, code', lambda c: c['st'] == 'untouched' and c['code']), ('untouched, any file', lambda c: c['st'] == 'untouched'), ('touched, any file', lambda c: c['st'] == 'touched'), ('unknown', lambda c: c['st'] == 'unknown')):
            print('AGREE %-10s %-20s' % (name, lab), agree([c for r, c in S if f(c)]))
    by = collections.defaultdict(list)
    for r, c in fin:
        if c['st'] == 'untouched' and c['code'] and sum(x is not None for x in c['v'].values()) > 1: by[r['b'][2]].append(len({x for x in c['v'].values() if x is not None}) == 1)
    q = sorted((sum(v) / len(v), len(v), k) for k, v in by.items()); big = [x for x in q if x[1] >= 5]
    print('SPREAD last pass, untouched code: %d builds; with 5 or more claims %d: %s' % (len(q), len(big), '; '.join('%.0f%% of %d %s' % (100 * a, n, k) for a, n, k in big)))
    names = {v: k for k, v in V.items()}
    for lev in (4, 3, 2, 1):
        ks = [sum(x not in (None, 0) for x in c['v'].values()) for r in full + part for c in r['cl'] if max([x or 0 for x in c['v'].values()] or [0]) == lev]
        print('CLAIM-LEVEL merged %-16s' % names[lev], miss(ks, 'claims'))
        if lev == 4: print('   counting only runs that also said incorrect  ', miss([list(c['v'].values()).count(4) for r in full + part for c in r['cl'] if 4 in c['v'].values()], 'claims'))
    print('HAND', dict(hand))
    seen = set(); L = []   # a new day's rubric copies the list so far, so a list that a later one of its build starts with is dropped
    for x in B.values():
        last = {f: [int(z) for z in re.findall(r'\d+', head(t, 'Fact-check runs').replace('7', '1, 3, 3'))] for n, c, f, t in x['rub'] if f not in seen}   # one rubric gives the sum, 7
        seen |= set(last); v = [r for r in last.values() if r]
        L += [r for i, r in enumerate(v) if not any(s[:len(r)] == r for s in v[i + 1:])]
    print('PASSES by the rubrics\' "Fact-check runs:" lines: %d lists, %d passes of three runs, %d of one' % (len(L), sum(v.count(3) for v in L), sum(v.count(1) for v in L)))
    rec = re.compile(r'research[ -]doc|docs/working|docs/reviews|commit (message|body|`?[0-9a-f]{7})|message says|rubric|override.log|pre-mortem|\bdoc:|\bRD\b|this doc', re.I)
    for tier in ('red', 'amber'):
        T = [d for d in D if d['tier'] == tier]
        print(tier.upper(), len(T), dict(collections.Counter(d['by'] for d in T)))
        K = [d for d in T if d['k']]
        print('  all       ', miss([d['k'] for d in K])); print('  no critic ', miss([d['k'] for d in K if not d['critic']])); print('  critic too', miss([d['k'] for d in K if d['critic']]))
        print('  about records', miss([d['k'] for d in K if rec.search(d['text'])])); print('  about the rest', miss([d['k'] for d in K if not rec.search(d['text'])]))
        st = [(d['k'], bool(re.search(r'fixed|resolved|corrected', d.get('Status', ''), re.I))) for d in K]
        print('  fixed, by number of runs', {k: pct(sum(f for x, f in st if x == k), sum(x == k for x, f in st)) for k in (1, 2, 3)})
    both = [(len(d['runs']), d['said']) for d in D if d.get('runs') and d['said']]
    print('CHECK rows where both ways give a number: same %s' % pct(sum(a == b for a, b in both), len(both)))
    for d in D:
        if d['tier'] == 'red' and d['k']: print('  RED k=%d %s %s %s | %s' % (d['k'], 'critic' if d['critic'] else '      ', d['key'][0][19:-3], d['id'], d['find'][:120]))
main()
```

Its output, without the list of the 29 reds:

```text
REPORTS builds with a report 102, reviewed commits 278, with three runs 153 in 99 builds, {'part': 64, 'none': 14, 'full': 75}, left out {'older version of same commit': 27, "copy of another build's report": 1}
CLAIMS full 2418 in 51 builds, part 588, with a (compound) verdict 445
SPLIT {'1 judged, 1 different': 157, '2 judged, 1 different': 147, '2 judged, 2 different': 25, '3 judged, 1 different': 1751, '3 judged, 2 different': 320, '3 judged, 3 different': 18}
AGREE all           a 1898/2261 = 84% | b 1751/2418 = 72% | c 1485/1683 = 88% | d 2055/2418 = 85%
AGREE part reports  a 307/517 = 59% | b 270/588 = 46% | c 269/445 = 60% | d 378/588 = 64%
AGREE every pass untouched, code      a 194/228 = 85% | b 182/256 = 71% | c 162/184 = 88% | d 222/256 = 87%
AGREE every pass untouched, any file  a 551/646 = 85% | b 496/707 = 70% | c 442/496 = 89% | d 612/707 = 87%
AGREE every pass touched, any file    a 1002/1204 = 83% | b 941/1258 = 75% | c 780/884 = 88% | d 1056/1258 = 84%
AGREE every pass unknown              a 345/411 = 84% | b 314/453 = 69% | c 263/303 = 87% | d 387/453 = 85%
AGREE last pass  untouched, code      a 132/154 = 86% | b 127/172 = 74% | c 118/132 = 89% | d 150/172 = 87%
AGREE last pass  untouched, any file  a 367/419 = 88% | b 328/454 = 72% | c 305/338 = 90% | d 402/454 = 89%
AGREE last pass  touched, any file    a 643/763 = 84% | b 608/797 = 76% | c 513/586 = 88% | d 677/797 = 85%
AGREE last pass  unknown              a 283/324 = 87% | b 260/360 = 72% | c 217/239 = 91% | d 319/360 = 89%
SPREAD last pass, untouched code: 33 builds; with 5 or more claims 12: 67% of 6 fix/critic-report-names; 71% of 7 fix/killed-resume-test-race; 71% of 14 feat/cc-mod-check; 80% of 5 chore/retire-auto-approve-hook; 80% of 20 feat/loop-spend-count; 82% of 17 feat/mod-check-at-launch; 100% of 5 feat/lite-review-pin-sonnet; 100% of 5 fix/clock-step-tests; 100% of 5 fix/parallel-shellcheck; 100% of 9 feat/answers-file-range-line; 100% of 9 feat/mod-check-gate-code; 100% of 9 test/three-test-gaps
CLAIM-LEVEL merged incorrect        160 claims: 1 run 39, 2 runs 39, 3 runs 82; missed by one run 39.0 (24%), by two 13.0 (8%)
   counting only runs that also said incorrect   160 claims: 1 run 92, 2 runs 32, 3 runs 36; missed by one run 72.0 (45%), by two 30.7 (19%)
CLAIM-LEVEL merged stale            77 claims: 1 run 22, 2 runs 15, 3 runs 40; missed by one run 19.7 (26%), by two 7.3 (10%)
CLAIM-LEVEL merged mostly accurate  721 claims: 1 run 343, 2 runs 189, 3 runs 189; missed by one run 291.7 (40%), by two 114.3 (16%)
CLAIM-LEVEL merged unverifiable     156 claims: 1 run 59, 2 runs 32, 3 runs 65; missed by one run 50.0 (32%), by two 19.7 (13%)
HAND {'red changed by hand': 9, 'row copied into a second rubric': 78}
PASSES by the rubrics' "Fact-check runs:" lines: 128 lists, 219 passes of three runs, 168 of one
RED 71 {'single-run pass': 26, 'the pass gave each run its own files': 3, 'read by hand': 9, 'no fact-check source': 10, 'matched to a claim': 6, 'stated in the row': 14, 'raised in a one-run pass': 1, 'copy of the 2026-12-14 row': 1, 'only two runs of the pass reported': 1}
  all        29 rows: 1 run 11, 2 runs 4, 3 runs 14; missed by one run 8.7 (30%), by two 3.7 (13%)
  no critic  15 rows: 1 run 7, 2 runs 2, 3 runs 6; missed by one run 5.3 (36%), by two 2.3 (16%)
  critic too 14 rows: 1 run 4, 2 runs 2, 3 runs 8; missed by one run 3.3 (24%), by two 1.3 (10%)
  about records 8 rows: 1 run 4, 2 runs 1, 3 runs 3; missed by one run 3.0 (38%), by two 1.3 (17%)
  about the rest 21 rows: 1 run 7, 2 runs 3, 3 runs 11; missed by one run 5.7 (27%), by two 2.3 (11%)
  fixed, by number of runs {1: '10/11 = 91%', 2: '4/4 = 100%', 3: '14/14 = 100%'}
AMBER 1991 {'runs not known': 230, 'single-run pass': 556, 'stated in the row': 380, 'no fact-check source': 481, 'matched to a claim': 328, 'only two runs of the pass reported': 16}
  all        708 rows: 1 run 253, 2 runs 170, 3 runs 285; missed by one run 225.3 (32%), by two 84.3 (12%)
  no critic  534 rows: 1 run 194, 2 runs 136, 3 runs 204; missed by one run 174.7 (33%), by two 64.7 (12%)
  critic too 174 rows: 1 run 59, 2 runs 34, 3 runs 81; missed by one run 50.7 (29%), by two 19.7 (11%)
  about records 297 rows: 1 run 100, 2 runs 64, 3 runs 133; missed by one run 88.0 (30%), by two 33.3 (11%)
  about the rest 411 rows: 1 run 153, 2 runs 106, 3 runs 152; missed by one run 137.3 (33%), by two 51.0 (12%)
  fixed, by number of runs {1: '224/253 = 89%', 2: '151/170 = 89%', 3: '252/285 = 88%'}
CHECK rows where both ways give a number: same 191/212 = 90%
```

## For the dev cycle

1. **Row 63's revisit trigger can be recorded as checked and not fired**: 86% on untouched code, last pass, 154 claims, 33 builds, counted at 5f88b7d8.
2. **A question for the owner**, if the cycle wants the number of runs confirmed. It is theirs: they accepted about 300,000 more tokens a loop for three runs in Q-087, the question on how many fact-checks the last review pass makes.

> Before a change merges, its last review passes each run the fact-check three times on the same text and keep the most severe verdict. You chose three for the last pass in September (Q-087). Changes to instructions or documents alone make one run and are not part of this question.
>
> A count over the builds merged since 2026-12-02 found 29 red findings (must fix before merge) that these fact-checks reported and whose runs are known. Eleven were seen by one run only, and most of those were checks that said all was well when it was not. Your September decision would reopen if the runs agreed on 90% of claims about code that no fix touched; they agree on 86%.
>
> How many runs should such a pass make? The answer covers every pass that makes three runs today, the middle passes of a loop included. One run in the middle passes and three in the last would save about 3M on a day like the one below. What that would miss was not measured, so it is not offered here.
>
> | Option | What it means | Cost to you | If it's wrong |
> |---|---|---|---|
> | **[1] three** (recommended) | No change | The three runs took 11.5M of the 43.8M weighted tokens of the seven builds of 2026-12-29 (figures for comparing builds, not your plan's usage) | You go on paying for runs that find little |
> | **[2] two** | One run fewer in each such pass | None; saves about 9% of a day like that one | About 2 to 4 of the 29 reds would have passed that review unseen |
> | **[3] one** | Two runs fewer in each such pass | None; saves about 18% | About 5 to 9 of the 29 would have |
>
> In September the two extra runs were put at about 300,000 tokens a loop. They now take about 0.96M weighted tokens in each such pass; the September figure does not say how it was counted, so the two may not compare.
>
> The low end of each range assumes that the other reviewers would have found every red they also named. A fault that all three runs missed is not counted. Of 160 claims judged Incorrect, one run would have lost that verdict on 45% (24% not reported at all, 21% rated lower), and two runs on 19% (8% and 11%). A cut in the review needs a measured check of what it stops finding (S7 in `docs/constraints.md`), and this count supports neither cut.
>
> - **Interim:** three runs stay until you answer.
> - **If the answer differs:** the code-review skill and decision-log row 63 (three runs on the last pass, `docs/decisions/log.md`) change, with the test that pins the number.
> - **Read:** `docs/working/research-2026-12-29-fact-check-replicates-yield.md`, sections "Findings" and "Verdict".

3. **Not measured, and worth a look before any cut:** a loop's second pass now also makes three runs, though a third pass usually follows it. In the seven builds, three of the eight three-run passes were such middle passes. One run there and three in the last pass would have saved about 3M tokens. The rows here do not say how many findings that would lose for good.
