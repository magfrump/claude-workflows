Commit: aa3530c3

# Code Fact-Check Report

**Repository:** claude-workflows (worktree /workspace/.worktrees/wt-2026-12-14-override-log-prefilter)
**Scope:** branch diff `git diff refs/heads/main...HEAD` at aa3530c3 (8 files: `docs/reviews/override-log.md` rows dated 2026-12-14 on `feat/override-log-prefilter`, `docs/working/research-2026-12-14-override-log-prefilter.md`, `scripts/override-log-prefilter.py`, `skills/code-review/SKILL.md`, `skills/code-review/references/rubric.md`, `test/scripts/override-log-prefilter.bats`, `test/skills/code-review/rubric-current-format.md`, `workflows/review-fix-loop.md`) plus the branch's commit messages (`git log refs/heads/main..HEAD`); earlier passes' review reports excluded. Replicate r2 of 3, final confirming pass (iteration 5 of 5).
**Checked:** 2026-12-15
**Total claims checked:** 61
**Summary:** 55 verified, 5 mostly accurate, 0 stale, 0 incorrect, 1 unverifiable

Hallucination-pattern log (`docs/reviews/hallucination-patterns.md`) read first. Two logged classes were compared on every count claim: "a specific measured value quoted from a checked-in artifact set that does not contain it" (the "All 85 tests", "mode1-equiv 33" and "2481 ok" entries) and "a claim read off a function without reading its caller" (the `GIT_CONFIG_COUNT` entry). No claim here matches either. Every count that could be recomputed was recomputed, and every step 1a size came from step 1a's own command.

Legibility-target: each claim carries one. Incorrect, Stale and Mostly accurate are `for-author`. Verified and Unverifiable are `for-orchestrator-synthesis`.

## Execution provenance

Every executed verdict cites one of these runs. The captured output lives in the session scratchpad, `/tmp/claude-1000/s/019119643728/scratchpad/cfc-final-r2-2026-12-15/` (called `$S` below). This pass may write only this report into the repo, so nothing went under `docs/reviews/execution-logs/`. Probes ran in temp repos under `$S/probe/` and `$S/mut/`, built with `GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1`, with git 2.39.5 and Python 3.11.2. Every run used `timeout`. No process was left running.

| ID | Command (cwd) | Exit | Time (UTC) | Output |
|---|---|---|---|---|
| E1 | `bats test/scripts/override-log-prefilter.bats` (worktree root) | 0, `1..6`, 6 ok | 2026-12-15T18:42:09Z | `$S/bats.txt` |
| E2 | the same suite against five mutated copies of the script (`$S/mutate.py`: `text` = `text=True`, `splitlines` = `diff_text.splitlines()`, `notext` = no `--text`, `anyheader` = header test without `not in_hunk`, `noprefix` = no `--src-prefix/--dst-prefix`), plus `text-exact` = 36a87982^'s exact `text=True, encoding="utf-8", errors="replace"` (cwd `$S/mut`) | 1 for each: golden `not ok` | 18:42-18:49Z | `$S/mut/{text,splitlines,notext,anyheader,noprefix,text-exact}.out` |
| E3 | `bash $S/probe/p1.sh` (cwd `$S/probe`): changed lines holding U+2028, U+0085, \x1c-\x1e, \v, CRLF, no newline at end of file, invalid UTF-8; quoted (non-ASCII) and space-holding file names | 0; 12 of 12 rows | ~18:44Z | `$S/probe/p1.out` |
| E4 | `bash $S/probe/p2.sh`: criss-cross history, two merge bases, `--range m1...m2` | 0; 3 of 3 rows; git warns and uses one base | ~18:45Z | `$S/probe/p2.out` |
| E5 | `bash $S/probe/p3.sh`: submodule bump under `diff.submodule=log`, `diff.mnemonicPrefix`, `diff.noprefix`, `color.ui=always` | 0 | ~18:45Z | `$S/probe/p3.out` |
| E6 | `bash $S/probe/p4.sh`: logs holding \f, U+2028, U+0085, \x1c, a lone \r or CRLF in or around rows | per case: 2, or 0 | ~18:46Z | `$S/probe/p4.out` |
| E7 | `bash $S/probe/p6`-style loop (cwd `$S/probe/r4`): `\|---` remainder after U+2028, \f or \r inside a row, and a plain `\|--- ...` line after the header | 0, `0 of 1 rows`, `# no row reaches` | 2026-12-15T18:50:12Z | `$S/probe/p6.out` |
| E8 | `bash $S/probe/p5.sh`: a pure move under `diff.renames=false`; `main...HEAD` vs `main..HEAD` commit counts; zero-row layout; `--help`; `python3 ~/.claude/scripts/override-log-prefilter.py` (installed copy) | 0 / 0 / 0 / 0 / **2** | ~18:49Z | `$S/probe/p5.out` |
| E9 | `PYTHONIOENCODING=ascii python3 scripts/override-log-prefilter.py --range main...HEAD --log $S/probe/log5c.md` (cwd `$S/probe/r5`) | **1** (UnicodeEncodeError after the summary line) | 2026-12-15T18:50:04Z | `$S/probe/crash.out`, `$S/probe/crash.err` |
| E10 | `python3 $S/measure.py <script> $S/log-ec05.md ec055635 40` over the last 40 first-parent merges at ec055635 (3a725bde's script, and the same with `mention` input from `docs/working/` and `docs/roadmap.md` dropped), then the research doc's four measured diffs and `$S/count.py` (row census) on the log at ec055635 (worktree root) | 0 | 2026-12-15T18:53:24Z | `$S/measure.txt` |
| E11 | `python3 scripts/override-log-prefilter.py --range 'c62c12bc^1...c62c12bc^2' --log <log at c62c12bc^2>`; the same on 29eb7c4b and f975ba97 (feat/test-run-resume) with each branch's log; `--range 3a725bde~1500..3a725bde --log $S/log-ec05.md` (worktree root) | 0 | 18:47-18:51Z | `$S/c62b.out`, `$S/29.out`, `$S/trr.out`, `$S/big.out` |
| E12 | `git diff --numstat refs/heads/main...HEAD -- ':(top)' ':(top,exclude)docs/' ':(top,exclude)runs/' ':(top,exclude,glob)test/skills/*/output/**' \| awk ...` (pr-prep step 1a), also for `ec055635...7f10210e` and `ec055635...36a87982` (worktree root) | 0: 402 / 399 / 400 | ~18:47Z | printed in session. The command is deterministic: re-run it to reproduce. |
| E13 | `bats test/skills/code-review-format-contract.bats`, `bats test/skills/code-review-assurance-contract.bats`, `bats test/skills/code-review-format.bats`, `bats -f 'rubric_parse reads the Fact-check runs line' test/scripts/build-loop-check.bats` (worktree root) | 0 each: 22/22, 21/21, 17/17, 1/1 | 18:49-18:51Z | `$S/contract.txt`, `$S/assurance.txt`, `$S/format.txt`, `$S/blc.txt` |

---

## Claim 1: override-log row A5: "Commit b94b69ca's message says the pre-filter prints rows that name 'an edited function' or 'no file'; the `ident` and `nopath` rules ... are narrower (fact-check pass 1 claim 41; rubric A5)"

**Location:** `docs/reviews/override-log.md:1136`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the quoted commit text, the narrower rules as built, and the cited report claim and rubric row. It does not re-litigate the Accepted-immutable disposition (already decided).
**Legibility-target:** for-orchestrator-synthesis

Commit b94b69ca's body reads "prints the override-log rows that name a changed file, its directory, a path the changed lines name, an edited function, the branch or its commits, or no file". The rules as built are narrower. `ident` keeps only names that pass `distinctive()` and come from code files (`scripts/override-log-prefilter.py:99-101`: `if not prose: idents.update(... if distinctive(n))`). `nopath` keeps only rows with no path-like token at all (`:166-167`: `if not tokens: tags.append("nopath")`). The citation holds too: `docs/reviews/code-fact-check-report-2026-12-14-override-log-prefilter-pass1.md:990` is "## Claim 41: commit b94b69ca ...", and rubric row A5 is at `docs/reviews/code-review-rubric-2026-12-14-feat-override-log-prefilter.md:37`.

**Evidence:** commit b94b69ca; `scripts/override-log-prefilter.py:99-101`, `:166-167`; `docs/reviews/code-fact-check-report-2026-12-14-override-log-prefilter-pass1.md:990`

---

## Claim 2: override-log row A16: "Commit 437f11fe's message says 408 of 1052 rows have only their PR ref as a path and are reached by branch, commit or ident; the count is 405 and `mention` reaches them too"

**Location:** `docs/reviews/override-log.md:1137`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the commit text, the 405 count on the log at ec055635, and the fact that `mention` applies to these rows. It does not re-litigate the disposition.
**Legibility-target:** for-orchestrator-synthesis

Commit 437f11fe's body reads "a row whose only path is its PR ref (408 of 1052) is reached by branch, commit or ident or not at all". On the log at ec055635, the row census (E10, `$S/measure.txt`) gives `rows 1052 nopath 3 prref_only 405`. `mention` applies to any row's tokens, the PR ref included (`:158`: `if names_any(tokens, mentions):`). The citation exists at `docs/reviews/code-fact-check-report-2026-12-14-override-log-prefilter-final.md:84`.

**Evidence:** commit 437f11fe; `scripts/override-log-prefilter.py:152`, `:158-159`; E10 `$S/measure.txt`

---

## Claim 3: override-log row A11: "`mention` takes paths from changed lines under `docs/working/` and in `docs/roadmap.md`, `scripts/override-log-prefilter.py:96` (diff_facts); without that input the median output over 40 merges falls from 25.6% to 6.7%"

**Location:** `docs/reviews/override-log.md:1138`
**Type:** Behavioral / Performance / Reference
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers the `:96` citation and a re-derivation of both medians within 0.3 points. It does not establish the exact 25.6/6.7 figures: the performance review's tip and filter were not committed.
**Legibility-target:** for-orchestrator-synthesis

Line `:96` is `mentions |= clean_paths(PATH_RE.findall(text))`, inside `diff_facts` (`:74-102`, read whole). E10 ran the last 40 first-parent merges at ec055635, each as `<m>^1...<m>^2` with its branch, against the log at ec055635. It gives a median of **25.7%** with 3a725bde's script. With `docs/working/` and `docs/roadmap.md` added to the `review_record` exclusion (the counterfactual) it gives **7.0%**. The performance review (`performance-review-2026-12-14-override-log-prefilter-pass2.md:17`, `:101`) states 25.6% and 6.7%. The row's own source is cited correctly: finding 2 at `:181`.

**Evidence:** `scripts/override-log-prefilter.py:93-96`; E10 `$S/measure.txt`; `docs/reviews/performance-review-2026-12-14-override-log-prefilter-pass2.md:101`

---

## Claim 4: override-log row C4: "`skills/code-review/references/override-log.md:58` 'The orchestrator MUST read the log before rendering findings, on every run' does not mention the pre-filter"

**Location:** `docs/reviews/override-log.md:1139`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the line citation and the absence of any pre-filter mention in that file. It does not weigh the Won't-Fix reason.
**Legibility-target:** for-orchestrator-synthesis

Line 58 opens the sentence: `- **Mandatory read in Step 3.5.** The orchestrator MUST read the log before` (it continues on :59). The file holds no "pre-filter" or "prefilter" (`grep -c` gives 0).

**Evidence:** `skills/code-review/references/override-log.md:58-59`

---

## Claim 5: override-log row C6: "The recall check's tallies ... rest on a cases list that was never committed (fact-check Unverifiable, passes 1, 3 and 4; rubric C6)"

**Location:** `docs/reviews/override-log.md:1140`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the three cited Unverifiable verdicts and the research doc's own statement. It does not establish that no copy of the cases list survives anywhere.
**Legibility-target:** for-orchestrator-synthesis

The pass-1 report has Claim 9b with `**Verdict:** Unverifiable` (`code-fact-check-report-...-pass1.md:259-263`). The pass-3 final has Claim 15 Unverifiable (`...-final.md:210-214`). The pass-4 final2 has Claim 13 Unverifiable (`...-final2.md:182-186`). The research doc says "Scratch inputs (cases list, outputs) were in the session scratchpad and were not kept" (`docs/working/research-2026-12-14-override-log-prefilter.md:88`).

**Evidence:** the three report lines above; `docs/working/research-2026-12-14-override-log-prefilter.md:88`

---

## Claim 6: override-log row C8: "Bare file names (`SKILL.md`, `install.sh`) and directory tokens (`docs/`) in a row match any changed path with that name or under that directory, `scripts/override-log-prefilter.py:117` names_any"

**Location:** `docs/reviews/override-log.md:1141`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers `names_any`'s matching for the `path` and `mention` rules. It does not measure the row floor (C8's "about 17 rows").
**Legibility-target:** for-orchestrator-synthesis

