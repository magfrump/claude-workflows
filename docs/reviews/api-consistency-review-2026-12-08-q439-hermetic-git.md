Commit: 6311d1ca

# API Consistency Review — fix/q439-hermetic-git

**Scope:** `git diff main...HEAD` at 6311d1ca (`test/cc-isolated-functions.bats`, `test/hooks/hermetic-git.bash`); 7cdbf844 adds only review reports
**Date:** 2026-12-08
**Based on:** docs/reviews/code-fact-check-report-r1.md, -r2.md, -r3.md (all of 6310aa15); 6311d1ca fixed their one Incorrect claim (the "*.sample hooks" wording)

The public surface here is a shared test helper: `pin_hermetic_git` and its header's usage contract, plus how one more suite consumes it. There are no endpoints, flags or schemas.

## Baseline Conventions

- **Pin helpers take no arguments and are called once in `setup()`** (or file top). `pin_hermetic_locale` (`test/lib/hermetic-env.bash:27`) and `pin_hermetic_git` (`test/hooks/hermetic-git.bash:36`) both work this way. No test helper under `test/lib/` or `test/hooks/` takes option flags.
- **A suite that needs a different environment adjusts it after the pin, inline, with a comment.** `test/pr-prep-size-gate.bats:13-15` calls `pin_hermetic_git` and then unsets five more variables, with a comment saying why. This diff does the same thing in the other direction: it unsets one variable the helper set.
- **Load paths are relative to the suite.** Five suites loaded the helper before this branch: `load hermetic-git` (`test/hooks/{live-verify-gate,guard-trusted-writes,log-usage,hermetic-git}.bats`), `load hooks/hermetic-git` (`test/pr-prep-size-gate.bats:9`) and `load ../hooks/hermetic-git` (`test/skills/review-fix-discipline.bats:17`). The sibling helper `test/lib/hermetic-env.bash:2-5` lists both forms in its usage header: "from test/" and "from test/hooks/, test/scripts/, ...".
- **The suite says in a comment why it pins**, naming hermetic-git.bash (`test/hooks/log-usage.bats:22-23`, `live-verify-gate.bats:50-51`, `guard-trusted-writes.bats:39-41`).
- **Adopters are tested under a hostile caller.** `test/hooks/hermetic-git.bats:131-150` runs one filtered case of each test/hooks/ adopter under `hostile_git`. That fixture sets an inherited GIT_DIR and GIT_INDEX_FILE, a global and a system hooksPath and a template dir that each hold a refusing pre-commit hook, and a global ignore file and attributes file. The two adopters outside test/hooks/ (pr-prep-size-gate, review-fix-discipline) have no such case. The older, GIT_DIR-only form of the same check is `test/scripts/fixture-git-env.bats`, which covers dev-cycle.bats and build-loop-read.bats.
- **A second copy of the pin lives in `test/lib/build-loop-fixtures.bash:15-16`.** It does the `--local-env-vars` unset plus `GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1`, with no template or XDG pin. The helper's header (`:31-33`) acknowledges this copy.

## Name-Pattern Audit

The diff introduces no new public names: no function, variable, file or test name. It adds one more caller of `pin_hermetic_git` and one new use of an existing variable name (`unset GIT_TEMPLATE_DIR`), plus a usage line in the helper's header.

| New name / usage | Category | Closest existing | Precedent path | Verdict |
|---|---|---|---|---|
| `load hooks/hermetic-git` (in test/) | load path | `load hooks/hermetic-git`, `load lib/hermetic-env` | `test/pr-prep-size-gate.bats:8-9` | Consistent |
| `pin_hermetic_git` first in `setup()` | helper call | log-usage, live-verify-gate and guard-trusted-writes setups | `test/hooks/{log-usage,live-verify-gate,guard-trusted-writes}.bats` | Consistent |
| `unset GIT_TEMPLATE_DIR` after the pin | post-pin adjustment | `unset GIT_LITERAL_PATHSPECS ... BASH_ENV` after the pin | `test/pr-prep-size-gate.bats:13-15` | Consistent (the first adjustment that undoes a helper setting, not one that adds to it; see F2) |
| header line "or from elsewhere in test/ with `load hooks/hermetic-git`" | usage doc | hermetic-env.bash's two-form usage block | `test/lib/hermetic-env.bash:2-5` | Partly consistent. Correct for test/ itself but not for its subdirectories; see F1 |

## Findings

#### F1. The new usage line gives one load path for "elsewhere in test/", but one adopter needs another

**Severity:** Minor
**Location:** `test/hooks/hermetic-git.bash:3-8`
**Move:** 3 (trace the consumer contract: documentation drift)
**Confidence:** High

Precedent: both load forms are listed per directory depth in `test/lib/hermetic-env.bash:2-5` ("from test/" / "from test/hooks/, test/scripts/, ...")

