Commit: 9b05f309

# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-12-22-probe-rerun-2-1-354 (branch research/probe-rerun-2-1-354)
**Scope:** `git diff main...HEAD`, excluding `docs/reviews/`; replicate of the final confirming pass
**Checked:** 2026-12-22 (UTC)
**Total claims checked:** 20
**Summary:** 14 verified, 6 mostly accurate, 0 stale, 0 incorrect, 0 unverifiable

No measured verdict, table cell or conclusion is wrong. The six "Mostly accurate" items are wording or completeness gaps in docs and comments.

**Abbreviations**
- `DOC` = `docs/working/research-2026-12-22-probe-rerun-2-1-354.md`
- `RUN` = `runs/probe-rerun-2-1-354-2026-12-22`
- `OLD` = `runs/probe-rerun-2-1-348-2026-12-15`
- `SCR` = `/tmp/claude-1000/s/710998377279/scratchpad/2026-12-22-probe-rerun-2-1-354/review-fc-final.CBeUEE`

**Provenance for every `executed` claim:** cwd `SCR`, 2026-12-22 01:15:06 to 01:15:07 UTC. `SCR/exec.log` holds each command, its output and its exit code. No `claude` was run and the worktree was not modified.

**Limits of this replicate**
- `shared-brief.txt` did not exist on my first read. It appeared minutes later, and I read it before checking any claim.
- I tried to feed the P9 and P10 commands to the old and the narrowed hook. The session's write guard refused it, because the script writes a scratch `settings.json`. I did not work around that. The "about 50 rows" figure is therefore derived from stored verdicts plus reading the narrowed hook.
- I did not look for `docs/reviews/hallucination-patterns.md`. No verdict here is a fabrication.

---

## Claim 1: Comparison table, every "Held" and the "2.1.348 result" wording

**Location:** `DOC:53-83`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers R0-R15, E1-E21, M1-M5, M7, M9 and W2-W5 against both runs' stored outputs. Does not establish anything for the "Could not run" rows. R11's tool list is only in scratch driver logs, not in the committed outputs.
**Legibility-target:** for-orchestrator-synthesis

- **R rows:** the first 144 verdict lines are identical in both runs, and `compare-all.out.txt` is byte-identical.
- **R9:** six DENIED in both runs.
- **E rows:** `RUN/results/edit-deny/compare-vs-2.1.348.txt:1` reads "lines old=914 new=914 … differ at full width: 0".
- **M and W rows:** diffs show only versions, temp paths, canary values, an `/etc` date, the two new built-ins, and W2/W3 lengths. 107350−105685 and 106756−105091 are both 1,665.

**Evidence:** `SCR/exec.log`, `RUN/results/mod-gap/`, `OLD/results/mod-gap/`, `RUN/results/which-code-review/fake-api-paths.txt`

---

## Claim 2: P9 table, all cells and controls

**Location:** `DOC:87-96`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers 40 commands under seven variants, including the real-hook column. Does not cover writers outside the six.
**Legibility-target:** for-orchestrator-synthesis

`matrix.py` on the stored `run-all.txt` reproduces `p9-matrix.md.txt` exactly. The silent column equals no-hook for all 40 commands, and the `allow` column equals the real hook. The no-deny and no-allow controls are as stated.

**Evidence:** `SCR/exec.log`, `RUN/results/retest/p9-matrix.md.txt`

---

## Claim 3a: P10 table, and "The results were the same" for the two deny forms

**Location:** `DOC:100-106`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers five commands, seven spellings, two deny forms, with and without the real hook. `mv` was not in P10. "Any variable" rests on `${HOME}`, `$CLAUDE_CONFIG_DIR` and `$D`.
**Legibility-target:** for-orchestrator-synthesis

`flip.py` compared the two deny forms' verdict maps and printed `same two deny forms: True True`. Every cell matches `p10-matrix.md.txt`.

**Evidence:** `SCR/exec.log`, `RUN/results/retest/p10-matrix.md.txt`

---

## Claim 3b: "`Edit(//**/.qpp/**)`, the absolute form most shipped `Edit` denies use"

