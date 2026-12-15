Commit: f076bc36

# Tech-debt triage: research/probe-rerun-2-1-348 (review loop pass 1)

Scope: `git diff refs/heads/main...HEAD` in `/workspace/.worktrees/wt-2026-12-15-probe-rerun-2-1-348` (41 files, +4094). This is an advisory critic. The question is re-runnability debt: what the next person pays to re-run these probes when Claude Code moves past 2.1.348, and whether the research doc says so plainly enough.

I read all of these in full: the research doc, `harness/run-all.sh.txt`, every file under `tools/`, and the `fakeapi-log.py.txt` diff against `runs/edit-deny-probe-2026-12-15/harness/fakeapi.py.txt`. I also checked `results/retest/run-all-vs-appendix-a.diff.txt`, `results/edit-deny/compare-vs-2.1.347.txt`, the watch Q-476 in `docs/working/watching.md:314-321`, and the Edit-deny doc's re-run notes (`docs/working/research-2026-12-15-edit-deny-untested-cases.md:68, :185, :197`). I ran nothing: no `claude` binary and no network.

Path shorthand: `R/` is `runs/probe-rerun-2-1-348-2026-12-15/`, and `doc` is `docs/working/research-2026-12-15-probe-rerun-2-1-348.md`.

## Context

The branch is research only. The scripts are stored with a `.txt` suffix as a record of what ran, and nothing calls them. Constraint S6 (a script needs a call site) is why the earlier re-test kept its harness in a doc appendix rather than in `scripts/` (`docs/working/research-2026-12-15-permission-premises-retest.md:65`). Most debt here is therefore inert between version bumps. It costs something once per bump, when someone re-runs the probes. So "per version bump" is the natural unit for cost of deferral below.

---

## Tech Debt Triage: D1. There is no record of how the scripts were invoked or assembled

**Location:** `doc:33-38`, `doc:129`; `R/tools/rerun-retest.sh.txt:4`, `R/tools/cr-fake.sh.txt:7`, `R/tools/cr-registry.sh.txt:7`, `R/tools/modgap-deny-fake.sh.txt:8`, `R/tools/assemble.sh.txt`
**Nature:** documentation / reproducibility
**Cost of Deferral:** `+1 reconstruction of the run order per version bump`, and it gets harder as this session's memory of the order fades
**Severity:** Medium · **Confidence:** high · **Legibility-target:** the next re-runner (an agent at the next version bump)

**Evidence:** `doc:129`: "each probe is now one script under `runs/probe-rerun-2-1-348-2026-12-15/tools/` (fix the `BASE=` line first)". In fact the re-test takes three steps, and the doc records none of the arguments:
1. `tools/extract.py` rebuilds Appendix A and Appendix B from the re-test doc ("usage: extract.py DOC HARNESS_DIR CORPUS_DIR").
2. The seven stored `harness/*.txt` files are laid over that output with the suffix dropped. These are `run-all.sh` plus the six p8 inputs, per `assemble.sh.txt:19-22`.
3. `rerun-retest.sh` runs last ("usage: rerun-retest.sh SRC_HARNESS SRC_CORPUS CHECKOUT RESULTS_DIR").

The other stand-ins need the same kind of setup:
- `cr-fake.sh` needs a directory holding `fakeapi-log.py` with its suffix dropped ("usage: cr-fake.sh HARNESS_DIR CRFAKE_DIR RESULTS_FILE"). Its `H` (HARNESS_DIR) is computed at `:10` and never used.
- `cr-registry.sh` and `modgap-deny-fake.sh` each need a HARNESS_DIR holding `fakeapi.py` (and, for the second, `driver.py`), which only steps 1 and 2 produce.

The doc's Method describes this in prose (`doc:35`, "tools/extract.py rebuilt Appendix A …"), but it gives no command sequence. The mod-gap doc had the same gap in its scripts, and that gap is why this branch had to rebuild them (D5).

### Carrying Cost: Medium
Every script carries a `usage:` line, so each step can be worked out. The overlay step and the directory each fake-API copy must sit in can't be: you have to read `assemble.sh` backwards. The doc's "one script" line makes a re-run look cheaper than it is.