`:117-120`: `def names_any(tokens, paths): ... return any(p == b or p.endswith("/" + b) or p.startswith(b + "/") for b in (t.rstrip("/") for t in tokens) if b for p in paths)`. A bare `SKILL.md` matches any `.../SKILL.md`, and `docs/` becomes `docs`, which matches any `docs/...` path.

**Evidence:** `scripts/override-log-prefilter.py:117-120`

---

## Claim 7: override-log row C9: "Exit codes are reversed against `scripts/canon-instance.py`, there is no `--repo` flag, ... `scripts/override-log-prefilter.py:171` main"

**Location:** `docs/reviews/override-log.md:1142`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the exit-code comparison, the argument list and the `:171` citation. It does not weigh the Won't-Fix reason.
**Legibility-target:** for-orchestrator-synthesis

`canon-instance.py`: "It refuses with a named reason (exit 1)" (`:6`) and "Usage errors exit 2." (`:13`). The pre-filter is the reverse: refusals `return 2` (`:208`) and a crash exits 1. `:171` is `def main(argv):`. Its parser declares only `--range`, `--log` and `--branch` (`:174-176`).

**Evidence:** `scripts/canon-instance.py:6`, `:13`; `scripts/override-log-prefilter.py:171-176`, `:206-208`

---

## Claim 8: override-log row C12: "A diff driver's `xfuncname` set in the reviewed checkout changes hunk-header names and narrows `ident` with exit 0, `scripts/override-log-prefilter.py:90`; ... this repo sets no driver, and the header says a driver's funcname line is used"

**Location:** `docs/reviews/override-log.md:1143`
**Type:** Reference / Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the `:90` citation, the repo's `.gitattributes` and local config, and the header wording. It does not establish behaviour under any particular driver.
**Legibility-target:** for-orchestrator-synthesis

`:90` is `m = HUNK_RE.match(line)`. `.gitattributes` holds `* text=auto eol=lf` and `docs/working/** linguist-generated`, with no `diff=` attribute, and `git config --get-regexp '^diff\.'` prints nothing. The header says "(git's funcname line, or a diff driver's; not always the enclosing function)" (`:17-18`).

**Evidence:** `scripts/override-log-prefilter.py:17-18`, `:90`; `.gitattributes:1-2`

---

## Claim 9: override-log row C13: "The rubric's `Scan:` line has no contract test like the one `Fact-check runs:` has, `skills/code-review/references/rubric.md:118`"

**Location:** `docs/reviews/override-log.md:1144`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the line citation and the absence of a contract case. It does not weigh the Defer.
**Legibility-target:** for-author

The finding holds. No case in `test/skills/code-review-format-contract.bats` mentions `Scan` (`rg -n 'Scan' test/skills/*.bats` hits only an unrelated comment at `code-review-assurance-contract.bats:165`). The location is off by two. `rubric.md:118` is the section heading `## ↩️ Considered Overrides`. The `Scan:` line is `:120` (`Scan: pre-filter, 41 of 1052 rows`), and its two-forms sentence is `:131-132`. The api-consistency review the row cites gives `rubric.md:120,131-132`. Precise version: `skills/code-review/references/rubric.md:120` (or `:120`, `:131-132`).

**Evidence:** `skills/code-review/references/rubric.md:118-132`; `docs/reviews/api-consistency-review-2026-12-14-override-log-prefilter-final.md:43`

---

## Claim 10: override-log row C14: "On a range of about 1,500 commits the output (484 KB) is larger than the log (469 KB), `scripts/override-log-prefilter.py:211`"

