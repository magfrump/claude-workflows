Commit: 437f11fe

# API Consistency Review — feat/override-log-prefilter (pass 2)

**Scope:** `ec055635..437f11fe`, the whole branch: `scripts/override-log-prefilter.py`, `skills/code-review/SKILL.md` Step 3.5, `skills/code-review/references/rubric.md`, `test/scripts/override-log-prefilter.bats`
**Date:** 2026-12-14
**Based on:** the pass-2 fact-check summary in the brief. Its items are already routed: the `+++` parse under `diff.noprefix`, the single-revision `--range`, the ident wording and the research-doc counts. They are not re-reported here.

## Baseline Conventions

The sibling CLIs I surveyed are `scripts/canon-instance.py`, `scripts/lite-review.py`, `scripts/cross-model-review.py`, `scripts/harness-feedback.py`, `scripts/questions.sh` and `scripts/build-loop.sh`.

- **Flags.** These are long kebab-case options. A diff range is always `--range` (`lite-review.py`, `cross-model-review.py`). Every Python script that operates on a repo names it explicitly, with `--repo` (default `.` in lite-review, required in canon-instance). The bash scripts find their root with `git rev-parse --show-toplevel` from the cwd (`build-loop.sh:1141`).
- **Stderr.** Errors are one line prefixed `<script-name>: ` (`canon-instance: refused: …`, `harness-feedback: …`, `lite-review: …`). `questions.sh` uses `✗ questions.sh: `.
- **Exit codes.** The codes are mixed. canon-instance exits 1 on a refusal and 2 on a usage error. harness-feedback exits 2 on both. questions.sh and build-loop exit 1 on die/usage, and some of build-loop's check modes exit 2. No single repo-wide convention exists.
- **Help text.** Docstring-headed scripts pass `description=__doc__` with `RawDescriptionHelpFormatter` (canon-instance, lite-review, cross-model-review), so `--help` shows the full header.
- **How skills call scripts.** A skill that ships into other projects calls the installed copy, `~/.claude/scripts/<name>`, which links to `/opt/claude-workflows/scripts`. The skills say outright never to run a copy from the reviewed repo's tree (`dev-cycle`, `constraints-builder`). `scripts/...` paths in SKILL.md appear only as prose references to this repo's files.
- **Rubric line contracts.** A machine-read rubric line (the precedent is `Fact-check runs:`) has its grammar stated once in `references/rubric.md` ("Grammar, exact:"). The golden fixture `test/skills/code-review/rubric-current-format.md` carries it, and a case in `test/skills/code-review-format-contract.bats` checks it. That fixture's header says it is updated in the same commit as any template change.

## Name-Pattern Audit

