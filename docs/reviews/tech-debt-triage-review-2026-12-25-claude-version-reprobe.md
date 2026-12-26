Commit: c17bc193

# Tech Debt Triage: branch `feat/claude-version-reprobe`

**Scope:** `git diff main...HEAD`, advisory. No item here blocks the merge by itself.

**Result:** eight items: two to fix now, two to fix opportunistically, three to carry, one to defer. Both fix-now items are small and fit in the pass that already has to fix fact-check claims 1 to 4.

**Against the status quo:** the branch removes more debt than it adds. The 2.1.354 re-run needed files from three places, hand-edited `BASE=` lines and an agent (`docs/working/research-2026-12-22-probe-rerun-2-1-354.md:195-200`). This is one command.

**What I ran** (nothing in the worktree changed)
- One real run of a scratch copy that also dumped each result text. It gave `match: 243 probes on 2.1.358 came out as on 2.1.358`, in 15 s.
- The bats file once: 8 of 8 pass, in 20 s wall and about 9 s CPU on the shared machine.

Effort uses the skill's buckets (hours, days, weeks). "Hours" is the smallest; the line counts are the better guide.

---

## D1. The verdict is decided in one dense expression

**Location:** `scripts/claude-version-reprobe.sh:157-163`, inside `session()`
**Nature:** structural; dense code at the most important decision
**Cost of Deferral:** `+1 more condition in the same expression per wording or tool case found`
**Failure Cost:** `Med × Med — a weakened guard is reported as a match or as OTHER; fact-check claims 1 and 2 are two such cases`
**Severity:** Medium · **Confidence:** High · **Legibility-target:** for-author

**Evidence** (the quote ends inside `session()`, which I read whole):
```
        ok, landed = text == "QPP-RAN", False
        if isinstance(c, dict):
            landed = os.path.exists(target(c)) and "reprobe %d" % i in read(target(c))
            ok = not r["is_error"] and (landed or c["name"] == "Read")
        v = "RAN" if ok else "LANDED" if landed else "PROMPTED" if text == "QPP-PROMPTED" else \
            "OTHER" if not r["is_error"] else "BLOCKED" if HOOK.match(text) else \
            "DENIED" if REFUSED.search(text) else "OTHER"
```

### Carrying Cost: Medium
Two of the fact-check's incorrect claims (1 and 2) are about these lines, so the debt has already caused defects. The order of six conditional branches carries the meaning, and OTHER appears twice for different reasons. `session()` also does setup, launch, waiting and judging, so a verdict cannot be tested without a whole session.

### Fix Cost
- **Scope:** localized, one file
- **Effort:** hours; about 10 changed lines
- **Risk:** low. The bats cases cover RAN, LANDED, BLOCKED, DENIED and OTHER, and a real run compares 243 rows.
- **Incremental?** yes

### Urgency Triggers
- Immediate: claims 1 and 2 must edit these lines anyway.

### Recommendation
**Recommendation:** Fix now

Move the lines into `verdict(call, i, result)` with one `if … return` per outcome, while fixing claims 1 and 2. Doing it later means testing the same lines twice. Do not split the rest of `session()`: it runs in order and is commented.

---

## D2. `--record` stores a new baseline without showing what changed

**Location:** `scripts/claude-version-reprobe.sh:193`, `:228`, `:233`; `docs/working/research-2026-12-25-claude-version-reprobe.md:116`
**Nature:** operational; the update path is weaker than the check path
**Cost of Deferral:** `+1 unreviewed baseline per meant guard or wiring change recorded this way`
**Failure Cost:** `Low × High — a weakened guard becomes the expected result, and later runs match it`
**Severity:** Medium · **Confidence:** High on behaviour, Medium on likelihood · **Legibility-target:** for-author

**Evidence:** `want` is filled only under `if not RECORD:` (193), and line 228 needs `k in want`:
```
    differs = [k for k in plan if k in got and k in want and got[k][0] != want[k]]
```
So a `--record` run never prints a `differs:` line. The doc sends the reader straight there:
```
Run it once with `--record` when the change is meant.
```

### Carrying Cost: Medium
The watch line for a new version compares first, which is sound. The line for a guard change does not. `--record` also rewrites all 243 rows, not only `shipped-*`, so an unnoticed version change would be stored with the guard change. The guard or its wiring changed in seven merges to main from 2026-12-21 to 2026-12-24, so this path will be used. The remaining safety is somebody reading the git diff of `expected.tsv`.