**Location:** `docs/reviews/override-log.md:1145`
**Type:** Performance / Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the measured range, its size and the output bytes. It does not judge whether such ranges occur in use.
**Legibility-target:** for-author

The output-versus-log comparison reproduces. E11 ran `--range 3a725bde~1500..3a725bde` with the log at ec055635 and printed `1048 of 1052 rows (log 469397 bytes, rows below 483938 bytes) ... 5818 changed paths, 4845 commits`. The range is 1,500 first-parent generations back, which holds **4,845 commits** (`git rev-list --count 3a725bde~1500..3a725bde` = 4845). The performance review says so too: "(5,818 paths, 4,845 commits)". `:211` is the `out = [...]` line that builds the output. Precise version: "on `3a725bde~1500..3a725bde` (4,845 commits, 5,818 paths)".

**Evidence:** E11 `$S/big.out`; `scripts/override-log-prefilter.py:211`; `docs/reviews/performance-review-2026-12-14-override-log-prefilter-final.md:20`

---

## Claim 11: override-log row C15: "`names_any` scans every changed path for each row token: 35.7 s at 5,818 changed paths, `scripts/override-log-prefilter.py:117`"

**Location:** `docs/reviews/override-log.md:1146`
**Type:** Performance / Reference
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers the attribution to the final performance review, the path count and the per-row, per-path loop. It does not establish the 35.7 s figure on this host: E11 took about 17 s wall here, which is host-dependent.
**Legibility-target:** for-orchestrator-synthesis

The performance review records "35.66 s ... (5,818 paths ...)" (`performance-review-...-final.md:20`). E11's summary shows `5818 changed paths`. The loop is `for b in (...tokens) ... for p in paths` (`:119-120`), called once per row (`:154`, `:158`).

**Evidence:** `docs/reviews/performance-review-2026-12-14-override-log-prefilter-final.md:20`; `scripts/override-log-prefilter.py:117-120`; E11 `$S/big.out`

---

## Claim 12: override-log row C16: "Rubric A10's timings and commit 3a725bde's (45 s for 520 idents) could not be reproduced: a replicate measured 12.4 s"

**Location:** `docs/reviews/override-log.md:1147`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers what rubric A10, commit 3a725bde and the pass-4 replicate annotation say. It does not re-measure.
**Legibility-target:** for-author

Rubric A10 says "520 idents took 45 s" (`code-review-rubric-2026-12-14-...md:42`). Commit 3a725bde's body says only "past Python's 512-pattern cache a large diff took 45 s to minutes". It names no 520 idents, so "commit 3a725bde's (45 s for 520 idents)" attributes A10's figure to the commit. The 12.4 s matches final2's replicate annotation, "520 idents took 12.4 s here; host-dependent" (`...-final2.md:206`). Precise version: "Rubric A10's 45 s for 520 idents, and commit 3a725bde's '45 s to minutes', could not be reproduced".

**Evidence:** commit 3a725bde; `docs/reviews/code-review-rubric-2026-12-14-feat-override-log-prefilter.md:42`; `docs/reviews/code-fact-check-report-2026-12-14-override-log-prefilter-final2.md:196-206`

---

## Claim 13: Research doc: "Default branch at ec055635; the log is 469,397 bytes, 1,052 rows, read whole at `skills/code-review/SKILL.md:173`"

**Location:** `docs/working/research-2026-12-14-override-log-prefilter.md:3`
**Type:** Configuration / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the figures at ec055635. It does not cover today's log (474,913 bytes and 1,064 rows on main; 475,915 bytes and 1,068 rows at HEAD), which the doc does not claim.
**Legibility-target:** for-orchestrator-synthesis

E10's census of `git show ec055635:docs/reviews/override-log.md` gives `bytes 469397 rows 1052`. At ec055635, `SKILL.md:173` is "Read `docs/reviews/override-log.md` in full **before** rendering any findings."

**Evidence:** E10 `$S/measure.txt`; `git show ec055635:skills/code-review/SKILL.md` line 173

---

## Claim 14: Research doc: "`docs/roadmap.md` ... (line 54 ...) and eight token-saving Ideas filed 2026-12-09 (lines 142-149; the roadmap's intro line says seven)"

**Location:** `docs/working/research-2026-12-14-override-log-prefilter.md:8`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the roadmap at ec055635, the doc's stated base. It does not hold for the roadmap at HEAD: after the 77169d2f merge of main the lines are 53 and 151-158.
**Legibility-target:** for-orchestrator-synthesis

At ec055635: `:54` "**Agent: pre-filter the override log instead of reading it whole** (filed 2026-12-14, triage A6)", `:140` "Seven token-saving Ideas, filed 2026-12-09", and `:142-149` hold eight "(owner, 2026-12-09, token brainstorm)" items.

**Evidence:** `git show ec055635:docs/roadmap.md` lines 54, 140, 142-149

---

## Claim 15: Research doc: "16 rows have more than six cells because a cell holds a `|` (11 escaped, 5 bare) ... Three rows hold no path-like token at all; 405 more name no path outside their PR ref"

**Location:** `docs/working/research-2026-12-14-override-log-prefilter.md:21`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the log at ec055635, using the script's own `PATH_RE`/`clean_paths` and splitting on `|`. It does not cover later logs (408 PR-ref-only rows on main and HEAD).
**Legibility-target:** for-orchestrator-synthesis

E10 prints `nopath 3 prref_only 405 ... >6cells 16 esc 11 bare 5`.

**Evidence:** E10 `$S/measure.txt`, `$S/count.py`

---

## Claim 16: Research doc invariants: "`test/skills/code-review-assurance-contract.bats:235` still passes"; "Both deliverables still cite matching rows or the sentinel (`test/skills/code-review-format.bats`)"; "every refusal exits 2 with a stderr line naming the gap, a crash exits 1"

**Location:** `docs/working/research-2026-12-14-override-log-prefilter.md:25-28`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the two suites passing at HEAD, line 235 sitting inside the Accepted-immutable case, refusals exiting 2 with stderr, and a crash exiting 1. It does not cover the H2 sentence's broader "never '0 rows'" reading (see Claim 39b).
**Legibility-target:** for-orchestrator-synthesis

`code-review-assurance-contract.bats:235` is the `grep -qE 'read-only with respect to the log\*\* ... Accepted-immutable'` line of `@test "Accepted-immutable is a valid override verdict ..."` (`:229-236`). E13 gives `ok 21` for that case, 21/21 overall, and 17/17 for `code-review-format.bats`. E1's two `refuses` cases pass (exit 2, empty stdout, stderr line). E9 shows a crash exiting 1.

**Evidence:** `test/skills/code-review-assurance-contract.bats:229-236`; E13 `$S/assurance.txt`, `$S/format.txt`; E1; E9

---

## Claim 17: Research doc recall-check tallies: "16 of the 31 citations ... September or October", "8 of 31 citations were reached only by the other rules", "30 of 31 cited rows", "median 33.5%, mean 31.2%, range 11.3% to 51.9%", "none of the 30 by `nopath`"

**Location:** `docs/working/research-2026-12-14-override-log-prefilter.md:43-46`, `:78`, `:82-84`, `:108`
**Type:** Reference / Performance
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Re-derived the one named miss and the one named late find. It does not re-derive the 31-citation tallies or the 14-case aggregates, because the cases list was not committed (already Deferred: override-log row C6).
**Legibility-target:** for-orchestrator-synthesis

The two named cases check out. The `feat/run-tests-jobs` 2026-09-30 `/proc` scan row is not printed on f975ba97 (feat/test-run-resume) with that branch's log: E11, `grep -c 'feat/run-tests-jobs'` in `$S/trr.out` is 3, but `grep 'proc scan'` finds nothing. The 2026-12-08 rubric marks the row "Not applicable." (`code-review-rubric-2026-12-08-feat-test-run-resume.md:96`). The rest needs the uncommitted cases list.

**Evidence:** E11 `$S/trr.out`; `docs/reviews/code-review-rubric-2026-12-08-feat-test-run-resume.md:96`

---

## Claim 18: Research doc: "`land`, `check` and `names` are function names here too, and each matched 36 to 116 rows"

**Location:** `docs/working/research-2026-12-14-override-log-prefilter.md:56`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers whole-word `[\w-]+` matches on the log at ec055635. It does not check the "function names here" half beyond the bats fixture's `check()`.
**Legibility-target:** for-orchestrator-synthesis

