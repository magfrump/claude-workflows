Commit: 0a88f681

# Code Fact-Check Report

**Commit:** 0a88f681
**Repository:** /workspace/.worktrees/wt-2026-12-22-auto-approve-narrowing (`fix/auto-approve-narrowing`)
**Scope:** whole branch, `git diff main...HEAD`: the hook, its bats file, the research doc, commit messages, and runs/auto-approve-narrowing-2026-12-22/ as evidence
**Checked:** 2026-12-21 (replicate g3)
**Total claims checked:** 33
**Summary:** 25 verified, 6 mostly accurate, 1 stale, 1 incorrect, 0 unverifiable

**Bottom line:** I found no command that the old hook left silent and the new one approves, none of the three cases still approved beyond the residuals the header lists, and no hook failure that ends in `allow`. The one Incorrect claim is the first commit's subject, which 5949d959 already corrects. The six Mostly accurate items are wording gaps: header (3), research doc (2), one bats row that proves nothing.

**Execution provenance.** The claims cite these IDs. Cwd for E1 is the worktree; for the rest it is my scratch dir `G3` = `/tmp/claude-1000/s/710998377279/scratchpad/2026-12-22-auto-approve-narrowing/review/g3`. Tools: jq 1.6, shfmt 3.13.1, bash 5.2.15, git 2.39.5, sed 4.9. "Old" is the hook at 48f27327. No `claude` was run, so claims about Claude Code's own behaviour rest on the branch's recorded output.
- **E1** `bash G3/setup.sh`, started 18:03:28. HEAD bats exit 0 (48 ok). The same bats file exits 1 against the old hook and against 5949d959's hook. Lint exit 0, confine probe exit 3. Output: `G3/setup.log`, `G3/bats-*.log`, `G3/lint.log`, `G3/confine.log`
- **E2** `python3 probe1.py`, exit 0, ended 18:11:45. Exit codes, 109 write/`cd`/`sed` rows, deny forms, malformed settings, rule syntax. Output: `G3/probe1.log`
- **E3** `python3 -u probe3.py`, output complete 18:11:54 (it ran through `tee`, so its own exit code was not kept). Bats rows against the old hook, BOM, tilde, no-repo `cd`. Output: `G3/probe3.log`
- **E4** `python3 -u probe2b.py 1`. The 21 workspace scenarios completed; the random part hit `timeout` (exit 124) by 18:16:41, so I use only the scenario table. Output: `G3/p2b.1.log`
- **E5** `python3 -u probe2c.py SEED`, seeds 11-16, ended 18:18:32. All six printed their final summary; exit codes were not kept. Random old/new differential. Output: `G3/p2c.*.log`
- **E6** the committed `replay.py.txt` with the loop's `corpus/calls.jsonl` and `plan.json`, old against HEAD, both modes, ended 18:11:59 (exit codes not kept, both summaries complete). Output: `G3/rep/trusted.txt`, `G3/rep/untrusted.txt`

---

## Claim 1: "Dependencies: shfmt, jq, git"

**Location:** `hooks/auto-approve-allowed-commands.sh:10`
**Type:** Configuration
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers which external programs the approval path calls; does not establish behaviour when one is missing.
**Legibility-target:** for-author

The list, edited on this branch to add git, leaves out perl. Every command passes through it: `echo "$cmd" | perl -pe 's/\[\[\s*\\?!\s+(.+?)\s+=~\s*/! [[ $1 =~ /g'` (:827), called at `cmd=$(normalize_for_shfmt "$cmd")` (:838; excerpt ends :838, `extract_commands_raw` continues to :862, read). The gap predates the branch. Precise: "shfmt, jq, git, perl".

**Evidence:** `hooks/auto-approve-allowed-commands.sh:10`, `:822-828`, `:831-862`

---

## Claim 2: "The hook emits one decision, "allow", or nothing ... exit 0 on any input Claude Code sends, else 0, 4 or 5, never 2"

