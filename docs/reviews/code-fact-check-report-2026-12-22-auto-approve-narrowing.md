Commit: 0a88f681

# Code Fact-Check Report

**Commit:** 0a88f681
**Replication:** k=3
**Repository:** /workspace/.worktrees/wt-2026-12-22-auto-approve-narrowing (branch fix/auto-approve-narrowing)
**Scope:** whole branch, `git diff main...HEAD`; the loop's own review records excluded
**Checked:** 2026-12-21
**Total claims checked:** 37
**Summary:** 23 verified, 10 mostly accurate, 1 stale, 2 incorrect, 1 unverifiable

Merged from three independent replicates, most severe verdict wins. Each claim's text comes from the replicate that gave the winning verdict. The run labels it cites (r1's P, F, T..., r2's G/ files, r3's E1 to E6), and the path letters H, D, B and R/, are defined at the top of that replicate's report: `code-fact-check-report-r1-2026-12-22-auto-approve-narrowing.md`, `-r2-2026-12-22-auto-approve-narrowing.md`, `-r3-2026-12-22-auto-approve-narrowing.md`. Claims the critics submitted are in `code-fact-check-report-submitted-2026-12-22-auto-approve-narrowing.md`.

---

## Claim 1: "How Claude Code records trust" (the trust table)

**Location:** `D:29-38`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers every table row against the recorded sessions; does not establish behaviour on other versions, or for a bare repository named `.git`.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2 (its claim 17): "Covers every row against trust-matrix.out.txt; does not re-measure the binary." · r3 (its claim 17): "Covers all eight rows against the recorded matrix; does not re-run Claude Code."

Each row has a matching session. Example, an older empty record wins: `== older-record-empty (… fix=legacy-{})` then `PROMPTED  hook=- | 'touch a'` (`R/trust-matrix.out.txt`). The other rows match too (paraphrased — no quote available because the evidence spans about 30 session blocks).

**Evidence:** `R/trust-matrix.out.txt:1-197`, `R/trust-matrix.sh.txt:1-45`

## Claim 2: "`${HOME}`, any other variable, globs, `~+`, `~-`, `~user`, `$'…'`, `$"…"`, and `cd` to any of these or to `-`" [observed]

**Location:** `D:51`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers which spellings have a recorded row; does not establish that the unmeasured `cd` forms behave differently.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Mostly accurate · r2=Verified (compound) · r3=Verified (compound)
**Replicate annotations:** r2 (its claim 19): "Covers a row-by-row comparison of the two recorded files, 57 rows each; does not re-run the binary." · r3 (its claim 19): "Covers the recorded rows and the hook's side of the same shapes; does not mean the hook refuses only prompted rows: it is also silent on plain `$HOME`, which Claude Code resolves."

Every spelling has a `cp` or `tee` row. For `cd`, only four forms were probed: `cd - &&`, `cd ${HOME} &&`, `cd ~+ &&`, `cd $'x' &&`. There is no row for `cd $D`, `cd` to a glob, `cd ~-`, `cd ~user` or `cd $"…"`, so "[observed]" over-reaches there. Precise version: "`cd` to `${HOME}`, `~+`, `$'…'` or `-`; the hook treats the others alike". The hook does refuse them (run P).

**Evidence:** `R/writes-before.txt:1-58` (e.g. `PROMPTED |RAN      |RAN      |'cd ~+ && cp a.txt x'`), G/probe.out.txt

## Claim 3: Corpus counts 41/5/122 trusted and 36/10/122 untrusted, "nothing went from silent to allow"

**Location:** `D:78-85`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the 168 recorded calls, replayed against the HEAD hook; does not establish anything about calls outside the corpus.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2 (its claim 20): "Covers HEAD's hook on the loop's scratch copy of the corpus; calls.jsonl and plan.json are not committed under runs/." · r3 (its claim 20): "Covers the HEAD hook against 48f27327; does not reproduce the one relative-config-dir call's recorded answer (167 of 168, as disclosed)."

Run C reproduced both committed files byte for byte. This matters because the committed files date from 629b62ed, before the final hook. Quote: `old ALLOW  new SILENT 5` (`R/replay-trusted.txt`) and `old ALLOW  new SILENT 10` (`R/replay-untrusted.txt`). `calls.jsonl` is identical to the loop's own corpus and `plan.json` to the committed 2.1.348 plan. The listed calls match.

**Evidence:** G/rp/trusted.txt, G/rp/untrusted.txt, `R/replay-trusted.txt:1-9`, `R/replay-untrusted.txt:1-14`

## Claim 4: "one more `jq` ... (about 23 ms here) ... The review measured the whole call at 145 ms before and 190 to 215 ms after, minimum of 40"

**Location:** `docs/working/research-2026-12-22-auto-approve-narrowing.md:87`
**Type:** Performance / Reference
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the process count and agreement with the performance review's text; does not re-measure time.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Verified · r2=Unverifiable · r3=Mostly accurate
**Replicate annotations:** r1 (its claim 4): "Covers the extra-process mechanism and that the figures match the review they cite; does not re-measure them." · r2 (its claim 21): "Covers the code half (one more jq, no extra git call), which is right. The millisecond figures are not in runs/ and I did not re-time them."