The same `[\w-]+` token match `row_tags` uses (`:160`) gives land 36, check 89, names 116 on the ec055635 log (session run, same method as E10).

**Evidence:** `scripts/override-log-prefilter.py:160`; `$S/log-ec05.md`

---

## Claim 19: Research doc: "`nopath`: a row with no path-like token at all (3 rows) ... (405 rows, 158 KB) ... would add about a third of the log to every run"

**Location:** `docs/working/research-2026-12-14-override-log-prefilter.md:58`
**Type:** Configuration / Performance
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the log at ec055635. It treats the 158 KB as an upper bound on added output, since some of those rows are already printed by other rules.
**Legibility-target:** for-orchestrator-synthesis

E10: `prbytes 157830` (row bytes plus newline). 157,830 / 469,397 = 33.6%.

**Evidence:** E10 `$S/measure.txt`

---

## Claim 20: Research doc measurement table (184/96,032/20.5%; 108/52,866/11.3%; 262/133,965/28.5%; 326/162,531/34.6%; 19, 17, 66, 5 paths)

**Location:** `docs/working/research-2026-12-14-override-log-prefilter.md:73-76`
**Type:** Performance
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers all four rows with today's script and the 7f10210e script, both against the log at ec055635. It does not cover other logs.
**Legibility-target:** for-orchestrator-synthesis

E10 and E11 reproduce every figure exactly: `184 of 1052 rows (... rows below 96032 bytes) ... 19 changed paths`, `108 ... 52866 ... 17`, `262 ... 133965 ... 66`, `326 ... 162531 ... 5` (range `ec055635...7f10210e`). The shares are 20.46%, 11.26%, 28.54% and 34.63% (python3).

**Evidence:** E10 `$S/measure.txt`

---

## Claim 21: Research doc: "At about 117k tokens ... about 39k at the median, saving about 78k"; "the c62c12bc diff, 11 paths including `scripts/build-loop.sh` and `scripts/dev-cycle.sh`: 259 rows tagged `path`"

**Location:** `docs/working/research-2026-12-14-override-log-prefilter.md:78`
**Type:** Performance
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the arithmetic and the c62c12bc count with the log as that branch left it, the doc's stated basis. It does not cover the count against the ec055635 log, which is 260.
**Legibility-target:** for-orchestrator-synthesis

117 × 0.335 = 39.2 and 117 − 39.2 = 77.8. `git diff --name-only c62c12bc^1...c62c12bc^2` lists 11 paths, `scripts/build-loop.sh` and `scripts/dev-cycle.sh` among them. E11 with the log at c62c12bc^2 gives `grep -cE '^L[0-9]+ path'` = 259.

**Evidence:** E11 `$S/c62b.out`

---

## Claim 22: Research doc: "C15 ... (`override-log.md:1122`, PR ref `feat/first-open-host-tool`, 'rubric C15'), which the script prints on 29eb7c4b by `path` and `mention`"

**Location:** `docs/working/research-2026-12-14-override-log-prefilter.md:86`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the line, the PR ref and the tags at HEAD's script, with both the ec055635 and the 29eb7c4b^2 logs. It does not cover the original keyword-search miss.
**Legibility-target:** for-orchestrator-synthesis

E11: `L1122 path,mention | 2026-12-09 | \`feat/first-open-host-tool\` | Advisory names inside a worktree ...` with both logs.

**Evidence:** E11 `$S/29.out`

---

## Claim 23: Research doc "Failure-pattern skip: the fix commits repeat known patterns: unread input reported as no match (FP-070/FP-120: changed paths the patch parse missed, diff config that hid the prefixes or marked files binary, a content line read as a file header, a table line above the header), and a rule narrower than its description (nopath)"

**Location:** `docs/working/research-2026-12-14-override-log-prefilter.md:93`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the enumeration against the branch's fix commits. It does not judge whether a new FP entry was warranted.
**Legibility-target:** for-author

Each listed shape maps to a fix commit: R2 (437f11fe), R3 (5789b3ff), R4 and R5 (1ed1641f), and A6/A13 (5789b3ff, 1ed1641f). R1 is the nopath rule. The list leaves out the latest fix commit's shape. 36a87982 fixed "a form feed or a stray \r inside a changed line split it, so the rest lost its +/- prefix and was skipped with exit 0" (R6), the same FP-070/FP-120 class, and aa3530c3 edited this doc after 36a87982 without adding it. Precise version: add "a changed line split at a form feed or stray \r (R6)" to the parenthesis. FP-039, FP-070 and FP-120 exist at `docs/failure-patterns.md:181`, `:212` and `:262` with the cited symptoms.

**Evidence:** commits 437f11fe, 5789b3ff, 1ed1641f, 36a87982; `docs/failure-patterns.md:181`, `:212`, `:262`

---

## Claim 24: Research doc: "over the last 40 merges the output median is 25.6% of the log ... Dropping that `mention` input alone would bring the median to 6.7% (the performance review's counterfactual; its filter is not committed)"

**Location:** `docs/working/research-2026-12-14-override-log-prefilter.md:94`
**Type:** Performance / Reference
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers the attribution and an independent re-derivation within 0.3 points (25.7%, 7.0%). It does not establish the exact figures, whose tip and filter were not committed.
**Legibility-target:** for-orchestrator-synthesis

As Claim 3: E10 gives median 25.7% and counterfactual 7.0%. The doc correctly attributes both figures to the pass-2 performance review and says its filter is not committed.

**Evidence:** E10 `$S/measure.txt`; `docs/reviews/performance-review-2026-12-14-override-log-prefilter-pass2.md:17`, `:101`

---

## Claim 25: Research doc: "The installed skill reaches the script at `~/.claude/scripts/` (a link to the root-owned `/opt/claude-workflows/scripts`), so the saving starts only once an image built after this merge is installed; until then the missing file exits non-zero and Step 3.5 reads the log in full."

**Location:** `docs/working/research-2026-12-14-override-log-prefilter.md:95`
**Type:** Architectural / Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the symlink, the install path that stages `scripts`, and the current exit code of the missing copy. It does not establish when an image will be rebuilt.
**Legibility-target:** for-orchestrator-synthesis

`ls -la ~/.claude/scripts` shows `/home/node/.claude/scripts -> /opt/claude-workflows/scripts`, and that directory holds no `override-log-prefilter.py`. `devcontainer-config/install.sh:146` has `CLAUDE_HOME_SRC=(global-instructions/CLAUDE.md skills workflows guides patterns hooks scripts)`, and `assemble` extracts those from the committed HEAD (`:348`). The Dockerfile has `COPY claude-home/ /opt/claude-workflows/` (`:508`) and makes `*.py` 0555 (`:528`). `link-claude-home.sh:50` has `ENTRIES=(skills workflows guides patterns hooks scripts CLAUDE.md)`. E8: `python3 ~/.claude/scripts/override-log-prefilter.py` prints `can't open file ...` and exits **2**.

**Evidence:** `devcontainer-config/install.sh:146`, `:340-348`; `devcontainer-config/Dockerfile:508`, `:525-528`; `devcontainer-config/link-claude-home.sh:43-50`; E8 `$S/probe/p5.out`

---

## Claim 26: Research doc: "`git diff A...B` and `git rev-list A...B` differ: rev-list needs `--right-only`, or it lists the base side's commits too."

**Location:** `docs/working/research-2026-12-14-override-log-prefilter.md:98`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a fixture with one commit on each side. It does not cover multiple merge bases (see Claim 39c).
**Legibility-target:** for-orchestrator-synthesis

In E8, `git rev-list main...HEAD | wc -l` gives 2, and the script's summary for `main...HEAD` gives `1 commits`.

**Evidence:** E8 `$S/probe/p5.out`; `scripts/override-log-prefilter.py:197-199`

---

## Claim 27: Research doc: "The default `git diff` hunk header names a function only when the hunk starts below its definition line; a definition inside the context lines is seen only if that line changed."

**Location:** `docs/working/research-2026-12-14-override-log-prefilter.md:102`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers git's default funcname rule as the golden fixture exercises it: `do_thing` is reached only through the hunk header, and `check()` is a definition on a changed line. It does not cover diff drivers.
**Legibility-target:** for-orchestrator-synthesis

