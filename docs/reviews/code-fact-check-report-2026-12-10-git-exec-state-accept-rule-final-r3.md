Commit: 01a51fe6

# Code Fact-Check Report

**Replication:** k=3 (replicate r3, final confirming pass)
**Repository:** claude-workflows, worktree /workspace/.worktrees/wt-2026-12-09-git-exec-state-accept-rule (branch feat/git-exec-state-accept-rule)
**Scope:** full branch `git diff refs/heads/main...HEAD -- . ':!docs/reviews'` at 01a51fe6 (commits c0072034, 3797b4fa, e898d91d); the brief's five claim groups first: every comment in `scripts/lib/git-exec-state.sh:107-245`, the two new `scripts/lib/dev-cycle-read.sh` comments, `skills/dev-cycle/SKILL.md:447` and `:1268-1269`, research section 8 and the accept-rule research doc, and the commit messages of 3797b4fa and e898d91d
**Checked:** 2026-12-10
**Total claims checked:** 36
**Summary:** 31 verified, 3 mostly accurate, 1 stale, 1 incorrect, 0 unverifiable

I read the hallucination log (`docs/reviews/hallucination-patterns.md`). Claims 31 and 32 look like its commit-message test-tally entries (for example "mode1-equiv 33" in commit 37c5ea9, and "the fast suite (2481 ok)" in commit f4f3fe78). They are miscounts or overclaims, not fabricated symbols, so neither qualifies for the log. The brief also allows no edit outside this report, so nothing was appended.

Execution setup. Every executed verdict ran on a copy made with `git archive 01a51fe6` and extracted to `/tmp/claude-1000/s/290376037073/scratchpad/2026-12-09-git-exec-state-accept-rule/final/fc3/src`. The throwaway repos live under the same scratch dir (`.../fc3/w`, `.../fc3/wf`, and bats' `.../fc3/tmp`), and `--git-exec-baseline` never ran against /workspace. awk is the container's mawk, and git is 2.39.5. In the paths below, `.../fc3` stands for `/tmp/claude-1000/s/290376037073/scratchpad/2026-12-09-git-exec-state-accept-rule/final/fc3`. These are the runs, each with exit 0 and its first output line a UTC timestamp:
- `timeout 900 bats test/scripts/git-exec-state.bats` (cwd `.../fc3/src`, TMPDIR `.../fc3/tmp`, 2026-12-10T09:09Z): 12 of 12 passed, log `.../fc3/logs/bats.txt`.
- `timeout 60 ./awkprobe.sh .../fc3/src/scripts/lib` (cwd `.../fc3`, 2026-12-10T09:09:35Z): drives the awk programs directly, log `.../fc3/logs/awkprobe.txt`.
- `timeout 600 ./e2e.sh .../fc3/src .../fc3/w` (cwd `.../fc3`, 2026-12-10T09:10:04Z): end-to-end cases E1 to E7, log `.../fc3/logs/e2e.txt`.
- `timeout 120 ./fault.sh .../fc3/src .../fc3/wf BODY`, five bodies (2026-12-10T09:11:05Z): `ges_files` replaced in a copy, log `.../fc3/logs/fault.txt`.
- The research doc's failure-pattern grep (cwd: the worktree, 2026-12-10T09:10:30Z), log `.../fc3/logs/fpgrep.txt`.

The scripts `awkprobe.sh`, `e2e.sh` and `fault.sh` are kept beside their logs.

---

## Claim 1: "`check_answer` finds the entry ANSWERED on main (unchanged; its conflict rows 17 to 19 go on to the reading below)."

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:175`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers which `check_answer` results reach the added-lines rule: the four readings of an ANSWERED entry, and the row 17, 18 and 19 skips. Does not establish that row 18 is exercised by any test (only rows 17 and 19 are).

The gate is a `case` over `check_answer`'s one line:

```bash
# scripts/lib/git-exec-state.sh:208-214
  case "$out" in
    "keep $1"|"done $1"|"drop $1"|"unrecognized $1") ;;
    "open $1"|*" $1 from "*) ges_refuse "$1 is not marked ANSWERED in the questions files on the default branch"; return ;;
    "skip $1: its entry in docs/working/questions"*" reads "*" but docs/human-author/answers-"*) ;;
    "skip $1: docs/human-author/answers-"*" reads "*" but docs/human-author/answers-"*" reads "*) ;;
    *) out="${out#"skip $1: "}"; ges_refuse "${out//$'\n'/ }"; return ;;
  esac
```

Row 17 prints `"skip $a: $src reads $fr but $p:$l reads $res"`. Rows 18 and 19 print `"skip $a: its entry in $where reads $hit but $p:$l, a bare ..."` and `"skip $a: its entry in $where reads $hit but $src reads $fr"` (`scripts/lib/dev-cycle-read.sh:1477`, `:1480`, `:1484`). Each matches one of the two pass-through arms. In the bats run, the row 17 case asserts the skip and then `baseline written`, and the row 19 case (`obj 'Q-001: [2]' 1`) reaches `declined:`. Both passed (`logs/bats.txt`, test 7).

**Evidence:** `scripts/lib/git-exec-state.sh:207-214`, `scripts/lib/dev-cycle-read.sh:1477-1484`, `test/scripts/git-exec-state.bats:166,182-185`; `.../fc3/logs/bats.txt`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 2: Rule 2, the added-lines rule: "at least one line was added ... every non-blank added line reads ok ... `seen, but revert it` does not ... Added means the multiset difference ... reordering adds nothing and a duplicated or rewritten filed line is added. The Needs line's `**Status:** ANSWERED` reads as `OPEN` on both sides ... Fenced lines count"

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:176`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the multiset comparison, the blank-line rule, the listed declining examples and the fenced-line rule. The Status normalisation is established only for a Needs line whose Status field is last, as questions.sh writes it. With a field after Status, the Needs line counts as added and the baseline declines, which is the fail-closed side.

The program counts the filed lines, takes one off per current copy, skips blanks and stops at the first line that does not read ok:

```awk
# scripts/lib/git-exec-state.sh:141-148
$1 != "L" { next }
{ t = $0; sub(/^[^\t]*\t[^\t]*\t/, "", t); k = t; if (k ~ /^\*\*Needs:\*\* .*\*\*Status:\*\* ANSWERED[ \t]*$/) sub(/ANSWERED[ \t]*$/, "OPEN", k) }
FNR == NR { c[k]++; next }
c[k] > 0 { c[k]--; next }
t ~ /^[ \t]*$/ { next }
!ges_ok(t) { print $2; bad = 1; exit }
{ ok = 1 }
END { if (!bad && ok) print "ok" }'
```

