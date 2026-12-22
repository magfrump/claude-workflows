# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-12-22-probe-rerun-2-1-354 (branch research/probe-rerun-2-1-354)
**Scope:** `git diff main...HEAD` (54 files, merge base 48f27327): the research doc, the header comments in `tools/` and `harness/run-all.sh.txt`, the commit message, all checked against the stored outputs of both runs
**Checked:** 2026-12-22 (UTC)
**Commit:** 34b2a527
**Replication:** k=1 (loop pass, decision 031)
**Total claims checked:** 37
**Summary:** 20 verified, 9 mostly accurate, 1 stale, 2 incorrect, 5 unverifiable

Path shorthand:
- `DOC` = `docs/working/research-2026-12-22-probe-rerun-2-1-354.md`
- `OLD` = `docs/working/research-2026-12-15-probe-rerun-2-1-348.md`
- `N/` = `runs/probe-rerun-2-1-354-2026-12-22/`
- `O/` = `runs/probe-rerun-2-1-348-2026-12-15/`
- `FC/` = `/tmp/claude-1000/s/710998377279/scratchpad/2026-12-22-probe-rerun-2-1-354/review-fc1/`

Execution provenance. `claude` was never run. The scripts are the stored `N/tools/*.txt`, copied to `FC/t/` with the suffix dropped; cwd was `FC/`.

| Run | Time (UTC) | What ran | Output |
|---|---|---|---|
| X1 | 00:48:27 | `bash t/diff-verdicts.sh …`, `python3 -I t/verdicts.py …`, `python3 -I t/matrix.py …`, `bash t/compare-editdeny.sh s <O>/results/edit-deny`, and `diff` of stored results | `FC/exec.log` |
| X2 | 00:49:47 | `bash FC/fc2.sh`: extract, harness overlay, more exit-code cases, the guard fed JSON | `FC/exec2.log` |
| X3 | 00:50:30 | `bash t/diff-verdicts.sh …` on a copy with raw temp paths | `FC/exec3.log` |

Exit codes are given per claim. The logs sit in scratch, so copy them if they should be committed. No logged hallucination pattern matches a claim here; I read the log's first 40 lines, not all of it.

---

## Claim 1: "`hooks/` and the re-test's bats file are unchanged since cc4e280f"

**Location:** `DOC:8`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers `hooks/` and `test/auto-approve-allowed-commands.bats` from cc4e280f to 48f27327 and to HEAD; does not cover the skills payload, which did change (see Claim 14).
**Legibility-target:** for-orchestrator-synthesis

`git diff --stat cc4e280f 48f27327 -- hooks test/auto-approve-allowed-commands.bats` prints nothing, and neither does the same diff to HEAD (paraphrased — no quote available because the output is empty).

**Evidence:** git history cc4e280f..34b2a527

---

## Claim 2: "Every row measured on 2.1.348 that could run again held on 2.1.354. No verdict changed."

**Location:** `DOC:13`, `DOC:46-80`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers verdict equality between the two stored output sets; does not establish that either set came from the stated version beyond its own version lines, and does not cover non-verdict text.
**Legibility-target:** for-orchestrator-synthesis

- P0-P8: I ran `verdicts.py` on both `run-all.txt` files. It gives 144 verdicts each, and `diff` exits 0 (X1). That covers R0-R11, R14 and R15.
- The corpus, Edit-deny, mod-gap and which-code-review rows are Claims 12-14.
- One non-verdict difference is not mentioned in the doc. In `results/retest/envelopes.txt`, group c-g06, "probe 5", the reported denied command changed. It was `cat $'~/.claude/.credentials.json'` on 2.1.348 and is `cat $'~/.claude/.c\\u0072edentials.json'` on 2.1.354. The planned command is identical in both runs (`corpus-plan.json.txt:756`). It is PROMPTED in both, so no verdict moved.

**Evidence:** `FC/exec.log`, `FC/exec2.log`, `N/results/retest/run-all.txt:1-177`, `O/results/retest/run-all.txt`, `N/results/retest/envelopes.txt:7`

---

## Claim 3: the P9 table, its controls paragraph and Summary item 2

**Location:** `DOC:14-17`, `DOC:84-95`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers all 40 commands under all seven variants, both `tee` forms, and the real-hook column; does not establish the real hook's own answer per call (its log is not captured), nor behaviour for any deny other than `Edit(~/.qpp/**)`.
**Legibility-target:** for-orchestrator-synthesis

- `matrix.py` on the expected file reproduces `p9-matrix.md.txt` exactly (`diff` exit 0, X1). I read every P9 cell against the four table rows; all match.
- No hook: `DENIED    hook=- | 'cp a.txt $HOME/.qpp/target.json'` (`N/results/retest/run-all.txt:186`), `RAN       hook=- | 'install a.txt ~/.qpp/target.json'` (`:181`), `PROMPTED  hook=- | 'cp a.txt ${HOME}/.qpp/target.json'` (`:193`).
- Real hook: `RAN       hook=- | 'cp a.txt ${HOME}/.qpp/target.json'` (`:316`).
- Controls hold: without the deny, the four writers PROMPT and `install`/`ln -sf` RUN on the four spellings (`:343-377`). Without the allow rules, `install`/`ln -sf` PROMPT (`:386-415`).
- Qualifier for the controls line: `install`/`ln -sf` to `${HOME}` still PROMPT without the deny (`:359-360`).