E1's golden case keeps `L14 ident` (`do_thing`), whose body changes "below its own line, so only the hunk header names it" (`test/scripts/override-log-prefilter.bats:30-31`). `diff_facts` reads only hunk-header text (`:91-92`) and `+`/`-` lines (`:93-94`), never context lines.

**Evidence:** `scripts/override-log-prefilter.py:90-101`; `test/scripts/override-log-prefilter.bats:30-32`; E1

---

## Claim 28: Research doc: "about 145 mention a fact-check and 48 a commit message"

**Location:** `docs/working/research-2026-12-14-override-log-prefilter.md:108`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the 405 PR-ref-only rows at ec055635, matched case-insensitively on "fact-check" and the literal "commit message". Looser patterns for commit messages give 64-66.
**Legibility-target:** for-orchestrator-synthesis

`$S/count2.py`: `fact-check 145`, `commit message 48`.

**Evidence:** `$S/count2.py` run on `$S/log-ec05.md`

---

## Claim 29: Research doc option [2]: "about 158 KB (40k tokens) more per run ... the saving falls from about two thirds to about a third"; "[2] gives back about half the saving"

**Location:** `docs/working/research-2026-12-14-override-log-prefilter.md:108`, `:113`
**Type:** Performance
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the arithmetic as an upper bound. It does not account for overlap with rows already printed.
**Legibility-target:** for-orchestrator-synthesis

157,830 / 469,397 × 117k ≈ 39.3k tokens. Saving at the median is 1 − 0.335 = 66.5%. Minus 33.6% leaves 32.9%, about half.

**Evidence:** E10 figures; research doc `:78`

---

## Claim 30: Script header rule descriptions (path, subsystem, mention, ident, branch, commit, nopath)

**Location:** `scripts/override-log-prefilter.py:10-23`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each description against `row_tags` (`:149-168`, read whole) and `diff_facts` (`:74-102`, read whole), plus the golden fixture and probes. Residues: `subsystem` fires only when `path` did not (`elif`, `:156`) and only for slash-holding tokens, so bare names and repo-root files never reach it. `mention` takes paths only from `+`/`-` lines, not hunk headers. "Code file" means any extension outside `PROSE_EXT` (`:53`). `commit` matches only lowercase 7-40 hex tokens (`SHA_RE`, `:46`).
**Legibility-target:** for-orchestrator-synthesis

`path`: `names_any(tokens, paths)` (`:154`), with `--no-renames` making both rename sides changed paths (`:192`). `subsystem`: `"/" in t.rstrip("/") and os.path.dirname(t) in dirs` with `dirs = {dirname(p)} - RECORD_DIRS - {""}` (`:156`, `:204`), and `RECORD_DIRS = {"docs/working", "docs/working/briefs", "docs/reviews"}` (`:39`). `mention`: collected only when `not review_record` (`:95-96`), where `review_record = name[2:].startswith(REVIEW_DIR)` (`:88`). `ident`: `if not prose:` over hunk-header or changed-line text, filtered by `distinctive` (`:99-101`). `branch`: `cells[2].strip().strip("\`") == branch` (`:162`). `commit`: `c.startswith(sha) for sha in SHA_RE.findall(row) for c in commits` (`:164`). `nopath`: `if not tokens` (`:166`). E1's golden case pins one kept row per rule and the dropped rows (`k`'s plain `check`, `j`'s docs/reviews mention, `i`'s record-dir sibling, `h` unrelated).

**Evidence:** `scripts/override-log-prefilter.py:39-55`, `:74-102`, `:149-168`, `:192`, `:204`; E1; E3

---

## Claim 31: Script header: "A row whose only path is its PR ref (405 of 1052 on 2026-12-14) is reached by the other rules or not at all"

**Location:** `scripts/override-log-prefilter.py:21-23`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the log on main on 2026-12-14 (ec055635). The figure is dated: main's log now has 408 of 1064.
**Legibility-target:** for-orchestrator-synthesis

E10: `rows 1052 ... prref_only 405` at ec055635.

**Evidence:** E10 `$S/measure.txt`

---

## Claim 32: Script header: "Each row printed is verbatim after `L<line> <rules> `"

**Location:** `scripts/override-log-prefilter.py:9`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers today's log, which holds no \f, \v, \x1c-\x1e, U+0085, U+2028/9 or lone \r (counted 0 each). It does not hold for a log with such a character above a row. `read_rows` numbers lines by `str.splitlines()` (`:126`), so in E6 `ls_prose_above` the row on newline-counted line 7 prints as `L9`, and a row holding one prints only the part before it (when the remainder is blank or starts `|---`, see Claim 39b).
**Legibility-target:** for-orchestrator-synthesis

`:211`: `out = [f"L{n} {','.join(tags)} {row}" ...]`, with `n = i + 1` from `read_rows` (`:143`). The E1 golden case compares printed rows with the log lines byte for byte.

**Evidence:** `scripts/override-log-prefilter.py:123-146`, `:211`; E1; E6 `$S/probe/p4.out`

---

## Claim 33: Script header: "Exit 0: a `#` summary line (and `# no row reaches...` if none), the table header, the rows; --help also exits 0."

**Location:** `scripts/override-log-prefilter.py:24-25`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the zero-row and non-zero-row layouts and `--help`. "The table header" is the header line and its separator line.
**Legibility-target:** for-orchestrator-synthesis

E8, zero rows: `# override-log-prefilter: 0 of 1 rows ...`, `# no row reaches this diff by any rule`, `| Date | PR ref | ...`, `|---|...`, exit 0. `--help`: exit 0, usage and the docstring (`RawDescriptionHelpFormatter`, `:172-173`; `if exc.code == 0: return 0`, `:180-181`).

**Evidence:** `scripts/override-log-prefilter.py:172-183`, `:209-220`; E8 `$S/probe/p5.out`

---

## Claim 34: Script header: "a crash exits 1"

**Location:** `scripts/override-log-prefilter.py:28`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers an uncaught exception after the summary line was printed. In that case the first stdout line IS the summary, so only the non-zero exit triggers Step 3.5's fallback. Step 3.5 checks both conditions, so this is covered.
**Legibility-target:** for-orchestrator-synthesis

E9: `PYTHONIOENCODING=ascii` on a printed row holding 🟢 raises `UnicodeEncodeError` at `sys.stdout.write(body)` (`:219`). The process exits **1**, and `crash.out`'s first line is the summary.

**Evidence:** E9 `$S/probe/crash.out`, `$S/probe/crash.err`; `scripts/override-log-prefilter.py:213-219`

---

## Claim 35: Comment: "Bytes: text mode would turn a stray \r inside a line into a newline."

**Location:** `scripts/override-log-prefilter.py:64`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `subprocess.run(text=True)`'s universal-newline translation, the pre-fix form included. It does not claim text mode has no other effect (it also normalises \r\n).
**Legibility-target:** for-orchestrator-synthesis

E2 `text-exact` restores 36a87982^'s `text=True, encoding="utf-8", errors="replace"` and keeps `split("\n")`. The golden case then fails with `7 of 12 rows`, losing the mention row whose `hooks/guard.py` follows the `\r`. `:65` runs `subprocess.run(["git", *args], cwd=cwd, capture_output=True)` and `:71` returns `res.stdout.decode(errors="replace")`.

**Evidence:** `scripts/override-log-prefilter.py:62-71`; E2 `$S/mut/text-exact.out`

---

## Claim 36: `diff_facts` docstring: "Changed paths come from --name-only, which also lists binary, mode-only and quoted names."

**Location:** `scripts/override-log-prefilter.py:75-77`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers binary, rename and quoted (non-ASCII) names. Mode-only was not separately executed: static, from `--name-only` semantics.
**Legibility-target:** for-orchestrator-synthesis

E1 case 4 gives `3 changed paths` (rename sides plus `blob.bin`). E3 gives `8 changed paths`, including `scripts/café.py`, whose content-diff header is quoted (`+++ "b/scripts/caf\303\251.py"`), and `scripts/a b.py`. `-z` output is split on NUL (`:192-193`).

**Evidence:** `scripts/override-log-prefilter.py:192-193`; E1; E3 `$S/probe/p1.out`

---

## Claim 37: Comment: "not splitlines(): \f or \r inside a line"

