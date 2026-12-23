# API Consistency Review — feat/git-exec-state-c2 (pass 1)

**Scope:** full branch, `git diff e9e38cce..a0585514` (10 files; consumer surfaces: `scripts/dev-cycle.sh` flag, exit codes and section 7c; `scripts/lib/git-exec-state.sh` output lines; `GATE_CODE` and its pinned copies; `skills/dev-cycle/SKILL.md` steps 0.1, 0.4 and the merge-entry slug rule; `install.sh` staging layout)
**Date:** 2026-12-07
**Based on:** the fact-check notes in the review brief (set -u death breaks the "one line, exit 0" contract; lib header line 5 is stale). No full code-fact-check report file was provided, so other documentation claims were checked only where this review needed them.

## Baseline Conventions

- **dev-cycle.sh modes.** Read-only `--check-*` flags (`--check-path`, `--check-write`, `--check-brief`, `--check-branch`, `--check-fix`, `--check-answer`) take one or more arguments and print one answer line each on stdout ("ok X", "skip X: WHY", "keep/drop/done/open Q-NNN"). They exit 0 once every argument is answered: a skip is an answer, not an error. Bad usage goes to stderr with exit 1 (`scripts/dev-cycle.sh:136-147`). The modes that read the default branch's commit need it found by name (`:230`).
- **Refusal lines.** `refuse <mode>: WHY` on stdout: `refuse d6:` (`scripts/d6.sh:39`), `refuse state ...:`, `refuse main-log:`, `refuse index:` (`scripts/build-loop.sh`), and `refuse` lines in `scripts/lib/migrations.sh` `conv_check`.
- **Digest sections.** `## N. Title` (or `Nb`), printed by `printf '\n%s\n\n'`. A section that cannot run prints one bold line, `**<Thing> was NOT checked** — WHY`, usually through a prefix variable: `nc` (`dev-cycle.sh:447`), `nl` (`:667`), `nm` (`:772`), and `**Runtime evidence was NOT read** —` (`:316`). The skill reads each such line as "cannot tell", never as a clean result. A lib beside the script is checked before it is sourced: missing, symlink, unparseable (`:313-317`, `:668-671`).
- **Lib naming.** Each section lib has a short prefix, lower-case for functions and upper-case for globals: `rt_`/`RT_` (`lib/runtime-log.sh`), `mig_`/`MIG_` and `conv_` (`lib/migrations.sh`), `landings_section` (`lib/landings.sh`).
- **GATE_CODE.** One regex in `lib/dev-cycle-read.sh`, copied word for word into `skills/dev-cycle/SKILL.md` (step 0.1 PATHS, the merge-entry slug rule) and paraphrased in `build-loop.sh`'s header. Tests pin the copies (`test/scripts/build-loop-orchestrator.bats:611-618`, `:754-760`).
- **Prior art.** C1 (`feat/git-exec-state-digest`, 363cb9e9) has the same flag, section, output prefixes and skill lines. The one difference is that C1's `ges_run` called the function in-process, while C2's runs it in a subshell.

## Name-Pattern Audit