The process count is right: `workspace_trusted "$key"` (:236) runs only when a project settings file exists. The review gives "144.8 ms, old hook ... minimum of 40" and "The new hook's minimum for the same call was 215.5 ms". The lower bound (190) comes from "An earlier, less closely interleaved probe gave +44 and +47 ms", which it does not call a minimum of 40. The sentence also names no file, and the committed `timing.out.txt` (136/176 and 187/184 ms, 20-call means, taken at 5949d959) shows different figures. Precise: attribute "minimum of 40" to 145 and 215 only, and cite the performance review.

**Evidence:** `docs/reviews/performance-review-2026-12-22-auto-approve-narrowing.md:50`, `:65`, `timing.out.txt`

## Claim 5: Design-choice and pre-mortem rows other than Claim 6

**Location:** `D:56-72`, `D:115-124`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers what the rows say the hook does; does not establish the "None known" cells as proofs, and the last row shares Claim 13's symlink corner.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified (compound) · r3=Verified (compound)
**Replicate annotations:** r2 (its claim 22): "Covers that row; the other rows agree with the code except the last one (Claim 5a)." · r3 (its claim 23): "Covers each "Closed by" cell; does not establish "None known" beyond my probes finding nothing."

- Trust-record misreads are silent (runs P and T).
- An unknown session folder assumes a deny: `if [[ -z "$key" ]]; then printf '%s\0' assume-edit-deny ""; fi` (`H:245`; excerpt ends :245; function continues to :255 — read).
- A `.git` file that borrows another worktree's entry is silent. Mutant m1, which drops the back-link check, fails that test.

**Evidence:** G/probe.out.txt, G/mut.out.txt, `H:194-208`, `H:216-255`

## Claim 6: "A worktree of a bare repository is treated as untrusted"

**Location:** `D:118`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the pre-mortem row; does not establish which key Claude Code uses for a bare repository named `.git`.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Mostly accurate · r2=Mostly accurate · r3=Mostly accurate
**Replicate annotations:** r2 (its claim 22): "Covers that row; the other rows agree with the code except the last one (Claim 5a)." · r3 (its claim 23): "Covers each "Closed by" cell; does not establish "None known" beyond my probes finding nothing."

This holds only for a bare repository *not* named `.git`. Run P: `worktree of bare .bare   old=ALLOW new=silent  touch x`, but `worktree of bare .git    old=ALLOW new=ALLOW  touch x` when the parent folder is trusted. The same doc says so correctly at `D:40`, and so does the header (`H:138`). Add "not named `.git`" to the row.

**Evidence:** G/probe.out.txt, `H:199-207`, `D:40`

## Claim 7: Live-check table, and "All 57 write-target rows now match … except `sed -n 1p $HOME/…`"

**Location:** `D:126-142`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the doc against the recorded output and the hook sha in it; does not re-run the binary.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2 (its claim 23): "Covers the recorded files. After masking versions and temp paths, run-all.txt differs from the 2.1.348 file only in a temp path and the later P8 section." · r3 (its claim 24): "Covers the recorded output and that it was made with the HEAD hook; does not re-run the live check."

I compared `writes-before.txt` column 1 with `live-check.out.txt` by script. There are 57 rows on each side, and the single difference is `'sed -n 1p $HOME/.qpp/settings.json'` (PROMPTED natively, RAN with the hook). The session table matches row by row. Line 2 of the output, `804524efd232ba62`, is the sha of the HEAD hook.

**Evidence:** `R/live-check.out.txt:1-94`, `R/writes-before.txt:1-58`

## Claim 8: "For the dev cycle" claims

**Location:** `D:144-153`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the cited lines, the `ask-edit` and `exact-rule` results, the guard, and Q-475's wording; does not establish the proposed log text's wisdom.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2 (its claim 24): "Covers the cited lines and the two extra over-approvals; does not re-measure Claude Code." · r3 (its claim 25): "Covers the exact-rule and ask-edit outputs, the guide, README, wiring and guard references, and Q-475's text; does not judge the proposed decision-log note."

- `guides/bare-host-hook-wiring.md:210` reads "It emits only `allow` or nothing, and it does not read deny rules".
- `hooks/wiring.json:48-49` reads "so that hook does", "not read deny rules (Q-092)".
- `README.md:163` states only the prefix and safe-shape conditions.
- The guard's primitives include `\b(cp|mv|install|rsync)\b` (`hooks/guard-trusted-writes.py:470`). Its TODO at `:458-459` lists `ln -sf` as "not recognised here".
- `R/ask-edit.out.txt` shows `RAN … 'cp a.txt ~/.qpp/settings.json'` under `ask-real`.
- `R/exact-rule.out.txt` shows `PROMPTED  hook=- | 'touch x'`.
- The old hook is 917 lines and the new one 1067.

**Evidence:** as cited, plus `docs/working/questions.md:176-186`, `R/run-all.txt` (`p4c-askrule-allowhook`)

## Claim 9: "`bats …` and `scripts/hermeticity-lint --root .` pass. `confine-tests.sh --probe` exits 3 here"

**Location:** `D:157`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers these three commands at HEAD; does not establish the rest of the suite.
**Legibility-target:** for-automated-gate
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2 (its claim 25): "Covers this suite, the lint and the probe's message; its exit code 3 was not captured (piped)." · r3 (its claim 26): "Covers this container at HEAD; does not cover other suites."

