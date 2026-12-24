# Code Fact-Check Report

Commit: 5e026a41

**Commit:** 5e026a41
**Replication:** k=3

**Repository:** /workspace/.worktrees/wt-2026-12-24-retire-auto-approve-hook (branch chore/retire-auto-approve-hook)
**Scope:** `git diff main...HEAD` without docs/reviews/, plus the messages of the two branch commits
**Checked:** 2026-12-24
**Total claims checked:** 38 (merged; r1 checked 27, r2 34, r3 20)
**Summary:** 29 verified, 6 mostly accurate, 0 stale, 1 incorrect, 2 unverifiable

Each claim carries the text of the replicate whose verdict won. `S/`, `R/` and similar paths in it are that replicate's scratch directory; the replicate reports beside this file give their provenance.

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

**Replicate verdicts:** r1=Verified · r2=Verified · r3=—
**Replicate annotations:** r2: "Covers that every hook listed exists and is wired and that no wired hook is missing from the list; does not establish each entry's description beyond the two hooks run in R3 and R5."

---

## Claim 2a: "elan is fetched from its GitHub release at a pinned version, like git-delta above, and verified against per-arch SHA-256 digests pinned as build ARGs"

**Location:** `devcontainer-config/Dockerfile:421-423`
**Type:** Configuration / Staleness
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the pin, the two digests, their use, and that nothing left in the file names the removed layer or its variables; does not establish that the elan release has no checksum asset (no network) or that the image builds (Claim 21).
**Legibility-target:** for-orchestrator-synthesis

`ARG ELAN_SHA256_AMD64=42b94d42…` (`:429`) and `ARG ELAN_SHA256_ARM64=05febd12…` (`:430`) feed `echo "${ELAN_SHA}  elan.tar.gz" | sha256sum -c -` (`:442`). `ARG GIT_DELTA_VERSION=0.18.2` (`:89`) is the pinned git-delta. A search of `devcontainer-config/` for `shfmt`, any case, has no hit (paraphrased — no quote available because the claim covers absence of code).

**Evidence:** `devcontainer-config/Dockerfile:89`, `devcontainer-config/Dockerfile:421-448`

**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "Covers the pinned version, the digests and the check in the layer, and that no reference to the removed layer or its variables is left; does not establish that the image builds (no Docker here)." · r3: "Covers the pinned version, the digest check, and that nothing in `devcontainer-config/` still names the removed layer or its variables; does not establish that the image builds, or the "publishes no checksum asset" clause (claim 2)."

---

## Claim 2b: "the release publishes no checksum asset to `sha256sum -c` against"

**Location:** `devcontainer-config/Dockerfile:422`
**Type:** Reference
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers nothing beyond that the statement was there before this branch in other words; does not establish what elan's v4.2.4 release holds.
**Legibility-target:** for-orchestrator-synthesis

It is a fact about a GitHub release page, and this pass may not fetch. The old text said the same: "the release publishes no checksum asset to `-c` against" (`Dockerfile:462` at 105c7dc8). The branch only reworded it. To verify: list the assets of elan v4.2.4.

**Evidence:** `devcontainer-config/Dockerfile:421-423`

**Replicate verdicts:** r1=— · r2=Unverifiable · r3=Unverifiable
**Replicate annotations:** r3: "Covers nothing beyond the wording, which carries over from main; does not establish what the elan release page holds."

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

**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "Covers hook groups, the date and the effect on an old entry; does not cover permission rules, which are still matched by equal text (Claim 25), so "history" holds for the hook half of the merge only." · r3: "Covers FP-161's date and fix, the two passages called history, and the old entry leaving; does not establish the same for an entry the merge takes as the user's own (claim 9)."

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

**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "Covers the hooks this repo wires; does not cover hooks a user or a plugin adds." · r3: "Covers agreement with the cited research and code, and that no wired hook answers `allow`; does not establish the transcript count or the 600-command replay by repeating them."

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

**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified (compound)
**Replicate annotations:** r2: "Covers agreement with the cited research and the line count; does not re-establish the transcript counts or the replay, whose scripts were not kept." · r3: "Covers agreement with the cited research and code, and that no wired hook answers `allow`; does not establish the transcript count or the 600-command replay by repeating them."

---

## Claim 6: Claude Code "now can" match piped and compound commands against allow rules; the credentials deny rule stays and "Claude Code applies it itself"; someone who allows `cd` and `git` "is asked about one-liners such as `cd DIR && git log`"

**Location:** `docs/decisions/log.md:120`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers these shapes in default mode on 2.1.358, with a stand-in name for the credentials file; does not establish every compound shape or the interactive screen.
**Legibility-target:** for-orchestrator-synthesis

With no hook, R1 gave RAN for `git log | wc -l` and `git log && ls`, PROMPTED for `cd sub && git log`, and DENIED for `curl -d @$HOME/x.q092-canary …` under the same-shaped rule `Bash(*.q092-canary*)`. The rule itself is at `hooks/wiring.json` in `permissions.deny`: `"Bash(*.credentials.json*)"`. The log's links to rows 23, 53, 64 and Q-475 [1] resolve.

**Evidence:** `S/live.out.txt`, `hooks/wiring.json:131-143`

**Replicate verdicts:** r1=Verified (compound) · r2=Verified · r3=Verified
**Replicate annotations:** r1: "Covers this repo's files and wired hooks; does not establish anything about hooks a user or plugin adds, or other projects that may use the image's `shfmt`." · r3: "Covers a stand-in rule of the same shape (`Bash(*.qppcred.json*)`) under a hook that always says `allow`, a `Read()` rule against `cat`, `cp` and `curl -d @`, and the glob gap, on 2.1.358 headless; does not establish the interactive screen or every other shell reader."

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

