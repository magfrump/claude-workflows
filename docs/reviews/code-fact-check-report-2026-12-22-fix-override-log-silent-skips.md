# Code Fact-Check Report

**Commit:** 78a24e95
**Replication:** k=3
**Repository:** /workspace/.worktrees/wt-2026-12-22-override-log-silent-skips
**Scope:** branch diff `main...78a24e95` (fix/override-log-silent-skips) and its commit messages; merged from r1, r2 and r3, most severe verdict wins. Run labels in a claim are those of the replicate it is quoted from (its report has the run table).
**Checked:** 2026-12-22
**Total claims checked:** 25
**Summary:** 19 verified, 3 mostly accurate, 2 stale, 1 incorrect, 0 unverifiable

---

## Claim 1: Row 95: both files are host tools and gate code, so a change needs a merge-gate entry, a release and a host test; the hook asks for a `Host-tool-tested:` trailer that may record `no`; the self-merge floor refuses them

**Location:** `docs/decisions/log.md:118`
**Type:** Architectural / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the two lists, the floor and the hook on a plain `git commit` in its own worktree; does not establish that the hook sees every commit (its header lists commits it misses) or that an owner's hand commit passes any gate.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "Covers list membership, the regex result for all five tools and the floor branch that uses it; does not establish that no other route, such as a hand merge, lands a change to them." · r2: "Covers commits the hook sees; does not establish enforcement for commits made from another worktree or in the other forms the hook's own header lists as unchecked, nor that a host test really ran." · r3: "Covers the list, the trailer, its `no` form and the comment-only exemption for commits the hook sees; does not establish that every commit is seen (the hook's header lists checkouts and spellings it misses)." · r3: "Covers the regex on all five files and `floor`'s refusal of the two; does not establish that `floor` lets the other three through (another of its rules could apply)."

`devcontainer-config/cc-isolated.sh:216-222` lists both: `echo "cc-exit-scan.sh"`, `echo "cc-gitdir.sh"`. `scripts/lib/dev-cycle-read.sh:1064` ends `|^devcontainer-config/cc-(exit-scan|gitdir)\.sh$'`, and `floor` has `elif [[ "$lp" =~ $GATE_CODE ]]; then FLOOR_WHY=gate` (`:1096`; excerpt is one branch, floor() read whole). Run M: `floor cc-gitdir rc=0 why=gate`, `floor cc-exit-scan rc=0 why=gate`. The hook, run M, for each file: a code change exits 2 (BLOCKED), the same with `Host-tool-tested: no — y; z` exits 0, a comment-only change exits 0.

**Evidence:** `devcontainer-config/cc-isolated.sh:216-222`, `scripts/lib/dev-cycle-read.sh:1052-1111`, `hooks/live-verify-gate.sh:84-250`, `/tmp/claude-1000/s/673972873223/scratchpad/2026-12-22-override-log-silent-skips/r1/misc.log`



---

## Claim 2: Row 95: section 7c sources both from the image, so a change reaches the cycle and the host launcher only by a release install; they joined `GATE_CODE` at 6977b1a4; the other three host tools are not gate code; Q-487 [1]; row 71

**Location:** `docs/decisions/log.md:118`
**Type:** Architectural / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the source path, the staging in install.sh, the merge diff and the regex; the installer and image build were read, not run, and nothing here says what other floor rules apply to the other three tools.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "Covers the source chain and install.sh's two copies; does not cover a digest run by hand from a checkout, which reads that checkout's copies." · r2: "Covers the merge, the first-parent comparison, the owner's answer and the row number being unique; does not cover the judgment that row 71 reads as if a host test were the whole cost." · r3: "Covers the installed cycle and the installed launcher; does not establish behavior when `scripts/dev-cycle.sh` is run by hand from a checkout, where it sources that checkout's copies." · r3: "Covers the merge, its first parent, row 71 and the Q-487 answer; does not judge the row's opinion that row 71 alone reads as if a host test were the whole cost."

`scripts/lib/git-exec-state.sh:20` runs `source "$GES_SCAN"`, and `devcontainer-config/cc-exit-scan.sh:12` sources `cc-gitdir.sh`. `devcontainer-config/install.sh:512` extracts both into `claude-home/devcontainer-config`, and its `PAYLOAD` (`:121`) names both for the host. The diff of 6977b1a4 against its first parent replaces a `GATE_CODE` without the two names by one with them. Run M: cc-push, cc-verify and cc-first-open print `no` against the regex. Q-487 reads `Q-487: [1]` (`docs/working/questions-archive.md:16313`).

**Evidence:** `scripts/lib/git-exec-state.sh:11-21`, `devcontainer-config/install.sh:121`, `devcontainer-config/install.sh:511-512`, `docs/decisions/log.md:94`, `docs/working/questions-archive.md:16311-16313`, `/tmp/claude-1000/s/673972873223/scratchpad/2026-12-22-override-log-silent-skips/r1/misc.log`



---

## Claim 3: FP-214, the entry the guard-taint unit drafted

**Location:** `docs/failure-patterns.md:356`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers identity with the draft, a unique number and known vocabulary; the live run behind the symptom was read in its research doc, not repeated.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "Covers identity with the draft, the number, the vocabulary and the ref; does not re-verify the guard defect itself, which an earlier unit established." · r3: "Covers the text against the draft, the number and the vocabulary; does not re-verify the guard bug itself."

A `diff` of the drafted line (`docs/working/research-2026-12-15-guard-taint-check-fail-closed.md:51`) and the entry is empty. No `FP-` number occurs twice, and main has no FP-214 or FP-215. `fail-open` and `fail-closed` are in the category tables. The source doc records the base guard as `bash-hard rc=1 ... PermissionError` (`:15`) and says "the base guard exited 1 on every call and the bare-host write ran under `bypassPermissions`" (`:29`).

**Evidence:** `docs/failure-patterns.md:356`, `docs/working/research-2026-12-15-guard-taint-check-fail-closed.md:15-51`



---

## Claim 4: FP-215: splitlines cut a row at U+2028, form feed or lone carriage return, and a `|---` skip matched anywhere, so the rest went unread with exit 0

**Location:** `docs/failure-patterns.md:357`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the old script on the three named separators; "anywhere" holds below the table header only (above it the old script refused).
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "Covers the two mechanisms combined, below the table header; does not say that a cut tail which does not start `|---` made the old script refuse, or that it refused a `|---` line above the header." · r3: "Covers the three separators with a tail starting `|---`; does not say that any tail was lost (a tail of another kind was refused or read as a row)."

The old script had `lines = fh.read().splitlines()` and `elif line.strip() and not line.startswith("|---"):` (the removed lines of the branch diff, in read_rows). Run T-old: cases 7 to 9 print the row cut (`last row: L23 nopath | 2026-02-01 | `m` | a claim`) and case 11 exits 0 with `8 of 12 rows`. `delimiter-handling` and `fail-closed` are existing categories.

**Evidence:** `docs/failure-patterns.md:357`, `scripts/override-log-prefilter.py:129-157`, `/tmp/claude-1000/s/673972873223/scratchpad/2026-12-22-override-log-silent-skips/r1/a30tests-old.log`



---

## Claim 5: Override-log row: a30c6f42's "any other non-blank line ... refuses" is true only below the header, and a row lost its end only when the tail started `|---`

**Location:** `docs/reviews/override-log.md:1179`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers what the row says about the message; the message itself is already accepted there and is not raised again.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "Covers both corrections and both references; does not re-raise the commit message itself, which this row accepts." · r3: "Covers both corrections and the statement that the script's header and the next fix commit give the rule; the underlying message claim is accepted by this row and not raised again."

Run P at a30c6f42: a non-table line above the header that hides a row gives `exit 0 ... 0 of 1 rows`. In the old script a tail that is prose refuses ("is not a dated table row") and a dated tail prints as its own row, so only a `|---` tail was lost. The row parses: the HEAD script reads the branch's log with exit 0, `356 of 1100 rows`.

**Evidence:** `docs/reviews/override-log.md:1179`, `/tmp/claude-1000/s/673972873223/scratchpad/2026-12-22-override-log-silent-skips/r1/probe/p.log`



---

## Claim 6: "What exists": what the old reader did, the only caller, `diff_facts`, and the log's figures (492,567 bytes, 1,099 rows, no separators, one `|---` line after `## Entries`)

**Location:** `docs/working/research-2026-12-22-override-log-silent-skips.md:8-11`
**Type:** Behavioral / Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the log at cd7435d0; the branch tip's log is one row longer (493,075 bytes, 1,100 rows). "Wherever it stood" holds for lines below the header.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "Covers lines after the table header, the subject of the sentence before it ("takes each later line as a row"); does not hold above the header, where the old script refused a `|---` line." · r2: "Covers tracked files outside docs/ and runs/; does not cover hand runs by review loops." · r2: "Covers the split and the rubric row; does not re-test the diff side." · r2: "Covers the log at cd7435d0 (main); the branch's own log has one more row (1,100 rows, 493,075 bytes)." · r3: "Covers the old reader's splitting and its skip below the header; a `|---` line above the header was refused, not skipped, which the sentence's "each later line as a row" context implies but "wherever it stood" does not say." · r3: "Covers scripts, hooks, skills, workflows and guides; does not cover a person running the script by hand." · r3: "Covers the log at cd7435d0; the branch's own new row makes it 493,075 bytes and 1,100 rows at HEAD."

Run R: `492567 log.md`, `CR 0`, every other separator 0, `|---` lines at 27 and 79 with `## Entries` at 69 and the header at 78, 1099 rows. Python text mode is what the old `open(log_path, encoding="utf-8")` used. The only non-test reference to the script is `skills/code-review/SKILL.md:175` (run M). `diff_facts` has `for line in diff_text.split("\n"):` (the function was read whole).

**Evidence:** `scripts/override-log-prefilter.py:80-108`, `skills/code-review/SKILL.md:175`, `/tmp/claude-1000/s/673972873223/scratchpad/2026-12-22-override-log-silent-skips/r1/misc.log`



---

## Claim 7: Invariants, prior art and gotchas (exit 2 with empty stdout; the grep line; the gap that splitting on newline alone would open; the trailing `\r`)

**Location:** `docs/working/research-2026-12-22-override-log-silent-skips.md:15-28`
**Type:** Invariant / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers PrefilterError and bad-argument exits; a crash exits 1 with a traceback, and the suite's `refuses` helper tests that stderr contains the prefix, not that a line starts with it.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "Covers the refusal paths in `main()`; does not cover a crash (exit 1), which the caller treats the same way." · r2: "Covers all twelve line ends tried on those lines; does not establish that pipeless text between the heading and the header is reported (it is passed over at exit 0)." · r2: "Covers rows; does not cover `\r\r\n` on the `## Entries` line, where the extra `\r` makes the script refuse." · r3: "Covers `PrefilterError` and bad arguments (where argparse's usage text precedes that line on stderr); does not cover a crash, which exits 1." · r3: "Covers the separator line, the header line and the lines between; does not establish that pipe-free text there is reported (see claim 20)."

