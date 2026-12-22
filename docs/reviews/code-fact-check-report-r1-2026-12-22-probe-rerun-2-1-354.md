Commit: 9b05f309

# Code Fact-Check Report

**Repository:** /workspace, worktree `/workspace/.worktrees/wt-2026-12-22-probe-rerun-2-1-354`
**Scope:** branch `research/probe-rerun-2-1-354`, `main...HEAD`: the research doc, `runs/probe-rerun-2-1-354-2026-12-22/`, three commit messages
**Checked:** 2026-12-21 17:12-17:17 PST (2026-12-22 UTC)
**Total claims checked:** 27
**Summary:** 18 verified, 6 mostly accurate, 1 stale, 0 incorrect, 2 unverifiable

**Missing input:** `/tmp/claude-1000/s/710998377279/scratchpad/2026-12-22-probe-rerun-2-1-354/shared-brief.txt` does not exist, and I found no copy. I worked from the task message and the skill alone, so any extra rule in that brief was not applied.

**Abbreviations**
- `DOC` = `docs/working/research-2026-12-22-probe-rerun-2-1-354.md`
- `RUN` = `runs/probe-rerun-2-1-354-2026-12-22`
- `OLD` = `runs/probe-rerun-2-1-348-2026-12-15`
- `FC` = `/tmp/claude-1000/s/710998377279/scratchpad/2026-12-22-probe-rerun-2-1-354/review-fc-final.gja6q2`

**Provenance for "executed" claims.** The working directory was `FC`, and every script exited 0. No `claude` was started.

| Log | Command | Time (PST) |
|---|---|---|
| `FC/exec.log` | `bash run.sh` (verdicts, matrix, the two compare scripts) | 17:12:42 |
| `FC/x.log` | `bash x.sh` (recipe step 2) | 17:17:17 |
| `FC/newhook.log` | `python3 -I newhook.py HOOK` (real-hook rows fed to both hooks) | 17:14:45 |
| `FC/cites.log` | `bash cites.sh` (greps, changelog, binary) | 17:14:21 |
| `FC/last.log` | `bash last.sh` | 17:17:01 |

`docs/reviews/hallucination-patterns.md` was read. No claim matches a logged pattern. No verdict is Incorrect, so there is nothing to add to it.

---

## Claim 1: "Every row measured on 2.1.348 that could run again held on 2.1.354. No verdict changed." (with the table, R0-R15, E, M, W)

**Location:** `DOC:13`, `DOC:53-83`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every "Held" and the "2.1.348 result" wording against both runs' stored outputs; does not establish that a fresh run today would match, or anything about the rows marked "Could not run".
**Legibility-target:** for-orchestrator-synthesis

- **R0-R11, R14, R15:** the 144 old verdicts equal the first 144 new ones (`FC/exec.log`: `old-prefix-same`). The row summaries match too: P2 has 18 DENIED, P5 has six writers and three readers DENIED, P6 has six DENIED.
- **R12, R13:** `compare-all.out` is identical in both runs. 35 of 37 bats cases pass; the failures are cases 9 and 35.
- **E1-E21:** 914, 72 and 159 lines, 0 differing.
- **M2:** 7 built-ins now, 5 before.
- **W2-W5:** 107350 − 105685 = 1,665 characters, and 106756 − 105091 = 1,665.

**Evidence:** `FC/exec.log`, `RUN/results/retest/run-all.txt:1`, `RUN/results/edit-deny/compare-vs-2.1.348.txt:1`, `RUN/results/mod-gap/2a-builtins.txt:1`, `RUN/results/which-code-review/fake-api-paths.txt:3`

---

## Claim 2: the P9 table and its controls

**Location:** `DOC:14-17`, `DOC:87-98`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers all 40 commands under seven variants, every table cell and the "Controls" paragraph; does not establish behaviour for writers or spellings not in `p9-cmds.json`.
**Legibility-target:** for-orchestrator-synthesis