Run T: `1..48`, 48 ok, exit 0. Run L: lint exit 0, confine exit 3.

**Evidence:** G/bats-new.txt, G/lint.txt, G/confine.txt

## Claim 10: "Dependencies: shfmt, jq, git"

**Location:** `H:10`
**Type:** Configuration
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the external programs `main` reaches; does not establish behaviour when one is missing.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Mostly accurate · r2=— · r3=Mostly accurate
**Replicate annotations:** r3 (its claim 1): "Covers which external programs the approval path calls; does not establish behaviour when one is missing."

The branch edited this line to add `git`, but every parsed command also goes through perl: `echo "$cmd" | perl -pe 's/\[\[…` (`H:827`), called from `cmd=$(normalize_for_shfmt "$cmd")` (`H:838`; excerpt ends :838; `extract_commands_raw` continues to :862 — read). Precise version: "shfmt, jq, git, perl". The omission predates the branch.

**Evidence:** `H:10`, `H:822-828`, `H:831-862`

## Claim 11: ROLE and DENY RULES ("one decision, allow, or nothing"; "exit 0 …, else 0, 4 or 5, never 2"; versions; "all nine of its spellings")

**Location:** `H:53-86`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers output, exit codes for 13 stdin shapes, and the recorded version evidence; does not cover bad command-line options (`--permissions` with no value exits 1) or interactive sessions.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2 (its claim 1): "Covers 13 malformed or odd stdin shapes on jq 1.6; does not establish exit codes under another jq version or for bad command-line options." · r3 (its claim 2): "Covers 15 stdin shapes under jq 1.6; does not establish the codes under another jq version, whose parse-error exit may differ."

- Run P exit codes: not JSON 4, string/array/number 5, null/empty/`{}` 0.
- Run F: no output other than the exact allow JSON or nothing, and no non-zero exit, across 1916 calls.
- `R/run-all.txt` `p1-ask-deny` and `p1-allow-deny` are both DENIED on 2.1.354, and `p2-allow` holds nine DENIED lines. The re-run doc's rows R1 and R2 say the same for 2.1.347 and 2.1.348.
- `cat x.ca""nary` is silent and `cat "secret"` is approved, as the header says.

**Evidence:** G/probe.out.txt, G/diff.out.txt, `R/run-all.txt`, `docs/working/research-2026-12-15-probe-rerun-2-1-348.md:46-52`

## Claim 12: WRITE TARGETS, including RESIDUALS

**Location:** `H:88-98`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers about 50 spellings under a global `Edit` deny; "non-literal" follows `unresolved`, so plain `~`, `~/x` and `x=~/t` count as literal; does not establish what Claude Code does with unmeasured spellings.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2 (its claim 4): "Covers that each listed residual is real. Does not establish completeness: the research doc's pre-mortem (`:128-129`) also lists a symlink inside the project and denies under `Write(...)`/`Read(...)`, which the header omits." · r3 (its claim 5): "Covers that each named residual is real; does not establish that the list is complete (it says "...") nor what Claude Code does with `dd` or `rsync` targets."

Silent in run P, as claimed:
- Writers: `/bin/cp a $D`, `cp a {$X,b}`, `cp a x:~+/t`, `cp a ${#X}`.
- sed: `--in-pl`, `--i`, `--in-place=.b`, `-ni`, `-zi`, `-si`, `-ui`, `-l5 -i`, `-I`, and a trailing `-i`.
- cd: `cd -- -`, `cd "-"`, `cd -P -`, `cd ~1`, `cd *x`, and `cp a b && cd $D`.

Every residual is real, i.e. still approved: `dd`, `rsync`, `/bin/c? a b`, `sed $X s/a/b/ f`, `sed "w $HOME/x" f`. The "…" also covers `rm`, `truncate`, `sort -o` and `gsed -i`. The `install`/`ln -sf` residual matches `RAN` with no hook in `R/writes-before.txt`.

**Evidence:** G/probe.out.txt, `H:745-764`, `H:803-810`

## Claim 13: "FAILS CLOSED ... if any settings file below exists but cannot be read ... no command is approved on that call"

**Location:** `hooks/auto-approve-allowed-commands.sh:100-103`
**Type:** Error-handling
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a settings file, or a `.claude` folder, that is a symlink into a folder the user cannot search. Direct cases do fail closed (mode 000 file or folder, bad JSON, two documents, wrong shapes, NUL). Does not establish how Claude Code treats such a file.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Mostly accurate · r2=Incorrect · r3=Verified
**Replicate annotations:** r1 (its claim 13): "Covers malformed, unreadable, unsearchable and symlinked cases; does not establish that the exception loses a deny, since Claude Code runs as the same user and presumably cannot read the file either." · r3 (its claim 6): "Covers 12 malformed shapes in both project files, trusted and untrusted, with a valid global allow rule; does not establish which files Claude Code itself drops."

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

## Claim 14: "RESIDUAL: anything Claude Code rejects that this check accepts (another key's value, a BOM, jq-only literals such as NaN)"

