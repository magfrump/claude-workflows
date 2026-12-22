Commit: 0a88f681

# Code Fact-Check Report

**Commit:** 0a88f681
**Repository:** /workspace/.worktrees/wt-2026-12-22-auto-approve-narrowing (branch fix/auto-approve-narrowing)
**Scope:** whole branch, `git diff main...HEAD`: hook, bats file, research doc, runs/, commit messages
**Checked:** 2026-12-21 local (runs stamped 2026-12-22 UTC)
**Total claims checked:** 33
**Summary:** 25 verified, 5 mostly accurate, 1 stale, 1 incorrect, 1 unverifiable

**No command was found that the old hook leaves silent and HEAD approves.** The one Incorrect and the one Stale are both in the first commit's message, and later commits already correct them.

Paths: `H` = `hooks/auto-approve-allowed-commands.sh`, `D` = `docs/working/research-2026-12-22-auto-approve-narrowing.md`, `B` = `test/auto-approve-allowed-commands.bats`, `R/` = `runs/auto-approve-narrowing-2026-12-22/`. Every hook function cited was read whole.
`G/` = `/tmp/claude-1000/s/710998377279/scratchpad/2026-12-22-auto-approve-narrowing/review/g1/`

**Executed runs** (cited by label; HEAD hook sha 804524efd232ba62; old hook = 48f27327)

| Label | Command | cwd | Exit | UTC start | Output |
|---|---|---|---|---|---|
| P | `timeout 110 bash probe.sh` (old and new side by side) | G/ | 0 | 02:03:09 | G/probe.out.txt |
| F | `timeout 270 python3 -I diff.py 600` (random differential) | G/ | 0 | about 02:04 | G/diff.out.txt |
| T | `bats --jobs 4 test/auto-approve-allowed-commands.bats` | worktree | 0 | 02:07:52 | G/bats-new.txt |
| O | same bats file against the old hook | G/tree | non-zero, 10 fail (code not captured) | about 02:08 | G/bats-old.txt |
| C | `python3 rp/replay.py OLD NEW trusted\|untrusted` | G/ | 0 | about 02:09 | G/rp/trusted.txt, G/rp/untrusted.txt |
| M | `bash run1.sh MUTATION`, 12 one-line mutants of the HEAD hook | G/ | per mutant | 02:13 to 02:17 | G/mut.out.txt |
| V | `bash moved.sh` | G/ | 0 | 02:16:30 | G/moved.out.txt |
| S | `bash shapes.sh` | G/ | 0 | 02:13:18 (first run) | G/shapes.out.txt |
| L | `scripts/hermeticity-lint --root .`; `scripts/confine-tests.sh --probe` | worktree | 0; 3 | about 02:08 | G/lint.txt, G/confine.txt |

No `claude` binary was run. Claims about Claude Code's own behaviour rest on recorded output in `runs/` and are marked static.

---

## Claim 1: "How Claude Code records trust" (the trust table)

**Location:** `D:29-38`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers every table row against the recorded sessions; does not establish behaviour on other versions, or for a bare repository named `.git`.
**Legibility-target:** for-orchestrator-synthesis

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

Run C reproduced both committed files byte for byte. This matters because the committed files date from 629b62ed, before the final hook. Quote: `old ALLOW  new SILENT 5` (`R/replay-trusted.txt`) and `old ALLOW  new SILENT 10` (`R/replay-untrusted.txt`). `calls.jsonl` is identical to the loop's own corpus and `plan.json` to the committed 2.1.348 plan. The listed calls match.

**Evidence:** G/rp/trusted.txt, G/rp/untrusted.txt, `R/replay-trusted.txt:1-9`, `R/replay-untrusted.txt:1-14`

## Claim 4: "one more `jq` when the project has a settings file … 145 ms before and 190 to 215 ms after"

**Location:** `D:87`
**Type:** Performance
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the extra-process mechanism and that the figures match the review they cite; does not re-measure them.
**Legibility-target:** for-orchestrator-synthesis