### Fix Cost
- **Scope:** localized (one doc section)
- **Effort:** about 15 minutes, while the author still has the commands
- **Risk:** low. It is a doc edit, and no stored script changes.
- **Incremental?** yes

### Urgency Triggers
- The next Claude Code version bump. Once this session's context is gone, the knowledge has to be rebuilt from the scripts.

### Recommendation

**Recommendation:** Fix now

This is a trivial single-file doc fix: a "Commands run" block of about 10 lines, plus a change to `doc:129` saying the re-test needs extract, then overlay, then run. Nothing records the run order, and it is cheapest to write down now. The mod-gap precedent (scripts never recorded, so they had to be rebuilt) is exactly this debt one version later.

---

## Tech Debt Triage: D2. No watch fires at the next version bump

**Location:** `doc:125-126`; `docs/working/watching.md:314-316` (Q-476, `Status: ANSWERED`)
**Nature:** process / trigger
**Cost of Deferral:** `+0 until the next bump, then every result here goes unverified with nothing to say so`
**Severity:** Medium · **Confidence:** medium (the dev cycle may file a successor watch on its own; I found no instruction that it will) · **Legibility-target:** the dev cycle, the step that closes Q-476's item

**Evidence:**
- `doc:125`: "This re-run item (`:57`) can close."
- `doc:126`: "The item can become a watch on the version."

That second line names a watch only for the `ask`-vs-deny roadmap item. Q-476's condition was "a Claude Code version in the container other than 2.1.347" (`watching.md:321`), and it is now met and answered. The results now rest on 2.1.348: R14/R15, M7, and the items `doc:125` lists. The doc doesn't ask for a successor watch ("moves past 2.1.348"), and the branch can't file one, because it is research only.

### Carrying Cost: Medium
The container installs `latest` (Q-455 [3], quoted at `watching.md:321`). Without a successor watch, the next bump passes silently, and the four roadmap items keep resting on a version nobody re-checked. The probes make that check cheap, but only if something triggers it.

### Fix Cost
- **Scope:** localized: one bullet in `doc`'s "For the dev cycle" section, which the dev cycle then acts on
- **Effort:** minutes
- **Risk:** low
- **Incremental?** yes

### Urgency Triggers
- The next in-container Claude Code update. Its timing is unknown, and 2.1.347 to 2.1.348 took about a day.

### Recommendation

**Recommendation:** Fix now

Add one "For the dev cycle" bullet: "file a successor to Q-476 for 'moves past 2.1.348', whose Read line names this doc's `tools/`." The edit is trivial, and it decides whether any of the other debt is ever paid. The Edit-deny doc made the same kind of hand-off request for Q-476 at its `:185`.

---

## Tech Debt Triage: D3. Hard-coded `BASE=` paths to a dead session scratchpad

**Location:**
- `R/tools/rerun-retest.sh.txt:7`
- `R/tools/rerun-editdeny.sh.txt:8`
- `R/tools/modgap-load.sh.txt:15`
- `R/tools/modgap-deny-fake.sh.txt:12`
- `R/tools/cr-registry.sh.txt:12`
- `R/tools/cr-fake.sh.txt:12`
- the doc's own wording, at `doc:33` and `doc:129`

**Nature:** portability
**Cost of Deferral:** `+0 — inert`. It costs one edit per script per re-run, and that cost does not grow.
**Severity:** Low · **Confidence:** high · **Legibility-target:** the next re-runner

**Evidence:** `BASE=/tmp/claude-1000/s/019119643728/scratchpad/2026-12-15-probe-rerun-2-1-348/tmp`, the same line in all six scripts.
- Four of them run `mkdir -p -- "$BASE"`. `cr-registry.sh` and `cr-fake.sh` don't, so they stop at `mktemp -d "$BASE/…" || exit 1`. That failure is safe and loud.
- `doc:33` says "Each one hard-codes this run's scratch path on its `BASE=` line". The fact-check marked this mostly accurate: it is true of the six probe scripts but not of the five helpers (`assemble.sh`, `compare-editdeny.sh`, `extract.py`, `modgap-guard.py`, `normalize.py`).

