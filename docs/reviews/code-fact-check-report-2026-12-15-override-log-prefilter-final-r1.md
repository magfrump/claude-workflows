Commit: aa3530c3
# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-12-14-override-log-prefilter (branch feat/override-log-prefilter)
**Scope:** `git diff refs/heads/main...aa3530c3` (merge base ec055635), the 8 files under review (earlier passes' review reports under docs/reviews/ excluded as records), plus the messages in `git log refs/heads/main..HEAD`
**Replication:** k=3 replicate r1 (final confirming pass, iteration 5 of 5)
**Checked:** 2026-12-15 (executions 18:43Z to 18:52Z UTC)
**Total claims checked:** 58
**Summary:** 53 verified, 4 mostly accurate, 0 stale, 0 incorrect, 1 unverifiable

Execution outputs are in `/tmp/claude-1000/s/019119643728/scratchpad/` (written `S/` below). Every executed command ran with cwd `/workspace/.worktrees/wt-2026-12-14-override-log-prefilter` unless the output file names another cwd. Probes ran in temp dirs made and entered in the same command (`S/fc-r1-probe.vckc/`, `S/fc-r1-sub.*/`, `S/fc-r1-mut.5EXF/`). `S/fc-r1-pf-<sha>.py` is `git show <sha>:scripts/override-log-prefilter.py`. `S/fc-r1-log-ec055635.md` is the log at the merge base, which the research doc calls "today's log". Mutation runs copy `test/lib/` and the bats file into `S/fc-r1-mut.5EXF/<name>/` beside a changed script, so the suite's `REPO_ROOT` resolves to the copy. No probe process is left running; I checked `ps` before writing.

Hallucination-pattern log (`docs/reviews/hallucination-patterns.md`) read: no claim matches a logged pattern, and no verdict is a fabrication, so nothing is appended.

Not re-verdicted: commit messages b94b69ca and 437f11fe. They are already recorded as Incorrect and Accepted-immutable in override-log rows A5 and A16, and Claims 1 and 2 check those rows.

**R6 probe result (focus area 1).** The diff side holds. I changed lines holding `\v`, `\f`, `\x1c`, `\x1d`, `\x1e`, U+0085, U+2028, U+2029, invalid UTF-8, CRLF and a lone `\r`, plus a quoted non-ASCII name, a name with a space (git adds a trailing tab), `\ No newline at end of file`, a submodule pointer and a pure rename. Every probe kept its mention or ident, exit 0. Combined diffs cannot arise from a two-endpoint range. The log side is not split the same way. `read_rows` (`:125-126`) opens the log in text mode and calls `str.splitlines()`. A mid-row separator exits 2 (fail-closed, though the line number in the message is off by one). A separator at the end of a row gives exit 0 and shifts the `L<line>` of every later row by one. A separator followed by `|---` drops the rest of that row with exit 0. None of these characters appear in the log at HEAD, main or ec055635. See Claims 34 and 39.

---

## Claim 1: Override-log row A5: "Commit b94b69ca's message says the pre-filter prints rows that name 'an edited function' or 'no file'; the `ident` and `nopath` rules … are narrower (fact-check pass 1 claim 41; rubric A5)"

**Location:** `docs/reviews/override-log.md:1136`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the quote from b94b69ca, the narrowing in `row_tags`/`distinctive`, and the two citations. It does not re-litigate the commit message (already Accepted-immutable).

b94b69ca's message reads "prints the override-log rows that name … an edited function, the branch or its commits, or no file". The code's `nopath` is `if not tokens: tags.append("nopath")` (`scripts/override-log-prefilter.py:166-167`), so a row whose PR ref is a path is not `nopath`. `ident` keeps only `distinctive(n)` names (`:100-101`, `:109-110`), so a plain edited function such as `check` is not used. The pass-1 report has `## Claim 41: commit b94b69ca: …` at `docs/reviews/code-fact-check-report-2026-12-14-override-log-prefilter-pass1.md:990`, and the rubric has an `| A5 |` row at `docs/reviews/code-review-rubric-2026-12-14-feat-override-log-prefilter.md:37`.

**Evidence:** `scripts/override-log-prefilter.py:100-110`, `:166-167`; `docs/reviews/code-fact-check-report-2026-12-14-override-log-prefilter-pass1.md:990`; `docs/reviews/code-review-rubric-2026-12-14-feat-override-log-prefilter.md:37`

---

## Claim 2: Override-log row A16: "Commit 437f11fe's message says 408 of 1052 rows … reached by branch, commit or ident; the count is 405 and `mention` reaches them too (final fact-check merged claim 6; rubric A16)"

**Location:** `docs/reviews/override-log.md:1137`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the 405 count on the ec055635 log, the claim that `mention` can reach such rows, and both citations. It does not cover the HEAD log, where the count is 408 because rows were added after 2026-12-14's measurement.

Command: a python script that imports the script, runs `read_rows`, and counts rows whose `PATH_RE` tokens are all in cell 2. Run at 2026-12-15T18:51:23Z, exit 0, output in `S/fc-r1-counts.out`. It printed `ec055635 … rows 1052 nopath 3 prref-only 405 prref bytes 157830` and `HEAD … rows 1068 … prref-only 408`. `mention` uses `names_any(tokens, mentions)` over every row token, the PR ref included (`:158-159`). So a changed line naming a path under the PR-ref token reaches the row. The final report's `## Claim 6: Commit 437f11fe's message: 408 rows, reached by branch, commit or ident` is at `docs/reviews/code-fact-check-report-2026-12-14-override-log-prefilter-final.md:84`, and rubric A16 is at `:48` of the rubric.

**Evidence:** `scripts/override-log-prefilter.py:149-168`; `S/fc-r1-counts.out`; `docs/reviews/code-fact-check-report-2026-12-14-override-log-prefilter-final.md:84`

---

## Claim 3: Override-log row A11: "`mention` takes paths from changed lines under `docs/working/` and in `docs/roadmap.md`, `scripts/override-log-prefilter.py:96` (diff_facts); without that input the median output over 40 merges falls from 25.6% to 6.7% (performance-reviewer pass 2 finding 2; rubric A11)"

**Location:** `docs/reviews/override-log.md:1138`
**Type:** Reference / Performance
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the `:96` citation and the fidelity of the 25.6%/6.7% figures to their source. It does not re-run the 40-merge counterfactual, whose filter was not committed.

`:96` is `mentions |= clean_paths(PATH_RE.findall(text))` inside `diff_facts`. The performance pass-2 review says: "Counterfactual over the same 40 merges: dropping `mention` input from files under `docs/working/` and from `docs/roadmap.md` cuts the median from 25.6% to 6.7%" (`docs/reviews/performance-review-2026-12-14-override-log-prefilter-pass2.md:101`). Its findings table row `| 2 | \`mention\` harvests paths …` is at `:181`.

**Evidence:** `scripts/override-log-prefilter.py:96`; `docs/reviews/performance-review-2026-12-14-override-log-prefilter-pass2.md:101`, `:181`

---

## Claim 4: Override-log row C4: "`skills/code-review/references/override-log.md:58` 'The orchestrator MUST read the log before rendering findings, on every run' … (fact-check pass 1 claim 33; rubric C4)"

**Location:** `docs/reviews/override-log.md:1139`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the line citation, the quoted text and the pass-1 claim number. It does not judge the Won't-Fix.

`skills/code-review/references/override-log.md:58-59`: "- **Mandatory read in Step 3.5.** The orchestrator MUST read the log before / rendering findings, on every run." Pass 1 has `## Claim 33:` with that text at `:831`.

**Evidence:** `skills/code-review/references/override-log.md:58-59`; `docs/reviews/code-fact-check-report-2026-12-14-override-log-prefilter-pass1.md:831`

---

## Claim 5: Override-log row C6: "The recall check's tallies … rest on a cases list that was never committed (fact-check Unverifiable, passes 1, 3 and 4; rubric C6)"

**Location:** `docs/reviews/override-log.md:1140`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers which passes verdicted the tallies Unverifiable. It does not establish the tallies themselves (Claim 22).

The Unverifiable verdicts are pass 1 Claims 8 and 9b ("31 citations, 30 counted…", recall tallies), final (pass 3) Claim 15 ("Research doc recall-check tallies…") and final2 (pass 4) Claim 13 ("Research doc recall and size aggregates over 14 reviews"). Pass 2 has none. This listing is paraphrased because it comes from scanning `**Verdict:** Unverifiable` headings across four files, and no single snippet holds it.

**Evidence:** `docs/reviews/code-fact-check-report-2026-12-14-override-log-prefilter-pass1.md`, `…-final.md`, `…-final2.md` (Unverifiable claim headings)

---

## Claim 6: Override-log row C8: "Bare file names (`SKILL.md`, `install.sh`) and directory tokens (`docs/`) in a row match any changed path with that name or under that directory, `scripts/override-log-prefilter.py:117` names_any"

**Location:** `docs/reviews/override-log.md:1141`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the matching rule and the line citation. It does not cover the "floor of about 17 rows" figure in the rubric, which the row does not repeat.

`:117-120`: `def names_any(tokens, paths): … return any(p == b or p.endswith("/" + b) or p.startswith(b + "/") for b in (t.rstrip("/") for t in tokens) if b for p in paths)`. `docs/` strips to `docs` and matches through `startswith("docs/")`. `SKILL.md` matches through `endswith("/SKILL.md")`.

**Evidence:** `scripts/override-log-prefilter.py:117-120`

---

## Claim 7: Override-log row C9: "Exit codes are reversed against `scripts/canon-instance.py`, there is no `--repo` flag, and the rule tags are not named after Step 3.5's rules, `scripts/override-log-prefilter.py:171` main"

**Location:** `docs/reviews/override-log.md:1142`
**Type:** Reference / Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the exit-code inversion, the missing flag and the citation of `main`. It does not judge the Won't-Fix.

`scripts/canon-instance.py:6` says "It refuses with a named reason (exit 1)" and `:13` says "Usage errors exit 2". The pre-filter returns 2 on refusals and bad arguments (`:183`, `:208`); an uncaught crash exits 1. `main` starts at `:171` and defines only `--range`, `--log` and `--branch` (`:174-176`). The tags `path`, `subsystem` and so on are not Step 3.5's names "Location/Category/Substantive match".

**Evidence:** `scripts/canon-instance.py:6`, `:13`; `scripts/override-log-prefilter.py:171-208`

---

## Claim 8: Override-log row C12: "A diff driver's `xfuncname` … narrows `ident` with exit 0, `scripts/override-log-prefilter.py:90` … this repo sets no driver, and the header says a driver's funcname line is used"

**Location:** `docs/reviews/override-log.md:1143`
**Type:** Reference / Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the citation, the repo's attributes and the header wording. It does not probe a driver (S1 scope, already Won't-Fix).