| New name | Category | Closest existing | Precedent path | Verdict |
|---|---|---|---|---|
| `override-log-prefilter.py` | script | `canon-instance.py`, `lite-review.py`, `cross-model-review.py` | `scripts/*.py` | Consistent: kebab-case `<noun>-<verb/noun>.py` |
| `--range` | CLI flag | `--range` (lite-review, cross-model-review) | `scripts/lite-review.py:192`, `scripts/cross-model-review.py:397` | Consistent |
| `--log` | CLI flag | `--rubric`, `--ledger-csv`, `--out` (path-valued flags named for the file's role) | `scripts/canon-instance.py:231-234` | Consistent |
| `--branch` | CLI flag | none in scripts/*.py; `branch` is a positional in build-loop modes | none: searched `scripts/*.py` add_argument calls | New, unremarkable |
| (absent) `--repo` | CLI flag | `--repo` (canon-instance required; lite-review default `.`; cross-model-review) | `scripts/canon-instance.py:231`, `scripts/lite-review.py:191` | Inconsistent: see F4 |
| `dest="rng"` / help metavar `RNG` | flag dest | `dest="rev_range"` | `scripts/lite-review.py:192`, `scripts/cross-model-review.py:397` | Minor: `--help` shows `--range RNG`, docstring says `RANGE` (F7) |
| `override-log-prefilter: ` | stderr prefix | `canon-instance: `, `harness-feedback: `, `lite-review: ` | `scripts/canon-instance.py:259`, `scripts/harness-feedback.py:681` | Consistent |
| `# override-log-prefilter: N of M rows …` | output summary line | `Fact-check runs: N, N, …` (machine-read line) | `skills/code-review/references/rubric.md:31-44` | Consistent shape; no grammar-stated-once or test (F2) |
| `Scan: pre-filter, <N> of <M> rows` / `Scan: full read (…)` | rubric line | `Fact-check runs:`, `Commit:` | `skills/code-review/references/rubric.md:31-44`, `test/skills/code-review-format-contract.bats:36-56` | Inconsistent in enforcement: fixture and test not updated (F2) |
| `path`, `subsystem`, `mention`, `ident`, `branch`, `commit`, `nopath` | row rule tags | Step 3.5's rule names: Location / Category / Substantive match | `skills/code-review/SKILL.md:174-176` | Partly divergent: `subsystem`≈Category, `ident`≈Substantive, `path`≈Location (F6) |
| `L<line> <rules>` | row prefix | none (first of its kind) | none: searched `scripts/` output formats | New. SKILL.md describes it as `<rule>` singular (F5) |

## Findings

#### F1. SKILL.md calls the pre-filter by a repo-relative path, so in every other project it falls back to a full read

**Severity:** Inconsistent
**Location:** `skills/code-review/SKILL.md:173`
**Move:** 3 (consumer contract), 1 (baseline)
**Confidence:** High
**Legibility-target:** for-author

Precedent: installed scripts are called as `~/.claude/scripts/<name>` (never a working-tree copy) in `skills/dev-cycle/SKILL.md:62,87` and `skills/constraints-builder/SKILL.md:83-90`

**Evidence:**
```
skills/code-review/SKILL.md:173: … so get the candidates from `python3 scripts/override-log-prefilter.py --range <scope>`, …
skills/constraints-builder/SKILL.md:88-90: 3. **Find the parser for drafts:** `~/.claude/scripts/build-loop.sh --check-constraints FILE`,
   the installed copy. Never run a copy from the target repo's tree: that would be repo code
   writing its own verdict.
```
Probe (scratch git repo with no `scripts/` directory): `python3 scripts/override-log-prefilter.py --range main...HEAD` → `python3: can't open file '…/scripts/override-log-prefilter.py': [Errno 2] No such file or directory`, rc=2. Also `/opt/claude-workflows/scripts/override-log-prefilter.py` does not exist yet, so the installed path is not available until the image is rebuilt.

The code-review skill is installed as `~/.claude/skills/code-review/` and runs in every project. The command resolves only in claude-workflows. Everywhere else, python3's own exit 2 sends Step 3.5 to its fallback. That is safe, because a non-zero exit means a full read. But it defeats the change outside this repo, and the `Scan: full read (python3: can't open file …)` line will look like a pre-filter fault rather than a missing install. Inside this repo, the command runs the branch-under-review's own copy, which the sibling skills rule out for any tool that decides what a review reads.

**Recommendation:** Call `~/.claude/scripts/override-log-prefilter.py` (via `python3`), as the other skills do for installed tools. Add one clause saying that a missing script also counts as "the pre-filter could not run". Running the repo copy should be the explicit exception, the way constraints-builder handles it.

#### F2. The new `Scan:` rubric line is missing from the golden fixture and from the format-contract test

**Severity:** Inconsistent
**Location:** `skills/code-review/references/rubric.md:118-132`; `test/skills/code-review/rubric-current-format.md:46-49`
**Move:** 3 (test drift), 7 (asymmetry with the `Fact-check runs:` line)
**Confidence:** High
**Legibility-target:** for-author

**Evidence:**
```
skills/code-review/references/rubric.md:118: ## ↩️ Considered Overrides
skills/code-review/references/rubric.md:120: Scan: pre-filter, 41 of 1052 rows
test/skills/code-review/rubric-current-format.md:46: ## ↩️ Considered Overrides
test/skills/code-review/rubric-current-format.md:48: Rows lifted from `docs/reviews/override-log.md` that matched the current diff per the
test/skills/code-review-format-contract.bats:12-14: # The fixture is the format spec in executable form. When
# skills/code-review/SKILL.md's rubric template changes, update
# test/skills/code-review/rubric-current-format.md in the same commit.
```

The template gains a required line ("The `Scan:` line stays either way"), but the fixture still opens the section with the prose line. The contract suite passes (22/22, run at 437f11fe) because it compares only `## ` headings and table header rows, so nothing enforces the new line. The closest precedent is `Fact-check runs:`, a one-line rubric contract with its grammar stated once in rubric.md, a fixture copy and a placement test (`code-review-format-contract.bats:42-56`). `Scan:` has none of the three. Its two forms are spelled out only in prose, split between SKILL.md:173 and rubric.md:131-132.

**Recommendation:** Add the `Scan:` line to the fixture in this branch, as the fixture's header requires. Add one case asserting that the fixture's Considered Overrides section opens with `^Scan: (pre-filter, [0-9]+ of [0-9]+ rows|full read \(.+\))$`. State that grammar once, in rubric.md.

#### F3. The exit codes reuse 1 and 2 with meanings opposite to canon-instance's

**Severity:** Informational
**Location:** `scripts/override-log-prefilter.py:28-31, 179-186, 208-210`
**Move:** 4 (error consistency)
**Confidence:** Medium
**Legibility-target:** for-orchestrator-synthesis

**Evidence:**
```
scripts/override-log-prefilter.py:28-31: Exit 0: a `#` summary line, the table header, the rows. Exit 2 (bad arguments,
git failed, an empty diff, an unreadable log, an undated table line): a stderr
line names the gap and the caller reads the log in full; unread input is never
"no rows" (FP-070, FP-120). --help exits 0; an unexpected error exits 1.
scripts/canon-instance.py:4-13: … It refuses with a named reason (exit 1) … Usage errors exit 2.
scripts/harness-feedback.py:680-685:         print(f"harness-feedback: {exc}", file=sys.stderr)
        return 2
```

The pre-filter's refusals exit 2 and unexpected errors exit 1. canon-instance's refusals exit 1. harness-feedback, the other precedent, exits 2 for everything, so the repo has no single rule, and the only consumer (Step 3.5) branches on "non-zero". Exit 2 is also python3's own code for a missing script file (see F1), so "2" does not reliably mean "the pre-filter refused". This is harmless for the current consumer but worth knowing before anything keys on the specific code.

**Recommendation:** None required. If a future consumer distinguishes codes, have it key on the `override-log-prefilter: ` stderr prefix rather than on the exit status.

#### F4. No `--repo` flag, unlike every sibling Python script that takes `--range`

**Severity:** Minor
**Location:** `scripts/override-log-prefilter.py:175-178, 190`
**Move:** 2 (naming/flags against the grain)
**Confidence:** Medium
**Legibility-target:** for-author

Precedent: `--repo` beside `--range` used in `scripts/lite-review.py:191-192`, `scripts/cross-model-review.py:396-397`, `scripts/canon-instance.py:231`

**Evidence:**
```
scripts/override-log-prefilter.py:176-178:     ap.add_argument("--range", required=True, dest="rng")
    ap.add_argument("--log")
    ap.add_argument("--branch")
scripts/override-log-prefilter.py:190:         top = git(["rev-parse", "--show-toplevel"], os.getcwd()).strip()
scripts/lite-review.py:191-192:     ap.add_argument("--repo", default=".", help="path to the git repo (read-only use)")
    ap.add_argument("--range", dest="rev_range", required=True,
```

The script locates the repo from the cwd, which is how the bash scripts do it (`build-loop.sh:1141`), but not how its Python siblings that read a `--range` do it. For the current caller this works, since Step 3.5 runs at the repo root. Once the call moves to `~/.claude/scripts/` (F1), a reviewer that runs from elsewhere, such as a worktree-less orchestrator, has no flag to point it at the repo.

**Recommendation:** Add `--repo` (default `.`), matching lite-review, and use it for `rev-parse --show-toplevel`.

#### F5. SKILL.md describes the row prefix as `L<line> <rule>`, but the script prints a comma-joined list

**Severity:** Minor
**Location:** `skills/code-review/SKILL.md:173`; `scripts/override-log-prefilter.py:13, 213`
**Move:** 3 (documentation drift), 7 (asymmetry)
**Confidence:** High
**Legibility-target:** for-author

**Evidence:**
```
skills/code-review/SKILL.md:173: … verbatim after `L<line> <rule>`; …
scripts/override-log-prefilter.py:13: Each row printed is verbatim after `L<line> <rules> `. A row is printed if it:
scripts/override-log-prefilter.py:213:     out = [f"L{n} {','.join(tags)} {row}" for n, row, tags in tagged if tags]
```

A row reached by several rules prints as `L812 path,mention,ident | …`. The model reading Step 3.5 is told to expect one rule word, and the docstring says `<rules>`. Nothing breaks, but the two descriptions of the same contract disagree.

**Recommendation:** In SKILL.md, write `L<line> <rules>` (comma-separated rule names).

#### F6. The rule tags are named differently from Step 3.5's match rules, and the mapping is not stated where the model reads it

**Severity:** Informational
**Location:** `scripts/override-log-prefilter.py:13-26`; `skills/code-review/SKILL.md:173-176`
**Move:** 2 (naming against the grain)
**Confidence:** Medium
**Legibility-target:** for-author

No existing precedent in `skills/code-review/SKILL.md` and `scripts/` (searched for an existing row-tag vocabulary; Step 3.5's rule names are the only neighbours). Severity is downgraded one tier from Minor because no precedent exists.

**Evidence:**
```
skills/code-review/SKILL.md:174: 1. **Location match.** …
skills/code-review/SKILL.md:175: 2. **Category match.** …
skills/code-review/SKILL.md:176: 3. **Substantive match.** …
scripts/override-log-prefilter.py:16:   subsystem  names a file in a changed file's directory (the category rule),
scripts/override-log-prefilter.py:21:              or a snake_case word on a changed code line (substantive rule)
```

The tags `path`, `subsystem` and `ident` correspond to Location, Category and Substantive, but that mapping lives only in the script's docstring. SKILL.md says "the script's header lists the rules", and once the script is installed elsewhere (F1) the model has no repo path to read that header from. `--help` doesn't show it either (F7). `mention`, `branch`, `commit` and `nopath` have no Step 3.5 counterpart, which is fine but goes unexplained to the model.

**Recommendation:** Either name the tags after the Step 3.5 rules (`location`, `category`, `substantive`), or add a one-line tag→rule key to SKILL.md Step 3.5.

#### F7. `--help` prints only the first docstring line and shows the metavar `RNG`

**Severity:** Minor
**Location:** `scripts/override-log-prefilter.py:175-176`
**Move:** 2 (help/usage convention)
**Confidence:** High
**Legibility-target:** for-author

Precedent: `description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter` used in `scripts/canon-instance.py:229-230`, `scripts/lite-review.py:189-190`, `scripts/cross-model-review.py:395`

**Evidence:**
```
scripts/override-log-prefilter.py:175:     ap = argparse.ArgumentParser(description=__doc__.split("\n", 1)[0])
scripts/override-log-prefilter.py:176:     ap.add_argument("--range", required=True, dest="rng")
```
Observed `--help`: `usage: override-log-prefilter.py [-h] --range RNG [--log LOG]`

The siblings print their full header on `--help`. This one drops the rule list and the exit-code contract that SKILL.md points readers to, and it advertises `RNG` where its own Usage line says `RANGE`.

**Recommendation:** Use `description=__doc__` with `RawDescriptionHelpFormatter`, and add `metavar="RANGE"` (or `dest="rev_range"`, as the siblings do).

## What Looks Good

- The name `override-log-prefilter.py`, the `--range` flag and the `override-log-prefilter: ` stderr prefix all match the sibling scripts.
- The summary line `# … N of M rows …` maps directly onto `Scan: pre-filter, <N> of <M> rows`. The bats test pins the summary line's exact text (`test/scripts/override-log-prefilter.bats:77`), so the field the rubric copies is under test.
- The failure contract is conservative and documented: every failure exits non-zero with nothing on stdout, Step 3.5 treats any non-zero exit as a reason to read in full, and "no rows" is printed explicitly (`# no row reaches this diff by any rule`), never as silent empty output. This keeps the log from becoming write-only.
- The template change is additive. The `## ↩️ Considered Overrides` heading and table header are unchanged, so `rubric-check.sh` and the existing contract tests are unaffected (22/22 pass).
- The `Scan: full read (…)` form gives a skipped pre-filter an auditable trace, in the same spirit as the "No prior overrides matched" sentinel.

## Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---------|----------|----------|------------|
| 1 | Repo-relative script path in an installed skill; falls back to a full read in every other project | Inconsistent | `skills/code-review/SKILL.md:173` | High |
| 2 | `Scan:` line missing from the golden fixture and the contract test; grammar not stated once | Inconsistent | `skills/code-review/references/rubric.md:118-132`, `test/skills/code-review/rubric-current-format.md:46` | High |
| 3 | Exit codes 1/2 mean the reverse of canon-instance's; python3's missing-file exit is also 2 | Informational | `scripts/override-log-prefilter.py:28-31` | Medium |
| 4 | No `--repo` flag beside `--range`, unlike the Python siblings | Minor | `scripts/override-log-prefilter.py:175-190` | Medium |
| 5 | SKILL.md says `L<line> <rule>`; the script prints a comma-joined `<rules>` | Minor | `skills/code-review/SKILL.md:173`, `scripts/override-log-prefilter.py:213` | High |
| 6 | Rule tags don't share Step 3.5's rule names; the mapping is only in the docstring | Informational | `scripts/override-log-prefilter.py:13-26` | Medium |
| 7 | `--help` drops the header; metavar `RNG` | Minor | `scripts/override-log-prefilter.py:175-176` | High |

## Overall Assessment

The CLI is consistent with its siblings in name, flag spelling and error prefix, and its output contract with Step 3.5 is coherent and fails safe. The real consumer-facing problem is F1: the skill ships into other projects, but SKILL.md calls the script by a path that only exists in claude-workflows and in the branch under review. Every other project therefore silently gets the old full read, with a misleading `Scan:` reason, until the call moves to `~/.claude/scripts/` and the image carries the script. F2 is a fix in place: the fixture and one contract case. F4–F7 are small alignments with sibling conventions. None of these is a breaking change, because the template change is additive and every failure path ends in the old behaviour.

## Goal-Alignment Note
- Success criterion (restated verbatim): A markdown report saved to docs/reviews/api-consistency-review-2026-12-14-override-log-prefilter-pass2.md in that worktree (first line `Commit: 437f11fe`), structured per the api-consistency-reviewer skill.
- Answered: yes. The review covers sibling-CLI consistency, the output contract including the `Scan:` line and the fixture, the installed-skill path, and tag naming.
- Out of scope: the fact-check items already routed; security of running the branch's own copy (noted in F1 only as a convention; hostile authors are out of scope per S1); performance (344 of 1052 rows / 170 KB on this branch's own range).
- Escalate: F1 also needs the image (`/opt/claude-workflows/scripts`) rebuilt before an installed-path call can work. That deploy step is outside this branch.
- Decisions I made: I rated F1 Inconsistent rather than Breaking, because the fallback keeps behaviour correct and only the benefit is lost. I counted the absent `--repo` as a flag finding with a precedent.
