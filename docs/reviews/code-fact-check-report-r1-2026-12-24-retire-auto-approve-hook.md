Commit: 5e026a41

# Code Fact-Check Report

**Repository:** claude-workflows (worktree `wt-2026-12-24-retire-auto-approve-hook`)
**Scope:** `git diff main...HEAD` (105c7dc8..5e026a41), the commit messages of 71f3b57f and 5e026a41, and live text that names the hook
**Checked:** 2026-12-24
**Total claims checked:** 27
**Summary:** 22 verified, 3 mostly accurate, 0 stale, 1 incorrect, 1 unverifiable

The hallucination log (`docs/reviews/hallucination-patterns.md`) was read. Claim 26 resembles its "test tally in a commit message" entries (a count that does not match its own command), but the gap is under 1 percent and nothing is fabricated. No entry is added.

**Provenance of the executed runs.** Scripts and raw output are in `S` = `/tmp/claude-1000/s/408617057420/scratchpad/2026-12-24-retire-auto-approve-hook/f1/` (the task allowed no other file in the worktree). Each script changes to `S` or a folder under it. `S/old` is an export of 105c7dc8, `S/new` of 5e026a41. Every Claude Code run used the installed 2.1.358 against the fake API with the stub shell, so no model was called and no command under test ran.

| Run | Command (cwd) | Exit | UTC, 2026-12-24 | Output |
|---|---|---|---|---|
| R1 corpus | `./rerun.sh S/old S/res` (`S/rr`) | 0 | 21:35 to 21:45 | `S/rerun-mine.txt` |
| R2 bats and mutations | `bash S/mut.sh` (`S/new`) | 0 | 21:36 to 21:39 | `S/mut.out.txt` |
| R3 merge cases | `bash S/merge.sh` (`S`) | 0 | 21:45 | `S/merge.out.txt` |
| R4 live probes | `bash S/pp.sh` (`S/pp/in`) | 0 | 21:39:16 | `S/pp.out.txt` |
| R5 shipped deny rules | `bash S/pp2.sh` (`S/pp/in`) | 0 | 21:40:47 | `S/pp2.out.txt` |
| R6 missing hook file | `bash S/pp3.sh` (`S/pp/in`) | 0 | 21:41:30 | `S/pp3.out.txt` |
| R7 folder changes | `bash S/pp4.sh`, `bash S/pp5.sh` (`S/pp/in`) | 0 | 21:43:34, 21:43:53 | `S/pp4.out.txt`, `S/pp5.out.txt` |
| R8 guard | `bash S/guard.sh` (`S`) | 0 | 21:45 | `S/guard.out.txt` |
| R9 old hook, no `shfmt` | `bash S/noshfmt.sh` (`S`) | 0 | 21:45 | `S/noshfmt.out.txt` |
| R10 recount | `python3 S/fix.py` (the worktree) | 0 | time in its last line | `S/pairs-recount.txt` |

---

## Claim 1: "`hooks/live-verify-gate.sh` — `PreToolUse` Bash gate …" (the README hook list, now without the auto-approve entry)

**Location:** `README.md:155-162`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that the list names every hook script in `hooks/` and no removed one; does not establish the wording of the entries this diff leaves alone.
**Legibility-target:** for-orchestrator-synthesis

The eight scripts in `hooks/` are the eight the list names (paraphrased — no quote available because the claim is about a directory listing). `hooks/wiring.json` wires the same eight.

**Evidence:** `README.md:155-162`, `hooks/wiring.json:54-129`

---

## Claim 2: "elan is fetched from its GitHub release at a pinned version, like git-delta above, and verified against per-arch SHA-256 digests pinned as build ARGs"

**Location:** `devcontainer-config/Dockerfile:421-423`
**Type:** Configuration / Staleness
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the pin, the two digests, their use, and that nothing left in the file names the removed layer or its variables; does not establish that the elan release has no checksum asset (no network) or that the image builds (Claim 21).
**Legibility-target:** for-orchestrator-synthesis