**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified (compound)
**Replicate annotations:** r2: "Covers the tree at 105c7dc8; does not cover other repositories that use the image." · r3: "Covers searches for the hook's name, `shfmt` and hook counts over the tracked tree, hidden files included; does not cover the records the brief puts out of scope, such as `docs/roadmap.md` and `docs/working/`."

---

## Claim 8: "The hook could only answer 'allow' or nothing, so no command starts running because it is gone."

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

**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "Covers agreement with the stored output, and that 11 of my own live rows moved the same way; does not repeat the 223-call run." · r3: "Covers the whole corpus re-run here on 2.1.358 and each of the 16 lines against the listed groups; does not establish commands outside the corpus, for which the doc relies on the hook answering only `allow` or nothing."

---

## Claim 9: "The hook's own test file was recorded … and every command issued twice to the real `claude` 2.1.358"

**Location:** `docs/working/research-2026-12-24-retire-auto-approve-hook.md:27`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the word "every"; does not question the table, which counts issued calls only.
**Legibility-target:** for-author

The run's own output says `groups: 28 calls: 285 distinct cmds: 223 skipped: 15`. The planner leaves out recorded calls with no command, calls to the hook's extractor, and calls whose settings a test made malformed (the harness's `plan.py`: `skipped.append({"test": c["test"], "cmd": cmd, "why": str(e)})`; excerpt ends inside the loop, the rest was read). Precise version: every distinct command was issued twice, except 15 recorded calls that hold no command or whose settings a test had broken on purpose. For the malformed-settings calls the old hook approved nothing by design, so the "0" is not in doubt.

**Evidence:** `runs/retire-auto-approve-hook-2026-12-24/rerun.out.txt:4`, `docs/working/research-2026-12-24-retire-auto-approve-hook.md:27`

**Replicate verdicts:** r1=— · r2=Mostly accurate · r3=Verified (compound)
**Replicate annotations:** r3: "Covers the whole corpus re-run here on 2.1.358 and each of the 16 lines against the listed groups; does not establish commands outside the corpus, for which the doc relies on the hook answering only `allow` or nothing."

---

## Claim 10a: "The 16 are: a path outside the project, alone or after `cd` (`ls /tmp`, `cd /tmp; ls`) … a variable Claude Code cannot check (`cat $HOME/x`), `$'…'` quoting, a closed descriptor (`ls 1>&-`), a heredoc holding a variable"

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

**Replicate verdicts:** r1=Mostly accurate · r2=Mostly accurate (compound) · r3=Verified (compound)
**Replicate annotations:** r2: "Covers the classes named against the 16 stored rows and against live probes; does not establish Claude Code's internal reason for each prompt." · r3: "Covers the whole corpus re-run here on 2.1.358 and each of the 16 lines against the listed groups; does not establish commands outside the corpus, for which the doc relies on the hook answering only `allow` or nothing."

---

## Claim 10b: "a folder change before a command that writes (`cd sub && mv a b`; before `git` too, by the fact-check's probe)", with "the shapes above ask again"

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

**Replicate verdicts:** r1=Incorrect · r2=Mostly accurate (compound) · r3=Verified (compound)
**Replicate annotations:** r2: "Covers the classes named against the 16 stored rows and against live probes; does not establish Claude Code's internal reason for each prompt." · r3: "Covers the whole corpus re-run here on 2.1.358 and each of the 16 lines against the listed groups; does not establish commands outside the corpus, for which the doc relies on the hook answering only `allow` or nothing."

---

## Claim 11: "each probe with the real hook against its twin with none, 129 pairs over seven probes. 53 go from running to asking, 0 the other way."

**Location:** `docs/working/research-2026-12-24-retire-auto-approve-hook.md:40`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a recount of the stored verdicts; does not establish the verdicts themselves, which come from 2.1.354 and the hook before its narrowing.
**Legibility-target:** for-orchestrator-synthesis

I paired `p3`, `p4a`, `p4b`, `p8`, `p9`, `p10` and `p10-absdeny` with their `realhook` twins, by command: 8 + 1 + 1 + 9 + 40 + 35 + 35 = 129. The outcomes are 53 RAN to PROMPTED, 39 DENIED both, 28 RAN both, 9 PROMPTED both, and none the other way. The run is R10.

**Evidence:** `runs/probe-rerun-2-1-354-2026-12-22/expected/retest-verdicts.tsv:1-564`, `S/pairs-recount.txt`

**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "Covers the stored file, paired by command; does not re-run those probes." · r3: "Covers a recount of the stored file by command within each pair of probes; does not establish the stored verdicts by re-running those probes."

---

## Claim 12: Pre-mortem rows 1, 2, 4, 5, 6, 7 and 9

**Location:** `docs/working/research-2026-12-24-retire-auto-approve-hook.md:60-68`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each row's stated fact; does not establish that the list of families is complete, or that the image builds (row 6 says it was not built).
**Legibility-target:** for-orchestrator-synthesis

Row 1: 0 calls (Claim 6). Row 2: the bats case loops over the gate and the guard with `-eq 1`, and fails when the gate leaves the wiring (R2, M4). Row 4: `"Bash(*.credentials.json*)"` is in `hooks/wiring.json`, and its bats case fails without it (R2, M5). Row 6: nothing left names the layer's variables (Claim 2). Rows 5 and 9 point to row 97, which holds both the sign that would bring the hook back and "first re-run its tests and trust probes". Row 7 is a statement of the old hook's role, borne out by Claim 6.

**Evidence:** `test/link-claude-home-wiring.bats:213-243`, `hooks/wiring.json:134`, `docs/decisions/log.md:120`, `S/mut.out.txt`

**Replicate verdicts:** r1=Verified · r2=Verified · r3=—
**Replicate annotations:** r2: "Covers what each row says of the code and tests; does not establish that the image builds, which row 6 itself says was not tried."

---

## Claim 13a: pre-mortem row 8, the hook goes on approving "Only for an entry under a former config dir or spelled another way (`$HOME/...`)"; row 3, the missing-file error "Happens where the user put their own hook into our group, or the merge did not run"

**Location:** `docs/working/research-2026-12-24-retire-auto-approve-hook.md:67`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers which cause leads to which outcome; does not dispute that each listed entry stays, or that nothing is loosened.
**Legibility-target:** for-author

Each entry named does survive the merge (R3: shared group, `$HOME` spelling and other config dir each leave a count of 1). What is misplaced is `$HOME/...`. That entry points at the current config dir, where the old file is gone once the new payload is in place: in the container `hooks` is a link to the image's payload (`ln -sfn "$SRC/$name" "$target"`, `devcontainer-config/link-claude-home.sh:63`), and on a bare host the installer moves it away (`line="MOVE to backup (not in the repo): $f"`, `devcontainer-config/install.sh:980`). So it gives row 3's outcome, an error line, and row 3 does not list it. Only a former config dir, or a host where `install.sh` was not rerun, keeps the old file.

The rest of both rows holds: `bash MISSING` exits 127 (R3). A wired hook whose file is missing changed no verdict in R1: `ls -la` RAN, `touch x` PROMPTED, `cat private.txt` DENIED. Without `shfmt` the old hook gives no decision and exits 0 (R3; it does print a parse error on stderr, so "says nothing" means no answer).

The guide's last bullet has it right: it lists the reasons together, then says what happens with the file gone and with an old copy there.

**Evidence:** `S/bats-mut.out.txt`, `S/live.out.txt`, `devcontainer-config/link-claude-home.sh:60-71`, `devcontainer-config/install.sh:963-985`

**Replicate verdicts:** r1=Verified · r2=Mostly accurate (compound) · r3=Verified
**Replicate annotations:** r1: "Covers that the hook fails with 127 on every shell command, that none is blocked, and that none is approved; does not establish what the interactive screen shows. In the headless stream the plain notice came once in five commands." · r3: "Covers exit 127, one error event per command and unchanged verdicts, and the old copy approving where `shfmt` is installed; does not establish how the interactive screen draws the error."

---

## Claim 13b: Pre-mortem row 8: "In the new image a leftover copy finds no `shfmt` and says nothing"

**Location:** `docs/working/research-2026-12-24-retire-auto-approve-hook.md:67`
**Type:** Error-handling
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers main's hook run with no `shfmt` on PATH; does not establish a session in the new image, which was not built.
**Legibility-target:** for-author

It gives no permission answer and exits 0, so nothing is approved, which is the row's point. It is not silent: it writes `Parse error: ... line 848: shfmt: command not found` to stderr. The precise version is "gives no answer". The rest of the pre-mortem table agrees with claims 3, 5, 6, 9, 10 and 14.

**Evidence:** `docs/working/research-2026-12-24-retire-auto-approve-hook.md:67`, `F3/res/hev.txt`

**Replicate verdicts:** r1=Verified · r2=Mostly accurate (compound) · r3=Mostly accurate
**Replicate annotations:** r1: "Covers the hook's decision output for a command it approves when `shfmt` is present; does not establish silence on stderr, where it prints a parse error." · r2: "Covers which cause leads to which outcome; does not dispute that each listed entry stays, or that nothing is loosened."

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

**Replicate verdicts:** r1=Mostly accurate · r2=Mostly accurate · r3=Mostly accurate
**Replicate annotations:** r2: "Covers the count by the size gate's own command in `workflows/pr-prep.md` step 1a; does not bear on the cap, which is passed either way." · r3: "Covers the count by `workflows/pr-prep.md` step 1a's own command; does not bear on the size-cap reasoning, which 1,832 lines decide alone."

---

## Claim 15: "With the old `hooks/wiring.json` the first case fails, as does the existing case that every wired hook exists."

**Location:** `docs/working/research-2026-12-24-retire-auto-approve-hook.md:98`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the wiring suite only.
**Legibility-target:** for-orchestrator-synthesis

R3, M1 printed exactly `not ok 7 every command in wiring.json points at a hook that exists` and `not ok 10 the retired auto-approve hook leaves already-merged settings; …`.

**Evidence:** `S/bats-mut.out.txt`

**Replicate verdicts:** r1=— · r2=Verified · r3=— · single-replicate detection
**Replicate annotations:** none

---

## Claim 16: "`0` means the entry is gone. Before the release the same command prints `1`."

**Location:** `docs/working/research-2026-12-24-retire-auto-approve-hook.md:102-111`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers this container's settings today and merged settings of the new wiring; does not cover a settings file that holds a hook without a `command` (such as a prompt hook) or no hooks at all, where the command prints an error and no number.
**Legibility-target:** for-orchestrator-synthesis

Run in this container it printed `1` (exit 0, about 21:35 UTC). On the old wiring's merge it printed 1, and 0 after the new merge (R3). On a hook with no `command`, R3 shows `null (null) and string ("auto-approve") cannot have their containment checked`, exit 5. The `UNWIRE hook:` line is Claim 17.

**Evidence:** `docs/working/research-2026-12-24-retire-auto-approve-hook.md:104-111`, `S/merge.out.txt`

**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified (compound)
**Replicate annotations:** r2: "Covers this container's settings and merged fixtures; does not cover settings with a hook that has no `command` (a `prompt` hook), where the command prints a jq error and exits 5 instead of a number." · r3: "Covers the command against this container's live settings and each reference; does not establish the `0` after a release, or the image-build bullet (claim 18)."

---

## Claim 17: "The next image build redoes every layer below the removed one. It is slower once, and it installs that day's Claude Code even though `CLAUDE_CODE_REFRESH` did not move, so a failure of the mod check there need not come from this change."

**Location:** `docs/working/research-2026-12-24-retire-auto-approve-hook.md:115`
**Type:** Behavioral
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the static order of the layers, which supports the claim; does not establish it: execution is required and this sandbox has no Docker.
**Legibility-target:** for-orchestrator-synthesis

The install, `RUN : "$CLAUDE_CODE_REFRESH" && npm install -g @anthropic-ai/claude-code@${CLAUDE_CODE_VERSION}` (`:380`), sits below the cut (`:144`), with `ARG CLAUDE_CODE_VERSION=latest` (`:19`). This diff does not touch `ARG CLAUDE_CODE_REFRESH=2026-12-22` (`:379`). The mod check runs in the build at `:524` and `:531`. The file says "Docker reuses this layer until something above it changes" (`:373`).

**Evidence:** `devcontainer-config/Dockerfile:19`, `devcontainer-config/Dockerfile:371-380`, `devcontainer-config/Dockerfile:524-531`

**Replicate verdicts:** r1=Unverifiable · r2=Verified · r3=Unverifiable
**Replicate annotations:** r2: "Covers the layer order and the version argument; does not establish a build's behaviour, since no Docker is available here." · r3: "Covers the layer order and the Dockerfile's own account of its cache; does not establish the build, and the same limit applies to `command -v shfmt` finding nothing afterwards."

---

## Claim 18: The other "For the dev cycle" items: Q-098 can close; Q-492 asks for two trust probes; three roadmap ideas build on the hook; row 53 is printed each cycle; which files still state #39344 as fact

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

**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified (compound)
**Replicate annotations:** r2: "Covers the cited entries; does not establish that no other roadmap line would need a change." · r3: "Covers the command against this container's live settings and each reference; does not establish the `0` after a release, or the image-build bullet (claim 18)."

---

## Claim 19: the guard, its bats file "and one comment in `test/link-claude-home-wiring.bats` still state issue #39344 … as fact"

**Location:** `docs/working/research-2026-12-24-retire-auto-approve-hook.md:118`
**Type:** Staleness
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers live code, tests and guides; decision 023's amendment B and log row 53 state it too, as dated records.
**Legibility-target:** for-orchestrator-synthesis

For example "DO NOT "ask": that would override your permissions.deny (#39344)" (`hooks/guard-trusted-writes.py:757`) and "would override permissions.deny — Claude Code issue #39344" (`test/link-claude-home-wiring.bats:282`). The guide words it as a report and gives the newer result (`guides/bare-host-hook-wiring.md:93`).

**Evidence:** `hooks/guard-trusted-writes.py:17`, `hooks/guard-trusted-writes.py:757`, `test/hooks/guard-trusted-writes.bats:16`, `test/link-claude-home-wiring.bats:282`

**Replicate verdicts:** r1=Verified (compound) · r2=Verified · r3=Verified (compound)
**Replicate annotations:** r1: "Covers each pointer and the files named; the list of #39344 texts leaves out decision 023's amendment B and log row 53, which are records." · r3: "Covers the command against this container's live settings and each reference; does not establish the `0` after a release, or the image-build bullet (claim 18)."

---

## Claim 20: "The hook test suites cover the same ground offline: `bats test/hooks/`."

**Location:** `guides/bare-host-hook-wiring.md:190`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers that the command runs and passes without the deleted file; does not measure how much of section 4 the suites cover.
**Legibility-target:** for-orchestrator-synthesis

R5: 278 of 278 ok, exit 0. No test outside `test/link-claude-home-wiring.bats` names the removed hook (paraphrased — no quote available because the claim covers absence of code).

**Evidence:** `S/hooks-bats.out.txt`

**Replicate verdicts:** r1=— · r2=Verified · r3=— · single-replicate detection
**Replicate annotations:** none

---

## Claim 21: "the shell backstop for the credentials file is the `Bash(*.credentials.json*)` deny rule. The `Read(...)` rule stops only some shell reads (`cat`, not `curl -d @FILE`). Claude Code applies the deny even after a hook `allow` … a spelling without the literal name … gets past it."

**Location:** `guides/bare-host-hook-wiring.md:212-216`; same claims at `hooks/wiring.json:46-51` and `test/link-claude-home-wiring.bats:305-307`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers 2.1.358, headless, with allow rules for the commands used; does not establish `auto` mode, or every program a `Read()` rule may or may not cover.
**Legibility-target:** for-orchestrator-synthesis

With only a `Read()` deny on a file, `cat` and `head` were DENIED and `curl -d @$HOME/…` RAN (R4). With the shipped permission rules merged by the shipped merge program, `curl -d @$HOME/.claude/.credentials.json …` was DENIED, also under a hook that always says allow, and the glob `.c*` RAN (R5).

**Evidence:** `hooks/wiring.json:46-51`, `S/pp.out.txt`, `S/pp2.out.txt`

**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified (compound)
**Replicate annotations:** r2: "Covers `cat`, `<` and `curl -d @` under a `Read` deny, and literal and glob spellings under a `Bash(*…*)` deny; does not list every reader the `Read` rule misses." · r3: "Covers the two reads, `ln -sf` onto an `Edit`-denied path and the guard's answer to one `ln -sf` command; does not establish other writers or other spellings."

---

## Claim 22: "where an allow rule covers `ln`, `ln -sf` onto a denied path runs (Claude Code 2.1.354), and the guard does not catch it."

**Location:** `guides/bare-host-hook-wiring.md:217-218`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `ln -sf` onto an `Edit`-denied path with the allow rule, on 2.1.354 (stored) and 2.1.358 (run), and the guard's silence on the protected settings and hooks paths; other uncaught writers are not listed there.
**Legibility-target:** for-orchestrator-synthesis

The stored verdict is `p9-nohook	RAN	-	'ln -sf a.txt ~/.qpp/target.json'`, and R4 gives RAN too. The guard answered nothing for `ln -sf` onto the settings and hooks paths, in a marked session or not, and `deny` for `install`, `cp` and `>` on the same path (R8).

**Evidence:** `runs/probe-rerun-2-1-354-2026-12-22/expected/retest-verdicts.tsv:148`, `S/pp.out.txt`, `S/guard.out.txt`

**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified (compound)
**Replicate annotations:** r2: "Covers literal and `$HOME` spellings; `install` also runs past the `Edit` deny, but the guard does deny that one on its own paths." · r3: "Covers the two reads, `ln -sf` onto an `Edit`-denied path and the guard's answer to one `ln -sf` command; does not establish other writers or other spellings."

---

## Claim 23: "In other modes some commands it approved ask again although your rules allow every part, such as `cd DIR && git log`, or `ls /tmp` and `cd /tmp; ls` (a path outside the project)."

**Location:** `guides/bare-host-hook-wiring.md:219-224`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the three examples in default mode on 2.1.358, and piped and `&&` lists of allowed parts running natively; the examples are not a full list, and a plain `cd sub && ls` inside the project also asks (Claim 8b).
**Legibility-target:** for-orchestrator-synthesis

With `cd`, `ls` and `git` allowed, all three were PROMPTED without the hook and RAN with it (R4). `ls | head -3 && git status` RAN without it. The "all 8 commands" half is Claim 5.

**Evidence:** `S/pp.out.txt`

**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "Covers the three examples in default mode, with user-tier rules; does not cover the other modes, and the list is not complete (`cd DIR && ls` asks too, Claim 10)." · r3: "Covers these shapes in default mode, and the two shapes the 8 commands had (`git -C DIR branch -d`, `git -C DIR show`) under matching rules in default and `auto` mode; does not establish the 8 original commands themselves or an `auto` session whose classifier answers."

---

## Claim 24: "An old entry can stay if the merge did not run, if it shares a group with a hook of your own, or if it names another config dir or spells the path differently … with an old copy of the file still there it goes on approving."

**Location:** `guides/bare-host-hook-wiring.md:225-229`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each listed reason and the old copy's answer where `shfmt` is installed; an old copy with no `shfmt` approves nothing (Claim 12).
**Legibility-target:** for-orchestrator-synthesis

R3, entries before and after two merges: own config dir 1 to 0; group shared with a user's hook 1 to 1; another config dir 1 to 1; `$HOME/…` 1 to 1; `~/…` 1 to 1. The rule is `all((.command // "") | contains($dir + "/hooks/"))` (`hooks/lib/wiring-merge.jq:43-44`). A skipped merge leaves the file as it was (bats case 6, passing).

**Evidence:** `hooks/lib/wiring-merge.jq:38-47`, `devcontainer-config/link-claude-home.sh:91-124`, `S/merge.out.txt`, `S/noshfmt.out.txt`

**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "Covers each reason, the listing line and that a missing file blocks nothing; does not establish how the interactive screen shows the error." · r3: "Covers the merge program on four entries and the review's `UNWIRE hook:` line; does not establish an install over a real bare-host config dir that holds this entry."

---

## Claim 25: "`install.sh` unwires it (its review shows an `UNWIRE hook:` line)."

**Location:** `guides/bare-host-hook-wiring.md:225`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the review program's output for the old and new merged settings, taken from `install.sh` and run alone; does not establish a whole `install.sh` run with this entry.
**Legibility-target:** for-orchestrator-synthesis

The program at `devcontainer-config/install.sh:1071-1090`, run on the two merges, prints one line: `UNWIRE hook: "PreToolUse [Bash] bash /home/u/.claude/hooks/auto-approve-allowed-commands.sh"`.

**Evidence:** `devcontainer-config/install.sh:1067-1091`, `S/merge.out.txt`

**Replicate verdicts:** r1=Verified · r2=Verified (compound) · r3=Verified (compound)
**Replicate annotations:** r2: "Covers each reason, the listing line and that a missing file blocks nothing; does not establish how the interactive screen shows the error." · r3: "Covers the merge program on four entries and the review's `UNWIRE hook:` line; does not establish an install over a real bare-host config dir that holds this entry."

---

## Claim 26: "for each event below, a group that runs only files under the config dir's hooks/ is replaced … Permission rules are matched by their text, so one edited or removed below stays there until pruned by hand." and "Every hook here is non-blocking EXCEPT guard-trusted-writes.py … and live-verify-gate.sh"

**Location:** `hooks/wiring.json:25-37`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the merge for hook groups and permission rules, and which wired hooks can stop a call; the two old spellings the merge does prune are left to the program's header, as the text says.
**Legibility-target:** for-orchestrator-synthesis

R3: a rule of ours that the wiring no longer has is kept, and a group of ours under an event the wiring no longer has is kept, which "for each event below" allows for. Idempotence is bats case 2, passing. Of the six other hooks only `claude-config-audit.sh` has an `exit 2` (`:121`), and it is wired to `PostToolUse`, after the edit has run.

**Evidence:** `hooks/lib/wiring-merge.jq:38-69`, `hooks/claude-config-audit.sh:121`, `S/merge.out.txt`, `S/mut.out.txt`

**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "Covers groups wholly ours under a wired event, and ordinary permission rules; the merge does prune two legacy forms of our own rules, which the same comment says a few lines up, and a group of ours under an event the wiring no longer has stays." · r3: "Covers groups under events the wiring still carries, a dropped permission rule staying, and which wired hooks can refuse a call; does not cover the legacy single-slash and `Write()` forms, which the merge prunes and the comment leaves to `wiring-merge.jq`."

---

## Claim 27: "Every hook here is non-blocking EXCEPT guard-trusted-writes.py … and live-verify-gate.sh"

**Location:** `hooks/wiring.json:32`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every wired hook's exits; does not mention that the guard also asks, on its soft tier.
**Legibility-target:** for-orchestrator-synthesis

The commit gate ends in `exit 2` (`hooks/live-verify-gate.sh:253`), and the guard denied `cp` onto the settings file in R3. Of the rest, only `claude-config-audit.sh` can exit 2 (`:121`), after the edit: "The edit itself has already happened; nothing is blocked" (`:16`). The other five exit 0 on every path (paraphrased — no quote available because it spans five files). The hook suites pass (R5).

**Evidence:** `hooks/live-verify-gate.sh:253`, `hooks/claude-config-audit.sh:13-19`, `hooks/claude-config-audit.sh:121`, `S/hooks-bats.out.txt`

**Replicate verdicts:** r1=Verified (compound) · r2=Verified · r3=Verified (compound)
**Replicate annotations:** r1: "Covers the merge for hook groups and permission rules, and which wired hooks can stop a call; the two old spellings the merge does prune are left to the program's header, as the text says." · r3: "Covers groups under events the wiring still carries, a dropped permission rule staying, and which wired hooks can refuse a call; does not cover the legacy single-slash and `Write()` forms, which the merge prunes and the comment leaves to `wiring-merge.jq`."

---

## Claim 28: "Claude Code issue #39344 reported that a hook 'ask' overrides permissions.deny (it did not in headless runs on 2.1.347 to 2.1.354, but the guard still defers)."

**Location:** `hooks/wiring.json:39-45`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the three versions tested (2.1.347, 2.1.348, 2.1.354) and the guard's deferral; versions between them, the interactive screen and the issue's own text were not checked.
**Legibility-target:** for-orchestrator-synthesis

The stored 2.1.354 verdicts read `p1-ask-deny	DENIED	ask	'cat x.qpp-canary'`; the 2.1.347 research says "a hook `ask` does not override a deny rule", and the 2.1.348 re-run says the same of an `Edit` deny. The guard's comment is "DO NOT "ask": that would override your permissions.deny (#39344)" (`hooks/guard-trusted-writes.py:757`).

**Evidence:** `runs/probe-rerun-2-1-354-2026-12-22/expected/retest-verdicts.tsv:6`, `docs/working/research-2026-12-15-permission-premises-retest.md:110`, `docs/working/research-2026-12-15-probe-rerun-2-1-348.md:14`

**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "Covers the three versions measured in that range (2.1.347, 2.1.348, 2.1.354); does not establish the versions between, the interactive screen, or the issue's own text." · r3: "Covers the three versions the repo's records tested (2.1.347, 2.1.348, 2.1.354); does not establish the versions between them, the interactive screen, or the issue's own text."

---

## Claim 29: "A Read() rule is not made to cover every shell read of the file … so this rule refuses any command that names it, such as `curl -d @$HOME/.claude/.credentials.json`. It holds even when a hook says allow (host test Q-082)."

**Location:** `hooks/wiring.json:47`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the same command shape against a stand-in name; the real file name was not used in a probe, and spellings that never hold the name get past, as the comment says.
**Legibility-target:** for-orchestrator-synthesis

R1: `curl -d @$HOME/x.q092-canary …` DENIED under `Bash(*.q092-canary*)`, although `Bash(curl:*)` was allowed, while the same `curl` on a file only a `Read` rule covers RAN.

**Evidence:** `S/live.out.txt`, `hooks/wiring.json:46-51`

**Replicate verdicts:** r1=Verified (compound) · r2=Verified · r3=Verified
**Replicate annotations:** r1: "Covers 2.1.358, headless, with allow rules for the commands used; does not establish `auto` mode, or every program a `Read()` rule may or may not cover." · r3: "Covers a stand-in rule of the same shape (`Bash(*.qppcred.json*)`) under a hook that always says `allow`, a `Read()` rule against `cat`, `cp` and `curl -d @`, and the glob gap, on 2.1.358 headless; does not establish the interactive screen or every other shell reader."

---

## Claim 30: "a stale version of one of our groups is replaced, not duplicated", its history comment and "Not vacuous"

**Location:** `test/link-claude-home-wiring.bats:185`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers that the case fails without the behaviour it names; does not replay the 2026-09-12 incident.
**Legibility-target:** for-orchestrator-synthesis

With hook groups subtracted by value, as before FP-161, the case fails (R3, M2). With the wiring's group cut to one hook, the "not vacuous" line makes it fail (M4). As committed, all 18 cases pass.

**Evidence:** `S/bats-mut.out.txt`, `test/link-claude-home-wiring.bats:185-211`

**Replicate verdicts:** r1=Verified (compound) · r2=Verified · r3=Verified (compound)
**Replicate annotations:** r1: "Covers the three cases against the mutations below; does not establish `install.sh`'s use of the same program (`test/install-host.bats`)." · r3: "Covers the "stale version" case, the "retired auto-approve hook" case and the credentials case's comment, and that the first two fail without the behaviour they name; does not establish the real container start, which runs from the image."

---

## Claim 31: The new and changed cases in `test/link-claude-home-wiring.bats` check what their names and comments say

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

**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "Covers a user hook in its own group; does not cover a user hook inside our group, where the entry stays (Claim 24)." · r3: "Covers the "stale version" case, the "retired auto-approve hook" case and the credentials case's comment, and that the first two fail without the behaviour they name; does not establish the real container start, which runs from the image."

---

## Claim 32: "Read(.credentials.json) is the only other rule on that file and it is not made to cover every shell read. Claude Code applies this one even after a hook says allow (host test Q-082)."

**Location:** `test/link-claude-home-wiring.bats:305`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the wired deny list; the case checks that the rule is merged once, not that Claude Code enforces it.
**Legibility-target:** for-orchestrator-synthesis

The list has two rules on that file: `"Read(/{{CLAUDE_DIR}}/.credentials.json)"` and `"Bash(*.credentials.json*)"`. The case fails without the second (R3, M5). For the behaviour, see Claims 21 and 28.

**Evidence:** `hooks/wiring.json:131-143`, `S/bats-mut.out.txt`

**Replicate verdicts:** r1=Verified (compound) · r2=Verified · r3=—
**Replicate annotations:** r1: "Covers the three cases against the mutations below; does not establish `install.sh`'s use of the same program (`test/install-host.bats`)."

---

## Claim 33: "Failure-pattern grep: FP-016, FP-161, FP-214"; "To run `rerun.sh.txt` again, give it a checkout of 105c7dc8 and the harness from the 2026-12-15 re-test's appendices, extracted into `h/` and `c/` beside it"

**Location:** `docs/working/research-2026-12-24-retire-auto-approve-hook.md:76-85`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the re-run recipe, which I followed; does not mention that `hooked.py.txt` and `pairs.py.txt` must lose their `.txt` ending first, because the script calls `$B/hooked.py` and `$B/pairs.py`.
**Legibility-target:** for-orchestrator-synthesis

The recipe reproduced the committed output (Claim 6). FP-161 is quoted in Claim 3.

**Evidence:** `runs/retire-auto-approve-hook-2026-12-24/rerun.sh.txt:1-35`, `S/rerun-mine.txt`

**Replicate verdicts:** r1=Verified · r2=— · r3=— · single-replicate detection
**Replicate annotations:** none

---

## Claim 34: commit 71f3b57f's message

**Location:** `docs/working/research-2026-12-24-retire-auto-approve-hook.md:27` (the same facts)
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers its numbers, the bats case, `shfmt` and the wiring comment; its `Live-verified: no` trailer names later runs that have not happened.
**Legibility-target:** for-orchestrator-synthesis

"0 of 223 calls that start running and 16 that ask again" and "1,832 lines" match Claims 5 and 8. "a bats case shows it, with the hook file absent and a user's own Bash hook kept" matches Claim 30. Q-475's option reads "The hook, its tests and its wiring go: about 1,800 lines", at the cost "Reading one merge entry".

**Evidence:** `S/bats-mut.out.txt`, `docs/working/questions-archive.md:18353`

**Replicate verdicts:** r1=Verified (compound) · r2=Verified · r3=Verified
**Replicate annotations:** r1: "Covers the figures in both messages and what 5e026a41 says it changed; does not check the rubric or override-log rows it names." · r3: "Covers searches for the hook's name, `shfmt` and hook counts over the tracked tree, hidden files included; does not cover the records the brief puts out of scope, such as `docs/roadmap.md` and `docs/working/`."

---

## Claim 35: Commit messages: "0 of 223 calls that start running and 16 that ask again" (71f3b57f); "Size: about 2,010 code lines against main, 1,832 of them the two deleted files" (5e026a41)

**Location:** commits 71f3b57f and 5e026a41
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the figures in both messages and what 5e026a41 says it changed; does not check the rubric or override-log rows it names.
**Legibility-target:** for-author

71f3b57f is right throughout (Claims 5, 6 and 25; Q-475's option [1] does read "about 1,800 lines" and "Reading one merge entry", with no "waiver"). The imprecise part is 5e026a41's size: the gate's command prints 2024 at that commit, not about 2,010. 2008 was the count one commit earlier. Nothing follows from the difference. The rest of 5e026a41 matches its diff.

**Evidence:** `workflows/pr-prep.md:88-92`, `S/mut.out.txt`, `S/rerun-mine.txt`

**Replicate verdicts:** r1=Mostly accurate · r2=Verified · r3=Mostly accurate
**Replicate annotations:** r2: "Covers the commit's own diff; the exact count at this commit is 2,024, and 2,008 was the count one commit earlier." · r3: "Covers the count and the other statements about this branch; does not judge the dispositions in the rubric. The size carries the verdict."

---

## Escalations

- `docs/working/research-2026-12-24-retire-auto-approve-hook.md:115`: only an image build on the host can check that the next build installs that day's Claude Code (r3; r1 agrees). Addressee: orchestrator.
- `docs/working/research-2026-12-24-retire-auto-approve-hook.md:105`: the check command prints a jq error, not a number, on settings that hold a hook without a `command` (r1, r2). Addressee: orchestrator.
- `docs/working/research-2026-12-24-retire-auto-approve-hook.md:85`: the re-run recipe does not say that `hooked.py.txt` and `pairs.py.txt` must lose `.txt` first (r1). Addressee: orchestrator.

## Verdict stability

31 of 38 claims got one verdict from every replicate that surfaced them. The others:

- Claim 9: r1=— · r2=Mostly accurate · r3=Verified (compound)
- Claim 10a: r1=Mostly accurate · r2=Mostly accurate (compound) · r3=Verified (compound)
- Claim 10b: r1=Incorrect · r2=Mostly accurate (compound) · r3=Verified (compound)
- Claim 13a: r1=Verified · r2=Mostly accurate (compound) · r3=Verified
- Claim 13b: r1=Verified · r2=Mostly accurate (compound) · r3=Mostly accurate
- Claim 17: r1=Unverifiable · r2=Verified · r3=Unverifiable
- Claim 35: r1=Mostly accurate · r2=Verified · r3=Mostly accurate

## Submitted Claims

## Claim 36: "Merging this branch's wiring into settings that main's wiring produced removes the auto-approve entry and leaves the guard, the commit gate and the `Bash(*.credentials.json*)` deny present once each."

**Submitted by:** security-reviewer
**Location:** `hooks/wiring.json:70-88`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers settings exactly as main's wiring merges them into an empty file, run through `link-claude-home.sh` with jq 1.6, and the permissions block being the same before and after; does not establish the result where the user added a hook to our group, the entry names another config dir or spelling, or the merge does not run, nor a container started from an image built from this commit.

The linker ran twice on one scratch config dir, first with main's `hooks/wiring.json` and merge program, then with this branch's. Counts from the captured output:

| Entry | After main's wiring | After the branch's wiring |
|---|---|---|
| `auto-approve-allowed-commands` | 1 | 0 |
| `guard-trusted-writes` | 1 | 1 |
| `live-verify-gate` | 1 | 1 |
| `Bash(*.credentials.json*)` in `permissions.deny` | 1 | 1 |

A diff of the two results shows one removed hook entry and nothing else. The `permissions` blocks are identical (`permissions diff exit 0`), and so are the `permissions` blocks of the two `wiring.json` files.

The mechanism is the provenance match, which drops a group whose every command runs from our `hooks/` and then adds the current groups:

```jq
# hooks/lib/wiring-merge.jq:40-46
    .hooks[$ev] = (((.hooks[$ev] // [])
                    | map(select(((.hooks // []) | length) > 0
                                 and ((.hooks // [])
                                      | all((.command // "")
                                            | contains($dir + "/hooks/")))
                                 | not)))
                   + $wiring.hooks[$ev])
```

(excerpt ends :46; the program continues to :69 — read)

`test/link-claude-home-wiring.bats` passed 18 of 18 under a neutral `TMPDIR` (`bats exit 0`). Its case 10 (`:213`) covers the same removal with a user's own Bash hook beside ours.

**Evidence:** `hooks/lib/wiring-merge.jq:33-69`, `hooks/wiring.json:70-88`, `hooks/wiring.json:134`, `devcontainer-config/link-claude-home.sh:91-125`, `test/link-claude-home-wiring.bats:213-243`, `/tmp/claude-1000/s/408617057420/scratchpad/2026-12-24-retire-auto-approve-hook/f-sub/run.out.txt`

---

## Claim 37: "The diff changes no line of the write guard, the commit gate, the merge program, `scripts/`, `install.sh`, `link-claude-home.sh` or `docs/constraints.md`."

**Submitted by:** security-reviewer
**Location:** branch diff (`main...HEAD`)
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the committed diff `main...HEAD` at 5e026a41 and uncommitted changes in the worktree, for the seven named paths; does not establish that those files behave the same with the changed `hooks/wiring.json` as input, or on the Claude Code release the next image build installs.

`git diff --quiet main...HEAD` exits 0 on these paths together, and `--stat` prints nothing (paraphrased — no quote available because the claim covers absence of changes):

- `hooks/guard-trusted-writes.py`
- `hooks/live-verify-gate.sh`
- `hooks/lib/wiring-merge.jq`
- `scripts`
- `devcontainer-config/install.sh`
- `devcontainer-config/link-claude-home.sh`
- `docs/constraints.md`

Each path exists at `HEAD`, so the empty result is not from a misspelt path. The same command on `hooks/wiring.json`, which the branch does change, exits 1. The worktree has no uncommitted change to the seven paths either. `main` has moved since the merge base, but not in these paths, in `hooks/wiring.json` or in the deleted hook.

**Evidence:** `/tmp/claude-1000/s/408617057420/scratchpad/2026-12-24-retire-auto-approve-hook/f-sub/run.out.txt`

---

## Claim 38: "The deleted hook's one decision output was `allow`."

**Submitted by:** security-reviewer
**Location:** `hooks/auto-approve-allowed-commands.sh:504` (at `main`; deleted on this branch)
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the whole 1,073-line script at `main`, `load_rules` and everything it calls included, as wired (no arguments); does not establish that each `allow` was right, how Claude Code combines an `allow` with other rules, or an exit status on inputs not run.

The script was read whole. One line in it writes a hook decision:

```bash
# hooks/auto-approve-allowed-commands.sh:502-509 (at main)
  if $all_allowed; then
    debug "Decision: ALLOW (all commands passed)"
    echo '{"hookSpecificOutput":{"hookEventName":"PreToolUse","permissionDecision":"allow"}}'
  else
    debug "Decision: BLOCK (falling through to normal permission check)"
  fi

  exit 0
```

(excerpt ends :509; enclosing `main()` runs from :414 to :510 — read)

A search for the other decision, input-rewrite, context and message fields finds only a header comment (`:64`) and the shell builtin name `"continue"` in a list (`:744`).

`load_rules` (`:368-389`), the part the critic had read only in part, prints nothing to standard output. It reads its records into an array and only sets variables from them:

```bash
# hooks/auto-approve-allowed-commands.sh:383-388 (at main)
  for rec in "${records[@]}"; do
    case $rec in
      A*) add_allow_rule "${rec#A}" ;;
      E) EDIT_DENY=true ;;
    esac
  done
```

(excerpt ends :388; enclosing `load_rules()` ends at :389 — read)

The text its helpers print is captured by `mapfile -d '' records < <(read_settings_rules)` (`:377`), and its messages go through `debug`, which writes to standard error.

Exit 2 is the other way a hook can block. The one literal `exit 2` (`:610`) is in `check_deps`, which only the `parse_commands` subcommand calls. The wiring passed no arguments, so the script ran `main "$@"` (`:1071`).

Eleven runs of the script at `main` agree. The two whose command and rules all matched printed the `allow` object, one of them with deny and ask rules that also matched. The other nine printed nothing to standard output. Exit codes were 0, except 4 and 5 for two malformed inputs that Claude Code does not send.

**Evidence:** `hooks/auto-approve-allowed-commands.sh:368-389`, `hooks/auto-approve-allowed-commands.sh:414-510`, `hooks/auto-approve-allowed-commands.sh:602-612`, `hooks/auto-approve-allowed-commands.sh:1019-1073` (all at `main`), `/tmp/claude-1000/s/408617057420/scratchpad/2026-12-24-retire-auto-approve-hook/f-sub/run.out.txt`

---

## Claims Requiring Attention

### Incorrect
None.

### Stale
None.

### Mostly Accurate
None.

### Unverifiable
None.

## Goal-Alignment Note

- **Success criterion:** a report at docs/reviews/code-fact-check-submitted-claims-2026-12-24-retire-auto-approve-hook.md with a `## Submitted Claims` section holding one verdict per claim, each naming its submitting critic.
- **Answered:** all three submitted claims, 36 to 38, each Verified by execution; claim 38 also by reading the whole deleted script.
- **Out of scope:** every other claim in the diff, the image build, and how Claude Code itself treats an `allow` or a missing hook file.
- **Escalate:** nothing.