The lookup is guarded by `[[ -e "$root/.claude/settings.json" || … ]] \ && workspace_trusted "$key"` (`H:235-236`; excerpt ends :236; `settings_files` continues to :255 — read). The performance review gives "roughly 45 to 70 ms on a 145 ms call" and "about 11 ms above startup at 321 KB". `R/timing.out.txt` itself is noisy (136/176, then 187/184), and the doc does not lean on it.

**Evidence:** `H:183-189`, `H:233-240`, `docs/reviews/performance-review-2026-12-22-auto-approve-narrowing.md:65-88` (read after my verdicts were formed), `R/timing.out.txt:1-4`

## Claim 5: Design-choice and pre-mortem rows other than Claim 6

**Location:** `D:56-72`, `D:115-124`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers what the rows say the hook does; does not establish the "None known" cells as proofs, and the last row shares Claim 13's symlink corner.
**Legibility-target:** for-orchestrator-synthesis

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

Run T: `1..48`, 48 ok, exit 0. Run L: lint exit 0, confine exit 3.

**Evidence:** G/bats-new.txt, G/lint.txt, G/confine.txt

---

## Claim 10: "Dependencies: shfmt, jq, git"

**Location:** `H:10`
**Type:** Configuration
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the external programs `main` reaches; does not establish behaviour when one is missing.
**Legibility-target:** for-author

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

Silent in run P, as claimed:
- Writers: `/bin/cp a $D`, `cp a {$X,b}`, `cp a x:~+/t`, `cp a ${#X}`.
- sed: `--in-pl`, `--i`, `--in-place=.b`, `-ni`, `-zi`, `-si`, `-ui`, `-l5 -i`, `-I`, and a trailing `-i`.
- cd: `cd -- -`, `cd "-"`, `cd -P -`, `cd ~1`, `cd *x`, and `cp a b && cd $D`.

Every residual is real, i.e. still approved: `dd`, `rsync`, `/bin/c? a b`, `sed $X s/a/b/ f`, `sed "w $HOME/x" f`. The "…" also covers `rm`, `truncate`, `sort -o` and `gsed -i`. The `install`/`ln -sf` residual matches `RAN` with no hook in `R/writes-before.txt`.

**Evidence:** G/probe.out.txt, `H:745-764`, `H:803-810`

## Claim 13: "FAILS CLOSED … if any settings file below exists but cannot be read … no command is approved"

**Location:** `H:100-111` (same idea at `D:124` and in commit 0a88f681)
**Type:** Error-handling
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers malformed, unreadable, unsearchable and symlinked cases; does not establish that the exception loses a deny, since Claude Code runs as the same user and presumably cannot read the file either.
**Legibility-target:** for-author

All listed shapes are silent: empty, `{}{}`, `[]`, non-object `permissions`, `deny: null`, `ask: false`, a NUL, mode 000, and an untrusted project's malformed file. The NaN and BOM residuals are true.

The exception is a file behind a `.claude` symlink into a folder that cannot be searched. It is treated as missing, and approvals continue. Run P: `.claude symlink into unsearchable    old=ALLOW new=ALLOW  ls`. The check only sees the immediate folder: `elif [[ -d "${f%/*}" && ! -x "${f%/*}" ]]; then` (`H:321`; excerpt ends :321; function continues to :330 — read), and `-d` is false through a locked parent. By reading, an ancestor folder that cannot be searched has the same effect. Precise version: "…or its folder cannot be searched; a path that cannot be reached at all counts as missing". The old hook behaved the same, so this is not a new approval.

**Evidence:** G/probe.out.txt, `H:295-330`

## Claim 14: SETTINGS SOURCES

**Location:** `H:113-121`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers which files feed allow rules and which feed `Edit` denies only; those extra files are also shape-checked, which FAILS CLOSED covers.
**Legibility-target:** for-orchestrator-synthesis

The extra files come from `for dir in "$pdir" "$proot" "$key"; do` with `printf '%s\0' deny-only …` (`H:248-252`; excerpt ends :252; function continues to :255 — read). Removing `$key` or `$proot` from the loop (m6, m7) fails the folder test.