`ARG ELAN_SHA256_AMD64=42b94d42…` (`:429`) and `ARG ELAN_SHA256_ARM64=05febd12…` (`:430`) feed `echo "${ELAN_SHA}  elan.tar.gz" | sha256sum -c -` (`:442`). `ARG GIT_DELTA_VERSION=0.18.2` (`:89`) is the pinned git-delta. A search of `devcontainer-config/` for `shfmt`, any case, has no hit (paraphrased — no quote available because the claim covers absence of code).

**Evidence:** `devcontainer-config/Dockerfile:89`, `devcontainer-config/Dockerfile:421-448`

---

## Claim 3: "What this record says about either is history. So is 'deep equality' … since FP-161's fix (2026-09-12) the merge matches our hook groups by where they live, which is why this removal reaches old settings by itself."

**Location:** `docs/decisions/023-wire-hooks-from-the-image.md:176-182`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the fix's commit and date, the two passages it marks as history, and the removal from settings the old wiring merged; does not establish removal of the entry kinds in Claim 16.
**Legibility-target:** for-orchestrator-synthesis

`docs/failure-patterns.md:304` reads "**FP-161** 2026-09-12 symptom:wiring-merge-by-deep-equality-leaves-stale-group-beside-new … ref:95f5a86", and 95f5a86d is dated 2026-09-12. The record's own words are "Array subtraction is deep equality" and "**Editing `wiring.json` strands the old entry.**" In R3 the old wiring's full merge has 9 hook commands, 1 of them this hook; after the new merge there are 8 and 0. With deep equality put back (R2, M2), the retired-hook case fails.

**Evidence:** `hooks/lib/wiring-merge.jq:38-47`, `docs/failure-patterns.md:304`, `S/merge.out.txt`, `S/mut.out.txt`

---

## Claim 4: "The auto-approve hook is removed: [script], its test file, its entry in `hooks/wiring.json` and the image's `shfmt` layer, which nothing else in this repo used. No hook approves a command any more."

**Location:** `docs/decisions/log.md:120`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers this repo's files and wired hooks; does not establish anything about hooks a user or plugin adds, or other projects that may use the image's `shfmt`.
**Legibility-target:** for-orchestrator-synthesis

At 105c7dc8 `git grep -il shfmt`, leaving out old records and run data, gives only the README, the Dockerfile, decision 023, the decision log and the hook (paraphrased — no quote available because the claim covers absence of matches). In the remaining hooks only the guard emits a decision, and its header says "emit JSON only for ask/deny" (`hooks/guard-trusted-writes.py:143`). Fed `ls | grep foo`, it is silent (R8).

**Evidence:** `hooks/guard-trusted-writes.py:143-145`, `hooks/guard-trusted-writes.py:209-215`, `S/guard.out.txt`

---

## Claim 5: "In 30 days here the hook approved 8 of 65,154 shell commands, and all 8 run without it; of 600 real commands replayed outside `auto` mode with this project's rules, it saved none. It took 0.1 to 0.2 s of run time on each shell command, and about 1,800 lines"

**Location:** `docs/decisions/log.md:120`
**Type:** Reference / Performance
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers agreement with the cited research and its recorded timings; does not re-establish the transcript counts or the replay, whose scripts and samples were not kept.
**Legibility-target:** for-orchestrator-synthesis

The research says "It approved 8 of 65,154 commands: six `git -C /workspace branch -d …` and two `git -C /workspace show …`. Replayed with no hook and the same rules, all 8 run", "0 of 600 replayed with this project's rules", and "0.16 s as installed, 0.23 s as on main". The committed timings are 136, 176, 187 and 184 ms. The files were 1,073 and 759 lines, 1,832 together. "In July" holds: the hook's first commit is 6818d351, 2026-07-09. My own timing gave 0.5 s and more at a machine load above 60, so it is not evidence either way.

**Evidence:** `docs/working/research-2026-12-23-auto-approve-widening.md:65`, `docs/working/research-2026-12-23-auto-approve-widening.md:98`, `runs/auto-approve-narrowing-2026-12-22/timing.out.txt:1-4`

---