| New name | Category | Closest existing | Precedent path | Verdict |
|---|---|---|---|---|
| `--git-exec-baseline Q-NNN` | CLI flag | `--check-answer Q-NNN...`, `--check-fix PATH...`, `--since=` | `scripts/dev-cycle.sh:136-147` | First flag that writes. It does not use `--check-*`, which correctly signals that it is not read-only. It takes exactly one argument, where the `--check-*` flags take a list; that is justified because one entry is acknowledged at a time. Consistent (see Finding 7 for the new write-mode convention). |
| `## 7c. Git exec state` | digest heading | `## 7b. Pending migrations`, `## 6b. Code landings outside the build loop` | `scripts/dev-cycle.sh:664,766` | Consistent: letter suffix, sentence case. |
| `**Git exec state was NOT checked** —` (`GES_NC`) | output line | `**Migrations were NOT checked** —`, `**Out-of-loop landings were NOT checked** —`, `**Watched questions were NOT checked** —` | `scripts/dev-cycle.sh:447,667,772` | Consistent: same bold, em-dash and prefix-variable pattern. |
| `Git exec state hash: <64 hex>` | output line / record field | `Main at:` (record line), `Build-loop-gate:` trailer | `skills/dev-cycle/SKILL.md` (record), `scripts/lib/landings.sh` | Consistent: a `Label: value` line. The reader (`ges_recorded`, `GES_ENTRY_AWK`) matches the writer's exact text. |
| `refuse baseline: WHY` | output line | `refuse d6:`, `refuse main-log:`, `refuse index:` | `scripts/d6.sh:39`, `scripts/build-loop.sh:2584,2782` | Consistent: `refuse <mode>:` shape. |
| `baseline written: HASH`, `changed again: ...` | output line | `ok X`, `done Q-NNN`, `keep Q-NNN` | `scripts/lib/dev-cycle-read.sh` (`check_answer`, `check_path`) | Consistent enough. A lower-case outcome word comes first, then the detail. |
| `no baseline:`, `unchanged:`, `changed:`, `Data-only keys changed (no entry):` | section verdict lines | runtime evidence verdict lines, `Roadmap Now since the last brainstorm: unchanged/changed since` | `scripts/lib/runtime-log.sh`, `scripts/dev-cycle.sh` section 7 | Consistent. The skill keys on the `changed`/`no baseline` prefixes. |
| `ges_*` functions, `GES_*` globals | lib functions/globals | `rt_section`/`RT_LOG`, `mig`/`MIG_*`, `landings_section` | `scripts/lib/{runtime-log,migrations,landings}.sh` | Consistent: short prefix per lib. |
| `cw-git-exec-state` (file in the git common dir) | on-disk state name | `cw-devc-stage.XXXXXX` (temp dir) | `devcontainer-config/install.sh:505` | New category: the first repo-tool state file in `.git`. The `cw-` prefix follows the temp-dir naming (Finding 7). |
| `/opt/claude-workflows/devcontainer-config/` | install layout | `/opt/claude-workflows/{scripts,skills,hooks,...}` | `devcontainer-config/Dockerfile:508`, `link-claude-home.sh` | Consistent. It mirrors the repo path, so the lib's `../../devcontainer-config/` lookup works the same in the repo and in the image. `link-claude-home.sh`'s seven-name list is untouched, so `~/.claude` gets no new top-level entry. |
| `GATE_CODE` += `^devcontainer-config/cc-(exit-scan\|gitdir)\.sh$` | config regex | existing alternatives `^scripts/(…)\.sh$`, `^scripts/lib/` | `scripts/lib/dev-cycle-read.sh:1064` | Consistent shape, and every pinned copy is updated (SKILL.md:301, :918; bats :613-614; the build-loop.sh header). The release paste's count goes from 9 to 11, and the prose goes from "nine"/"six" to "eleven"/"eight", consistently. |

## Findings

#### 1. A scan that aborts leaves section 7c empty and the baseline mode silent with exit 1, contrary to every stated contract