`main` prints `override-log-prefilter: {exc}` to stderr and returns 2 before any stdout (`paraphrased — no quote available because the two exits sit apart in main()`). The doc's grep on main's file hits only FP-059 ("thousands-separators"), so "No entry named `splitlines`" holds. Run P: at a30c6f42 a row behind any of the nine separators on a line above the header exits 0 unread, and on the header line it is printed but uncounted; at HEAD both refuse, as does the `|---` line holding more.

**Evidence:** `scripts/override-log-prefilter.py:129-157`, `scripts/override-log-prefilter.py:182-235`, `test/scripts/override-log-prefilter.bats:131-137`, `/tmp/claude-1000/s/673972873223/scratchpad/2026-12-22-override-log-silent-skips/r1/probe/p.log`



---

## Claim 8: CR LF options table: A reads CR LF as LF, as the old script did, with `sed -n` numbers; C refuses with "no '## Entries' heading"; D guards against nothing

**Location:** `docs/working/research-2026-12-22-override-log-silent-skips.md:30-43`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers LF, CR LF and LF/CR LF mixtures; a log that mixes in lone `\r` line ends is Claim 14b, not cleared here.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "Covers what each option does; does not judge the choice among them." · r3: "Covers what each option does to a CR LF, mixed or lone-`\r` log; does not judge the choice."