**Location:** `hooks/auto-approve-allowed-commands.sh:53-56`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers 15 stdin shapes under jq 1.6; does not establish the codes under another jq version, whose parse-error exit may differ.
**Legibility-target:** for-orchestrator-synthesis

Truncated or trailing-garbage JSON gave 4, a non-object gave 5, everything else 0, and none printed an approval except the well-formed `ls`. The only decision in the source is `"permissionDecision":"allow"` (:498).

**Evidence:** `hooks/auto-approve-allowed-commands.sh:408-504`, E2 `G3/probe1.log`

---

## Claim 3: "A hook "ask" was reported to override it (issue #39344); on those three versions it does not"; "on 2.1.347, 2.1.348 and 2.1.354 Claude Code denies all nine of its spellings"

**Location:** `hooks/auto-approve-allowed-commands.sh:56-61`, `:84-85`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the recorded headless probe output for 2.1.348 and 2.1.354; does not establish interactive behaviour, and I took 2.1.347 from the re-test doc's text.
**Legibility-target:** for-orchestrator-synthesis

run-all.txt records `== p1-ask-deny` / `DENIED    hook=ask | 'cat x.qpp-canary'`, and nine DENIED rows each under `p2-allow` and `p2-silent`. A diff against the 2.1.348 run shows no verdict change in P0-P7.

**Evidence:** `runs/auto-approve-narrowing-2026-12-22/run-all.txt`, `runs/probe-rerun-2-1-348-2026-12-15/results/retest/run-all.txt`

---

## Claim 4: WRITE TARGETS: "a line where cp, mv, install, ln, tee or sed -i, or a cd beside one, has any non-literal argument gets no answer"

**Location:** `hooks/auto-approve-allowed-commands.sh:88-93`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `$X`, `${X}`, `${#X}`, `$1`, quoted variables, globs, `~+ ~- ~user ~1`, tildes after `=` and `:`, `$'..'`, `$".."`, `/bin/cp`, 20+ sed option spellings (clusters, `--in`, `--i`, `-l 5 -i`, `-ep -i`, trailing `-i`), `cd -`, `cd -P -`, `cd "-"`, `cd -- -`; does not establish anything for writers outside the list (Claim 5).
**Legibility-target:** for-orchestrator-synthesis

Every such row went from ALLOW to silent once an `Edit` deny existed, and stayed ALLOW without one. Extglobs, braces and backslashes were already refused. `cp a ~`, `cp a ~/t`, `cp a x=~/t`, `cd && cp a t` and `cd "" && cp a t` are treated as literal and approved; that matches `ParamExp ... or (.Parts[0] | .Type == "Lit" and (.Value | test("(^|[=:])~[^/]")))` (:751-755). For bare `cd`, the recorded Claude Code verdict is DENIED with the hook wired.

**Evidence:** `hooks/auto-approve-allowed-commands.sh:745-764`, `:804-810`, E2 `G3/probe1.log`, `live-check.out.txt`

---

## Claim 5: "RESIDUALS: other writers (dd, rsync, `/bin/c? a b`, ...); a sed that gets -i from an expansion, or writes with its w command; Edit denies in settings not read here ...; 2.1.354 itself runs an allow-listed `install` or `ln -sf`"

**Location:** `hooks/auto-approve-allowed-commands.sh:93-98`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers that each named residual is real; does not establish that the list is complete (it says "...") nor what Claude Code does with `dd` or `rsync` targets.
**Legibility-target:** for-author

Still ALLOW under an Edit deny: `dd if=a of=$X`, `rsync a $X`, `/bin/c? a $X`, `sed -n$F p $X`, `sed -$F p f`, `sed $F p f`, `sed -n 'w out' $X`. live-check.out.txt records RAN for `install` and `ln -sf`, both literal and `$HOME`. With no usable session folder, `cp a $X` is silent and `cp a b` is approved, as "the hook assumes one" says.

**Evidence:** E2 `G3/probe1.log`, `live-check.out.txt`, `writes-before.txt`

---