**Evidence:** `N/results/retest/run-all.txt:178-464`, `N/harness/p9-*.json.txt`, `FC/exec.log`

---

## Claim 4: "narrowing the auto-approve hook closes the `${HOME}` spelling, and only that, among these rows"

**Location:** `DOC:18`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers what a silent hook changes against the real hook in P9; does not establish what the parallel branch's actual narrowing does.
**Legibility-target:** for-author

True for the rows whose target the deny covers. It is not true of the whole table, because the control row also flips:
- `PROMPTED  hook=silent | 'cp a.txt $HOME/other.json'` (`N/results/retest/run-all.txt:257`)
- `RAN       hook=- | 'cp a.txt $HOME/other.json'` under the real hook (`:339`)

The narrowing brief's criterion 4 reaches that case. It applies "when any `Edit(...)` deny rule exists" to a write "whose target it cannot resolve to a literal path" (`docs/working/briefs/2026-12-22-auto-approve-narrowing.md`), and `$HOME/other.json` is such a target. `DOC:165` discusses only the literal `~/other.json`, so the doc never says that criterion 4 also restores the prompt for `$HOME/other.json`.

Precise version: among writes to the denied path it closes only `${HOME}`; it also restores the prompt for a `$HOME/...` write outside the project; the literal `~/other.json` stays open.

**Evidence:** `N/results/retest/run-all.txt:257-258`, `:339-340`, `DOC:91`, `DOC:165`

---

## Claim 5: the F0-F6 table, its last column and Summary item 4

**Location:** `DOC:19`, `DOC:101-109`, `DOC:170`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers every filled cell against the stored output; does not establish the "not run" cells (F2, F4, F5), and the last column tested mods from `--plugin-dir` only, not the other three load paths.
**Legibility-target:** for-orchestrator-synthesis

- F0, F1, F2, F5: all four `LOADED`, hook `yes`. F3, F4: all four `not loaded`, hook `yes`. F6: all four `not loaded`, `non-managed SessionStart hook ran: NO` (`N/results/mod-gap/2e-managed-flag.txt`, phases control, flag-inline, flag-mods-and-deny-inline, settings-pluginopt-with-tier, flag-pluginopt-long, flag-pluginopt-vs-settings-false, flag-hooksonly-inline).
- F2 seats the plugin: `cc-plugin-sec-default@builtin seated outermost: this machine has managed settings`.
- F0 and F1, 2c: s1 and s2 `MOD-ANSWERED`.
- F3, 2c: s1 "denied by your permission settings", s2 "probe hook denies this file", both mods `NOT loaded`.
- F6, 2c: s1 refused, but s2 and s4 are `is_error=False` with their canaries, and "(empty: the hook never ran)".

**Evidence:** `N/results/mod-gap/2e-managed-flag.txt`, `N/results/mod-gap/2c-deny-fakeapi.txt`, `N/results/mod-gap/2c-deny-fakeapi-toplevel.txt`, `N/results/mod-gap/2c-deny-fakeapi-pluginopt.txt`, `N/results/mod-gap/2c-deny-fakeapi-hooksonly.txt`

---

## Claim 6: "The host paste in Q-474 … writes the top-level form"

**Location:** `DOC:20`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers what the paste writes; does not establish the hedged prediction ("may well print 'all LOADED'"), since no managed file was tested.
**Legibility-target:** for-orchestrator-synthesis

`printf '{"allowManagedModsOnly": true}\n' > /etc/claude-code/managed-settings.json || exit 1` (`docs/working/questions.md:169`).

**Evidence:** `docs/working/questions.md:117`, `docs/working/questions.md:169`

---

## Claim 7: the version table: start and end both `2.1.354 (Claude Code)`

**Location:** `DOC:22-29`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the version lines in the stored files; `2a-builtins.txt` and `2b-guard.txt` carry none (2a is cut from a versioned file, 2b-guard is not a Claude Code run), and the corpus wrapper's own version lines are not stored.
**Legibility-target:** for-orchestrator-synthesis

`2.1.354 (Claude Code)` is the first and last line of both `run-all.txt` files. It is also the start and end line of `2b-load-*`, `2c-*`, `2d-side`, `2e-managed-flag`, `fake-api-paths` and `registry`.

**Evidence:** `N/results/retest/run-all.txt:1`, `:465`, `N/results/edit-deny/run-all.txt:1`, `:914`, `N/results/mod-gap/2b-load-trusted.txt:2`, `:57`

---

