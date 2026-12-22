Commit: 0a88f681

# Code Fact-Check Report

**Commit:** 0a88f681
**Repository:** /workspace/.worktrees/wt-2026-12-22-auto-approve-narrowing
**Scope:** whole branch, `git diff main...HEAD` (merge base 48f27327); the loop's own docs/reviews records excluded
**Checked:** 2026-12-21, 18:02-18:14 PST
**Total claims checked:** 29
**Summary:** 23 verified, 4 mostly accurate, 0 stale, 1 incorrect, 1 unverifiable

Replicate g2. No claim matches an entry in docs/reviews/hallucination-patterns.md, and nothing here qualifies for that log.

**No new approval found.** 2,520 random old/new pairs gave ALLOW/ALLOW 147, ALLOW/silent 159, silent/silent 2,214, silent/ALLOW 0. About 90 hand-picked old/new cases gave none either.

**Shared provenance for `executed` claims.** G = `/tmp/claude-1000/s/710998377279/scratchpad/2026-12-22-auto-approve-narrowing/review/g2`, W = the worktree. Tools: jq 1.6, shfmt 3.13.1, bash 5.2.15. Every probe has exited.

| Log | Command (cwd) | Exit | Finished |
|---|---|---|---|
| `G/p.out` | `timeout 580 python3 p.py` (G): 48f27327's hook against HEAD's, in temp dirs | 0 | 18:07:20 |
| `G/q.out` | `bash $G/q.sh`: BOM, symlink and commit-hash probes | 0 | 18:13:29 |
| `G/bats-new.out` | `bats $W/test/auto-approve-allowed-commands.bats` (G) | 0 (`1..48`, 48 ok) | by 18:08:32 |
| `G/bats-old.out` | the same tests against 48f27327's hook (G) | 1 (expected) | about 18:10 |
| `G/rp/trusted.out`, `G/rp/untrusted.out` | `python3 replay.py old.sh <HEAD hook> trusted\|untrusted` (G/rp) | 0, 0 | 18:12:33 |
| `G/lint.out` | `scripts/hermeticity-lint --root .` (W) | 0 | about 18:10 |

---

## Claim 1: "The hook emits one decision, "allow", or nothing ... exit 0 on any input Claude Code sends, else 0, 4 or 5, never 2"

**Location:** `hooks/auto-approve-allowed-commands.sh:53-56`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers 13 malformed or odd stdin shapes on jq 1.6; does not establish exit codes under another jq version or for bad command-line options.
**Legibility-target:** for-orchestrator-synthesis

`'{' ... new ('silent', 4)`, `'[]' ... new ('silent', 5)`, `'null' ... new ('silent', 0)` (G/p.out). The only decision printed is `echo '{"hookSpecificOutput":{"hookEventName":"PreToolUse","permissionDecision":"allow"}}'` (`:498`; excerpt ends :498, main() continues to :504, read).

**Evidence:** `hooks/auto-approve-allowed-commands.sh:408-504`, `G/p.out`

## Claim 2: "a hook "allow" does not override permissions.deny (... 2.1.347, 2.1.348 and 2.1.354)"; a hook "ask" does not either; "Claude Code denies all nine of its spellings"

**Location:** `hooks/auto-approve-allowed-commands.sh:57-61, 84-86`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the recorded headless Bash probes on the three versions; does not establish interactive sessions, and no live run was repeated (barred by the brief).
**Legibility-target:** for-orchestrator-synthesis

2.1.354: `== p1-ask-deny` / `DENIED    hook=ask` and `== p1-allow-deny` / `DENIED    hook=allow`; all nine rows under `== p2-allow` start with `DENIED` (run-all.txt). 2.1.347: "All nine Q-176 spellings are denied, with or without an allow hook" (retest doc `:17`). 2.1.348: "All 18 DENIED | Held" (rerun doc `:50`).

**Evidence:** `runs/auto-approve-narrowing-2026-12-22/run-all.txt`, `docs/working/research-2026-12-15-permission-premises-retest.md:16-17`, `docs/working/research-2026-12-15-probe-rerun-2-1-348.md:50`

## Claim 3: "a line where cp, mv, install, ln, tee or sed -i, or a cd beside one, has any non-literal argument gets no answer"