### Carrying Cost: Low
Every script fails closed (`|| exit 1`) when BASE is wrong, so a stale path can't send a probe into the wrong directory. A re-runner pays six one-line edits. The doc tells them to make the edit, and only the "each one" wording is loose.

### Fix Cost
- **Scope:** localized. It is six lines, but editing a stored script breaks its "as they ran" status (`doc:33`).
- **Effort:** minutes
- **Risk:** low. The one cost is to provenance: the stored files would no longer be byte-for-byte what ran.
- **Incremental?** yes

### Urgency Triggers
- None. It turns into D1 if the re-runner doesn't also know which script takes which arguments.

### Recommendation

**Recommendation:** Carry intentionally

Keep the scripts as they ran. Change "Each one" at `doc:33` and `doc:129` to "each of the six probe scripts (`rerun-*`, `modgap-load`, `modgap-deny-fake`, `cr-*`)". At the next re-run, the re-runner can make BASE an environment parameter in the new copies.

---

## Tech Debt Triage: D4. The version mask in `normalize.py` names 2.1.347 and 2.1.348 only

**Location:** `R/tools/normalize.py.txt:16`, used by `R/tools/compare-editdeny.sh.txt:14-15`
**Nature:** brittle comparison
**Cost of Deferral:** `+32 false difference lines per version bump`. The Edit-deny results hold 30 version lines in `check.txt` and 2 in `run-all.txt`.
**Severity:** Low · **Confidence:** high · **Legibility-target:** the next re-runner

**Evidence:** `line = re.sub(r"2\.1\.34[78]", "VER", line)`. On 2.1.349, `compare-editdeny.sh` would report every version-bearing line as a full-width difference. That is the noise this tool exists to remove (`doc:118`).

### Carrying Cost: Low
The noise is easy to recognise, and it does not hide a real difference, but it weakens the "mechanical diff" claim at `doc:129`. The baseline path is also fixed to the 2.1.347 results (`compare-editdeny.sh.txt:11`). That is fine while 2.1.347 and 2.1.348 match.