The probe results are in `logs/awkprobe.txt`. A reordering prints `ok`, a duplicated filed line prints its line number (`5`), an added blank line prints nothing, and a Status OPEN-to-ANSWERED change prints `ok`. With `· **Opened:**` after Status, the Needs line prints `4`, which is the scope residue. Bats test 6 covers the rest, all twelve A19 shapes, `seen, but revert it`, `Q‑001: [2]` and the table row included.

**Evidence:** `scripts/lib/git-exec-state.sh:136-148`, `test/scripts/git-exec-state.bats:124-162`; `.../fc3/logs/awkprobe.txt`, `.../fc3/logs/bats.txt`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 3: Rule 3: "Every answers-file line on main naming the ID (any case, each run of hyphens and non-ASCII bytes folded to one `-` ...), and every line continuing one (up to a blank line or one starting with a question ID), reads ok. A bare `ID:` line reads nothing, so it declines."

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:177`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the folding, the end of a continuation and the bare-line decline. Does not establish that an objection in an answers file is read when it neither names the ID nor continues a line that does (a residual the doc names).

```awk
# scripts/lib/git-exec-state.sh:119-120,153-157
function ges_ids(l) { l = toupper(l); gsub(/(-|[\200-\377])+/, "-", l); return l }
function ges_names(l,   s) { s = ges_ids(l); while (match(s, /Q-[0123456789]+/)) { ... } return 0 }
{ sub(/\r$/, ""); fence($0); t = $0; sub(/^[ \t]*(- )?/, "", t) }
pend && (t ~ /^[ \t]*$/ || ges_ids(t) ~ /^Q-[0123456789]+/) { pend = 0 }
ges_names($0) { pend = 1 }
pend && !bad && !ges_ok($0) { bad = NR }
```
(excerpt of `ges_names` elides its loop body, `:120`, which was read)

These cases were executed (`logs/awkprobe.txt`):
- U+2011, U+00AD, U+2013 and the full-width U+FF0D all name Q-001, and so do `Q--001` and `q-001`. `Q-0011`, `Q001` and `Q 001` do not.
- `Q-001: seen` followed by `more text` flags line 2.
- A following `- Q-002: [2]` or `  q-002: [2]` line ends the continuation.

Bats test 7 runs the bare `Q-001:` case, which declines at line 1.

**Evidence:** `scripts/lib/git-exec-state.sh:115-121,149-157`; `.../fc3/logs/awkprobe.txt`, `.../fc3/logs/bats.txt`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 4: Rule 4: "The entry's unfenced hash lines (identical copies count once) carry the current hash (unchanged)."

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:178`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the hash lines' de-duplication and comparison. Does not establish anything about a hash string that is not exactly 64 hex characters (such a line yields no `H` record at all).

```bash
# scripts/lib/git-exec-state.sh:232-234
  hs="$(sed -n 's/^H\t//p' <<<"$a" | sort -u)"
  [[ -n "$hs" ]] || { ges_refuse "$1 carries no \"$GES_HASHLINE\" line"; return; }
  [[ "$hs" != *$'\n'* ]] || { ges_refuse "$1 carries more than one hash"; return; }
```

`H` records come only from unfenced lines (`!f && match(...)`, `:134`). In the CRLF probe a fenced copy yielded no `H`, and neither did a 65-hex copy. E6, with two identical hash lines, printed `baseline written:` (`logs/e2e.txt`).

**Evidence:** `scripts/lib/git-exec-state.sh:134,232-237`; `.../fc3/logs/e2e.txt` (E6), `.../fc3/logs/awkprobe.txt`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 5: Design option A: "`git log -G` lists the non-merge commits whose diff adds or removes a `### ID` heading line (any filing adds one); the newest one that holds the entry while none of its parents does is the filing"

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:186`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the `-G` candidate list and the filing test, for a filing on main or on a merged side branch. "Any filing adds one" holds for every filing commit that is not a merge. An entry added only by a merge's own resolution (an evil merge) is not found, and the run refuses. It does not decline.

Two cases were executed (`logs/e2e.txt`):
- E1 filed the entry on a side branch, merged with `--no-ff`. `git log -G` listed only the side commit `d755a78 ... file`, and the baseline was written.
- E2 added the entry only in the merge commit. The log listed nothing, and the run printed `refuse baseline: the entry as filed could not be read: no commit on the default branch files Q-001`.

So merges are not listed, and the failure mode is a refusal. The code is quoted in Claim 25.

**Evidence:** `scripts/lib/git-exec-state.sh:174-183`; `.../fc3/logs/e2e.txt` (E1, E2)
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 6: "a pre-filled answer in a re-filing adds nothing, which declines (rule 2 asks for an added line). A move in one commit (the archive step) is not a filing, because the parent holds the entry."

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:193`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a one-commit move from questions.md to the archive and a re-filing that already holds `Q-001: seen`. Does not establish a move made in two commits (the doc says that one counts from its newest filing).

The parent check is `for p in $ps ""; do [[ -n "$p" ]] || { GES_OUT="$f"; return 0; }; ges_at "$p" || return 1; [[ -z "$GES_OUT" ]] || break; done` (`scripts/lib/git-exec-state.sh:180`). `ges_at` reads both questions files (`:168-169`), so a parent that still holds the entry in questions.md disqualifies the archive commit. Bats test 6 asserts `declined: no line added` for the re-filing and `baseline written` after `git mv` to the archive. Both passed.