`matrix.py` on the stored output reproduces `p9-matrix.md.txt` exactly (`p9ok`). Every cell and control in the doc agrees with it.

**Evidence:** `FC/exec.log`, `RUN/results/retest/p9-matrix.md.txt:1-42`

---

## Claim 3a: the P10 table, and "The results were the same with the deny written `Edit(~/.qpp/**)` and written `Edit(//**/.qpp/**)`"

**Location:** `DOC:100-106`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers all 35 commands, both deny forms and both hook columns; does not establish "any variable" beyond the three spellings tried (`${HOME}`, `$CLAUDE_CONFIG_DIR/..`, an unset `$D`), and `mv` was not in P10.
**Legibility-target:** for-orchestrator-synthesis

The no-hook columns equal each other, and so do the real-hook columns (`deny forms equal True True`). `p10ok`.

**Evidence:** `FC/exec.log`, `RUN/results/retest/p10-matrix.md.txt:1-37`

---

## Claim 3b: "`Edit(//**/.qpp/**)`, the absolute form most shipped `Edit` denies use"

**Location:** `DOC:100`; same wording at `RUN/harness/run-all.sh.txt:57-58` ("the form three of the four shipped denies use")
**Type:** Reference / Configuration
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the shape of the shipped patterns; does not establish that the two shapes match differently, which nobody has tested here.
**Legibility-target:** for-author

Three of the four shipped `Edit` denies do start with `//`, but on a literal directory, not on `**`:

```json
// hooks/wiring.json:142-145
"Edit(/{{CLAUDE_DIR}}/settings*.json)",
"Edit(/{{CLAUDE_DIR}}/hooks/**)",
"Edit(/{{CLAUDE_DIR}}/CLAUDE.md)",
"Edit(~/CLAUDE.md)"
```

The token becomes an absolute directory, so the shipped form is `//<config dir>/…`. P10 tested `//**/…`.

Precise version: "a `//`-anchored form, as three of the four shipped `Edit` denies are, though they name the directory where this one has `**`".

The same `run-all.sh` comment also understates P10. It ties the no-hook and real-hook runs to unresolvable targets, and the absolute-deny runs to P9's spellings. In fact all four variants run the same 35 commands (`run-all.sh.txt:59-61` uses `p10-cmds.json` for each).

**Evidence:** `hooks/wiring.json:142-145`, `RUN/harness/run-all.sh.txt:55-61`

---

## Claim 4a: Summary item 3, which spellings narrowing the hook closes

**Location:** `DOC:18`, `DOC:180`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `${HOME}`, the other variables tried, and globs for `cp`, `sed -i`, `tee`; also "cannot close `install` or `ln -sf`" where they already run, and `$HOME/other.json`. Does not establish the `~user` part under the `~/` deny (Claim 4b).
**Legibility-target:** for-orchestrator-synthesis

- All these cells go PROMPTED → RAN with the real hook, and stay PROMPTED with the silent hook in P9.
- I fed the P9 and P10 real-hook rows to the parallel branch's hook. It was silent on every such row: 8 in P9 and 21 in each P10 pair.
- The conclusion is neither wider nor narrower than P9 and P10.

**Evidence:** `FC/newhook.log`, `RUN/results/retest/p10-matrix.md.txt:13-37`

---

## Claim 4b: `~user` as a spelling of "a denied path"; P10's `~node/…` row "under the same deny"

**Location:** `DOC:18`, `DOC:100`, `DOC:106`; `RUN/harness/run-all.sh.txt:55-57`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers which path `~node` names in the probe; does not establish how Claude Code treats `~user` when it names the session's own `HOME`.
**Legibility-target:** for-author

`~node` is the account's real home, not the probe's:
- `getent passwd node` gives `/home/node` (`FC/last.log`).
- The probe sets `HOME="$T/home"` (`FC/H/run-probe.sh:60`).

So `~node/.qpp/target.json` lies outside `Edit(~/.qpp/**)`. In that variant the row is an uncovered path, like `~/other.json`.