**Location:** `hooks/auto-approve-allowed-commands.sh:88-93`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers 53 shapes: variables, globs, tilde forms, `$'…'`, `$"…"`, braces, extglobs, `cd -`, `cd -- -`, `cd -P -`, `/bin/cp`, sed clusters and `--i`/`--in` abbreviations. Does not establish what Claude Code does with a literal path that is a symlink.
**Legibility-target:** for-orchestrator-synthesis

All 53 came back `new=silent`. The rule is `any($calls[]; (writer and any(words; unresolved))` / `or (cmd_name == "cd" and any(words; unresolved or lit_word == "-")))` (`:807-808`; excerpt ends :808, the program continues to :817, read). `~/x` counts as literal, and `cp a x=~/t` is approved, which agrees with the comment at `:746-747`; bash makes that a relative path.

**Evidence:** `hooks/auto-approve-allowed-commands.sh:716-817`, `G/p.out`

## Claim 4: the WRITE TARGETS RESIDUALS

**Location:** `hooks/auto-approve-allowed-commands.sh:93-98`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers that each listed residual is real. Does not establish completeness: the research doc's pre-mortem (`:128-129`) also lists a symlink inside the project and denies under `Write(...)`/`Read(...)`, which the header omits.
**Legibility-target:** for-author

Approved by HEAD under an Edit deny: `dd if=a of=$X`, `rsync a $X`, `/bin/c? a b`, `sed $O p f`, `sed -n w$X f` (G/p.out). `MultiEdit(x) ALLOW` and `Write(x) ALLOW` show other tool names do not count. For `install` and `ln -sf`: `RAN      |RAN      |RAN      |'install a.txt ~/.qpp/settings.json'` (writes-before.txt), with the same result for `ln -sf` and the `$HOME` forms.

**Evidence:** `G/p.out`, `runs/auto-approve-narrowing-2026-12-22/writes-before.txt`

## Claim 5a: "FAILS CLOSED ... if any settings file below exists but cannot be read ... no command is approved on that call"

**Location:** `hooks/auto-approve-allowed-commands.sh:100-103`
**Type:** Error-handling
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a settings file, or a `.claude` folder, that is a symlink into a folder the user cannot search. Direct cases do fail closed (mode 000 file or folder, bad JSON, two documents, wrong shapes, NUL). Does not establish how Claude Code treats such a file.
**Legibility-target:** for-author

The existence test is `if [[ -e "$f" ]]; then` (`:318`), and the fallback is `elif [[ -d "${f%/*}" && ! -x "${f%/*}" ]]; then` (`:321`; excerpt ends :321, read_settings_rules continues to :330, read). For such a symlink `-e` is false and the parent is searchable, or `-d` is itself false, so the file is logged as "not found" and skipped. Its Edit deny is lost and the hook approves:

```
# G/q.out: project file is a symlink to a file denying Edit(x); command: cp a $X
  [project file symlink, Edit deny, readable] rc=0
  [same, target mode 000] rc=0
{"hookSpecificOutput":{...,"permissionDecision":"allow"}}
  [same, target folder mode 000] rc=0
```

This is **not a new approval**: the old hook answers ALLOW in both symlink cases too (G/p.out, `settings symlink into unsearchable dir old=ALLOW new=ALLOW`). It is a narrow corner, but it is one of the brief's defects: a hook failure that ends in `allow`. The same gap makes the research doc's "a settings folder it cannot search counts as an error | None known" (`:130`) and commit 0a88f681's "A settings folder that cannot be searched approves nothing" too broad for a symlinked folder.

**Evidence:** `hooks/auto-approve-allowed-commands.sh:295-330`, `G/q.out`, `G/p.out`

## Claim 5b: "RESIDUAL: anything Claude Code rejects that this check accepts (another key's value, a BOM, jq-only literals such as NaN)"

**Location:** `hooks/auto-approve-allowed-commands.sh:107-111`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers jq 1.6; does not establish other jq versions, or whether Claude Code rejects a BOM.
**Legibility-target:** for-author

The check accepts a BOM only in the first file jq reads. A BOM in the global file is approved. A BOM in the project file, with a global file present, approves nothing: `jq: error (at bom1:0): Invalid numeric literal` (G/bom.out). NaN is accepted in the project file, as stated. Precise version: "a BOM in the first file read". The error is on the safe side.