## Claim 6: FAILS CLOSED: a settings file that is unreadable, not one JSON object, or has a malformed permissions / allow / deny / ask means no approval, "an untrusted project's too"

**Location:** `hooks/auto-approve-allowed-commands.sh:100-111`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers 12 malformed shapes in both project files, trusted and untrusted, with a valid global allow rule; does not establish which files Claude Code itself drops.
**Legibility-target:** for-orchestrator-synthesis

All 12 were silent in every combination. Non-string entries and `NaN` were accepted, as stated. The observer of a failure is load_rules: `if ! wait $!; then ... return 0` (:372-375), which leaves no rules. The "BOM" residual is true for the first file read (a BOM global file still approves); a BOM in a project file read after a global one makes jq 1.6 fail and the hook stay silent, which is the safe direction.

**Evidence:** `hooks/auto-approve-allowed-commands.sh:271-330`, `:362-383`, E2, E3

---

## Claim 7: SETTINGS SOURCES, incl. "The same two files of the session's starting folder, its repository root and its main checkout, where those differ, are read for Edit deny rules only"

**Location:** `hooks/auto-approve-allowed-commands.sh:113-121`
**Type:** Behavioral / Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the file list, the deny-only use, empty and relative CLAUDE_CONFIG_DIR; does not cover managed or `--settings` files beyond the absence of code reading them.
**Legibility-target:** for-orchestrator-synthesis

`printf '%s\0' deny-only "$dir/.claude/settings.json"` (:251) runs over `"$pdir" "$proot" "$key"` (:248), and allow records come only from `select($uses[$i] == "allow")` (:287). A relative config dir gave silent, an empty one fell back. These files are shape-checked too, so a malformed one also stops approval; the header's "any settings file below" covers that.

**Evidence:** `hooks/auto-approve-allowed-commands.sh:216-255`, `:271-330`, bats 47 (E1), E2

---

## Claim 8: "Trusted means projects[KEY].hasTrustDialogAccepted is true ... KEY being the main checkout's root ..., or the session's folder outside a repository; a trusted parent does not count"

**Location:** `hooks/auto-approve-allowed-commands.sh:123-133`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers root, subfolder, linked worktree (absolute and relative gitdir), submodule, separate git dir, no repository, symlink launch; does not establish the `.git`-named bare case against Claude Code (the doc says it was not checked).
**Legibility-target:** for-orchestrator-synthesis

E4's verdicts match trust-matrix.out.txt wherever both have a row, or are stricter. "a clone can hold files ... but never a .git": true of tracked content, since git refuses `.git` paths. A submodule's `.git` file is written by git, and `*) printf '%s' "$1"; return ;;` (:202) makes its own root the key.

**Evidence:** `hooks/auto-approve-allowed-commands.sh:183-208`, `:216-240`, E4 `G3/p2b.1.log`, `trust-matrix.out.txt`

---

## Claim 9: "So the hook approves less than Claude Code would (or may, where not measured) in:" [four cases]

**Location:** `hooks/auto-approve-allowed-commands.sh:133-140`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High on the hook; Medium on Claude Code, whose rule use after a `cd` was not measured
**Verification mode:** executed
**Scope:** Covers that each listed case is real and that the list is not complete; does not establish Claude Code's answer in the two missing cases.
**Legibility-target:** for-author

All four listed cases reproduce. The list reads as closed but leaves out two:
1. **A session outside any repository that `cd`s into a subfolder** gets no project rules. `root` becomes the current folder (`git rev-parse --show-toplevel 2>/dev/null || pwd -P`, :221), so `[[ "$root" == "$pdir" ]] && shared=allow` (:237) fails. E4: launch folder ALLOW, after `cd sub` silent. With settings in that subfolder too, the old hook approved and the new one does not.
2. **A worktree of a repository made with `--separate-git-dir`**: its link matches `*/worktrees/*|"") return ;;` (:201), so it stays untrusted with every plausible key trusted.