**Evidence:** `H:216-255`, G/mut.out.txt, G/bats-new.txt

## Claim 15: PROJECT RULES NEED TRUST, the mechanism (KEY, exact `true`, parent does not count, `.git` entries, per-file folder conditions)

**Location:** `H:123-133`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers what the hook does, and the measured Claude Code rows; does not cover Claims 16 and 19.
**Legibility-target:** for-orchestrator-synthesis

- Trusted: root, submodule, main repo with a separate git dir, linked worktree, relative worktree links, symlinked project folder.
- Silent: no `CLAUDE_PROJECT_DIR`, started in a subfolder (shared rule), moved into a worktree.
- A session of trusted repo A moved into untrusted repo B gets neither B's shared nor B's local rule (run V).

**Evidence:** G/probe.out.txt, G/moved.out.txt, `H:216-240`, `R/trust-matrix.out.txt`

## Claim 16: "So the hook approves less than Claude Code would (or may, where not measured) in:" (the list)

**Location:** `H:133-140`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Every listed case is true; the list is not complete. Does not establish what Claude Code does in the omitted cases (not measured).
**Legibility-target:** for-author

The list reads as exhaustive, and commit 0a88f681 calls it "one list of the cases where the hook approves less". Three cases are missing:
1. **A session outside any repository that moves to a subfolder.** Run P: `no repo, moved to subfolder    old=silent new=silent  touch x`. `$root` becomes the subfolder, so it no longer equals `$pdir` (`H:237`). The first bullet covers only "another worktree or repository".
2. **A worktree of a repository made with `--separate-git-dir`**, or whose `.git` is a symlink to a folder of another name. Run P: `worktree of separate git dir    old=ALLOW new=silent  touch x`. The cause is `*/worktrees/*|"") return ;;` (`H:201`; excerpt ends :201; `trust_key` continues to :208 — read). This is an ordinary repository, neither a submodule nor bare.
3. **A stray `.git` in a parent folder that git itself ignores**, with the session's own folder trusted: silent (run S).

All three only narrow. Suggested fix: "a worktree whose main git folder is not named `.git` (a submodule, a bare or a separate-git-dir repository)", plus "a session outside a repository that moved to a subfolder".

**Evidence:** G/probe.out.txt, G/shapes.out.txt, `H:194-240`

## Claim 17: RULE SYNTAX, and the `is_command_allowed` comments

**Location:** `H:142-152`, `H:385-397`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each documented example; does not establish other rule syntaxes.
**Legibility-target:** for-orchestrator-synthesis

All examples behave as written, including `a b/x` silent (was ALLOW), `ls * -la` allowed under `Bash(ls *)`, and the `touch x` residual. The code is `[[ "$full_command" == "$allowed" || "$full_command" == "$allowed "* ]]` (`H:398`; excerpt ends :398; function continues to :406 — read).

**Evidence:** G/probe.out.txt, `R/exact-rule.out.txt:1-13`

## Claim 18: `workspace_trusted` and `trust_key` comments

**Location:** `H:179-182`, `H:191-193`
**Type:** Behavioral / Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the bad-record shapes, the older-record precedence and the back-link check; "Print nothing when that is unknown" also applies to the worktree kinds in Claim 16.
**Legibility-target:** for-orchestrator-synthesis

Fourteen bad records, plus a missing record, a trusted parent and a directory in the record's place, are silent (test 38). So is a good record followed by `[` or ` x` (run P). The older file wins: `[[ -e "$record" ]] || record=…` (`H:185`; excerpt ends :185; function continues to :189 — read). Dropping the back-link comparison fails a test (m1).

**Evidence:** `H:183-208`, G/bats-new.txt, G/probe.out.txt, G/mut.out.txt

## Claim 19: "A project file is \"allow\" only when Claude Code would use its allow rules in this session"

**Location:** `H:213-214`
**Type:** Invariant
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Scope:** Holds in every layout recorded in `trust-matrix.out.txt`; not established for a worktree of a bare repository named `.git`. It says nothing about RULE SYNTAX's exact-rule residual.
**Legibility-target:** for-author