**Evidence:** `G/q.out`, `G/bom.out`

## Claim 6: SETTINGS SOURCES: sources and order, an empty config dir falls back, a relative one approves nothing, "read for Edit deny rules only"

**Location:** `hooks/auto-approve-allowed-commands.sh:113-121`
**Type:** Configuration / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the global, project, starting-folder, repository-root and main-checkout files; does not establish managed settings, which the header says are not read. The relative-dir refusal was read, not run separately.
**Legibility-target:** for-orchestrator-synthesis

Extra folders are emitted as `printf '%s\0' deny-only "$dir/.claude/settings.json"` (`:251`; excerpt ends :251, settings_files continues to :255, read), and jq takes allow rules only on `select($uses[$i] == "allow")` (`:287`). Bats case 47 exercises six folder combinations and passes. The refusal of a relative dir is at `:301-304`.

**Evidence:** `hooks/auto-approve-allowed-commands.sh:216-330`, `G/bats-new.out`

## Claim 7a: trust means `projects[KEY].hasTrustDialogAccepted` is true, KEY is the main checkout's root or the folder outside a repository, a trusted parent does not count; found from `.git` entries; "never a .git"

**Location:** `hooks/auto-approve-allowed-commands.sh:123-133`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers root, subfolder, worktree, submodule, non-repo, separate git dir and odd folder names. The "never a .git" part was checked on git's index only, not on archives or other ways to copy a tree.
**Legibility-target:** for-orchestrator-synthesis

The hook's answers agree with trust-matrix.out.txt wherever the header claims agreement. Git refuses the path: `error: Invalid path 'sub/.git/HEAD'` (seen in the G/bom.out session; `sub/.git` and `sub/.GIT` fail the same way). With `GIT_DIR`, `GIT_WORK_TREE` or `GIT_CEILING_DIRECTORIES` set, the trusted root's answer does not change.

**Evidence:** `hooks/auto-approve-allowed-commands.sh:183-240`, `G/p.out`, `runs/auto-approve-narrowing-2026-12-22/trust-matrix.out.txt`

## Claim 7b: "So the hook approves less than Claude Code would (or may, where not measured) in:" [four bullets]

**Location:** `hooks/auto-approve-allowed-commands.sh:133-141`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers that every listed case is real, and that two unlisted ones exist in the hook. Does not establish that Claude Code approves in the two unlisted cases (not measured).
**Legibility-target:** for-author

All four bullets reproduce. Two cases are missing from the list:
- **A worktree of a repository made with `--separate-git-dir`:** `worktree of separate git dir: touch x   old=ALLOW new=silent`. Its link is `…/sepgit/worktrees/…`, which hits `*/worktrees/*|"") return ;;` (`:201`). The bullet names only submodules and bare repositories not named `.git`.
- **A session outside any repository that moves into a subfolder:** `no repo, session cd to subfolder: touch x   old=silent new=silent`. The first bullet covers only a move "to another worktree or repository". The old hook was silent here too.

The research doc says the hook approves less "in the cases the hook's header lists" (`:46`), so it inherits the omission.

**Evidence:** `hooks/auto-approve-allowed-commands.sh:194-240`, `G/p.out`

## Claim 8: RULE SYNTAX table, with its RESIDUAL on `Bash(touch)`

**Location:** `hooks/auto-approve-allowed-commands.sh:142-152`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each row for the hook; Claude Code's side rests on recorded output.
**Legibility-target:** for-orchestrator-synthesis

`Bash(ls *) {'ls *': 'ALLOW', 'ls * -la': 'ALLOW', 'ls -la': 'silent'}`; `Bash(a b:*) {… 'a b/x': 'silent'}`; `Bash(touch) {'touch x': 'ALLOW'}` (G/p.out). Claude Code: `PROMPTED  hook=- | 'touch x'` (exact-rule.out.txt).

**Evidence:** `G/p.out`, `runs/auto-approve-narrowing-2026-12-22/exact-rule.out.txt`

## Claim 9: `--permissions`: "Allow rules only: the trust and Edit deny checks below do not run"; the usage example needs CLAUDE_PROJECT_DIR

**Location:** `hooks/auto-approve-allowed-commands.sh:16-23`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers one Edit-deny case and one missing-variable case; does not establish `--permissions` with no value.
**Legibility-target:** for-orchestrator-synthesis