**Location:** `scripts/override-log-prefilter.py:80`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers \f and \r, plus the other `str.splitlines` separators (\v, \x1c-\x1e, U+0085, U+2028/9), which E3 shows are now kept inside the line. It does not cover the log reader, which still uses `splitlines()` (Claims 32, 39b).
**Legibility-target:** for-orchestrator-synthesis

E2 `splitlines` (bytes kept, `splitlines()` restored) fails golden with `7 of 12 rows`. E3 reaches all six separator rows by `mention`.

**Evidence:** `scripts/override-log-prefilter.py:80`; E2 `$S/mut/splitlines.out`; E3 `$S/probe/p1.out`

---

## Claim 38: Comments: `# file header, not "-- x"` and `# git quotes unusual names`

**Location:** `scripts/override-log-prefilter.py:84-85`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers headers before the first hunk, content lines starting `-- `/`++ `, quoted names and names with a trailing tab (space-holding names). It does not cover a name ending in an escaped quote, which only flips `prose` and so widens output.
**Legibility-target:** for-orchestrator-synthesis

E2 `anyheader` (dropping `not in_hunk`) fails golden. E3 shows `+++ b/scripts/a b.py^I` and a quoted `+++ "b/scripts/caf\303\251.py"`. The `ident` rows from both files are reached, because `.strip().strip('"')` (`:85`) leaves `b/...py`.

**Evidence:** `scripts/override-log-prefilter.py:84-89`; E2 `$S/mut/anyheader.out`; E3 `$S/probe/p1.out`

---

## Claim 39a: "Exit 2 (bad arguments or range, git failed, an empty diff, an unreadable log, a table line above the header ...)" and "the caller reads the log in full, as on exit 1"

**Location:** `scripts/override-log-prefilter.py:25-28`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each listed refusal (E1 cases 5-6: empty diff, bad/option-like/one-revision range, no arguments, missing/headless/tableless/non-UTF-8 log, misplaced row, undated row) and the installed-copy-missing exit 2 (E8). "Unreadable log" here also covers the missing `## Entries` heading and the missing `| Date |` header.
**Legibility-target:** for-orchestrator-synthesis

E1 cases 5 and 6 pass `refuses()`: exit 2, empty stdout, stderr naming the gap. The code paths are `:185-186`, `:62-70`, `:202-203` and `:123-145`, all raising `PrefilterError`, which becomes `return 2` (`:206-208`).

**Evidence:** `scripts/override-log-prefilter.py:62-70`, `:123-146`, `:184-208`; E1 `$S/bats.txt`

---

## Claim 39b: "an undated table line" exits 2, and "Unread input is never 'no rows' (FP-070, FP-120)", for the log side

**Location:** `scripts/override-log-prefilter.py:27-28`, `:139-143`; also restated at `docs/working/research-2026-12-14-override-log-prefilter.md:28` ("every refusal exits 2") and `:97` ("an undated line in the table exits 2, never '0 rows'")
**Type:** Error-handling / Invariant
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers lines after the table header. It does not cover lines above `## Entries`, which are by design never read, or any diff-side shape (Claim 39c).
**Legibility-target:** for-author

Below the header, `read_rows` skips every line that starts `|---`, whatever it holds: `elif line.strip() and not line.startswith("|---"):` (`:139`). Only lines that pass that test meet the `ROW_RE` refusal (`:140-142`). So an undated table line starting `|---` is skipped with exit 0. Because the log is split with `str.splitlines()` (`:126`), the same happens to the part of a row after an in-row \f, \v, \x1c-\x1e, U+0085, U+2028/9 or lone \r when that part starts `|---`. E7, four cases, all with the only matching path (`scripts/t.sh:4`) in the skipped text, each print `0 of 1 rows` and `# no row reaches this diff by any rule`, exit 0:
- a plain ASCII line `|--- stray \`scripts/t.sh:4\` |` after a row;
- `... \`other/u.sh\`` + U+2028 + `|--- and \`scripts/t.sh:4\` | ...` (likewise with \f, and with \r).

In-row separators followed by other text are refused (E6: `:8 is not a dated table row`, exit 2). A blank remainder is harmless. Today's log holds no such line or character, and every shape needs a malformed line, so the practical exposure is small. But the "never" is unqualified. Precise version: "an undated table line (other than one starting `|---`, which is read as the separator)". The cheap closing alternatives are to accept only the separator line directly after the header, or to split the log on `\n` like the diff.

**Evidence:** `scripts/override-log-prefilter.py:123-146`; E7 `$S/probe/p6.out`; E6 `$S/probe/p4.out`

---

## Claim 39c: "Unread input is never 'no rows'", for the diff side (R6's fix at `:62-71`, `:80`)

**Location:** `scripts/override-log-prefilter.py:28`, `:62-102`, `:187-200`
**Type:** Error-handling / Invariant
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers the shapes probed with git 2.39.5:
- changed lines holding \f, \r, \v, \x1c-\x1e, U+0085, U+2028;
- CRLF files, no final newline, invalid UTF-8 (`decode(errors="replace")` keeps the ASCII paths);
- quoted and space-holding names;
- `-- `/`++ ` content;
- `diff.noprefix`, `diff.mnemonicPrefix`, `color.ui=always`, `-diff` attributes;
- a pure move under `diff.renames=false`;
- a criss-cross `A...B`, where git warns and uses one base, so no combined `diff --cc` output appears;
- a submodule under `diff.submodule=log`.

It does not establish behaviour for git versions that emit a combined diff for `A...B` with multiple merge bases, or for a diff driver's `xfuncname` (already Won't-Fix, C12). It does not reach paths inside a submodule's log lines: those are not this repo's changed lines, and the submodule path still reaches `path` through `--name-only`.
**Legibility-target:** for-orchestrator-synthesis

E3 reaches all 12 planted rows (`12 of 12 rows`), E4 all 3, and E5 the submodule path (`L7 path`) and the code ident. `diff --cc` headers would not match `diff --git ` (`:81`) and `@@@` would not match `HUNK_RE` (`:55`), but git 2.39 does not produce them for these ranges (E4: `warning: m1...m2: multiple merge bases, using 904045cf...`).

**Evidence:** `scripts/override-log-prefilter.py:55`, `:62-102`, `:187-200`; E3 `$S/probe/p1.out`; E4 `$S/probe/p2.out`; E5 `$S/probe/p3.out`

---

## Claim 40: `distinctive` docstring: "a name needs 4+ characters, one of _, -, a digit or an inner capital, and to be outside COMMON_IDENTS"

**Location:** `scripts/override-log-prefilter.py:106-108`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the predicate. It does not cover which names reach it (the NAME_RES patterns, Claim 30).
**Legibility-target:** for-orchestrator-synthesis

`:109-110`: `return (len(name) >= 4 and name not in COMMON_IDENTS and bool(re.search(r"[_\-0-9]|.[A-Z]", name)))`.

**Evidence:** `scripts/override-log-prefilter.py:54`, `:105-110`

---

## Claim 41: Comment: "--no-renames: a renamed file is its old and its new path."

**Location:** `scripts/override-log-prefilter.py:191`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the `--name-only` call. It does not cover the content diff, which uses `-M` (Claim 42).
**Legibility-target:** for-orchestrator-synthesis

E1 case 4: `git mv scripts/other.sh scripts/moved.sh` gives `3 changed paths`, and `L13 path` (the old name) is printed.

**Evidence:** `scripts/override-log-prefilter.py:191-193`; E1

---

## Claim 42: Comment: "Diff config is input: fixed prefixes, no textconv, all text; -M: a move is no edit."

**Location:** `scripts/override-log-prefilter.py:194-196`
**Type:** Behavioral / Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each flag. Fixed prefixes and `--text` are shown by E2 mutations. `-M` is shown under `diff.renames=false`. `--no-textconv` is static.
**Legibility-target:** for-orchestrator-synthesis

E2 `noprefix` and `notext` each fail golden. E8: a pure move of a file holding `kk/moved.sh` and `def moved_func_x`, run under `diff.renames=false`, yields neither `mention` nor `ident` (only `nopath` rows print).

**Evidence:** `scripts/override-log-prefilter.py:194-196`; E2 `$S/mut/noprefix.out`, `$S/mut/notext.out`; E8 `$S/probe/p5.out`

---

## Claim 43: Comment: "A...B lists both sides' commits unless asked for the right side only."