## Claim 6: "The hook could only answer 'allow' or nothing, so no command starts running because it is gone."

**Location:** `docs/decisions/log.md:120`; `docs/working/research-2026-12-24-retire-auto-approve-hook.md:25-36` (the corpus table)
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the 223-call corpus in default mode on 2.1.358 and the table's six rows; does not establish verdicts in `auto` mode, on the interactive screen, or for commands outside the corpus.
**Legibility-target:** for-orchestrator-synthesis

I ran the corpus again from scratch (R1). Apart from the work folder's name, the output is identical to the committed file:

```
distinct calls: 223
with hook DENIED    without DENIED    6
with hook MISSING   without MISSING   2
with hook PROMPTED  without PROMPTED  128
with hook RAN       without PROMPTED  16
with hook RAN       without RAN       71
not RAN with the hook, RAN without it: 0
```

(excerpt of `runs/retire-auto-approve-hook-2026-12-24/rerun.out.txt:5-11`; file continues to `:31` — read)

**Evidence:** `runs/retire-auto-approve-hook-2026-12-24/rerun.out.txt:1-31`, `S/rerun-mine.txt`

---

## Claim 7: "`shfmt` had one user, this hook"; the hook "never exits 2 on input Claude Code sends"; "Its one comment that says 'any auto-approve hook's allow' speaks of any such hook"

**Location:** `docs/working/research-2026-12-24-retire-auto-approve-hook.md:12-19`
**Type:** Architectural / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the two "What exists" facts and the guard comment; does not establish the old hook's behaviour on malformed input.
**Legibility-target:** for-orchestrator-synthesis