The real log converted to CR LF and the LF log give the same rows (`1059203901 182008` for both `cksum`s after the summary line). Option C, made by removing the `replace`, exits 2 with `no '## Entries' heading`. The mixed log in run P prints its CR LF row at old and new.

**Evidence:** `scripts/override-log-prefilter.py:131-133`, `/tmp/claude-1000/s/673972873223/scratchpad/2026-12-22-override-log-silent-skips/r1/misc.log`, `/tmp/claude-1000/s/673972873223/scratchpad/2026-12-22-override-log-silent-skips/r1/probe/p.log`



---

## Claim 9a: "A header with no `|---|` line under it: refuse. The old script printed whatever line stood there as the separator, unlabelled"

**Location:** `docs/working/research-2026-12-22-override-log-silent-skips.md:47`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers a dated row or nothing under the header; when it was a dated row the old script also read it as a row.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "Covers the line after the header, a missing one at end of file included; does not say that the old script also kept that line as a row, so it was not lost." · r3: "Covers a dated row in the separator's place; that row was also printed again with its label."

The old code set `header = (line, lines[i + 1] if i + 1 < len(lines) else "")` and `main` prints `header[1]`. Run P, "header no rule": old exit 0, HEAD exit 2, `:8 is not the |---| line under the table header`.

**Evidence:** `scripts/override-log-prefilter.py:142-147`, `/tmp/claude-1000/s/673972873223/scratchpad/2026-12-22-override-log-silent-skips/r1/probe/p.log`



---

## Claim 9b: "A row holding an in-row separator: print it whole, not refuse. It is one line of the file and dated, so it is readable."