Blocker: it needs a real `claude` session, which this pass forbids. For that layout the hook takes the parent folder as the key: `printf '%s' "${wt%/.git/worktrees/*}"` (`H:207`; excerpt ends :207; `trust_key` ends :208 — read), and approves when the parent is trusted (Claim 6). Claude Code used the bare directory itself for `.bare` (`== bare-common-dir-key … RAN hook=- | 'touch a'`). If it does the same for `.git`, the hook approves a project rule Claude Code ignores. The research doc admits this at `D:40` ("not checked against Claude Code, and the old hook approved there too"); the header does not. One added `trust-matrix` case would settle it.

**Evidence:** `H:194-255`, G/probe.out.txt, `R/trust-matrix.out.txt`, `D:40`

## Claim 20: Other `settings_files` comments (field format, newline handling, walk up to `.git`, assume-edit-deny)

**Location:** `H:210-227`, `H:246`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the walk, the trailing-newline trick and the unknown-folder case; does not cover Claim 19's sentence.
**Legibility-target:** for-orchestrator-synthesis

Removing the "." trick fails test 44 (m2), and removing the assumed deny fails test 47 (m5). An unknown session folder is silent for `cp a $D` (run P).

**Evidence:** `H:216-255`, G/mut.out.txt, G/probe.out.txt

## Claim 21: `SETTINGS_RULES_JQ`, `read_settings_rules` and `load_rules` comments

**Location:** `H:257-270`, `H:293-294`, `H:357-361`
**Type:** Behavioral / Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the "A"/"E" records, one-document check, shape checks and skipped non-strings; `Edit` is matched only as `Edit` or `Edit(…`, so `Write(x)`, `MultiEdit(x)` and ` Edit(x)` are not seen (the first is noted at `D:123`).
**Legibility-target:** for-orchestrator-synthesis

`select($uses[$i] == "allow") | (.allow // [])[] | …` keeps deny-only files' allow rules out (`H:287`; excerpt ends :287; the program continues to :290 — read). An error discards every record: `if ! wait $!; then … return 0` (`H:372-374`; excerpt ends :374; function continues to :383 — read).

**Evidence:** `H:271-330`, `H:362-383`, G/probe.out.txt

## Claim 22: SHAPE_FILTER helper comments (`unresolved`, `writer`, `cmd_name`)

**Location:** `H:710-715`, `H:745-747`, `H:758-760`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the tilde, glob, `$'…'` and sed-cluster rules; does not establish macOS sed option semantics.
**Legibility-target:** for-orchestrator-synthesis

- Bash does expand a tilde after `=`, and after `:` in `x=a:~/t` (checked in bash 5.2.15).
- `sed -es/i/j/ $f` is approved, as the "rest of a cluster" comment implies.
- Mutants m8 (tilde after `=`), m9 (clusters) and m11 (`cd -`) each fail test 45.

**Evidence:** `H:716-818`, G/mut.out.txt, G/bats-new.txt

## Claim 23: "without adding any approval"