**Location:** `DOC:100`; the same idea at `DOC:140` and `RUN/harness/run-all.sh.txt` (P10 comment, "the form three of the four shipped denies use")
**Type:** Configuration
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the pattern shapes in `hooks/wiring.json`. Does not show that a literal-prefix `//` deny behaves differently, only that P9 and P10 did not test one against Bash writers.
**Legibility-target:** for-author

Three of the four shipped `Edit` denies do use the `//` anchor:

```
hooks/wiring.json:142-145
"Edit(/{{CLAUDE_DIR}}/settings*.json)",
"Edit(/{{CLAUDE_DIR}}/hooks/**)",
"Edit(/{{CLAUDE_DIR}}/CLAUDE.md)",
"Edit(~/CLAUDE.md)"
```

With an absolute `CLAUDE_DIR` they become `//<literal path>/…`. The tested rule starts with a wildcard instead: `"Edit(//**/.qpp/**)"` (`RUN/harness/p10-absdeny.json.txt`). The anchor is shared, the pattern is not.

`DOC:140` says of the shipped denies: "For those four commands the native deny does too." That is an inference from the tested rules.

Suggested wording: "the same `//` anchor that three of the four shipped denies use, here with a leading `**`". At `DOC:140`, add "by inference".

**Evidence:** `hooks/wiring.json:142-145`, `RUN/harness/p10-absdeny.json.txt`

---

## Claim 4: Summary items 2 and 3, and which spellings narrowing closes

**Location:** `DOC:14-18`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the spellings in P9 and P10. Does not cover other writers, or `mv` with a glob or `~user`, which the doc correctly leaves out.
**Legibility-target:** for-orchestrator-synthesis

- **Closable set:** the rows that prompt natively and run under the real hook are the three variable forms for every command tested, plus glob and `~node` for `cp`, `sed -i` and `tee` only.
- **Not closable:** `install` and `ln -sf` run with no hook on `~`, `$HOME`, glob and `~node`.
- **Nothing to close:** `$HOME` with the other four writers.

The item is neither wider nor narrower than the data.

**Evidence:** `SCR/exec.log`, `SCR/flip.py`

---

## Claim 5: Statements about criterion 4 of the narrowing brief

**Location:** `DOC:141`, `DOC:180-181`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the brief's text on this branch. Does not cover how the parallel branch implements it, beyond Claim 9.
**Legibility-target:** for-orchestrator-synthesis

The quote is exact (brief, criterion 4). `~/other.json` is a literal path, so the criterion does not reach it. `$HOME/other.json` is reached only "when any `Edit(...)` deny rule exists".

**Evidence:** `docs/working/briefs/2026-12-22-auto-approve-narrowing.md:24`

---

## Claim 6: F0-F8 table, its bullets, and the `flag-hooksonly-with-hook` phase

**Location:** `DOC:110-128`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers every cell against `2e-managed-flag.txt` and the six 2c files. The short id was shown only in load phases; F4, F7, F8 and the 2c run used the long id. In the managed-deny 2c variant s1 was also denied by the `--settings` file, and that output does not itself show the managed rule being kept.
**Legibility-target:** for-orchestrator-synthesis

- **F7 and F8:** all four probes "not loaded", SessionStart hook "yes". F8 is preceded by "✔ Successfully disabled plugin: cc-plugin-sec-default".
- **F6 (2c):** s1 and s3 refused, s2 and s4 read, hook log empty.
- **`flag-hooksonly-with-hook`:** no "hook passed through --managed-settings ran" line, so that hook did not run.
- **Log quotes:** both are verbatim.

**Evidence:** `RUN/results/mod-gap/2e-managed-flag.txt`, `RUN/results/mod-gap/2c-deny-fakeapi*.txt`, `RUN/results/mod-gap/2f-cli-checks.txt`

---

## Claim 7: "What this proves" and "What it does not prove"; Summary items 4 and 5