`:90` is `m = HUNK_RE.match(line)`, where hunk-header text feeds `idents`. `.gitattributes` holds only `* text=auto eol=lf` and `docs/working/** linguist-generated`, with no `diff=`. The header at `:16-17` says "(git's funcname line, or a diff driver's; not always the enclosing function)".

**Evidence:** `scripts/override-log-prefilter.py:16-17`, `:90-92`; `.gitattributes:1-2`

---

## Claim 9: Override-log row C13: "The rubric's `Scan:` line has no contract test like the one `Fact-check runs:` has, `skills/code-review/references/rubric.md:118`"

**Location:** `docs/reviews/override-log.md:1144`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the existence of the `Fact-check runs:` parse test, the absence of a `Scan:` test, and the citation. `:118` is the section heading, and the `Scan:` line itself is `:120`.

`rg -n 'Scan:' test/` finds only the fixture line `test/skills/code-review/rubric-current-format.md:48`; no test reads it. `test/scripts/build-loop-check.bats:1751` is `@test "rubric_parse reads the Fact-check runs line of the rubric format's worked example…"`. Command: `timeout 300 bats -f 'Fact-check runs line of the rubric format' test/scripts/build-loop-check.bats`, 18:46Z, exit 0, `ok 1`, output in `S/fc-r1-blc.txt`. `rubric.md:118` is `## ↩️ Considered Overrides`.

**Evidence:** `skills/code-review/references/rubric.md:118-120`; `test/scripts/build-loop-check.bats:1751`; `S/fc-r1-blc.txt`

---

## Claim 10: Override-log row C14: "On a range of about 1,500 commits the output (484 KB) is larger than the log (469 KB), `scripts/override-log-prefilter.py:211`"

**Location:** `docs/reviews/override-log.md:1145`
**Type:** Performance / Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers the byte sizes, the commit count of the measured range and the line citation. It does not judge the Won't-Fix.

The measured range is `3a725bde~1500..3a725bde`: 1,500 first-parent steps but 4,845 commits. The source review says "(5,818 paths, 4,845 commits)" (`docs/reviews/performance-review-2026-12-14-override-log-prefilter-final.md:20`). Command: `timeout 200 python3 scripts/override-log-prefilter.py --range '3a725bde~1500..3a725bde' --log S/fc-r1-log-ec055635.md --branch x`, 18:49Z, exit 0. It printed `1048 of 1052 rows (log 469397 bytes, rows below 483938 bytes); … 5818 changed paths, 4845 commits` (`S/fc-r1-big.txt`); `git rev-list --count` gives 4845 (`S/fc-r1-counts.out`). The byte comparison holds, but the commit count does not. The precise version: "on the range `3a725bde~1500..3a725bde` (4,845 commits, 5,818 paths)". `:211` is the `out = [...]` line.

**Evidence:** `docs/reviews/performance-review-2026-12-14-override-log-prefilter-final.md:20`; `S/fc-r1-big.txt`; `S/fc-r1-counts.out`; `scripts/override-log-prefilter.py:211`

---

## Claim 11: Override-log row C15: "`names_any` scans every changed path for each row token: 35.7 s at 5,818 changed paths, `scripts/override-log-prefilter.py:117`"

**Location:** `docs/reviews/override-log.md:1146`
**Type:** Performance / Reference
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the mechanism, the path count, the citation and fidelity to the source review. It does not reproduce 35.7 s: this host took 12.1 s, so the figure is host-dependent.