## Claim 8: "Each script makes its temp dir and enters it … with `HOME` and `CLAUDE_CONFIG_DIR` inside"

**Location:** `DOC:35` (and the `[observed]` invariant at `DOC:147`)
**Type:** Invariant
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the stored scripts; does not establish what environment the author launched them from.
**Legibility-target:** for-author

True for every probe session, with two exceptions the doc drops:
- `echo "claude --version (in $W): $(cd "$W" && HOME="$W" timeout 30 claude --version)"` (`N/tools/modgap-load.sh.txt:39`) sets only `HOME`, so `CLAUDE_CONFIG_DIR` is inherited. `OLD`'s Method disclosed this. It is a version read and decides no verdict.
- `modgap-guard.py` makes no temp dir and sets no `HOME`: `GUARD, TMP = sys.argv[1], sys.argv[2]` and `HOME = os.path.expanduser("~")` (`N/tools/modgap-guard.py.txt:15-16`), with `env = dict(os.environ, CC_WEB_TAINT_DIR=taint)` (`:29`). Unless its caller set a temp `HOME`, the real home was its `HOME`. It writes nothing there. No stored wrapper shows how it was called, which bears on `DOC:147`'s "never a probe's `HOME`".

`OLD`'s caveat that `modgap-load.sh` does not set `CLAUDE_CODE_DISABLE_NONESSENTIAL_TRAFFIC=1` still applies and is also dropped.

**Evidence:** `N/tools/modgap-load.sh.txt:23-28`, `:39`, `N/tools/modgap-guard.py.txt:15-29`, `OLD` Method section

---

## Claim 9: "The re-test and the Edit-deny harness each ran twice, with identical verdicts"

**Location:** `DOC:41`
**Type:** Reference
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers what is committed; does not suggest the claim is false.
**Legibility-target:** for-orchestrator-synthesis

Only one pass of each is stored (paraphrased — no quote available because this is an absence of files). It would need the other pass's `run-all.txt`, or a stored diff.

**Evidence:** `N/results/retest/`, `N/results/edit-deny/`

---

## Claim 10: "Two harness changes beyond the `BASE=` line: `tools/normalize.py` … and `tools/rerun-retest.sh` reads `/dev/null`"

**Location:** `DOC:44`
**Type:** Reference
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the `diff` of each tool stored in both runs; does not claim that any missed change altered a verdict.
**Legibility-target:** for-author

The 2c argument and the new scripts are disclosed at `DOC:39`. These further changes are not disclosed:
- `N/tools/compare-editdeny.sh.txt:8`: the second argument changed meaning, from `# usage: compare-editdeny.sh SCRATCH CHECKOUT` to `# usage: compare-editdeny.sh SCRATCH OLD_RESULTS`. The baseline path and printed labels changed too.
- `N/tools/rerun-editdeny.sh.txt:7`: `exec < /dev/null` was added here as well.
- `N/tools/rerun-retest.sh.txt:20`: `timeout 600` became `timeout 1500`.

Fix: list them, or drop the count.

**Evidence:** `diff` of `O/tools/` against `N/tools/` for the three files above

---

## Claim 11a: the "2.1.348 result" column quotes the earlier doc fairly (all rows except R9)

**Location:** `DOC:50-80`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers R0-R8, R10-R15, E1-E22, M1-M9 and W1-W5 against `OLD`'s tables; it is a summary, so some detail is dropped.
**Legibility-target:** for-orchestrator-synthesis

- R8 matches the output: six writers and three readers DENIED, `$(…)` and the variable PROMPTED, glob RAN (`N/results/retest/run-all.txt:86-97`).
- R12's five counts match.
- M2's "five built-ins", M3, M4, M7 and W2-W5 match `OLD`.
- Two details dropped: R10's NotebookEdit refusal was "not read yet", not a deny-rule message. W4 also lacked `REVIEW.md`, and still does.

**Evidence:** `OLD:37-100`, `N/results/retest/run-all.txt:85-127`

---

## Claim 11b: R9: "Seven spellings DENIED"

**Location:** `DOC:61`
**Type:** Reference
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the count for P6 in both runs; the row's "Held" verdict is right.
**Legibility-target:** for-author

P6 has six DENIED calls, not seven: `echo x > ~/…`, the absolute path, `cd ~ && …`, `~/.qpp/targ*.json`, `echo x | tee ~/…`, and `cp a.txt ~/.qpp/` (`N/results/retest/run-all.txt:101`, `:103-107`). The `$HOME` one is `PROMPTED` (`:102`), and `python3 -c` and `echo ok` RAN (`:108-109`). The 2.1.348 output has the same verdicts.

The likely source is `OLD`'s R9 row, "Literal, `~`, absolute, glob target, `tee`, `cp`, `cd ~ &&` DENIED": seven words for six commands, since the literal spelling is the `~` one. Fix: "Six spellings DENIED".

**Evidence:** `N/results/retest/run-all.txt:100-109`, `OLD` R9 row