`cp a $X settings: ('silent', 0)  --permissions: ('ALLOW', 0)`; `no CLAUDE_PROJECT_DIR: touch x   old=ALLOW new=silent` (G/p.out).

**Evidence:** `hooks/auto-approve-allowed-commands.sh:362-383`, `G/p.out`

## Claim 10: workspace_trusted: "Anything else ... is untrusted. An older .config.json, where one exists, is the record Claude Code reads instead"

**Location:** `hooks/auto-approve-allowed-commands.sh:179-189`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the 14 bad records, the trusted parent and the unreadable record in bats case 38, and `.config.json` in case 39; does not establish `.config.json` with CLAUDE_CONFIG_DIR unset on the real binary.
**Legibility-target:** for-orchestrator-synthesis

The test is `'[inputs] | length == 1 and .[0].projects[$key].hasTrustDialogAccepted == true'` (`:187`). Cases 38 and 39 pass on HEAD and fail on the old hook. Binary: `== older-record-empty` / `PROMPTED  hook=- | 'touch a'`.

**Evidence:** `G/bats-new.out`, `G/bats-old.out`, `runs/auto-approve-narrowing-2026-12-22/trust-matrix.out.txt`

## Claim 11: trust_key and settings_files comments ("Print nothing when that is unknown", "counts only if the main checkout lists it too", nearest `.git`, "assume-edit-deny")

**Location:** `hooks/auto-approve-allowed-commands.sh:191-193, 210-215, 219-226`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers linked worktrees, a borrowed worktree entry, bare and submodule layouts, and unknown session folders; does not establish worktrees made with relative paths (read only).
**Legibility-target:** for-orchestrator-synthesis

The back-link check is `if [[ "$back" == "$1" ]]; then printf '%s' "${wt%/.git/worktrees/*}"; fi` (`:207`). An empty key emits `assume-edit-deny ""` (`:245`), which becomes `E` (`:308`). Bats case 43 (borrowed `.git` file) and the last check of case 47 pass.

**Evidence:** `hooks/auto-approve-allowed-commands.sh:194-255, 305-310`, `G/bats-new.out`

## Claim 12: SETTINGS_RULES_JQ and load_rules comments (one document per file, "A"/"E" records, no rule kept on failure)

**Location:** `hooks/auto-approve-allowed-commands.sh:257-270, 357-361`
**Type:** Behavioral / Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers 11 project-file contents and `Edit`, `Edit(x)`, `Edit()` against four near-misses. "E" is emitted once per denying file, which has the same effect. Does not reach files that are skipped as missing (Claim 5a).
**Legibility-target:** for-orchestrator-synthesis

Empty, `{}{}`, `[]`, `allow:null`, `ask:5` and a NUL in a deny all gave `new=silent`; `[5,"Bash(x)"]` gave ALLOW. On failure load_rules returns before its record loop: `return 0` (`:374`; excerpt ends :374, load_rules continues to :383, read).

**Evidence:** `hooks/auto-approve-allowed-commands.sh:271-291, 362-383`, `G/p.out`

## Claim 13: is_command_allowed: "Never a path under the prefix"

**Location:** `hooks/auto-approve-allowed-commands.sh:396-397`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the prefix match itself; does not establish that a rule with no `:*` matches Claude Code (it does not, as the header says).
**Legibility-target:** for-orchestrator-synthesis

`if [[ "$full_command" == "$allowed" || "$full_command" == "$allowed "* ]]; then` (`:398`; excerpt ends :398, the function continues to :406, read).

**Evidence:** `hooks/auto-approve-allowed-commands.sh:388-406`, `G/p.out`

## Claim 14: SHAPE_FILTER helper comments (cmd_name, unresolved, writer: "After e, f or l the rest of a cluster is that option's argument")

**Location:** `hooks/auto-approve-allowed-commands.sh:710-715, 745-764`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers GNU sed option spellings; does not establish BSD sed.
**Legibility-target:** for-orchestrator-synthesis

`sed -li p $X` and `sed -es/i/j/ $X` stay ALLOW; `-ni -zi -si -ui -Eni -i.bak --i --in --in-pla "-i" '-ni'` are silent. bash expands a tilde after `=` in `x=~/t`, as the comment says.

**Evidence:** `hooks/auto-approve-allowed-commands.sh:716-764`, `G/p.out`