**Evidence:** `scripts/lib/git-exec-state.sh:168-169,177-181`, `test/scripts/git-exec-state.bats:137-140,157-159`; `.../fc3/logs/bats.txt`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 7: "`LABEL_AWK` ... is reverted: ... main's `ANSWER_AWK` stays as it was. `GES_SEEN_OPT`, `GES_SEEN_AWK` and `ges_objection` are gone"

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:198`
**Type:** Staleness / Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the reader lib's diff against main and the removal of the old symbols from scripts/ and test/. Does not cover the docs/reviews records, which name them historically.

`git diff refs/heads/main...HEAD -- scripts/lib/dev-cycle-read.sh` shows only the GATE_CODE line and two comment additions, with no change inside `ANSWER_AWK`. `rg -n "GES_SEEN|ges_objection|LABEL_AWK" scripts test` returns nothing (paraphrased: no quote is available because the claim is about the absence of code).

**Evidence:** `scripts/lib/dev-cycle-read.sh:1059-1064,1163-1164,1370-1371`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 8: "An odd questions file at the filing commit (a fence never closed, a CR inside a line, the entry's heading quoted in a fence) refuses, as main's does ... A CRLF file is read, its line-end CRs dropped"

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:200`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the three named cases at the filing commit and CRLF reading. Main's `check_answer` refuses a file holding any question heading inside a fence. At the filing commit only the entry's own heading inside a fence refuses (Claim 21), so "as main's does" holds for the three listed cases, not for every file main refuses.

`ges_entry` refuses `odd`, `unbalanced`, `dup` and `quoted` (`scripts/lib/git-exec-state.sh:165`). The first statement of GES_ENTRY_AWK is `sub(/\r$/, "")` (`:128`), so only a CR inside a line reaches FENCE_AWK's `refuse("cr")`. The CRLF probe printed `E` and `L` records (`logs/awkprobe.txt`). Bats test 6 asserts `refuse baseline: ... (quoted)` when the entry's own heading is quoted at the filing commit.

**Evidence:** `scripts/lib/git-exec-state.sh:127-135,160-166`, `scripts/lib/dev-cycle-read.sh:288-322`; `.../fc3/logs/awkprobe.txt`, `.../fc3/logs/bats.txt`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 9: Residuals: "An ID that differs only in its digits' script (full-width digits), or is written without its hyphen (`Q451`, `Q 451`) or with a leading zero, is not read in answers files" and "An answers file's `seen` reads `unrecognized` to `--check-answer`, so the cycle leaves the entry open and no baseline follows"

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:208,211`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `ges_names` on those ID forms, and the reading of `Q-001: seen` in an answers file by `--check-answer` and the baseline mode. That the cycle "leaves the entry open" rests on the skill's rule (Claim 29), not on running a cycle.

The probe found that `Q001` and `Q 001` do not name Q-001 (`logs/awkprobe.txt`). A leading zero gives `Q-0001`, which `ges_names` compares whole against `Q-001` (`substr(s, RSTART, RLENGTH) == id`, `:120`). Full-width digits are non-ASCII bytes and fold to `-`, leaving no digits. In E7, `--check-answer` printed `unrecognized Q-001 from docs/human-author/answers-12-10-26.txt:1`, and the baseline mode printed `refuse baseline: Q-001 is not marked ANSWERED ...`.

**Evidence:** `scripts/lib/git-exec-state.sh:119-120,209-210`; `.../fc3/logs/awkprobe.txt`, `.../fc3/logs/e2e.txt` (E7)
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 10: "697 code lines against main at 3797b4fa (`git diff --numstat refs/heads/main -- . ':!docs'`), under the ~800 limit; 699 at 82c52102."

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:215`
**Type:** Configuration
**Verification mode:** executed
**Verdict:** Verified
**Confidence:** High
**Scope:** Covers the numstat sums, added plus deleted, at the named commits against the current main (4d7dacc0, which is also the branch's merge base). The 699 figure for 82c52102 holds only against that branch's own merge base (three-dot form). Two-dot against today's main gives 2741, because main has moved on.

Commands run in the worktree on 2026-12-10, each exiting 0:
- `git diff --numstat refs/heads/main 3797b4fa -- . ':!docs'` gives 636 + 61 = 697.
- `git diff --numstat refs/heads/main...82c52102 -- . ':!docs'` gives 629 + 70 = 699.
- The same at e898d91d gives 662 + 61 = 723.

The output was read inline (paraphrased: no quote is available because these are sums of numstat columns, recomputed with awk).

**Evidence:** `docs/working/research-2026-12-07-git-exec-state-c2.md:215`; command `git diff --numstat ... | awk '{a+=$1; d+=$2} END {print a, d, a+d}'`, cwd: the worktree, exit 0, 2026-12-10T09:0xZ, output reproduced above
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 11: "Rider (brief criterion 9): added, two lines in step 9 of `skills/dev-cycle/SKILL.md`."

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:213`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the line count and placement of the rider. Its content is Claim 30.

The diff replaces `-all day):` with two lines, `+all day). So a day's file holds iterations past UTC midnight ...` and `+local date and the branch name UTC: ...` (`skills/dev-cycle/SKILL.md:1268-1269`). Both sit under the step-9 "Write the record" paragraph.

**Evidence:** `skills/dev-cycle/SKILL.md:1262-1269`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 12: "`rg -n '^- \*\*FP-' docs/failure-patterns.md | rg -i 'denylist|allowlist|free.?text|prose|shape|answer|default.?allow|parse'` matched 33 lines"

**Location:** `docs/working/research-2026-12-09-git-exec-state-accept-rule.md:7`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the count on this worktree's `docs/failure-patterns.md` at 01a51fe6. Does not establish the doc's reading of FP-033 and FP-197.

Piped to `wc -l`, the command printed `33`.

**Evidence:** command as quoted plus `| wc -l`, cwd: the worktree, exit 0, 2026-12-10T09:10:30Z; `.../fc3/logs/fpgrep.txt`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 13: "This dispatch changes neither `devcontainer-config/install.sh` nor `cc-exit-scan.sh` beyond the copy from 82c52102 (commit c0072034, both trailers)"

**Location:** `docs/working/research-2026-12-09-git-exec-state-accept-rule.md:15`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the two files' content and c0072034's trailers. Does not establish that the trailers' "no" values are acceptable to `hooks/live-verify-gate.sh`.