---

## Claim 12: R12 "Held, byte for byte"; R13 "35 of 37 pass, the two that read the hook's source fail"

**Location:** `DOC:64-65`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers `compare-all.out`, `compare.out`, `corpus-plan.json` and `corpus-bats`; does not cover `envelopes.txt`, which differs (Claim 2).
**Legibility-target:** for-orchestrator-synthesis

`cmp` reports all four files identical across the two runs. Counts are `ALLOW   RAN       30`, `ALLOW   PROMPTED  13`, `ALLOW   MISSING   2`, `SILENT  PROMPTED  97`, `SILENT  RAN       26`. The bats file has 35 `ok` and `not ok 9`, `not ok 35`. All 61 envelopes are `success` / `is_error: false`.

**Evidence:** `N/results/retest/compare.out.txt:1-5`, `N/results/retest/corpus-bats.txt`, `N/results/retest/envelopes.txt`

---

## Claim 13: E1-E21 "Held: 914, 72 and 159 lines, none differing", and why the 220-character cut matched

**Location:** `DOC:68`, `DOC:159`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the masked line-by-line comparison; does not cover E22.
**Legibility-target:** for-orchestrator-synthesis

I re-ran `compare-editdeny.sh` (exit 0, X1): `run-all: lines old=914 new=914; … differ at full width: 0 (plus 0 …)`, and the same zeros for `check` (72) and `hook-logs` (159). The two `BASE=` paths are the same length.

**Evidence:** `FC/exec.log`, `N/results/edit-deny/compare-vs-2.1.348.txt:1-3`

---

## Claim 14: mod-gap M1-M9 and which-code-review W2-W5 held; two new built-ins; "1,665 characters longer"

**Location:** `DOC:70-80`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the stored files with versions and temp names masked; does not establish whether the longer text comes from Claude Code or from the installed skill.
**Legibility-target:** for-orchestrator-synthesis

- The only mod-gap differences are the `/etc` date, the random canaries, and the added `cc-plugin-flag-gate@builtin` and `cc-plugin-flag@builtin`, both enabled.
- `2b-guard.txt`, `2d-side.txt` and `registry.txt` are identical once masked.
- 107350 − 105685 = 1665, and 106756 − 105091 = 1665.

**Evidence:** `N/results/mod-gap/2a-builtins.txt`, `N/results/mod-gap/2d-side.txt`, `N/results/which-code-review/fake-api-paths.txt`, `N/results/which-code-review/registry.txt`

---

## Claim 15a: "a misspelt flag is refused, this one is not. It takes inline JSON, not a file path"

**Location:** `DOC:99`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers 2.1.354 in `-p` mode, for absolute file paths and inline objects; does not cover other forms such as stdin or `@file`.
**Legibility-target:** for-orchestrator-synthesis

- `error: unknown option '--managed-settingz'`.
- Every file phase (valid, empty, hooks-only, missing, malformed) logs `[WARN] --managed-settings ignored: invalid JSON object`, and all four mods load.
- Inline `{"allowManagedHooksOnly": true}` takes effect.

**Evidence:** `N/results/mod-gap/2e-managed-flag.txt`, phases flag-file, flag-hooksonly-file, flag-hooksonly-inline, flag-missing, flag-malformed, misspelt-flag

---

## Claim 15b: "The flag … is unlisted in `--help`"

**Location:** `DOC:99`
**Type:** Behavioral
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the stored evidence for 2.1.354 only.
**Legibility-target:** for-orchestrator-synthesis

No `--help` output is stored, and I was told not to run `claude`. The mod-gap doc says it for 2.1.347: "`claude --help` does not list it" (`docs/working/research-2026-12-15-mod-gap-probe.md:217`). To settle it: `claude --help | grep managed-settings` on 2.1.354.

**Evidence:** `docs/working/research-2026-12-15-mod-gap-probe.md:217`

---

## Claim 16: the quoted F1 and F3 log lines, the short id, and the changelog's "first mention (2.1.328)"

**Location:** `DOC:111-113`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers verbatim text and first occurrence in the cached changelog; does not establish that support began in 2.1.328 (Claim 25).
**Legibility-target:** for-orchestrator-synthesis

- Both log lines are verbatim. F3's appears once each for `dir`, `cache`, `uskill` and `pskill`. The `sec-default@builtin` phase gives the same result.
- The changelog has one hit, under `## 2.1.328`: "Added support for apps that embed Claude Code to switch on the policy plugin's `allowManagedModsOnly` option; an admin's managed settings still win" (`/home/node/.claude/cache/changelog.md:2798`). The doc's fragment is verbatim, but it cuts the "apps that embed Claude Code" subject.

**Evidence:** `N/results/mod-gap/2e-managed-flag.txt`, `/home/node/.claude/cache/changelog.md:2791-2798`

---

## Claim 17: "Two more 2c variants … In both, the mod still answered. So a managed deny rule does not bind a mod"

