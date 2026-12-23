# Code Fact-Check Report

**Repository:** /workspace (claude-workflows), worktree /workspace/.worktrees/wt-2026-12-22-merge-entry-open-points
**Commit:** cbab1902
**Replication:** k=1 (loop pass, decision 031)
**Scope:** `git diff main...HEAD` on feat/merge-entry-open-points (merge-base 782b3b75), docs/reviews left out, plus the commit message
**Checked:** 2026-12-22
**Total claims checked:** 28
**Summary:** 23 verified, 5 mostly accurate, 0 stale, 0 incorrect, 0 unverifiable

No claim matches a logged pattern in `docs/reviews/hallucination-patterns.md`. I read the first entries there, not the whole file.

**Execution records.** FC is `/tmp/claude-1000/s/673972873223/scratchpad/2026-12-22-merge-entry-open-points/fc-p1`. SP is its parent. git is 2.39.5. SK is `skills/dev-cycle/SKILL.md`. RD is `docs/working/research-2026-12-22-merge-entry-open-points.md`. DD is `docs/working/research-2026-12-22-single-live-option-entries.md`.

| Record | Command | cwd | Exit | Time (UTC) | Output |
|---|---|---|---|---|---|
| E1 real tips | `bash ../runs.sh ..` (reads the command from `SP/cmd.txt`; `grep -F` found that text once in the skill) | FC | 0 | 2026-12-23T03:59:44Z | `FC/runs.out` |
| E2 80 merges | `SP/wide.sh` with full hashes, run from main, 782b3b75 and 2deb8ee7 (`FC/w2.sh`) | /workspace | 0 | 04:00Z | `FC/w2.out`; unmodified script in `FC/wide.out` |
| E3 scratch repo | `bash FC/p2.sh FC` over the repo `FC/sr/r` | FC/sr/r | 0 | 04:01Z | `FC/p2.out`; repo kept |
| E4 test on five skill texts | `bats -f "Open points line\|one decision per owner entry\|for a merge refused for files in the main checkout" base/test/scripts/build-loop-orchestrator.bats` | FC/mut (a `git archive` copy) | new 0; old, no `--remerge-diff`, no `--not` 1; no `--full-history` 0 | 04:03:30Z | `FC/logs/bats.txt` |

---

## Claim 1: "on merge entries, the `**Open points:**` line in place of `Why it's yours` (step 7 of `skills/dev-cycle/SKILL.md`)"

**Location:** `docs/audiences/owner.md:54-55`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the line's name, place and step; does not establish that filed entries carry it yet (see Claim 20).

`SK:976-978` says "right after its `**If you say no:**` line, one line `**Open points:** WHAT. ...`, in place of the grammar's `**Why it's yours:**` line" (excerpt ends inside the paragraph, which continues to :1017 — read).

**Evidence:** `skills/dev-cycle/SKILL.md:976-978`

---

## Claim 2: "From the question line, `If you say no`, a merge entry's `Open points` line and the table alone, they can answer with a bare option number."

**Location:** `docs/audiences/owner.md:137-138`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers that the skill gives a bare [3] a stated meaning when a point names it; does not establish that real readers pass this test.

`SK:1007` says "the [3] row says what a bare [3] asks for". Step 10 passes that on: "a bare [3] asks for what its row says" (`SK:1493`).

**Evidence:** `skills/dev-cycle/SKILL.md:1007-1009`, `skills/dev-cycle/SKILL.md:1491-1493`

---

## Claim 3: The replaced F21 row ("... cc-isolated has no Claude Code sandbox (decision-log rows 53 and 88)")

**Location:** `docs/working/plan-build-loop-handoff.md:148`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers byte equality with the source doc's row and that rows 53 and 88 say what is cited; does not re-establish the container's actual reach.

- **Row text:** the two `| F21 |` lines compare equal, one in each file (paraphrased — no quote available because the result is a string comparison).
- **Row 88:** "cc-isolated keeps no Claude Code Bash sandbox" (`docs/decisions/log.md:111`).
- **Row 53:** it records constructs the auto-approve hook's filter does not descend into (`docs/decisions/log.md:76`).