`git diff 82c52102 HEAD --stat -- devcontainer-config/install.sh devcontainer-config/cc-exit-scan.sh` prints nothing. c0072034's message carries `Live-verified: no — install.sh's container staging takes effect at the next bl...` and `Host-tool-tested: no — bats only in the container; cc-exit-scan.sh is carried ...` (truncated by `cut -c1-80`, full lines read).

**Evidence:** commit c0072034 message; `devcontainer-config/install.sh`, `devcontainer-config/cc-exit-scan.sh`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 14: Pre-mortem items 1-4: "(tested: the twelve in-entry A19 shapes, a table row, `seen, but revert it`)", "the comparison is against the filing commit ... (tested)", "a changed line is an added one (tested with the Needs line's route word)", "(tested: a heading quoted in a fence at the filing commit); a re-filing with an answer already in it adds nothing and declines (tested)"

**Location:** `docs/working/research-2026-12-09-git-exec-state-accept-rule.md:17-20`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each "tested" against a passing bats assertion. The "table row" listed beside the twelve shapes is itself one of them (A19 names it), a redundancy rather than an extra case.

The bats loop at `test/scripts/git-exec-state.bats:127-130` holds all twelve A19 in-entry shapes as the C2 rubric lists them (`docs/reviews/code-review-rubric-2026-12-09-feat-git-exec-state-c2.md:36`): `1. **Answer:** [2]` through `- **Answering "x" (date):** [2]`, `| Answer | [2] |` and `No, revert this.`. These assertions exist:
- an earlier-commit objection, `echo 'Hold on: [2]' ...; git commit -q -am obj` (`:142-144`);
- the route word rewritten, `sed -i 's/fyi/judgment/'` (`:145-146`);
- the quoted heading (`:147-153`);
- the re-filing (`:137-140`).

All passed.

**Evidence:** `test/scripts/git-exec-state.bats:124-162`; `.../fc3/logs/bats.txt`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 15: Pre-mortem item 5: "any line naming the ID (runs of hyphens and non-ASCII bytes folded), or continuing one, fenced or not (tested); a fault in that read refuses, whatever its exit status (pass 1, security F1)."

**Location:** `docs/working/research-2026-12-09-git-exec-state-accept-rule.md:21`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the exit statuses 0 with empty output, 1, 3 and a set -u death, plus the exit 2 paths in bats. Does not establish a kill by signal, which goes down the same `rc != 0` branch by reading.

```bash
# scripts/lib/git-exec-state.sh:229-231
  l="$(ges_files "$1")" && rc=0 || rc=$?
  [[ "$rc" -eq 0 && -n "$l" ]] || { ges_refuse "the owner's answers files could not be read: ${l//$'\n'/ } (exit $rc)"; return; }
  [[ "$l" == none ]] || { ges_decline "$1 is named in the owner's answers files at $l, not as seen, [1] or keep"; return; }
```

Executed with `ges_files` replaced in a copy (`logs/fault.txt`):

| Replacement body | Result | Baseline file |
|---|---|---|
| `exit 1` | `refuse ... (exit 1)` | none |
| `:` | `refuse ... (exit 0)` | none |
| `echo none; return 3` | `refuse ... none (exit 3)` | none |
| an unbound variable | `refuse ... (exit 1)` | none |
| `echo none` (control) | `baseline written:` | written |

**Evidence:** `scripts/lib/git-exec-state.sh:229-231`; command `timeout 120 ./fault.sh .../fc3/src .../fc3/wf BODY`, cwd `.../fc3`, exit 0 for each, 2026-12-10T09:11:05Z; `.../fc3/logs/fault.txt`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 16: "lib/git-exec-state.sh's GES_ENTRY_AWK copies the heading rule, entry end and the "quoted" refusal, and its GES_ADDED_AWK the Status field: change them with these."

**Location:** `scripts/lib/dev-cycle-read.sh:1163-1164`
**Type:** Architectural
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers what each copy reproduces. The heading rule and entry end match ANSWER_AWK. The "quoted" copy and the Status copy are both narrower than the rules they copy. This verdict does not judge whether the narrowing matters in practice. Its one observed effect is that a filing-commit file which `check_answer` would refuse is read instead.

ANSWER_AWK refuses the whole file when **any** question heading sits inside a fence:

```awk
# scripts/lib/dev-cycle-read.sh:1194
infence && /^### Q-[0123456789]+ / { if (!qline) qline = NR; inside = 0 }
```

GES_ENTRY_AWK sets `quoted` only for the entry's own heading:

```awk
# scripts/lib/git-exec-state.sh:129
f && substr($0, 1, 4) == "### " && ((h = substr($0, 5)) == id || index(h, id " ") == 1 || index(h, id "\t") == 1) { quoted = 1 }
```

The probe (`logs/awkprobe.txt`) fed both programs a Q-001 entry followed by a fenced `### Q-002 · y`. ANSWER_AWK printed `quoted 9`, while GES_ENTRY_AWK printed `E` and the entry's lines, the fenced Q-002 heading included. In E3 the filing commit held that shape and main's copy was fixed. `--check-answer` on the filing-commit tree refused it (`skip Q-001: line 9 ... is a question heading inside a code fence`), yet the baseline mode used it as the filed copy and wrote the baseline (`logs/e2e.txt`).

The Status copy works differently too. ANSWER_AWK takes the last ` · `-separated `**Status:**` field anywhere on the header line (`dev-cycle-read.sh:1198-1206`). GES_ADDED_AWK rewrites `ANSWERED` only at the end of a `**Needs:**` line (`git-exec-state.sh:142`).

The precise version would say: "copies the heading rule and entry end, and a narrower 'quoted' refusal (the entry's own heading only); GES_ADDED_AWK reads the Status field only as the line's last".

**Evidence:** `scripts/lib/dev-cycle-read.sh:1187-1229`, `scripts/lib/git-exec-state.sh:127-135,142`; `.../fc3/logs/awkprobe.txt`, `.../fc3/logs/e2e.txt` (E3)
**Legibility-target:** for-author

---

## Claim 17: "lib/git-exec-state.sh's ges_baseline matches rows 17 to 19 by their wording (a reworded row refuses there; git-exec-state.bats holds rows 17 and 19)."

**Location:** `scripts/lib/dev-cycle-read.sh:1370-1371`
**Type:** Architectural / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the wording match and which rows the bats suite reaches. Row 19 is held implicitly: the test asserts `declined:`, which needs the row 19 skip to pass the `case`, and does not assert the skip's text. Row 18 is untested, as the comment implies.

A reworded skip falls to `*) ... ges_refuse` (`scripts/lib/git-exec-state.sh:213`, quoted in Claim 1). In bats, the row 17 case asserts `--check-answer`'s `skip Q-001: docs/human-author/answers-* reads * but docs/human-author/answers-*` and then `baseline written` (`test/scripts/git-exec-state.bats:182-185`). The row 19 case is `obj 'Q-001: [2]' 1`. The entry reads `seen` (`unrecognized`) and the file reads `drop`, so check_answer prints row 19's skip, and the test asserts `declined:`. Both passed.