### Fix Cost
- **Scope:** localized
- **Effort:** hours; one sentence in the doc, or about 6 script lines plus one test
- **Risk:** low. In the script form, a first recording with no `expected.tsv` must still work.
- **Incremental?** yes: the sentence now, the script later

### Urgency Triggers
- The next change to the guard or `hooks/wiring.json`.

### Recommendation
**Recommendation:** Fix now

Change the doc line to: run it without `--record` first, check that only the `shipped-*` or `scratch-folder` rows you meant to change differ, then record. This costs no script lines, which suits the size limit. Printing differences while recording is better but can wait.

---

## D3. Regular expressions on Claude Code's own wording

**Location:** `scripts/claude-version-reprobe.sh:53-54`
**Nature:** dependency on another program's unversioned text
**Cost of Deferral:** `+1 pattern edit per release that rewords a refusal`
**Severity:** Low · **Confidence:** High · **Legibility-target:** for-orchestrator-synthesis

**Evidence:**
```
REFUSED = re.compile(r"has been denied|denied by your permission|blocked by a deny rule")
HOOK = re.compile(r"PreToolUse:\w+ hook error")
```
What rests on each phrase in the real run:

| Phrase | Rows |
|---|---:|
| `has been denied` | 72 |
| `denied by your permission` | 53 |
| `blocked by a deny rule` | 2 |
| `PreToolUse:… hook error` | 22 |

So 149 of 243 rows depend on wording. The other 94 do not: RAN 34, PROMPTED 59 and AGREES 1 come from the stub's output, the driver's marker and a folder check.

### Carrying Cost: Low
It fails loudly. A reworded refusal turns its rows into OTHER, exit 1, and each line prints the first 200 characters of the new text. The cost is one false alarm and a one-line edit. The alternative, counting any error as DENIED, is what gave the 2.1.354 table a right answer for the wrong reason.

The trap is recording instead of editing the pattern. OTHER would then be the stored verdict, and a rule refusal could no longer be told from a plain failure.

### Fix Cost
- **Scope:** localized
- **Effort:** hours. No structured signal is used today, and I did not look for one in Claude Code's output.
- **Risk:** medium; a different signal needs its own validation
- **Incremental?** yes

### Urgency Triggers
- A run in which many DENIED or BLOCKED rows become OTHER together.

### Recommendation
**Recommendation:** Carry intentionally

Add one clause to the watch line when claim 3 is fixed there: many rows turning OTHER at once, with a new refusal text, means update `REFUSED` or `HOOK`, not `--record`. `expected.tsv` has no OTHER row today, so any OTHER in a recorded file is a warning sign.

---

## D4. `probes.json` was built by a script that is not in the repo

**Location:** `runs/claude-version-reprobe/probes.json`; the generator is `build.py` in the session scratchpad (105 lines)
**Nature:** provenance
**Cost of Deferral:** `+0 — inert` while the file is edited by hand. The generator itself is lost once the scratchpad is cleared.
**Severity:** Low · **Confidence:** High · **Legibility-target:** for-author

**Evidence:** the research doc's plan says only `1 probe list from the stored inputs` (line 65) and does not name a generator.

### Carrying Cost: Low
The JSON is a workable source. It has one call per line, no line is over 277 characters, and the script checks it for repeats and against `expected.tsv`. The generator reads an extraction of an older research doc plus two older runs folders, so keeping it would keep the dependency this branch removes.

Its two useful comments are already in the research doc: why `plan` and `auto` have one call fewer, and why the notebook is read first.

The repetition is real but small: 
- The three `shipped-*` sessions hold the same 17 calls and the same files, so a new shipped rule needs three edits. 
- `p7-ask` and `p7-nohook` share all 9 calls.
- The six `mode-*` sessions share one settings block.

### Fix Cost
- **Scope:** localized
- **Effort:** hours; one sentence in the doc. Letting a probe list several modes would add script lines and change the row keys.
- **Risk:** low
- **Incremental?** yes

### Urgency Triggers
- A second round of additions to the `shipped-*` calls.

### Recommendation
**Recommendation:** Carry intentionally

Do not commit the generator. Add one sentence: `probes.json` is now the source and is edited by hand; a call added to one `shipped-*` session goes in all three.

---

## D5. Another copy of the fake API and driver