**Location:** `scripts/override-log-prefilter.py:197`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `rev-list` on three-dot ranges. Two-dot ranges get no `--right-only`, correctly.
**Legibility-target:** for-orchestrator-synthesis

As Claim 26: `git rev-list main...HEAD` gives 2, and the script's `main...HEAD` summary gives `1 commits`.

**Evidence:** `scripts/override-log-prefilter.py:197-199`; E8

---

## Claim 44: SKILL.md: "Scan `docs/reviews/override-log.md` during Step 3.5 of 'Before You Begin' (through its pre-filter script)"

**Location:** `skills/code-review/SKILL.md:73`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the step's placement and its use of the script. The line does not repeat Step 3.5's full-read fallbacks; Step 3.5 owns them.
**Legibility-target:** for-orchestrator-synthesis

`## Before You Begin` is at `:93`, and `### Step 3.5: Scan the override log ...` at `:171`. Step 3.5 calls the script.

**Evidence:** `skills/code-review/SKILL.md:73`, `:93`, `:171-173`

---

## Claim 45: SKILL.md Step 3.5: what the script prints ("a `#` summary line, the table header, and each row its mechanical rules tie to the diff (...), verbatim after `L<line> <rules>`, ... (and a `# no row reaches this diff by any rule` line when none does) ... It never writes the log.")

**Location:** `skills/code-review/SKILL.md:173`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the output layout, the summary-line prefix, the no-row line and the no-write property. The rule summary is a gloss that defers to the script header ("the script's header lists the rules"). It does not say paths are taken only from changed lines (not hunk headers) or names only from code files.
**Legibility-target:** for-orchestrator-synthesis

E8's zero-row run and E1's golden run match the described layout. The script opens the log only for reading (`open(log_path, encoding="utf-8")`, `:125`), and the golden case compares `git hash-object` before and after.

**Evidence:** `scripts/override-log-prefilter.py:125`, `:211-219`; `test/scripts/override-log-prefilter.bats:72`, `:78`; E1; E8

---

## Claim 46: SKILL.md Step 3.5: the installed copy `python3 ~/.claude/scripts/override-log-prefilter.py ... (run from the repository root; never the reviewed branch's own `scripts/` copy ...)`, "a missing installed copy fails the same way"

**Location:** `skills/code-review/SKILL.md:173`
**Type:** Architectural / Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the install chain (install.sh stages `scripts`, the image copies `claude-home/`, link-claude-home.sh links `scripts`) and the missing-copy exit. It does not establish that the next image is built from a commit holding the script.
**Legibility-target:** for-orchestrator-synthesis

As Claim 25. E8 shows the missing installed copy exits 2 with a stderr line and no stdout. The script finds the repository itself (`git rev-parse --show-toplevel` from cwd, `:187`), so "from the repository root" is sufficient, though any directory inside the repository works.

**Evidence:** `devcontainer-config/install.sh:146`; `devcontainer-config/link-claude-home.sh:50`; `scripts/override-log-prefilter.py:187-188`; E8

---

## Claim 47: SKILL.md Step 3.5: "with Step 1's scope as a git range (`main...HEAD` by default, `<sha>..HEAD` on a loop pass, or the `--range` value)"; "Read ... in full instead when the scope is not a git range (`--files`, `--staged`, `--pr`)"

**Location:** `skills/code-review/SKILL.md:173`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers agreement with Step 1's scope forms. A `--range` value that is not `A..B`/`A...B` is refused by the script (exit 2) and falls through.
**Legibility-target:** for-orchestrator-synthesis

Step 1 gives `git diff main...HEAD` (`:100`), `--files`, `--pr`, `--range abc123..def456` and `--staged` (`:104-107`), and the loop-pass scope `<sha>..HEAD` (`:119`).

**Evidence:** `skills/code-review/SKILL.md:95-125`

---

## Claim 48: SKILL.md Step 3.5 fallback: "when the script exits non-zero or its first output line is not its `# override-log-prefilter:` summary (do not pipe it or drop its stderr, which names what it could not read ...)"

**Location:** `skills/code-review/SKILL.md:173`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the script's two signals: every refusal writes stderr and no stdout, and every exit-0 run's first stdout line is the summary. It does not cover exit-0 losses, which the fallback cannot see by construction (Claim 39b).
**Legibility-target:** for-orchestrator-synthesis

E1's `refuses()` asserts `[ -z "$output" ]` and the stderr prefix. The summary is the first `print` (`:213`). E9's crash exits 1 after the summary, and the non-zero exit triggers the fallback.

**Evidence:** `scripts/override-log-prefilter.py:206-219`; `test/scripts/override-log-prefilter.bats:131-137`; E1; E9

---

## Claim 49: SKILL.md Important Reminders: "Step 3.5 reads `docs/reviews/override-log.md` before any findings are rendered (the rows its pre-filter prints, or the whole file where Step 3.5 says to read it in full)"

**Location:** `skills/code-review/SKILL.md:1348-1350`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers consistency with Step 3.5. It does not check "append-only" enforcement.
**Legibility-target:** for-orchestrator-synthesis

The bullet matches Step 3.5's "Read the log's candidate rows **before** rendering any findings" and its full-read conditions (`:173`).

**Evidence:** `skills/code-review/SKILL.md:173`, `:1346-1352`

---

## Claim 50: rubric.md: "The `Scan:` line stays either way and has exactly two forms: `Scan: pre-filter, <N> of <M> rows` from its summary line, or `Scan: full read (<its stderr line, or the scope>)` (SKILL.md Step 3.5)."

**Location:** `skills/code-review/references/rubric.md:131-132`
**Type:** Configuration / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers agreement with SKILL.md Step 3.5's two forms and the template line at `:120`. No test enforces the forms (C13, Deferred).
**Legibility-target:** for-orchestrator-synthesis

SKILL.md `:173`: "`Scan: pre-filter, <N> of <M> rows` (from the summary line), or `Scan: full read (<the stderr line, or the scope>)`". The summary line carries `<N> of <M> rows` (`scripts/override-log-prefilter.py:213`).

**Evidence:** `skills/code-review/references/rubric.md:120`, `:131-132`; `skills/code-review/SKILL.md:173`

---

## Claim 51: bats header "the golden case pins each rule's kept and dropped rows; the refusals exit 2. Nothing networked runs." and the six case names

**Location:** `test/scripts/override-log-prefilter.bats:4-5`, `:70`, `:100`, `:109`, `:119`, `:139`, `:149`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every case passing at HEAD and each name matching its assertions. Residue: case 4 asserts the summary and output text but has no explicit `$status` check.
**Legibility-target:** for-orchestrator-synthesis

E1: `1..6`, all ok. The golden case compares the full output against 8 kept rows, so the 4 dropped rows are pinned by their absence, and checks the log hash. Only `git` and `python3` run. `scripts/hermeticity-lint --root .` exits 0 with no finding for this file.

**Evidence:** `test/scripts/override-log-prefilter.bats:1-163`; E1 `$S/bats.txt`; `$S/lint.txt`

---

## Claim 52: bats fixture comments (":30-31 do_thing ... only the hunk header names it; check() is new, a plain word the ident rule must not use"; ":33 A changed line starting '++ ' is content ...; \f and \r do not end it"; ":41 One row per rule, then rows each rule must drop"; ":73 Checkout diff config (noprefix, a -diff attribute) must not change what is read"; ":129-130 Each refusal exits 2 with nothing on stdout and a stderr line")

**Location:** `test/scripts/override-log-prefilter.bats:30-33`, `:41`, `:73`, `:129-130`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each comment against the fixture and the mutation runs.
**Legibility-target:** for-orchestrator-synthesis

E2: removing `--text`, the prefixes, header-before-hunk, bytes mode or `split("\n")` each fails the golden case. `L20` (`the check word`) is dropped in E1.

**Evidence:** E1; E2 `$S/mut/*.out`

---

## Claim 53: rubric fixture `Scan: pre-filter, 41 of 1052 rows`, read by `test/skills/code-review-format-contract.bats` and `test/scripts/build-loop-check.bats`

**Location:** `test/skills/code-review/rubric-current-format.md:48`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers both readers passing with the new line. Neither reader asserts the `Scan:` line (C13).
**Legibility-target:** for-orchestrator-synthesis