**Evidence:** `scripts/lib/git-exec-state.sh:208-214`, `scripts/lib/dev-cycle-read.sh:1477-1484`, `test/scripts/git-exec-state.bats:166,182-185`; `.../fc3/logs/bats.txt`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 18: "a line reads ok (ges_ok) when, after blanks, an optional "- " and an optional "ID:" (any case), and without a trailing "(from docs/human-author/answers-...:N)" ..., all that is left is seen, [1] or keep (any case); anything else, "seen, but revert it" or a bare "No." included, does not."

**Location:** `scripts/lib/git-exec-state.sh:109-112`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers ges_ok on the probed shapes. The suffix is stripped with or without a leading `ID:` (`seen (from docs/human-author/answers-x:3)` reads ok). That is consistent with "without a trailing", though a reader might assume the suffix needs the ID.

```awk
# scripts/lib/git-exec-state.sh:116-118
function ges_ok(l) { sub(/^[ \t]*(- )?/, "", l); if (toupper(substr(l, 1, length(id) + 1)) == id ":") l = substr(l, length(id) + 2)
  sub(/[ \t]*\(from docs\/human-author\/answers-[^)]*:[0123456789]+\)[ \t]*$/, "", l)
  gsub(/^[ \t]+|[ \t]+$/, "", l); l = tolower(l); return l == "seen" || l == "[1]" || l == "keep" }
```

The probe results (`logs/awkprobe.txt`):
- ok: `  - Q-001: Seen  `, `q-001: keep`, `- [1]` and `Q-001: [1] (from docs/human-author/answers-12-9-26.txt:1)`.
- not ok: `seen.`, `seen, but revert it`, `No.`, the `[2]` close, a close without `:N`, a close under `docs/other/`, `Q-001: Q-001: seen` and `* seen`.

**Evidence:** `scripts/lib/git-exec-state.sh:115-121`; `.../fc3/logs/awkprobe.txt`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 19: "(how the cycle closes an entry an answers file answered; that file line is read too)"

**Location:** `scripts/lib/git-exec-state.sh:111`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the close line's shape, as the skill writes it and build-loop.sh's `file_cleared` rebuilds it, and the read of the cited file line by `ges_files`. Does not establish the close for options other than [1], which decline by design.

The skill writes `Q-NNN: [N] (from PATH:LINE)` (`skills/dev-cycle/SKILL.md:1010`). `file_cleared` builds `r="$1: [$n] (from ${raw#"$r from "})"` (`scripts/build-loop.sh:3062`), where SRC is `check_answer`'s `$p:$l` and p is an `answers-*` path. The file line names the ID, so GES_FILE_AWK reads it. Bats test 7, "the cycle's close of a file answer", asserts `baseline written` with `Q-001: [1]` in the file and the close line in the entry. It passed.

**Evidence:** `scripts/build-loop.sh:3048-3063`, `skills/dev-cycle/SKILL.md:1003-1012`, `test/scripts/git-exec-state.bats:179-181`; `.../fc3/logs/bats.txt`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 20: "ges_names: the line names ID, in any case, each run of hyphens and non-ASCII bytes (a Unicode hyphen, a soft hyphen) read as one "-"."

**Location:** `scripts/lib/git-exec-state.sh:112-113`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers byte-level folding under `LC_ALL=C` (ges_files runs through `main_file`, which runs `env LC_ALL=C awk`, `dev-cycle-read.sh:614`). Does not establish behaviour under another locale, which no caller uses.

`gsub(/(-|[\200-\377])+/, "-", l)` (`:119`). The probe covered U+2011, U+00AD, U+2013, U+FF0D, `Q--001` and `Q-<U+00AD>-001`: every one names Q-001 (`logs/awkprobe.txt`).

**Evidence:** `scripts/lib/git-exec-state.sh:119-120`, `scripts/lib/dev-cycle-read.sh:614`; `.../fc3/logs/awkprobe.txt`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 21: "Entry ID's body (after FENCE_AWK; the heading rule and entry end copied from ANSWER_AWK, its "quoted" refusal too)"

**Location:** `scripts/lib/git-exec-state.sh:122`
**Type:** Architectural
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the fidelity of the copy. The heading rule and entry end are faithful. The "quoted" refusal is narrower, as the same comment's own gloss at `:124` ("ID's heading inside a fence") says. Does not establish any effect beyond the one in Claim 16.

This is the same finding as Claim 16, seen from the copy's side. ANSWER_AWK refuses on any `### Q-NNN ` line inside a fence (`dev-cycle-read.sh:1194`). The copy refuses only on ID's own heading (`git-exec-state.sh:129`). Executed: `quoted 9` against `E` for a fenced Q-002 heading (`logs/awkprobe.txt`). The precise version: "its 'quoted' refusal narrowed to ID's own heading".

**Evidence:** `scripts/lib/git-exec-state.sh:127-135`, `scripts/lib/dev-cycle-read.sh:1194`; `.../fc3/logs/awkprobe.txt`
**Legibility-target:** for-author

---

## Claim 22: ""L<TAB>NR<TAB>LINE" per line, fenced ones too, and "H<TAB>HASH" per unfenced hash line, after an "E" line; else "odd ...", "unbalanced N" (the whole file is refused, entry or not), "quoted" (ID's heading inside a fence) or "dup" (two entries); nothing when FILE holds no entry ID."

**Location:** `scripts/lib/git-exec-state.sh:123-125`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the output shapes and their precedence. "Per line" means the body lines after the heading; the heading line itself is not emitted. Does not cover a file holding two copies of the heading where one is fenced (that case is `quoted`).

```awk
# scripts/lib/git-exec-state.sh:135
END { if (odd) print "odd " odd " " oddwhy; else if (infence) print "unbalanced " fline; else if (quoted) print "quoted"; else if (heads > 1) print "dup"; else if (heads) { print "E"; for (i = 1; i <= n; i++) print o[i] } }'
```

The probe (`logs/awkprobe.txt`) gave these results:
- An unclosed fence in a file with no Q-001 entry printed `unbalanced 4`, so the whole file is refused whether or not it holds the entry.
- A file with no entry printed nothing.
- The entry's own heading quoted inside a fence printed `quoted`.
- In the entry, fenced lines came out as `L` records but not as `H` records.