The old hook's one `exit 2` is in `check_deps`, which only its `parse_commands` subcommand calls; the hook path is `main` (`case "${1:-}" in parse_commands)` … `*) main "$@"`, old file, last lines). The guard comment is `# "deny" wins over any auto-approve hook's "allow" (deny > ... > allow).` (`hooks/guard-trusted-writes.py:719`).

**Evidence:** `hooks/guard-trusted-writes.py:719`, `S/old/hooks/auto-approve-allowed-commands.sh:603-612`

---

## Claim 8a: "The 16 are: a path outside the project, alone or after `cd` (`ls /tmp`, `cd /tmp; ls`) … a variable Claude Code cannot check (`cat $HOME/x`), `$'…'` quoting, a closed descriptor (`ls 1>&-`), a heredoc holding a variable"

**Location:** `docs/working/research-2026-12-24-retire-auto-approve-hook.md:38`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers matching the sentence to the 16 lines of `rerun.out.txt`, leaving out its folder-change clause (Claim 8b); does not establish that these shapes are all the ones that ask again.
**Legibility-target:** for-author

Every one of the 16 fits a named shape. The imprecise part is "alone": `ls /tmp` is not one of the 16 as a command by itself. It appears only as the second line of a two-line command:

```
RAN -> PROMPTED | g19 | 'ls -la\nls /tmp'
```

The behaviour is right all the same: `ls /tmp` alone asks without the hook and ran with it (R4). The precise version is "a path outside the project (`ls /tmp` on a second line, `cd /tmp; ls`)".

**Evidence:** `runs/retire-auto-approve-hook-2026-12-24/rerun.out.txt:12-29`, `S/pp.out.txt`

---

## Claim 8b: "a folder change before a command that writes (`cd sub && mv a b`; before `git` too, by the fact-check's probe)", with "the shapes above ask again"

**Location:** `docs/working/research-2026-12-24-retire-auto-approve-hook.md:38`, `docs/working/research-2026-12-24-retire-auto-approve-hook.md:44`
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the stated shape on 2.1.358 with allow rules for every part and an existing `sub/` in the project; does not establish why Claude Code treats the two spellings differently, or the interactive screen. The `git` half of the clause holds.
**Legibility-target:** for-author

The write is not what makes the command ask. What matters is how the folder is spelled: a bare `cd NAME` asks before a read too, and `./NAME` runs before a write (R7, no hook):

```
PROMPTED  'cd sub && ls'
PROMPTED  'cd sub && cat f'
PROMPTED  'cd sub && head -3 f'
RAN       'cd ./sub && ls'
RAN       'cd ./sub && mv a b'
PROMPTED  'cd ./sub && git log'
```

With the old hook wired, all six ran. So a plain `cd sub && ls`, inside the project and only reading, is also a command that asks again, and the document tells a reader that it does not. `cd sub && mv a b` is one of the 16, as stated; the corpus holds no read-only command after a plain folder name, so the table could not show this. No command starts running because of it: the effect is more prompts outside `auto` mode than the text says. A true version: "a folder change by plain name (`cd sub && ls`, `cd sub && mv a b`; `./sub` runs), and any folder change before `git`".

**Evidence:** `docs/working/research-2026-12-24-retire-auto-approve-hook.md:38`: "a folder change before a command that writes (`cd sub && mv a b`; before `git` too, by the fact-check's probe)"; `S/pp4.out.txt`, `S/pp5.out.txt`, `S/pp2.out.txt`

---

## Claim 9: "each probe with the real hook against its twin with none, 129 pairs over seven probes. 53 go from running to asking, 0 the other way."

**Location:** `docs/working/research-2026-12-24-retire-auto-approve-hook.md:40`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a recount of the stored verdicts; does not establish the verdicts themselves, which come from 2.1.354 and the hook before its narrowing.
**Legibility-target:** for-orchestrator-synthesis

I paired `p3`, `p4a`, `p4b`, `p8`, `p9`, `p10` and `p10-absdeny` with their `realhook` twins, by command: 8 + 1 + 1 + 9 + 40 + 35 + 35 = 129. The outcomes are 53 RAN to PROMPTED, 39 DENIED both, 28 RAN both, 9 PROMPTED both, and none the other way. The run is R10.

**Evidence:** `runs/probe-rerun-2-1-354-2026-12-22/expected/retest-verdicts.tsv:1-564`, `S/pairs-recount.txt`

---

## Claim 10: Pre-mortem rows 1, 2, 4, 5, 6, 7 and 9

**Location:** `docs/working/research-2026-12-24-retire-auto-approve-hook.md:60-68`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each row's stated fact; does not establish that the list of families is complete, or that the image builds (row 6 says it was not built).
**Legibility-target:** for-orchestrator-synthesis

Row 1: 0 calls (Claim 6). Row 2: the bats case loops over the gate and the guard with `-eq 1`, and fails when the gate leaves the wiring (R2, M4). Row 4: `"Bash(*.credentials.json*)"` is in `hooks/wiring.json`, and its bats case fails without it (R2, M5). Row 6: nothing left names the layer's variables (Claim 2). Rows 5 and 9 point to row 97, which holds both the sign that would bring the hook back and "first re-run its tests and trust probes". Row 7 is a statement of the old hook's role, borne out by Claim 6.

**Evidence:** `test/link-claude-home-wiring.bats:213-243`, `hooks/wiring.json:134`, `docs/decisions/log.md:120`, `S/mut.out.txt`

---

## Claim 11: Pre-mortem row 3: "`bash MISSING` exits 127. Claude Code treats that as a non-blocking error: an error line on each shell command, no approval, no block"

**Location:** `docs/working/research-2026-12-24-retire-auto-approve-hook.md:62`; same claim at `guides/bare-host-hook-wiring.md:227-229`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers that the hook fails with 127 on every shell command, that none is blocked, and that none is approved; does not establish what the interactive screen shows. In the headless stream the plain notice came once in five commands.
**Legibility-target:** for-orchestrator-synthesis

R6 issued five commands with a wired hook whose file is missing. All five hook records have `"exit_code":127,"outcome":"error"`. Four commands ran on Claude Code's own rules and `ls /tmp` asked, as with no hook. The stream carried "A hook gave no usable answer, so it didn't check this action." after the first command only.

**Evidence:** `S/pp3.out.txt`, `S/pp.out.txt`

---

## Claim 12: Pre-mortem row 8: "In the new image a leftover copy finds no `shfmt` and says nothing."

**Location:** `docs/working/research-2026-12-24-retire-auto-approve-hook.md:67`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the hook's decision output for a command it approves when `shfmt` is present; does not establish silence on stderr, where it prints a parse error.
**Legibility-target:** for-orchestrator-synthesis

With `shfmt`, the old hook answers `"permissionDecision":"allow"`. With `shfmt` off the PATH its standard output is empty and it exits 0 (R9). The row's list of ways the entry stays matches Claim 16.

**Evidence:** `S/noshfmt.out.txt`

---

## Claim 13: "Failure-pattern grep: FP-016, FP-161, FP-214"; "To run `rerun.sh.txt` again, give it a checkout of 105c7dc8 and the harness from the 2026-12-15 re-test's appendices, extracted into `h/` and `c/` beside it"

**Location:** `docs/working/research-2026-12-24-retire-auto-approve-hook.md:76-85`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the re-run recipe, which I followed; does not mention that `hooked.py.txt` and `pairs.py.txt` must lose their `.txt` ending first, because the script calls `$B/hooked.py` and `$B/pairs.py`.
**Legibility-target:** for-orchestrator-synthesis

The recipe reproduced the committed output (Claim 6). FP-161 is quoted in Claim 3.

**Evidence:** `runs/retire-auto-approve-hook-2026-12-24/rerun.sh.txt:1-35`, `S/rerun-mine.txt`

---

## Claim 14: "Size: about 170 changed code lines, plus the 1,832 deleted with the two files."

**Location:** `docs/working/research-2026-12-24-retire-auto-approve-hook.md:89`
**Type:** Configuration
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the count by the size gate's own command; does not judge the cap or the waiver.
**Legibility-target:** for-author

The command in `workflows/pr-prep.md:88-92` prints 2024 at HEAD, so 192 lines besides the 1,832. It printed 2008 at 71f3b57f, so 176. "About 170" was near at the first commit; "about 190" is right now. The conclusion, far over the 400-line cap, does not change. Command as printed in that file, cwd the worktree, exit 0, about 21:39 UTC; the two numbers are its whole output.

**Evidence:** `workflows/pr-prep.md:88-92`, `S/mut.out.txt`

---

## Claim 15: "`0` means the entry is gone. Before the release the same command prints `1`."

**Location:** `docs/working/research-2026-12-24-retire-auto-approve-hook.md:102-111`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers this container's settings today and merged settings of the new wiring; does not cover a settings file that holds a hook without a `command` (such as a prompt hook) or no hooks at all, where the command prints an error and no number.
**Legibility-target:** for-orchestrator-synthesis

Run in this container it printed `1` (exit 0, about 21:35 UTC). On the old wiring's merge it printed 1, and 0 after the new merge (R3). On a hook with no `command`, R3 shows `null (null) and string ("auto-approve") cannot have their containment checked`, exit 5. The `UNWIRE hook:` line is Claim 17.

**Evidence:** `docs/working/research-2026-12-24-retire-auto-approve-hook.md:104-111`, `S/merge.out.txt`

---

## Claim 16: "An old entry can stay if the merge did not run, if it shares a group with a hook of your own, or if it names another config dir or spells the path differently … with an old copy of the file still there it goes on approving."

**Location:** `guides/bare-host-hook-wiring.md:225-229`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each listed reason and the old copy's answer where `shfmt` is installed; an old copy with no `shfmt` approves nothing (Claim 12).
**Legibility-target:** for-orchestrator-synthesis

R3, entries before and after two merges: own config dir 1 to 0; group shared with a user's hook 1 to 1; another config dir 1 to 1; `$HOME/…` 1 to 1; `~/…` 1 to 1. The rule is `all((.command // "") | contains($dir + "/hooks/"))` (`hooks/lib/wiring-merge.jq:43-44`). A skipped merge leaves the file as it was (bats case 6, passing).

**Evidence:** `hooks/lib/wiring-merge.jq:38-47`, `devcontainer-config/link-claude-home.sh:91-124`, `S/merge.out.txt`, `S/noshfmt.out.txt`

---

## Claim 17: "`install.sh` unwires it (its review shows an `UNWIRE hook:` line)."

**Location:** `guides/bare-host-hook-wiring.md:225`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the review program's output for the old and new merged settings, taken from `install.sh` and run alone; does not establish a whole `install.sh` run with this entry.
**Legibility-target:** for-orchestrator-synthesis

The program at `devcontainer-config/install.sh:1071-1090`, run on the two merges, prints one line: `UNWIRE hook: "PreToolUse [Bash] bash /home/u/.claude/hooks/auto-approve-allowed-commands.sh"`.

**Evidence:** `devcontainer-config/install.sh:1067-1091`, `S/merge.out.txt`

---

## Claim 18: "the shell backstop for the credentials file is the `Bash(*.credentials.json*)` deny rule. The `Read(...)` rule stops only some shell reads (`cat`, not `curl -d @FILE`). Claude Code applies the deny even after a hook `allow` … a spelling without the literal name … gets past it."

**Location:** `guides/bare-host-hook-wiring.md:212-216`; same claims at `hooks/wiring.json:46-51` and `test/link-claude-home-wiring.bats:305-307`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers 2.1.358, headless, with allow rules for the commands used; does not establish `auto` mode, or every program a `Read()` rule may or may not cover.
**Legibility-target:** for-orchestrator-synthesis

With only a `Read()` deny on a file, `cat` and `head` were DENIED and `curl -d @$HOME/…` RAN (R4). With the shipped permission rules merged by the shipped merge program, `curl -d @$HOME/.claude/.credentials.json …` was DENIED, also under a hook that always says allow, and the glob `.c*` RAN (R5).

**Evidence:** `hooks/wiring.json:46-51`, `S/pp.out.txt`, `S/pp2.out.txt`

---

## Claim 19: "where an allow rule covers `ln`, `ln -sf` onto a denied path runs (Claude Code 2.1.354), and the guard does not catch it."

**Location:** `guides/bare-host-hook-wiring.md:217-218`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `ln -sf` onto an `Edit`-denied path with the allow rule, on 2.1.354 (stored) and 2.1.358 (run), and the guard's silence on the protected settings and hooks paths; other uncaught writers are not listed there.
**Legibility-target:** for-orchestrator-synthesis

The stored verdict is `p9-nohook	RAN	-	'ln -sf a.txt ~/.qpp/target.json'`, and R4 gives RAN too. The guard answered nothing for `ln -sf` onto the settings and hooks paths, in a marked session or not, and `deny` for `install`, `cp` and `>` on the same path (R8).

**Evidence:** `runs/probe-rerun-2-1-354-2026-12-22/expected/retest-verdicts.tsv:148`, `S/pp.out.txt`, `S/guard.out.txt`

---

## Claim 20: "In other modes some commands it approved ask again although your rules allow every part, such as `cd DIR && git log`, or `ls /tmp` and `cd /tmp; ls` (a path outside the project)."

**Location:** `guides/bare-host-hook-wiring.md:219-224`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the three examples in default mode on 2.1.358, and piped and `&&` lists of allowed parts running natively; the examples are not a full list, and a plain `cd sub && ls` inside the project also asks (Claim 8b).
**Legibility-target:** for-orchestrator-synthesis

With `cd`, `ls` and `git` allowed, all three were PROMPTED without the hook and RAN with it (R4). `ls | head -3 && git status` RAN without it. The "all 8 commands" half is Claim 5.

**Evidence:** `S/pp.out.txt`

---

## Claim 21: "The next image build redoes every layer below the removed one. It is slower once, and it installs that day's Claude Code even though `CLAUDE_CODE_REFRESH` did not move, so a failure of the mod check there need not come from this change."

**Location:** `docs/working/research-2026-12-24-retire-auto-approve-hook.md:115`
**Type:** Behavioral
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the static order of the layers, which supports the claim; does not establish it: execution is required and this sandbox has no Docker.
**Legibility-target:** for-orchestrator-synthesis

The install, `RUN : "$CLAUDE_CODE_REFRESH" && npm install -g @anthropic-ai/claude-code@${CLAUDE_CODE_VERSION}` (`:380`), sits below the cut (`:144`), with `ARG CLAUDE_CODE_VERSION=latest` (`:19`). This diff does not touch `ARG CLAUDE_CODE_REFRESH=2026-12-22` (`:379`). The mod check runs in the build at `:524` and `:531`. The file says "Docker reuses this layer until something above it changes" (`:373`).

**Evidence:** `devcontainer-config/Dockerfile:19`, `devcontainer-config/Dockerfile:371-380`, `devcontainer-config/Dockerfile:524-531`

---

## Claim 22: The other "For the dev cycle" items: Q-098 can close; Q-492 asks for two trust probes; three roadmap ideas build on the hook; row 53 is printed each cycle; which files still state #39344 as fact

**Location:** `docs/working/research-2026-12-24-retire-auto-approve-hook.md:114-118`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers each pointer and the files named; the list of #39344 texts leaves out decision 023's amendment B and log row 53, which are records.
**Legibility-target:** for-orchestrator-synthesis

- `docs/roadmap.md:52`: "When it merges, watch Q-098 (a global allow list) closes."
- `docs/working/watching.md:351`: "when this fires, also re-run `trust-matrix.sh.txt` and `live-check.sh.txt`".
- The ideas are at `docs/roadmap.md:115`, `:357` and `:361`.
- The digest prints every log row that matches `Revisit[^|]*` (`scripts/dev-cycle.sh:394`), and row 53 still holds "Revisit if the hook is ever relied on".
- #39344 as fact: `hooks/guard-trusted-writes.py:16-18`, `:561` and `:757`; `test/hooks/guard-trusted-writes.bats:16` and `:1385`; `test/link-claude-home-wiring.bats:282`. The guide says "reported" (`guides/bare-host-hook-wiring.md:93`).

**Evidence:** `docs/roadmap.md:52`, `docs/working/watching.md:351`, `scripts/dev-cycle.sh:380-396`

---

## Claim 23: "for each event below, a group that runs only files under the config dir's hooks/ is replaced … Permission rules are matched by their text, so one edited or removed below stays there until pruned by hand." and "Every hook here is non-blocking EXCEPT guard-trusted-writes.py … and live-verify-gate.sh"

**Location:** `hooks/wiring.json:25-37`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the merge for hook groups and permission rules, and which wired hooks can stop a call; the two old spellings the merge does prune are left to the program's header, as the text says.
**Legibility-target:** for-orchestrator-synthesis

R3: a rule of ours that the wiring no longer has is kept, and a group of ours under an event the wiring no longer has is kept, which "for each event below" allows for. Idempotence is bats case 2, passing. Of the six other hooks only `claude-config-audit.sh` has an `exit 2` (`:121`), and it is wired to `PostToolUse`, after the edit has run.

**Evidence:** `hooks/lib/wiring-merge.jq:38-69`, `hooks/claude-config-audit.sh:121`, `S/merge.out.txt`, `S/mut.out.txt`

---

## Claim 24: "Claude Code issue #39344 reported that a hook 'ask' overrides permissions.deny (it did not in headless runs on 2.1.347 to 2.1.354, but the guard still defers)."

**Location:** `hooks/wiring.json:39-45`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the three versions tested (2.1.347, 2.1.348, 2.1.354) and the guard's deferral; versions between them, the interactive screen and the issue's own text were not checked.
**Legibility-target:** for-orchestrator-synthesis

The stored 2.1.354 verdicts read `p1-ask-deny	DENIED	ask	'cat x.qpp-canary'`; the 2.1.347 research says "a hook `ask` does not override a deny rule", and the 2.1.348 re-run says the same of an `Edit` deny. The guard's comment is "DO NOT "ask": that would override your permissions.deny (#39344)" (`hooks/guard-trusted-writes.py:757`).

**Evidence:** `runs/probe-rerun-2-1-354-2026-12-22/expected/retest-verdicts.tsv:6`, `docs/working/research-2026-12-15-permission-premises-retest.md:110`, `docs/working/research-2026-12-15-probe-rerun-2-1-348.md:14`

---

## Claim 25: The new and changed cases in `test/link-claude-home-wiring.bats` check what their names and comments say

**Location:** `test/link-claude-home-wiring.bats:185-243`, `test/link-claude-home-wiring.bats:304-314`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the three cases against the mutations below; does not establish `install.sh`'s use of the same program (`test/install-host.bats`).
**Legibility-target:** for-automated-gate

All 18 cases pass at HEAD. Under mutation (R2):

| Mutation | Cases that fail |
|---|---|
| The old `hooks/wiring.json` | 7 (missing hook) and 10 (retired hook) |
| Deep-equality subtraction | 9 (stale group) and 10 |
| The merge drops the user's groups | 3, 10 and 11 |
| The gate leaves the wiring | 10 |
| The credentials rule leaves the wiring | 15 |
| `UserPromptSubmit` holds one hook | 9, at its "Not vacuous" check |
| The hook's file is back | 10 |

This also confirms the research doc's line 98, that the old wiring fails the first case and the "every wired hook exists" case.

**Evidence:** `test/link-claude-home-wiring.bats:185-243`, `S/mut.out.txt`

---

## Claim 26: Commit messages: "0 of 223 calls that start running and 16 that ask again" (71f3b57f); "Size: about 2,010 code lines against main, 1,832 of them the two deleted files" (5e026a41)

**Location:** commits 71f3b57f and 5e026a41
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the figures in both messages and what 5e026a41 says it changed; does not check the rubric or override-log rows it names.
**Legibility-target:** for-author

71f3b57f is right throughout (Claims 5, 6 and 25; Q-475's option [1] does read "about 1,800 lines" and "Reading one merge entry", with no "waiver"). The imprecise part is 5e026a41's size: the gate's command prints 2024 at that commit, not about 2,010. 2008 was the count one commit earlier. Nothing follows from the difference. The rest of 5e026a41 matches its diff.

**Evidence:** `workflows/pr-prep.md:88-92`, `S/mut.out.txt`, `S/rerun-mine.txt`

---

## Completeness search

No other live text, test or script describes the hook as present (paraphrased — no quote available because this covers absence of matches). A case-insensitive search for `auto-approv` outside records gives the guard's general comment, the new wiring test, the guide's last bullet, decision 023, the decision log, and `docs/roadmap.md`, which the brief puts out of scope. Counts of eight or nine hooks remain only in decisions 022 and 023 and log row 23, which are records.

## Claims Requiring Attention

### Incorrect
- **Claim 8b** (`docs/working/research-2026-12-24-retire-auto-approve-hook.md:38`, `:44`): it is not the write that makes `cd sub && mv a b` ask. A plain `cd sub && ls` asks too, and `cd ./sub && mv a b` runs. Say "a folder change by plain name, whatever follows it, and any folder change before `git`".

### Mostly Accurate
- **Claim 8a** (`docs/working/research-2026-12-24-retire-auto-approve-hook.md:38`): `ls /tmp` is not one of the 16 "alone", only as the second line of `ls -la` / `ls /tmp`.
- **Claim 14** (`docs/working/research-2026-12-24-retire-auto-approve-hook.md:89`): "about 170 changed code lines" is 192 at HEAD.
- **Claim 26** (commit 5e026a41): "about 2,010 code lines" is 2,024 at that commit.

### Unverifiable
- **Claim 21** (`docs/working/research-2026-12-24-retire-auto-approve-hook.md:115`): needs a Docker build; the file's layer order supports it.

## Goal-Alignment Note

- **Success criterion:** A report saved at the report path below, structured per the code-fact-check skill.
- **Answered:** all seven items of the shared brief and both commit messages, most by execution on Claude Code 2.1.358.
- **Out of scope:** the write guard's behaviour, old records, the review reports under `docs/reviews/`, and the interactive screen.
- **Escalate:** nothing blocks. Claim 8b is a wrong sentence in a research doc; it understates which commands ask again and hides no loosened check.