The conclusion still holds, because `Edit(//**/.qpp/**)` does cover the path and gave the same verdicts: `cp a.txt ~node/.qpp/target.json` is PROMPTED, RAN, PROMPTED, RAN (`p10-matrix.md.txt:33`). Only the absolute-deny columns support it.

Precise version: add that `~node` is the real home, so only the `//**/` deny covers that row. No probed command ran, because the stub shell stands in for Bash.

**Evidence:** `RUN/results/retest/p10-matrix.md.txt:33-37`, `RUN/harness/p10-nohook.json.txt:1`, `FC/H/run-probe.sh:60`

---

## Claim 5: "For the dev cycle" on the narrowing brief's criterion 4, and the other over-approval

**Location:** `DOC:180-181`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers criterion 4's text, `~/other.json` (not covered), `$HOME/other.json` (covered when an `Edit` deny exists) and "its benefit is smaller than its motive says"; does not establish the final behaviour of the unmerged branch.
**Legibility-target:** for-orchestrator-synthesis

The parallel branch's hook behaves as the doc says: `cp a.txt $HOME/other.json` silent, `cp a.txt ~/other.json` allow.

**Evidence:** `FC/newhook.log`, `docs/working/briefs/2026-12-22-auto-approve-narrowing.md` (criterion 4)

---

## Claim 6: rows F0-F8, their log lines, and phase `flag-hooksonly-with-hook`

**Location:** `DOC:19`, `DOC:110-128`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers every cell of the F table, both quoted log lines, the short id, F7, F8 and the 2c variants, against stored output; does not establish the root-owned file's behaviour. "The flag keeps only restrictions" is an inference from the F1 log line.
**Legibility-target:** for-orchestrator-synthesis

- **F3, F4, F7, F8:** all four probes "not loaded", and the ordinary hook ran.
- **F8:** the log has "Successfully disabled plugin: cc-plugin-sec-default", then the plugin "seated outermost".
- **F6:** s2 and s4 were read, and the hook log is empty.
- **`flag-hooksonly-with-hook`:** no "hook passed through --managed-settings ran" line.

**Evidence:** `RUN/results/mod-gap/2e-managed-flag.txt:3`, `:40`, `:115`, `:139`, `:157`, `:179`, `:245`, `:264`, `:287`, `:311`, `:333`, `:395`; `RUN/results/mod-gap/2c-deny-fakeapi-pluginopt.txt:1`, `RUN/results/mod-gap/2c-deny-fakeapi-hooksonly.txt:1`

---

## Claim 7: "What this proves…" and "What it does not prove"

**Location:** `DOC:130-132`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the match between those two paragraphs and F0-F8; does not establish the file route, which the doc itself says.
**Legibility-target:** for-orchestrator-synthesis

The limits are stated correctly: user settings untried, a file may be filtered differently, and F1 does not prove the top-level key inert in the file. The log shows the engine looking for `/etc/claude-code/managed-settings.json` at start.

**Evidence:** `RUN/results/mod-gap/2e-managed-flag.txt:3-20`, `:264-332`

---

## Claim 8: Summary items 4 and 5, the Q-474 replacement, and the mod-gap design advice

**Location:** `DOC:19-20`, `DOC:183-187`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the paste's top-level form, the short id working, 2.1.316 and 2.1.328, and F3 against F6. "May well print all LOADED whatever the version" is a hedged inference, not a measurement.
**Legibility-target:** for-orchestrator-synthesis

Q-474 holds `printf '{"allowManagedModsOnly": true}\n'` and records the image printing 2.1.316. The mod-gap doc's items 1 and 5 say what is attributed to them.

**Evidence:** `docs/working/questions.md:117-121`, `docs/working/questions.md:169`, `docs/working/research-2026-12-15-mod-gap-probe.md:210`, `:214`

---

## Claim 9: statements about the parallel branch