**Evidence:** `scripts/lib/git-exec-state.sh:127-135`; `.../fc3/logs/awkprobe.txt`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 23: "Over the filed entry's L records, then the current one's: "ok" when a non-blank line was added (beyond the filed copies of it) and every such line reads ok; the first that does not, as its line number; nothing when none was added. A Needs line's Status ANSWERED reads as OPEN on both sides, so marking the entry answered adds no line."

**Location:** `scripts/lib/git-exec-state.sh:136-138`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the multiset count, the blank rule and the output. The Status rewrite holds when Status is the Needs line's last field (questions.sh's order). With a field after it, the Needs line counts as added and the baseline declines, which is the fail-closed side.

The code is quoted in Claim 2. The probe results: `ok`, then `4` for the status-not-last case, nothing for a blank-only addition, `5` for a duplicate and `ok` for a reorder (`logs/awkprobe.txt`).

**Evidence:** `scripts/lib/git-exec-state.sh:140-148`; `.../fc3/logs/awkprobe.txt`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 24: "One answers file: the first line that names ID (ges_names), or continues one (the next lines up to a blank one or one starting with a question ID), and does not read ok, as its line number; fenced lines too. Nothing when there is none."

**Location:** `scripts/lib/git-exec-state.sh:149-150`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the continuation window and the fenced-line read. "Starting with a question ID" is tested after an optional leading "- " and blanks, in any case. A file FENCE_AWK refuses prints `odd`/`unbalanced`, which `main_file` turns into a fault (Claim 26), not "nothing".

The code is quoted in Claim 3. The probe results (`logs/awkprobe.txt`):
- `note\nQ-001: [1]\nkeep` prints nothing.
- `Q-002: x\nsee Q-001` prints `2`.
- An unclosed fence prints `unbalanced 1`.

Bats test 7 runs `obj $'```\nQ-001: [2]\n```' 2`, the fenced case, and it declines.

**Evidence:** `scripts/lib/git-exec-state.sh:152-157`; `.../fc3/logs/awkprobe.txt`, `.../fc3/logs/bats.txt`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 25: "as the newest commit reachable from main that holds it while none of its parents does holds it. Candidates: git log -G, the non-merge commits whose diff adds or removes a "### ID" heading line (a filing adds one; merges are not listed, and add no line of their own). 1 with GES_WHY when no commit files it or a read fails. So an entry re-filed, or moved in two commits, counts from its newest filing."

**Location:** `scripts/lib/git-exec-state.sh:170-173`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the candidate list (merges excluded, the heading regex with a blank or end-of-line after the ID) and the filing test. "Add no line of their own" holds for an ordinary merge. A merge that adds the heading in its own resolution is not found, and the run refuses (E2). "Newest" assumes git log's default commit-date order matches ancestry, which holds unless commit dates are skewed.

```bash
# scripts/lib/git-exec-state.sh:175-182
  mapfile -t cs < <(git log --no-textconv --no-ext-diff --format=%H -G"^### $GES_ID([[:blank:]]|\$)" "$MAIN_SHA" -- docs/working/questions.md docs/working/questions-archive.md && echo ok)
  [[ "${cs[-1]:-}" == ok ]] || { GES_WHY="the default branch's history of the questions files could not be read"; return 1; }
  for c in "${cs[@]:0:${#cs[@]}-1}"; do
    ges_at "$c" || return 1; [[ -n "$GES_OUT" ]] || continue; f="$GES_OUT"
    ps="$(git rev-parse "$c^@")" || { GES_WHY="the parents of ${c:0:12} could not be listed"; return 1; }
    for p in $ps ""; do [[ -n "$p" ]] || { GES_OUT="$f"; return 0; }; ges_at "$p" || return 1; [[ -z "$GES_OUT" ]] || break; done
  done
  GES_WHY="no commit on the default branch files $GES_ID"; return 1
```

Executed (`logs/e2e.txt`): E1, a side-branch filing merged with `--no-ff`, listed only the side commit and accepted. E2, the evil merge, listed nothing and refused. E5, a heading with a tab after the ID, was found and accepted, so `[[:blank:]]` works under `-G`.

**Evidence:** `scripts/lib/git-exec-state.sh:174-183`; `.../fc3/logs/e2e.txt` (E1, E2, E5)
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 26: "ges_files ID: the first answers-file line on main GES_FILE_AWK flags, as "PATH:LINE", or "none" (exit 0); any other exit is a fault (2 printing why; a death in the subshell too). Every answers file, no Opened: window: a line can only decline."

**Location:** `scripts/lib/git-exec-state.sh:184-185`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the exit contract and ges_baseline's handling of it. Exit 0 also covers `PATH:LINE` (the comment's "(exit 0)" applies to both outputs). An unreadable answers file blocks whatever its date.

```bash
# scripts/lib/git-exec-state.sh:186-196
ges_files() {
  local ents=() e p; answers_index || { echo "$ANS_WHY"; return 2; }
  [[ ${#ANS_BAD[@]} -eq 0 ]] || { echo "an answers file cannot be read, and it may object: ${ANS_BAD[0]#*$'\t'}"; return 2; }
  nul_list ents git ls-tree -z --full-tree "$MAIN_SHA" -- docs/human-author/ || { echo "docs/human-author/ could not be listed on the default branch"; return 2; }
  for e in "${ents[@]}"; do
    p="${e#*$'\t'}"; isanswers "$p" "${e%% *}" || continue
    main_file "$p" "$(printf 'BEGIN { id = "%s" }' "$1")$GES_OK_AWK$GES_FILE_AWK" || { echo "$FILE_WHY"; return 2; }
    [[ -z "$FILE_OUT" ]] || { printf '%s:%s\n' "$p" "$FILE_OUT"; return 0; }
  done
  echo none
}
```

A non-100644 answers file is skipped by `isanswers ... || continue`. answers_index has already put it in ANS_BAD, though, so `ges_files` returns 2 before the loop. That ANS_BAD check carries no date test, unlike check_answer's row 15. E4, an executable `answers-x.txt`, was refused, but by `check_answer` first (row 15 wording, `logs/e2e.txt`). The fault exits are covered in Claim 15. Bats' unclosed-fence case refuses through the `return 2` path.

