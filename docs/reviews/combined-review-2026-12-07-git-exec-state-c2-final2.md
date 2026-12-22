# Combined critic review: feat/git-exec-state-c2 at 88bd68ab (API consistency, architecture, performance)

**Scope:** full branch `e9e38cce..88bd68ab`, focused on c311217d and 88bd68ab (`scripts/lib/git-exec-state.sh` GES_PERL and `ges_snapshot`, `test/scripts/git-exec-state.bats`, `scripts/dev-cycle.sh` comments). Rows already dispositioned in `docs/reviews/code-review-rubric-2026-12-07-feat-git-exec-state-c2.md` (A4/A12, A5, A6 and its trigger, A7, C5, C7, C11-C13, C15, C17) are not re-reported.
**Date:** 2026-12-07
**Based on:** the pass-2 fact-check reports (`code-fact-check-report-2026-12-07-git-exec-state-c2-final-r1.md` to `-r3.md`, at c0c5e0af) and the rubric. Probes ran on `git archive 88bd68ab` under `/tmp/tmp.vyuElcJHiL/2026-12-07-git-exec-state-c2/api3/` (probe scripts in `probes/*.txt`).

> ⚠️ **No code fact-check report covers c311217d or 88bd68ab.** The claims those two commits make, in their messages and comments, were checked here by reading the code and running probes. No separate fact-check pass verified them.

---

## 1. API Consistency Review

### Baseline Conventions