**Location:** `hooks/auto-approve-allowed-commands.sh:107-111`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers jq 1.6; does not establish other jq versions, or whether Claude Code rejects a BOM.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Verified (compound) · r2=Mostly accurate · r3=Verified (compound)
**Replicate annotations:** r1 (its claim 13): "Covers malformed, unreadable, unsearchable and symlinked cases; does not establish that the exception loses a deny, since Claude Code runs as the same user and presumably cannot read the file either." · r3 (its claim 6): "Covers 12 malformed shapes in both project files, trusted and untrusted, with a valid global allow rule; does not establish which files Claude Code itself drops."

The check accepts a BOM only in the first file jq reads. A BOM in the global file is approved. A BOM in the project file, with a global file present, approves nothing: `jq: error (at bom1:0): Invalid numeric literal` (G/bom.out). NaN is accepted in the project file, as stated. Precise version: "a BOM in the first file read". The error is on the safe side.

**Evidence:** `G/q.out`, `G/bom.out`

## Claim 15: SETTINGS SOURCES

**Location:** `H:113-121`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers which files feed allow rules and which feed `Edit` denies only; those extra files are also shape-checked, which FAILS CLOSED covers.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2 (its claim 6): "Covers the global, project, starting-folder, repository-root and main-checkout files; does not establish managed settings, which the header says are not read. The relative-dir refusal was read, not run separately." · r3 (its claim 7): "Covers the file list, the deny-only use, empty and relative CLAUDE_CONFIG_DIR; does not cover managed or `--settings` files beyond the absence of code reading them."

The extra files come from `for dir in "$pdir" "$proot" "$key"; do` with `printf '%s\0' deny-only …` (`H:248-252`; excerpt ends :252; function continues to :255 — read). Removing `$key` or `$proot` from the loop (m6, m7) fails the folder test.

**Evidence:** `H:216-255`, G/mut.out.txt, G/bats-new.txt

## Claim 16: PROJECT RULES NEED TRUST, the mechanism (KEY, exact `true`, parent does not count, `.git` entries, per-file folder conditions)

**Location:** `H:123-133`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers what the hook does, and the measured Claude Code rows; does not cover Claims 16 and 19.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2 (its claim 7a): "Covers root, subfolder, worktree, submodule, non-repo, separate git dir and odd folder names. The "never a .git" part was checked on git's index only, not on archives or other ways to copy a tree." · r3 (its claim 8): "Covers root, subfolder, linked worktree (absolute and relative gitdir), submodule, separate git dir, no repository, symlink launch; does not establish the `.git`-named bare case against Claude Code (the doc says it was not checked)."

- Trusted: root, submodule, main repo with a separate git dir, linked worktree, relative worktree links, symlinked project folder.
- Silent: no `CLAUDE_PROJECT_DIR`, started in a subfolder (shared rule), moved into a worktree.
- A session of trusted repo A moved into untrusted repo B gets neither B's shared nor B's local rule (run V).

**Evidence:** G/probe.out.txt, G/moved.out.txt, `H:216-240`, `R/trust-matrix.out.txt`

## Claim 17: "So the hook approves less than Claude Code would (or may, where not measured) in:" (the list)

**Location:** `H:133-140`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Every listed case is true; the list is not complete. Does not establish what Claude Code does in the omitted cases (not measured).
**Legibility-target:** for-author
**Replicate verdicts:** r1=Mostly accurate · r2=Mostly accurate · r3=Mostly accurate
**Replicate annotations:** r2 (its claim 7b): "Covers that every listed case is real, and that two unlisted ones exist in the hook. Does not establish that Claude Code approves in the two unlisted cases (not measured)." · r3 (its claim 9): "Covers that each listed case is real and that the list is not complete; does not establish Claude Code's answer in the two missing cases."

The list reads as exhaustive, and commit 0a88f681 calls it "one list of the cases where the hook approves less". Three cases are missing:
1. **A session outside any repository that moves to a subfolder.** Run P: `no repo, moved to subfolder    old=silent new=silent  touch x`. `$root` becomes the subfolder, so it no longer equals `$pdir` (`H:237`). The first bullet covers only "another worktree or repository".
2. **A worktree of a repository made with `--separate-git-dir`**, or whose `.git` is a symlink to a folder of another name. Run P: `worktree of separate git dir    old=ALLOW new=silent  touch x`. The cause is `*/worktrees/*|"") return ;;` (`H:201`; excerpt ends :201; `trust_key` continues to :208 — read). This is an ordinary repository, neither a submodule nor bare.
3. **A stray `.git` in a parent folder that git itself ignores**, with the session's own folder trusted: silent (run S).

All three only narrow. Suggested fix: "a worktree whose main git folder is not named `.git` (a submodule, a bare or a separate-git-dir repository)", plus "a session outside a repository that moved to a subfolder".

**Evidence:** G/probe.out.txt, G/shapes.out.txt, `H:194-240`

## Claim 18: RULE SYNTAX, and the `is_command_allowed` comments

**Location:** `H:142-152`, `H:385-397`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each documented example; does not establish other rule syntaxes.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2 (its claim 8): "Covers each row for the hook; Claude Code's side rests on recorded output." · r3 (its claim 10): "Covers all listed forms on the hook side, and `a b/x` and `Bash(touch)` for Claude Code from recorded output; does not re-measure Claude Code."