Both narrow only. Precise: add "outside a repository, a session that moved to a subfolder" and "or of a repository with a separate git dir". The research doc's line 40 points at this list, so it inherits the gap.

**Evidence:** `hooks/auto-approve-allowed-commands.sh:194-208`, `:216-240`, E3, E4

---

## Claim 10: RULE SYNTAX table

**Location:** `hooks/auto-approve-allowed-commands.sh:142-152`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers all listed forms on the hook side, and `a b/x` and `Bash(touch)` for Claude Code from recorded output; does not re-measure Claude Code.
**Legibility-target:** for-orchestrator-synthesis

`Bash(a b:*)` covers `a b` and `a b c`, not `a b/x` (old: ALLOW). `Bash(ls *)` covers `ls *` and `ls * -la`, not `ls -la`. `Bash(touch)` still approves `touch x`, the stated residual. exact-rule.out.txt: `PROMPTED  hook=- | 'touch x'`.

**Evidence:** `hooks/auto-approve-allowed-commands.sh:335-355`, `:388-406`, E2, `exact-rule.out.txt`

---

## Claim 11: workspace_trusted and trust_key comments ("Anything else ... is untrusted", "A worktree counts only if the main checkout lists it too")

**Location:** `hooks/auto-approve-allowed-commands.sh:179-193`
**Type:** Behavioral / Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers 15 bad records, an unreadable record, `.config.json` precedence, and a borrowed `.git` file; does not cover a process that can write the config dir.
**Legibility-target:** for-orchestrator-synthesis

`'[inputs] | length == 1 and .[0].projects[$key].hasTrustDialogAccepted == true'` (:187) and `if [[ "$back" == "$1" ]]; then` (:207). Bats 38, 39 and 43 exercise them, pass at HEAD and fail on the old hook.

**Evidence:** `hooks/auto-approve-allowed-commands.sh:183-208`, E1

---

## Claim 12: settings_files comments (walk to .git, "assume-edit-deny", trailing-newline handling, "A project file is "allow" only when Claude Code would use its allow rules")

**Location:** `hooks/auto-approve-allowed-commands.sh:210-233`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the walk, an unknown folder, a newline name, `/` and missing or relative project dirs; does not establish the "only when" for the unmeasured `.git`-named bare case.
**Legibility-target:** for-orchestrator-synthesis

`while [[ -n "$proot" && ! -e "$proot/.git" ]]; do proot=${proot%/*}; done` (:228), then `if [[ -z "$key" ]]; then printf '%s\0' assume-edit-deny ""; fi` (:245).

**Evidence:** `hooks/auto-approve-allowed-commands.sh:216-255`, E1 (bats 41, 44, 47), E4, E5

---

## Claim 13: SETTINGS_RULES_JQ, read_settings_rules, load_rules and is_command_allowed comments

**Location:** `hooks/auto-approve-allowed-commands.sh:257-270`, `:293-294`, `:357-361`, `:385-397`
**Type:** Behavioral / Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers record tagging, the document count, rules containing a newline or the single letter "E", and the word boundary; does not cover bash older than 4.4.
**Legibility-target:** for-orchestrator-synthesis

Allow rules carry an "A" prefix, `"A" + .` (:287), so a rule string `E` cannot pose as the deny record. E5's rule pool held `E`, `Bash(a\nb)` and non-strings with no anomaly. `test("^Edit(\\(|$)")` (:288) matches `Edit`, `Edit(x)`, `Edit()`, not `Write(x)` or `EditX`, as the comment says.

**Evidence:** `hooks/auto-approve-allowed-commands.sh:271-406`, E2, E5

---

## Claim 14: SHAPE_FILTER helper comments (unresolved, cmd_name, writer: "After e, f or l the rest of a cluster is that option's argument")

**Location:** `hooks/auto-approve-allowed-commands.sh:710-715`, `:745-764`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers GNU sed 4.9 option shapes and bash 5.2 tilde expansion; does not cover BSD sed beyond `-I` being treated as in-place.
**Legibility-target:** for-orchestrator-synthesis