The generator in `names_any` (`:119-120`, quoted in Claim 6) loops over every path for every token. The source line is "35.66 s wall for `--range 3a725bde~1500..3a725bde` (5,818 changed paths)" (`performance-review-…-final.md:67`). My run of the same range (Claim 10's command) took 12.1 s wall, exit 0, with 5818 changed paths.

**Evidence:** `scripts/override-log-prefilter.py:117-120`; `docs/reviews/performance-review-2026-12-14-override-log-prefilter-final.md:67`; `S/fc-r1-big.txt`

---

## Claim 12: Override-log row C16: "Rubric A10's timings and commit 3a725bde's (45 s for 520 idents) could not be reproduced: a replicate measured 12.4 s (fact-check Unverifiable, pass 4 merged claim 14; rubric C16)"

**Location:** `docs/reviews/override-log.md:1147`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the 12.4 s figure, the final2 claim number and its verdict. Residue: "520 idents" comes from rubric A10. 3a725bde's message says only "a large diff took 45 s to minutes".

Final2 has `## Claim 14: Rubric A10 and commit 3a725bde timings` at `:196`, and its annotation reads `r2: "520 idents took 12.4 s here; host-dependent"` (`:206`). Rubric A10 reads "520 idents took 45 s" (`rubric:42`). Commit 3a725bde reads "past Python's 512-pattern cache a large diff took 45 s to minutes" (`git log -1 3a725bde`).

**Evidence:** `docs/reviews/code-fact-check-report-2026-12-14-override-log-prefilter-final2.md:196`, `:206`; `docs/reviews/code-review-rubric-2026-12-14-feat-override-log-prefilter.md:42`

---

## Claim 13: Research doc: "Default branch at ec055635; the log is 469,397 bytes, 1,052 rows, read whole at `skills/code-review/SKILL.md:173`"

**Location:** `docs/working/research-2026-12-14-override-log-prefilter.md:3`
**Type:** Configuration / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the log at ec055635 and the old line 173. It does not cover today's main log, which is 474,913 bytes.

`git merge-base ec055635 7f10210e` prints `ec0556357c5f…`. The counts script (`S/fc-r1-counts.out`, exit 0) printed `ec055635 bytes 469397 rows 1052`. The diff's old side at `-170,7` shows line 173 as "Read `docs/reviews/override-log.md` in full **before** rendering any findings."

**Evidence:** `S/fc-r1-counts.out`; `skills/code-review/SKILL.md:173` (old side of the diff)

---

## Claim 14: Research doc Criterion 1: "`docs/roadmap.md` … holds this item itself (line 54 …) and eight token-saving Ideas filed 2026-12-09 (lines 142-149; the roadmap's intro line says seven)"

**Location:** `docs/working/research-2026-12-14-override-log-prefilter.md:8`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the roadmap at ec055635 and 0ec43acb. It does not cover the HEAD roadmap's line numbers after main was merged in.

At ec055635, `docs/roadmap.md:54` is "- **Agent: pre-filter the override log instead of reading it whole** (filed 2026-12-14, triage A6)", `:140` is "Seven token-saving Ideas, filed 2026-12-09…", and `:142`-`:149` are eight items, each tagged "(owner, 2026-12-09, token brainstorm)".

**Evidence:** `docs/roadmap.md:54`, `:140`, `:142-149` (at ec055635)

---

## Claim 15: Research doc: log facts: "1,052 dated rows …; 2026-11-26 rows at the top, 2026-12-09 at the bottom; 16 rows have more than six cells … (11 escaped, 5 bare); … Three rows hold no path-like token at all; 405 more name no path outside their PR ref"

**Location:** `docs/working/research-2026-12-14-override-log-prefilter.md:21`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the ec055635 log with the script's own `PATH_RE`. "Escaped" here means the row contains `\|`.

`S/fc-r1-counts.out` (exit 0): `rows 1052 nopath 3 prref-only 405 … wide 16 wide-with-escaped 11 … first | 2026-11-26 last | 2026-12-09`.

**Evidence:** `S/fc-r1-counts.out`; `scripts/override-log-prefilter.py:44-45`, `:123-146`

---

## Claim 16: Research doc Invariants: the golden case is named "golden: each rule keeps its row and drops the rest; the log is unchanged"; "`test/skills/code-review-assurance-contract.bats:235` still passes"; "Both deliverables still cite … (`test/skills/code-review-format.bats`)"

**Location:** `docs/working/research-2026-12-14-override-log-prefilter.md:25-27`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the case name and that both cited tests pass at aa3530c3. It does not establish that those tests would catch a regression in the pre-filter path.

`test/scripts/override-log-prefilter.bats:70` is the golden `@test` with that exact name. `:235` of the assurance suite is `grep -qE 'read-only with respect to the log\*\* during the run, with one exception.*Accepted-immutable' "$SKILL"`. Commands at 18:46Z, both exit 0: `bats -f 'Accepted-immutable is a valid override verdict' test/skills/code-review-assurance-contract.bats` printed `ok 1` (`S/fc-r1-assur.txt`), and `bats test/skills/code-review-format.bats` printed 17 ok and 0 not ok (`S/fc-r1-fmt.txt`).

**Evidence:** `test/skills/code-review-assurance-contract.bats:230-236`; `S/fc-r1-assur.txt`; `S/fc-r1-fmt.txt`

---

## Claim 17: Research doc H2: "every refusal exits 2 with a stderr line naming the gap, a crash exits 1, and on either Step 3.5 reads the log whole"

**Location:** `docs/working/research-2026-12-14-override-log-prefilter.md:28`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers refusals (exit 2 plus stderr) and an uncaught exception (exit 1). Residue: an interpreter-shutdown flush failure exits 120, not 1. Step 3.5 checks for any non-zero exit, so that case still falls back.

`S/fc-r1-probe.vckc/exits.out` holds `bad-arg exit=2`, `dir-log exit=2` with "override-log-prefilter: cannot read the log /tmp: …", `crash (BrokenPipe inside sys.stdout.write, uncaught exception) exit=1`, and `crash (BrokenPipe on large output) exit=120` (head closed before the write). The bats refusal cases pass (`S/fcfinal-r1-bats.txt` ok 5, ok 6). Step 3.5's fallback is "when the script exits non-zero" (`skills/code-review/SKILL.md:173`).

**Evidence:** `S/fc-r1-probe.vckc/exits.out`; `S/fcfinal-r1-bats.txt`; `scripts/override-log-prefilter.py:206-208`

---

## Claim 18: Research doc rules in D (path, subsystem with `docs/working/`, `briefs/`, `docs/reviews/` left out, mention excluding `docs/reviews/`, ident with git's funcname rule, "`land`, `check` and `names` … each matched 36 to 116 rows", nopath "3 rows", "405 rows, 158 KB", "about a third of the log")

**Location:** `docs/working/research-2026-12-14-override-log-prefilter.md:51-58`
**Type:** Behavioral / Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the rule semantics against the code and the counts on the ec055635 log. "Matched" means a whole-word `[\w-]+` token in a row.

`RECORD_DIRS = {"docs/working", "docs/working/briefs", "docs/reviews"}` (`:39`) is removed from `dirs` (`:204`). `review_record` skips mentions (`:88`, `:95`). Word counts (`S/fc-r1-counts.out`): `land 36`, `check 89`, `names 116`. The PR-ref-only rows total 157,830 bytes, which is 33.6% of 469,397 (Claim 15). The golden test shows each tag keeping its row (`S/fcfinal-r1-bats.txt` ok 1).

**Evidence:** `scripts/override-log-prefilter.py:39`, `:74-102`, `:149-168`, `:204`; `S/fc-r1-counts.out`

---

## Claim 19: Research doc: "An empty diff exits 2, not '0 rows'"

**Location:** `docs/working/research-2026-12-14-override-log-prefilter.md:64`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers a range with no changed paths. It does not cover a range whose content diff is empty while `--name-only` lists paths (for example a mode-only change), which proceeds with exit 0, correctly, since the paths were read.

`:202-203`: `if not paths: raise PrefilterError(f"git diff {args.rng} names no changed file; read the log in full")`. Bats `refuses "names no changed file; read the log in full" --range HEAD..HEAD` passes (`S/fcfinal-r1-bats.txt` ok 5).

**Evidence:** `scripts/override-log-prefilter.py:202-203`; `S/fcfinal-r1-bats.txt`

---

## Claim 20: Research doc: "A line in the entries section that is not a dated row exits 2: a format change falls through to the full read"

**Location:** `docs/working/research-2026-12-14-override-log-prefilter.md:65`
**Type:** Error-handling
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers `read_rows`' handling of every line after `## Entries`. It does not establish what happens to lines before `## Entries`.

Lines in the entries section that are not dated rows exit 2 only in two positions: after the table header, or as table lines above it. Non-table lines above the header, blank lines and any `|---` line are skipped. The real log's `<!-- Add new entries at the top. -->` line sits in the entries section and is accepted. `:134-143`:

```python
        if header is None:
            if line.startswith("| Date |"):
                header = (line, lines[i + 1] if i + 1 < len(lines) else "")
            elif line.lstrip().startswith("|"):  # any table line, dated or not
                raise PrefilterError(...)
        elif line.strip() and not line.startswith("|---"):
            if not ROW_RE.match(line):  # a row it cannot date, it might drop wrongly
                raise PrefilterError(
```
(excerpt ends :141; enclosing read_rows() continues to :146 — read)

The precise version: "A table line above the header, or any non-blank line after it that is neither a dated row nor a `|---` separator, exits 2."

**Evidence:** `scripts/override-log-prefilter.py:123-146`; `test/scripts/override-log-prefilter.bats:48-52` (the fixture's comment line in the entries section)

---

## Claim 21: Research doc measurement table: 29eb7c4b 184 rows / 96,032 B / 20.5% (19 paths); 7cbad4ec 108 / 52,866 / 11.3% (17); 7c60c192 262 / 133,965 / 28.5% (66); this branch at 7f10210e 326 / 162,531 / 34.6% (5)

**Location:** `docs/working/research-2026-12-14-override-log-prefilter.md:73-76`
**Type:** Performance
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers all four rows with today's log (ec055635) and each merged branch passed as `--branch`. With a non-matching `--branch`, 7c60c192 gives 133,797 bytes (no `,branch` tags). The table does not say which branch was passed.

Command: `python3 scripts/override-log-prefilter.py --range "$m^1...$m^2" --log S/fc-r1-log-ec055635.md --branch <merged branch>`, 18:45Z, exit 0 each. It printed `184 of 1052 rows (… rows below 96032 bytes) … 19 changed paths`, `108 … 52866 … 17`, and `262 … 133965 … 66` (`S/fc-r1-meas-<m>.txt`). For `ec055635...7f10210e`, both the HEAD script and `S/fc-r1-pf-7f10210e.py` printed `326 of 1052 rows (… 162531 bytes) … 5 changed paths`. The shares work out to 20.46%, 11.26%, 28.54% and 34.63%.

**Evidence:** `S/fc-r1-meas-29eb7c4b.txt`, `S/fc-r1-meas-7cbad4ec.txt`, `S/fc-r1-meas-7c60c192.txt`

---

## Claim 22: Research doc recall-check tallies and aggregates: "16 of the 31 citations … September or October", "8 of 31 citations were reached only by the other rules", "30 of 31 cited rows", "about 15%" for option B, "median 33.5%, mean 31.2%, range 11.3% to 51.9%" over 14 reviews

**Location:** `docs/working/research-2026-12-14-override-log-prefilter.md:43-46`, `:78`, `:82-84`
**Type:** Performance / Reference
**Verdict:** Unverifiable
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers that the inputs are absent. It does not establish the tallies or the median, though the token arithmetic that follows from 33.5% (39k read, 78k saved of 117k) is consistent.

The doc states that "Scratch inputs (cases list, outputs) … were not kept, so the tallies cannot be re-checked from this doc alone" (`:88`). The 14 merges and the 31 citations are not listed. Re-checking needs the December rubrics' `Considered Overrides` citations collected again. This is already deferred as override-log row C6 (Claim 5).

**Evidence:** `docs/working/research-2026-12-14-override-log-prefilter.md:88`

---

## Claim 23: Research doc: "the c62c12bc diff, 11 paths including `scripts/build-loop.sh` and `scripts/dev-cycle.sh`: 259 rows tagged `path`"

**Location:** `docs/working/research-2026-12-14-override-log-prefilter.md:78`
**Type:** Performance
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the claim with the log as c62c12bc's branch left it, which is what the sentence's context states. With today's log the count is 260.

Command: `python3 scripts/override-log-prefilter.py --range "c62c12bc^1...c62c12bc^2" --log <c62c12bc^2's log> --branch fix/cycle-readers-answers-review-fix-loop`, 18:47Z, exit 0. Output: `457 of 1005 rows`, with 259 rows whose tags include `path` (`S/fc-r1-c62b.txt`). `git diff --name-only` lists both `scripts/build-loop.sh` and `scripts/dev-cycle.sh`.

**Evidence:** `S/fc-r1-c62b.txt`

---

## Claim 24: Research doc: "1 not printed: `feat/run-tests-jobs` 2026-09-30 (install.sh's `/proc` scan), which the 2026-12-08 test-run-resume rubric listed and marked 'Not applicable'"

**Location:** `docs/working/research-2026-12-14-override-log-prefilter.md:85`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the existence of the row and the rubric citation. It does not re-run the miss, since the case's range is in the uncommitted list.

The log (ec055635) at `:199` reads "| 2026-09-30 | `feat/run-tests-jobs` | install.sh's /proc scan (`devcontainer-config/install.sh:1165-1182`) …". `docs/reviews/code-review-rubric-2026-12-08-feat-test-run-resume.md:96` reads "| `feat/run-tests-jobs` / 2026-09-30 | install.sh `/proc` scan under `--jobs` | … | Not applicable. |".

**Evidence:** `docs/reviews/override-log.md:199` (ec055635); `docs/reviews/code-review-rubric-2026-12-08-feat-test-run-resume.md:96`

---

## Claim 25: Research doc: the C15 citation's row is "`override-log.md:1122`, PR ref `feat/first-open-host-tool`, 'rubric C15'", which "the script prints on 29eb7c4b by `path` and `mention`"

**Location:** `docs/working/research-2026-12-14-override-log-prefilter.md:86`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers both the ec055635 log and 29eb7c4b^2's log.

Command: `python3 scripts/override-log-prefilter.py --range "29eb7c4b^1...29eb7c4b^2" --log <log> --branch feat/first-open-wiring | rg '^L1122 '`, 18:47Z, exit 0. It printed `L1122 path,mention | 2026-12-09 | \`feat/first-open-host-tool\` | …` for both logs (the same run as `S/fc-r1-meas-29eb7c4b.txt`).

**Evidence:** `S/fc-r1-meas-29eb7c4b.txt`

---

## Claim 26: Research doc: "Failure-pattern grep: FP-039, FP-070, FP-120" and the glosses at `:96-97`

**Location:** `docs/working/research-2026-12-14-override-log-prefilter.md:92`, `:96-97`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers that the IDs exist and match the glosses.

`docs/failure-patterns.md:181` reads "**FP-039** … missing-helper-swallowed-tempts-hallucinated-fallback". `:212` reads "**FP-070** … gate-failed-open-missing-sentinel-recorded-skip". `:262` reads "**FP-120** … empty-observation-judged-ok-dead-proxy-passes-preflight".

**Evidence:** `docs/failure-patterns.md:181`, `:212`, `:262`

---

## Claim 27: Research doc: "Failure-pattern skip: the fix commits repeat known patterns: unread input reported as no match (FP-070/FP-120: changed paths the patch parse missed, diff config that hid the prefixes or marked files binary, a content line read as a file header, a table line above the header), and a rule narrower than its description (nopath)"

**Location:** `docs/working/research-2026-12-14-override-log-prefilter.md:93`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the list against the branch's fix commits. It does not judge whether skipping a new FP entry is right.

The list names the instances fixed in 437f11fe (R2), 5789b3ff (prefixes, misplaced rows) and 1ed1641f (binary, `-- `/`++ ` header). It omits 36a87982's instance of the same pattern: "a form feed or a stray \r inside a changed line split it, so the rest lost its +/- prefix and was skipped with exit 0" (`git log -1 36a87982`). Add "a form feed or stray `\r` that split a changed line" to the parenthesis.

**Evidence:** `docs/working/research-2026-12-14-override-log-prefilter.md:93`; commit messages 437f11fe, 5789b3ff, 1ed1641f, 36a87982

---

## Claim 28: Research doc follow-up: "over the last 40 merges the output median is 25.6% … Dropping that `mention` input alone would bring the median to 6.7% (… its filter is not committed)"

**Location:** `docs/working/research-2026-12-14-override-log-prefilter.md:94`
**Type:** Reference / Performance
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers fidelity to the performance review. It does not re-run the counterfactual.

`performance-review-…-pass2.md:17` reads "Output median 25.6% of the log by bytes". `:101` reads "dropping `mention` input from files under `docs/working/` and from `docs/roadmap.md` cuts the median from 25.6% to 6.7%".

**Evidence:** `docs/reviews/performance-review-2026-12-14-override-log-prefilter-pass2.md:17`, `:101`

---

## Claim 29: Research doc: "The installed skill reaches the script at `~/.claude/scripts/` (a link to the root-owned `/opt/claude-workflows/scripts`), so the saving starts only once an image built after this merge is installed; until then the missing file exits non-zero and Step 3.5 reads the log in full"

**Location:** `docs/working/research-2026-12-14-override-log-prefilter.md:95`
**Type:** Architectural / Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the install chain (install.sh, Dockerfile, link-claude-home.sh), the current absence of the file, and python3's exit on a missing file. It does not build an image.

`ls -la ~/.claude/scripts` shows `/home/node/.claude/scripts -> /opt/claude-workflows/scripts`, and `ls ~/.claude/scripts/override-log-prefilter.py` gives "No such file or directory". `devcontainer-config/install.sh` stages `CLAUDE_HOME_SRC=(global-instructions/CLAUDE.md skills workflows guides patterns hooks scripts)`. The Dockerfile has `COPY claude-home/ /opt/claude-workflows/` and `chown -R root:root /opt/claude-workflows` (`:508`, `:525`). `link-claude-home.sh:50` is `ENTRIES=(skills workflows guides patterns hooks scripts CLAUDE.md)`. Running `python3 /nonexistent-x.py` gives `missing-script exit=2` with "can't open file" on stderr (`S/fc-r1-probe.vckc/exits.out`).

**Evidence:** `devcontainer-config/Dockerfile:508-528`; `devcontainer-config/link-claude-home.sh:43-50`; `devcontainer-config/install.sh:136-146`; `S/fc-r1-probe.vckc/exits.out`

---

## Claim 30: Research doc: "`git diff A...B` and `git rev-list A...B` differ: rev-list needs `--right-only`, or it lists the base side's commits too"

**Location:** `docs/working/research-2026-12-14-override-log-prefilter.md:98`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers a fixture with one commit on each side. It also covers the script's `:197-199` comment (Claim 47).

In `S/fc-r1-sub.*/r`, with one commit on main and one on feat/s, the output was `rev-list sym: 2 right-only: 1`. The script did not tag a row naming main's commit as `commit` (`S/fc-r1-sub.*/submodule-rename.out`, exit 0).

**Evidence:** `S/fc-r1-sub.*/submodule-rename.out`; `scripts/override-log-prefilter.py:197-199`

---

## Claim 31: Research doc: review-fix-loop.md "described the skill as reading the log 'in full'; iteration 5 drops those two words", and "iteration 5 appends them, twelve rows dated 2026-12-14"

**Location:** `docs/working/research-2026-12-14-override-log-prefilter.md:99`, `:101`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the diff hunks.

The review-fix-loop hunk removes "(which reads `docs/reviews/override-log.md` in full before rendering findings on every run)" and adds the same sentence without "in full". The override-log hunk adds 12 rows (`:1136-1147`), each dated 2026-12-14 with PR ref `feat/override-log-prefilter`.

**Evidence:** `workflows/review-fix-loop.md:223`; `docs/reviews/override-log.md:1136-1147`

---

## Claim 32: Research doc: "The default `git diff` hunk header names a function only when the hunk starts below its definition line; a definition inside the context lines is seen only if that line changed"

**Location:** `docs/working/research-2026-12-14-override-log-prefilter.md:102`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers git's default funcname and the script skipping context lines. It does not cover custom drivers (Claim 8).

`diff_facts` takes text only from hunk headers and `+`/`-` lines; context lines reach `else: continue` (`:97-98`). The golden fixture changes `do_thing`'s body below its definition, and row `L14 ident` is kept through the hunk header (`S/fcfinal-r1-bats.txt` ok 1).

**Evidence:** `scripts/override-log-prefilter.py:90-101`; `test/scripts/override-log-prefilter.bats:30-32`; `S/fcfinal-r1-bats.txt`

---

## Claim 33: Research doc open question: Q-463's answer was `Q-463: [1]`; "405 of today's 1,052 rows … (about 145 mention a fact-check and 48 a commit message …)"; option [2] "about 158 KB (40k tokens) more per run", "the saving falls from about two thirds to about a third", "[2] gives back about half the saving"; option [3] "about 50 KB more per run"

**Location:** `docs/working/research-2026-12-14-override-log-prefilter.md:106-114`
**Type:** Reference / Performance
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the counts and byte figures on the ec055635 log and the Q-463 record. The ~50 KB for option [3] is an estimate; my rendering of date, PR ref and 100 characters per row came to about 59 KB.

`docs/working/questions-archive.md:14994` reads "Q-463: [1]". `S/fc-r1-counts.out` gives `prref-only 405 prref bytes 157830 … fact-check 145 commit message 48`. 157,830 / 469,397 is 33.6%, and at about 4.0 bytes per token (469,397 / 117k) it is about 39k tokens. The read share goes from 33.5% to about 67%, so the saving falls from about 66% to about 33%, roughly half. My index-size computation printed `index bytes 59094` (inline python, 18:50Z, exit 0).

**Evidence:** `docs/working/questions-archive.md:14992-14994`; `S/fc-r1-counts.out`

---

## Claim 34: Script header: "Each row printed is verbatim after `L<line> <rules> `"

**Location:** `scripts/override-log-prefilter.py:9`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers logs whose lines end only in `\n` or `\r\n`, which includes the log at HEAD, main and ec055635. Residue: a row ending in `\f`, `\v`, `\x1c`-`\x1e`, U+0085, U+2028 or U+2029 gives exit 0 but shifts every later `L<line>` by one against `\n` line numbers, and is printed without that character.

`:211`: `out = [f"L{n} {','.join(tags)} {row}" for n, row, tags in tagged if tags]`, where `n` is `i + 1` from `fh.read().splitlines()` (`:126`, `:143`). Probe `S/fc-r1-probe.vckc/log-shapes.out`: `log_end_ff.md` and `log_end_ls.md` print the second row as `L9` while `grep -n` puts it on line 8. `log_crlf.md` prints `L7`/`L8`, which is correct. The real logs have no such characters (`S/fc-r1-counts.out`: `non-newline line boundaries: {}` for HEAD, main and ec055635).

**Evidence:** `scripts/override-log-prefilter.py:123-146`, `:209-219`; `S/fc-r1-probe.vckc/log-shapes.out`; `S/fc-r1-counts.out`

---

## Claim 35: Script header rule descriptions (path, subsystem, mention, ident, branch, commit, nopath)

**Location:** `scripts/override-log-prefilter.py:10-22`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers each rule as built in `row_tags`/`diff_facts`, through the golden test and the diff-shape probes. Residue: rules see only `PATH_RE` tokens, so a bare extensionless name such as `Dockerfile` in a row is no path (2 rows in the ec055635 log name `Dockerfile` with no slash path). `subsystem` needs a token with a slash. `ident` applies the same `NAME_RES` patterns to hunk-header text, not every word in it.

Each tag matches code. `path` uses `names_any(tokens, paths)` (`:154`). `subsystem` uses `elif any("/" in t.rstrip("/") and os.path.dirname(t) in dirs …)` with `dirs` minus `RECORD_DIRS` (`:156`, `:204`). `mention` uses `names_any(tokens, mentions)`, with mentions taken only outside `docs/reviews/` (`:95-96`, `:158`). `ident` matches `idents & set(re.findall(r"[\w-]+", row))`, where idents come from non-prose files through `distinctive` (`:99-101`, `:160`). `branch` checks `cells[2]…== branch` (`:162`). `commit` checks `c.startswith(sha)` over `commits` (`:164`), and `nopath` is `not tokens` (`:166`). Golden: `8 of 12 rows`, one per tag (`S/fcfinal-r1-bats.txt` ok 1). Probes: `S/fc-r1-probe.vckc/diff-shapes.out` shows 14 of 14 rows reached, exit 0.

**Evidence:** `scripts/override-log-prefilter.py:74-102`, `:149-168`, `:204`; `S/fcfinal-r1-bats.txt`; `S/fc-r1-probe.vckc/diff-shapes.out`

---

## Claim 36: Script header: "A row whose only path is its PR ref (405 of 1052 on 2026-12-14) is reached by the other rules or not at all"

**Location:** `scripts/override-log-prefilter.py:20-22`
**Type:** Configuration / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the ec055635 log (1,052 rows). The HEAD log has 408 of 1,068.

See Claim 2's command: `ec055635 … rows 1052 … prref-only 405` (`S/fc-r1-counts.out`).

**Evidence:** `S/fc-r1-counts.out`

---

## Claim 37: Script header: "Exit 0: a `#` summary line (and `# no row reaches...` if none), the table header, the rows; --help also exits 0"

**Location:** `scripts/override-log-prefilter.py:23-24`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers output order and the help path. It does not cover stdout when an exception is raised mid-write (exit 1, Claim 38).

`:213-219` prints the summary, then `# no row reaches this diff by any rule` if `not out`, then `sys.stdout.write(body)` with `body` = header, separator, rows. `:180-181`: `if exc.code == 0:  # --help` / `return 0`. `S/fc-r1-probe.vckc/exits.out` shows `help exit=0`.

**Evidence:** `scripts/override-log-prefilter.py:177-183`, `:209-220`; `S/fc-r1-probe.vckc/exits.out`

---

## Claim 38: Script header: "Exit 2 (bad arguments or range, git failed, an empty diff, an unreadable log, a table line above the header, an undated table line): a stderr line names the gap; the caller reads the log in full, as on exit 1 (a crash)"

**Location:** `scripts/override-log-prefilter.py:24-27`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers every listed refusal, with "an unreadable log" read as covering the missing `## Entries` and missing header refusals (`:130`, `:145`), and an uncaught exception as exit 1. Residue: an interpreter-shutdown flush failure exits 120 (Claim 17). An undated line includes any non-blank, non-`|---` line after the header (Claim 20).

All six bats refusals pass (`S/fcfinal-r1-bats.txt` ok 5, ok 6). Outside a repo the script printed "override-log-prefilter: git rev-parse --show-toplevel exited 128: fatal: not a git repository …", outside=2 (18:45Z). Exit codes for each case are in `S/fc-r1-probe.vckc/exits.out`.

**Evidence:** `scripts/override-log-prefilter.py:62-71`, `:123-146`, `:177-208`; `S/fcfinal-r1-bats.txt`; `S/fc-r1-probe.vckc/exits.out`

---

## Claim 39: Script header: "Unread input is never 'no rows' (FP-070, FP-120)"

**Location:** `scripts/override-log-prefilter.py:28`
**Type:** Invariant / Error-handling
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** On the diff side, covers changed lines holding `\v`, `\f`, `\x1c`-`\x1e`, U+0085, U+2028, U+2029, invalid UTF-8, CRLF and a lone `\r`, plus quoted names, a name with a space, `\ No newline at end of file`, a submodule pointer and a pure rename; all are read with exit 0. On the log side, covers mid-row separators, which exit 2. Residue: a log row in which one of those separators is directly followed by `|---` is truncated at the separator with exit 0. The truncated row is still printed if its first fragment is tagged; otherwise it is dropped. This needs a non-`\n` line boundary inside a row and is not present in any current log.

Diff side: `S/fc-r1-probe.vckc/diff-shapes.out` shows `14 of 14 rows … 9 changed paths`, exit 0, with each probe row tagged `mention` or `ident`. Submodule and rename: `S/fc-r1-sub.*/submodule-rename.out`. Log side, from `S/fc-r1-probe.vckc/log-shapes.out`: `log_mid_ff.md`, `_x1c`, `_nel`, `_ls` and `_cr` each give "…:8 is not a dated table row; read the log in full" (exit 2; the `\n` line is 7). `log_mid_dash.md` gives `L7 nopath | 2026-01-01 | \`z\` | a`, with the `` `p1/vt.sh` `` after ` |---` dropped and exit 0. The cause is `fh.read().splitlines()` (`:126`) together with the `not line.startswith("|---")` skip (`:139`), while the diff side splits on `\n` only (`:80`).

**Evidence:** `scripts/override-log-prefilter.py:80`, `:123-146`; `S/fc-r1-probe.vckc/diff-shapes.out`; `S/fc-r1-probe.vckc/log-shapes.out`; `S/fc-r1-sub.*/submodule-rename.out`

---

## Claim 40: "# Bytes: text mode would turn a stray \r inside a line into a newline."

**Location:** `scripts/override-log-prefilter.py:64`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers `subprocess.run(..., text=True)` universal-newline translation and its effect on the golden test.

`subprocess.run(['printf','a\rb\fc\n'], capture_output=True, text=True)` returns `'a\nb\x0cc\n'` (`S/fc-r1-probe.vckc/exits.out`). Mutant `m1_textmode` (`text=True`, no `.decode`) fails golden with `7 of 12 rows` (`S/fc-r1-mut.5EXF/m1_textmode.out`).

**Evidence:** `scripts/override-log-prefilter.py:62-71`; `S/fc-r1-probe.vckc/exits.out`; `S/fc-r1-mut.5EXF/m1_textmode.out`

---

## Claim 41: diff_facts docstring: "Paths the changed lines name, and identifiers (from code files only: names defined, and snake_case words). Changed paths come from --name-only, which also lists binary, mode-only and quoted names."

**Location:** `scripts/override-log-prefilter.py:75-77`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers binary names (bats case 4), quoted and space-containing names (probe), and the code-files-only gate. It does not execute a mode-only change (static: `--name-only` lists mode changes).

Bats `binary files and both sides of a rename count as changed paths` passes. The probe's 9 changed paths include `my file.sh` and the quoted non-ASCII `.py`, and both gave ident rows (`S/fc-r1-probe.vckc/diff-shapes.out`). `if not prose:` gates idents (`:99`).

**Evidence:** `scripts/override-log-prefilter.py:74-102`, `:192-193`; `S/fcfinal-r1-bats.txt`; `S/fc-r1-probe.vckc/diff-shapes.out`

---

## Claim 42: "# not splitlines(): \f or \r inside a line"

**Location:** `scripts/override-log-prefilter.py:80`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the diff text only. The log keeps `splitlines()` (Claim 39).

Mutant `m2_splitlines` (`diff_text.splitlines()`) fails golden and the two-dot case (`S/fc-r1-mut.5EXF/m2_splitlines.out`: "summary line: … 7 of 12 rows").

**Evidence:** `scripts/override-log-prefilter.py:80`; `S/fc-r1-mut.5EXF/m2_splitlines.out`

---

## Claim 43: "# file header, not "-- x"" and "# git quotes unusual names"

**Location:** `scripts/override-log-prefilter.py:84-85`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers content lines starting with `-- `/`++ ` inside a hunk, quoted `+++ "b/…"` headers, and the trailing tab git adds after names with a space. It does not cover a quoted name with escape sequences that break the `a/`/`b/` prefix test.

Mutant `m4_headers_anywhere` fails golden (`S/fc-r1-mut.5EXF/m4_headers_anywhere.out`). The probe diff shows `+++ "b/t\303\203\302\251st.py"$` and `+++ b/my file.sh^I$`, and both files contributed idents (`S/fc-r1-probe.vckc/diff-shapes.out`).

**Evidence:** `scripts/override-log-prefilter.py:84-89`; `S/fc-r1-mut.5EXF/m4_headers_anywhere.out`; `S/fc-r1-probe.vckc/diff-shapes.out`

---

## Claim 44: distinctive docstring: "a name needs 4+ characters, one of _, -, a digit or an inner capital, and to be outside COMMON_IDENTS"

**Location:** `scripts/override-log-prefilter.py:106-108`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the predicate.

`:109-110`: `return (len(name) >= 4 and name not in COMMON_IDENTS and bool(re.search(r"[_\-0-9]|.[A-Z]", name)))`.

**Evidence:** `scripts/override-log-prefilter.py:105-110`

---

## Claim 45: "# --no-renames: a renamed file is its old and its new path."

**Location:** `scripts/override-log-prefilter.py:191`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers `--name-only` with a rename.

Bats case 4 (`git mv scripts/other.sh scripts/moved.sh` plus `blob.bin`) asserts `3 changed paths` and `L13 path` for the old name, and passes (`S/fcfinal-r1-bats.txt`).

**Evidence:** `scripts/override-log-prefilter.py:191-193`; `S/fcfinal-r1-bats.txt`

---

## Claim 46: "# Diff config is input: fixed prefixes, no textconv, all text; -M: a move is no edit."

**Location:** `scripts/override-log-prefilter.py:194`
**Type:** Behavioral / Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers prefixes (under `diff.noprefix`), `--text` (under a `-diff` attribute) and `-M` (pure rename). `--no-textconv` is not executed; it is a static flag read.

Mutants `m5_noprefix` and `m3_notext` each fail golden (`S/fc-r1-mut.5EXF/*.out`). In the pure-rename probe, `big_name` in the moved file did not tag its row `ident` (`S/fc-r1-sub.*/submodule-rename.out`; the diff shows `similarity index 100%` and no hunk).

**Evidence:** `scripts/override-log-prefilter.py:194-196`; `S/fc-r1-mut.5EXF/m3_notext.out`, `m5_noprefix.out`; `S/fc-r1-sub.*/submodule-rename.out`

---

## Claim 47: "# A...B lists both sides' commits unless asked for the right side only."

**Location:** `scripts/override-log-prefilter.py:197`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Same as Claim 30.

See Claim 30: `rev-list sym: 2 right-only: 1`.

**Evidence:** `S/fc-r1-sub.*/submodule-rename.out`

---

## Claim 48: "Scan `docs/reviews/override-log.md` during Step 3.5 of 'Before You Begin' (through its pre-filter script) and surface every matching row in both deliverables"

**Location:** `skills/code-review/SKILL.md:73`
**Type:** Architectural
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the parenthesis against Step 3.5. It does not cover the sentinel text that follows.

Step 3.5 sends the scan through the script only for a git-range scope with a clean run. It reads `docs/reviews/override-log.md` "in full instead when the scope is not a git range (`--files`, `--staged`, `--pr`), or when the script exits non-zero or its first output line is not its … summary" (`:173`). aa3530c3 amended the Important Reminders bullet to name both paths ("the rows its pre-filter prints, or the whole file where Step 3.5 says to read it in full", `:1349-1350`), but line 73 still names only the script. The precise version: "(through its pre-filter script, or in full where Step 3.5 says)".

**Evidence:** `skills/code-review/SKILL.md:73`, `:173`, `:1348-1350`

---

## Claim 49: Step 3.5: "get the candidates from the installed copy, `python3 ~/.claude/scripts/override-log-prefilter.py --range <scope> --branch <branch under review>` … never the reviewed branch's own `scripts/` copy … a missing installed copy fails the same way"

**Location:** `skills/code-review/SKILL.md:173`
**Type:** Architectural / Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers that the install chain ships `scripts/` to that path and that a missing file exits non-zero. Today the installed copy is absent, so every run reads in full until a rebuilt image is installed.

See Claim 29. `python3` on a missing file exits 2 with stderr. The flags `--range` and `--branch` exist (`:174-176`).

**Evidence:** `devcontainer-config/link-claude-home.sh:50`; `devcontainer-config/Dockerfile:508`; `S/fc-r1-probe.vckc/exits.out`

---

## Claim 50: Step 3.5: "It prints a `#` summary line, the table header, and each row its mechanical rules tie to the diff (…), verbatim after `L<line> <rules>`, below its summary line (and a `# no row reaches this diff by any rule` line when none does) … Read … in full instead when … the script exits non-zero or its first output line is not its `# override-log-prefilter:` summary"

**Location:** `skills/code-review/SKILL.md:173`
**Type:** Behavioral / Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers what the script prints and that every non-exit-0 path writes nothing to stdout before exiting. Residue: an exit-1 crash during the final `sys.stdout.write` can leave the summary on stdout, but the non-zero exit still falls back.

Bats `refuses()` asserts `[ -z "$output" ]` on every exit-2 case and passes. The summary format is `# override-log-prefilter: N of M rows …` (`:213`). The no-rows line is `:218`. `git()` captures stderr on success, so no git warning reaches line 1 (`:65`).

**Evidence:** `scripts/override-log-prefilter.py:65`, `:209-220`; `test/scripts/override-log-prefilter.bats:131-137`; `S/fcfinal-r1-bats.txt`

---

## Claim 51: Step 3.5: "with Step 1's scope as a git range (`main...HEAD` by default, `<sha>..HEAD` on a loop pass, or the `--range` value)" and the non-range scopes "(`--files`, `--staged`, `--pr`)"

**Location:** `skills/code-review/SKILL.md:173`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers consistency with Step 1. It does not cover a `--range` value with no `..` (single revision), which the script refuses with exit 2, falling back to a full read.

Step 1 defines `git diff main...HEAD` (`:100`), `--files` (`:104`), `--pr 42` (`:105`), `--range abc123..def456` (`:106`) and `--staged` (`:107`), and says "the scope is `<sha>..HEAD`" on a loop pass (`:119`).

**Evidence:** `skills/code-review/SKILL.md:95-125`

---

## Claim 52: Important Reminders: "Step 3.5 reads `docs/reviews/override-log.md` before any findings are rendered (the rows its pre-filter prints, or the whole file where Step 3.5 says to read it in full)"

**Location:** `skills/code-review/SKILL.md:1348-1350`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers consistency with Step 3.5.

This matches `:173` ("Apply the checks below to the printed rows. Read … in full instead when …").

**Evidence:** `skills/code-review/SKILL.md:173`, `:1348-1350`

---

## Claim 53: rubric.md: "`Scan: pre-filter, 41 of 1052 rows`" example, and "The `Scan:` line stays either way and has exactly two forms: `Scan: pre-filter, <N> of <M> rows` from its summary line, or `Scan: full read (<its stderr line, or the scope>)`"; the fixture mirrors it

**Location:** `skills/code-review/references/rubric.md:120`, `:131-132`; `test/skills/code-review/rubric-current-format.md:48`
**Type:** Reference / Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers agreement with SKILL.md Step 3.5's two forms and that the fixture contract suite and rubric_parse test pass with the new line. No test checks the two forms (Claim 9, C13 deferred).

SKILL.md `:173` names `Scan: pre-filter, <N> of <M> rows` and `Scan: full read (<the stderr line, or the scope>)`. `bats test/skills/code-review-format-contract.bats` printed `ok 20`-`ok 22`, exit 0 (`S/fc-r1-contract.txt`). The contract file asks for the fixture to be updated "in the same commit" (`:12-14`), and both changed in this branch.

**Evidence:** `skills/code-review/references/rubric.md:118-132`; `test/skills/code-review-format-contract.bats:12-18`; `S/fc-r1-contract.txt`; `S/fc-r1-blc.txt`

---

## Claim 54: Bats header, case names and setup comments ("the golden case pins each rule's kept and dropped rows; the refusals exit 2. Nothing networked runs."; "do_thing's body changes below its own line, so only the hunk header names it; check() is new, a plain word the ident rule must not use"; "A changed line starting '++ ' is content, not a file header; \f and \r do not end it")

**Location:** `test/scripts/override-log-prefilter.bats:4-5`, `:30-34`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the suite at aa3530c3 and each case name against its assertions. "Nothing networked" means the suite invokes only `git` and `python3`, with no `claude`, `curl`, `gh` or `wget`.

Command: `timeout 300 bats test/scripts/override-log-prefilter.bats`, 18:43:29Z, exit 0, `1..6`, ok 1-6 (`S/fcfinal-r1-bats.txt`). The golden expects `L14 ident` for `do_thing` and no row for `check` (L23 `k` dropped). The `++ The\f design reads\r` line yields `L15 mention`.

**Evidence:** `test/scripts/override-log-prefilter.bats:1-163`; `S/fcfinal-r1-bats.txt`

---

## Claim 55: Commits 36a87982, 1ed1641f and 5789b3ff: removing either half of R6's fix fails the golden test; the `--text` and header-before-hunk fixes "each fail without its fix"; "The golden test now runs under diff.noprefix=true"

**Location:** commit messages 36a87982, 1ed1641f, 5789b3ff; `test/scripts/override-log-prefilter.bats:70-98`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers five single-fix reversions against the HEAD suite. It does not test reverting `--no-textconv` or the misplaced-row refusal.

Command: `timeout 300 bats S/fc-r1-mut.5EXF/<m>/test/scripts/override-log-prefilter.bats`, 18:44Z. Results: orig exit 0; `m1_textmode` exit 1 (golden and two-dot fail); `m2_splitlines` exit 1 (golden and two-dot); `m3_notext` exit 1 (golden); `m4_headers_anywhere` exit 1 (golden and two-dot); `m5_noprefix` exit 1 (golden, "rows differ").

**Evidence:** `S/fc-r1-mut.5EXF/orig.out`, `m1_textmode.out`, `m2_splitlines.out`, `m3_notext.out`, `m4_headers_anywhere.out`, `m5_noprefix.out`

---

## Claim 56: review-fix-loop.md: "This section extends the override-log work that is live in the `code-review` skill (which reads `docs/reviews/override-log.md` before rendering findings on every run) to the iteration loop"

**Location:** `workflows/review-fix-loop.md:223`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers consistency with Step 3.5 (pre-filtered rows or the whole file, both before findings).

`skills/code-review/SKILL.md:173` reads "Read the log's candidate rows **before** rendering any findings", with the full-read fallback in the same paragraph.

**Evidence:** `workflows/review-fix-loop.md:223`; `skills/code-review/SKILL.md:173`

---

## Claim 57: Commit aa3530c3: "Size: 402 code lines against main (the workflow sentence adds 2)"; the listed doc changes; "twelve override-log rows … A5, A16 (Accepted-immutable), A11, C6, C8, C13 (Defer), C4, C9, C12, C14, C15, C16 (Won't-Fix)"; "No behavior change in the script"

**Location:** commit aa3530c3 message
**Type:** Reference / Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the step 1a count (pr-prep.md's command), the commit's diff against 77169d2f and the 12 rows' verdicts.

The pr-prep step 1a command (`git diff --numstat refs/heads/main...HEAD -- ':(top)' ':(top,exclude)docs/' …`) printed 402, and `review-fix-loop.md` is `1 1` (`S/fc-r1-counts.out`). `git diff 77169d2f..aa3530c3 -- scripts/` changes only header lines 15-18 and the `distinctive` docstring (`:106-108`). The research doc diff replaces "16 of the 30 citations" with "31", "29 of 30" with "30 of 31", and adds "a crash exits 1", "were not kept" and "[2] gives back about half the saving". The 12 rows' verdict cells match the list.

**Evidence:** `S/fc-r1-counts.out`; `workflows/pr-prep.md:86-96`; `docs/reviews/override-log.md:1136-1147`

---

## Claim 58: Commit 36a87982: "The second final pass (1ed1641f, fact-check k=3) found that a form feed or a stray \r inside a changed line split it …"; "the golden fixture's research line holds \f and \r"; "Size: 400 code lines against main"

**Location:** commit 36a87982 message
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the finding's source, the fixture line and the size at 36a87982. The "removing either half" part is Claim 55.

`docs/reviews/code-fact-check-report-2026-12-14-override-log-prefilter-final2.md:1` is `**Commit:** 1ed1641f`, and `:24` reads "str.splitlines() also breaks at \f and other separators, and text mode turns a stray \r into a newline". The fixture is `printf '++ The\f design reads\r …'` (`test/scripts/override-log-prefilter.bats:34`). Step 1a at 36a87982 is 400 (`S/fc-r1-counts.out`).

**Evidence:** `docs/reviews/code-fact-check-report-2026-12-14-override-log-prefilter-final2.md:1`, `:24`; `test/scripts/override-log-prefilter.bats:34`; `S/fc-r1-counts.out`

---

## Claims Requiring Attention

### Incorrect
(none)

### Stale
(none)

### Mostly Accurate
- **Claim 10** (`docs/reviews/override-log.md:1145`): row C14 says "about 1,500 commits", but the measured range `3a725bde~1500..3a725bde` holds 4,845 commits. Say "the range `3a725bde~1500..3a725bde` (4,845 commits)".
- **Claim 20** (`docs/working/research-2026-12-14-override-log-prefilter.md:65`): non-table lines above the table header, blank lines and `|---` lines in the entries section are skipped, not refused. Say "a table line above the header, or a non-blank non-separator line after it that is not a dated row, exits 2".
- **Claim 27** (`docs/working/research-2026-12-14-override-log-prefilter.md:93`): the failure-pattern skip list omits 36a87982's instance (a `\f` or stray `\r` splitting a changed line).
- **Claim 48** (`skills/code-review/SKILL.md:73`): "(through its pre-filter script)" omits Step 3.5's full-read fallback, which the Reminders bullet now names.

### Unverifiable
- **Claim 22** (`docs/working/research-2026-12-14-override-log-prefilter.md:43-46`, `:78`, `:82-84`): recall tallies and the 14-review size aggregates need the uncommitted cases list (already deferred as override-log row C6).

## Goal-Alignment Note
- Success criterion (restated verbatim): a code-fact-check report saved at the output path below, structured per the code-fact-check skill, with a `Commit: aa3530c3` line at the top and a Goal-Alignment Note at the end.
- Answered: yes. All 9 focus areas checked, mostly by execution: the bats suite, five fix-reversion mutants, R6 diff-shape and log-shape probes, the measurement table, c62c12bc, the large-range run, the contract tests and the step 1a count.
- Out of scope: commit messages b94b69ca and 437f11fe (already Accepted-immutable, A5 and A16); earlier passes' review reports, except as citation targets; Won't-Fix and Defer judgments in the 12 rows.
- Escalate: nothing blocking. R6's diff-side fix holds against every shape probed. The log side (`scripts/override-log-prefilter.py:126`, text mode plus `splitlines()`) still splits rows at `\f`, `\x1c`-`\x1e`, U+0085 and U+2028/9. A mid-row separator exits 2, which is safe. A separator at the end of a row shifts later `L<line>` numbers with exit 0. A separator followed by `|---` truncates a row with exit 0. No such character is in any current log (Claims 34, 39). Four Mostly accurate doc tightenings remain (Claims 10, 20, 27, 48).
- Decisions I made: I read "an unreadable log" in the header as covering the missing-heading and missing-header refusals (Claim 38). I treated the log-side separator cases as Verified with a named residue rather than Mostly accurate, because no honest-slip input in the current logs triggers them and the mid-row case fails closed. I counted Claim 21's 7c60c192 bytes with the merged branch as `--branch`, the only reading that reproduces 133,965.