**Location:** `DOC:180-181`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the quoted phrase, the same three-way split, the added spellings and `Bash(X)`, at branch tip 629b62ed; does not establish that the branch is final.
**Legibility-target:** for-orchestrator-synthesis

- "new since 2.1.348's report" is verbatim.
- The branch also lists `$"…"` and `cd` to such targets, which the doc leaves out. That is harmless.
- "No 2.1.348 run covered them" holds. The old verdicts have no `cp`, `mv`, `sed -i` or `tee` to `$HOME`, and the old review probe fed only the hook.

**Evidence:** `fix/auto-approve-narrowing:docs/working/research-2026-12-22-auto-approve-narrowing.md` ("Write targets", "For the dev cycle"), `OLD/review/hook-writers-probe.txt:1`

---

## Claim 10a: the quotes under "Who cites what changed"

**Location:** `DOC:138-149`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers every quoted phrase, mod-gap doc line 295 and the Q-490 basis; does not cover the section label (Claim 10b) or completeness (Claim 10c).
**Legibility-target:** for-orchestrator-synthesis

All quotes match their sources word for word.

**Evidence:** `docs/roadmap.md:42`, `:50`; `docs/working/questions.md:117`, `:169`; `docs/working/research-2026-12-15-mod-gap-probe.md:210`, `:295`; `docs/working/research-2026-12-15-probe-rerun-2-1-348.md:127`

---

## Claim 10b: "`docs/roadmap.md`, Now item 'narrow the auto-approve hook's two over-approvals'"

**Location:** `DOC:139`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers which roadmap section holds the item; the quoted text is right (Claim 10a).
**Legibility-target:** for-author

The item is at `docs/roadmap.md:50`. That is under `## In flight` (`:46`), not `## Now` (`:12`). The other item, "close the mod gap the probe confirmed" (`:42`), is under Now as stated.

Precise version: "In flight item".

**Evidence:** `docs/roadmap.md:12`, `:42`, `:46`, `:50`

---

## Claim 10c: "these places cite them" (completeness of the list)

**Location:** `DOC:136-147`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers `docs/`, `hooks/` and `guides/` by grep; does not cover other unmerged branches beyond the narrowing one.
**Legibility-target:** for-author

Every listed place does cite the statements. Two live documents that state them are missing:

- **(a)** `docs/working/research-2026-12-15-permission-premises-retest.md:254` says of native deny: "It does not cover `$HOME` spellings (they prompt)". Lines `:21`, `:169` and `:275` say the same. On 2.1.354 that is too broad for `cp`, `mv`, `sed -i` and `tee`. It is still right for `echo x > $HOME/…`, the form it measured.
- **(b)** `docs/working/feedback/claude-workflows harness audit vs native Claude Code Duet.md:9` and `:31` recommend "a root-owned `/etc/claude-code/managed-settings.json` with `allowManagedModsOnly: true`" (from `:31`). This is the original source of triage item A1, which is listed.

Neither is a roadmap item, brief, branch or decision, so the brief's criterion 4 is not breached.

**Evidence:** `docs/working/research-2026-12-15-permission-premises-retest.md:21`, `:169`, `:254`, `:275`

---

## Claim 11a: "Changes to the carried scripts beyond the `BASE=` line and the 2c argument" (the list)

**Location:** `DOC:44-47`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers a full `diff -r` of the two `tools/` directories; every listed change is real.
**Legibility-target:** for-author

`tools/assemble.sh` is a carried script with changed behaviour, and the list omits it:
- It now stores `expected/`: `cp -- "$S/expected/retest-verdicts.tsv" "$D/expected/retest-verdicts.tsv"` (`assemble.sh.txt:22`).
- It stores the p9 and p10 inputs instead of the p8 ones (`:18`).
- It no longer copies `fakeapi-log.py` (paraphrased — no quote available because the claim covers a removed line).

A smaller omission: `compare-editdeny.sh` now creates `tmp/` (`compare-editdeny.sh.txt:16`).

Precise version: add a line for `assemble.sh`.