**Evidence:** `scripts/lib/git-exec-state.sh:186-196,229-231`, `scripts/lib/dev-cycle-read.sh:1283-1324`; `.../fc3/logs/fault.txt`, `.../fc3/logs/e2e.txt` (E4), `.../fc3/logs/bats.txt`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 27: "write the baseline only when entry ID is ANSWERED on main's commit (check_answer refuses a malformed or duplicated entry, or an unreadable answers file in its window), a line was added ... and every added line reads seen, [1] or keep (GES_ADDED_AWK), so does every answers-file line naming ID (GES_FILE_AWK), and its hash lines (identical copies count once) carry the current hash. ... One line, exit 0: written, changed again, declined (revert or explain), or refuse (a fault, or an entry not ready)."

**Location:** `scripts/lib/git-exec-state.sh:197-202`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the order of the gates and the one-line, exit-0 output, including a subshell death through `ges_run`. Does not establish `check_answer`'s refusals beyond the probed ones (the row table owns them).

The function was read from `:205` to `:241`. Every exit path is a single `echo`: `ges_refuse`, `ges_decline`, `changed again: ...` or `baseline written:`. Multi-line text is folded with `${x//$'\n'/ }`. dev-cycle.sh runs `ges_run ges_baseline "${CHECK_ARGS[0]}"; exit` (`scripts/dev-cycle.sh:238`), and `ges_run` turns a non-zero subshell exit into one `refuse baseline: the state was NOT checked: ...` line (`:242-245`). Every run in E1-E7 and fault.sh exited 0 with one result line. The unbound-variable case also printed bash's own error on stderr (`logs/fault.txt`).

**Evidence:** `scripts/lib/git-exec-state.sh:203-245`, `scripts/dev-cycle.sh:234-238`; `.../fc3/logs/e2e.txt`, `.../fc3/logs/fault.txt`, `.../fc3/logs/bats.txt`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 28: "The baseline mode accepts only when every non-blank line added to the entry since the commit that filed it reads `seen`, `[1]` or `keep` (optionally after `- ` and `Q-NNN:`, or before the `(from PATH:LINE)` of a file answer's close), and so does every answers-file line naming the ID or continuing one"

**Location:** `skills/dev-cycle/SKILL.md:447`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the sentence as a statement of necessary conditions. It leaves out the at-least-one-added-line condition, which "only when" does not contradict. The "or" between the two optional parts is not exclusive: the code accepts both together. PATH must be a `docs/human-author/answers-` path.

This matches Claims 2, 3 and 18. `(from PATH:LINE)` is stripped only when the path starts `docs/human-author/answers-` and ends `:digits` (`git-exec-state.sh:117`). The cycle's close always cites such a path (Claim 19).

**Evidence:** `scripts/lib/git-exec-state.sh:116-118,140-157`; `.../fc3/logs/awkprobe.txt`, `.../fc3/logs/bats.txt`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 29: "(an answers file's `seen` stays open, as any unrecognized file answer does)"

**Location:** `skills/dev-cycle/SKILL.md:447`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `--check-answer`'s reading and the skill's rule that the cycle keeps such an entry open. Does not establish that a cycle session follows the rule (prose, not a gate). `--file-answered` does refuse a non-option close, through `file_cleared`.

`option("seen")` matches none of `[1]`-`[3]` or `1|2|3|keep|drop|done`, so it returns `unrecognized` (`scripts/lib/dev-cycle-read.sh:1171-1185`). In E7, `--check-answer` printed `unrecognized Q-001 from docs/human-author/answers-12-10-26.txt:1`. The skill says: "An `unrecognized` answer (prose or a [4]), a `skip` and an entry that already holds an answer line of its own ... stay open" (`skills/dev-cycle/SKILL.md:1012-1013`). `file_cleared` refuses unless `check_answer` reads keep, drop or done from a file (`scripts/build-loop.sh:3058-3061`).

**Evidence:** `scripts/lib/dev-cycle-read.sh:1170-1185`, `skills/dev-cycle/SKILL.md:1003-1013`, `scripts/build-loop.sh:3052-3063`; `.../fc3/logs/e2e.txt` (E7)
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 30: "So a day's file holds iterations past UTC midnight (before it, east of UTC), because the file takes the local date and the branch name UTC: look for an iteration in the file of its local date, not its branch's date"

**Location:** `skills/dev-cycle/SKILL.md:1268-1269`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the date sources the skill and the digest use. Does not establish that a session always runs with the container's local zone.

The record is "dated as the digest dates (`date +%F`, local time; the branch name's DATE-HHMM is UTC)" (`skills/dev-cycle/SKILL.md:1262-1263`). The digest's `TODAY="${DEV_CYCLE_TODAY:-$(date +%F)}"` (`scripts/dev-cycle.sh:165`) and the branch's "(UTC time; a name taken: the next minute)" (`SKILL.md:417`) bear that out.
- West of UTC, a local day runs past UTC midnight, so its file holds branches dated the next UTC day.
- East of UTC, a local day starts before UTC midnight, so its file holds branches dated the previous UTC day ("before it").

**Evidence:** `skills/dev-cycle/SKILL.md:417,1262-1269`, `scripts/dev-cycle.sh:165`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 31: "Size: 694 code lines against main"

**Location:** commit 3797b4fa message
**Type:** Configuration
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the count by the research doc's own method (`git diff --numstat refs/heads/main -- . ':!docs'`). Does not establish what method gave 694.

The count is 636 + 61 = 697 at 3797b4fa, against main 4d7dacc0, which is also its merge base (Claim 10). The conclusion, under the ~800 limit, holds. Rubric A9 already records this, and the commit message cannot be changed. The precise figure is 697.

**Evidence:** command `git diff --numstat refs/heads/main 3797b4fa -- . ':!docs' | awk ...`, cwd: the worktree, exit 0, 2026-12-10 (output reproduced in Claim 10)
**Legibility-target:** for-author

---

## Claim 32: "Tests: every A19 example, "seen, but revert it", an earlier-commit objection, a rewritten filed line, archive moves."

**Location:** commit 3797b4fa message
**Type:** Reference
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the "every A19 example" part at 3797b4fa. The other four listed tests exist at that commit. e898d91d adds the missing shapes, so at HEAD the suite does hold all twelve in-entry shapes (Claim 14).