**Evidence:** `docs/working/plan-build-loop-handoff.md:148`, `docs/working/research-2026-12-22-threat-model-checks-refresh.md:188`, `docs/decisions/log.md:76`, `docs/decisions/log.md:111`

---

## Claim 4: "`docs/working/research-2026-12-22-threat-model-checks-refresh.md` replaces checks C2, C3 and C8 and row R2 here; read it first."

**Location:** `docs/working/research-2026-11-20-threat-model-walkthrough-prep.md:7`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the four named parts; does not list everything replaced: the source also replaces the "4-7 | R2" script line, two clauses that repeat R2's bound, and row R8's trigger.

The source's headline statement matches: "checks C2, C3 and C8 in its §4, and row R2 of its §3". It then adds that "Three other places there repeat R2's old bound and go with it" and names "a one-clause change to row R8's trigger" (all `...threat-model-checks-refresh.md:3`). "Read it first" covers that residue.

**Evidence:** `docs/working/research-2026-12-22-threat-model-checks-refresh.md:3`

---

## Claim 5: "Nothing that runs reads the new line: `--approved` reads the heading and the answer, `--check-answer` the answer. The new test case runs `--check-answer` on entries that hold the line."

**Location:** `docs/working/research-2026-12-22-merge-entry-open-points.md:11`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers `scripts/`, `hooks/` and `approval()`; does not establish anything about a model reading the entry.

- `rg -l 'Open points' scripts hooks` found nothing (exit 1) (paraphrased — no quote available because the claim covers absence of code).
- `approval()` takes `check_answer`'s word and then compares `[[ "$ANSWER_HEADING" == "$1 · $s" ]]` (`scripts/build-loop.sh:2007`).
- The three specimens each printed `keep Q-120` in E4's passing run, since the test requires that word.

**Evidence:** `scripts/build-loop.sh:1990-2009`, `test/scripts/build-loop-orchestrator.bats:1704-1713`, E4 `FC/logs/bats.txt`

---

## Claim 6: "`test/scripts/build-loop-orchestrator.bats` pins skill phrases; two of them change here."

**Location:** `docs/working/research-2026-12-22-merge-entry-open-points.md:12`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers this file's pins; does not establish that no other suite pins the changed text.

The diff changes exactly two existing pins, at old lines 535 and 1595. On the old skill text both cases fail, each with `missing:` followed by the new phrase (E4).

**Evidence:** `test/scripts/build-loop-orchestrator.bats:535`, `test/scripts/build-loop-orchestrator.bats:1595`, E4 `FC/logs/bats.txt`

---

## Claim 7: "the Q-487 merge (6977b1a4) changed the skill. It touched none of the sentences this unit edits, and the draft's anchors are all still there."

**Location:** `docs/working/research-2026-12-22-merge-entry-open-points.md:13`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers `git diff 6977b1a4^1 6977b1a4` on the skill against this branch's hunks; does not establish the same for changes landing on main after 782b3b75.

- The Q-487 merge's hunks are in step 0 (the release paste, section 7c), the GATE_CODE regex line, and step 9's record text.
- The nearest is the regex, now ending `|^devcontainer-config/cc-(exit-scan|gitdir)\.sh$` (`SK:926`). It is in the same bullet, one line before the first edited sentence ("Its body, ..."), but not in it.
- All four anchor phrases exist in the 782b3b75 text; this branch's edits applied at each (paraphrased — no quote available because this compares hunk positions across two diffs).

**Evidence:** `skills/dev-cycle/SKILL.md:926-932`, `skills/dev-cycle/SKILL.md:1488-1493`, `skills/dev-cycle/SKILL.md:1517`

---

## Claim 8: "Every rule of the draft holds, or its loss is named below." (with the "Departures from the draft" list)

**Location:** `docs/working/research-2026-12-22-merge-entry-open-points.md:18` (list at `:61-66`)
**Type:** Invariant
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers a word-level diff of the draft against the skill paragraph and the four clauses, plus a scratch-repo run; does not judge whether the unlisted differences are desirable.

Every entry in the list is true. The points, forms, REASON order, bans and four clauses all survive. The list is incomplete. The word diff shows these unlisted differences:

1. **A side branch that changed only `docs/working/` or `docs/reviews/` no longer counts.** The draft flagged any later parent of a merge for which "`merge-base --is-ancestor PARENT DEFAULT-BRANCH` exits 1" (`DD:223-224`), with no path filter. The new command filters by path. In E3's repo the draft's parent check names `5a7b2ee docs-only side`. The new command does not list that commit, and lists its merge with no `diff --git` line. This is a small rule loss, and nothing "below" names it.
2. **`DEFAULT-BRANCH` became the literal `refs/heads/main`.** The skill accepts "exactly one plain main or master" (`SK:102`). With the branch named `master`, the command ends `fatal: bad revision 'refs/heads/main'`, exit 128 (E3), so the point would always read "not checked". Other skill lines use the literal too (`SK:903`, `SK:1405`), while `SK:1400` adds "(or master)".
3. **"never one the marker or the branch reports as settled"** (`DD:240`) is now "never one **only** the marker or the branch calls settled" (`SK:1002-1003`). This is a slight change of meaning, or a clarification. The "Wording only" bullet names two rewordings and not this one.
4. **"code no review pass read" is now "commits no review pass read".** Wording only.

Precise version: every rule holds except that a side branch confined to the two excluded directories no longer counts, and the default branch is taken to be `main`.

**Evidence:** `docs/working/research-2026-12-22-single-live-option-entries.md:210-256`, `skills/dev-cycle/SKILL.md:976-1017`, E3 `FC/p2.out`

---

## Claim 9: Option b "Finds what the draft's finds: yes, side branches included"; "b is shorter and never worse on the evidence below"

**Location:** `docs/working/research-2026-12-22-merge-entry-open-points.md:40` and `:44`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers the cases in E2 and E3; does not cover custom merge drivers or renamed-file conflicts.

True for every side branch that changes a path outside the two excluded directories: E3 listed both the merged side commit and one discarded with `-s ours`. Not true for a docs-only side branch (Claim 8, item 1). "Never worse on the evidence below" holds, because that evidence has no such branch. Add "that change a path the command reads" to the "yes".

**Evidence:** E2 `FC/w2.out`, E3 `FC/p2.out`

---

## Claim 10: "`git diff STAMP TIP` ... also counts what a merge of main brought in (78 files on Q-480)"

**Location:** `docs/working/research-2026-12-22-merge-entry-open-points.md:41`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the count of files outside `docs/`; the whole diff is 199 files, so "78" needs the design doc's qualifier "outside `docs/`".

`git diff --name-only STAMP 822bfd9a1f5d`, with paths under `docs/` removed, counts 78 (paraphrased — no quote available because the result is a count). The design doc has the qualifier: "78 files outside `docs/` for Q-480" (`DD:314`).

**Evidence:** `docs/working/research-2026-12-22-single-live-option-entries.md:314`

---

## Claim 11: "The paragraph is 43 lines and 3,566 bytes of that, against the draft's 46 and 3,925."

**Location:** `docs/working/research-2026-12-22-merge-entry-open-points.md:86` (also `:51`)
**Type:** Configuration
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the paragraph and draft sizes; the file totals are Claim 12.

The paragraph is lines 976 to 1017: 42 lines and 3,565 bytes. The stated 43 and 3,566 include the blank line after it. The draft's 46 and 3,925 are right and include no blank line. A like-for-like comparison is 42 and 3,565 against 46 and 3,925 (paraphrased — no quote available because these are counts).

**Evidence:** `skills/dev-cycle/SKILL.md:976-1018`

---

## Claim 12: "gains 45 lines and 3,852 bytes (50 lines added, 5 removed; 124,407 to 128,259 bytes)"

**Location:** `docs/working/research-2026-12-22-merge-entry-open-points.md:86`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers cbab1902 against 782b3b75; does not hold once the text is edited again.

`git diff --numstat` gives `50 5 skills/dev-cycle/SKILL.md`. The byte sizes and their difference match exactly.

**Evidence:** `skills/dev-cycle/SKILL.md:926-1518`

---

## Claim 13: "Each of the seven has a case among the design doc's 26 entries: the rarest are "removes" (Q-462), "not undone by a revert" (Q-467) and "other" (Q-452). Settled points have Q-486."

**Location:** `docs/working/research-2026-12-22-merge-entry-open-points.md:55`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the design doc's own table; does not re-read the 26 entries.