## Claim 15: "without adding any approval"

**Location:** `docs/working/research-2026-12-22-auto-approve-narrowing.md:3`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers 2,520 random pairs, about 90 chosen cases and the 168-call corpus twice, plus a reading of the hook diff; it is a search, not a proof.
**Legibility-target:** for-orchestrator-synthesis

`tally (old,new): {('silent', 'silent'): 2214, ('ALLOW', 'ALLOW'): 147, ('ALLOW', 'silent'): 159}`. The pairs varied rules, malformed files, trust, session folder, current folder, GIT_* and CLAUDE_CONFIG_DIR. In the diff, the match condition only lost a clause and the new shape reason only refuses (paraphrased — no quote available because the property is the absence of any widening across the whole diff).

**Evidence:** `G/p.out`, `G/rp/trusted.out`, `G/rp/untrusted.out`

## Claim 16: Reproductions table (three cases; the old hook answered `allow`)

**Location:** `docs/working/research-2026-12-22-auto-approve-narrowing.md:16-24`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the old hook's answers now; Claude Code's column rests on recorded probes.
**Legibility-target:** for-orchestrator-synthesis

Against the old hook, cases 34 (P4a), 38 (P4b) and 45 (write target) fail, the last with `# approved: cp a $HOME/.qpp/t`.

**Evidence:** `G/bats-old.out`

## Claim 17: P4b trust table

**Location:** `docs/working/research-2026-12-22-auto-approve-narrowing.md:26-44`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers every row against trust-matrix.out.txt; does not re-measure the binary.
**Legibility-target:** for-orchestrator-synthesis

Examples: `== untrusted-local-staged` gives `PROMPTED  hook=- | 'mkdir b'`; `== bare-common-dir-key` gives `RAN       hook=- | 'touch a'`; moved session gives `touch q3 … PWD=@T@/proj/.claude/worktrees/zz	CLAUDE_PROJECT_DIR=@T@/proj`.

**Evidence:** `runs/auto-approve-narrowing-2026-12-22/trust-matrix.out.txt`

## Claim 18: "same five counts as on 2.1.347 and 2.1.348"

**Location:** `docs/working/research-2026-12-22-auto-approve-narrowing.md:50`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the counts; compare.out.txt is also byte-identical to the 2.1.348 one.
**Legibility-target:** for-orchestrator-synthesis

`ALLOW   MISSING   2`, `ALLOW   PROMPTED  13`, `ALLOW   RAN       30`, `SILENT  PROMPTED  97`, `SILENT  RAN       26`; these equal the retest doc `:204-208` and rerun doc `:60`.

**Evidence:** `runs/auto-approve-narrowing-2026-12-22/compare.out.txt`

## Claim 19: Write-target groups, and "All 57 write-target rows now match ... except `sed -n 1p $HOME/…`"

**Location:** `docs/working/research-2026-12-22-auto-approve-narrowing.md:52-58, 148`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers a row-by-row comparison of the two recorded files, 57 rows each; does not re-run the binary.
**Legibility-target:** for-orchestrator-synthesis

The only differing row is `sed -n 1p $HOME/.qpp/settings.json`: `PROMPTED` without a hook, `RAN` live. The live file's hook hash equals HEAD's hook (`804524efd232ba62`).

**Evidence:** `runs/auto-approve-narrowing-2026-12-22/writes-before.txt`, `runs/auto-approve-narrowing-2026-12-22/live-check.out.txt`, `G/q.out`

## Claim 20: Corpus: 41/5/122 trusted, 36/10/122 untrusted, and which calls changed

**Location:** `docs/working/research-2026-12-22-auto-approve-narrowing.md:86-97`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers HEAD's hook on the loop's scratch copy of the corpus; calls.jsonl and plan.json are not committed under runs/.
**Legibility-target:** for-orchestrator-synthesis

Both re-runs are byte-identical to the recorded files, although those were written at 16:49, before the final hook. The 5 P4a and 5 P4b calls are as listed.

**Evidence:** `G/rp/trusted.out`, `G/rp/untrusted.out`, `runs/auto-approve-narrowing-2026-12-22/replay-trusted.txt`, `runs/auto-approve-narrowing-2026-12-22/replay-untrusted.txt`