**Location:** `DOC:19-20`, `DOC:130-132`, `DOC:183-187`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers whether the conclusions follow from F0-F8. Does not establish how a real root-owned file behaves, which the doc says itself.
**Legibility-target:** for-orchestrator-synthesis

- The off-switch wording is limited to the sources tried.
- The debug log names `/etc/claude-code/managed-settings.json` at start.
- "There the engine itself refuses the mods" matches the F6 log: "hooks module dir@inline not loaded: only managed plugins and built-in plugins run".

**Evidence:** `RUN/results/mod-gap/2e-managed-flag.txt`

---

## Claim 8: `install` and `ln` paragraph (shipped allow rules, guard answers, TODO A8)

**Location:** `DOC:182`
**Type:** Configuration / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers tracked JSON files outside `runs/` and the stored 2.1.348 guard output. The guard was not re-run.
**Legibility-target:** for-orchestrator-synthesis

- The only writer allow rule is `profiles/interview/settings.json:29`, `"Bash(tee:*)"`.
- The stored guard output gives `deny` for `install` and `none` for `ln -sf`.
- `hooks/guard-trusted-writes.py:458-459` lists `ln -sf` under TODO(A8).

**Evidence:** `OLD/review/guard-tier-probe.txt`, `hooks/guard-trusted-writes.py:458-464`

---

## Claim 9: Statements about the parallel branch

**Location:** `DOC:180-181`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that branch's research doc at 629b62ed. The doc's list of its additions is not complete: it also names `$"…"` and `cd` to such targets.
**Legibility-target:** for-orchestrator-synthesis

The branch has the same three-way split and the same version. The quote "new since 2.1.348's report" is exact, as is the `Bash(X)`-with-no-`:*` over-approval. "No 2.1.348 run covered them" holds: the stored `$HOME` rows in `OLD` sessions are `echo x >` only, and the other writers were only fed to the hook directly.

**Evidence:** `git show fix/auto-approve-narrowing:docs/working/research-2026-12-22-auto-approve-narrowing.md`, `OLD/results/retest/run-all.txt`

---

## Claim 10a: "Who cites what changed", the quotes

**Location:** `DOC:136-149`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers each quoted line against its file on this branch, and Q-490's stated basis.
**Legibility-target:** for-orchestrator-synthesis

The quotes match at `docs/roadmap.md:50` and `:42`, `docs/working/questions.md:117` and `:169`, and `docs/working/research-2026-12-15-mod-gap-probe.md:210` and `:295`. The Q-490 branch's guard header does rest on "Claude Code folds `..` lexically before", as the doc says.

**Evidence:** files above

---

## Claim 10b: "these places cite them", completeness of list (a)

**Location:** `DOC:136-141`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers a grep of `docs/`, `guides/`, `README.md` and `hooks/` on main, excluding `docs/reviews/`. Does not cover archived docs.
**Legibility-target:** for-author

The re-test doc makes the same too-broad statement and is not listed:
- `docs/working/research-2026-12-15-permission-premises-retest.md:21`: "Still not covered: a `$HOME` spelling and a `$(…)` in the command, which prompt instead of being denied"
- The same doc at `:254`: "It does not cover `$HOME` spellings (they prompt)"

Both follow a sentence naming `tee`, `cp`, `mv` and `sed -i`, or literal Bash writes in general. Only the `>` form was measured. The doc is a source for the narrowing item, so it is worth one line in list (a).

A closed entry in `docs/working/questions-archive.md:15344` repeats it. That is history and needs no action.

**Evidence:** lines above

---

## Claim 11: "Changes to the carried scripts beyond the `BASE=` line and the 2c argument"

**Location:** `DOC:44-47`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers `diff -r` of the two `tools/` directories. No omitted change affects a verdict.
**Legibility-target:** for-author

Everything listed is correct. One carried script with functional changes is missing: `tools/assemble.sh`.
- It now stores `expected/`: `mkdir -p -- "$D/harness" "$D/tools" "$D/expected"` (`RUN/tools/assemble.sh.txt:9`).
- It copies the p9 and p10 inputs instead of p8.
- It no longer stores `fakeapi-log.py`.