All examples behave as written, including `a b/x` silent (was ALLOW), `ls * -la` allowed under `Bash(ls *)`, and the `touch x` residual. The code is `[[ "$full_command" == "$allowed" || "$full_command" == "$allowed "* ]]` (`H:398`; excerpt ends :398; function continues to :406 — read).

**Evidence:** G/probe.out.txt, `R/exact-rule.out.txt:1-13`

## Claim 19: `workspace_trusted` and `trust_key` comments

**Location:** `H:179-182`, `H:191-193`
**Type:** Behavioral / Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the bad-record shapes, the older-record precedence and the back-link check; "Print nothing when that is unknown" also applies to the worktree kinds in Claim 16.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2 (its claim 10): "Covers the 14 bad records, the trusted parent and the unreadable record in bats case 38, and `.config.json` in case 39; does not establish `.config.json` with CLAUDE_CONFIG_DIR unset on the real binary." · r3 (its claim 11): "Covers 15 bad records, an unreadable record, `.config.json` precedence, and a borrowed `.git` file; does not cover a process that can write the config dir."

Fourteen bad records, plus a missing record, a trusted parent and a directory in the record's place, are silent (test 38). So is a good record followed by `[` or ` x` (run P). The older file wins: `[[ -e "$record" ]] || record=…` (`H:185`; excerpt ends :185; function continues to :189 — read). Dropping the back-link comparison fails a test (m1).

**Evidence:** `H:183-208`, G/bats-new.txt, G/probe.out.txt, G/mut.out.txt

## Claim 20: "A project file is \"allow\" only when Claude Code would use its allow rules in this session"

**Location:** `H:213-214`
**Type:** Invariant
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Scope:** Holds in every layout recorded in `trust-matrix.out.txt`; not established for a worktree of a bare repository named `.git`. It says nothing about RULE SYNTAX's exact-rule residual.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Unverifiable · r2=— · r3=Verified (compound)
**Replicate annotations:** r3 (its claim 12): "Covers the walk, an unknown folder, a newline name, `/` and missing or relative project dirs; does not establish the "only when" for the unmeasured `.git`-named bare case."

Blocker: it needs a real `claude` session, which this pass forbids. For that layout the hook takes the parent folder as the key: `printf '%s' "${wt%/.git/worktrees/*}"` (`H:207`; excerpt ends :207; `trust_key` ends :208 — read), and approves when the parent is trusted (Claim 6). Claude Code used the bare directory itself for `.bare` (`== bare-common-dir-key … RAN hook=- | 'touch a'`). If it does the same for `.git`, the hook approves a project rule Claude Code ignores. The research doc admits this at `D:40` ("not checked against Claude Code, and the old hook approved there too"); the header does not. One added `trust-matrix` case would settle it.

**Evidence:** `H:194-255`, G/probe.out.txt, `R/trust-matrix.out.txt`, `D:40`

## Claim 21: Other `settings_files` comments (field format, newline handling, walk up to `.git`, assume-edit-deny)

**Location:** `H:210-227`, `H:246`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the walk, the trailing-newline trick and the unknown-folder case; does not cover Claim 19's sentence.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2 (its claim 11): "Covers linked worktrees, a borrowed worktree entry, bare and submodule layouts, and unknown session folders; does not establish worktrees made with relative paths (read only)." · r3 (its claim 12): "Covers the walk, an unknown folder, a newline name, `/` and missing or relative project dirs; does not establish the "only when" for the unmeasured `.git`-named bare case."

Removing the "." trick fails test 44 (m2), and removing the assumed deny fails test 47 (m5). An unknown session folder is silent for `cp a $D` (run P).

**Evidence:** `H:216-255`, G/mut.out.txt, G/probe.out.txt

## Claim 22: `SETTINGS_RULES_JQ`, `read_settings_rules` and `load_rules` comments

**Location:** `H:257-270`, `H:293-294`, `H:357-361`
**Type:** Behavioral / Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the "A"/"E" records, one-document check, shape checks and skipped non-strings; `Edit` is matched only as `Edit` or `Edit(…`, so `Write(x)`, `MultiEdit(x)` and ` Edit(x)` are not seen (the first is noted at `D:123`).
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2 (its claim 12): "Covers 11 project-file contents and `Edit`, `Edit(x)`, `Edit()` against four near-misses. "E" is emitted once per denying file, which has the same effect. Does not reach files that are skipped as missing (Claim 5a)." · r3 (its claim 13): "Covers record tagging, the document count, rules containing a newline or the single letter "E", and the word boundary; does not cover bash older than 4.4."

`select($uses[$i] == "allow") | (.allow // [])[] | …` keeps deny-only files' allow rules out (`H:287`; excerpt ends :287; the program continues to :290 — read). An error discards every record: `if ! wait $!; then … return 0` (`H:372-374`; excerpt ends :374; function continues to :383 — read).

**Evidence:** `H:271-330`, `H:362-383`, G/probe.out.txt

## Claim 23: SHAPE_FILTER helper comments (`unresolved`, `writer`, `cmd_name`)

