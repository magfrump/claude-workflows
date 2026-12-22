# Combined critic review — feat/git-exec-state-c2 at c0c5e0af (pass 2: API consistency, architecture, performance)

**Scope:** full branch `git diff e9e38cce..c0c5e0af`, focused on what c0c5e0af changed (the pass-1 fix commit) and on anything pass 1 missed. All files were read with `git show c0c5e0af:<path>`, and probes ran on a `git archive` copy.
**Date:** 2026-12-07
**Based on:** the pass-1 reports and rubric in `docs/reviews/*2026-12-07*git-exec-state-c2*` (fact-check report at a0585514). c0c5e0af's own changes have not been fact-checked. Where this review states runtime behaviour, it rests on the probes listed below.
**Not re-reported:** the pass-1 items A1 to A7 and C1 to C13. Also not re-reported, because they are already known and being fixed: `@` parts in C config paths and gitdir attrs, global relative hooksPath shadowing, relative remotes making new worktrees a change, and the stale comments (dev-cycle.sh:226-229, research line 54).

Probes (scratch: `/tmp/tmp.vyuElcJHiL/2026-12-07-git-exec-state-c2/api2/`):
- `probe1.sh`: a nested repo under a loop worktree's relative-hooksPath dir. The state is accepted, then a hook is planted in the nested repo. The probe ran at c0c5e0af and at a0585514, plus a main-checkout control.
- `probe2.sh`: a `set -u` death in the scan (`_snap_bytes` renamed), with `TMPDIR` pointed at an empty dir. It prints both modes' output and the leftover count.
- `bats-ges.txt`: `test/scripts/git-exec-state.bats` at c0c5e0af. All 8 tests pass; wall time 15 s.

---

## 1. API Consistency Review

**Scope:** section 7c's output contract, `--git-exec-baseline`'s answer lines, `ges_run`'s contract, and `GES_PERL`'s argv at c0c5e0af.
**Date:** 2026-12-07

### Baseline Conventions

- `dev-cycle.sh` modes print one answer line per argument on stdout and exit 0, because a refusal is an answer. Bad usage goes to stderr with exit 1. Every line starts with a lower-case outcome word that names what the caller should do. `check_answer` (`scripts/lib/dev-cycle-read.sh`) separates `keep`, `drop`, `done`, `open` and `unrecognized` because each one needs a different follow-up.
- Section 7c's outcomes are `no baseline:`, `unchanged:`, `changed:` and `**Git exec state was NOT checked** — WHY`. Every outcome except NOT checked ends with the hash line. Baseline mode's outcomes are `baseline written:`, `changed again:` and `refuse baseline: WHY`.
- The skill gives each outcome one follow-up (`skills/dev-cycle/SKILL.md:446-448`): `changed again` or no answer files a `you: fyi` entry, and `refuse baseline:` and NOT checked are agent work items.

### Name-Pattern Audit

c0c5e0af adds no new public names: no flags, functions, files or record types. The new surface is message text and one argv slot.

| New name / text | Category | Closest existing | Precedent path | Verdict |
|---|---|---|---|---|
| `refuse baseline: the state was NOT checked: the check stopped before it finished (exit N)` | output line | `refuse baseline: the state was NOT checked: $GES_WHY` | `scripts/lib/git-exec-state.sh:149` | Consistent: same prefix, and the death reads as one more NOT checked reason |
| `**Git exec state was NOT checked** — the check stopped before it finished (exit N)` | output line | `$GES_NC $GES_WHY` lines | `scripts/lib/git-exec-state.sh:97-113` | Consistent |
| `refuse baseline: Q-NNN is answered drop, which does not accept the state` | output line | `refuse baseline: Q-NNN is not marked ANSWERED …` | `scripts/lib/git-exec-state.sh:138` | Wording is consistent, but the outcome class is not (finding 2) |
| `GES_PERL WS CWS` (second argv) | perl argv | `scan_std_worktrees`' `cws="$GIT_EXIT_SCAN_CONTAINER_WS"` | `devcontainer-config/cc-exit-scan.sh:1155` | Consistent: same name and source as the scan |
| `(hidden)` placeholder in a NOT checked reason, against `#<16 hex>` in records | redaction token | `hn()` → `#` + 16 hex | `scripts/lib/git-exec-state.sh:39` | Minor (finding 4) |