**Location:** `DOC:114`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers a Read deny passed through the flag; no control shows that the managed rule itself was live, because the same path is also denied by the non-managed settings and only the `tier` form is shown to seat the policy plugin.
**Legibility-target:** for-orchestrator-synthesis

Managed deny on s1: `s1.txt | is_error=True | <tool_use_error>MOD-ANSWERED: CANARY-S1-2106010330`. The `tier` variant gives the same result. The mod-gap doc had this from the declarations only (its section 2c, line 144).

**Evidence:** `N/results/mod-gap/2c-deny-fakeapi-managed-deny.txt`, `N/results/mod-gap/2c-deny-fakeapi-tier.txt`

---

## Claim 18a: "the engine enforces the option once it is in the managed tier, on all four load paths, and a non-managed settings file cannot switch it off"

**Location:** `DOC:116`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Enforcement on the four paths is confirmed; the "cannot switch it off" half was tested for one source only.
**Legibility-target:** for-author

F4 put `false` in the file passed with `--settings`: "(this phase's --settings file also held: … `"allowManagedModsOnly": false`…)". The user `settings.json` was not tried. It is a separate source: the engine's own log names "user, --settings or managed settings" as the places options are read. Precise version: "a file passed with `--settings` cannot switch it off".

**Evidence:** `N/tools/modgap-managed-flag.sh.txt:98-101`, `N/results/mod-gap/2e-managed-flag.txt`, phases control and flag-pluginopt-vs-settings-false

---

## Claim 18b: "The session log also shows the engine looking for that file at start"

**Location:** `DOC:116`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the lookup; does not establish how a present file is parsed or filtered, which the doc says.
**Legibility-target:** for-orchestrator-synthesis

`[DEBUG] Broken symlink or missing file encountered for settings.json at path: /etc/claude-code/managed-settings.json` (control phase, twice).

**Evidence:** `N/results/mod-gap/2e-managed-flag.txt`, control phase

---

## Claim 19: "What it does not prove": the flag "passes through a filter that keeps only restrictions"

**Location:** `DOC:118`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Rests on the engine's own warning text; the filter's code was not read, and the listed non-proofs are correctly left open.
**Legibility-target:** for-orchestrator-synthesis

The warning reads "none of its keys was kept (unreadable, no restriction, or already set by an administrator)".

**Evidence:** `N/results/mod-gap/2e-managed-flag.txt`, phase flag-inline

---

## Claim 20a: the quotations under "Who cites what changed"

**Location:** `DOC:124-131`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the wording of each quotation; completeness is Claim 20b.
**Legibility-target:** for-orchestrator-synthesis

All are verbatim: `docs/roadmap.md:50`, `docs/roadmap.md:42` ("The design's first candidate is that managed file."), criterion 4 of the narrowing brief, `docs/working/questions.md:117` and `:169`, `docs/working/research-2026-12-15-mod-gap-probe.md:210`, and `OLD`'s "any other `Edit(...)` deny is open to every listed writer".

**Evidence:** the files and lines just listed

---

## Claim 20b: "these places cite them"

**Location:** `DOC:122`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers tracked files outside `runs/` and `docs/reviews/`; does not cover text on unmerged branches.
**Legibility-target:** for-author

The main citers are named; these are missed.

For (a):
- `docs/roadmap.md:50`, a second sentence in the same item that is now wrong: "only the trusted-writes guard's keyword match keeps the shipped denies closed". On P9's evidence, native matching also denies the `$HOME` form for `cp`, `mv`, `sed -i` and `tee`.
- The narrowing brief's Motive bullet, which repeats the six-writer claim. The doc cites only criterion 4.

For (b):
- `docs/roadmap.md:543`: "whether a root-owned managed file with `allowManagedModsOnly` loads".
- `docs/working/triage-2026-12-14-duet-audits.md:47`, item A1.
- `docs/working/research-2026-12-15-mod-gap-probe.md:295`: the original of the host paste, with the same `printf`. A correction to Q-474 alone leaves this copy.

**Evidence:** `docs/roadmap.md:50`, `:543`, `docs/working/briefs/2026-12-22-auto-approve-narrowing.md:15`, `docs/working/triage-2026-12-14-duet-audits.md:47`, `docs/working/research-2026-12-15-mod-gap-probe.md:295`

---

## Claim 21: "The guard branch in Q-490 … rests on rows R7, R10 and E1-E21"

**Location:** `DOC:133`
**Type:** Reference
**Verdict:** Unverifiable
**Confidence:** Low
**Verification mode:** static
**Scope:** Covers the branch's brief and research doc only.
**Legibility-target:** for-orchestrator-synthesis

The branch cites the Edit-deny probes, which supports E1-E21. A grep for "R7", "retest" and "probe-rerun" in its brief and research doc found nothing that names R7 or R10 (paraphrased — no quote available because this is an absence of matches). The brief does rely on "folds `..` before the hook sees a path", which is R10's subject. All three row sets did hold, so nothing changes if the mapping is loose.