Each of the three labels appears on exactly one row. Q-462 reads "unreviewed, removes" (`DD:47`), Q-467 "unreviewed (document), limit, not undone by a revert" (`DD:51`), and Q-452 "limit, other" (`DD:44`). Q-486 reads "none: Q-484 [2] settled its gap" (`DD:61`).

**Evidence:** `docs/working/research-2026-12-22-single-live-option-entries.md:44`, `:47`, `:51`, `:61`

---

## Claim 14: "`--full-history` stays although removing it changed no output on git 2.39.5: the git manual says the default mode may prune side branches"

**Location:** `docs/working/research-2026-12-22-merge-entry-open-points.md:57`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers this git version and the tested shapes; does not establish that other versions print the same.

- Output was byte-identical with and without the flag on the scratch repo, and by checksum on four real tips.
- A branch that took main's whole tree in the merge also printed the same.
- The manual: "it prunes some side branches if the end result is the same" (`man git-log`, Default mode).
- The new test therefore passes without the flag, so it does not pin it (E4, `nofull`, exit 0).

**Evidence:** E3 `FC/p2.out`, E4 `FC/logs/bats.txt`

---

## Claim 15: "The draft's `--sparse` is gone: with `--full-history` it changed nothing."

**Location:** `docs/working/research-2026-12-22-merge-entry-open-points.md:61`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers the hashes with a `diff --git` line and the raw output; does not cover other git versions.

The set of hashes with a diff did not change: E2 reports 0 differences over 68 tips. The raw output did change: the scratch repo's output differs, as do three of four real tips' checksums. That is what `--sparse` is for: it also lists commits that change nothing under the paths. Precise version: "it changed none of the commits listed with a diff".

**Evidence:** E2 `FC/w2.out`, E3 `FC/p2.out`

---

## Claim 16: The table "The command on real tips" (seven rows, with stamps and line counts)

**Location:** `docs/working/research-2026-12-22-merge-entry-open-points.md:70-80`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers every row's hash, counts and stamp; does not establish that each stamp was truly the last full review pass.

E1 reproduced all seven rows, the "design doc's 42 lines" (27 + 15) included. The first six stamps match the `Commit:` line of the branch's newest rubric at that tip. d6395450 against its first parent prints itself, `1 file changed, 100 deletions(-)`.

**Evidence:** E1 `FC/runs.out`

---

## Claim 17: "Of the 80 newest build-loop merges, 68 have a rubric with a usable stamp. On all 68, the draft's ... and the new one named the same commits; 30 had at least one."

**Location:** `docs/working/research-2026-12-22-merge-entry-open-points.md:82`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers main at 782b3b75, the branch's base; the figure moves with main.

- From 782b3b75 and from 2deb8ee7: `68 tips compared, 30 with an unread commit, 0 differ`.
- From today's main (11493706), the newest 80 have shifted and the count is 28 of 68, still 0 differ.
- The author's unmodified script now also prints one false `DIFF`, on 29eb7c4b: the same commit abbreviated to 8 and to 9 digits.
- The inference that none of the 68 holds an unread side branch follows, because the draft side of the comparison is first-parent only.
- Naming the base commit in the sentence would make it reproducible.

**Evidence:** E2 `FC/w2.out`, `FC/wide.out`

---

## Claim 18: "With the skill of 782b3b75, the new case fails at "no single Open points paragraph", and the two updated cases fail at their changed phrase. With `--remerge-diff` or `--not refs/heads/main` taken out of the command, the new case fails on the hashes."

**Location:** `docs/working/research-2026-12-22-merge-entry-open-points.md:84`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers those three mutations and the unmodified text; other mutations, such as dropping an exclude path, were not run.

All four outcomes reproduced. The old text gives `# no single Open points paragraph` plus two `# missing:` lines. Each command mutation gives `# want side ..., code ..., kept ...; got: ...`.

**Evidence:** E4 `FC/logs/bats.txt`

---

## Claim 19: Gotchas: the FP-184, FP-212 and FP-213 grep; "`--not refs/heads/main` prints nothing for a tip that main already holds"; zsh does not split an unquoted `$x`