`code-review-format-contract.bats:18` `FIXTURE="test/skills/code-review/rubric-current-format.md"`, and E13 gives 22/22. `build-loop-check.bats:1751-1752` runs `rubric_parse` on the fixture, and E13 gives 1/1.

**Evidence:** `test/skills/code-review-format-contract.bats:14-18`; `test/scripts/build-loop-check.bats:1751-1752`; E13

---

## Claim 54: review-fix-loop.md: "the `code-review` skill (which reads `docs/reviews/override-log.md` before rendering findings on every run)"

**Location:** `workflows/review-fix-loop.md:223`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers consistency with Step 3.5 after "in full" was dropped.
**Legibility-target:** for-orchestrator-synthesis

Step 3.5 reads the log, as pre-filtered rows or in full, before findings on every run (`skills/code-review/SKILL.md:173`).

**Evidence:** `workflows/review-fix-loop.md:223`; `skills/code-review/SKILL.md:173`

---

## Claim 55: Commit aa3530c3: "Size: 402 code lines against main (the workflow sentence adds 2)"

**Location:** commit aa3530c3
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers pr-prep step 1a's command against `refs/heads/main` and the merge-base, which give the same result. It does not judge the 400-line cap.
**Legibility-target:** for-orchestrator-synthesis

E12 gives 402. The numstat shows `1 1 workflows/review-fix-loop.md`.

**Evidence:** `workflows/pr-prep.md:91`; E12

---

## Claim 56: Commit aa3530c3's content claims (the header points `ident` at `distinctive()`, whose docstring names the 4-character minimum and COMMON_IDENTS; research doc corrections; twelve rows A5, A16 (Accepted-immutable), A11, C6, C8, C13 (Defer), C4, C9, C12, C14, C15, C16 (Won't-Fix); "No behavior change in the script")

**Location:** commit aa3530c3
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the commit's own diff and the twelve rows' dispositions. It does not cover the rows' wording (Claims 1-12).
**Legibility-target:** for-orchestrator-synthesis

`git diff aa3530c3^ aa3530c3 -- scripts/` changes only header lines `:15-18` and the docstring `:106-108`. The twelve rows (`docs/reviews/override-log.md:1136-1147`) carry exactly the stated dispositions. The research doc now says 31 citations and 30 of 31 (`:43`, `:82-84`), a crash exits 1 (`:28`), the 6.7% scope (`:94`), "about half" (`:108`), and not-kept inputs (`:88`).

**Evidence:** `git diff aa3530c3^ aa3530c3`; `docs/reviews/override-log.md:1136-1147`

---

## Claim 57: Commit 36a87982: "git output is now read as bytes and split on \n only; the golden fixture's research line holds \f and \r, and removing either half of the fix fails the golden test."

**Location:** commit 36a87982
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each half removed on its own. It does not show which character (\f or \r) each half's failure turns on. The fixture holds both, and each half covers at least one.
**Legibility-target:** for-orchestrator-synthesis

E2 `text-exact` (bytes reverted to 36a87982^'s text mode) and `splitlines` (split reverted) each fail golden with `7 of 12 rows`.

**Evidence:** E2 `$S/mut/text-exact.out`, `$S/mut/splitlines.out`; `test/scripts/override-log-prefilter.bats:33-34`

---

## Claim 58: Commit 36a87982: "Size: 400 code lines against main."

**Location:** commit 36a87982
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers step 1a's count against that commit's merge-base with main (ec055635).
**Legibility-target:** for-orchestrator-synthesis

E12: `ec055635...36a87982` gives 400. `git merge-base 36a87982 refs/heads/main` is ec055635.

**Evidence:** E12

---

## Claim 59: Earlier fix commits' "each fails without its fix" claims (5789b3ff: the golden test runs under `diff.noprefix=true`; 1ed1641f: "The golden test pins both (a -diff attribute and a '++ ' research line; each fails without its fix)"), plus 3a725bde "the three measured merges give the same rows and bytes as before" and 7f10210e "184 of 1052 rows on 29eb7c4b; ... step 1a count 399"

**Location:** commits 5789b3ff, 1ed1641f, 3a725bde, 7f10210e
**Type:** Behavioral / Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the three removed fixes against today's golden test, and the measured merges with the 7f10210e and HEAD scripts on the ec055635 log. Old messages b94b69ca and 437f11fe are Accepted-immutable and not re-litigated.
**Legibility-target:** for-orchestrator-synthesis

E2 `noprefix`, `notext` and `anyheader` each fail golden. E11/E10 give identical rows and bytes for 29eb7c4b, 7cbad4ec and 7c60c192 under both scripts, with 184 of 1052 on 29eb7c4b. E12 gives `ec055635...7f10210e` = 399.

**Evidence:** E2; E10 `$S/measure.txt`; E11; E12

---

## Claims Requiring Attention

### Incorrect
(none)

### Stale
(none)

### Mostly Accurate
- **Claim 9** (`docs/reviews/override-log.md:1144`): row C13 cites `rubric.md:118` (the section heading). The `Scan:` line is `:120`, and its two-forms sentence `:131-132`.
- **Claim 10** (`docs/reviews/override-log.md:1145`): row C14's "a range of about 1,500 commits". `3a725bde~1500..3a725bde` holds 4,845 commits (1,500 first-parent steps).
- **Claim 12** (`docs/reviews/override-log.md:1147`): row C16 credits commit 3a725bde with "45 s for 520 idents". The commit says "45 s to minutes"; 520 idents is rubric A10's figure.
- **Claim 23** (`docs/working/research-2026-12-14-override-log-prefilter.md:93`): the Failure-pattern skip line's list of fix-commit shapes leaves out R6 (a changed line split at \f or a stray \r, 36a87982).
- **Claim 39b** (`scripts/override-log-prefilter.py:27-28`, `:139`; research doc `:28`, `:97`): "an undated table line" exits 2 and "Unread input is never 'no rows'" do not hold for a line after the header that starts `|---`. That includes the tail of a row split by `splitlines()` at \f, U+2028, U+0085, \x1c or a lone \r. Such a line is skipped with exit 0, and E7 shows `0 of 1 rows` plus `# no row reaches this diff by any rule`. Contrived input; today's log has none.

### Unverifiable
- **Claim 17** (`docs/working/research-2026-12-14-override-log-prefilter.md:43-46`, `:78`, `:82-84`, `:108`): the recall-check tallies and the 14-case aggregates need the uncommitted cases list (already Deferred, override-log row C6). The named miss and the C15 find were re-derived.

Tally by section: 61 claim sections. Claim 39 is split into 39a, 39b and 39c because its parts earn different verdicts.
- Verified, 55: Claims 1-8, 11, 13-16, 18-22, 24-38, 39a, 39c and 40-59. Claims 3, 11 and 24 are Verified only on the scoped property; each one's `Scope:` field names the exact figure that was not reproduced.
- Mostly accurate, 5: Claims 9, 10, 12, 23 and 39b.
- Unverifiable, 1: Claim 17.

---

## Goal-Alignment Note

Goal: stop code-review's Step 3.5 from reading the whole override log on every pass. A pre-filter prints the rows its mechanical rules tie to the diff, and the review falls back to the full read on any failure (H2). R6's fix (bytes, split on `\n` only) holds against every diff shape probed: the separators `str.splitlines` breaks on, CRLF, invalid UTF-8, quoted names, `-- `/`++ ` content, diff config, criss-cross ranges and submodules. Each earlier fix (R3-R6) is pinned by a golden test that fails when the fix is removed. The one remaining exit-0 loss found is on the log side, not the diff side (Claim 39b). `read_rows` skips every `|---`-prefixed line after the header as a separator, and splits the log with `splitlines()`. So a malformed `|---...` line, or a row tail after an in-row U+2028, \f or \r that starts `|---`, is unread while the script can report "no row reaches this diff". The shapes are contrived and absent from today's log. They are the same FP-070/FP-120 class the loop has been closing, and accepting only the line directly after the header as the separator would close them. The remaining items are wording in four override-log rows and the research doc (Claims 9, 10, 12, 23). None changes behaviour. The saving starts only once an image built after the merge ships `scripts/override-log-prefilter.py` (Claim 25). Until then the missing copy exits 2 and Step 3.5 reads the log in full, as designed.