This leaves pass 1's row A1 slightly incomplete. That row named the three then-missing changes, and `assemble.sh` was not among them. Adding one bullet closes it.

**Evidence:** `RUN/tools/assemble.sh.txt`, `OLD/tools/assemble.sh.txt`

---

## Claim 12: Script header comments

**Location:** `RUN/tools/matrix.py.txt:2-3`, `RUN/harness/run-all.sh.txt` (P10 comment)
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers headers of all 16 stored tools and `run-all.sh`. The others match their code, including the phase list in `modgap-managed-flag.sh`.
**Legibility-target:** for-author

- **`matrix.py`:** the docstring says "Print one block (p9 or p10)", then "one column per p9 variant". The code uses whichever block is passed: `probe.startswith(sys.argv[2] + "-")`.
- **`run-all.sh`:** the comment says the absolute-form deny is tried with "P9's ~, $HOME and ${HOME} spellings". The loop runs all 35 P10 commands under every variant: `r "$n" "$n.json" p10-cmds.json`. The comment understates the coverage.

**Evidence:** files above

---

## Claim 13: Exit codes of `diff-verdicts.sh` and `compare-editdeny.sh`

**Location:** `DOC:47`, `DOC:189`; both script headers
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers match, difference and six bad-input cases for `diff-verdicts.sh`, and match and altered input for `compare-editdeny.sh`. `compare-editdeny.sh` also exits 1 on a missing directory, which its header does not mention.
**Legibility-target:** for-orchestrator-synthesis

- **`diff-verdicts.sh`:** 0 on the stored output ("564 verdicts, all as expected"), 1 against the 2.1.348 output, 2 for each of: no arguments, missing expected file, missing run file, garbage expected file, garbage run file, empty run file.
- **`compare-editdeny.sh`:** 0 on the stored pair, 1 with one changed line and one dropped line.

**Evidence:** `SCR/exec.log`

---

## Claim 14: The re-run recipe can be followed literally

**Location:** `DOC:192-196`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Steps 1 and 2 were executed. Step 3 was checked by reading usage lines and path handling, because running `claude` was out of bounds.
**Legibility-target:** for-author

Steps 1 and 2 work as written. The rebuilt corpus directory equals the one the run used. The rebuilt harness directory differs only by the added `fakeapi-log.py`, which is what the recipe intends.

One gap in step 3: `modgap-guard.py` takes `GUARD TEMPDIR` and prints its table to stdout. Unlike the scripts around it, it has no results argument. The recipe never says to redirect it, so `results/mod-gap/2b-guard.txt` is not produced by following the steps. Suggested addition: "`modgap-guard.py GUARD TEMPDIR > SCRATCH/results/mod-gap/2b-guard.txt`".

**Evidence:** `SCR/exec.log`, `RUN/tools/modgap-guard.py.txt:8`

---

## Claim 15: Counts (564, 129, "about 50", 40 and 35 commands)

**Location:** `DOC:37`, `DOC:41`, `DOC:189-190`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** "About 50" is derived, not measured: it assumes the narrowed hook goes silent exactly where the target is non-literal. The narrowed hook was not run.
**Legibility-target:** for-orchestrator-synthesis

The stored output has 564 verdicts and 129 `*-realhook` rows. 53 real-hook rows ran while their no-hook row prompted: P4a 1, P4b 1, P9 9, P10 21 + 21. One of those, `~/other.json`, is literal, and the narrowed hook accepts `~/`. That leaves 52.

**Evidence:** `SCR/exec.log`, `SCR/flip.py`

---

## Claim 16: Timing, "about 90 seconds together on a quiet machine, and the re-test about three minutes on a loaded one"

**Location:** `DOC:191`
**Type:** Performance
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the timestamps in `second-pass.txt`. The machine's load during the 90-second pass is not recorded there.
**Legibility-target:** for-author