### Fix Cost
- **Scope:** localized (one regex, `2\.\d+\.\d+`, in the next run's copy)
- **Effort:** minutes
- **Risk:** low
- **Incremental?** yes

### Urgency Triggers
- The next re-run.

### Recommendation

**Recommendation:** Fix opportunistically

Change it in the next run's working copy. Optionally, one clause at `doc:129` would warn the re-runner: "widen `normalize.py`'s version regex".

---

## Tech Debt Triage: D5. The re-test is still checked by a person, with no expected-verdict file

**Location:** `doc:129`; `R/results/retest/run-all.txt` (178 lines); the Edit-deny doc's `:68` and `:197`
**Nature:** testing (no failing check)
**Cost of Deferral:** `+1 manual read of about 180 lines against 15 table rows per version bump`. The cost is flat per bump.
**Severity:** Low · **Confidence:** high · **Legibility-target:** the dev cycle (whether to promote it) and the next re-runner

**Evidence:** `doc:129`: "The re-test still needs a person to read its output against the doc (no expected-verdict file exists). That is the same gap the Edit-deny doc names for its own `run-all.sh`."

The doc states the debt clearly. It leaves out one thing that lowers the cost. This branch stores the first verbatim `run-all.txt` for the re-test harness. I found no `== p0-canary` output block in the re-test doc. Next time, the re-test can be diffed mechanically against `R/results/retest/run-all.txt` the way `compare-editdeny.sh` diffs the Edit-deny output, minus the P8 block, which is new here. The corpus has a mechanical comparison already: `compare.out` gives the five counts.

### Carrying Cost: Low
Every probe row held, and the corpus is already compared by count. A careless reader could miss a single changed verdict. That would be a missed regression in a permission premise, a failure mode the re-run exists to catch.

### Fix Cost
- **Scope:** localized for "diff against the stored output", using the existing `normalize.py` pattern. A real expected-verdict check that fails would also need a call site (constraint S6), plus the H1 caveat the Edit-deny doc's `:197` raises.
- **Effort:** hours for the diff; days for a check that fails, with a call site
- **Risk:** low
- **Incremental?** yes

### Urgency Triggers
- A re-run in which some verdict changes.
- The auto-approve narrowing item landing and changing the real-hook columns. The expected output then moves for a legitimate reason, and a person has to tell that change from a regression.

### Recommendation

**Recommendation:** Defer and monitor

Revisit when the auto-approve narrowing item (`docs/roadmap.md:45`) lands, or at the next re-run, whichever comes first. One clause at `doc:129` ("`results/retest/run-all.txt` is now a baseline for a mechanical diff") would turn most of the manual read into a diff for free.

---

## Tech Debt Triage: D6. The fake API and `run-all.sh` now exist in several copies

**Location:**
- the re-test doc's Appendix A (the source `extract.py` reads)
- `runs/edit-deny-probe-2026-12-15/harness/fakeapi.py.txt` and `run-all.sh.txt`
- `R/harness/fakeapi-log.py.txt` (162 lines; the Edit-deny copy plus 26 lines at `:96-121`)
- `R/harness/run-all.sh.txt` (Appendix A plus P8)

**Nature:** duplication
**Cost of Deferral:** `+1 copy per re-run that adds a probe`
**Severity:** Low · **Confidence:** high · **Legibility-target:** the next re-runner

**Evidence:** `fakeapi-log.py.txt:96-97`: "# Added for the 2.1.348 which-code-review stand-in: record which / # code-review prompt reached the "model", by markers only one carries."

`doc:35`: "Its `fakeapi.py` and `driver.py` match the Edit-deny harness's copies."

The branch also diverges from what the watch asked: Q-476's Read line said the Edit-deny harness "is extended in place for the re-run" (`watching.md:320`). P8 went into the re-test harness instead, and the Edit-deny `run-all.sh` was left unchanged (`doc:36`).

### Carrying Cost: Low
The copies match today. The doc asserts the match, and `run-all-vs-appendix-a.diff.txt` records the one change. The cost is the drift risk if someone fixes a fake-API bug in one copy. The re-test and the Edit-deny harness both share `driver.py`'s orphan paths (Edit-deny doc `:68`), and one fix would now have to reach three places.

### Fix Cost
- **Scope:** cross-cutting. It means one shared harness, which needs a home. Under S6 that means a call site, and that decision belongs to the dev cycle.
- **Effort:** days, including the call-site decision
- **Risk:** medium. Consolidating changes the "as it ran" provenance of three stored records.
- **Incremental?** no

### Urgency Triggers
- A fix to `fakeapi.py` or `driver.py`, such as the orphan-process paths.
- A fourth re-run that adds yet another probe.

### Recommendation

**Recommendation:** Carry intentionally

The copies are provenance records, and the re-test doc's S6 reasoning still holds. Revisit if the fake API or the driver gets a bug fix. One line in "For the dev cycle" would help the next run: "the three copies are Appendix A, the Edit-deny harness and `fakeapi-log.py`; a fake-API fix goes to all three."

---

## Tech Debt Triage: D7. Rebuilt mod-gap scripts, with environment inheritance in the version reads

**Location:** `doc:37`, `doc:109`; `R/tools/modgap-load.sh.txt:39`; `R/harness/run-all.sh.txt:6, :47`
**Nature:** reproducibility / provenance
**Cost of Deferral:** `+0 — inert`. Committing the rebuilt scripts paid down the original debt (scripts never committed).
**Severity:** Low · **Confidence:** high · **Legibility-target:** a reader comparing the M rows

**Evidence:**
- `doc:37`: "the doc's probe scripts were never committed, so they were rebuilt from its Method, its 'Commands run' and its host paste."
- `modgap-load.sh.txt:39`: `echo "claude --version (in $W): $(cd "$W" && HOME="$W" timeout 30 claude --version)"`. It doesn't use `env -i`, so it inherits the caller's `CLAUDE_CONFIG_DIR`, as the fact-check found.
- `run-all.sh.txt:6` and `:47` run a bare `claude --version`, which relies on `rerun-retest.sh.txt:12` exporting `HOME` and `CLAUDE_CONFIG_DIR`.

### Carrying Cost: Low
These affect only the version-string reads, not any probe verdict. `doc:33` ("`HOME` and `CLAUDE_CONFIG_DIR` were inside it") is slightly broader than `modgap-load.sh:39` supports. The M3, M4 and M9 "Held" verdicts compare rebuilt probes with the original's results, and `doc:37` says so. From here on, the rebuilt scripts are the reference.

### Fix Cost
- **Scope:** localized: a phrase in `doc:33`
- **Effort:** minutes
- **Risk:** low
- **Incremental?** yes

### Urgency Triggers
- None identified.

### Recommendation

**Recommendation:** Carry intentionally

The structural debt is already paid, because the scripts are committed now. If the author is editing `doc:33` for D3 anyway, they can also narrow the `CLAUDE_CONFIG_DIR` sentence to "every probe session". That is optional.

---

## Triage Summary

| # | Debt Item | Severity | Carrying Cost | Cost of Deferral | Failure Cost | Fix Cost | Urgency | Recommendation |
|---|-----------|:---:|:---:|:---:|:---:|:---:|:---:|---|
| D1 | No record of how the scripts were invoked or assembled (`doc:129`, `doc:33-38`) | Medium | Medium | +1 reconstruction per bump | | Minutes (doc) | Next bump | Fix now |
| D2 | No successor watch after Q-476 (`doc:125-126`) | Medium | Medium | +0 until the bump, then silent staleness | Med × Med: roadmap items rest on an unchecked version | Minutes (doc) | Next bump | Fix now |
| D3 | Hard-coded `BASE=` in six scripts (`tools/*:7-15`; `doc:33`, `:129` wording) | Low | Low | +0 (inert) | | Minutes | None | Carry intentionally |
| D4 | `normalize.py` masks only 2.1.347 and 2.1.348 (`normalize.py.txt:16`) | Low | Low | +32 false difference lines per bump | | Minutes | Next re-run | Fix opportunistically |
| D5 | Re-test checked by a person; no expected-verdict file (`doc:129`) | Low | Low | +1 manual read per bump | | Hours to days | Auto-approve narrowing lands | Defer and monitor |
| D6 | Three copies each of the fake API and `run-all.sh` (`fakeapi-log.py.txt:96-121`) | Low | Low | +1 copy per re-run that adds a probe | | Days | A fake-API or driver fix | Carry intentionally |
| D7 | Rebuilt mod-gap scripts; version reads inherit the environment (`modgap-load.sh.txt:39`) | Low | Low | +0 (inert) | | Minutes | None | Carry intentionally |

D2's failure cost is filled in because the four roadmap items on permission and guard work, which sit on a security path, rest on these results. The others are ergonomic, so that column is left blank.

### Recommended Order
D1 and D2 together, as one doc-only edit to the research doc. The same pass can tighten the `doc:33` and `doc:129` wording for D3 and D7 and add the one-clause notes for D4, D5 and D6. All of that fits in a single small commit, changes no stored script, and keeps the "as they ran" record intact. D4's regex fix belongs to the next re-run's working copy. D5 and D6 wait for their triggers.

### Does the doc state the debt clearly enough for the next version bump?
Partly.
- The `BASE=` edit and the person-read gap are stated (`doc:33`, `:129`).
- The doc understates the work by calling each probe "one script". The extract, overlay and arguments sequence is missing (D1).
- It does not ask for the trigger that would start the next re-run (D2).
- It doesn't mention that its own stored outputs are now baselines for a mechanical diff (D5).

None of this blocks a merge. D1 and D2 are cheap now and expensive later.

## Goal-Alignment Note
Success criterion, restated verbatim: "a markdown report saved to /workspace/.worktrees/wt-2026-12-15-probe-rerun-2-1-348/docs/reviews/tech-debt-triage-review-2026-12-15-probe-rerun-2-1-348.md, structured per the tech-debt-triage skill, with `Commit: f076bc36` at the top."