**Severity:** Inconsistent
**Location:** `scripts/lib/git-exec-state.sh:161` (`ges_run`'s subshell), `:79-80` (stderr into `$1.why`), `scripts/dev-cycle.sh:236-237,810-811`
**Move:** 3 (consumer contract), 4 (error consistency)
**Confidence:** High (reproduced)

`ges_run` runs the function in a subshell. A `set -u` death inside it (the case the research doc and lib header single out: "a renamed one fails closed under set -u (NOT checked)") ends the subshell before any line is printed. The digest swallows the status with `|| true`, so section 7c is its heading alone. The baseline mode passes the status to `exit`, so it prints nothing and exits 1. The bash error message goes into `$1.why`, inside the temp dir that `ges_run` then removes, so stderr is empty too.

Reproduced on a copy of `scripts/` and the scan, with `_snap_config` reading one new private local that `ges_global` does not declare (scratch in `api1/probe/`). Results:

- The digest exited 0, and section 7c had no body.
- The baseline mode printed empty stdout and empty stderr, with rc=1.

This breaks four stated contracts:

- The header's "One line, exit 0" (`dev-cycle.sh:91-92`).
- The lib header's "a failed read is NOT checked — WHY" (H2).
- Pre-mortem item 5 in the research doc.
- SKILL.md step 0.4: "Copy section 7c's `Git exec state hash:` line, or its NOT checked line, into the record". The agent then has neither line, and no rule tells it what to do.

Every other digest section emits a bold NOT checked line when it fails (`dev-cycle.sh:447,667,772`). C1 ran `ges_run` in-process, so the same death stopped the whole digest non-zero ("a failed step exits non-zero mid-digest"). That failure was visible. C2 isolates the error but no longer reports it.

**Recommendation:** Check `ges_run`'s status at both call sites.

- In the section: when it is non-zero, print `$GES_NC the scan stopped before it finished (exit N)`, plus the last line of `.why` if it is kept.
- In the baseline mode: print `refuse baseline: the state was NOT checked: the scan stopped (exit N)` and exit 0.

Add a bats case that injects an unbound name, as the probe did. A simpler alternative is to have `ges_run` print the fallback line itself when the subshell fails, given the mode's prefix.

#### 2. The baseline mode can print a line outside its documented three prefixes

**Severity:** Minor
**Location:** `scripts/lib/git-exec-state.sh:161`
**Move:** 4 (error consistency), 7 (asymmetry)
**Confidence:** High

When `mktemp -d` fails, `ges_run` prints `**Git exec state was NOT checked** — no temp dir` in both modes. For `--git-exec-baseline`, the header promises only "baseline written:", "changed again:" or "refuse baseline:". The skill's rule ("a `refuse baseline:` line is an agent work item") does not cover a NOT checked line from this mode. C1 has the same line, so this is inherited.

**Recommendation:** Give `ges_run` the failure prefix (`$GES_NC` for the section, `refuse baseline:` for the mode), or let the caller print the line. This fits naturally with Finding 1's fix.

#### 3. Lib header still says the Dockerfile adds the scan

**Severity:** Minor
**Location:** `scripts/lib/git-exec-state.sh:5`
**Move:** 3 (documentation drift)
**Confidence:** High (fact-check note; confirmed against `install.sh:510-512` and commit a0585514's subject)

The header says the scan is "sourced from the image's copy, which the Dockerfile adds". After a0585514, `install_devcontainer` extracts the two files into `claude-home/devcontainer-config/`, and the Dockerfile's existing `COPY claude-home/` carries them. Option B, a Dockerfile COPY, was rejected in the research doc. A maintainer looking for "where does the scan come from" would edit the Dockerfile, and `test/cc-isolated-functions.bats` would refuse that change.

**Recommendation:** "(staged by install.sh into claude-home/devcontainer-config/, which the image copies to /opt/claude-workflows/devcontainer-config/)".

#### 4. The missing-lib message omits "a symlink", unlike its sibling

**Severity:** Minor
**Location:** `scripts/dev-cycle.sh:237,810`
**Move:** 4 (error consistency)
**Confidence:** High

`ges_ok` refuses a symlinked lib (`! -L`), but both messages say only "missing beside this script, or does not parse". The sibling check for `lib/runtime-log.sh` (`dev-cycle.sh:316`) says "missing beside this script, a symlink, or does not parse". `lib/landings.sh`'s check splits missing and does-not-parse into separate lines (`:670-671`). A reader who finds the file present and parseable gets no hint about the real cause.

**Recommendation:** Use runtime-log's wording: "missing beside this script, a symlink, or does not parse".

#### 5. The scan's private names became a cross-file contract with no note at the provider

**Severity:** Minor
**Location:** `scripts/lib/git-exec-state.sh:24-36` (`ges_global` re-declares `git_exec_snapshot`'s locals); `devcontainer-config/cc-exit-scan.sh:163-171` (the list of shared locals)
**Move:** 3 (consumer contract)
**Confidence:** High

`ges_global` calls `_snap_opt` and `_snap_config` under a hand-copied set of `git_exec_snapshot`'s locals. `ges_load` also requires `_snap_config` and `_snap_opt` by name. `cc-exit-scan.sh` documents those locals as internal to `git_exec_snapshot` and does not mention that another file now depends on them. Its only consumer until now was `cc-isolated.sh`. A host-tool edit that adds a local is exactly the trigger for Finding 1. `GATE_CODE` now forces a merge-gate entry for such an edit, and `test/scripts/git-exec-state.bats` runs against the real scan, but the person editing the scan has no pointer to either.

**Recommendation:** Add one line to `cc-exit-scan.sh`'s locals comment: `scripts/lib/git-exec-state.sh`'s `ges_global` re-declares these to call `_snap_config`/`_snap_opt` directly, so a new local must be added there too. This needs the host-tool trailer. If that cost is unwanted, add a bats case that diffs the two local lists.

#### 6. Section-list test not extended to 7c

**Severity:** Minor
**Location:** `test/scripts/dev-cycle.bats:40-51`
**Move:** 3 (test drift)
**Confidence:** Medium

"prints all eight sections in a repo with no docs" lists every heading through `## 7b. Pending migrations` and `## 8. Skipped inputs`. 7b was added to that list when it shipped, but 7c is not added. The 7c heading is checked only indirectly, through `git-exec-state.bats`'s `sed '/^## 7c/,/^## 8/'` range. If the heading were renamed, that range would quietly capture nothing, and its assertions would fail with an unhelpful message. 6b is also absent from the list, so the precedent is mixed.

**Recommendation:** Add `"## 7c. Git exec state"` to the list. Optionally, also check in a docs-less repo that the section prints either its hash line or a NOT checked line.

#### 7. First write mode and first repo-tool state file in the git dir: conventions set here

**Severity:** Informational
**Location:** `scripts/dev-cycle.sh:15,91-92,168-169`; `scripts/lib/git-exec-state.sh:87`
**Move:** 2 (naming), 9 (safety semantics)
**Confidence:** Medium

No existing precedent in `scripts/dev-cycle.sh`'s option parser or in `rg 'git-common-dir' scripts/ hooks/` for a write mode or for a tool-owned file in the common git dir.

These choices carry over from C1:

- `--git-exec-baseline` is the first `dev-cycle.sh` flag that writes. `questions.sh` expresses its writes as subcommands (`init`, `index`, `archive`).
- `cw-git-exec-state` is the first repository state file the repo's tools keep in `.git`. The other common-dir readers (`board-answer.sh`, `board-collect.sh`, `d6.sh`) only read there.

Both choices are documented: the header says "its only write", and the exit-code line names the flag. The write is idempotent for a given hash, which fits its retry-safety.

This finding is kept at the floor tier because no precedent exists. It is recorded so the next write mode or `.git` state file follows these on purpose rather than by accident.

**Recommendation:** None required. If a second write mode or state file appears, record the convention in a `docs/decisions/log.md` row.

## What Looks Good

- **Flag and exit codes.** `--git-exec-baseline` slots into the existing parser. Bad usage goes to stderr with exit 1, like the `--check-*` modes. Refusals go to stdout with exit 0, matching "a skip is an answer". The flag joins the "needs a default branch found by name" list. The header's Usage, mode description and Exit paragraph were all updated together.
- **Refusal and NOT checked vocabulary.** `refuse baseline:` and `**Git exec state was NOT checked** —` reuse the repo's two established failure idioms. The hash line's writer and readers (`ges_recorded`, `GES_ENTRY_AWK`, skill step 0.4) agree on the exact text.
- **GATE_CODE update.** Every pinned copy changed in lockstep: lib, SKILL.md step 0.1 PATHS and merge-slug rule, `build-loop.sh` header, the bats literal, and the release paste's count (9→11, "six"→"eight", "nine"→"eleven"). The arithmetic checks out: cd, tip, 8 PATHS, installer.
- **Install layout.** The staged copy mirrors the repo path, so one lookup (`<lib>/../../devcontainer-config/`, resolved physically) serves both the repo and the image. The bare-host `~/.claude` install and `link-claude-home.sh`'s fixed name list are unaffected. The staging tests assert both the committed-content rule and the new paths.
- **Continuity with C1.** The output prefixes, skill lines and baseline semantics are unchanged from C1, so consumers reviewed there see the same contract.
- **Display.** The scan's own `scan_diff`/`scan_vis` are reused, so the digest and the host exit warning render records the same way.

## Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---------|----------|----------|------------|
| 1 | A scan abort leaves 7c empty and the baseline mode silent with exit 1, against the header, lib header, pre-mortem and skill contracts | Inconsistent | `scripts/lib/git-exec-state.sh:161`, `scripts/dev-cycle.sh:236-237,810-811` | High |
| 2 | The baseline mode can print a NOT checked line outside its three prefixes | Minor | `scripts/lib/git-exec-state.sh:161` | High |
| 3 | Lib header says the Dockerfile adds the scan; install.sh stages it | Minor | `scripts/lib/git-exec-state.sh:5` | High |
| 4 | Missing-lib message omits "a symlink" (sibling runtime-log check names it) | Minor | `scripts/dev-cycle.sh:237,810` | High |
| 5 | Scan's private locals are now a cross-file contract, unannotated at the provider | Minor | `devcontainer-config/cc-exit-scan.sh:163-171`, `scripts/lib/git-exec-state.sh:24-36` | High |
| 6 | dev-cycle.bats section list not extended to 7c | Minor | `test/scripts/dev-cycle.bats:40-51` | Medium |
| 7 | First write mode and first `.git` state file: conventions being set | Informational | `scripts/dev-cycle.sh:168-169`, `scripts/lib/git-exec-state.sh:87` | Medium |

## Overall Assessment

The branch's public surface is consistent with the repo's conventions:

- The flag, exit codes, refusal and NOT checked idioms, section heading and lib prefixes all match existing siblings.
- Every pinned copy of GATE_CODE was updated in lockstep.
- The install layout keeps the repo path in the image.

The one substantive problem is in the failure path. Moving `ges_run`'s call into a subshell (a change from C1) means an abort inside the scan, the very case the design names as failing closed, now produces no line at all. The section is empty and the baseline mode is silent with exit 1. That breaks the "one line, exit 0" and "NOT checked — WHY" contracts the skill's step 0.4 depends on. The fix is local: check the subshell's status at the two call sites and print the mode's failure line. Findings 2 to 6 are small wording, comment and test-list fixes, all fixable in place. None suggests the author skipped surveying conventions.