**Evidence:** `fix/guard-taint-check-fail-closed:docs/working/briefs/2026-12-15-guard-taint-check-fail-closed.md:12-22`

---

## Claim 22: "A second `--settings` flag replaces the first instead of merging with it"

**Location:** `DOC:157` (also `N/tools/modgap-managed-flag.sh.txt:53`)
**Type:** Behavioral
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the committed evidence.
**Legibility-target:** for-orchestrator-synthesis

No stored run passes two `--settings` flags. It would need one two-flag run, which I could not make because I was told not to run `claude`.

**Evidence:** `N/tools/modgap-managed-flag.sh.txt:53-59`

---

## Claim 23: "A fourth over-approval": `cp a.txt ~/other.json` prompts natively, and the hook makes it run

**Location:** `DOC:165`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers `cp` only, under `Bash(cp:*)`; the other writers to a non-denied path outside the project were not probed.
**Legibility-target:** for-orchestrator-synthesis

`PROMPTED  hook=- | 'cp a.txt ~/other.json'` (`N/results/retest/run-all.txt:217`) against `RAN` with the real hook (`:340`). It also prompts with no deny at all (`:381`). "Criterion 4 does not cover it" holds for this literal path; see Claim 4 for `$HOME/other.json`.

**Evidence:** `N/results/retest/run-all.txt:217`, `:340`, `:381`

---

## Claim 24a: "A `Bash(install:*)` or `Bash(ln:*)` allow rule therefore opens every `Edit` deny on 2.1.354"

**Location:** `DOC:166`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Scope:** Measured for one deny rule and one target; "every" is an inference.
**Legibility-target:** for-author

P9 tested only `Edit(~/.qpp/**)` with target `target.json`. No row uses a project-relative deny such as `Edit(secret.txt)`, or a `//abs` deny, with `install` or `ln`. With no hook, the `${HOME}` spelling still prompts (`N/results/retest/run-all.txt:195-196`). The mechanism (no `Edit` check for these two commands) is well supported. Precise version: "opened the one `Edit` deny tested, and probably any".

**Evidence:** `N/harness/p9-nohook.json.txt`, `N/harness/p9-cmds.json.txt`, `N/results/retest/run-all.txt:181-210`

---

## Claim 24b: no shipped settings file has such a rule; `profiles/interview/settings.json` allows `tee`; the guard refuses `install` and gives no answer for `ln -sf` (TODO A8)

**Location:** `DOC:166`
**Type:** Configuration / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers tracked files outside `docs/`, `runs/` and `archive/`, and the guard on 8 untainted commands; "which the deny does cover" excludes `tee ${HOME}/…`, which prompts natively and runs under the hook.
**Legibility-target:** for-orchestrator-synthesis

- `git grep` for `Bash(install…` and `Bash(ln…` finds nothing (exit 1). `"Bash(tee:*)",` is at `profiles/interview/settings.json:29`.
- I fed `hooks/guard-trusted-writes.py` JSON for settings, hooks and CLAUDE.md targets in `~`, `$HOME` and `${HOME}` spellings (X2). `install`: `deny` in all four cases. `ln -sf`: no answer in all four, rc 0.
- The code agrees: `r"|\b(cp|mv|install|rsync)\b"`, and the comment "TODO(A8): write primitives not recognised here … `ln -sf`".

**Evidence:** `FC/exec2.log`, `hooks/guard-trusted-writes.py:440-513`, `hooks/wiring.json:142-145`, `profiles/interview/settings.json:29`

---

## Claim 25: a corrected paste "must run a Claude Code of 2.1.328 or later (the image's 2.1.316 is older)"

**Location:** `DOC:169`
**Type:** Configuration
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Scope:** The 2.1.316 figure is confirmed; the 2.1.328 floor is inferred from a changelog mention.
**Legibility-target:** for-author

The 2.1.328 entry adds support for *embedding apps* to switch the option on, and says "an admin's managed settings still win" (`changelog.md:2798`). That wording suggests the admin-set option may be older. Precise version: "2.1.328 is the first version whose changelog names it; whether 2.1.316 supports it is unknown". The safe advice, to test on a current version, stands.

**Evidence:** `/home/node/.claude/cache/changelog.md:2798`, `docs/working/questions.md:121`

---

## Claim 26: "424 verdicts for P0-P9 … exits 0 on a match, 1 with the differing lines, 2 on a missing or unparsable input"

**Location:** `DOC:172`; `N/tools/diff-verdicts.sh.txt:3-4`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the match, mismatch, missing, unparsable, no-argument and raw-path cases; does not cover a run cut short.
**Legibility-target:** for-author