6311d1ca adds "or from elsewhere in test/ with `load hooks/hermetic-git` (several suites do)." That path works only from test/ itself (`test/pr-prep-size-gate.bats:9`, `test/cc-isolated-functions.bats:19`). `test/skills/review-fix-discipline.bats:17` has to use `load ../hooks/hermetic-git`, and a new suite in test/scripts/ would too. The fact-check (r1, Claim 12, Stale) proposed "Load it from any suite with a path relative to that suite". The commit message says the line "names the load path suites outside test/hooks/ use", but it names one of the two. The sentence also ends with a period before "and call `pin_hermetic_git`...", so the next line starts lowercase after a full stop. A reader who follows the line from test/scripts/ gets a bats load error. That failure is loud, so the impact is small.

**Recommendation:** Copy hermetic-env.bash's form: `load hooks/hermetic-git` from test/, `load ../hooks/hermetic-git` from test/skills/, test/scripts/ and the like, then "and call ...". A comment-only fix.

#### F2. The suite undoes one of the helper's pins by name. Keep the unset, or make the helper's empty template hold an empty `hooks/` (preferred); no option flag

**Severity:** Informational
**Location:** `test/cc-isolated-functions.bats:22-26`; `test/hooks/hermetic-git.bash:37,42`
**Move:** 1 / 3 (baseline helper contract; consumer coupling)
**Confidence:** High (probe below)

The helper's contract is "after `pin_hermetic_git`, `git init` copies an empty template" (header, the `git init` bullet). This suite is the first consumer that turns one pin back off. A suite adjusting after the pin has precedent (`test/pr-prep-size-gate.bats:13-15`). Coupling to the helper's variable name is safe in practice: if the helper ever stopped using `GIT_TEMPLATE_DIR`, the unset would turn into a no-op and the 8 tests that need `.git/hooks` would fail loudly. The unset has one real cost. It brings back git's compiled-in template directory. On a distro git that directory is package-owned (`/usr/share/git-core/templates`, on the host's 2.55.0 by fact-check r2's reading, not checked), which is exactly what the helper's header says the empty template exists to replace ("An empty one replaces the caller's and the system's"). Stock templates hold only `*.sample` files, which the exit scan skips (`devcontainer-config/cc-exit-scan.sh:339`), so this has no effect today.

**Should the helper take an option?** No. No pin helper in test/lib/ or test/hooks/ takes arguments, and an option such as `--stock-templates` would bring flag parsing to a helper with one consumer that needs it. A cheaper change makes both the option and the unset unnecessary: have the helper create `$empty/hooks`. Every adopter then gets a `.git/hooks` directory with no hooks in it, and this suite needs no override. Probe (`/home/node/.claude/jobs/34c110b8/tmp/q439api/opt.sh`) on a copy of 6311d1ca, with `mkdir -p "$empty/hooks"` in the helper and the `unset GIT_TEMPLATE_DIR` line removed. Every suite passed: live-verify-gate 1..45, log-usage 1..29, guard-trusted-writes 1..118, pr-prep-size-gate 1..3, review-fix-discipline 1..7, and cc-isolated-functions 1..208, all with 0 not ok. Fact-check r2 (Claim 9a) and r3 (Claim 2b) found the same for cc-isolated alone. Not run on that variant: hermetic-git.bats itself, and cc-isolated under the hostile config. hermetic-git.bats's control case sets its template through `env`, so the change should not affect it.

**Recommendation:** Either is acceptable to land. Preferred: move the `.git/hooks` guarantee into the helper (`mkdir -p "$empty/hooks"`, plus a header line "the empty template still gives every new repository an empty `.git/hooks`") and drop the suite's unset and its comment. That keeps one pin with one contract for all six adopters and keeps the system templates out. If the branch keeps the unset, add half a line to the comment at `:23-25` saying it brings back git's built-in templates.

#### F3. Override-log row 345's revisit trigger has fired, and its test is owed: a hostile-caller case for this suite

**Severity:** Minor
**Location:** `test/cc-isolated-functions.bats:19-22`; `docs/reviews/override-log.md:345` (amended by `:353`)
**Move:** 3 (consumer contract: test drift against a recorded commitment)
**Confidence:** High

Row 345 (Defer, 2026-10-06) lists `test/cc-isolated-functions.bats:1489` among the suites that write fixture commits into an inherited GIT_DIR. Its trigger: "the next edit of any of those suites adds `unset $(git rev-parse --local-env-vars)` to its setup, and a test in test/scripts/fixture-git-env.bats". This diff is that edit, since `pin_hermetic_git` runs the unset. Row 353 amended the trigger: add a shared `pin_hermetic_git` and call it from dev-cycle.bats, build-loop-fixtures.bash and fixture-git-env.bats. That consolidation has not happened either (`test/lib/build-loop-fixtures.bash:15-16` still holds its own copy). It goes beyond this unit, but it has now fired as well.