bash expanded `x=~+/t` to `x=/tmp/t` and `x=b:~root/t` to `x=b:/root/t`. It left `x:~+/t` alone, which the hook refuses anyway (stricter). `sed -es/i/j/ $X` and `sed -fi $X` are correctly not writers.

**Evidence:** `hooks/auto-approve-allowed-commands.sh:716-818`, E2, E3

---

## Claim 15: "without adding any approval" (research doc Goal)

**Location:** `docs/working/research-2026-12-22-auto-approve-narrowing.md:3`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers 1,146 random cases, 109 fixed command rows, 21 workspace layouts and the 168-call corpus in two modes; does not prove absence, and `--permissions` was tested only through the bats file and the corpus.
**Legibility-target:** for-orchestrator-synthesis

E5 varied settings, denies, trust records, cwd, project dir and GIT_*/CDPATH/HOME/config dir: 91 approved by both, 206 narrowed, 0 newly approved, 0 non-zero exits. By reading: the word-boundary test is a subset of the old one, the new filter branch only refuses, and extra files can add only a deny or an error (paraphrased — no quote available because the argument spans the whole old/new diff).

**Evidence:** `G3/p2c.11.log` to `G3/p2c.16.log`, E2, E4, E6

---

## Claim 16: Reproductions table: each case failed on the unmodified hook "because it answered `allow`"

**Location:** `docs/working/research-2026-12-22-auto-approve-narrowing.md:17-23`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the three tabled cases as they stand in today's bats file; does not establish the order they were written in.
**Legibility-target:** for-orchestrator-synthesis

Against the old hook, bats 34 (P4a), 38 (P4b) and 45 (write target) fail, the last with `approved: cp a $HOME/.qpp/t`. The "prompts" column matches run-all.txt `p4a-native`, `p4b-native` and writes-before.txt.

**Evidence:** `G3/bats-48f27327.log`, `run-all.txt`, `writes-before.txt`

---

## Claim 17: Trust table

**Location:** `docs/working/research-2026-12-22-auto-approve-narrowing.md:29-38`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers all eight rows against the recorded matrix; does not re-run Claude Code.
**Legibility-target:** for-orchestrator-synthesis

Each row has its case, e.g. `older-record-empty` (touch PROMPTED), `bare-common-dir-key` (touch RAN), `untrusted-local-tracked`, `-staged` and both symlink cases (mkdir PROMPTED), and `moved-session` (`PWD=@T@/proj/.claude/worktrees/zz	CLAUDE_PROJECT_DIR=@T@/proj`).

**Evidence:** `runs/auto-approve-narrowing-2026-12-22/trust-matrix.out.txt`, `trust-matrix.sh.txt`

---

## Claim 18: "re-run on 2.1.354 with the same five counts as on 2.1.347 and 2.1.348"

**Location:** `docs/working/research-2026-12-22-auto-approve-narrowing.md:44`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the 2.1.354 and 2.1.348 count lines; 2.1.347 was not opened separately.
**Legibility-target:** for-orchestrator-synthesis

Both compare.out files give 2 / 13 / 30 / 97 / 26. The three named commands are listed `ALLOW|PROMPTED`.

**Evidence:** `runs/auto-approve-narrowing-2026-12-22/compare.out.txt`, `runs/probe-rerun-2-1-348-2026-12-15/results/retest/compare.out.txt`

---

## Claim 19: Write-target groups, and "matches Claude Code's prompts in every write row probed"

**Location:** `docs/working/research-2026-12-22-auto-approve-narrowing.md:48-66`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the recorded rows and the hook's side of the same shapes; does not mean the hook refuses only prompted rows: it is also silent on plain `$HOME`, which Claude Code resolves.
**Legibility-target:** for-orchestrator-synthesis

Each group matches writes-before.txt. The one natively PROMPTED row the hook approves is `sed -n 1p $HOME/.qpp/settings.json`, a read.