**Location:** `docs/working/research-2026-12-22-override-log-silent-skips.md:48`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers a line that holds one entry; it is not true of a line that holds two dated entries.
**Replicate verdicts:** r1=Mostly accurate · r2=— · r3=— · single-replicate detection
**Replicate annotations:** none

True for one entry with a separator inside it (bats cases 7 to 9 pass at HEAD). If the text after the separator is a second dated entry, the line is judged as the first entry and can be dropped, not printed (Claim 14b). Precise version: "a line holding one entry is printed whole when a rule matches it; a second dated entry on the line is not judged as an entry".

**Evidence:** `scripts/override-log-prefilter.py:150-154`, `scripts/override-log-prefilter.py:160-179`, `/tmp/claude-1000/s/673972873223/scratchpad/2026-12-22-override-log-silent-skips/r1/probe/p.log`



---

## Claim 10a: "Cases 7 to 11 failed and the rest passed ... To repeat: `git show cd7435d0:scripts/override-log-prefilter.py`, copied over the script in a scratch clone of this branch"

**Location:** `docs/working/research-2026-12-22-override-log-silent-skips.md:52-62`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the recorded result and the repeat recipe; the per-case details in the table (cut row tagged `nopath`, `L25` for line 24, `8 of 12 rows` at exit 0) all reproduce.
**Replicate verdicts:** r1=Verified · r2=Mostly accurate · r3=Mostly accurate
**Replicate annotations:** r1: "Covers the suite as a30c6f42 holds it (12 cases) against cd7435d0's script; not the suite at the tip (Claim 10b)." · r3: "Covers which cases fail on the old script, at both test-file versions; the table's exit codes, `L25` for line 24 and `8 of 12 rows` all reproduce."
**Legibility-target:** for-author

True of the suite as it stood at a30c6f42 (12 cases): with the old script, 7 to 11 fail and the rest pass (E6). The recipe says "this branch", and at HEAD (13 cases) it gives failures in 6 to 12 (E2). Pass 1 reworded a message that case 6 pins and added case 12. Both extra failures are wording only, because the old script refused there too: `d.md:2 is a row above the table header`, where the case wants `"d.md:2 may hold a row above the table header"` (`test/scripts/override-log-prefilter.bats:160`). The section also does not mention that case 12's defect is a30c6f42's, on which it fails with `exit 0, want 2` (E3).

Precise version: name a30c6f42 as the commit to clone at, or say that at HEAD cases 6 and 12 also fail, on the message text.

**Evidence:** `docs/working/research-2026-12-22-override-log-silent-skips.md:52-62`, `test/scripts/override-log-prefilter.bats:160`, `S/bats-cd7435d0.log` (E2), `S/bats-a30c6f42.log` (E3), `S/run2.log` (E6)



---

## Claim 10b: "To repeat: `git show cd7435d0:scripts/override-log-prefilter.py`, copied over the script in a scratch clone of this branch"

**Location:** `docs/working/research-2026-12-22-override-log-silent-skips.md:62`
**Type:** Behavioral
**Verdict:** Stale
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers the documented reproduction at the branch tip; the history it illustrates is right (Claim 10a).
**Replicate verdicts:** r1=Stale · r2=Mostly accurate · r3=Mostly accurate
**Replicate annotations:** r2: "Covers the recorded result and the repeat recipe; the per-case details in the table (cut row tagged `nopath`, `L25` for line 24, `8 of 12 rows` at exit 0) all reproduce." · r3: "Covers which cases fail on the old script, at both test-file versions; the table's exit codes, `L25` for line 24 and `8 of 12 rows` all reproduce."

Done at 78a24e95 the steps do not give "Cases 7 to 11 failed and the rest passed". f1d02740 added a case and reworded a message, so seven of 13 fail: 6, 7, 8, 9, 10, 11 and 12. Case 6 fails on wording only (`d.md:2 is a row above the table header`, where the test now wants `may hold a row above`). Case 12, the new one, stops on cd7435d0 at its first check for the message alone, since that script did refuse the line above the header; on a30c6f42 it fails by exit 0. The doc does not mention case 12's run. The steps are right with "a clone at a30c6f42".

**Evidence:** `test/scripts/override-log-prefilter.bats:160`, `test/scripts/override-log-prefilter.bats:203-213`, `/tmp/claude-1000/s/673972873223/scratchpad/2026-12-22-override-log-silent-skips/r1/head-old.log`, `/tmp/claude-1000/s/673972873223/scratchpad/2026-12-22-override-log-silent-skips/r1/head-mid.log`



---

## Claim 11: Real-log output: five merges, identical old and new, exit 0, stderr empty, 547, 391, 109, 184 and 91 of 1099 rows; the real log does not make the new script refuse