| Case | Exit |
|---|---|
| Stored run | 0, `424 verdicts, all as expected` |
| One verdict changed | 1, with the `<` / `>` lines |
| Missing EXPECTED | 2 |
| Missing RUN-ALL | 2 |
| Garbage RUN-ALL | 2, `unparsed line: 'garbage'` |
| **Garbage EXPECTED** | **1, not 2** |
| **No arguments** | **1, not 2** (`$1: unbound variable`) |
| Same run with raw, longer temp paths | 0 |

The script checks EXPECTED only for being non-empty: `[ -s "$1" ] || …` (`N/tools/diff-verdicts.sh.txt:8`). Precise version: "2 on a missing input or an unparsable RUN-ALL". The expected file equals fresh `verdicts.py` output (`cmp` exit 0): 144 lines for P0-P8 and 280 for P9.

**Evidence:** `FC/exec.log`, `FC/exec2.log`, `FC/exec3.log`, `N/tools/diff-verdicts.sh.txt:6-14`

---

## Claim 27: the "Re-running next time" recipe; "Arguments are on each `# usage:` line"

**Location:** `DOC:173-176`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Steps 1-2 and the two compare scripts were executed; the probe scripts were read only, because they run `claude`.
**Legibility-target:** for-author

Works: `extract.py` on the cc4e280f doc (exit 0, `inputs: 37`), then the two overlays, give a 58-file harness with the new `run-all.sh` and every P9 input. The argument order matches each usage line.

A literal reader is stopped or misled in three places:
1. **`compare-editdeny.sh SCRATCH …` needs a layout nobody states.** It runs `tools/normalize.py` from inside SCRATCH, writes to `$S/tmp/`, and reads `$S/results/edit-deny` (`N/tools/compare-editdeny.sh.txt:11-15`). Step 1 says only "a scratch dir". With no `tools/` subfolder it fails: `can't open file '…/s2/tools/normalize.py'`, exit 1 (X2). `OLD` stated this layout; this doc dropped it. `rerun-editdeny.sh`'s RESULTS_DIR must also be `SCRATCH/results/edit-deny`.
2. **`cr-fake.sh HARNESS_DIR CRFAKE_DIR RESULTS_FILE`:** nothing says CRFAKE_DIR must hold `fakeapi-log.py` (`python3 "$F/fakeapi-log.py"`, `N/tools/cr-fake.sh.txt:30`). After step 2, HARNESS_DIR holds it, so passing that directory twice works. `OLD` said this too.
3. **`modgap-guard.py GUARD TEMPDIR` is left out of step 3**, so row M5 would not be re-run.

Also, both `cr-*` scripts stop at `mktemp` if `BASE` does not exist. Running them last, as listed, avoids that.

**Evidence:** `FC/exec2.log`, `N/tools/compare-editdeny.sh.txt:8-15`, `N/tools/cr-fake.sh.txt:7-13`, `:30`, `N/tools/modgap-guard.py.txt:8`, `OLD` "Re-running next time"

---

## Claim 28: "each harness takes under two minutes"

**Location:** `DOC:173` (also `DOC:4`)
**Type:** Performance
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the committed evidence only.
**Legibility-target:** for-orchestrator-synthesis

No timing is stored for the re-test or the Edit-deny harness. The managed-flag probe's log timestamps span about 10 seconds (00:34:18 to 00:34:28), which fits. A stored `time` line would settle it.

**Evidence:** `N/results/mod-gap/2e-managed-flag.txt`

---

## Claim 29: "Re-runs the permission re-test (Appendix A plus P8) and its corpus"

**Location:** `N/tools/rerun-retest.sh.txt:2`
**Type:** Staleness
**Verdict:** Stale
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the header line only; the script itself is unaffected.
**Legibility-target:** for-author

It runs `./run-all.sh` (`:20`), which now also runs P9: `for n in p9-nohook p9-silent …` (`N/harness/run-all.sh.txt:52`). Fix: "plus P8 and P9".

**Evidence:** `N/tools/rerun-retest.sh.txt:2`, `:20`, `N/harness/run-all.sh.txt:47-54`

---

## Claim 30: the "Phases:" list in the managed-flag script's header

**Location:** `N/tools/modgap-managed-flag.sh.txt:9-13`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the header's list against the `phase` calls; the rest of the header is accurate.
**Legibility-target:** for-author

Every listed phase exists. The list omits the six that carry the finding: the four `flag-pluginopt-*` phases (`:90-93`), `settings-pluginopt-with-tier` (`:96`) and `flag-pluginopt-vs-settings-false` (`:100`). Inline comments at `:88-89`, `:94` and `:98` do describe them.

**Evidence:** `N/tools/modgap-managed-flag.sh.txt:9-13`, `:80-105`

---

## Claim 31: the remaining header comments

**Location:** `N/harness/run-all.sh.txt:47-51`, `N/tools/modgap-deny-fake.sh.txt:2-11`, `N/tools/modgap-deny-managed.sh.txt:2-8`, `N/tools/normalize.py.txt:2-10`, `N/tools/verdicts.py.txt:2-7`, `N/tools/matrix.py.txt:2-5`, `N/tools/compare-editdeny.sh.txt:2-8`, `N/tools/extract.py.txt:2-5`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers what each header says the script does; `modgap-load`, `cr-fake` and `cr-registry` differ from the 2.1.348 copies only in `BASE=`.
**Legibility-target:** for-orchestrator-synthesis