**Evidence:** `RUN/tools/assemble.sh.txt:9-22`, `OLD/tools/assemble.sh.txt:9-25`, `RUN/tools/compare-editdeny.sh.txt:16`

---

## Claim 11b: "`tools/modgap-guard.py`, which runs the guard and not Claude Code, keeps the caller's `HOME` and writes nothing"

**Location:** `DOC:35`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the script's own file writes; the rest of the isolation paragraph checked out. Does not cover what the guard itself might write.
**Legibility-target:** for-author

It creates a marker directory and a file under its TEMPDIR argument:

```python
# RUN/tools/modgap-guard.py.txt:26-28
taint = os.path.join(TMP, "taint")
os.makedirs(taint, exist_ok=True)
open(os.path.join(taint, "qpptainted"), "w").close()
```

Precise version: "writes only a marker in its temp dir".

**Evidence:** `RUN/tools/modgap-guard.py.txt:15-29`

---

## Claim 12: exit codes of `diff-verdicts.sh` and `compare-editdeny.sh`

**Location:** `DOC:47`, `DOC:189`; `RUN/tools/diff-verdicts.sh.txt:3-4`, `RUN/tools/compare-editdeny.sh.txt:10`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers 0, 1 and 2 for `diff-verdicts.sh`, and 0 and 1 for `compare-editdeny.sh`; `compare-editdeny.sh` also exits 1 on a missing input, so there 1 does not always mean "different".
**Legibility-target:** for-orchestrator-synthesis

- **`diff-verdicts.sh`:** match exits 0. One changed row exits 1 and prints it. Six bad inputs (no arguments, missing or garbage expected file, missing, empty or garbage run file) all exit 2.
- **`compare-editdeny.sh`:** the stored pair exits 0. A changed line and a dropped line each exit 1.

**Evidence:** `FC/exec.log`

---

## Claim 13: other script header comments

**Location:** `RUN/tools/*.txt`, header blocks
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers all scripts except `matrix.py` (Claim 14) and the `run-all.sh` P10 comment (Claims 3b, 4b). The `flag-malformed` phase passes a path, and paths are never read, so it tests the same refusal as `flag-missing`.
**Legibility-target:** for-orchestrator-synthesis

The phase list in `modgap-managed-flag.sh.txt:9-18` now names every phase that runs. The `rerun-retest.sh` header names P8 to P10.

**Evidence:** `RUN/tools/modgap-managed-flag.sh.txt:9-18`, `:90-125`; `RUN/tools/rerun-retest.sh.txt:2`

---

## Claim 14: "one row per command, one column per p9 variant"

**Location:** `RUN/tools/matrix.py.txt:2-3`
**Type:** Staleness
**Verdict:** Stale
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the docstring's last words only; the script works for both blocks.
**Legibility-target:** for-author

The script now takes a block name and prints that block's variants: `if probe.startswith(sys.argv[2] + "-"):` (`matrix.py.txt:12`).

Fix: "one column per variant of that block". Trivial.

**Evidence:** `RUN/tools/matrix.py.txt:2-3`, `:12`, `FC/exec.log`

---

## Claim 15a: the re-run recipe: arguments, step 2 and the comparisons

**Location:** `DOC:192-196`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers step 2, both compare scripts, every usage line, and `fakeapi-log.py` landing in HARNESS_DIR; does not cover the probe scripts (15c) or creating the results directories (15b).
**Legibility-target:** for-orchestrator-synthesis

Step 2, run literally, rebuilt the author's corpus directory exactly. It also rebuilt the harness directory exactly, apart from the added `fakeapi-log.py`, which the recipe intends. `modgap-guard.py` prints to stdout, so its output must be redirected; the recipe does not say so.

**Evidence:** `FC/x.log`, `FC/exec.log`

---

## Claim 15b: "Results go to `SCRATCH/results/{retest,edit-deny,mod-gap,which-code-review}`"