**Evidence:** `writes-before.txt`, `live-check.out.txt`, E2

---

## Claim 20: Corpus: 41/5/122 trusted, 36/10/122 not trusted, with the listed changes

**Location:** `docs/working/research-2026-12-22-auto-approve-narrowing.md:78-85`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the HEAD hook against 48f27327; does not reproduce the one relative-config-dir call's recorded answer (167 of 168, as disclosed).
**Legibility-target:** for-orchestrator-synthesis

My replay printed the same counts and the same 5 and 10 changed calls as the committed files.

**Evidence:** E6 `G3/rep/trusted.txt`, `G3/rep/untrusted.txt`, `replay-trusted.txt`, `replay-untrusted.txt`

---

## Claim 21: "one more `jq` ... (about 23 ms here) ... The review measured the whole call at 145 ms before and 190 to 215 ms after, minimum of 40"

**Location:** `docs/working/research-2026-12-22-auto-approve-narrowing.md:87`
**Type:** Performance / Reference
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the process count and agreement with the performance review's text; does not re-measure time.
**Legibility-target:** for-author

The process count is right: `workspace_trusted "$key"` (:236) runs only when a project settings file exists. The review gives "144.8 ms, old hook ... minimum of 40" and "The new hook's minimum for the same call was 215.5 ms". The lower bound (190) comes from "An earlier, less closely interleaved probe gave +44 and +47 ms", which it does not call a minimum of 40. The sentence also names no file, and the committed `timing.out.txt` (136/176 and 187/184 ms, 20-call means, taken at 5949d959) shows different figures. Precise: attribute "minimum of 40" to 145 and 215 only, and cite the performance review.

**Evidence:** `docs/reviews/performance-review-2026-12-22-auto-approve-narrowing.md:50`, `:65`, `timing.out.txt`

---

## Claim 22: Plan size "390 changed code lines before review ... about 530 after it"

**Location:** `docs/working/research-2026-12-22-auto-approve-narrowing.md:109` (also 0a88f681 "Size: 530 code lines")
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers insertions plus deletions in the hook and bats file only.
**Legibility-target:** for-orchestrator-synthesis

`git show --stat 31367427`: `339 insertions(+), 51 deletions(-)` (390). `git diff --stat 48f27327 HEAD -- hooks test`: `468 insertions(+), 60 deletions(-)` (528).

**Evidence:** git history (no in-file line)

---

## Claim 23: Pre-mortem table: families and what closes them

**Location:** `docs/working/research-2026-12-22-auto-approve-narrowing.md:115-124`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each "Closed by" cell; does not establish "None known" beyond my probes finding nothing.
**Legibility-target:** for-author

Seven rows hold. Row 118 says "A worktree of a bare repository is treated as untrusted", without the qualifier that the header and line 40 carry. For a bare repository in a folder named `.git`, the hook takes the parent as key and approves (E4: "bare .git worktree, parent key ... new ALLOW"). Precise: "of a bare repository not named .git, or of a submodule".

**Evidence:** `hooks/auto-approve-allowed-commands.sh:194-208`, E4, doc `:40`

---

## Claim 24: Live check table; "All 57 write-target rows now match what Claude Code answers with no hook, except `sed -n 1p $HOME/…`"

**Location:** `docs/working/research-2026-12-22-auto-approve-narrowing.md:128-142`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the recorded output and that it was made with the HEAD hook; does not re-run the live check.
**Legibility-target:** for-orchestrator-synthesis

A row-by-row script comparison of writes-before.txt (column 1) with live-check.out.txt gave 57 and 57 rows and exactly one difference, the `sed -n` row. The seven session rows match. The recorded hash `804524efd232ba62` equals the HEAD hook's sha256 prefix.

**Evidence:** `live-check.out.txt`, `writes-before.txt`

---

## Claim 25: "For the dev cycle" claims