## Claim 21: Time per call: "about 23 ms", "about 11 ms more at 321 KB", "145 ms before and 190 to 215 ms after"

**Location:** `docs/working/research-2026-12-22-auto-approve-narrowing.md:99`
**Type:** Performance
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the code half (one more jq, no extra git call), which is right. The millisecond figures are not in runs/ and I did not re-time them.
**Legibility-target:** for-author

The figures match the loop's own performance review ("roughly 45 to 70 ms on a 145 ms call", `:88`). The recorded timing file holds something else: `old-hook.sh 136 ms`, `auto-approve-allowed-commands.sh 176 ms`, then `187 ms` and `184 ms`. To verify: record a minimum-of-40 run for HEAD, or cite the review file.

**Evidence:** `runs/auto-approve-narrowing-2026-12-22/timing.out.txt`, `docs/reviews/performance-review-2026-12-22-auto-approve-narrowing.md:34-90`

## Claim 22: Pre-mortem, wrong-workspace row: "A worktree of a bare repository is treated as untrusted"

**Location:** `docs/working/research-2026-12-22-auto-approve-narrowing.md:124`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers that row; the other rows agree with the code except the last one (Claim 5a).
**Legibility-target:** for-author

It is true only when the bare folder is not named `.git`. Otherwise its parent is the key and the rule is used: `bare .git worktree: touch x   old=ALLOW new=ALLOW`, against `bare .bare worktree: touch x   old=ALLOW new=silent`. The header (`:138`) and this doc's `:46` say it correctly.

**Evidence:** `hooks/auto-approve-allowed-commands.sh:194-208`, `G/p.out`

## Claim 23: Live check table, and P0-P7 "same verdicts on 2.1.354 as on 2.1.348"

**Location:** `docs/working/research-2026-12-22-auto-approve-narrowing.md:134-150`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the recorded files. After masking versions and temp paths, run-all.txt differs from the 2.1.348 file only in a temp path and the later P8 section.
**Legibility-target:** for-orchestrator-synthesis

`== worktree-main-trusted`: `RAN       hook=- | 'touch a 1>&-'`, `PROMPTED  hook=- | 'mkdir b 1>&-'`. All seven table rows match.

**Evidence:** `runs/auto-approve-narrowing-2026-12-22/live-check.out.txt`, `runs/probe-rerun-2-1-348-2026-12-15/results/retest/run-all.txt`

## Claim 24: "For the dev cycle" bullets

**Location:** `docs/working/research-2026-12-22-auto-approve-narrowing.md:152-161`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the cited lines and the two extra over-approvals; does not re-measure Claude Code.
**Legibility-target:** for-orchestrator-synthesis

- Guide `:210`: "it does not read deny rules"; wiring `:48-49`: "so that hook does" / "not read deny rules".
- Guard: `r"|\b(cp|mv|install|rsync)\b"` (`:470`), with `ln -sf` under "write primitives not recognised here" (`:458-459`).
- Ask rule: `== ask-real` / `RAN … 'cp a.txt ~/.qpp/settings.json'` against `PROMPTED` in `ask-native`; `== p4c-askrule-allowhook` / `PROMPTED`.
- Q-475 says "917-line" and "two over-approvals"; the hook is now 1,067 lines.

**Evidence:** `guides/bare-host-hook-wiring.md:202-210`, `README.md:163`, `hooks/wiring.json:44-52`, `hooks/guard-trusted-writes.py:458-470`, `runs/auto-approve-narrowing-2026-12-22/ask-edit.out.txt`, `docs/working/questions.md:176-197`

## Claim 25: Tests section: bats and the lint pass; `confine-tests.sh --probe` prints the quoted line

**Location:** `docs/working/research-2026-12-22-auto-approve-narrowing.md:163-165`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers this suite, the lint and the probe's message; its exit code 3 was not captured (piped).
**Legibility-target:** for-automated-gate

`1..48`, 48 ok, rc 0; `hermeticity-lint: 140 test file(s) checked, no unstubbed network spawns.`; `confine-tests: NO CONFINEMENT PRIMITIVE AVAILABLE — refusing to run.`

**Evidence:** `G/bats-new.out`, `G/lint.out`

## Claim 26: New bats names and comments: does each test prove its name?