**Location:** `docs/working/research-2026-12-22-override-log-silent-skips.md:66-76`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers these five ranges on the log at cd7435d0 with the tip's script, plus this branch's own range on its own log; not other ranges.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "Covers the five ranges on cd7435d0's log for the scripts at cd7435d0, a30c6f42 and 78a24e95; does not establish identity on logs with odd separators, where the outputs differ by design." · r3: "Covers old against the HEAD script (and against a30c6f42's) on the five merges and that log; does not cover other ranges."

Run R: each pair exits 0 with 0 bytes of stderr and `cmp` says identical; the summary lines carry the doc's five counts. The branch names match the merge subjects.

**Evidence:** `/tmp/claude-1000/s/673972873223/scratchpad/2026-12-22-override-log-silent-skips/r1/real/6977b1a4.new` and its nine siblings



---

## Claim 12: "The two records": what was checked for row 95, FP-214 as drafted, FP-215 and why it earns an entry

**Location:** `docs/working/research-2026-12-22-override-log-silent-skips.md:80-81`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the statements against Claims 1 to 4 and the 2026-12-15 rubric; "earns" is a judgment and is not checked.
**Replicate verdicts:** r1=Verified · r2=— · r3=Verified
**Replicate annotations:** r3: "Covers the references and the two absences; claims 1 to 4 carry the code checks."

The brief's criterion 6 says "a gate merge entry, a release and a host test", wider than the hook, whose message offers `Host-tool-tested: no — <reason>; <what will run it>`. The 2026-12-15 rubric's R6 is "The diff was split with `str.splitlines()`" (`:22`) and its A1 is the log side (`:30`).

**Evidence:** `docs/working/briefs/2026-12-22-override-log-silent-skips.md:21`, `hooks/live-verify-gate.sh:242`, `docs/reviews/code-review-rubric-2026-12-15-feat-override-log-prefilter.md:22-30`



---

## Claim 13: Verification and "For the dev cycle": the probe exits 3; the roadmap items; the A1 row's trigger is met; today's image predates the pre-filter; the Q-495 release would carry the old copy

**Location:** `docs/working/research-2026-12-22-override-log-silent-skips.md:85-91`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the records and this container; the running image is judged from the installed files and Q-495's commit, and the pending release was not built.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "Covers this container today; says nothing about another host." · r2: "Covers the records and the image today; does not predict which commit the owner's install will be built from." · r3: "Covers this sandbox; does not cover hosts that have a confinement primitive." · r3: "Covers the state on 2026-12-22 before any install; does not establish which release ships first."

The probe exited 3 with the quoted first line; the hermeticity lint reports no unstubbed spawns. Both Now items are at `docs/roadmap.md:53-54`. The A1 row ends "revisit when that unit is dispatched" (`docs/reviews/override-log.md:1161`). The image commit Q-495 names, 554c19a7, holds only the pre-filter's brief, not the script, and no installed script or code-review skill names it. 20ad388c, which added the script, is an ancestor of the pending release commit 9354af78.

**Evidence:** `docs/roadmap.md:53-54`, `docs/reviews/override-log.md:1161`, `docs/working/questions.md:38-58`, `/tmp/claude-1000/s/673972873223/scratchpad/2026-12-22-override-log-silent-skips/r1/real/probe.log`, `/tmp/claude-1000/s/673972873223/scratchpad/2026-12-22-override-log-silent-skips/r1/misc.log`



---

## Claim 14a: Script header, exit-2 list: "no `## Entries` heading or no `| Date |` header below it, a `|` between the two, no |---| line right under the header, any later non-blank line that is not a dated row"

**Location:** `scripts/override-log-prefilter.py:25-29`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers each listed exit for all nine non-LF separators at the heading, above the table, on the header line, on the `|---` line and after the rows; does not establish that each entry is judged (Claim 14b).
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "Covers every listed cause; "blank" includes a line of only whitespace or separator characters, and a header with a digit in a cell is refused under the "`|` between" cause." · r3: "Covers each listed cause and that no other exit-2 path exists; a `| Date |` line holding a character other than letters, spaces and `|` (such as `PR-ref`) also refuses, reported as "may hold a row above the table header"."

Run P: every such placement exits 2 at HEAD, as do a second heading, a second table, a row with a leading blank, `\r\r\n` or lone-`\r` line ends throughout, and a header on the last line. Whitespace-only lines are skipped and the row after them is read; a log with no final newline is read to its end.

**Evidence:** `scripts/override-log-prefilter.py:129-157`, `/tmp/claude-1000/s/673972873223/scratchpad/2026-12-22-override-log-silent-skips/r1/probe/p.log`



---