- P9's seven variants match their settings files.
- `modgap-deny-fake.sh` without LABEL adds no flag: `[ -z "$MANAGED" ] || MFLAG=(…)` (`:76`).
- `normalize.py` masks `\b2\.1\.\d+\b` (`:20`).

**Evidence:** the files listed under Location

---

## Claim 32: the commit message

**Location:** commit 34b2a527
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers "held", the new rows, the stored expected file and "the file form is ignored"; rests on Claims 2, 3, 5, 15a and 26.
**Legibility-target:** for-orchestrator-synthesis

"the file form is ignored" matches `--managed-settings ignored: invalid JSON object`. The expected-verdict file is in the diff (424 lines).

**Evidence:** `git log main..HEAD`, `N/expected/retest-verdicts.tsv`

---

## Claims Requiring Attention

### Incorrect
- **Claim 10** (`DOC:44`): "Two harness changes beyond the `BASE=` line" misses three: `compare-editdeny.sh`'s second argument changed meaning, `rerun-editdeny.sh` also reads `/dev/null`, and the re-test timeout went from 600 to 1500.
- **Claim 11b** (`DOC:61`): R9 says seven spellings DENIED; both runs show six.

### Stale
- **Claim 29** (`N/tools/rerun-retest.sh.txt:2`): the header says "Appendix A plus P8"; the script now runs P9 too.

### Mostly Accurate
- **Claim 4** (`DOC:18`): limit "only that" to denied-path writes; narrowing also restores the prompt for `$HOME/other.json`.
- **Claim 8** (`DOC:35`, `:147`): one version read inherits `CLAUDE_CONFIG_DIR`, and `modgap-guard.py` sets no `HOME` and makes no temp dir.
- **Claim 18a** (`DOC:116`): only a `--settings` file was shown unable to switch the option off, not the user `settings.json`.
- **Claim 20b** (`DOC:122`): missed citers, chiefly a second now-wrong sentence at `docs/roadmap.md:50` and the original paste at `docs/working/research-2026-12-15-mod-gap-probe.md:295`.
- **Claim 24a** (`DOC:166`): "opens every `Edit` deny" rests on one deny rule.
- **Claim 25** (`DOC:169`): 2.1.328 is the first changelog mention, not a proven minimum version.
- **Claim 26** (`DOC:172`, `N/tools/diff-verdicts.sh.txt:4`): a garbage EXPECTED file, or no arguments, exits 1, not 2.
- **Claim 27** (`DOC:173-176`): the recipe omits SCRATCH's required layout, CRFAKE_DIR's content and `modgap-guard.py`.
- **Claim 30** (`N/tools/modgap-managed-flag.sh.txt:9-13`): the header's phase list omits the six plugin-option phases.

### Unverifiable
- **Claim 9** (`DOC:41`): needs the second pass's output.
- **Claim 15b** (`DOC:99`): needs `claude --help` on 2.1.354.
- **Claim 21** (`DOC:133`): the guard branch's docs do not name R7 or R10.
- **Claim 22** (`DOC:157`): needs a stored two-flag run.
- **Claim 28** (`DOC:173`, `DOC:4`): needs a stored timing.

## Goal-Alignment Note

- **Success criterion restated:** a fact-check report in the code-fact-check skill's format, with a verdict per claim, returned as the final message and not written to a file.
- **Answered:** all nine points you listed.
  1. "Held" rows: Claims 2, 11a, 11b and 12-14.
  2. P9: Claims 3, 4 and 23.
  3. Managed flag: Claims 5 and 15a-19.
  4. Citers: Claims 20a, 20b and 21.
  5. Guard and settings files: Claims 24a and 24b.
  6. Recipe: Claim 27.
  7. Exit codes and the 424 verdicts: Claim 26.
  8. Changelog: Claims 16 and 25.
  9. Unchanged since cc4e280f: Claim 1.
- **Conclusions that stand:** no verdict changed between versions, the P9 table is right cell by cell, and the managed-flag table matches its raw output. The two Incorrect claims are a miscount and an incomplete change list; neither affects a result.
- **Out of scope:** running `claude`; code quality; whether the roadmap suggestions are wise. The worktree is unmodified (`git status` clean) and no process of mine is left running. I did not append to `docs/reviews/hallucination-patterns.md`: neither Incorrect claim is a fabricated symbol or API, and I was told to change nothing.
- **Escalate:** nothing needs the owner. Fix before landing: Claim 27, because the next re-run follows that recipe, and Claim 4, because the parallel narrowing branch may read it as its scope. For the dev cycle, which owns `docs/roadmap.md`: the second wrong sentence at `docs/roadmap.md:50` (Claim 20b).