**Location:** `docs/working/research-2026-12-22-merge-entry-open-points.md:90-95`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the grep's three hits, git's exclusion rule and zsh's default; does not cover zsh with `SH_WORD_SPLIT` set.

The grep prints exactly FP-184, FP-212 and FP-213 (`docs/failure-patterns.md:326`, `:354`, `:355`). FP-184's symptom reads "no-questions-file-branch-read-as-nothing-open". The other two are standard git and zsh behaviour (paraphrased — no quote available because the claims concern external tools, not repo code).

**Evidence:** `docs/failure-patterns.md:326`, `docs/failure-patterns.md:354-355`

---

## Claim 20: "For the dev cycle": the watch block, "144 of 148 answers were [1] before the line existed", and "The line takes effect at the next image release, since the cycle runs the image's copy of the skill."

**Location:** `docs/working/research-2026-12-22-merge-entry-open-points.md:98-116`
**Type:** Reference / Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the block's grammar, its fidelity to the design doc's falsifier and the installed copy; 144 of 148 is the design doc's figure for its own date, and today's counter reads 149 of 153.

- The block, filed into a copy of `watching.md` as Q-990, passed `bash scripts/questions.sh check`: `✓ questions: structure valid, indexes current` (exit 0, cwd `FC/w`, 04:03Z; that directory is kept, the output line is quoted here).
- `~/.claude/skills` links to the root-owned `/opt/claude-workflows/skills`, whose dev-cycle skill has no "Open points" text yet (paraphrased — no quote available because the claim covers absence of text and a symlink).

**Evidence:** `docs/working/research-2026-12-22-single-live-option-entries.md:210-361`, `FC/w/docs/working/watching.md`

---

## Claim 21: "(rows 680, 683; an enforcement file outside gate code is not one unless a gate line says so)"

**Location:** `skills/dev-cycle/SKILL.md:931-932`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the floor's written rules; my own run of `floor` outside its script ended at the import walk (`why=walk`), so it neither confirms nor refutes the per-file results the design doc recorded.

`floor` refuses by `truthrule`, `GATE_CODE`, the working-file and review-file rules, and an `@`-import walk. `truthrule` tests start files, dot paths, the cycle's own files, settings, constraints and records. None names `hooks/` or `devcontainer-config/` beyond GATE_CODE's `cc-(exit-scan|gitdir)\.sh` (`scripts/lib/dev-cycle-read.sh:1064`).

**Evidence:** `scripts/lib/dev-cycle-read.sh:1064-1110`

---

## Claim 22: "commits no review pass read ([3]), each with its changed lines: every hash followed by a `diff --git` line (under a merge, a file resolved by hand) in the output of `git -C WT ... log --full-history --remerge-diff --shortstat -p ...`"

**Location:** `skills/dev-cycle/SKILL.md:983-989`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers commits after STAMP that change a path outside `docs/reviews/` and `docs/working/`, in a repo whose default branch is `main`; does not establish that STAMP was a full pass, and does not report a side branch confined to the excluded directories (Claim 8).

Scratch-repo results (E3 and the build of its repo):

| Case | Result |
|---|---|
| Merge of main, own side kept: text, binary, modify/delete both ways | one `diff --git` line for each of the four files |
| Merge of main, main's side taken | listed, with the files |
| Clean merge of main, or of a side branch | hash listed with no diff, so not counted |
| Merge of main with an extra file added by hand | listed |
| Side branch merged, or discarded with `-s ours` | its commit is listed |
| Commits main brought in | not listed |
| Records-only commits, empty marker | not listed |

For the kept binary, git prints `diff --git a/bin b/bin` and `remerge CONFLICT (content)`, but `--shortstat` counts no lines for it. "Its changed lines" can therefore be short for a binary: 4 files listed, `2 files changed` in the stat. The "with that path alone" form printed 64d62b3d for the design doc's branch (E1).

**Evidence:** E1 `FC/runs.out`, E3 `FC/p2.out` and repo `FC/sr/r`

---

## Claim 23: The gate-line words: "reads `open` or `stale`, or `unread` for a fault in the file, or counts paths outside `docs/` with no rubric"; "The docs-only `none`"; "an `unread` line naming a failed read, a `--marker` skip"