## Claim 14b: "Unread entries are never "no rows""

**Location:** `scripts/override-log-prefilter.py:29-30`
**Type:** Invariant
**Verdict:** Incorrect
**Confidence:** Medium
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers entries joined to another line by a separator other than LF, and entries above the first `## Entries`; does not dispute that such text is searched for paths, names and commits when it sits on a dated line.
**Replicate verdicts:** r1=Incorrect · r2=Verified · r3=Mostly accurate
**Replicate annotations:** r2: "Covers rows from the `## Entries` heading on, whatever separator stands in or beside them; does not cover a dated row above that heading, or text without a `|` between the heading and the table header, both passed over at exit 0." · r3: "Covers every log whose table sits under its first line reading exactly `## Entries`, where the claim holds for every line holding a `|`; does not hold for rows above that line or for pipe-free text above the table."

A second dated entry that follows a dated row on one line, behind \v, \f, \x1c, \x1d, \x1e, U+0085, U+2028, U+2029 or a lone `\r`, is never judged as an entry, and the run can say "no rows" with exit 0. Log line used, range branch `feat/x`:

```
| 2026-01-01 | `a` | `elsewhere/y.sh` | x | y | r |<sep>| 2026-02-02 | `feat/x` | MARK `elsewhere/z.sh` | x | y | r |
```

Old script (cd7435d0): `exit 0 MARK printed | : 1 of 2 rows`. HEAD and a30c6f42: `exit 0 MARK ABSENT | : 0 of 1 rows`, for all nine separators. So this is a regression from the old script. The cause: `ROW_RE.match(line)` (`scripts/override-log-prefilter.py:151`) checks only the start of the line, and `cells[2].strip().strip("`") == branch` in `row_tags` reads only the first entry's PR ref. `nopath` fails the same way: a second entry with no path, behind a first with one, was printed by the old script and is dropped now. The path, subsystem, mention, ident and commit rules still see the whole line, so only an entry reached by `branch` or `nopath` alone is lost.

Two more shapes exit 0 with an entry unread: an entry behind a separator on a first `## Entries` line when a clean `## Entries` line follows (old refused; HEAD does not), and an entry above `## Entries` (old and HEAD alike, outside the table).

The real log has none of these shapes. Confidence is medium for the reading only: if "entry" means "line of the log", the sentence holds. The behaviour was run. Either refuse a row line that holds a second dated cell start behind such a separator, or say that one line is judged as one entry.

**Evidence:** `scripts/override-log-prefilter.py:136-154`, `scripts/override-log-prefilter.py:160-179`, `/tmp/claude-1000/s/673972873223/scratchpad/2026-12-22-override-log-silent-skips/r1/probe/p.log`



---

## Claim 14c: "Only LF or CR LF ends a line of the log, so L<line> is the number `sed -n` counts"

**Location:** `scripts/override-log-prefilter.py:30-31`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers line numbering; for a CR LF log the printed row drops its `\r`, so "verbatim" is exact up to the line end.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "Covers every row the script accepts; does not cover line numbers earlier reviews took from the old script." · r3: "Covers all 13 separators, `\r\r\n`, mixed line ends, whitespace-only lines and a missing final newline; a log with lone `\r` line ends refuses."

`fh.read().replace("\r\n", "\n").split("\n")` with `newline=""` (`scripts/override-log-prefilter.py:132-133`) splits at each LF, as sed does, and never removes one. Bats case 10 compares the number with `sed -n` and passes at HEAD.

**Evidence:** `scripts/override-log-prefilter.py:131-133`, `test/scripts/override-log-prefilter.bats:181-189`, `/tmp/claude-1000/s/673972873223/scratchpad/2026-12-22-override-log-silent-skips/r1/head-new.log`



---

## Claim 15: Comments in read_rows and on the regexes ("The table header and the line under it, with nothing else on either"; `newline=""` keeps a lone \r), and the two messages

**Location:** `scripts/override-log-prefilter.py:46-48`, `scripts/override-log-prefilter.py:131`, `scripts/override-log-prefilter.py:148-153`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers separators, dates and paths on those lines; HEADER_RE also accepts extra cells of letters and spaces, which are printed with the header.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "Covers any character outside letters, spaces and `|` on the header and outside `|`, `-`, `:` and space on the line under it; does not establish that the cells are the log's real column names (`| Date | SECRET words |` is accepted, and printed)." · r2: "Covers the two comments and two messages; the first message also fires for a row on the header line itself and for an unusual header, which "may" allows for." · r3: "Covers rejection of a row, digit, backtick or separator on either line, and the line number each message gives; extra words of letters only on the header line pass, but that line is printed."