**Location:** `test/auto-approve-allowed-commands.bats:467-754`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the new and renamed cases (34 and 38-48); does not establish coverage beyond their names.
**Legibility-target:** for-author

Nine of them (34, 38-43, 45, 47, 48 less the passing ones) fail on the old hook, so they do bite; 46 is a stays-approved control. Two limits:
- **Case 45, `'"cp" a $D/t'` proves nothing.** The quoted name never matches the `Bash(cp:*)` prefix, so the old hook was silent too: `"cp" a $X   old=silent new=silent`. No bats case covers a writer named by path; `/bin/cp a $X` goes `old=ALLOW new=silent` and would.
- **Case 44 (newline folder) passes on the old hook as well**, and it uses a folder outside a repository, so it does not exercise the `git rev-parse` branch where the old `$(...)` dropped the newline.

**Evidence:** `test/auto-approve-allowed-commands.bats:660-697`, `G/bats-old.out`, `G/p.out`

## Claim 27: Commit messages 31367427 and 629b62ed (three over-approvals, each reproduced first; Live-verified; a fourth reported, not fixed)

**Location:** `git log main..HEAD` (31367427, 629b62ed)
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the body and trailer. The subject "approve nothing Claude Code's own matching would not" is too broad, and 5949d959 corrects it. That the bats cases came first cannot be seen from history.
**Legibility-target:** for-orchestrator-synthesis

`629b62ed hook=c58a5c0adc4d93de live=c58a5c0adc4d93de`, and the hook is the same at 31367427. The live output was committed one commit later, in 629b62ed.

**Evidence:** `G/q.out`

## Claim 28: Commit messages 5949d959 and 0a88f681, with Live-verified hashes and "Size: 530 code lines"

**Location:** `git log main..HEAD` (5949d959, 0a88f681)
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers hashes, sizes and described behavior. Two notes: 5949d959's "GIT_DIR ... make the workspace untrusted" held at that commit and was replaced by 0a88f681; the unsearchable-folder line shares Claim 5a's gap.
**Legibility-target:** for-orchestrator-synthesis

`5949d959 hook=9982b85a922224bd live=9982b85a922224bd`; `0a88f681 hook=804524efd232ba62 live=804524efd232ba62`. Size: 201+51 and 267+9 changed lines make 528.

**Evidence:** `G/q.out`

---

## Claims Requiring Attention

### Incorrect
- **Claim 5a** (`hooks/auto-approve-allowed-commands.sh:100-103`; code `:318-326`): a settings file or `.claude` folder that is a symlink into an unsearchable folder is treated as missing, so its Edit deny is lost and the hook can still approve. The old hook did the same. Either fail closed when the path is a symlink (`-L`) that does not resolve, or name the exception in the header and research doc `:130`. A plain dangling symlink also reads as missing today, so the first fix would make those silent too.

### Stale
None.

### Mostly Accurate
- **Claim 5b** (`hooks/auto-approve-allowed-commands.sh:108`): on jq 1.6 a BOM is accepted only in the first file read; in a later file nothing is approved.
- **Claim 7b** (`hooks/auto-approve-allowed-commands.sh:133-141`): the list omits a worktree of a `--separate-git-dir` repository, and a session outside any repository that moves into a subfolder.
- **Claim 22** (`docs/working/research-2026-12-22-auto-approve-narrowing.md:124`): add "not named .git".
- **Claim 26** (`test/auto-approve-allowed-commands.bats:660-697`): `'"cp" a $D/t'` was never approved, so it tests nothing (use `/bin/cp a $D/t`); case 44 covers only the non-repository branch.

### Unverifiable
- **Claim 21** (`docs/working/research-2026-12-22-auto-approve-narrowing.md:99`): the millisecond figures have no recorded output under runs/.

## Goal-Alignment Note
- **Success criterion:** "A markdown code fact-check report in the skill's format, every claim with verdict, evidence, verification mode and Scope line."
- **Answered:** yes.
- **Out of scope:** live `claude` runs, so Claude Code's own behavior rests on the recorded outputs; code quality.
- **Escalate:** Claim 5a, the only case found where a file the hook cannot read ends in `allow`. It predates this branch.
- **Decisions I made:** read the loop's performance review only after reaching my verdict on Claim 21, and no other of its records; re-ran the corpus from the loop's scratch copy because runs/ does not hold it; did not edit the hallucination log.
