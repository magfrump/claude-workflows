Commit: 0b5479ec

# Code Fact-Check Report

**Repository:** claude-workflows (worktree /workspace/.worktrees/wt-2026-12-07-git-exec-state-c2)
**Scope:** branch feat/git-exec-state-c2, `git diff e9e38cce...0b5479ec` (docs/reviews/ excluded), with the seven claim groups in the review's shared context first; dispatch-4 commit 0b5479ec in focus
**Checked:** 2026-12-09
**Replication:** k=3 (replicate r1)
**Total claims checked:** 14
**Summary:** 12 verified, 2 mostly accurate, 0 stale, 0 incorrect, 0 unverifiable

I read the hallucination-pattern log (`docs/reviews/hallucination-patterns.md`) first. No claim below matches a logged pattern, and nothing here is a fabrication, so no log entry was added.

**Headline (claim 9's residue, executed):** the entry reader reads exactly the shapes its comment defines. But label-shaped owner objections outside that definition still let `--git-exec-baseline` write the baseline. With `- **Answer:** seen` and the current hash already in the entry, each of these extra lines was run end to end through `dev-cycle.sh --git-exec-baseline Q-001` and each printed `baseline written:`:
- `1. **Answer:** [2]` and `1. Answer: drop` (an ordered-list marker is not in the stripped `-*+>_` set)
- `**Answer** [2]`, `**Answer** - drop` and `Answered — drop` (no colon)
- `#### Answer: [2]` (`#` is not stripped)
- `**Owner answer:** [2]` (a word before "answer")
- `**Answer: seen** but revert it: [2]` (the leading-token rule: the text ends at the bold's close)

The same probe shows `**Answer:** seen, but revert it`, `**Answer:** keep — no wait, [2]` and `**Answer:** [1] or [2]` all read keep. That is OPTION_AWK's documented leading-token rule, which is not new.

Execution provenance (cwd `/workspace/.worktrees/wt-2026-12-07-git-exec-state-c2` unless stated). Every probe runs under `timeout` in its own directory under the scratch dir `F=/tmp/claude-1000/s/505321427797/scratchpad/2026-12-07-git-exec-state-c2/fc-r1`. No process of mine was left running.
- E1: `timeout 1500 bats test/scripts/git-exec-state.bats`. Exit 0 at 2026-12-10T04:01:35Z, 12/12 ok. Output: `$F/bats-ges.out`
- E2: `timeout 600 bash diff-answer.sh` (cwd `$F`). Exit 0 at 2026-12-10T04:00:54Z. It runs ANSWER_AWK at 1681d9e4 (`git show 1681d9e4:scripts/lib/dev-cycle-read.sh`) against HEAD's on 9093 generated entries, including id `Q-`: 0 differ. Script: `$F/diff-answer.sh`; output: `$F/diff-answer.out`
- E3: `timeout 120 bash entry-probe.sh shapes.txt` (cwd `$F`). Exit 0 at 2026-12-10T04:01:57Z. It runs HEAD's GES_ENTRY_AWK and GES_SEEN_AWK on 71 extra-line shapes after `- **Answer:** seen`. Script: `$F/entry-probe.sh`; inputs: `$F/shapes.txt`; output: `$F/entry-probe.out`
- E4: `timeout 300 bash e2e-probe.sh $F/e2e-shapes.txt` (cwd `$F`). Exit 0 at 2026-12-10T04:02:35Z. A real repo, entry committed on main, then `dev-cycle.sh --git-exec-baseline Q-001`. Script: `$F/e2e-probe.sh`; output: `$F/e2e-probe.out`
- E5: `git archive 0b5479ec` into `$F/oldlib`, with both libs replaced by their 1681d9e4 copies, then `timeout 900 bats -f 'objection anywhere' test/scripts/git-exec-state.bats`. Exit 1 at 2026-12-10T04:02:55Z (case 7 fails at `obj 'q-001: [2]'`: `baseline written`). Output: `$F/bats-case7-old.out`. Also `entry-probe-old.sh twelve.txt` on the old lib: 11 of the 12 A15 shapes ACCEPT (`**Answered**` declined before too). Output: `$F/entry-old.out`
- E6: `timeout 3000 bats -j 4` on dev-cycle, build-loop-orchestrator, board, questions-counts and build-loop-check. Exit 1 at 2026-12-10T04:03:57Z: 361/362 ok. The one failure was board.bats #200 `a symlink in the git directory refuses the write` (its `packed` case: `ls -lR` of the out dir differed), run while other replicates ran the same suites at -j 4. Output: `$F/bats-readers.out`. Rerun alone: `timeout 600 bats -f '...' test/scripts/board.bats` exit 0 at 2026-12-10T04:04:09Z (`$F/bats-board200.out`). Whole board.bats serially: `timeout 1500 bats test/scripts/board.bats`, exit 0 at 2026-12-10T04:05:58Z, 74/74 ok (`$F/bats-board-serial.out`).
- E7: `git diff --numstat e9e38cce...{1681d9e4,0b5479ec} -- . ':!docs'`, exit 0, 2026-12-10T04:03Z. Output: reproduced inline in claim 2.

---

## Claim 1: "The fix is the rubric's proposal: the entry reader takes the answers-file rule. Every line in the entry that answers or names the ID declines unless it reads `seen`, `[1]` or `keep` ... Both mention scans compare the upper-cased token, so `q-001` is the ID. ... `ANSWER_AWK`'s behaviour is unchanged (its suites pass: ... 362 cases) ... Prose such as "Answer seen to accept" is not a label (letters before the colon) and is read as nothing."

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:37-43`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the rule as the section defines it (an `ID:` line, a bold label, or a `-*+>_`-prefixed `answer`/`answered` label with a colon, plus mentions in any case), ANSWER_AWK's unchanged output, and the prose case. It does not establish that every owner-written objection falls inside that definition (see claims 3 and 9).

The rule as stated is the code's:

```awk
# scripts/lib/git-exec-state.sh:124-128
{ l = $0; sub(/^- /, "", l); k = tolower(l); sub(/^[-*+>_ \t]+/, "", k)
  if (index(l, id ":") == 1) { print "A\t" NR "\t" option(substr(l, length(id) + 2)); next }
  if (tolower(l) ~ /^\*\*answer(:|ed| \()/ || k ~ /^answer(ed)?[^a-z:(]*(\([^)]*\))?[^a-z:]*:/) {
    r = label_text("**" k); print "A\t" NR "\t" (r == "\n" ? "unrecognized" : option(r)); next }
  s = toupper(l); while (match(s, /Q-[0123456789]+/)) { if (substr(s, RSTART, RLENGTH) == id) { print "A\t" NR "\tmentioned"; next } s = substr(s, RSTART + RLENGTH) } }'
```

E3 shows the twelve rubric shapes, `q-001` and `see Q-001` all decline. ANSWER_AWK's output is unchanged on 9093 entries (E2). The suites ran 361/362 under a loaded -j 4 run; the one failure is in board.bats's write path, which this branch does not touch, and it passes alone (E6). The prose case holds: `Answer seen to accept this state.` has no colon, and `answer` followed by `[^a-z:(]*` cannot cross the letters of `seen` to reach a colon (E3/E1 case 7 accept it). "Letters before the colon" is the reason when a colon exists; the bats line has none.

**Legibility-target:** for-orchestrator-synthesis
**Evidence:** `docs/working/research-2026-12-07-git-exec-state-c2.md:37-43`, `scripts/lib/git-exec-state.sh:124-128`, `$F/diff-answer.out`, `$F/entry-probe.out`, `$F/bats-readers.out`

---

## Claim 2: "536 against main at 09aa2e88, 585 ..., 595 ..., 654 after dispatch 3's fix (1681d9e4) and 699 after dispatch 4's"

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:47`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the 654 and 699 figures, counted as added plus deleted lines outside docs/ against merge base e9e38cce. It does not re-derive the 536/585/595 history or the "about 450" upper-part estimate.

E7 output: `1681d9e4 add=593 del=61 sum=654` and `0b5479ec add=629 del=70 sum=699`. The 699 is made up of `93 39 devcontainer-config/cc-exit-scan.sh`, `211 0 scripts/lib/git-exec-state.sh` and `258 0 test/scripts/git-exec-state.bats`, plus 8 smaller files. Both figures count changed lines (adds plus deletes), not adds alone (paraphrased — no quote available because the figures are numstat output, not source).

**Legibility-target:** for-author
**Evidence:** `docs/working/research-2026-12-07-git-exec-state-c2.md:47`, E7

---

## Claim 3: "A line naming the ID inside a fence, in the entry or an answers file, is not read (as `ANSWER_AWK` and `ANSWERS_FILE_AWK`); an objection in a shape that neither names the ID nor starts like an answer label (a bare `no, revert it` line under a `seen` answer) is not read either."

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:129` (Residuals)
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the fence rule and the not-read class as the code defines "starts like an answer label". It does not establish that the residual names every unread objection a reader would call label-shaped. Several such shapes are unread and let the baseline be written (E4).

Both halves hold for the code's own definitions. `fence($0) { next }` (`scripts/lib/git-exec-state.sh:119`) and `fence($0) { if (pend) ...; next }` (`:142`) skip fenced lines, and `no, revert it` ACCEPTs (E3). But the example of a bare prose line suggests the unread class is only prose. Run end to end (E4), these also write the baseline after a `seen` answer: `1. **Answer:** [2]`, `1. Answer: drop`, `**Answer** [2]`, `**Answer** - drop`, `Answered — drop`, `#### Answer: [2]`, `**Owner answer:** [2]`.

```
# $F/e2e-probe.out
[1. **Answer:** [2]] -> baseline written: 0702576...
[**Answer** - drop] -> baseline written: 0702576...
[**Answer:** [2]] -> declined: Q-001's answer at docs/working/questions.md:9 reads drop, ...
```

A plain reader would say `1. **Answer:** [2]` and `**Answer** [2]` "start like an answer label". The code's class needs one of `-*+>_` or blanks before the label and a colon after it. Precise version: name the unread label shapes: an ordered-list or `#` prefix, a label with no colon, a word before "answer", and text after a bold-closed `seen`.

**Legibility-target:** for-orchestrator-synthesis
**Evidence:** `docs/working/research-2026-12-07-git-exec-state-c2.md:129`, `scripts/lib/git-exec-state.sh:119-128`, `$F/e2e-probe.out`, `$F/entry-probe.out`

---

## Claim 4: "LABEL_AWK: label_text(LINE), a bold answer label's text by the rule above (LINE starts at the "**"), or "\n" when it has neither ":**" nor ": ". ANSWER_AWK and lib/git-exec-state.sh's entry reader share it (S3)."

**Location:** `scripts/lib/dev-cycle-read.sh:1185-1187`
**Type:** Behavioral / Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the "\n" sentinel condition, the rule's match to the ANSWER_AWK comment (`:1152-1154`), and the two sharing call sites. It does not establish other awk programs that might define `label_text` (a grep found none).

```awk
# scripts/lib/dev-cycle-read.sh:1190-1198
function label_text(line,   rest, c, d, e, inbold) {
  rest = substr(line, 3)
  if ((c = index(rest, ":**")) > 0 && (c < (d = index(rest, ": ")) || !d)) return substr(rest, c + 3)
  if ((c = index(rest, ": ")) == 0) return "\n"
  ...
```

The first branch returns only when `:**` exists. The second returns "\n" only when `: ` is absent, so "\n" means neither is present. The callers are `scripts/lib/dev-cycle-read.sh:1228` (`if ((rest = label_text(line)) == "\n") next`) and `scripts/lib/git-exec-state.sh:127` (`r = label_text("**" k)`). The function's text is reached only through `$LABEL_AWK` (`dev-cycle-read.sh:1201`, `git-exec-state.sh:187`). An awk record never holds "\n", so the sentinel cannot collide with real text (paraphrased — no quote available because this is awk's default RS behaviour, not repo code).

**Legibility-target:** for-author
**Evidence:** `scripts/lib/dev-cycle-read.sh:1185-1201`, `scripts/lib/dev-cycle-read.sh:1228`, `scripts/lib/git-exec-state.sh:127`, `scripts/lib/git-exec-state.sh:187`

---

## Claim 5: (commit 0b5479ec, research doc) "ANSWER_AWK's behaviour is unchanged" by the LABEL_AWK refactor, for every consumer

**Location:** `scripts/lib/dev-cycle-read.sh:1201-1237`
**Type:** Behavioral / Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers byte-identical ANSWER_AWK output on 9093 generated entries (including no-colon, `:**`-after-`: `, nested bold and id `Q-`) and every consumer that concatenates it. It does not establish equivalence on inputs outside the generator's alphabet, though the code diff is a pure extraction.

At 1681d9e4 the label branch ended `} else next` after its two `rest = ...` branches. HEAD's `if ((rest = label_text(line)) == "\n") next` has the same three-way split; only `c, d, e, inbold` became function locals, and nothing else in the program reads them. E2 found 0 diffs across 9093 cases, including the no-colon lines (`**Answer** no colon`, `**Answered**`), which make both versions skip the line and keep looking. The consumers all build a working program from `$FENCE_AWK$ANSWER_AWK` (only one copy of `label_text` each):
- `scripts/lib/dev-cycle-read.sh:1428` (check_answer)
- `scripts/lib/board-collect.sh:104`
- `scripts/questions.sh:975`
- `scripts/build-loop.sh:3007` (`awk -v id=Q- "$FENCE_AWK$ANSWER_AWK"`, the --cycle-diff use; E2's id `Q-` block shows no diffs)

The label-regex count test (`test/scripts/build-loop-orchestrator.bats:1207-1209`, `grep -cF '/^\*\*answer(:|ed| \()/'` in dev-cycle-read.sh equals 1) still holds. The lib's only copy is `:1227`, and GES_ENTRY_AWK's copy is in another file. The test passed in E6.

**Legibility-target:** for-orchestrator-synthesis
**Evidence:** `scripts/lib/dev-cycle-read.sh:1223-1230`, `scripts/lib/board-collect.sh:104`, `scripts/questions.sh:975`, `scripts/build-loop.sh:3007`, `test/scripts/build-loop-orchestrator.bats:1207-1209`, `$F/diff-answer.out`

---

## Claim 6: "Caller: dev-cycle.sh after git_harden; uses check_answer, OPTION_AWK, LABEL_AWK, ANSWER_AWK, answers_index (ANS_BAD, ANS_WHY), isanswers, nul_list, main_file (FILE_OUT, FILE_WHY), main_entry, FENCE_AWK, rawfile and MAIN_SHA (dev-cycle-read.sh)."

**Location:** `scripts/lib/git-exec-state.sh:8-10`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers every reader-lib function and upper-case variable the lib's code names directly (lines 11-211). It does not establish transitive names (pathform, entry_why, oddwhy) or the awk functions `fence`, `option` and `label_text`, which arrive inside the listed program strings.

A scripted cross-grep of every function and variable dev-cycle-read.sh defines, against git-exec-state.sh's non-comment lines, found the listed functions and the variables `ANSWER_AWK ANS_BAD ANS_WHY FENCE_AWK FILE_OUT FILE_WHY LABEL_AWK MAIN_SHA OPTION_AWK` (paraphrased — no quote available because the claim is about absence of further names, established by a cross-grep). ANS_WHY, missing at dispatch 3, is now in the list. Caller order: `git_harden` at `scripts/dev-cycle.sh:157` comes before `GES_LIB=...` and `ges_ok` at `:233-238`.

**Legibility-target:** for-author
**Evidence:** `scripts/lib/git-exec-state.sh:8-10`, `scripts/lib/git-exec-state.sh:154-159`, `scripts/dev-cycle.sh:157`, `scripts/dev-cycle.sh:233-238`

---

## Claim 7: "the heading rule copied from ANSWER_AWK"

**Location:** `scripts/lib/git-exec-state.sh:110`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the heading match and the entry's end at `#`/`##`/`###`. It does not establish ANSWER_AWK's quoted-heading or duplicate refusals, which the entry reader leaves to check_answer (called first in ges_baseline).

`inside = (h == id || index(h, id " ") == 1 || index(h, id "\t") == 1)` (`git-exec-state.sh:120`) matches `return h == id || index(h, id " ") == 1 || index(h, id "\t") == 1` (`dev-cycle-read.sh:1205`). A `####` line does not end the entry in either reader.

**Legibility-target:** for-author
**Evidence:** `scripts/lib/git-exec-state.sh:120-121`, `scripts/lib/dev-cycle-read.sh:1202-1211`, `scripts/lib/git-exec-state.sh:177-184`

---

## Claim 8: "an "ID:" line reads its text; a line that starts like an answer label (ANSWER_AWK's bold one, or after any "-*+>_" and blanks "answer" or "answered" and a colon, a parenthesis allowed before it) reads its text by label_text (LABEL_AWK), as if bold; any other line naming ID, in any case, reads "mentioned"."

**Location:** `scripts/lib/git-exec-state.sh:111-114`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the three-way classification for lines inside the entry, outside fences. It does not establish that the regex is only as wide as the prose says: `[^a-z:(]*` and `[^a-z:]*` also admit digits, blanks and `*` around the parenthesis, so `answer 2:` is a label too. That only widens the decline side.

Code at `:124-128` (quoted in claim 1). E3: `> Answer: drop`, `+ Answer: [2]`, `answer : [2]`, `Answer(owner): [2]` and `**Answer :** [2]` read drop; `*Answer:* [2]` reads unrecognized (label_text gets `**answer:* [2]`, which holds neither `:**` nor `: `, so it returns "\n"); `Q-001 — [2]`, `Owner: Q-001 [2]` and `q-001` read mentioned. An ordered-list prefix (`1. `) and `#` are not in the stripped set, so `1. **Answer:** [2]` falls through to the mention scan, does not name the ID, and is not read. That matches this comment's definition, and claim 3 records its consequence.

**Legibility-target:** for-author
**Evidence:** `scripts/lib/git-exec-state.sh:111-114`, `scripts/lib/git-exec-state.sh:124-128`, `$F/entry-probe.out`

---

## Claim 9: "Each text is read by option(), GES_SEEN_OPT's, so anything but seen, [1] or keep declines. So the entry names its ID only in its heading."

**Location:** `scripts/lib/git-exec-state.sh:114-115`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every line the reader classifies (claim 8): any reading other than keep declines via `ges_baseline`'s `$3 != "keep"` test. It does not establish that "anything" covers owner objections the reader does not classify. Those are accepted (E4: ordered-list labels, colon-less labels, `####` labels, `**Owner answer:**`). It also does not cover text after a leading `seen`/`keep`/`[1]` token, which OPTION_AWK ignores by design (`**Answer:** seen, but revert it` reads keep).

```bash
# scripts/lib/git-exec-state.sh:190-191
    l="$(awk -F'\t' -v f="$f" '$1 == "A" && $3 != "keep" { print f ":" $2 " reads " $3; exit }' <<<"$a")"
    [[ -z "$l" ]] || { ges_decline "$1's answer at $l, not seen, [1] or keep"; return; }
```

E3 ran 71 shapes and E4 ran 9 end to end, beyond the twelve in bats case 7. All of these accept, and E4 confirmed the four marked (e2e) write the baseline:
- `1. **Answer:** [2]` (e2e), `1. Answer: drop` (e2e)
- `**Answer** [2]` (e2e), `**Answer** - drop` (e2e), `Answer [2]`, `Answer - [2]`, `Answer= [2]`, `Answered — drop` (e2e)
- `#### Answer: [2]` (e2e), `**Owner answer:** [2]` (e2e), `Answers: [2]`, `Reply: [2]`, `**Response:** drop`
- `- [ ] **Answer:** [2]`, `| **Answer:** | [2] |`, `` `Answer: [2]` ``, `[Answer]: [2]`
- `**Answer: seen** [2]`, `**Answer: seen** but revert it: [2]` (e2e), `Answer: seen: [2]`
- `Q‑001: [2]` (a non-ASCII hyphen) and `Q-0001: [2]` (a different ID)

The colon-less and ordered-list shapes are the ones closest to the A15 family.

**Legibility-target:** for-orchestrator-synthesis
**Evidence:** `scripts/lib/git-exec-state.sh:114-115`, `scripts/lib/git-exec-state.sh:185-192`, `$F/entry-probe.out`, `$F/e2e-probe.out`

---

## Claim 10: "OPTION_AWK with one more word ... GES_SEEN_AWK is ANSWER_AWK on it. Empty when either is not in the shape this builds on."

**Location:** `scripts/lib/git-exec-state.sh:129-134`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the construction with LABEL_AWK now between OPTION_AWK and the rest of ANSWER_AWK, and the guard's truth at HEAD. It does not establish the guard's behaviour if a future ANSWER_AWK stopped starting with OPTION_AWK (untested here).

`GES_SEEN_AWK="$GES_SEEN_OPT${ANSWER_AWK#"$OPTION_AWK"}"` (`:133`) now carries `$LABEL_AWK` plus the program, because `ANSWER_AWK="$OPTION_AWK$LABEL_AWK"'...'` (`dev-cycle-read.sh:1201`). That gives exactly one `label_text`. The guard `[[ "$ANSWER_AWK" == "$OPTION_AWK"?* && "$GES_SEEN_OPT" == *"function option0("* ]]` (`:134`) still holds. E3 ran `$FENCE_AWK$GES_SEEN_AWK` and got `first=keep` for a `seen` answer, and `seenX` and `seen-ish` read unrecognized (word test). E1 cases 6 and 7 pass.

**Legibility-target:** for-author
**Evidence:** `scripts/lib/git-exec-state.sh:132-134`, `scripts/lib/dev-cycle-read.sh:1201`, `$F/entry-probe.out`, `$F/bats-ges.out`

---

## Claim 11: "any other line naming ID in any case (`**ID:** no`, `q-001: [2]`, a note on another question) reads "mentioned"" (with the "ID:" and bare-line pending rules unchanged)

**Location:** `scripts/lib/git-exec-state.sh:135-148`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the changed mention scan and the unchanged `index(t, id ":")` and pending rules in GES_FILE_AWK. It does not establish answers-file shapes that neither start `ID:` nor name the ID (out of the comment's claim).

The only change in d4-fix.diff is `{ s = $0; ...` → `{ s = toupper($0); ...` (`:147`). `index(t, id ":") == 1` (`:146`) and the `pend` lines (`:142-145`, `:148`) are byte-identical to 1681d9e4. A lowercase `q-001: [2]` fails the case-sensitive `index` test, reaches `:147` and reads mentioned. E1 case 7 passes on it, and E5 shows the same line wrote the baseline under the 1681d9e4 lib.

**Legibility-target:** for-author
**Evidence:** `scripts/lib/git-exec-state.sh:140-148`, `$F/bats-ges.out`, `$F/bats-case7-old.out`

---

## Claim 12: "ges_baseline ID DIR: write the baseline only when entry ID is ANSWERED on main's commit ..., every line in the entry (GES_ENTRY_AWK) and in every answers file that answers or names ID reads seen, [1] or keep (Q-434 [2]; an entry with no answer line declines), and its one hash line is the current hash."

**Location:** `scripts/lib/git-exec-state.sh:166-172`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the order of the gates in `ges_baseline` (`:175-207`) for "answers or names" as GES_ENTRY_AWK and GES_FILE_AWK define it. It does not establish coverage of the unclassified label shapes in claim 9.

The gates come in this order. check_answer runs first (`:177-184`). Each questions file's entry is then read, and any A row not keep declines (`:185-192`). The first answer must be keep, from GES_SEEN_AWK (`:193-194`). Then ges_objection over every answers file (`:195-197`), one hash only (`:198-200`), and that hash must equal the current one (`:203`). An entry with no answer line: ANSWER_AWK prints `unrecognized` (`dev-cycle-read.sh:1236`), so `w` is not keep and `ges_decline "$1's answer does not start seen, [1] or keep"` runs (`:194`). E1 cases 6, 7 and 9 pass.

**Legibility-target:** for-author
**Evidence:** `scripts/lib/git-exec-state.sh:166-207`, `scripts/lib/dev-cycle-read.sh:1236`, `$F/bats-ges.out`

---

## Claim 13: "file one `you: fyi` entry quoting the records, with the hash line on its own line outside any fence (the baseline mode reads no fenced line) and its ID only in its heading (a body line naming it, or one starting like an answer label, declines)"

**Location:** `skills/dev-cycle/SKILL.md:447-448`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the decline of a body line that names the ID or starts like a label (as the code defines it), and that fenced lines are not read. It does not establish that quoted records in the body never trigger a label match: a record line starting `answer...:` after `-*+>_` would decline, which is the fail-closed side.

`fence($0) { next }` (`git-exec-state.sh:119`), the mention scan and the label test are at `:126-128`. E3 shows `see Q-001`, `q-001` and `Q-001` alone read mentioned, and E1 case 7 has `Answer: [2]` decline.

**Legibility-target:** for-orchestrator-synthesis
**Evidence:** `skills/dev-cycle/SKILL.md:447-448`, `scripts/lib/git-exec-state.sh:119-128`, `$F/entry-probe.out`

---

## Claim 14: Commit 0b5479ec message: "Bats case 7 covers the twelve A15 shapes, the lowercase answers-file line and a positive ...; it fails against the dispatch-3 lib." and "ANSWER_AWK's behaviour is unchanged (362 cases across its suites pass)."

**Location:** commit `0b5479ec` message; `test/scripts/git-exec-state.bats:191-221`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers case 7's content and its failure on the 1681d9e4 libs, and that the five reader suites hold 362 cases with ANSWER_AWK-dependent tests passing. It does not establish a clean -j 4 run under concurrent load: one write-path board case flaked (see note).

Case 7 lists twelve shapes in its `for x in ...` loop (`git-exec-state.bats:208-209`), plus `obj 'q-001: [2]'` (`:200`) and the prose/quoted-seen positive (`:214-217`). Against the 1681d9e4 libs (E5) it fails at the lowercase line, and at the awk level 11 of the 12 A15 shapes accept under the old entry reader. `**Answered**` already declined, so "fails against" holds through A16 and through 11 of the 12 A15 shapes. E6 counted exactly 362 cases: 361 ok, plus board.bats #200 (a symlink-in-git-dir write refusal, `ls -lR` comparison) failing once under -j 4 while two other replicates ran the same suites. It passes alone (`$F/bats-board200.out`), and the branch does not touch board's write path (`git diff --stat e9e38cce...0b5479ec -- scripts/board.sh scripts/lib/board-answer.sh test/scripts/board.bats` is empty). Run serially, the whole of board.bats passes 74/74 (`$F/bats-board-serial.out`), so all 362 cases pass when run without that load.

**Legibility-target:** for-orchestrator-synthesis
**Evidence:** `test/scripts/git-exec-state.bats:191-221`, `$F/bats-case7-old.out`, `$F/entry-old.out`, `$F/bats-readers.out`, `$F/bats-board200.out`

---

## Claims Requiring Attention

### Incorrect
- None.

### Stale
- None.

### Mostly Accurate
- **Claim 3** (`docs/working/research-2026-12-07-git-exec-state-c2.md:129`): the residual's unread class is exact only under the code's narrow "starts like an answer label". Name the shapes that are unread and do write the baseline after a `seen` answer: `1. **Answer:** [2]`, `**Answer** [2]`/`**Answer** - drop`, `Answered — drop`, `#### Answer: [2]`, `**Owner answer:** [2]`, and text after a bold-closed `**Answer: seen**`. Or widen the reader.

### Unverifiable
- None.

(Claim 9 is Verified on its narrow reading, but its Scope carries the same residue. It is the main input for the rubric's accept-rule row.)

## Goal-Alignment Note

The dispatch-4 goal was to close A15 to A18 without changing ANSWER_AWK. That holds as stated:
- ANSWER_AWK: the refactor is a pure extraction, with 0 diffs over 9093 entries including the --cycle-diff `Q-` id, and all four consumers build a working program.
- A15/A16: the twelve rubric shapes and lowercase IDs now decline, and the test fails against the dispatch-3 lib.
- A17/A18: the header list is complete, and the 654/699 figures are exact.

The open question is the one the shared context names: is any objection shape still unread while the baseline is written? Yes. The entry reader's label class needs a `-*+>_`/blank prefix and a colon, so an ordered-list label (`1. **Answer:** [2]`), a colon-less bold label (`**Answer** [2]`, `**Answer** - drop`), a `####` label and `**Owner answer:**` are not read, and the baseline is written (executed end to end). They are the same family as A12/A15: a new owner-text shape one reader parses more loosely than the owner writes. Whether they are plausible enough to matter is a judgment for the rubric. The residual text (claim 3) does not name them, so a reader of the doc would believe they decline.