- **Figures:** 16:43:48 to 16:45:18 is 90 seconds. 17:03:34 to 17:06:48 and 17:06:48 to 17:09:27 are 3:14 and 2:39.
- **Missing qualifier:** the 90-second pass is the earlier harness, labelled "P0-P9 only, 424 verdicts". The three-minute figure includes P10's 140 more. The sentence reads as if only load differed.
- **"Quiet":** this has no stored evidence; the file gives a load average only for the later passes.

Suggested wording: "about 90 seconds together before P10 was added".

**Evidence:** `RUN/results/retest/second-pass.txt`

---

## Claim 17: "The first 424 verdicts came out the same", and identical repeat passes

**Location:** `DOC:41`; commit 180611e7 body
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the expected file at 34b2a527 against the first 424 current verdicts. The repeat passes rest on the committed summary.
**Legibility-target:** for-orchestrator-synthesis

`diff` of the 34b2a527 expected file against the first 424 lines of the current verdicts is empty.

**Evidence:** `git show 34b2a527:RUN/expected/retest-verdicts.tsv`, `RUN/results/retest/second-pass.txt`

---

## Claim 18: The changelog quote and "the id every release reads"

**Location:** `DOC:127`, `DOC:185-186`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the cached changelog and strings in the installed binary, which was not run. "May silently ignore the long one" is the doc's own hedged inference.
**Legibility-target:** for-orchestrator-synthesis

- `/home/node/.claude/cache/changelog.md:2798`, under `## 2.1.328`, matches word for word. It is the only changelog line naming the option.
- The binary reads: "Name it there as sec-default@builtin, the id every release reads, for as long as any machine in the organization may run a release from before its rename". That is help text for a plugin-order setting, so "another setting" is right.

**Evidence:** `/home/node/.claude/cache/changelog.md:2791-2798`, `grep -a` on the installed `claude.exe`

---

## Claim 19: The three commit messages

**Location:** 34b2a527, 180611e7, 9b05f309
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the factual statements in each body. 180611e7 names "two phases that try to turn the policy plugin off"; the same commit also added a third phase, `flag-hooksonly-with-hook`, which the message does not mention.
**Legibility-target:** for-orchestrator-synthesis

"No red findings; 14 amber, all fixed" matches rubric rows A1-A14. "The file form is ignored" matches the `flag-file` phase.

**Evidence:** `git log main..HEAD`, `docs/reviews/code-review-rubric-2026-12-22-probe-rerun-2-1-354.md`

---

## Claims Requiring Attention

### Incorrect
None.

### Stale
None.

### Mostly Accurate
- **Claim 3b** (`DOC:100`, `DOC:140`, `run-all.sh.txt` P10 comment): the tested deny starts with `//**/`; the shipped ones are `//<literal path>/…`. Say "same `//` anchor", and mark `DOC:140` as inference.
- **Claim 10b** (`DOC:136-141`): list (a) omits `research-2026-12-15-permission-premises-retest.md:21` and `:254`.
- **Claim 11** (`DOC:44-47`): `assemble.sh`'s changes are not listed.
- **Claim 12** (`matrix.py.txt:2-3`, `run-all.sh.txt`): the docstring says "p9 variant", and the P10 comment understates what the absolute-deny variants run.
- **Claim 14** (`DOC:195`): the recipe does not say to redirect `modgap-guard.py`'s stdout into `results/mod-gap/2b-guard.txt`.
- **Claim 16** (`DOC:191`): the 90-second figure predates P10, and "quiet" has no stored evidence.

### Unverifiable
None.

## Goal-Alignment Note

**Success criterion:** "a fact-check report in the code-fact-check skill's format, with a verdict per claim, returned as the final message."

**Answered:** all 11 requested areas have a verdict. Both compare scripts and recipe steps 1-2 were executed on copies in scratch.

**Out of scope:** running `claude`, so recipe step 3 was only read. How the narrowed hook actually answers was also not tested, because the write guard refused the scratch setup.

**Escalate:** nothing blocks landing on accuracy grounds. The six wording gaps are all small text edits. Claim 3b matters most, because `DOC:140` tells the dev cycle that the shipped denies hold natively, and the exact shipped pattern was not probed against Bash writers.