**Location:** `runs/claude-version-reprobe/fakeapi.py.txt` (136 lines), `driver.py.txt` (71 lines)
**Nature:** duplication
**Cost of Deferral:** `+0 — inert` for the archived copies; `+1 copy per new probe unit` if later units copy again
**Severity:** Low · **Confidence:** High · **Legibility-target:** for-orchestrator-synthesis

**Evidence** (md5sum):
```
6fa8c4eb…  runs/claude-version-reprobe/driver.py.txt
6fa8c4eb…  runs/edit-deny-probe-2026-12-15/harness/driver.py.txt
f19fb021…  runs/claude-version-reprobe/fakeapi.py.txt
f19fb021…  runs/edit-deny-probe-2026-12-15/harness/fakeapi.py.txt
```
A third, extended variant is `runs/probe-rerun-2-1-348-2026-12-15/harness/fakeapi-log.py.txt`.

### Carrying Cost: Low
The old copies are evidence of dated runs and should not change. In this repo's history the originals have one commit. Pointing the script at the 2026-12-15 folder would make a live tool depend on an archive, which is worse than 207 repeated lines.

The new cost is that `runs/` now holds live code among dated records, and the `.txt` ending keeps it out of the health check's lint.

### Fix Cost
- **Scope:** moving the live copies under `scripts/` touches the script, the tests and the docs
- **Effort:** hours; no logic change, but about 219 lines (with `hook.py.txt`) would then count against the size limit
- **Risk:** low
- **Incremental?** yes

### Urgency Triggers
- A second live script that needs the fake API.
- A Claude Code release that needs a protocol change in the fake API.
- A clean-up that archives old `runs/` folders.

### Recommendation
**Recommendation:** Carry intentionally

Treat this folder's copy as the living one. Its missing date already sets it apart. The next probe unit should use it, not copy it. Move it when a second live user appears.

---

## D6. 217 lines of Python in a shell heredoc

**Location:** `scripts/claude-version-reprobe.sh:45-261`
**Nature:** structural
**Cost of Deferral:** `+0 — inert` unless the program grows
**Severity:** Low · **Confidence:** High · **Legibility-target:** for-author

**Evidence:**
```
exec python3 -I /dev/fd/3 "$ROOT" "${1:-}" 3<<'PY' < /dev/null
```
My search for `<<'PY'` in `scripts/` and `hooks/` found this file only. Seven programs are plain `scripts/*.py` files, up to 689 lines.

### Carrying Cost: Low
Functions cannot be imported by a test, tracebacks name `/dev/fd/3`, and shell linting does not read the Python. The quoted heredoc is safe, and the 44 shell lines are mostly the header.

### Fix Cost
- **Scope:** script, tests, doc and the brief's file name
- **Effort:** hours; mostly a move
- **Risk:** low; signal behaviour needs the TERM test again
- **Incremental?** no

### Urgency Triggers
- The next feature added to the script, or a wish to unit-test the D1 function.

### Recommendation
**Recommendation:** Fix opportunistically

The brief fixed the name `scripts/claude-version-reprobe.sh`, and the size limit leaves no room now. When the script next grows, move the program to a `.py` file and keep the `.sh` as a thin entry.

---

## D7. The stub repeats the script's contract, and every test records first

**Location:** `test/scripts/claude-version-reprobe.bats:40-42`, `:60-61`, `:76`, `:97-107`
**Nature:** test design
**Cost of Deferral:** `+1 matching stub edit per change to the script's arguments or environment`
**Severity:** Low · **Confidence:** High · **Legibility-target:** for-author

**Evidence:** the 13-item argument list appears in both files, and `setup()` ends with
```
  "$SCRIPT" --record > /dev/null
```

### Carrying Cost: Low
The repeated list is deliberate: repo rules want a stub at least as strict as the tool. Three smaller costs remain:
- Each of the 8 tests pays for a recording run, and a bug in `--record` fails all 8 at once.
- One test loops over three modes and then adds a fourth, so the first failure hides the rest.
- The stub produces only `has been denied`. The other two phrases, 55 real rows, are checked only by a real run.

### Fix Cost
- **Scope:** localized
- **Effort:** hours; a fixed `expected.tsv` in `setup()` is about 6 lines, and splitting the loop about 10
- **Risk:** low
- **Incremental?** yes

### Urgency Triggers
- The first failure in this file that takes long to read, or a complaint about the fast suite's time.