`HEADER_RE = re.compile(r"\| Date \|[A-Za-z |]*")` and `RULE_RE = re.compile(r"\|---[-|: ]*")` are used with `fullmatch`, so any digit, backtick or separator refuses. The messages name the right line in run P (`:5`, `:7` and `:8`); "may hold a row" is right for a `|` in prose too. With the header on the last line, the message names the line after it.

**Evidence:** `scripts/override-log-prefilter.py:46-48`, `scripts/override-log-prefilter.py:129-157`, `/tmp/claude-1000/s/673972873223/scratchpad/2026-12-22-override-log-silent-skips/r1/probe/p.log`



---

## Claim 16: "through its pre-filter script, or in full when the script fails or the scope is not a git range"

**Location:** `skills/code-review/SKILL.md:73-74`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers agreement with Step 3.5; its third trigger, a first output line that is not the summary, is read here as "fails".
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "Covers agreement with Step 3.5, where "fails" stands for three cases (non-zero exit, no summary line, no installed copy); does not establish that a reviewing agent follows it." · r3: "Covers agreement with Step 3.5, reading "fails" to include a missing copy and output without the summary line; does not establish that agents follow it."

Step 3.5 says to read the log in full "when the scope is not a git range (`--files`, `--staged`, `--pr`), or when the script exits non-zero or its first output line is not its `# override-log-prefilter:` summary" (`skills/code-review/SKILL.md:175`).

**Evidence:** `skills/code-review/SKILL.md:73-77`, `skills/code-review/SKILL.md:173-190`



---

## Claim 17: Bats comments and case names, and that each new case fails on the older script and passes at HEAD

**Location:** `test/scripts/override-log-prefilter.bats:165-224`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers cases 7 to 11 against cd7435d0 and case 12 against a30c6f42; case 13 (CR LF) passes on both by design, and no case holds two entries on one line.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "Covers all seven new cases, passing at HEAD and failing before their fix, except the CR LF case, which pins kept behaviour; the suite itself tries only \f, a lone \r and U+2028 (E5 tried the rest)." · r3: "Covers that each case passes at HEAD and tests what its name says, and that each but the CR LF case fails on the script it was written against; the above-the-header half of case 12 fails on cd7435d0 by message text only."

Run T: HEAD passes 13 of 13. On cd7435d0's script 7 to 11 fail by behaviour; on a30c6f42's, case 12 fails with `exit 0, want 2`. The comment "the row prints whole, its tail included" is what `[ "${lines[-1]}" = "L23 path $row" ]` asserts (`:174`).

**Evidence:** `test/scripts/override-log-prefilter.bats:165-224`, `/tmp/claude-1000/s/673972873223/scratchpad/2026-12-22-override-log-silent-skips/r1/head-new.log, head-old.log, head-mid.log, a30tests-old.log, a30-own.log`



---

## Claim 18: a30c6f42: five of six new cases fail on the old script, the CR LF case pins old behaviour, output unchanged on five merged ranges, the old script printed the first row in the separator's place

**Location:** commit a30c6f42 (about `scripts/override-log-prefilter.py:148`)
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the message's claims other than the two the override-log row already accepts.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "Covers these sentences; the message's two overbroad sentences already have an accepted override-log row and are not verdicted again." · r3: "Covers every checkable statement except the a30c6f42 one already accepted in the override log (claim 7) and claim 26a."

Claims 9a, 10a and 11 hold the runs. a30c6f42's script passes its own 12 cases.

**Evidence:** `/tmp/claude-1000/s/673972873223/scratchpad/2026-12-22-override-log-silent-skips/r1/a30-own.log`, `/tmp/claude-1000/s/673972873223/scratchpad/2026-12-22-override-log-silent-skips/r1/a30tests-old.log`



---

## Claim 19: f1d02740: "splitting on newline only let a row behind a form feed, a lone carriage return or U+2028 on a line above the table header go unread with exit 0; the old splitlines() read it"

**Location:** commit f1d02740 (about `scripts/override-log-prefilter.py:148`)
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers how the old script treated such a row; the first half (unread at exit 0 on a30c6f42) and the fix the message describes are right.
**Replicate verdicts:** r1=Verified · r2=Mostly accurate · r3=Mostly accurate
**Replicate annotations:** r1: ""Read it" means the old script saw the row as a line of its own and refused; it did not print it." · r3: "Covers what a30c6f42 and cd7435d0 do with that row; the first half is exact."
**Legibility-target:** for-author

The old script saw the row but did not read it as one. It refused with exit 2: `q.md:3 is a row above the table header` (E6; the same in E2, case 12). Only a row on the header line itself was read as a row. The point of the sentence, that the gap was new with a30c6f42, holds.

Precise version: "the old splitlines() saw it and refused", as the pass 1 rubric's R1 puts it: "the old script refused it".