**Location:** `H:710-715`, `H:745-747`, `H:758-760`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the tilde, glob, `$'…'` and sed-cluster rules; does not establish macOS sed option semantics.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2 (its claim 14): "Covers GNU sed option spellings; does not establish BSD sed." · r3 (its claim 14): "Covers GNU sed 4.9 option shapes and bash 5.2 tilde expansion; does not cover BSD sed beyond `-I` being treated as in-place."

- Bash does expand a tilde after `=`, and after `:` in `x=a:~/t` (checked in bash 5.2.15).
- `sed -es/i/j/ $f` is approved, as the "rest of a cluster" comment implies.
- Mutants m8 (tilde after `=`), m9 (clusters) and m11 (`cd -`) each fail test 45.

**Evidence:** `H:716-818`, G/mut.out.txt, G/bats-new.txt

## Claim 24: "without adding any approval"

**Location:** `D:3` (also the brief's criterion)
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers old against new for commands × settings × folders × environment; does not mean every remaining approval matches Claude Code (see `D:146-147`).
**Legibility-target:** for-automated-gate
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2 (its claim 15): "Covers 2,520 random pairs, about 90 chosen cases and the 168-call corpus twice, plus a reading of the hook diff; it is a search, not a proof." · r3 (its claim 15): "Covers 1,146 random cases, 109 fixed command rows, 21 workspace layouts and the 168-call corpus in two modes; does not prove absence, and `--permissions` was tested only through the bats file and the corpus."

Run F: `{('old', False, 'new', False): 1838, ('old', True, 'new', False): 53, ('old', True, 'new', True): 25}`, with zero violations. It varied six folders, bad settings files, `GIT_DIR`, `GIT_WORK_TREE`, `CDPATH`, ceilings and config dirs. Runs P and C also show no silent-to-allow change.

Only 25 random calls were approved by both, so the structural argument carries most of the weight. Allow rules come only from the same three files. The match test is the old one minus its `prefix/` branch. The refusal and fail-closed conditions are supersets of the old ones. (Paraphrased — no quote available because it is inferred from the whole old/new hook diff.)

**Evidence:** G/diff.out.txt, G/probe.out.txt, G/rp/trusted.txt, G/rp/untrusted.txt

## Claim 25: New bats names and comments: does each test prove its name?

**Location:** `test/auto-approve-allowed-commands.bats:467-754`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the new and renamed cases (34 and 38-48); does not establish coverage beyond their names.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Verified · r2=Mostly accurate · r3=Verified
**Replicate annotations:** r1 (its claim 24): "Covers whether each new or changed test bites; does not establish coverage of Claim 16's omitted cases." · r3 (its claim 27): "Covers tests 34 and 38-44; does not establish that each inner sub-case fails alone on older code."

Nine of them (34, 38-43, 45, 47, 48 less the passing ones) fail on the old hook, so they do bite; 46 is a stays-approved control. Two limits:
- **Case 45, `'"cp" a $D/t'` proves nothing.** The quoted name never matches the `Bash(cp:*)` prefix, so the old hook was silent too: `"cp" a $X   old=silent new=silent`. No bats case covers a writer named by path; `/bin/cp a $X` goes `old=ALLOW new=silent` and would.
- **Case 44 (newline folder) passes on the old hook as well**, and it uses a folder outside a repository, so it does not exercise the `git rev-parse` branch where the old `$(...)` dropped the newline.

**Evidence:** `test/auto-approve-allowed-commands.bats:660-697`, `G/bats-old.out`, `G/p.out`

## Claim 26: "P4b: project rules count only for the session's own project folder" / "A session of another folder that moved here"

**Location:** `B:576-603`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** The hook's behaviour is right (run V); the test does not prove the local-file half of its name.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Mostly accurate · r2=Verified (compound) · r3=Verified (compound)
**Replicate annotations:** r2 (its claim 26): "Covers the new and renamed cases (34 and 38-48); does not establish coverage beyond their names." · r3 (its claim 27): "Covers tests 34 and 38-44; does not establish that each inner sub-case fails alone on older code."

The loop uses `for dir in "$TEST_TMPDIR/other" "$TEST_TMPDIR/missing" . ''; do` (`B:594`; excerpt ends :594; the test continues to :602 — read). `other` is never trusted, so those cases are silent for lack of trust, not because the session belongs elsewhere.

Mutant m4 replaces `[[ "$root" == "$proot" ]] && user_local=allow` (`H:238`) with an unconditional `user_local=allow`. All 11 selected tests still pass, yet run V shows it approving `mkdir x` from an untrusted repo B in a session of trusted repo A. So the check that stops a P4b over-approval for `settings.local.json` has no test. Trusting `other` in that loop would close it.

**Evidence:** G/mut.out.txt (`m4-local-anywhere rc=0`), G/moved.out.txt, `H:233-240`

## Claim 27: "an Edit deny: a write whose target is not a literal path gets no answer" (34 rows)

**Location:** `test/auto-approve-allowed-commands.bats:680-694`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers whether each row depends on the write-target check; does not question the hook, which refuses the quoted-name form correctly (E2).
**Legibility-target:** for-author
**Replicate verdicts:** r1=Verified (compound) · r2=Mostly accurate · r3=Mostly accurate
**Replicate annotations:** r1 (its claim 24): "Covers whether each new or changed test bites; does not establish coverage of Claim 16's omitted cases." · r2 (its claim 26): "Covers the new and renamed cases (34 and 38-48); does not establish coverage beyond their names."

33 of 34 rows were approved by the old hook, so they prove the check. The row `'"cp" a $D/t'` (:687) proves nothing: the old hook was already silent, because the extracted text keeps its quotes and the fixture's `Bash(cp:*)` never matches it. It would pass with the quoted-name handling in `cmd_name` removed. With a rule that matches (`Bash("cp":*)`), the old hook approves and the new one is silent.

**Evidence:** `test/auto-approve-allowed-commands.bats:673-694`, E3 `G3/probe3.log`, E2

## Claim 28: "where the hook is stricter on purpose, its header says so"

**Location:** `test/auto-approve-allowed-commands.bats:512-513`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers the header's list of stricter cases; same root cause as Claim 9.
**Legibility-target:** for-author
**Replicate verdicts:** r1=— · r2=— · r3=Mostly accurate · single-replicate detection
**Replicate annotations:** none

It inherits Claim 9's two missing cases. Fixing the header list fixes this comment; no separate edit is needed.

**Evidence:** `hooks/auto-approve-allowed-commands.sh:133-140`, E4

## Claim 29: "fix(auto-approve): approve nothing Claude Code's own matching would not"

**Location:** commit 31367427, subject
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the subject read literally; does not affect the current code or header. Already corrected on the branch.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Incorrect · r2=Verified (compound) · r3=Incorrect
**Replicate annotations:** r2 (its claim 27): "Covers the body and trailer. The subject "approve nothing Claude Code's own matching would not" is too broad, and 5949d959 corrects it. That the bats cases came first cannot be seen from history." · r3 (its claim 30a): "Covers the subject line only; the body's three bullets are accurate for that commit."

The hook still approves `touch x` under `Bash(touch)` (run P), which Claude Code prompts for (`R/exact-rule.out.txt`). Commit 5949d959 says so: "The subject of 31367427 says more than the branch does". No action is needed beyond that, unless history is rewritten.

**Evidence:** G/probe.out.txt, `R/exact-rule.out.txt:1-13`, commit 5949d959

## Claim 30: "an untracked settings.local.json still counts without trust"

**Location:** commit 31367427, Notes
**Type:** Staleness
**Verdict:** Stale
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers HEAD's behaviour; does not establish that the note was wrong at its own commit.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Stale · r2=— · r3=Stale
**Replicate annotations:** r3 (its claim 30b): "Covers HEAD's behaviour; it was the recorded behaviour at that commit."

At HEAD it needs trust (test 42 passes). Commit 5949d959 records the change.

**Evidence:** G/bats-new.txt, `H:233-240`, commit 5949d959

## Claim 31: Body of 31367427 ("each reproduced first by a failing bats case")

**Location:** commit 31367427, body
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers that such cases fail on the old hook; the order of writing cannot be checked.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2 (its claim 27): "Covers the body and trailer. The subject "approve nothing Claude Code's own matching would not" is too broad, and 5949d959 corrects it. That the bats cases came first cannot be seen from history." · r3 (its claim 16): "Covers the three tabled cases as they stand in today's bats file; does not establish the order they were written in."

Tests 38 (trust), 34 (prefix) and 45 (write target) fail on the old hook.

**Evidence:** G/bats-old.txt

## Claim 32: Commit 629b62ed ("a fourth over-approval … is reported, not fixed")

**Location:** commit 629b62ed
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the note only.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=—
**Replicate annotations:** r2 (its claim 27): "Covers the body and trailer. The subject "approve nothing Claude Code's own matching would not" is too broad, and 5949d959 corrects it. That the bats cases came first cannot be seen from history."

It is reported at `D:146` and still approved (run P).

**Evidence:** G/probe.out.txt, `D:146`

## Claim 33: Commit 5949d959, body and Live-verified trailer

**Location:** commit 5949d959
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the sha, the self-correction and the listed changes still true at HEAD; its `GIT_*` rule was replaced by 0a88f681, and its corpus run was not repeated at that commit.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2 (its claim 28): "Covers hashes, sizes and described behavior. Two notes: 5949d959's "GIT_DIR ... make the workspace untrusted" held at that commit and was replaced by 0a88f681; the unsearchable-folder line shares Claim 5a's gap." · r3 (its claim 31): "Covers that each recorded live-check hash is that commit's hook, that the verdicts are unchanged from 5949d959 to HEAD, and the corpus counts at HEAD; does not re-run the live check or the corpus at 5949d959."

The hook at that commit hashes to `9982b85a922224bd…`, as the trailer says.

**Evidence:** `git show 5949d959:hooks/auto-approve-allowed-commands.sh | sha256sum`

## Claim 34: Commit 0a88f681, body and trailers

**Location:** commit 0a88f681
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the sha, the corpus counts, size and Notes; "a settings folder that cannot be searched approves nothing" carries Claim 13's symlink exception, and "one list of the cases" carries Claim 16's omissions.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2 (its claim 28): "Covers hashes, sizes and described behavior. Two notes: 5949d959's "GIT_DIR ... make the workspace untrusted" held at that commit and was replaced by 0a88f681; the unsearchable-folder line shares Claim 5a's gap." · r3 (its claim 31): "Covers that each recorded live-check hash is that commit's hook, that the verdicts are unchanged from 5949d959 to HEAD, and the corpus counts at HEAD; does not re-run the live check or the corpus at 5949d959."

The HEAD hook hashes to `804524efd232ba62…`, matching `R/live-check.out.txt:2`. Corpus counts were reproduced (run C). The diff is 528 changed lines in hook and tests against "530". The first commit's 390 (`D:109`) is exact.

**Evidence:** `R/live-check.out.txt:1-2`, G/rp/trusted.txt, G/rp/untrusted.txt, `git diff --numstat main...HEAD -- hooks test`

## Claim 35: Plan size "390 changed code lines before review ... about 530 after it"

**Location:** `docs/working/research-2026-12-22-auto-approve-narrowing.md:109` (also 0a88f681 "Size: 530 code lines")
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers insertions plus deletions in the hook and bats file only.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified (compound) · r2=Verified (compound) · r3=Verified
**Replicate annotations:** r1 (its claim 30): "Covers the sha, the corpus counts, size and Notes; "a settings folder that cannot be searched approves nothing" carries Claim 13's symlink exception, and "one list of the cases" carries Claim 16's omissions." · r2 (its claim 28): "Covers hashes, sizes and described behavior. Two notes: 5949d959's "GIT_DIR ... make the workspace untrusted" held at that commit and was replaced by 0a88f681; the unsearchable-folder line shares Claim 5a's gap."

`git show --stat 31367427`: `339 insertions(+), 51 deletions(-)` (390). `git diff --stat 48f27327 HEAD -- hooks test`: `468 insertions(+), 60 deletions(-)` (528).

**Evidence:** git history (no in-file line)

## Claim 36: Usage text ("without it a project's allow rules do not count"; "the trust and Edit deny checks below do not run")

**Location:** `H:16-23`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** The first half was executed; the `--permissions` half is from reading.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=—
**Replicate annotations:** r2 (its claim 9): "Covers one Edit-deny case and one missing-variable case; does not establish `--permissions` with no value."

Run P: `no CLAUDE_PROJECT_DIR    old=ALLOW new=silent  touch x`. With `--permissions`, `load_rules` never calls `read_settings_rules`, so `EDIT_DENY` stays false (`if [[ -n "$CUSTOM_PERMISSIONS" ]]; then`, `H:365`; excerpt ends :365; function continues to :383 — read).

**Evidence:** G/probe.out.txt, `H:362-383`

## Claim 37: Reproduction table and P4a section

**Location:** `D:19-23`, `D:42-44`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** The old-hook column was executed; the Claude Code column is from recorded output.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2 (its claim 16): "Covers the old hook's answers now; Claude Code's column rests on recorded probes." · r3 (its claim 16): "Covers the three tabled cases as they stand in today's bats file; does not establish the order they were written in."

Old-hook answers are reproduced in runs P and O. The five counts match `R/compare.out.txt` (`ALLOW   RAN       30`, 13, 2, 97, 26) and the re-run doc's row R12.

**Evidence:** G/probe.out.txt, G/bats-old.txt, `R/compare.out.txt:1-5`, `R/run-all.txt` (`p4a-native`, `p4b-native`)

## Escalations

- `hooks/auto-approve-allowed-commands.sh:318-326`: a settings path behind a symlink into an unsearchable folder is skipped as missing, so the hook can still approve (r2). Addressee: orchestrator. Routed: in the critics' fact-check summary; security-reviewer finding 1.
- `test/auto-approve-allowed-commands.bats:576-603`: no test fails when the `$root == $proot` check at `hooks/auto-approve-allowed-commands.sh:238` is dropped (r1). Addressee: orchestrator. Routed: in the critics' summary; tech-debt-triage D1.
- `hooks/auto-approve-allowed-commands.sh:213-214`: the key for a worktree of a bare repository named `.git` was never compared with Claude Code (r1). Addressee: orchestrator. Routed: measured by the build loop, `runs/auto-approve-narrowing-2026-12-22/trust-matrix-2.out.txt`.
- The approves-less list and the vacuous bats row are "worth a small edit" (r3). Addressee: orchestrator. Routed: rubric rows.

## Verdict stability

37 clusters. All reporting replicates agreed on 28; verdicts differed on 9. Agreement rate 76%. One reviewer's narrower split of a sentence counts as a difference where another verdicted the whole ("compound").

- Claim 2: r1=Mostly accurate · r2=Verified (compound) · r3=Verified (compound)
- Claim 4: r1=Verified · r2=Unverifiable · r3=Mostly accurate
- Claim 13: r1=Mostly accurate · r2=Incorrect · r3=Verified
- Claim 14: r1=Verified (compound) · r2=Mostly accurate · r3=Verified (compound)
- Claim 20: r1=Unverifiable · r2=— · r3=Verified (compound)
- Claim 25: r1=Verified · r2=Mostly accurate · r3=Verified
- Claim 26: r1=Mostly accurate · r2=Verified (compound) · r3=Verified (compound)
- Claim 27: r1=Verified (compound) · r2=Mostly accurate · r3=Mostly accurate
- Claim 29: r1=Incorrect · r2=Verified (compound) · r3=Incorrect