### Findings

#### 1. A hook inside a nested repo under a loop worktree's relative-hooksPath dir is no longer a change (regression in c0c5e0af)

**Severity:** Inconsistent. This breaks section 7c's tested contract that each write git would act on is a change. It is security-shaped, so it should be weighed with the security critic.
**Location:** `scripts/lib/git-exec-state.sh:61` (`GES_PERL` drop predicate) and `:33-35` (header)
**Move:** 3 (consumer contract) and 7 (asymmetry)
**Confidence:** High (verified by probe)

The pass-1 predicate kept any record with a `/.git/` component under the worktree prefix: `index(substr(...), "/.git/") < 0`. The A3 fix replaced the predicate with `index("$f[2]/", "$w$rel/") == 0`, which drops the guard. Every `hook` or `hooksdir` record below `<worktree>/<rel>/` is now dropped, at any depth. That includes the hooks of an embedded repo at `<worktree>/.githooks/sub/.git/hooks/`, which git runs whenever it works in that repo. The worktree's hooksPath never runs them.

`probe1.sh` sets main `core.hooksPath .githooks`, a loop worktree `.worktrees/w` and a nested repo `.worktrees/w/.githooks/sub`. It accepts that state, then plants `sub/.git/hooks/pre-commit`. Results:
- c0c5e0af: `unchanged: every record outside the data-only keys matches the baseline.`, with the hash unchanged.
- a0585514: `+ hook …/.worktrees/w/.githooks/sub/.git/hooks/pre-commit  file 755 …`.
- Main-checkout control (`.githooks/sub`) at c0c5e0af: reported as a change.

So the same plant is a change in main and invisible in a loop worktree. The test case `in/sub/.git/hooks/pre-commit` covers the sibling shape and still passes. The header's wording ("hooks under its working tree's relative core.hooksPath go") describes the over-broad behaviour, not the research doc's intent ("the hooks under its working tree's relative `core.hooksPath` (`<worktree>/<value>`…)").