**Location:** `skills/dev-cycle/SKILL.md:980-981`, `:988`, `:1000-1001`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers every line `rubric_lines` and `marker` can print; the skill relies on step 7's earlier list of failed-read words to tell the two `unread` kinds apart.

- **`open`:** `open $p $id $tier: $st` (`scripts/lib/rubric-check.sh:339`).
- **`stale`:** `$nfix fix(...) commits on $br follow its last change` (`:356`).
- **`none`:** three forms: "changes no path", "changes $code paths outside docs/ and adds or changes no code-review rubric", "changes only docs/, so no rubric is needed" (`:300-302`). The first is no open point, consistently with the skill.
- **`unread`, file fault:** "not a regular file" (`:313`), `line N` (`:340`), "no red or amber table" (`:341`).
- **`unread`, failed read:** "could not be sorted", "read", "parsed", "listed" (`:305`, `:314`, `:316`, `:357`). These match the skill's list `"could not be read", "listed", "sorted", "parsed"` in step 7.
- **`--marker`:** every failure prints `skip $a: WHY`, for example "its marker could not be read". A ready marker's empty body prints only the `ok` line, matching "An empty marker body" (`scripts/build-loop.sh:1384-1430`).
- **`deny`:** the form is `deny BRIEF S PATH: WHY` (`scripts/build-loop.sh:478`), and step 7 files a refused self-merge "quoting `--merge`'s lines", so "its `deny` lines stay with the quoted lines at the end" fits.

**Evidence:** `scripts/lib/rubric-check.sh:300-357`, `scripts/build-loop.sh:478`, `scripts/build-loop.sh:1384-1430`

---

## Claim 24: "a red or amber rubric row closed without a fix (`Acknowledged`, `Deferred`, `Won't-Fix`, `Waived`, `Split`)"

**Location:** `skills/dev-cycle/SKILL.md:992-993`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the current status words; does not cover older words the parser also closes, such as Stands or Noted.

