Commit: 0b5479ec

# Code Fact-Check Report

**Repository:** claude-workflows (worktree `/workspace/.worktrees/wt-2026-12-07-git-exec-state-c2`, branch `feat/git-exec-state-c2`)
**Scope:** full branch diff e9e38cce...0b5479ec (docs/reviews/ left out), prioritising the accept rule (dispatch-4 fix 1681d9e4..0b5479ec); replicate r2 of k=3
**Checked:** 2026-12-09
**Total claims checked:** 20
**Summary:** 14 verified, 5 mostly accurate, 1 stale, 0 incorrect, 0 unverifiable

Legibility-target legend: each claim carries a `Legibility-target:` line naming who reads the claim and acts on it (owner, cycle agent, maintainer of the reader lib, reviewer).

Hallucination-pattern log (`docs/reviews/hallucination-patterns.md`) read first. One logged family applies: commit-message test tallies that do not match `bats --count` (commits 59ca38f, 37c5ea9). Claims 4a and 17 below are checked against it; the tallies match.

Execution logs (all in the scratch dir `/tmp/claude-1000/s/505321427797/scratchpad/2026-12-07-git-exec-state-c2/fc-r2/`, called `$S` below; the brief forbids writing other files in the worktree):

| Log | Command | cwd | Exit | UTC start |
|---|---|---|---|---|
| `$S/bats-ges.out` | `timeout 900 bats test/scripts/git-exec-state.bats` | worktree | 0 (12/12 ok) | 2026-12-10T04:00:26Z |
| `$S/suites.out` | `timeout 1800 bats -j 4 test/scripts/{dev-cycle,build-loop-orchestrator,board,questions-counts,build-loop-check}.bats` | worktree | see Claim 17 | 2026-12-10T04:02:33Z |
| `$S/old-case7.out` | `timeout 600 bats -f 'an objection anywhere' test/scripts/git-exec-state.bats`, on a `git archive 0b5479ec` copy with both libs replaced by their 1681d9e4 text | `$S/old` | 1 (not ok) | 2026-12-10T04:02:39Z |
| `$S/old-case7-noA16.out` | same, with the `q-001: [2]` line removed | `$S/old` | 1 (not ok) | 2026-12-10T04:03Z |
| `$S/label-equivalence.txt` | differential: `awk -f answer-old.awk` (1681d9e4's `FENCE_AWK$ANSWER_AWK`) vs `answer.awk` (0b5479ec's) on 22 label shapes x 2 preambles and on all 400 real IDs in HEAD's questions.md and questions-archive.md | `$S/p` | 0, `diffs=0` | 2026-12-10T04:01Z |
| `$S/entry-shapes.txt` | `awk -v id=Q-001 -f entry.awk e.md` (0b5479ec's `$FENCE_AWK$GES_SEEN_OPT$LABEL_AWK$GES_ENTRY_AWK`) over 30 objection shapes after `- **Answer:** seen` | `$S/p` | 0 | 2026-12-10T04:01Z |
| `$S/probe-bmode.txt` (+ `$S/p/probe-bats.txt`) | `PROBE_OUT=... timeout 600 bats probe.bats` (the suite's own setup/entry/bmode helpers, `DC` pointed at the worktree's `scripts/dev-cycle.sh`) | `$S/p` | 0 | 2026-12-10T04:01:53Z |

---

## Claim 1a: "a line that starts like an answer label (the bold one `ANSWER_AWK` reads, or after any `-*+>_` and blanks the word `answer` or `answered` and a colon, a parenthesis allowed before it) reads its text by the bold label rule"

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:39`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers which line shapes `GES_ENTRY_AWK` treats as a label; does not establish that every shape an owner would write as an answer label is among them (see Claim 5).
**Legibility-target:** reviewer / maintainer of the accept rule

The regex is wider than "the word and a colon, a parenthesis allowed before it": any run of non-letter, non-colon characters may sit before and after the parenthesised part.

```awk
# scripts/lib/git-exec-state.sh:124-127
{ l = $0; sub(/^- /, "", l); k = tolower(l); sub(/^[-*+>_ \t]+/, "", k)
  if (index(l, id ":") == 1) { print "A\t" NR "\t" option(substr(l, length(id) + 2)); next }
  if (tolower(l) ~ /^\*\*answer(:|ed| \()/ || k ~ /^answer(ed)?[^a-z:(]*(\([^)]*\))?[^a-z:]*:/) {
    r = label_text("**" k); print "A\t" NR "\t" (r == "\n" ? "unrecognized" : option(r)); next }
(excerpt ends :127; the action continues to :128, the mention scan — read)
```

Executed: `Answered 12-9: [2]` reads `drop` and `ANSWER : [2]` reads `drop` (digits/blanks before the colon are allowed), while `Answered on 12-9: [2]` reads nothing (letters) — `$S/entry-shapes.txt`. The wider match only adds lines that are read (fail-closed side), so the conclusion holds; the precise text is "the word, then any non-letters (one parenthesised part allowed), then a colon".

**Evidence:** `scripts/lib/git-exec-state.sh:124-128`, `$S/entry-shapes.txt`

---

## Claim 1b: "Both mention scans compare the upper-cased token, so `q-001` is the ID."

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:39`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the two mention scans (entry and answers file); does not establish case-insensitivity of the `ID:` prefix test (`index(t, id ":")`, case-sensitive in both readers — a lowercase `q-001: [2]` reads `mentioned`, not its text, which also declines).
**Legibility-target:** reviewer

`scripts/lib/git-exec-state.sh:128`: `s = toupper(l); while (match(s, /Q-[0123456789]+/)) ...` and `:147`: `{ s = toupper($0); while (match(s, /Q-[0123456789]+/)) ...`. Executed: entry line `see q-001 below` declines (bats case 7, `$S/bats-ges.out`); answers-file line `Re q-001: revert` declines with "reads mentioned" (`$S/probe-bmode.txt`).

**Evidence:** `scripts/lib/git-exec-state.sh:128`, `scripts/lib/git-exec-state.sh:147`, `$S/bats-ges.out`, `$S/probe-bmode.txt`

---

## Claim 2: "(b) ... `ANSWER_AWK`'s behaviour is unchanged (its suites pass: dev-cycle, build-loop-orchestrator, board, questions-counts, build-loop-check, 362 cases)"

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:41`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers ANSWER_AWK's output on every line shape tried and on all 400 real IDs, plus the suite tally and run; does not establish equivalence for lines holding a literal newline (impossible within one awk record under the default RS).
**Legibility-target:** maintainer of the reader lib

See Claims 7 and 17 for the differential and the suite run. `bats --count` gives dev-cycle 113, build-loop-orchestrator 63, board 74, questions-counts 12, build-loop-check 100 = 362 (paraphrased — no quote available because the figure is tool output, reproduced here from the command run in the worktree).

**Evidence:** `scripts/lib/dev-cycle-read.sh:1189-1229`, `$S/label-equivalence.txt`, `$S/suites.out`

---

## Claim 3: "Prose such as 'Answer seen to accept' is not a label (letters before the colon) and is read as nothing." / "a 7c entry that names its own ID in its body, or holds a label-shaped line such as `Answer: ...` that is not the owner's answer, always declines"

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:43`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the prose-not-a-label case and the decline for body lines that read anything but keep; does not establish "always": a body line `Q-001: keep` or a label line reading `seen`/`[1]`/`keep` accepts.
**Legibility-target:** cycle agent filing 7c entries

The prose case is verified by bats case 7's positive step (`'Answer seen to accept this state.'` then `baseline written`, `test/scripts/git-exec-state.bats:171-174`; passing in `$S/bats-ges.out`). "Always declines" holds only for lines whose text is not seen/[1]/keep: `option()` returns `keep` for those (`scripts/lib/git-exec-state.sh:132`, `if (tolower(substr(s, 1, 4)) == "seen") s = "keep" substr(s, 5); return option0(s)`), and `ges_baseline` declines only on `$3 != "keep"` (`scripts/lib/git-exec-state.sh:190`). Precise version: "... always declines unless that line itself reads seen, [1] or keep".

**Evidence:** `test/scripts/git-exec-state.bats:171-174`, `scripts/lib/git-exec-state.sh:132`, `scripts/lib/git-exec-state.sh:190`

---

## Claim 4a: "654 after dispatch 3's fix (1681d9e4) and 699 after dispatch 4's" (code lines against the merge base, docs/ left out)

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:47`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the tally as insertions + deletions of `git diff --numstat` against e9e38cce excluding docs/; does not establish which measure `workflows/review-fix-loop.md` prescribes.
**Legibility-target:** dev-cycle agent (size re-check)

`git diff --numstat e9e38cce 0b5479ec -- . ':!docs/'` sums to 629 + 70 = 699; against 1681d9e4, 593 + 61 = 654 (paraphrased — no quote available because the figures are command output, run in the worktree 2026-12-10T04:05Z).

**Evidence:** `docs/working/research-2026-12-07-git-exec-state-c2.md:47`

---

## Claim 4b: "the upper part alone was about 430 at 09aa2e88 and is about 450 now"

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:47`
**Type:** Configuration
**Verdict:** Stale
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers the "now" figure for unit B (everything but `cc-exit-scan.sh` and its tag-mode test); does not change the sentence's conclusion (neither part fits under the entry cap).
**Legibility-target:** dev-cycle agent (split decision)

Unit A is `devcontainer-config/cc-exit-scan.sh` (132 changed lines, `--numstat` 93/39) plus the tag-mode case (`test/scripts/git-exec-state.bats:179-189`, 11 lines), so unit B is about 699 − 143 ≈ 556 at 0b5479ec, not ~450 (paraphrased — no quote available because the figure is derived from the numstat output). "About 450" fits the 595 tally it was written beside; dispatches 3 and 4 added ~100 lines to unit B without the sentence being updated.

**Evidence:** `docs/working/research-2026-12-07-git-exec-state-c2.md:47`, `test/scripts/git-exec-state.bats:179-189`

---

## Claim 5: "an objection in a shape that neither names the ID nor starts like an answer label (a bare `no, revert it` line under a `seen` answer) is not read either"

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:129` (Residuals)
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers which owner objection shapes after `- **Answer:** seen` let `--git-exec-baseline` write the baseline; does not establish whether a reader takes "starts like an answer label" to include the shapes below (the code does not).
**Legibility-target:** owner (how to object) / reviewer

The residual is true as stated, but its example (bare prose) understates the class. Through the real `dev-cycle.sh --git-exec-baseline Q-001` (suite helpers, current hash, entry first answer `- **Answer:** seen`), each of these appended lines produced `baseline written: c01c55…` (`$S/probe-bmode.txt`):

- `1. Answer: [2]` (ordered-list marker: `1.` is not in the stripped set `[-*+>_ \t]`)
- `- [ ] Answer: [2]` (task-list box)
- `#### Answer: [2]` (`#` not stripped; a `####` heading does not end the entry, `scripts/lib/git-exec-state.sh:121` ends only on `^(#|##) `)
- `**Answer** [2]` (bold label with no colon)
- `Answered on 12-9: [2]` (letters before the colon)
- `**Answer:** seen — actually [2]` (the option rule's leading token: `seen` followed by a dash reads keep)
- `No, revert this.` (the documented bare-prose case)

Static awk-only runs add `Answer [2]`, `Answer — drop`, `Reply: [2]`, `[2]`, `Answer(owner) - [2]`, a fullwidth colon, and a non-ASCII hyphen in `Q‑001: [2]` (`$S/entry-shapes.txt`). The same shapes in an answers file decline when they name the ID (`1. Q-001: [2]`, `Q-001 - [2]` read `mentioned`). The precise residual is: "an objection line that names no ID and does not begin, after `-*+>_` and blanks, with `answer`/`answered`, non-letters and a colon (e.g. a numbered or task-list item, a `####` heading, a colon-less bold label, `Answered on <date>:`, or bare prose), and a `seen` whose later words object, are not read."

**Evidence:** `scripts/lib/git-exec-state.sh:121-128`, `$S/probe-bmode.txt`, `$S/entry-shapes.txt`

---

## Claim 6: "LABEL_AWK: label_text(LINE), a bold answer label's text by the rule above (LINE starts at the "**"), or "\n" when it has neither ":**" nor ": ". ANSWER_AWK and lib/git-exec-state.sh's entry reader share it (S3)."

**Location:** `scripts/lib/dev-cycle-read.sh:1185-1187`
**Type:** Behavioral / Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the "\n" sentinel condition and the two consumers; does not establish that no other program defines a clashing `label_text` (grep finds none).
**Legibility-target:** maintainer of the reader lib

```awk
# scripts/lib/dev-cycle-read.sh:1190-1198
function label_text(line,   rest, c, d, e, inbold) {
  rest = substr(line, 3)
  if ((c = index(rest, ":**")) > 0 && (c < (d = index(rest, ": ")) || !d)) return substr(rest, c + 3)
  if ((c = index(rest, ": ")) == 0) return "\n"
  e = index(rest, "**"); inbold = !(e > 0 && e < c)   # is the bold of the label still open at ": "?
  rest = substr(rest, c + 2)
  if (inbold && (e = index(rest, "**")) > 0) rest = substr(rest, 1, e - 1)
  return rest
}
```

A `:**` after a `: ` falls to the second test, so "\n" is returned exactly when neither occurs. Consumers: `ANSWER_AWK="$OPTION_AWK$LABEL_AWK"'` (`:1201`) and `"$FENCE_AWK$GES_SEEN_OPT$LABEL_AWK$GES_ENTRY_AWK"` (`scripts/lib/git-exec-state.sh:187`); each assembled program defines `label_text` once (`grep -c` = 1 in each of `answer.awk`, `entry.awk`, `seen.awk` built from the libs).

**Evidence:** `scripts/lib/dev-cycle-read.sh:1185-1201`, `scripts/lib/git-exec-state.sh:187`

---

## Claim 7: LABEL_AWK's `label_text` is behaviourally identical to ANSWER_AWK's inline extraction at 1681d9e4, including the no-colon case (skip and keep looking); every ANSWER_AWK consumer still gets a working program (commit 0b5479ec, research doc line 41)

**Location:** `scripts/lib/dev-cycle-read.sh:1223-1229`
**Type:** Behavioral / Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers ANSWER_AWK's output for check_answer, board-collect.sh, questions.sh and build-loop.sh's `--cycle-diff` (`id=Q-`) — all of which run `"$FENCE_AWK$ANSWER_AWK"` unmodified; does not establish build-loop.sh's own copies of the label rule (ANSWERS_AWK/QKEYS_AWK), which the diff does not touch.
**Legibility-target:** maintainer of the reader lib / reviewer

The old code set globals `c d e inbold` (`git show 1681d9e4:scripts/lib/dev-cycle-read.sh`, inline block replaced at `:1228`); they are now function locals. Neither ANSWER_AWK's other rules nor FENCE_AWK (globals `fch flen infence fline odd oddwhy`, `scripts/lib/dev-cycle-read.sh:288-318`) read those names, so localising them changes nothing. The no-colon case: `if ((rest = label_text(line)) == "\n") next` (`:1228`) keeps `done` unset, exactly as the old `} else next`. Differential run: 22 label shapes (incl. `**Answered**` followed by `**Answer:** [3]` — both versions print `done`, i.e. skipped and kept looking), each with and without a preceding note line, plus all 400 IDs in HEAD's questions files: `diffs=0` (`$S/label-equivalence.txt`). Consumers: `scripts/lib/board-collect.sh:104`, `scripts/questions.sh:975`, `scripts/build-loop.sh:3007` (`awk -v id=Q- "$FENCE_AWK$ANSWER_AWK"`), `scripts/lib/dev-cycle-read.sh:1428` (check_answer) all pass the variable as-is. The label-regex count test (`test/scripts/build-loop-orchestrator.bats:1207-1209`, `grep -cF '/^\*\*answer(:|ed| \()/'` = 1 in the lib, 2 in build-loop.sh) still holds: counts are 1 and 2 — LABEL_AWK carries no copy of the regex.

**Evidence:** `scripts/lib/dev-cycle-read.sh:1189-1236`, `scripts/lib/board-collect.sh:104`, `scripts/questions.sh:975`, `scripts/build-loop.sh:3007`, `test/scripts/build-loop-orchestrator.bats:1207-1209`, `$S/label-equivalence.txt`

---

## Claim 8: "uses check_answer, OPTION_AWK, LABEL_AWK, ANSWER_AWK, answers_index (ANS_BAD, ANS_WHY), isanswers, nul_list, main_file (FILE_OUT, FILE_WHY), main_entry, FENCE_AWK, rawfile and MAIN_SHA (dev-cycle-read.sh)"

**Location:** `scripts/lib/git-exec-state.sh:8-10`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every function and upper-case variable defined in dev-cycle-read.sh that appears in git-exec-state.sh's non-comment lines; does not cover awk functions inside those programs (`fence`, `option`, `label_text`, which come with the listed variables).
**Legibility-target:** maintainer of git-exec-state.sh

Intersecting dev-cycle-read.sh's `name()` definitions and `NAME=` assignments with git-exec-state.sh's code lines gives exactly 16 names: ANSWER_AWK, ANS_BAD, ANS_WHY, FENCE_AWK, FILE_OUT, FILE_WHY, LABEL_AWK, MAIN_SHA, OPTION_AWK, answers_index, check_answer, isanswers, main_entry, main_file, nul_list, rawfile (paraphrased — no quote available because the claim is about absence of further names; the grep loop's output is the list). All 16 are in the header; none extra.

**Evidence:** `scripts/lib/git-exec-state.sh:8-10`, `scripts/lib/git-exec-state.sh:109`, `:154-159`, `:177-188`

---

## Claim 9a: "an "ID:" line reads its text; ... reads its text by label_text (LABEL_AWK), as if bold; any other line naming ID, in any case, reads "mentioned". Each text is read by option(), GES_SEEN_OPT's, so anything but seen, [1] or keep declines."

**Location:** `scripts/lib/git-exec-state.sh:110-115`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers lines the reader classifies (ID-prefixed, label-shaped, ID-naming) outside fences in the entry; does not establish that owner objections in other shapes are read (Claim 5), nor lines inside fences, nor lines after a FENCE_AWK refusal (all later lines are skipped; check_answer refuses such a file first).
**Legibility-target:** maintainer of the accept rule

`scripts/lib/git-exec-state.sh:124-128` (quoted at Claim 1a) emits one `A` record per such line; `ges_baseline` declines on the first `$3 != "keep"` (`:190`). The twelve bats case-7 shapes all decline at line 9 (`$S/bats-ges.out`); further shapes tried: `__Answer:__ [2]`, `*Answer:* [2]`, `Answer:[2]` read `unrecognized`; tab-indented `**Answer:** [2]`, `Answer (owner): [2]`, `ANSWER : [2]` read `drop`; `1) Q-001: [2]`, `<!-- Q-001: [2] -->`, `Q-001[2]`, `**Q-001** [2]` read `mentioned` (`$S/entry-shapes.txt`). "As if bold" holds: an unbolded `Answer: [2] **x**` is truncated at the `**` like an open bold label (paraphrased — no quote available because it follows from `inbold` at `scripts/lib/dev-cycle-read.sh:1194-1196`, quoted at Claim 6).

**Evidence:** `scripts/lib/git-exec-state.sh:110-128`, `scripts/lib/git-exec-state.sh:190`, `$S/entry-shapes.txt`, `$S/bats-ges.out`

---

## Claim 9b: "per line that answers or names ID (the answers-file rule, GES_FILE_AWK's) ... a line that starts like an answer label (ANSWER_AWK's bold one, or after any "-*+>_" and blanks "answer" or "answered" and a colon, a parenthesis allowed before it)"

**Location:** `scripts/lib/git-exec-state.sh:111-113`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the label grammar and the "answers-file rule" equivalence; does not establish coverage of owner answer shapes outside that grammar (Claim 5).
**Legibility-target:** maintainer of the accept rule

Two imprecisions, both on the fail-closed side: (1) as in Claim 1a, any non-letter run (digits, blanks, punctuation) is allowed between the word and the colon, not only a parenthesis — `Answered 12-9: [2]` is read (`$S/entry-shapes.txt`); (2) it is not exactly GES_FILE_AWK's rule: a bare `ID:` line in the entry reads `option("")` = `unrecognized` (`scripts/lib/git-exec-state.sh:125`) rather than the next non-blank line as in the answers file (`:144-146`, `if (r ~ /^[ \t]*$/) pend = NR`), and the entry has the label rule the file reader lacks. Both make the entry reader decline more, not less.

**Evidence:** `scripts/lib/git-exec-state.sh:111-113`, `:124-128`, `:144-146`, `$S/entry-shapes.txt`

---

## Claim 10: "OPTION_AWK with one more word: an answer starting "seen" ... reads as keep ...; GES_SEEN_AWK is ANSWER_AWK on it. Empty when either is not in the shape this builds on."

**Location:** `scripts/lib/git-exec-state.sh:129-134`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the construction with LABEL_AWK now inside ANSWER_AWK and the guard at :134; does not establish the guard's behaviour if a future ANSWER_AWK stops starting with OPTION_AWK's exact text (it then empties, and ges_baseline refuses at :176).
**Legibility-target:** maintainer of git-exec-state.sh

```bash
# scripts/lib/git-exec-state.sh:133-134
'"${OPTION_AWK/function option(/function option0(}"; GES_SEEN_AWK="$GES_SEEN_OPT${ANSWER_AWK#"$OPTION_AWK"}"
[[ "$ANSWER_AWK" == "$OPTION_AWK"?* && "$GES_SEEN_OPT" == *"function option0("* ]] || GES_SEEN_AWK=""
```

`ANSWER_AWK="$OPTION_AWK$LABEL_AWK"'...'` (`scripts/lib/dev-cycle-read.sh:1201`) still starts with OPTION_AWK, so stripping it leaves `$LABEL_AWK` plus the rest; the built `seen.awk` holds one `label_text` and reads `- **Answer:** Seen, thanks` as `keep` (run in `$S/p`). Bats case 6 (seen/[1]/keep accept, others decline) passes (`$S/bats-ges.out`).

**Evidence:** `scripts/lib/git-exec-state.sh:129-134`, `scripts/lib/dev-cycle-read.sh:1201`, `$S/bats-ges.out`

---

## Claim 11: "any other line naming ID in any case (`**ID:** no`, `q-001: [2]`, a note on another question) reads "mentioned"" (with the `ID:` and pending rules unchanged)

**Location:** `scripts/lib/git-exec-state.sh:135-138`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers lines outside fences in one answers file; does not establish fenced lines (not read, as the Residuals say) or files that FENCE_AWK refuses (ges_objection refuses those via main_file's FILE_WHY).
**Legibility-target:** maintainer of the accept rule

The d4 diff changes only `:147` (`{ s = toupper($0); ...`); `index(t, id ":") == 1` at `:146` and the `pend` rules at `:144-145` are byte-identical to 1681d9e4 (`$S/../d4-fix.diff` lines 141-147). `q-001: [2]` declines in bats case 7 and fails against the 1681d9e4 lib (`$S/old-case7.out`: `q-001: [2]: baseline written: 1f3c52…`).

**Evidence:** `scripts/lib/git-exec-state.sh:135-148`, `$S/bats-ges.out`, `$S/old-case7.out`

---

## Claim 12: "write the baseline only when ... every line in the entry (GES_ENTRY_AWK) and in every answers file that answers or names ID reads seen, [1] or keep (Q-434 [2]; an entry with no answer line declines), and its one hash line is the current hash."

**Location:** `scripts/lib/git-exec-state.sh:166-170`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the order of checks in `ges_baseline` for lines GES_ENTRY_AWK and GES_FILE_AWK classify as answering/naming; does not establish that every line an owner means as an answer is so classified (Claim 5: `1. Answer: [2]` and others write the baseline), nor a second hash line in a fenced block (not read).
**Legibility-target:** maintainer / reviewer of the accept rule

```bash
# scripts/lib/git-exec-state.sh:190-200
    l="$(awk -F'\t' -v f="$f" '$1 == "A" && $3 != "keep" { print f ":" $2 " reads " $3; exit }' <<<"$a")"
    [[ -z "$l" ]] || { ges_decline "$1's answer at $l, not seen, [1] or keep"; return; }
  done
  [[ "$w" != open && -n "$w" ]] || { ges_refuse "$1 is not marked ANSWERED in the questions files on the default branch"; return; }
  [[ "$w" == keep ]] || { ges_decline "$1's answer does not start seen, [1] or keep"; return; }
  l="$(ges_objection "$1")" && rc=0 || rc=$?
  [[ "$rc" -ne 2 ]] || { ges_refuse "the owner's answers files could not be read: ${l//$'\n'/ }"; return; }
  [[ "$rc" -ne 0 ]] || { ges_decline "$1 is answered in the owner's answers files at $l, not seen, [1] or keep"; return; }
  hs="$(printf '%s' "$hs" | grep . | sort -u)" || true
  [[ -n "$hs" ]] || { ges_refuse "$1 carries no \"$GES_HASHLINE\" line"; return; }
  [[ "$hs" != *$'\n'* ]] || { ges_refuse "$1 carries more than one hash"; return; }
(excerpt ends :200; ges_baseline continues to :207 — read: snapshot, hash compare, write)
```

An entry with no answer line: GES_SEEN_AWK prints `unrecognized` for an ANSWERED entry with `done` unset, so `w != keep` declines (bats case 6, `test/scripts/git-exec-state.bats:129-131`, passing).

**Evidence:** `scripts/lib/git-exec-state.sh:166-207`, `test/scripts/git-exec-state.bats:117-141`, `$S/bats-ges.out`

---

## Claim 13: "file one `you: fyi` entry ... with the hash line on its own line outside any fence ... and its ID only in its heading (a body line naming it, or one starting like an answer label, declines)"

**Location:** `skills/dev-cycle/SKILL.md:447`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers what an agent-filed body line does to the later baseline run; does not establish the owner's answer lines (governed by Claims 5 and 12).
**Legibility-target:** cycle agent filing 7c entries

As guidance it is sound; as a statement of behaviour, a body line `Q-NNN: keep` or a label reading `seen` does not decline — only lines reading other than seen/[1]/keep do (`scripts/lib/git-exec-state.sh:190`, quoted at Claim 12). Precise version: "a body line naming it, or starting like an answer label, declines unless it reads seen, [1] or keep".

**Evidence:** `skills/dev-cycle/SKILL.md:447`, `scripts/lib/git-exec-state.sh:124-128`, `:190`

---

## Claim 14: "Bats case 7 covers the twelve A15 shapes, the lowercase answers-file line and a positive (prose and a quoted seen label accept)"

**Location:** commit `0b5479ec` message
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the count and presence of the shapes in the test; does not establish that each A15 assertion isolates the entry reader (see Claim 15's note).
**Legibility-target:** reviewer

`test/scripts/git-exec-state.bats:164-165` lists exactly twelve strings: `'**Answer:1:** [2]' '**Answer:keep, x:** drop' '**Answer**: [2]' 'Answer: [2]' '* Q-001: [2]' '> Q-001: [2]' 'Q-001 [2]' '**Q-001:** [2]' '> **Answer:** no' 'answered (12-9): drop' '**Answered**' 'see q-001 below'`; `:153` is `obj 'q-001: [2]'`; `:171-174` the positive.

**Evidence:** `test/scripts/git-exec-state.bats:142-178`

---

## Claim 15: "it fails against the dispatch-3 lib"

**Location:** commit `0b5479ec` message
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers case 7 at 0b5479ec run with both libs at 1681d9e4; does not establish that every individual A15 shape is caught only by the entry reader.
**Legibility-target:** reviewer

With both libs at 1681d9e4, case 7 fails at `obj 'q-001: [2]'` (`baseline written`, `$S/old-case7.out`, exit 1). With that line removed it still fails, at the first A15 shape, because the decline then comes from the answers file, not the entry (`**Answer:1:** [2]: declined: Q-001 is answered in the owner's answers files at docs/human-author/answers-12-9-26.txt:1 reads mentioned`, `$S/old-case7-noA16.out`). Note for reviewers: during the A15 loop the answers file still holds `q-001: [2]` (left by `:153`), so those twelve shapes would decline even without the entry fix; the loop's assertion on the exact message `declined: Q-001's answer at docs/working/questions.md:9 reads` is what pins the entry reader.

**Evidence:** `test/scripts/git-exec-state.bats:153-168`, `$S/old-case7.out`, `$S/old-case7-noA16.out`

---

## Claim 16: research doc, Review section: "Dispatch 3 rubric ... ambers A15 to A18 ... its cap decision is **escalate**"

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:149`
**Type:** Reference
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers that the named rubric file exists and the commit a4824f33's subject; does not re-read the rubric's full content.
**Legibility-target:** reviewer

Commit `a4824f33` is "docs(review): dispatch 3 final confirming pass rubric; cap decision: escalate" (`git log e9e38cce..0b5479ec`), and the shared brief lists A15-A18 from `docs/reviews/code-review-rubric-2026-12-09-feat-git-exec-state-c2.md` (paraphrased — no quote available because the reference is to a review artifact outside this report's scope, checked by commit subject).

**Evidence:** `docs/working/research-2026-12-07-git-exec-state-c2.md:149`

---

## Claim 17: "ANSWER_AWK's behaviour is unchanged (362 cases across its suites pass)"

**Location:** commit `0b5479ec` message
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the five named suites at 0b5479ec in this sandbox and the count; does not establish the tally against the logged hallucination pattern beyond `bats --count` (which matches: 362).
**Legibility-target:** reviewer / maintainer of the reader lib

`bats -j 4` over the five suites in the worktree at 0b5479ec printed `1..362`, 362 `ok` lines, no `not ok`, and exit 0 (`$S/suites.out`, started 2026-12-10T04:02:33Z). `bats --count` per suite totals 362 (Claim 2). Passing suites do not by themselves prove "unchanged"; the differential in Claim 7 does.

**Evidence:** `$S/suites.out`, `$S/label-equivalence.txt`

---

## Claims Requiring Attention

### Stale
- **Claim 4b** (`docs/working/research-2026-12-07-git-exec-state-c2.md:47`): unit B "is about 450 now" — it is about 556 at 0b5479ec (699 minus the scan's 132 and the 11-line tag-mode case); the conclusion stands.

### Mostly Accurate
- **Claim 5** (`docs/working/research-2026-12-07-git-exec-state-c2.md:129`): the unread-objection residual is wider than "a bare `no, revert it` line": `1. Answer: [2]`, `- [ ] Answer: [2]`, `#### Answer: [2]`, `**Answer** [2]`, `Answered on 12-9: [2]` and `**Answer:** seen — actually [2]` after a `- **Answer:** seen` all let `--git-exec-baseline` write the baseline (executed). Name them, or widen the reader (e.g. strip ordered-list/task-box/`#` markers).
- **Claim 1a / 9b** (research doc :39, `scripts/lib/git-exec-state.sh:111-113`): the label grammar allows any non-letter run before the colon, not only a parenthesis; the entry's bare `ID:` line reads `unrecognized` rather than the answers-file next-line rule. Both fail closed.
- **Claim 3** (research doc :43): "always declines" — not when that line reads seen, [1] or keep.
- **Claim 13** (`skills/dev-cycle/SKILL.md:447`): same qualifier: a body line naming the ID or label-shaped declines unless it reads seen, [1] or keep.

### Incorrect
- none

### Unverifiable
- none

## Goal-Alignment Note

The branch's goal for this dispatch is that no owner objection is missed by the accept rule and that the LABEL_AWK refactor leaves ANSWER_AWK unchanged. The refactor goal is met: an executed differential against 1681d9e4 on 44 synthetic cases and all 400 real IDs shows no difference, and the consumers and the label-regex count test still hold. The A15/A16 fixes work for every shape the rubric named and for 13 further shapes tried. The remaining gap is a class of shapes rather than a single slip: a line that does not name the ID and that the code does not treat as an answer label — most plausibly an ordered-list `1. Answer: [2]`, or `Answered on <date>: [2]` — still lets the baseline be written. The research doc's Residuals cover this only by the bare-prose example. Whether this is a residual to record more precisely or one more reader widening is the owner's or rubric's call; under S1 (honest slips) an owner typing a numbered answer is an honest slip of the kind the rule is meant to catch.