- The 7c output contract is unchanged since pass 2: `unchanged:` / `changed:` / `no baseline:` / `$GES_NC <why>`, then `Git exec state hash: <64 hex>`. Baseline mode prints one line and exits 0 (`baseline written:` / `changed again:` / `refuse baseline:`).
- Redaction convention: in records, a value, a URL-like key part, a link target, or a path part holding an `@` becomes `#` plus 16 hex. In a NOT checked reason, an `@` part becomes `(hidden)`. c311217d and 88bd68ab both state the boundary rule. The c311217d header says "any path part with an @". The 88bd68ab message says reasons now follow "the same /-segment rule as the records".
- The filter contract (lib header lines 33-35): a standard loop worktree's records go, and so do hooks under "its working tree's relative core.hooksPath (main's)". Every hook main runs stays visible.

### Name-Pattern Audit

c311217d and 88bd68ab add no new public name: no flag, function, output prefix, or file. The new identifiers (`@hp`, `@lp`, `@rr`) are perl locals inside `GES_PERL`. Earlier passes audited the branch's public names (`--git-exec-baseline`, `cw-git-exec-state`, the `ges_*` functions, the output lines). The only surface change is wording:

| New name / text | Category | Closest existing | Precedent path | Verdict |
|---|---|---|---|---|
| `no baseline: … outside the core keys git init writes and the data-only keys (values hashed):` | output line | the earlier `… outside git's defaults …`; `GES_DEFAULTS` | `scripts/lib/git-exec-state.sh:89,99` | Consistent: now names what `GES_DEFAULTS` actually filters |
| `--git-exec-baseline … once Q-NNN is ANSWERED, not drop, …` (header) | CLI doc | `ges_baseline`'s `drop` case | `scripts/dev-cycle.sh:91`, `git-exec-state.sh:133` | Consistent with the code |

### Findings

#### 1. The record `@` rule now stops at a space: part of a userinfo leaks, a regression from c0c5e0af, and it is not "the same rule" as the reasons

**Severity:** Inconsistent (security-shaped)
**Location:** `scripts/lib/git-exec-state.sh:66` (records), `:72` (reasons)
**Move:** 7 (asymmetry), 3 (consumer contract: "values hashed")
**Confidence:** High (probe-verified)

c311217d moved the `@` redaction from field 3 only (`s{[^/]*\@[^/]*}`) to the whole joined line, written as `s{[^/\t ]*\@[^/\t ]*}`. The scan writes paths with `printf %q`, so a space in a path part is printed as `\ `, and the new rule starts its match after that space. Probe `probes/p2-space.txt` used `remote.origin.url 'x/u:SEKRIT pw@h/r'` with a bare repo at that path. Section 7c printed `…/repo/x/u:SEKRIT\ #e61491cad083a212/r  dir 755` six times, and the written baseline held `SEKRIT` on 9 lines. On the same record, c0c5e0af's rule hashes the whole part: `perl` check, `/r/x/H/r` against `/r/x/u:SEKRIT\ H/r`. Meanwhile, 88bd68ab changed the reasons to `[^/]*@[^/]*`, which does not stop at spaces. Its message says this is "the same /-segment rule as the records", and rubric C14 is closed on that basis. In fact the two rules differ, and the one that leaks is the rule on the records, which go into the baseline and into committed fyi entries. Likelihood is low: a literal space in userinfo is unusual because URLs percent-encode it. But a password with a space is exactly the low-entropy case A7 worries about.

**Recommendation:** Use `s{[^/\t]*\@[^/\t]*}{hn($&)}ge`. Excluding the space buys nothing, because every key or value that could hold an `@` is already hashed before the join. Add a space to the secrets test's path (`'x/u:SECRET1 x@h/r'`), and reopen C14 or reword its note.

#### 2. "main's" hooksPath sees only values written directly in `.git/config`: a value main reads through an include brings back A9

**Severity:** Inconsistent (filter contract; security-shaped)
**Location:** `scripts/lib/git-exec-state.sh:41-42` (`@lp = grep { $_->[1] eq "$ws/.git/config" } @hp; @hp = @lp if @lp`)
**Move:** 3 (consumer contract: the lib header's "(main's)" and A9's "Fixed")
**Confidence:** High (probe-verified)

`_snap_config` records each included file's keys with that file's own path in field 2 (`scan.sh` `_snap_config`, include branch). So when main sets `core.hooksPath` only through `include.path`, `includeIf.*.path` or `config.worktree`, `@lp` is empty and the code falls back to pooling every config. A relative global value then shadows main's absolute one, which is the case A9 fixed. Probe `probes/p1-include.txt` ran two variants. In both, git's effective `core.hooksPath` was the absolute `…/.worktrees/in/h`, the global config had `core.hooksPath h`, the baseline was accepted, and then `echo pwned` was appended to `.worktrees/in/h/pre-commit`. With the value set directly, the result was `changed: ~ hook …/.worktrees/in/h/pre-commit`. With the same value set through `include.path = hp.cfg`, the result was `unchanged:`. The same gap holds when `.git/config` sets a relative value and a later include overrides it with an absolute one: `@lp` holds only the relative value, which git does not use. The test only covers the direct spelling (`in/h/pre-commit` case).

**Recommendation:** Build `@lp` from main's config and the targets reached from it through `include.path` and `includeif.*.path`. The raw C records hold those values before hashing, so `GES_PERL` can follow them. Alternatively, fail closed: drop no hooks when an `include`-kind or `config.worktree` record names a `core.hookspath` that `@lp` does not hold. Add an include variant of the `in/h` case.

#### 3. The new local-remote drop compares a raw config value with a `%q`-quoted record path

**Severity:** Minor
**Location:** `scripts/lib/git-exec-state.sh:43,59`
**Move:** 7 (asymmetry)
**Confidence:** High (seen in probe p2)

`@rr` holds the raw value (`x/u:SEKRIT pw@h/r`), but field 3 of a record is `printf %q` output (`…\ …`). Any local-path remote whose value `%q` escapes therefore keeps reading as `+ remote <worktree>/…  missing` in every new loop worktree. Probe p2 printed this for `.worktrees/in/x/…`. This is A10's noise for those spellings. The direct-match gate in `@lp` has the same shape. It is harmless today only because `/workspace` needs no quoting. Failing that way adds noise rather than hiding anything.

**Recommendation:** Compare against the quoted form, either by quoting in perl the way bash's `%q` does for the safe subset or by skipping the drop when the value is not plain bytes, as the candidate regex already does. Otherwise, document the spelling limit beside A10.

### What Looks Good

- c311217d's `@lp` scoping fixes the direct A9 case, including when run through a symlinked path. Probe `probes/p4-symlink.txt` showed that `rev-parse --git-common-dir` returns the physical path, so the string match still holds.
- 88bd68ab's drop is exact-depth: a `hooksdir` matches `\A<w><rel>/*\z` and a `hook` matches `\A<w><rel>/+[^/]+\z`. This matches what `_snap_hooks` lists (the dir, then `find -mindepth 1 -maxdepth 1` on its physical path). The `in/sub` change case pins it.
- The header, the default-branch comment and the first-run line now match the code: `drop` refuses, `--git-exec-baseline` is named, and the `GES_DEFAULTS` wording is right.

### Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---|---|---|---|
| 1 | Record `@` rule stops at a space: userinfo prefix leaks to section 7c and the baseline (regression from c0c5e0af); the claimed "same rule" as reasons is false | Inconsistent | `git-exec-state.sh:66,72` | High |
| 2 | A hooksPath main reads through an include falls back to the pooled list, so A9 comes back | Inconsistent | `git-exec-state.sh:41-42` | High |
| 3 | `@rr` / `@lp` compare raw values against `%q` paths | Minor | `git-exec-state.sh:41,43,59` | High |

### Overall Assessment

The output surface is stable and consistent. Both new problems sit in the filter's implied contract: "values hashed" and "hooks main runs stay visible". Each is fixable in place with a small change and one test case. Finding 1 should land first: it is a regression in the commit that claimed to unify the rule, and it touches the committed baseline.

---

## 2. Architecture Review

**Scope:** same. In scope: the commits change `GES_PERL`'s rules for what the scan's records mean, which is a data contract between `devcontainer-config/cc-exit-scan.sh` (a host tool) and `scripts/lib/`.

### Dependency Map

`scripts/dev-cycle.sh` → `scripts/lib/git-exec-state.sh` → (sourced) `devcontainer-config/cc-exit-scan.sh` + `cc-gitdir.sh`. The record stream (`C`/`F`/`W`, tab-separated, `%q` paths) runs from the scan into `GES_PERL`, which re-derives where each record came from: standard worktree layout, hooksPath resolution, and since c311217d also remote resolution and which configs main uses. The direction is the same as in earlier passes. What changed is how much of the scan's internals the consumer now copies.

### Findings

#### 1. c311217d adds two more copies of scan internals that A6's revisit trigger does not name

**Severity:** Coupling
**Location:** `scripts/lib/git-exec-state.sh:41-43,58-59`
**Move:** 7 (coupling surface), 3 (module boundary)
**Confidence:** High

`@rr` and the remote drop copy `_snap_remote`'s classification of a URL as a local path. That covers the `scheme://` and `host:path` rules, a path relative to the working tree as a raw `"$base/$p"` join, and the `$p` / `$p.git` candidates. `@lp` copies three more things: `_snap_config` / `_snap_gitdir`'s field-2 spelling (the `%q` of `"$real/config"`), git's config precedence ("the one main uses"), and how includes attribute keys to the file they came from. A6's trigger names `_snap_file`'s attrs, `scan_std_worktrees`, `_snap_path`, `_snap_hooks` and `_snap_entry_hooks`. It does not name `_snap_remote` or `_snap_config`. API finding 2 already shows this copy is incomplete: main's effective config is a chain, not one file. API finding 3 shows the spelling copy is incomplete. Each new rule fails open into "drop", which is the direction that hides.

**Recommendation:** Extend A6's revisit trigger to `_snap_remote` and `_snap_config`, include handling included. The structural fix is for the scan to emit provenance, meaning the working tree a record was resolved for (or a per-worktree tag on `_snap_entry_hooks` output), so the filter drops by tag instead of re-deriving from path shape. A5 already plans for that host-tool edit.

#### 2. One filter scopes its two inferences differently

**Severity:** Minor
**Location:** `scripts/lib/git-exec-state.sh:41-43`
**Move:** 2 (responsibility), 7
**Confidence:** Medium

`@rel` is scoped to main's config when it has values there, but `@rr` is pooled from every `C` record: embedded repos, the global config, and remote repos walked. On `/workspace`, `@rr` picks up `external/SWRBench2`'s remote `DISABLED-do-not-push-to-upstream`. Today this is harmless, because only presence `remote` records drop and the hooks of the walked repo stay listed (`scan.sh` `_snap_remote` → `_snap_gitdir`). Still, the same reasoning ("what main resolves in a worktree") now uses two different source sets, so a future reader cannot tell which one is intended.

**Recommendation:** Scope `@rr` the way `@lp` is scoped, or add a one-line comment saying why pooling is safe for presence records.

### What Looks Good

- The fixes stay inside the consumer and leave the host tool untouched, which respects the branch's stated A5 deferral.
- The unknown-record `die` is still there. It is the right fail-closed guard for format drift in the `C`/`F`/`W` contract.

### Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---|---|---|---|
| 1 | Two more copies of scan internals (`_snap_remote`, `_snap_config` precedence and spelling) outside A6's trigger; both fail open | Coupling | `git-exec-state.sh:41-43,58-59` | High |
| 2 | `@rel` scoped, `@rr` pooled | Minor | `git-exec-state.sh:41-43` | Medium |

### Overall Assessment

The structure has not changed since pass 2. The cost of the "re-derive provenance from path shape" design keeps rising, though: each fix round adds a rule copied from the scan, and the last two rounds each found that the newest copy was incomplete. The issues can be fixed in place for now (extend the trigger, fix findings API 1 to 3). The single most important structural concern is still that the scan does not tag per-worktree records. That belongs to A5's host-tool follow-up.

---

## 3. Performance Review

**Scope:** same.

### Data Flow and Hot Paths

Section 7c runs once per dev-cycle digest, and baseline mode runs once per accepted entry. Both are cold paths. The scan walk dominates, measured at 6 to 9 s warm in earlier rounds (C4, C5). On `/workspace` at this commit, `git_exec_snapshot` emitted 606 records: 69 `hooksdir`, 66 `dotgit`, 58 `config`, 38 `commondir-file` and 33 `hook`, with 11 loop-worktree candidates. The new perl work in c311217d/88bd68ab has three parts. Three `grep`s over the records are O(R). The hook drop costs O(hook records × worktrees × rel values), and it builds a `qr//` per comparison. The remote drop costs O(remote records × worktrees × rr values).

### Findings

No findings.

### Endorsements

- `GES_PERL` at 88bd68ab filters the real 606-record snapshot in about 7 ms per run (5 runs took 34 ms total, `probes/p3-perf.txt` environment). The `qr//` built per comparison is negligible at this size. [unverified — submitted as claim]
- The new drops are gated on `$f[1]` (`hook`/`hooksdir`/`remote`) before the nested `grep`s, so the multiplication touches only those records. [read: scripts/lib/git-exec-state.sh:58-59]

### Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---|---|---|---|
| — | No findings | — | — | — |

### Overall Assessment

The latest commits do not change the performance posture. The cost is the scan walk (C5, deferred with its trigger), not the filter. No profiling is needed for these commits.

---

## Cross-critic summary (for the rubric)

| Critic | # | Finding | Severity | Suggested tier |
|---|---|---|---|---|
| API | 1 | Record `@` rule stops at a space: userinfo prefix reaches 7c and the baseline (probe p2; regression from c0c5e0af). The 88bd68ab message and C14's "one rule" are inaccurate | Inconsistent (security-shaped) | 🟡 (fix in place: `[^/\t]`, plus a space in the secrets test; reopen C14) |
| API | 2 | hooksPath main reads through `include.path`/`includeIf`/`config.worktree` falls back to the pooled list; relative global value hides main's hooks in a loop worktree (probe p1: `unchanged:` after a hook edit) | Inconsistent (security-shaped) | 🟡 (follow main's include chain or fail closed; add the include variant of `in/h`) |
| Architecture | 1 | `@rr`/`@lp` copy `_snap_remote` and `_snap_config` internals that A6's trigger does not name; each copy fails open | Coupling | 🟡 (extend A6's trigger; provenance tags under A5) |
| API | 3 | `@rr`/`@lp` compare raw values against `%q` record paths (A10 noise persists for quoted spellings) | Minor | 🟢 |
| Architecture | 2 | `@rel` scoped to main, `@rr` pooled | Minor | 🟢 |
| Performance | — | No findings (filter ~7 ms on 606 records) | — | — |

Probe files: `/tmp/tmp.vyuElcJHiL/2026-12-07-git-exec-state-c2/api3/probes/{common,p1-include,p2-space,p3-perf,p4-symlink}.txt`. No repo edits, no commits. No probe process is left running.