The rubric reference's status table defines `Acknowledged`, `Won't-Fix` / `Deferred`, `Waived` and `Split`.

**Evidence:** `skills/code-review/references/rubric.md:230-233`, `scripts/lib/rubric-check.sh:86-92`

---

## Claim 25: The REASON sources and "when the brief has used its last dispatch ... [3] starts no new pass"

**Location:** `skills/dev-cycle/SKILL.md:1008-1014`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers that each named source exists; does not establish that a cycle picks the right one.

- **Policy:** `--settings` prints "policy self-merge|review set|unset: WHY" (`scripts/build-loop.sh:23-34`).
- **Record line:** "The record's `8.` line gives each by-choice brief's reason" (`SK:1174-1175`).
- **Dispatch cap:** "a re-dispatch under the cap of 4" and "that last dispatch" (`SK:878-879`).
- **`merge-gate-` heading:** defined at `SK:923-926`.

**Evidence:** `skills/dev-cycle/SKILL.md:878-879`, `skills/dev-cycle/SKILL.md:923-926`, `skills/dev-cycle/SKILL.md:1171-1177`, `scripts/build-loop.sh:23-34`

---

## Claim 26: "The four clauses for the "ready, review" bullet and step 10 are as drafted." (the clauses in the skill)

**Location:** `skills/dev-cycle/SKILL.md:929-932`, `:1491-1493`, `:1517` (claim at `docs/working/research-2026-12-22-merge-entry-open-points.md:66`)
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the clause wording against the design doc; the paths clause sits inside the existing parentheses after a semicolon, not in its own pair.

`SK:1491` has "or that is [3] on an entry whose [3] row says what a bare [3] asks for". `SK:1493` has "a bare [3] asks for what its row says". `SK:1517` has "entries marked, with their open points and anything not checked, if any;". All are the draft's words (`DD:258` onward).

**Evidence:** `docs/working/research-2026-12-22-single-live-option-entries.md:258`, `skills/dev-cycle/SKILL.md:929-932`, `skills/dev-cycle/SKILL.md:1491-1493`, `skills/dev-cycle/SKILL.md:1517`

---

## Claim 27: The new test's title and comments

**Location:** `test/scripts/build-loop-orchestrator.bats:1674-1730`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers each comment and title clause against the body; "finds what no pass read" is proven for the fixture's four kinds of commit, not for binary, modify/delete or main's-side resolutions, nor for the "that path alone" form.

- **Order:** `in_order` drops the text up to each match (`t="${t#*"$p"}"`), so it does test order as its comment says.
- **Specimens:** "no real example showed" matches the design doc's note that its three examples do not show those forms.
- **Fixture:** it builds the four things the comment lists, in that order.
- **"Every hash above a "diff --git" line, and no other":** the awk collects those hashes and compares the whole set.
- **Run:** the case passes (E4, exit 0).

**Evidence:** `test/scripts/build-loop-orchestrator.bats:1674-1730`, E4 `FC/logs/bats.txt`

---

## Claim 28: "One git command replaces the draft's three." / "the paragraph keeps every rule of the design doc's draft; departures are listed in docs/working/research-2026-12-22-merge-entry-open-points.md."

**Location:** commit message of `cbab1902` (the same count is at `docs/working/research-2026-12-22-merge-entry-open-points.md:36`)
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the two quoted sentences; the message's other sentences match the diff.

- "Keeps every rule" has the exception in Claim 8, item 1, and the departures list omits it.
- "Three" counts the commit list, the per-commit `show` and the merge `log`. The side-branch check needed two more calls: `log --first-parent --merges --format=%P` and `merge-base --is-ancestor` (`DD:223-224`). The research doc says "three commands and an ancestor check for each side branch", which is closer.

A commit message cannot be corrected without rewriting the commit. Correcting the research doc is enough.

**Evidence:** `docs/working/research-2026-12-22-single-live-option-entries.md:210-226`

---

## Claims Requiring Attention

### Incorrect
None.

### Stale
None.

### Mostly Accurate
- **Claim 8** (`docs/working/research-2026-12-22-merge-entry-open-points.md:18`, `:61-66`): the Departures list omits four differences. Two matter: a merged side branch confined to `docs/working/` or `docs/reviews/` no longer counts, and `refs/heads/main` replaces the draft's DEFAULT-BRANCH (exit 128 in a `master` repo). Add them, plus the added "only" in the settled rule.
- **Claim 9** (`docs/working/research-2026-12-22-merge-entry-open-points.md:40`): qualify "yes, side branches included" the same way.
- **Claim 11** (`docs/working/research-2026-12-22-merge-entry-open-points.md:51`, `:86`): the paragraph is 42 lines and 3,565 bytes; 43 and 3,566 include the blank line, which the draft's figures do not.
- **Claim 15** (`docs/working/research-2026-12-22-merge-entry-open-points.md:61`): `--sparse` changed none of the commits listed with a diff, but it did change the output.
- **Claim 28** (commit message of `cbab1902`): "keeps every rule" has Claim 8's exception; fixing the research doc is enough.

### Unverifiable
None.

## Goal-Alignment Note

- **Success criterion:** "a report in the skill's format that verdicts every checkable claim the diff adds or changes."
- **Answered:** all seven listed checks.
  1. Git command: Claims 16 and 22.
  2. Gate-line words: Claim 23.
  3. Draft rules and Departures list: Claims 8 and 26.
  4. Numbers and flags: Claims 11, 12 and 14 to 18.
  5. F21 row and pointer: Claims 3 and 4.
  6. Test and owner profile: Claims 1, 2 and 27.
  7. Q-487 merge: Claim 7.
- **Out of scope:** whether the unlisted departures are good choices; the 26 entries themselves; the full bats suites (I ran only the three affected cases); plan estimates and design rationale.
- **Escalate:** nothing blocks. The author should decide whether the docs-only side branch and the hard-coded `main` are intended, then list them as departures or change the skill text.
- **Decisions I made:**
  - I rated Claim 8 Mostly accurate, not Incorrect. The one lost rule covers only a merged side branch whose changes all lie in the two directories the draft already excluded for ordinary commits.
  - I grouped agreeing claims (the gotchas, the REASON sources, the "For the dev cycle" section) under one number.
  - One of my commands was refused by the policy-file write guard because it named an instruction file as a sample argument. I reran it without that argument, and nothing was written to such a file.
  - I started no background processes, edited no tracked file and moved no branch in the repository.