**Location:** `D:3` (also the brief's criterion)
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers old against new for commands × settings × folders × environment; does not mean every remaining approval matches Claude Code (see `D:146-147`).
**Legibility-target:** for-automated-gate

Run F: `{('old', False, 'new', False): 1838, ('old', True, 'new', False): 53, ('old', True, 'new', True): 25}`, with zero violations. It varied six folders, bad settings files, `GIT_DIR`, `GIT_WORK_TREE`, `CDPATH`, ceilings and config dirs. Runs P and C also show no silent-to-allow change.

Only 25 random calls were approved by both, so the structural argument carries most of the weight. Allow rules come only from the same three files. The match test is the old one minus its `prefix/` branch. The refusal and fail-closed conditions are supersets of the old ones. (Paraphrased — no quote available because it is inferred from the whole old/new hook diff.)

**Evidence:** G/diff.out.txt, G/probe.out.txt, G/rp/trusted.txt, G/rp/untrusted.txt

---

## Claim 24: Test names and comments, other than Claim 25

**Location:** `B:467-754`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers whether each new or changed test bites; does not establish coverage of Claim 16's omitted cases.
**Legibility-target:** for-orchestrator-synthesis

Run O: on the old hook, tests 34, 38-43, 45, 47 and 48 fail. Tests 44 (newline folder) and 46 (literal writes still approved) pass there. Test 44 guards a fault possible only in the new code, and m2 fails it. Test 46 guards against refusing too much. Ten of twelve mutants were caught. m10 is equivalent, because the walk still runs after it. m4 is Claim 25.

**Evidence:** G/bats-old.txt, G/bats-new.txt, G/mut.out.txt

## Claim 25: "P4b: project rules count only for the session's own project folder" / "A session of another folder that moved here"

**Location:** `B:576-603`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** The hook's behaviour is right (run V); the test does not prove the local-file half of its name.
**Legibility-target:** for-author

The loop uses `for dir in "$TEST_TMPDIR/other" "$TEST_TMPDIR/missing" . ''; do` (`B:594`; excerpt ends :594; the test continues to :602 — read). `other` is never trusted, so those cases are silent for lack of trust, not because the session belongs elsewhere.

Mutant m4 replaces `[[ "$root" == "$proot" ]] && user_local=allow` (`H:238`) with an unconditional `user_local=allow`. All 11 selected tests still pass, yet run V shows it approving `mkdir x` from an untrusted repo B in a session of trusted repo A. So the check that stops a P4b over-approval for `settings.local.json` has no test. Trusting `other` in that loop would close it.

**Evidence:** G/mut.out.txt (`m4-local-anywhere rc=0`), G/moved.out.txt, `H:233-240`

---

## Claim 26a: "fix(auto-approve): approve nothing Claude Code's own matching would not"

**Location:** commit 31367427, subject
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the subject read literally; does not affect the current code or header. Already corrected on the branch.
**Legibility-target:** for-orchestrator-synthesis

The hook still approves `touch x` under `Bash(touch)` (run P), which Claude Code prompts for (`R/exact-rule.out.txt`). Commit 5949d959 says so: "The subject of 31367427 says more than the branch does". No action is needed beyond that, unless history is rewritten.

**Evidence:** G/probe.out.txt, `R/exact-rule.out.txt:1-13`, commit 5949d959

## Claim 26b: "an untracked settings.local.json still counts without trust"

**Location:** commit 31367427, Notes
**Type:** Staleness
**Verdict:** Stale
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers HEAD's behaviour; does not establish that the note was wrong at its own commit.
**Legibility-target:** for-orchestrator-synthesis

At HEAD it needs trust (test 42 passes). Commit 5949d959 records the change.

**Evidence:** G/bats-new.txt, `H:233-240`, commit 5949d959

## Claim 27: Body of 31367427 ("each reproduced first by a failing bats case")

**Location:** commit 31367427, body
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers that such cases fail on the old hook; the order of writing cannot be checked.
**Legibility-target:** for-orchestrator-synthesis

Tests 38 (trust), 34 (prefix) and 45 (write target) fail on the old hook.

**Evidence:** G/bats-old.txt

## Claim 28: Commit 629b62ed ("a fourth over-approval … is reported, not fixed")

**Location:** commit 629b62ed
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the note only.
**Legibility-target:** for-orchestrator-synthesis

It is reported at `D:146` and still approved (run P).

**Evidence:** G/probe.out.txt, `D:146`

## Claim 29: Commit 5949d959, body and Live-verified trailer

**Location:** commit 5949d959
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the sha, the self-correction and the listed changes still true at HEAD; its `GIT_*` rule was replaced by 0a88f681, and its corpus run was not repeated at that commit.
**Legibility-target:** for-orchestrator-synthesis

The hook at that commit hashes to `9982b85a922224bd…`, as the trailer says.

**Evidence:** `git show 5949d959:hooks/auto-approve-allowed-commands.sh | sha256sum`

## Claim 30: Commit 0a88f681, body and trailers

**Location:** commit 0a88f681
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the sha, the corpus counts, size and Notes; "a settings folder that cannot be searched approves nothing" carries Claim 13's symlink exception, and "one list of the cases" carries Claim 16's omissions.
**Legibility-target:** for-orchestrator-synthesis

The HEAD hook hashes to `804524efd232ba62…`, matching `R/live-check.out.txt:2`. Corpus counts were reproduced (run C). The diff is 528 changed lines in hook and tests against "530". The first commit's 390 (`D:109`) is exact.

**Evidence:** `R/live-check.out.txt:1-2`, G/rp/trusted.txt, G/rp/untrusted.txt, `git diff --numstat main...HEAD -- hooks test`

## Claim 31: Usage text ("without it a project's allow rules do not count"; "the trust and Edit deny checks below do not run")

**Location:** `H:16-23`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** The first half was executed; the `--permissions` half is from reading.
**Legibility-target:** for-orchestrator-synthesis

Run P: `no CLAUDE_PROJECT_DIR    old=ALLOW new=silent  touch x`. With `--permissions`, `load_rules` never calls `read_settings_rules`, so `EDIT_DENY` stays false (`if [[ -n "$CUSTOM_PERMISSIONS" ]]; then`, `H:365`; excerpt ends :365; function continues to :383 — read).

**Evidence:** G/probe.out.txt, `H:362-383`

## Claim 32: Reproduction table and P4a section

**Location:** `D:19-23`, `D:42-44`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** The old-hook column was executed; the Claude Code column is from recorded output.
**Legibility-target:** for-orchestrator-synthesis

Old-hook answers are reproduced in runs P and O. The five counts match `R/compare.out.txt` (`ALLOW   RAN       30`, 13, 2, 97, 26) and the re-run doc's row R12.

**Evidence:** G/probe.out.txt, G/bats-old.txt, `R/compare.out.txt:1-5`, `R/run-all.txt` (`p4a-native`, `p4b-native`)

---

## Claims Requiring Attention

### Incorrect
- **Claim 26a** (commit 31367427 subject): overstates the fix; already corrected in 5949d959's message.

### Stale
- **Claim 26b** (commit 31367427 Notes): the untracked local file now needs trust; 5949d959 records it.

### Mostly Accurate
- **Claim 16** (`H:133-140`): the approves-less list omits a non-repository session moved to a subfolder, a worktree of a separate-git-dir or symlinked-`.git` repository, and a stray parent `.git`.
- **Claim 25** (`B:576-603`): the "another folder" cases are silent for lack of trust; removing the `$root == $proot` check at `H:238` breaks no test, though it would reopen P4b.
- **Claim 13** (`H:100-111`): a settings file behind a symlink into an unsearchable folder counts as missing.
- **Claim 6** (`D:118`): add "not named `.git`".
- **Claim 2** (`D:51`): "[observed]" covers only four `cd` forms.
- **Claim 10** (`H:10`): `perl` is missing from the dependencies.

### Unverifiable
- **Claim 19** (`H:213-214`): needs one real-binary trust-matrix case, a worktree of a bare repository named `.git` with the parent trusted; the header does not mention this open point.

Hallucination log: no fabricated symbol or API found, and no claim matches a logged pattern. I did not write to the log.

## Goal-Alignment Note
- **Success criterion:** "A markdown code fact-check report in the skill's format, every claim with verdict, evidence, verification mode and Scope line."
- **Answered:** yes
- **Out of scope:** the exact-rule and `Edit(...)` ask over-approvals (recorded as deliberate); any real `claude` run.
- **Escalate:** Claim 25 (untested guard against a P4b over-approval) and Claim 19 (possible remaining P4b case, unmeasured).
- **Decisions I made:** I copied `plan.json` and `calls.jsonl` from a sibling review's scratch folder and checked them against the committed plan and the loop's corpus. I read only the performance review among the 2026-12-22 files, after forming verdicts, to source Claim 4. The write guard refused one Bash heredoc naming a settings path, so I used the script-file route the shared brief prescribes. Nothing in the worktree was changed.