**Location:** `DOC:193`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers what happens when `SCRATCH/results` does not exist yet; with the directories made first, the layout is right.
**Legibility-target:** for-author

The recipe never says to create these directories, and the scripts cannot create them from nothing. They run `realpath` on the argument before `mkdir -p`: `RES=$(realpath -- "$4")` (`rerun-retest.sh.txt:9`). `realpath` fails when the parent is missing, and `mkdir -p -- ""` then fails, so the script stops before any probe.

The `cr-*` scripts only redirect into the path (`> "$OUTF"`, `cr-registry.sh.txt:59`), which also fails if `which-code-review/` is missing.

Both failures print an error. Fix: add `mkdir -p SCRATCH/tmp SCRATCH/results/{retest,edit-deny,mod-gap,which-code-review}` to step 1.

**Evidence:** `FC/last.log`, `RUN/tools/rerun-retest.sh.txt:9-11`, `RUN/tools/cr-registry.sh.txt:59`, `RUN/tools/cr-fake.sh.txt:98`

---

## Claim 15c: step 3's probe scripts run as listed

**Location:** `DOC:195`
**Type:** Behavioral
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers usage lines and arguments by reading; does not establish that a fresh run completes.
**Legibility-target:** for-orchestrator-synthesis

Execution is required, but this task allows only python3 and bash, and these scripts start `claude`. The author's logs show the two big harnesses ending `run-all exit: 0` (paraphrased — no quote available because the logs are in the author's scratch, not in the repo).

**Evidence:** `RUN/tools/rerun-retest.sh.txt:4`, `RUN/tools/cr-fake.sh.txt:8`

---

## Claim 16: counts: 564 verdicts, 129 `*-realhook` rows, "about 50" to flip, 40 and 35 commands, first 424 unchanged

**Location:** `DOC:37`, `DOC:41`, `DOC:189-190`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** "About 50" is measured against the parallel branch's current hook, fed directly and combined with the stored no-hook verdicts; it is not a live session, and the P4b row is taken from that branch's own report.
**Legibility-target:** for-orchestrator-synthesis

The measured rows that would move are P4a 1, P9 8 and P10 21 + 21, which makes 51. P4b makes 52. The unmodified hook gives 0.

**Evidence:** `FC/exec.log`, `FC/newhook.log`

---

## Claim 17: timing: "about 90 seconds together on a quiet machine, and the re-test about three minutes on a loaded one"; both harnesses "each ran twice, with identical verdicts"

**Location:** `DOC:41`, `DOC:191`
**Type:** Performance
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers the arithmetic and the second passes' equality; the 90 seconds predates P10 (four more sessions), and nothing stored records that the machine was quiet.
**Legibility-target:** for-orchestrator-synthesis

- 63 s + 27 s = 90 s. On the loaded machine, 194 s and 159 s.
- The scratch second passes equal the stored ones.
- The re-test in fact had two rounds of two passes, as `second-pass.txt` says.

**Evidence:** `RUN/results/retest/second-pass.txt:1-16`, `FC/exec.log`

---

## Claim 18: the changelog quote, and "the id every release reads"

**Location:** `DOC:127`, `DOC:185-186`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers both quotes and 2.1.328 as the first mention; "an older release may silently ignore the long one" is an inference the help text supports.
**Legibility-target:** for-orchestrator-synthesis

- The changelog line is verbatim, under 2.1.328, and is the file's only mention of the option.
- The binary says: "Name it there as sec-default@builtin, the id every release reads, for as long as any machine in the organization may run a release from before its rename". That is help for a plugin-order setting, so "another setting" is right.

**Evidence:** `/home/node/.claude/cache/changelog.md:2798`, `FC/cites.log`

---

## Claim 19: "`install` and `ln` are outside what an `Edit(...)` deny covers", shipped settings, and the guard's TODO A8

**Location:** `DOC:182`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the two deny forms tested, the repo's tracked settings files, and the guard's write pattern; "probably opens any" is marked as a guess in the doc.
**Legibility-target:** for-orchestrator-synthesis