**Location:** `docs/working/research-2026-12-22-auto-approve-narrowing.md:146-153`
**Type:** Reference / Staleness
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the exact-rule and ask-edit outputs, the guide, README, wiring and guard references, and Q-475's text; does not judge the proposed decision-log note.
**Legibility-target:** for-orchestrator-synthesis

- Guide :210 reads "It emits only `allow` or nothing, and it does not read deny rules". The shape list at :202-208 has neither trust nor write targets.
- `hooks/wiring.json:48-49`: "so that hook does", "not read deny rules (Q-092)".
- README:163 states only the two conditions.
- ask-edit.out.txt: `ask-native` PROMPTED and `ask-real` RAN for `cp a.txt ~/.qpp/settings.json`. `p4c-askrule-allowhook` is PROMPTED.
- The guard matches `\b(cp|mv|install|rsync)\b` (:470) and lists `ln -sf` as not recognised (:459); the 2.1.348 re-run says so at :127.
- Q-475 says "917-line hook" and "two over-approvals"; the hook is now 1,067 lines.

**Evidence:** `guides/bare-host-hook-wiring.md:202-210`, `README.md:163`, `hooks/wiring.json:48-49`, `hooks/guard-trusted-writes.py:459-470`, `ask-edit.out.txt`, `run-all.txt`

---

## Claim 26: Tests: bats and lint pass; confine probe "exits 3 here"

**Location:** `docs/working/research-2026-12-22-auto-approve-narrowing.md:157`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers this container at HEAD; does not cover other suites.
**Legibility-target:** for-automated-gate

48 of 48 ok, lint exit 0, probe exit 3 with the quoted first line.

**Evidence:** E1 `G3/bats-new.log`, `G3/lint.log`, `G3/confine.log`

---

## Claim 27: P4a and P4b test names prove what they say

**Location:** `test/auto-approve-allowed-commands.bats:467`, `:518-675`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers tests 34 and 38-44; does not establish that each inner sub-case fails alone on older code.
**Legibility-target:** for-orchestrator-synthesis

34 and 38-43 fail on the old hook; 43 also fails on 5949d959's hook (:637), as 0a88f681 describes. Test 44 (newline folder) passes on both older hooks I ran, so it is a regression guard, not a reproduction against main; its name claims no more.

**Evidence:** `G3/bats-48f27327.log`, `G3/bats-5949d959.log`

---

## Claim 28: "an Edit deny: a write whose target is not a literal path gets no answer" (34 rows)

**Location:** `test/auto-approve-allowed-commands.bats:680-694`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers whether each row depends on the write-target check; does not question the hook, which refuses the quoted-name form correctly (E2).
**Legibility-target:** for-author

33 of 34 rows were approved by the old hook, so they prove the check. The row `'"cp" a $D/t'` (:687) proves nothing: the old hook was already silent, because the extracted text keeps its quotes and the fixture's `Bash(cp:*)` never matches it. It would pass with the quoted-name handling in `cmd_name` removed. With a rule that matches (`Bash("cp":*)`), the old hook approves and the new one is silent.

**Evidence:** `test/auto-approve-allowed-commands.bats:673-694`, E3 `G3/probe3.log`, E2

---

## Claim 29: "the Edit deny counts from every folder of the session..."; "a settings folder that cannot be searched approves nothing"; "literal writes and variable reads are still approved"

**Location:** `test/auto-approve-allowed-commands.bats:696-754`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the six folder/session/cwd lines, the untrusted and unknown-folder cases and the chmod case; the last one skips as root.
**Legibility-target:** for-orchestrator-synthesis

Each folder line first asserts approval without the deny, so a silent result cannot pass by accident. 47 and 48 fail on the old hook and on 5949d959's; 46 is a control and passes on all.

**Evidence:** E1 logs

---

## Claim 30a: subject "approve nothing Claude Code's own matching would not"

**Location:** commit 31367427
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the subject line only; the body's three bullets are accurate for that commit.
**Legibility-target:** for-orchestrator-synthesis

Under `Bash(touch)` the hook approves `touch x`, which Claude Code prompts for. Commit 5949d959 already says so: "The subject of 31367427 says more than the branch does". No action needed unless history is rewritten.