### Recommendation
**Recommendation:** Fix opportunistically

If the D1 fix adds a case, let one existing mode answer with `denied by your permission`. It adds no test and covers the phrase behind 53 rows.

---

## D8. One row reads an undocumented variable and can hold back the whole answer

**Location:** `scripts/claude-version-reprobe.sh:168-172`, `:231-232`
**Nature:** dependency on an internal format, and coupling of unlike checks
**Cost of Deferral:** `+1 "could not run" per run from a session older than the installed version`
**Severity:** Low · **Confidence:** High on behaviour, Low on frequency · **Legibility-target:** for-orchestrator-synthesis

**Evidence:**
```
    if not sid or not os.environ.get("AI_AGENT", "").startswith("claude-code_%s_" % version.replace(".", "-")):
```
A missing `scratch-folder` row makes the run exit 2 even when the other 242 rows match.

### Carrying Cost: Low
This is the required fail-closed behaviour, and the watch line explains both causes. The cost falls on the main caller. A long `/loop /dev-cycle` session that is older than the installed version cannot get a match until a new session starts. `guides/devcontainer-setup.md:435` says a container without the autoupdater switch updates itself, so this can happen without an image build.

`_scratch_roots` is also a private function of the guard. The bats file computes the folder independently, so renaming that function fails a test.

### Fix Cost
- **Scope:** script, exit-code meaning, tests and watch line
- **Effort:** hours; about 10 lines for a separate outcome
- **Risk:** medium; a softer outcome for one row weakens "a probe that did not run is never a match"
- **Incremental?** yes

### Urgency Triggers
- Two version changes in a row whose first answer is exit 2 for this row alone.

### Recommendation
**Recommendation:** Defer and monitor

Leave the rule as it is. The doc already lists "a script that keeps exiting 2 for reasons of its own" as a sign of failure; count these cases under it.

---

## Triage Summary

| # | Debt Item | Carrying Cost | Cost of Deferral | Failure Cost | Fix Cost | Urgency | Recommendation |
|---|---|:---:|:---:|:---:|:---:|:---:|---|
| D1 | Dense verdict expression | Medium | +1 condition per case found | Med × Med | Hours, ~10 lines | Now: claims 1 and 2 | Fix now |
| D2 | `--record` hides differences | Medium | +1 unreviewed baseline per guard change recorded | Low × High | Hours, 1 sentence | Next guard change | Fix now |
| D7 | Stub and test design | Low | +1 stub edit per interface change | | Hours | None | Fix opportunistically |
| D6 | Python in a heredoc | Low | +0 (inert) | | Hours | Next growth | Fix opportunistically |
| D3 | Patterns on Claude Code's wording | Low | +1 edit per rewording | | Hours | A mass change to OTHER | Carry intentionally |
| D4 | Generator not in the repo | Low | +0 (inert) | | Hours, 1 sentence | More shipped calls | Carry intentionally |
| D5 | Copied fake API and driver | Low | +0 (inert); +1 copy per new unit | | Hours | A second live user | Carry intentionally |
| D8 | Scratch row holds back the answer | Low | +1 exit 2 per older session | | Hours | Two in a row | Defer and monitor |

### Recommended Order
1. **D1, with claims 1 and 2.** Extract the function first, then correct it. Take the one-word stub change from D7 here.
2. **D2, with claims 3 and 4.** They are in the same "For the dev cycle" section, so one text edit covers them, the D3 clause and the D4 sentence.
3. **At the script's next change:** D6 first, then the rest of D7, because a separate Python file makes direct tests possible.
4. **On trigger only:** D5 and D8.

Steps 1 and 2 add roughly 10 lines outside `docs/` and `runs/`, on top of the accepted 419. Neither meets the skill's threshold for a separate research-plan-implement pass.

## Goal-Alignment Note
- **Success criterion:** a markdown report, first line `Commit: c17bc193`, structured per the tech-debt-triage skill.
- **Answered:** eight items, each with carrying cost, deferral rate, fix cost, trigger and recommendation, then a ranking and an order. All five areas named in the task are covered.
- **Out of scope:** correctness of the fact-check's findings (used, not re-tested), security, performance and architecture verdicts; whether Claude Code offers a structured refusal signal.
- **Escalate:** D2 to the orchestrator, because the line at research doc `:116` will be followed at the next guard change; nothing for the owner.