**Recommendation:** Match git's resolution exactly, since `_snap_hooks` lists only depth 1 below the real hooks dir. Drop a `hooksdir` record only when its path is `<w><rel>` (an optional trailing `/` allowed), and a `hook` record only when it matches `\A\Q<w><rel>\E/[^/]+\z`. Add the probe's shape (`git init -q .worktrees/in/.githooks/sub` with main's relative hooksPath, then a hook) as a change case in test 2.

#### 2. A `drop` answer is folded into `refuse baseline:`, which the skill treats as a tool fault and re-runs every cycle

**Severity:** Inconsistent
**Location:** `scripts/lib/git-exec-state.sh:137`; `skills/dev-cycle/SKILL.md:446-447` (unchanged in c0c5e0af)
**Move:** 4 (error consistency) and 3 (consumer contract)
**Confidence:** Medium. The repeat follows from the skill text. It was not run as a cycle.

Before c0c5e0af, every `refuse baseline:` line meant the mode could not do its job: no lib, no entry, no hash line, an unwritable path, or NOT checked. The skill maps that class to "an agent work item". The A4 fix adds an outcome of a different kind under the same prefix: the owner declined the state. That needs the state investigated or reverted, not the baseline mode fixed. `check_answer` itself keeps `drop` as its own outcome word. The skill was not updated. Its line 446 runs `--git-exec-baseline` whenever 7c says `changed` and an ANSWERED entry carries the hash, which stays true after a `drop`. So each iteration re-runs the mode, gets the same refusal, and files another work item. Nothing says what a declined state should lead to.

**Recommendation:** Either give the outcome its own first word (for example `declined: Q-NNN is answered drop; the state is not accepted`, listed in the header's outcomes), or keep the prefix and add a skill clause. The clause would say that a drop refusal is filed once as the work item "revert or explain the 7c change", and that `--git-exec-baseline` is not re-run for that entry. The research doc's residual list should name the chosen behaviour.

#### 3. The A3 test now covers only the `./x/` spelling of a relative hooksPath

**Severity:** Minor
**Location:** `test/scripts/git-exec-state.bats` test 3 (`git config core.hooksPath ./.githooks/`)
**Move:** 3 (test drift)
**Confidence:** High

Test 3 replaced `core.hooksPath .githooks` with `./.githooks/`. That exercises the `$v`/`$n` normalisation, but the plain form is the common one and no test now checks it. The plain form matters most because of finding 1's fix, which will rewrite the predicate.

**Recommendation:** Keep both spellings. Run test 3 twice, or add a second worktree whose acceptance uses the plain form.

#### 4. Two redaction spellings for the same thing: `#<hex>` in records, `(hidden)` in reasons, with different part boundaries

**Severity:** Informational (the no-precedent rule's floor was hit)
**Location:** `scripts/lib/git-exec-state.sh:63` (perl `s{[^/]*\@[^/]*}{hn($&)}ge`) and `:76` (sed `s#[^/ ]*@[^/ ]*#(hidden)#g`)

No existing precedent in `scripts/lib/*.sh`, `devcontainer-config/cc-exit-scan.sh` (searched for redaction placeholders: `hidden`, `redact`, `#` hashes).

The perl splits parts on `/` only. The sed splits on `/` and space, so a part `a b@c` is hashed whole in records, while only `b@c` is hidden in a reason. Neither leaks a credential in a normal URL. However, an owner comparing a NOT checked reason with a later `changed:` listing cannot match the two spellings of the same path.

**Recommendation:** None required. If touched, use one boundary rule for both, preferably `/` only, as in the records.

### What Looks Good

- The A1 death line reuses each mode's own prefix, so the one-line, exit-0 contract holds. `probe2.sh`: section mode printed `**Git exec state was NOT checked** — the check stopped before it finished (exit 1)`. Baseline mode printed `refuse baseline: the state was NOT checked: the check stopped before it finished (exit 1)`, rc=0.
- The C9 wording fix ("a symlink") is applied identically at both call sites in `dev-cycle.sh`.
- `GES_PERL` takes the container workspace from the scan's own `GIT_EXIT_SCAN_CONTAINER_WS`, the name `scan_std_worktrees` uses. If the variable disappears, `set -u` kills the subshell, and A1's line turns that into NOT checked.
- The `dev-cycle.bats` section list now includes 7c.

### Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---|---|---|---|
| 1 | Nested-repo hooks under a loop worktree's relative-hooksPath dir dropped (regression of the `/.git/` guard) | Inconsistent | `git-exec-state.sh:61` | High |
| 2 | `drop` folded into `refuse baseline:`; skill re-runs and re-files every cycle | Inconsistent | `git-exec-state.sh:137`, `SKILL.md:446-447` | Medium |
| 3 | A3 test covers only `./x/` hooksPath spelling | Minor | `git-exec-state.bats` test 3 | High |
| 4 | `#hex` vs `(hidden)` redaction with different part boundaries | Informational | `git-exec-state.sh:63,76` | High |

### Overall Assessment

c0c5e0af's message-level changes are consistent with the existing outcome vocabulary, and the A1 fix restores the one-line contract (verified). The two real issues are both side effects of the pass-1 fixes. First, narrowing the hook drop (A3) removed the old `/.git/` guard, so a class of plant the previous commit reported is now invisible. That is a regression in 7c's contract, a one-line fix in the predicate plus a test case. Second, the new `drop` refusal shares a prefix with tool faults, and the skill's follow-up loops on it. Both are fixable in place.

---

## 2. Architecture Review

**Scope:** `scripts/lib/git-exec-state.sh` (module and its edge into `devcontainer-config/`) and the `dev-cycle.sh` call sites, at c0c5e0af
**Date:** 2026-12-07
**User goal:** a pass-2 structural review of the C2 git-exec-state branch, focused on what the pass-1 fix commit c0c5e0af changed and on what pass 1 missed.
**Based on:** pass-1 architecture review and rubric; Trust Boundary Map of `docs/reviews/security-review-2026-12-07-git-exec-state-c2-p1.md` (Commit: `a0585514`). That security review predates this diff, so its boundaries may be stale.

### Dependency Map

The map is unchanged from pass 1: `dev-cycle.sh` → `lib/git-exec-state.sh` → (`lib/dev-cycle-read.sh` for answers; `devcontainer-config/cc-exit-scan.sh` + `cc-gitdir.sh`, sourced by physical path). c0c5e0af changes two edges:
- **Looser:** the literal `/workspace` became the scan's exported `GIT_EXIT_SCAN_CONTAINER_WS`, passed as argv.
- **Tighter:** the perl filter now parses `core.hookspath` C records and re-derives where the scan resolved them. It mirrors `_snap_config`/`_snap_entry_hooks` → `_snap_path "$val" "$wt"` → `_snap_hooks`, which lists the real (`pwd -P`) dir at depth 1. The lib has thus taken on a third copy of scan knowledge, after the record format and `scan_std_worktrees`' layout rule (A6).

`ges_run` now also controls the scan's temp placement through `TMPDIR`. That is environment coupling, but to a POSIX convention, not to scan internals.

### Findings

#### 1. The hook drop infers provenance from path shape, a new copy of the scan's hooksPath resolution not covered by A6's revisit trigger

**Severity:** Coupling
**Location:** `scripts/lib/git-exec-state.sh:43,61` (`@rel` and the drop); `devcontainer-config/cc-exit-scan.sh` `_snap_path`, `_snap_hooks`, `_snap_entry_hooks`
**Move:** 7 (coupling surface) and 3 (module boundary)
**Confidence:** High

The scan knows, while walking, that a `hook` record came from "worktree `<wt>`'s relative `core.hooksPath`" (`_snap_entry_hooks`). It does not emit that provenance, so `GES_PERL` reconstructs it from paths. To be correct, the reconstruction must track three scan details:
- the resolution base (`_snap_path` relative to the worktree);
- the real-path rewrite (`_snap_hooks` lists `pwd -P`, so a `..` or link spelling never matches and is reported; that direction is safe);
- the listing depth (`-maxdepth 1`).

The current predicate misses the third detail, which is exactly API finding 1's regression. It matches any depth, so nested-repo hooks below the dir are dropped. A6's revisit trigger names only "`_snap_file`'s attrs format or `scan_std_worktrees`". A change to `_snap_hooks`' depth, `_snap_path`'s `~`/relative rule, or `_snap_entry_hooks`' base would not prompt anyone to revisit this lib, and the failure mode is a silent drop, not NOT checked. This sits on `B1` (loop-writable checkout → `git_exec_snapshot + GES_PERL` → section 7c) from the security review cited above.

**Recommendation:** On this branch, make the predicate exact-depth (API finding 1). Extend A6's revisit trigger (rubric and research doc) to name `_snap_path`, `_snap_hooks` and `_snap_entry_hooks`. When the A5 host-tool edit happens, have the scan tag worktree-relative hook records (a distinct kind, or a W-linked marker), so the lib filters on provenance instead of re-deriving it.
**Security implication:** the recommendation narrows what `B1`'s filter drops (more records reach 7c). It moves no boundary crossing.

#### 2. `@rel` is pooled from every C record, not scoped to the config the worktree's hooks were resolved from

**Severity:** Minor
**Location:** `scripts/lib/git-exec-state.sh:43`
**Move:** 2 (responsibility) and 7
**Confidence:** Medium. This was traced, not probed. Its only material case is the already-known global-hooksPath item.

The C records' second field (the config file) is available, but `@rel` collects every relative `core.hookspath` from every config: main, includes, global, and local remotes' configs. It then applies each one to every standard worktree. Today, every rel that could matter either comes from main's config chain (correct) or is itself a reported C change. The known exception is global shadowing, which is not re-reported here. The pooling means the filter's correctness depends on an argument about where C records come from, which is invisible in the code.

**Recommendation:** None required beyond the known fix. If the predicate is rewritten for finding 1, filter `@rel` to C records whose config is the common dir's `config` or one of its includes, and say so in the header.

### What Looks Good

- Passing `GIT_EXIT_SCAN_CONTAINER_WS` as argv removes one hard-coded copy of scan knowledge (A6 part). An unknown record type still dies (fail closed).
- `ges_run` now owns the whole failure contract for both modes in one place: the subshell, the temp root, and the death line. The call sites stay one line each, and the module boundary is the single place where H2's "NOT checked" is guaranteed.
- The `drop` refusal stays inside `ges_baseline`'s existing `check_answer` case. No new dependency on the reader lib was added.

### Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---|---|---|---|
| 1 | Hook-drop provenance re-derived from paths; third copy of scan knowledge outside A6's trigger (and the source of API finding 1) | Coupling | `git-exec-state.sh:43,61` | High |
| 2 | `@rel` pooled from all configs, not scoped to main's chain | Minor | `git-exec-state.sh:43` | Medium |

### Overall Assessment

c0c5e0af improves the structure in two places: the argv workspace, and `ges_run` as the single failure boundary. In one place it adds coupling, by re-deriving the scan's hooksPath resolution inside `GES_PERL`. That copy already disagrees with the scan on depth, which is how API finding 1's regression arose. No structural red. The most important concern is to make the copy exact and add it to A6's revisit trigger now. The real decoupling (the scan emitting provenance) belongs with the deferred A5 host-tool edit.

---

## 3. Performance Review

**Scope:** c0c5e0af's changes to `GES_PERL`, `ges_snapshot` and `ges_run`, plus the added bats cases
**Date:** 2026-12-07
**Based on:** pass-1 performance review and fact-check report (a0585514). c0c5e0af itself was not fact-checked; the runtime claims below cite `probe2.sh` and `bats-ges.txt`.

### Data Flow and Hot Paths

Section 7c runs once per dev-cycle iteration, and baseline mode once per answered entry. Both are cold paths per the hot-path gate: a CLI digest, not a request handler. The scan's whole-tree walk dominates the cost (pass-1 C5, deferred). c0c5e0af adds three things to `GES_PERL`'s single pass:
- one pass over the C records to build `@rel` (at most 2 entries per relative `core.hookspath` value);
- a per-F-record `grep` over `@wt × @rel`, which replaces the old `@wt` grep;
- one `s///ge` per F record.

At the pass-1 sizes (about 606 records, about 11 worktree candidates, `@rel` ≤ 2), that is on the order of 10⁴ string compares, in one perl process. `ges_run` adds one `export`.

### Findings

No findings.

### Endorsements

- `ges_run`'s `export TMPDIR="$d"` leaves no scan temp dir after a `set -u` death. `probe2.sh` set `TMPDIR` to an empty dir and ran both modes with `_snap_bytes` renamed. Both printed their death line, and 0 entries remained. This closes pass-1 C6 for the death path. [unverified — submitted as claim: probe-observed (`probe2.sh`), not a fact-check verdict]
- The new drop predicate costs O(F × W × R) with R ≤ 2 per relative hooksPath value. That is linear in records for a fixed config, with no quadratic term. [read: scripts/lib/git-exec-state.sh:43,59-63]
- The test-suite cost of c0c5e0af's added cases (two change cases, one copied-image death run) is small: `test/scripts/git-exec-state.bats` ran 8/8 in 15 s wall on this host. Pass 1 recorded 33 s under different load, so the two figures are not comparable as a delta. [unverified — submitted as claim: `bats-ges.txt`, one run]

### Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---|---|---|---|
| — | No findings | — | — | — |

### Overall Assessment

c0c5e0af adds only constant- and linear-cost work to a cold path that runs once per iteration, and it closes the temp-dir leak on the death path, which the probe observed. The performance posture is unchanged from pass 1: the uncapped whole-tree walk (C5, deferred with a 60 s / hang trigger) remains the only material cost, and nothing in this commit moves it.

---

## Cross-critic summary (for the rubric)

| Critic | # | Finding | Severity | Suggested tier |
|---|---|---|---|---|
| API | 1 | `/.git/` guard lost: nested-repo hooks under a loop worktree's relative-hooksPath dir invisible (probe-verified regression vs a0585514) | Inconsistent (security-shaped) | 🟡 (fix in place: exact-depth predicate + test case) |
| API | 2 | `drop` refusal shares the tool-fault prefix; skill re-runs/re-files each cycle | Inconsistent | 🟡 |
| Architecture | 1 | Hook-drop provenance re-derived from paths; A6 trigger misses `_snap_path`/`_snap_hooks`/`_snap_entry_hooks` | Coupling | 🟡 |
| API | 3 | Test 3 covers only the `./x/` spelling | Minor | 🟢 |
| Architecture | 2 | `@rel` pooled across all configs | Minor | 🟢 |
| API | 4 | `#hex` vs `(hidden)` redaction boundaries | Informational | 🟢 |
| Performance | — | No findings | — | — |