**Evidence:** E2, `exact-rule.out.txt`

## Claim 30b: note "an untracked settings.local.json still counts without trust"

**Location:** commit 31367427
**Type:** Behavioral
**Verdict:** Stale
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers HEAD's behaviour; it was the recorded behaviour at that commit.
**Legibility-target:** for-orchestrator-synthesis

Since 5949d959 both files need trust: `[[ "$root" == "$proot" ]] && user_local=allow` (:238) sits inside the trust check. The later commit body says so.

**Evidence:** `hooks/auto-approve-allowed-commands.sh:234-239`, bats 42 (E1)

---

## Claim 31: Commit bodies of 5949d959 and 0a88f681, and all Live-verified trailers

**Location:** commits 31367427, 5949d959, 0a88f681
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers that each recorded live-check hash is that commit's hook, that the verdicts are unchanged from 5949d959 to HEAD, and the corpus counts at HEAD; does not re-run the live check or the corpus at 5949d959.
**Legibility-target:** for-automated-gate

Hook sha256 prefixes are c58a5c0adc4d93de, 9982b85a922224bd and 804524efd232ba62; each matches the hash in that stage's live-check.out.txt. Between 5949d959 and HEAD that file differs only in the hash line. 0a88f681's notes (submodule and bare worktrees untrusted, a moved session gets no project rules) hold in code and in E4 where probed.

**Evidence:** `live-check.out.txt` history, E1, E4, E6

---

## Claim 32: "where the hook is stricter on purpose, its header says so"

**Location:** `test/auto-approve-allowed-commands.bats:512-513`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers the header's list of stricter cases; same root cause as Claim 9.
**Legibility-target:** for-author

It inherits Claim 9's two missing cases. Fixing the header list fixes this comment; no separate edit is needed.

**Evidence:** `hooks/auto-approve-allowed-commands.sh:133-140`, E4

---

## Claims Requiring Attention

### Incorrect
- **Claim 30a** (commit 31367427): the subject overclaims; already corrected in 5949d959's body.

### Stale
- **Claim 30b** (commit 31367427): the untracked-local-file note was superseded by 5949d959.

### Mostly Accurate
- **Claim 1** (`hooks/auto-approve-allowed-commands.sh:10`): add perl to the dependencies.
- **Claim 9** (`hooks/auto-approve-allowed-commands.sh:133-140`): add two stricter cases: a no-repository session that `cd`s into a subfolder, and a worktree of a `--separate-git-dir` repository.
- **Claim 21** (`docs/working/research-2026-12-22-auto-approve-narrowing.md:87`): "minimum of 40" is not established for the 190 ms figure; cite the performance review.
- **Claim 23** (`docs/working/research-2026-12-22-auto-approve-narrowing.md:118`): add "not named .git, or of a submodule".
- **Claim 28** (`test/auto-approve-allowed-commands.bats:687`): the `"cp"` row is vacuous; it needs an allow rule that matches the quoted name.
- **Claim 32** (`test/auto-approve-allowed-commands.bats:512-513`): follows from Claim 9.

### Unverifiable
- None.

No verdict matches a logged hallucination pattern, and none qualifies as a new one. I changed nothing in the worktree, and none of my probes is still running.

## Goal-Alignment Note
- **Success criterion:** "A markdown code fact-check report in the skill's format, every claim with verdict, evidence, verification mode and Scope line."
- **Answered:** yes
- **Out of scope:** `Bash(X)` exactness, `Edit(...)` ask rules, prior overrides; Claude Code's live behaviour was read from recorded output, not re-run.
- **Escalate:** nothing blocking; Claims 9 and 28 are the two most worth a small edit.
- **Decisions I made:** I opened the performance review for Claim 21, because the doc cites "the review" as its source, after settling the code verdicts. My first long differential run was stopped and a second timed out before its summary; only the completed six-seed run (E5) is counted.