The fix is real. Probe `victim.sh`: the `a *.sample hook is ignored` case was run under `GIT_DIR`/`GIT_INDEX_FILE` pointed at a one-commit victim repository. On main the victim went from 1 to 2 commits, its index changed, and the case failed. At 6311d1ca the case passed, the victim kept 1 commit, and its index was unchanged. Probe `hostile.sh` copies `hostile_git` by hand and runs `exit scan relremote` and the `*.sample` case. On main both failed, the victim's index changed and the caller's refusing hook ran twice. At 6311d1ca both passed, nothing in the victim changed and the hook did not run. Today nothing in the tree pins either result: the six Q-439 failures and the GIT_DIR leak reproduce only in scratch directories. Removing `pin_hermetic_git`, or the planned F2 edit, would reintroduce them with no test failing on a clean runner. That is the gap row 345 deferred.

The test is owed, because the trigger is literal and has fired. On where it goes, the trigger's letter and the convention since then differ. fixture-git-env.bats checks GIT_DIR only, and it is `@category fast` with a 0.7 s budget (row 354). hermetic-git.bats (`@category slow`) is where later adopters got their case, and its `hostile_git` covers what Q-439 broke (hooksPath, template) as well as GIT_DIR. Its header scopes it to "the suites in this directory", though, and pr-prep-size-gate and review-fix-discipline were never added there.

**Recommendation:** Add a case to `test/hooks/hermetic-git.bats` modelled on `:140-144`: `hostile_git; inner ../cc-isolated-functions.bats 'exit scan relremote|a \*.sample hook is ignored' 2 "${HOSTILE[@]}"; caller_untouched`. Widen the header's scope by one clause, and record in the override log that row 345's test landed there rather than in fixture-git-env.bats. Putting it in fixture-git-env.bats instead meets the trigger's letter but leaves the Q-439 settings untested. If the branch defers this, an override-log row must re-point the trigger. Silently closing it is not acceptable.

## What Looks Good

- The suite reuses the existing shared helper rather than writing a third copy of the unset-and-pin block, which answers row 353's concern about copies multiplying (in part).
- Load form, call position (first line of `setup()`) and the "why this suite pins" comment all match the test/hooks/ adopters and pr-prep-size-gate.
- The post-pin adjustment follows `test/pr-prep-size-gate.bats:13-15`: inline, commented, immediately after the call.
- After 6311d1ca the comments are accurate: the `.git/hooks` reason, which setting breaks which tests, and why the runner's templateDir stays out. All three fact-checks verify the template reasoning (r2 Claim 10 covers global config, an exported `GIT_TEMPLATE_DIR` and `GIT_CONFIG_PARAMETERS`).
- Tests that set their own `GIT_CONFIG_GLOBAL` still win, because they run after `setup()`. No existing consumer in the file loses behaviour (1..208, 0 not ok, both clean and hostile, per the shared context's logs).

## Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---------|----------|----------|------------|
| F3 | Row 345 trigger fired; hostile-caller test for cc-isolated owed (hermetic-git.bats preferred over fixture-git-env.bats) | Minor | `test/cc-isolated-functions.bats:19-22`, `override-log.md:345,353` | High |
| F1 | New usage line gives `load hooks/hermetic-git` for all of test/; test/skills/ needs `../hooks/` | Minor | `test/hooks/hermetic-git.bash:3-8` | High |
| F2 | Suite undoes the template pin by name; no option flag, but prefer `mkdir -p "$empty/hooks"` in the helper | Informational | `test/cc-isolated-functions.bats:22-26`, `test/hooks/hermetic-git.bash:37,42` | High |

## Overall Assessment

The change is consistent with how the codebase uses `pin_hermetic_git`. It uses the same load form as the other test/ adopter, makes the same call in the same place, and adjusts after the pin in the way pr-prep-size-gate does. All three issues can be fixed in place. F1 is a comment fix. F2 is an optional, already-probed simplification that removes the only override of the helper's contract; an option flag is not warranted. F3 is the one that matters for landing: the fix closes both the Q-439 failures and the GIT_DIR leak that row 345 deferred, but nothing in the tree guards either. The recorded trigger asks for a test, and a single nested case in hermetic-git.bats supplies it. Consumer impact on existing suites is nil.

## Goal-Alignment Note
- Success criterion (restated verbatim): A markdown report at /workspace/.worktrees/wt-q439-hermetic/docs/reviews/api-consistency-review-2026-12-08-q439-hermetic-git.md, structured per the api-consistency-reviewer skill, first line `Commit: 6311d1ca`.
- Answered: yes. Helper-usage comparison across all six adopters and build-loop-fixtures' copy, the GIT_TEMPLATE_DIR/option question (F2), and the row 345 weighing (F3), each backed by a probe.
- Out of scope: row 353's consolidation of build-loop-fixtures.bash/dev-cycle.bats/fixture-git-env.bats onto the shared helper (beyond this unit's files); adding hermetic-git.bats cases for pr-prep-size-gate and review-fix-discipline.
- Escalate: F3. Either add the hostile-caller case, or file an override-log row that re-points row 345's trigger (and records row 353's as fired).
- Decisions I made: I read "a test in fixture-git-env.bats" as satisfiable by an equivalent, stronger case in hermetic-git.bats, provided the override log says so. I ran F2's variant probe on the adopters but not on hermetic-git.bats, to stay within time.