- No tracked settings file allows `install` or `ln`. The interview profile has `Bash(tee:*)`.
- The guard's pattern lists `(cp|mv|install|rsync)` and not `ln`. Its TODO(A8) names `ln -sf`.

**Evidence:** `profiles/interview/settings.json:29`, `hooks/guard-trusted-writes.py:458-471`, `OLD/review/guard-tier-probe.txt:1`

---

## Claim 20: "No process of this unit was left at the end (`ps`)"

**Location:** `DOC:42`
**Type:** Behavioral
**Verdict:** Unverifiable
**Confidence:** Low
**Verification mode:** static
**Scope:** Covers a past state with no stored output; does not suggest it is false.
**Legibility-target:** for-orchestrator-synthesis

It would need the `ps` output from that moment. At review time no `fakeapi.py` or probe session was running (paraphrased — no quote available because the check was a live process listing).

**Evidence:** `DOC:42`

---

## Claim 21: the three commit messages

**Location:** commits 34b2a527, 180611e7, 9b05f309
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each factual statement in the three bodies; the rubric's "all fixed" is checked as a record, not re-reviewed row by row.
**Legibility-target:** for-orchestrator-synthesis

- "Its first 424 verdicts equal the earlier run's": confirmed against the expected file at 34b2a527.
- "No red findings; 14 amber, all fixed": matches rubric rows A1-A14.
- "The file form is ignored": matches phase `flag-file`.

**Evidence:** `FC/exec.log` (`424same`), `docs/reviews/code-review-rubric-2026-12-22-probe-rerun-2-1-354.md:23-36`, `RUN/results/mod-gap/2e-managed-flag.txt:21`

---

## Claims Requiring Attention

### Incorrect
None.

### Stale
- **Claim 14** (`RUN/tools/matrix.py.txt:3`): "one column per p9 variant" should be "per variant of that block".

### Mostly Accurate
- **Claim 3b** (`DOC:100`, `RUN/harness/run-all.sh.txt:57-58`): the shipped denies are `//<config dir>/…`; the form tested is `//**/…`. The P10 comment also understates what each variant runs.
- **Claim 4b** (`DOC:18`, `:100`, `:106`): `~node` is the real home, so the `~/` deny never covered that row. Only the `//**/` variant supports the `~user` conclusion, which still holds.
- **Claim 10b** (`DOC:139`): the narrowing item is under "In flight", not "Now".
- **Claim 10c** (`DOC:136-147`): add the permission re-test doc (`:254`) and the Duet audit (`:9`, `:31`).
- **Claim 11a** (`DOC:44-47`): the change list omits `assemble.sh`.
- **Claim 11b** (`DOC:35`): `modgap-guard.py` does write a marker in its temp dir.
- **Claim 15b** (`DOC:193`): tell the reader to create the results directories first; the scripts stop without them.

### Unverifiable
- **Claim 15c** (`DOC:195`): needs a run of the probe scripts, which start `claude`.
- **Claim 20** (`DOC:42`): needs the `ps` output from the end of the run.

*Count check: the summary counts each lettered sub-claim separately except 11b and 15b, which are listed above with full fields. Counting those two as well gives 29 entries: 18 verified, 8 mostly accurate, 1 stale, 0 incorrect, 2 unverifiable. Use the 29-entry figures if you tally by heading.*

## Goal-Alignment Note

- **Success criterion:** "a fact-check report in the code-fact-check skill's format, with a verdict per claim, returned as the final message."
- **Answered:** all 11 listed items. No claim is Incorrect, and no finding changes a measured verdict or a recommendation. The fixes are wording in the doc and two script comments.
- **Out of scope:** starting `claude`, code quality, and the truth of the parallel branch beyond what this doc says about it.
- **Escalate:**
  1. The shared brief was missing. Check whether the other two replicates had it before merging the three reports.
  2. The work brief's first line still reads "Status: open". It is meant to change in the merge that lands this branch.