At 3797b4fa the entry loop holds `'1. **Answer:** [2]' '#### Answer: [2]' '**Reply:** [2]' 'No, revert this.' ... '| Answer | [2] |'` (`git show 3797b4fa:test/scripts/git-exec-state.bats:127-128`). That is 5 of A19's 12 in-entry shapes. `- [ ] Answer: [2]`, `**Answer** [2]`, `Answered on 12-9: [2]`, `**Answers:** [2]`, `**Owner answer:** [2]`, `~~Answer: [2]~~` and `- **Answering "x" (date):** [2]` arrive only in e898d91d. Rubric A6 records this, and e898d91d's Notes say so. It is not fixable in history.

**Evidence:** `test/scripts/git-exec-state.bats:127-130` (HEAD) against 3797b4fa's `:127-128`; `docs/reviews/code-review-rubric-2026-12-09-feat-git-exec-state-c2.md:36`
**Legibility-target:** for-author

---

## Claim 33: "The filing commit is the newest commit on the default branch that holds the entry while none of its parents does (git log -S on the heading)."

**Location:** commit 3797b4fa message
**Type:** Staleness
**Verdict:** Stale
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the mechanism named. It was true at 3797b4fa (`-S"### $GES_ID"`, its `git-exec-state.sh:170`). The code has used `-G` since e898d91d, whose message says so.

HEAD runs `git log ... -G"^### $GES_ID([[:blank:]]|\$)"` (`scripts/lib/git-exec-state.sh:175`). The newest-filing definition is unchanged.

**Evidence:** `scripts/lib/git-exec-state.sh:175`; `git show 3797b4fa:scripts/lib/git-exec-state.sh` line 170
**Legibility-target:** for-author

---

## Claim 34: "Size: 723 code lines against main"

**Location:** commit e898d91d message
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the count at e898d91d and at HEAD (identical, since 01a51fe6 touches only docs/reviews). Uses the research doc's method.

`git diff --numstat refs/heads/main e898d91d -- . ':!docs'` gives 662 + 61 = 723, and the same at 01a51fe6.

**Evidence:** command as above, cwd: the worktree, exit 0, 2026-12-10 (output reproduced in Claim 10)
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 35: "Tests: the seven untested A19 shapes, a soft hyphen, a file answer's close, check_answer's row 17, a quoted heading at the filing commit."

**Location:** commit e898d91d message
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the test diff of e898d91d. It also adds an eighth string to the entry loop (`Q-001: [2] (from docs/human-author/answers-12-9-26.txt:1)`), a `[2]` close that must decline, which the list does not name.

`git show e898d91d -- test/scripts/git-exec-state.bats` adds the following, and all of them passed (`logs/bats.txt`):
- the seven A19 shapes missing at 3797b4fa (Claim 32);
- `obj $'Q\xc2\xad001: [2]' 1  # a soft hyphen`;
- `ans 'Q-001: [1] (from docs/human-author/answers-12-9-26.txt:1)'; bmode  # the cycle's close of a file answer`;
- the row 17 block;
- the quoted-heading block.

**Evidence:** `test/scripts/git-exec-state.bats:129-130,147-153,174,179-185`; `.../fc3/logs/bats.txt`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 36: "A1: ges_files prints "none" when no line objects; any other result or exit status, a death in its subshell included, refuses."

**Location:** commit e898d91d message
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the fault paths. "Any other result" reads as any result other than `none` or an objection. An objection, `PATH:LINE` with exit 0, declines rather than refuses. So would any other non-empty output with exit 0, a case `ges_files` never produces.

Claim 15's table shows empty output with exit 0, exits 1 and 3, and a set -u death all refusing, with no baseline written (`logs/fault.txt`).

**Evidence:** `scripts/lib/git-exec-state.sh:229-231`; `.../fc3/logs/fault.txt`
**Legibility-target:** for-orchestrator-synthesis

---

## Claims Requiring Attention

### Incorrect
- **Claim 32** (commit 3797b4fa message): "Tests: every A19 example". At that commit the suite held 5 of the 12 in-entry shapes. Already recorded (rubric A6), and e898d91d adds the other seven. History cannot be edited, so nothing to fix beyond the acknowledgement already in e898d91d's Notes.

### Stale
- **Claim 33** (commit 3797b4fa message): "git log -S on the heading". The code now uses `-G` with an anchored heading regex (e898d91d says so).

### Mostly Accurate
- **Claim 16** (`scripts/lib/dev-cycle-read.sh:1163-1164`): GES_ENTRY_AWK's "quoted" refusal is narrower than ANSWER_AWK's. It refuses only ID's own heading inside a fence, while ANSWER_AWK refuses any question heading there. GES_ADDED_AWK reads Status only as the last field. Executed: a filing-commit file that `--check-answer` refuses (a fenced `### Q-002`) is used as the filed copy and the baseline is written. Say "a narrower copy", or widen the copy.
- **Claim 21** (`scripts/lib/git-exec-state.sh:122`): the same narrowing, seen from the copy's side ("its 'quoted' refusal too"). The gloss at `:124` already says "ID's heading", so the two lines of the comment disagree on scope.
- **Claim 31** (commit 3797b4fa message): "Size: 694". It is 697 by the doc's method. Already recorded (A9), and the research doc carries 697.

### Unverifiable
- None.

## Goal-Alignment Note
- Success criterion (restated verbatim): a code-fact-check report saved at the output path below (first line "Commit: 01a51fe6"), structured per the skill, every claim tagged with Legibility-target, ending with the Goal-Alignment Note.
- Answered: yes. All five claim groups were checked, 29 of the 36 claims by execution (bats 12/12, awk probes, end-to-end scratch repos E1-E7 and a `ges_files` fault injection).
- Out of scope: the C2 code carried over unchanged from 82c52102 (GES_PERL, ges_section, cc-exit-scan.sh), apart from where the accept rule calls it. The docs/reviews records, per the brief.
- Escalate: Claims 16 and 21. The "quoted" refusal copied into GES_ENTRY_AWK is narrower than ANSWER_AWK's (A7's fix covers only the entry's own heading). At the filing commit, a questions file that `check_answer` would refuse whole (another entry's heading inside a fence) is read and accepted (E3). The effect is small, since the fenced lines join the filed copy and can only hide an added line identical to one of them. It is still a comment and coupling mismatch, a candidate amber for the rubric. Everything else verified. Claims 31-33 are immutable history and already acknowledged.
- Decisions I made: I treated 3797b4fa's commit-message claims as in scope (the brief names that commit), verdicted them, and marked them as already acknowledged. I left the hallucination log alone, because the brief allows no edit outside this report and no claim fabricates a symbol.