**Evidence:** commit f1d02740, `docs/reviews/code-review-rubric-2026-12-22-fix-override-log-silent-skips.md`, `S/run2.log` (E6), `S/bats-cd7435d0.log` (E2)



---

## Claim 20: c5fc0674, 9669ba52 and 78a24e95: what each says it records

**Location:** commits c5fc0674, 9669ba52, 78a24e95 (about `scripts/override-log-prefilter.py:148`)
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the messages against the files they change; the pass 1 report's own verdicts were not re-checked.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "Covers what the messages say each commit holds; does not re-verdict the pass 1 report's own claims." · r3: "Covers every checkable statement except the a30c6f42 one already accepted in the override log (claim 7) and claim 26a."

Row 95, FP-214 and FP-215 are as c5fc0674 says (Claims 1 to 4), and its note on the trailer matches the hook. 9669ba52 is the overview clause (Claim 16). 78a24e95 adds a rubric with one red, R1, marked `Fixed: f1d02740`.

**Evidence:** `docs/decisions/log.md:118`, `docs/reviews/code-review-rubric-2026-12-22-fix-override-log-silent-skips.md:14`



---

## Claim 21: "Known gap (final pass 2026-12-15, rubric A1): any line after the header that starts `|---` is skipped as a separator, and the log is split with `splitlines()`, so such a line ... is not read while the run exits 0"

**Location:** `docs/working/research-2026-12-14-override-log-prefilter.md:65`
**Type:** Staleness
**Verdict:** Stale
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the present-tense gap statements at :65 and :97 of the design doc that the script's header cites; the dated history at :118 and :128 ("Until that unit lands") records its day and is not verdicted.
**Replicate verdicts:** r1=— · r2=Stale · r3=— · single-replicate detection
**Replicate annotations:** none
**Legibility-target:** for-author

This branch closed the gap and did not touch the doc. The script now has `lines = fh.read().replace("\r\n", "\n").split("\n")` (`scripts/override-log-prefilter.py:133`) and refuses any later `|---` line (E4, case 11). But `:65` still says such a line "is skipped as a separator", and `:97` still says "(except a line starting `|---` after the header: the known gap above, rubric A1 of 2026-12-15)". The script's header sends readers there: "Design, measurements, recall check: docs/working/research-2026-12-14-override-log-prefilter.md." (`:5-6`).

Precise version: the 2026-12-22 unit closed the gap; any `|---` line other than the one under the header refuses.

**Evidence:** `docs/working/research-2026-12-14-override-log-prefilter.md:65`, `docs/working/research-2026-12-14-override-log-prefilter.md:97`, `scripts/override-log-prefilter.py:129-157`, `S/bats-78a24e95.log` (E4)



---

## Claims Requiring Attention

### Incorrect
- **Claim 14b** (`scripts/override-log-prefilter.py:29-30`): "Unread entries are never "no rows""

### Stale
- **Claim 10b** (`docs/working/research-2026-12-22-override-log-silent-skips.md:62`): "To repeat: `git show cd7435d0:scripts/override-log-prefilter.py`, copied over the script in a scratch clone of this branch"
- **Claim 21** (`docs/working/research-2026-12-14-override-log-prefilter.md:65`): "Known gap (final pass 2026-12-15, rubric A1): any line after the header that starts `|---` is skipped as a separator, and the log is split with `splitlines()`, so such a line ... is not read while the run exits 0"

### Mostly Accurate
- **Claim 9b** (`docs/working/research-2026-12-22-override-log-silent-skips.md:48`): "A row holding an in-row separator: print it whole, not refuse. It is one line of the file and dated, so it is readable."
- **Claim 10a** (`docs/working/research-2026-12-22-override-log-silent-skips.md:52-62`): "Cases 7 to 11 failed and the rest passed ... To repeat: `git show cd7435d0:scripts/override-log-prefilter.py`, copied over the script in a scratch clone of this branch"
- **Claim 19** (commit f1d02740 (about `scripts/override-log-prefilter.py:148`)): f1d02740: "splitting on newline only let a row behind a form feed, a lone carriage return or U+2028 on a line above the table header go unread with exit 0; the old splitlines() read it"

### Unverifiable
- None.

## Escalations

None raised by any replicate.

## Verdict stability

25 clusters; 21 where every reporting replicate agreed, 4 where they did not (agreement 84%):

- Claim 10a: r1=Verified · r2=Mostly accurate · r3=Mostly accurate
- Claim 10b: r1=Stale · r2=Mostly accurate · r3=Mostly accurate
- Claim 14b: r1=Incorrect · r2=Verified · r3=Mostly accurate
- Claim 19: r1=Verified · r2=Mostly accurate · r3=Mostly accurate
