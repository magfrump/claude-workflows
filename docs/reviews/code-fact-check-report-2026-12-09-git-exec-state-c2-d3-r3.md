Commit: 1681d9e4

# Code Fact-Check Report

**Replication:** k=3 (replicate r3)
**Repository:** claude-workflows, worktree /workspace/.worktrees/wt-2026-12-07-git-exec-state-c2 (branch feat/git-exec-state-c2)
**Scope:** full branch `git diff e9e38cce...1681d9e4`, docs/reviews/ excluded; claims 1-10 of the shared brief, checked against their consumers (scripts/lib/dev-cycle-read.sh, scripts/dev-cycle.sh, test/scripts/git-exec-state.bats)
**Checked:** 2026-12-09
**Total claims checked:** 12
**Summary:** 9 verified, 1 mostly accurate, 0 stale, 2 incorrect, 0 unverifiable

Hallucination log (docs/reviews/hallucination-patterns.md) read: no claim matches a logged pattern, and neither Incorrect below is a fabricated symbol, so nothing is appended.

Execution provenance (all runs in fresh `mktemp -d` dirs, under `timeout`, no process left running; logs in the scratch dir, not the worktree):
- E1: `timeout 600 bats test/scripts/git-exec-state.bats`, cwd the worktree, 2026-12-09T21:54:01Z to 21:55:26Z, exit 0, 12/12 ok. Log: /tmp/claude-1000/s/749409159764/scratchpad/2026-12-07-git-exec-state-c2/fc-r3/bats.log
- E2: `timeout 300 bash fc-r3/e2e.sh <worktree>`, cwd a fresh temp dir (git init, hardened env as the bats setup, real `scripts/dev-cycle.sh --git-exec-baseline Q-001` per case), ~2026-12-09T21:58Z, exit 0. Log: /tmp/claude-1000/s/749409159764/scratchpad/2026-12-07-git-exec-state-c2/fc-r3/e2e.log
- E3: `timeout 300 bash fc-r3/e2e2.sh <worktree>` (same harness, extra cases), cwd a fresh temp dir, ~2026-12-09T22:02Z, exit 0. Log: /tmp/claude-1000/s/749409159764/scratchpad/2026-12-07-git-exec-state-c2/fc-r3/e2e2.log
- E4: pure awk comparison of `GES_SEEN_AWK` (ANSWER_AWK + seen) against `GES_ENTRY_AWK` on 32 single-answer-line entries, both libs sourced, cwd a fresh temp dir, ~2026-12-09T21:57Z, exit 0 (output inline in this report's claim 3b; harness h.sh/cases.txt were in that temp dir).
- E5: pr-prep step 1a's size command, cwd the worktree, exit 0. Log: /tmp/claude-1000/s/749409159764/scratchpad/2026-12-07-git-exec-state-c2/fc-r3/size.log

---

## Claim 1: "uses check_answer, OPTION_AWK, ANSWER_AWK, answers_index (ANS_BAD), isanswers, nul_list, main_file (FILE_OUT, FILE_WHY), main_entry, FENCE_AWK, rawfile and MAIN_SHA (dev-cycle-read.sh)"

**Location:** `scripts/lib/git-exec-state.sh:8-10`
**Type:** Architectural
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers every reader-lib name the lib's code references (functions and globals, grepped against dev-cycle-read.sh definitions); does not establish the transitive names those functions use (main_by_name, ROOT_REAL, entry_why), which the header does not claim to list.

Every listed name is used and defined in the reader lib, but one reader-lib global the lib reads is missing: `ANS_WHY`, set by `answers_index` on a listing failure and echoed by `ges_objection`:

```bash
# scripts/lib/git-exec-state.sh:148
  local ents=() e p n r; answers_index || { echo "$ANS_WHY"; return 2; }
```

```bash
# scripts/lib/dev-cycle-read.sh:1281
ANS_FOR=""; ANS_ROWS=(); ANS_BAD=(); ANS_WHY=""
```

A grep of every lowercase word in git-exec-state.sh against `^name()` definitions in dev-cycle-read.sh finds answers_index, check_answer, git_harden, isanswers, main_entry, main_file, nul_list, rawfile; `git_harden` appears only in the header's prose ("Caller: dev-cycle.sh after git_harden"), not as a call (paraphrased — no quote available because the claim is about absence: grep output over the whole file). Precise version: add `ANS_WHY` beside `ANS_BAD` ("answers_index (ANS_BAD, ANS_WHY)").

**Evidence:** `scripts/lib/git-exec-state.sh:8-10`, `scripts/lib/git-exec-state.sh:148`, `scripts/lib/dev-cycle-read.sh:1281-1290`
**Legibility-target:** for-author

---

## Claim 2: "The scan's scan_std_worktrees has its own layout test (the exit warning's), stricter but for path bytes; the two are not shared."

**Location:** `scripts/lib/git-exec-state.sh:28`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the comparison of the two tests' acceptance conditions as written (P's location and name, commondir content, hooks, other records, the .git back-pointer, path charset); does not establish an exhaustive equivalence proof of every branch of scan_std_worktrees (lines past the commondir loop were read from its header contract, not traced case by case).

GES_PERL accepts any absolute plain-byte context P whose only records are a `../..` commondir and a missing hooks dir, with at most one `dotgit` naming it:

```perl
# scripts/lib/git-exec-state.sh:39-45
for my $p (grep { $_ ne "-" && m{\A/[A-Za-z0-9._/-]+\z} } keys %by) { my ($c, $h, $odd, @d) = (0, 0, 0);
  ...
  next if $odd || !$c || !$h || @d > 1; my $w = "";
  if (@d) { next unless $d[0] =~ m{\A(/[A-Za-z0-9._/-]+)/\.git\z}; $w = $1 } $drop{$p} = $w; }
```
(excerpt elides :40-43, read; the loop ends at :45 — read)

scan_std_worktrees additionally requires P to be `<common>/worktrees/<n>` with `<n>` of `[A-Za-z0-9._-]`, exact `gitdir:` back-pointers and on-disk checks, but compares paths as `%q` strings (any bytes):

```bash
# devcontainer-config/cc-exit-scan.sh:1258-1261
    case "$q" in "$pre"*/commondir) ;; *) return 1 ;; esac
    n="${q#"$pre"}"; n="${n%/commondir}"
    [[ "$n" =~ ^[A-Za-z0-9._-]+$ ]] && [ "$n" != . ] && [ "$n" != .. ] || return 1
```
(excerpt ends :1261; enclosing scan_std_worktrees continues past it — read through the commondir loop; the remainder per its header :1187-1207 — read)

So the scan is stricter everywhere except that GES_PERL's own `[A-Za-z0-9._/-]` path filter is narrower than the scan's `%q` comparison — "stricter but for path bytes" holds.

**Evidence:** `scripts/lib/git-exec-state.sh:25-28`, `scripts/lib/git-exec-state.sh:39-47`, `devcontainer-config/cc-exit-scan.sh:1187-1261`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 3a: "'A LINE READING' per answer-like line (after an optional "- ", "ID:" or a bold "**answer" label; the text after its first colon read by option(), GES_SEEN_OPT's)"

**Location:** `scripts/lib/git-exec-state.sh:110-112`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers which lines GES_ENTRY_AWK treats as answer lines and which text it hands to option(); does not establish that this set equals every line a reader would call an answer (`**Answer**: [2]`, `Q-001 [2]` without a colon and `> Q-001: [2]` are read by neither this nor ANSWER_AWK, and a second such line lets the baseline through, E2), nor how well the span it picks matches ANSWER_AWK's (claim 3b).

```awk
# scripts/lib/git-exec-state.sh:121-123
{ l = $0; sub(/^- /, "", l)
  if (index(l, id ":") == 1) print "A\t" NR "\t" option(substr(l, length(id) + 2))
  else if (tolower(l) ~ /^\*\*answer(:|ed| \()/) print "A\t" NR "\t" option(index(l, ":") ? substr(l, index(l, ":") + 1) : "") }'
```
(this is the program's last rule; GES_ENTRY_AWK starts :114 — read)

The label regex is the same as ANSWER_AWK's `low !~ /^\*\*answer(:|ed| \()/` (`scripts/lib/dev-cycle-read.sh:1212`). E4 shows the two agree on which lines are answer lines in all 32 cases (`**Answer**: [2]` and `**Answer** [1]` are no answer line to either: `<none>` vs ANSWER_AWK's no-answer `unrecognized`).

**Evidence:** `scripts/lib/git-exec-state.sh:114-123`, `scripts/lib/dev-cycle-read.sh:1208-1222`, E4 (inline in claim 3b), /tmp/claude-1000/s/749409159764/scratchpad/2026-12-07-git-exec-state-c2/fc-r3/e2e.log
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 3b: "A shape this parses worse than ANSWER_AWK reads unrecognized: it can only decline."

**Location:** `scripts/lib/git-exec-state.sh:112`
**Type:** Invariant
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers bold-label lines whose first colon precedes ANSWER_AWK's chosen `:**` with no `: ` before it; does not establish how often such shapes occur in real entries (none of the real archive shapes checked differ: `**Answer:** X`, `**Answered**: X`, `**Answer (…):** X` all agree), and the `ID:` branch is unaffected (identical to ANSWER_AWK).

GES_ENTRY_AWK reads the text after the label's first colon; ANSWER_AWK reads after `:**` when it comes before any `: `:

```awk
# scripts/lib/dev-cycle-read.sh:1213-1221
  rest = substr(line, 3)
  if ((c = index(rest, ":**")) > 0 && (c < (d = index(rest, ": ")) || !d)) {
    rest = substr(rest, c + 3)
  } else if ((c = index(rest, ": ")) > 0) {
    ...
  } else next
  result = option(rest); done = 1
```
(excerpt elides :1216-1219, read; the `!done` rule ends :1222 — read)

For `**Answer:1:** [2]` or `**Answer:keep:** [2]`, ANSWER_AWK's span is ` [2]` (drop) but GES_ENTRY_AWK's is `1:** [2]` / `keep:** [2]`, which the option rule reads as keep (a word followed by `:`). So a shape parsed differently reads keep, not unrecognized. E4 shows the divergence for `**Answer:1** [2]` too (ANSWER_AWK: no answer line; GES: keep). End to end, as the second answer line under `- **Answer:** seen`:

```
seen then **Answer:1:** [2]              -> baseline written: 14dd5173…
seen then **Answer:keep:** [2]           -> baseline written: 14dd5173…
seen then **Answer:** [2]                -> declined: Q-001's answer at docs/working/questions.md:9 reads drop, …
```
(E2 log lines, quoted)

As the first answer line the same shape declines (w is ANSWER_AWK's drop, E3), so the hole is limited to a second or later bold label in contrived colon placement. Precise version: "a shape parsed differently can read keep only when the text after its first colon starts with seen, [1], 1 or keep."

**Evidence:** `scripts/lib/git-exec-state.sh:112-123`, `scripts/lib/git-exec-state.sh:184-188`, `scripts/lib/dev-cycle-read.sh:1208-1222`, /tmp/claude-1000/s/749409159764/scratchpad/2026-12-07-git-exec-state-c2/fc-r3/e2e.log, /tmp/claude-1000/s/749409159764/scratchpad/2026-12-07-git-exec-state-c2/fc-r3/e2e2.log
**Legibility-target:** for-author

---

## Claim 4: "A "ID:" line reads its text, or for a bare one its next non-blank line outside fences unless that is another "Q-NNN:" line (ANSWERS_FILE_AWK's HINT rule; none reads unrecognized); any other line naming ID … reads "mentioned"."

**Location:** `scripts/lib/git-exec-state.sh:130-132`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers GES_FILE_AWK's bare-line, fence, next-Q-line, end-of-file and mention branches against ANSWERS_FILE_AWK's HINT rule; does not establish that a fenced line naming ID is read (it is not, by design, as ANSWERS_FILE_AWK), nor that a bare line's consumed next line is also scanned for a mention (it is not: `next`).

```awk
# scripts/lib/git-exec-state.sh:136-142
fence($0) { if (pend) print pend "\tunrecognized"; pend = 0; next }
{ t = $0; sub(/^- /, "", t) }
pend && t ~ /^Q-[0123456789]+:/ { print pend "\tunrecognized"; pend = 0 }
pend && t !~ /^[ \t]*$/ { print pend "\t" option(t); pend = 0; next }
index(t, id ":") == 1 { r = substr(t, length(id) + 2); if (r ~ /^[ \t]*$/) pend = NR; else print NR "\t" option(r); next }
{ s = $0; while (match(s, /Q-[0123456789]+/)) { if (substr(s, RSTART, RLENGTH) == id) { print NR "\tmentioned"; next } s = substr(s, RSTART + RLENGTH) } }
END { if (pend) print pend "\tunrecognized" }'
```

ANSWERS_FILE_AWK's HINT is cleared by a fence and by a following `Q-NNN:` line, and set from the next non-blank `- `-stripped line (`scripts/lib/dev-cycle-read.sh:1243-1255`) — same rule. E2: bare then fence, bare then `Q-002:`, bare at EOF all decline "reads unrecognized"; bare then `seen` writes; `* Q-001: [2]` and `Q-001 - [2]` decline "reads mentioned"; `Q-0011: [2]` is not a mention (whole-token compare).

**Evidence:** `scripts/lib/git-exec-state.sh:130-142`, `scripts/lib/dev-cycle-read.sh:1243-1255`, /tmp/claude-1000/s/749409159764/scratchpad/2026-12-07-git-exec-state-c2/fc-r3/e2e.log
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 5: "ges_objection ID: the first answers-file line on main that answers or names ID other than seen, [1] or keep … (exit 0); nothing when there is none (exit 1); exit 2 … when a file cannot be read. Every answers file, with no Opened: window"

**Location:** `scripts/lib/git-exec-state.sh:143-146`
**Type:** Behavioral / Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the exit contract, the all-files/no-window iteration, refusal on any ANS_BAD entry (non-100644, directory, FENCE_AWK refusal, no adding commit), and the injected `BEGIN { id = … }` program; does not establish reading of files outside `docs/human-author/answers-*` at the top level (not answers files by `isanswers`), nor FENCE_AWK detection by main_file itself for this program (GES_FILE_AWK prints no `odd`/`unbalanced`, so that detection rests on the earlier ANS_BAD check, which reads the same files with ANSWERS_FILE_AWK).

```bash
# scripts/lib/git-exec-state.sh:147-159
ges_objection() {
  local ents=() e p n r; answers_index || { echo "$ANS_WHY"; return 2; }
  [[ ${#ANS_BAD[@]} -eq 0 ]] || { echo "an answers file cannot be read, and it may object: ${ANS_BAD[0]#*$'\t'}"; return 2; }
  nul_list ents git ls-tree -z --full-tree "$MAIN_SHA" -- docs/human-author/ || { echo "docs/human-author/ could not be listed on the default branch"; return 2; }
  for e in "${ents[@]}"; do
    p="${e#*$'\t'}"; isanswers "$p" "${e%% *}" || continue
    main_file "$p" "$GES_SEEN_OPT$(printf 'BEGIN { id = "%s" }' "$1")$GES_FILE_AWK" || { echo "$FILE_WHY"; return 2; }
    ...
  done
  return 1
}
```
(excerpt elides :154-156, read; function ends :159 — read)

ANS_BAD is checked with no date test, so an unreadable file of any date returns 2; files skipped by `isanswers PATH MODE` (non-100644) are exactly those answers_index already put in ANS_BAD (`scripts/lib/dev-cycle-read.sh:1311-1314`). The ID reaching `printf` is already validated: dev-cycle.sh's arg check `"${2:-}" =~ ^Q-[0-9]+$` (`scripts/dev-cycle.sh:146`) and check_answer's row 1. E3: a 100755 answers file and an `answers-dir` directory refuse; bats case 7 (E1): an unclosed fence refuses; Opened: 2099 still declines on an older objection.

**Evidence:** `scripts/lib/git-exec-state.sh:143-159`, `scripts/lib/dev-cycle-read.sh:602-618`, `scripts/lib/dev-cycle-read.sh:1281-1323`, `test/scripts/git-exec-state.bats:142-165`, /tmp/claude-1000/s/749409159764/scratchpad/2026-12-07-git-exec-state-c2/fc-r3/e2e2.log, /tmp/claude-1000/s/749409159764/scratchpad/2026-12-07-git-exec-state-c2/fc-r3/bats.log
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 6: "check_answer's conflict rows (17 to 19: two sources reading different options, which a seen against [1] is to it) go on to that reading, which declines any option but keep … an entry with no answer line declines"

**Location:** `scripts/lib/git-exec-state.sh:160-166`, `scripts/lib/git-exec-state.sh:172-178`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the two case patterns against check_answer's row 17/18/19 message texts and every other skip text, and the decline/refuse split for conflicts, faults and a missing answer line; does not establish behavior for answers-file names that themselves contain " reads … but docs/human-author/answers-" (hostile naming, out of scope under S1).

```bash
# scripts/lib/git-exec-state.sh:172-178
  case "$out" in
    "keep $1"|"done $1"|"drop $1"|"unrecognized $1") ;;
    "open $1"|*" $1 from "*) ges_refuse "$1 is not marked ANSWERED in the questions files on the default branch"; return ;;
    "skip $1: its entry in docs/working/questions"*" reads "*" but docs/human-author/answers-"*) ;;
    "skip $1: docs/human-author/answers-"*" reads "*" but docs/human-author/answers-"*" reads "*) ;;
    *) out="${out#"skip $1: "}"; ges_refuse "${out//$'\n'/ }"; return ;;
  esac
```

Row texts: 17 `"skip $a: $src reads $fr but $p:$l reads $res"`, 18 `"skip $a: its entry in $where reads $hit but $p:$l, a bare $a: line, has $t on its next line"`, 19 `"skip $a: its entry in $where reads $hit but $src reads $fr"` (`scripts/lib/dev-cycle-read.sh:1463,1466,1470`). No other skip line starts "its entry in … reads" or "docs/human-author/answers-… reads". After the case, a non-keep answer line declines (:184-185, :188) and objection faults refuse (:190). E2: entry seen + file drop → declined; entry seen + file [1] → written; entry [1] + file seen → written; no answer line → "declined: Q-001's answer does not start seen, [1] or keep".

**Evidence:** `scripts/lib/git-exec-state.sh:160-201`, `scripts/lib/dev-cycle-read.sh:1407-1474`, /tmp/claude-1000/s/749409159764/scratchpad/2026-12-07-git-exec-state-c2/fc-r3/e2e.log
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 7: "--git-exec-baseline … once Q-NNN is ANSWERED seen, [1] or keep on the default branch with the current hash. One line, exit 0: "baseline written: HASH", "changed again: ...", "declined: ..." or "refuse baseline: WHY"" (and SKILL.md section 7c lines)

**Location:** `scripts/dev-cycle.sh:91-92`, `skills/dev-cycle/SKILL.md:446-448`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the four outcome words, single-line output and exit 0 for every path in ges_baseline, ges_run and dev-cycle.sh's dispatch, and the skill's "the baseline mode reads no fenced line" and "accepts with seen"; does not establish the skill's d6 invocation or record-copy steps (procedural, not code), and argument errors exit 1 as the help's Exit paragraph separately states.

```bash
# scripts/dev-cycle.sh:235-239
if [[ "$CHECK" == --git-exec-baseline ]]; then
  ges_ok || { echo "refuse baseline: lib/git-exec-state.sh is missing beside this script, a symlink, or does not parse"; exit 0; }
  ges_run ges_baseline "${CHECK_ARGS[0]}"; exit
fi
```

`ges_run` ends `[[ "$rc" -eq 0 ]] || echo "$w the check stopped …"` with `w="refuse baseline: the state was NOT checked:"` (`scripts/lib/git-exec-state.sh:203-205`), so `exit` returns 0. Every ges_baseline exit prints one line via ges_refuse/ges_decline (newlines folded, :177, :190) or the `changed again`/`baseline written` echoes (:197, :200). GES_ENTRY_AWK skips fenced lines (`fence($0) { next }`, :116). E2/E3: every case printed one line and ` [exit 0]`.

**Evidence:** `scripts/dev-cycle.sh:91-92`, `scripts/dev-cycle.sh:145-146`, `scripts/dev-cycle.sh:229-239`, `scripts/lib/git-exec-state.sh:167-205`, `skills/dev-cycle/SKILL.md:446-448`, /tmp/claude-1000/s/749409159764/scratchpad/2026-12-07-git-exec-state-c2/fc-r3/e2e.log
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 8a: Research doc section 6 and "Dispatch 3" paragraph: objections from every answer-like line in the entry and every answers-file line that answers or names ID, no date window; anything but keep declines naming the line; a fault refuses; rows 17-19 go on to the reading; "A change in those rows' wording makes them refuse again"

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:31-35`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the paragraph's description of ges_baseline/ges_objection/GES_FILE_AWK at 1681d9e4; does not establish the residual sentence on parse shapes (claim 8b) or the claim that the paragraph's "every answer-like line" covers every line a reader would call an answer (see claim 3a's scope).

The doc's mechanism matches the code quoted in claims 4-6. The wording-change sentence holds: an unmatched skip text falls to `*) … ges_refuse` (`scripts/lib/git-exec-state.sh:177`). The doc's own residual that fenced answers-file lines are not read matches `fence($0) { … next }` (`scripts/lib/git-exec-state.sh:136`; E2 "seen; file in fence -> baseline written").

**Evidence:** `docs/working/research-2026-12-07-git-exec-state-c2.md:31-35`, `scripts/lib/git-exec-state.sh:136-201`, /tmp/claude-1000/s/749409159764/scratchpad/2026-12-07-git-exec-state-c2/fc-r3/e2e.log
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 8b: "An objection reader parses a bold `**answer` label more loosely than `ANSWER_AWK` (the text after its first colon), and a shape it parses worse reads unrecognized, which declines"

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:121`
**Type:** Invariant
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the residual's "reads unrecognized, which declines" mechanism; does not establish real-world frequency of the counterexample shapes (contrived colon placement in a second bold label).

Same mechanism as claim 3b: `**Answer:1:** [2]` and `**Answer:keep:** [2]` as a second answer line read keep under GES_ENTRY_AWK while ANSWER_AWK would read drop, and the baseline is written (E2, quoted in claim 3b). The residual's "first colon" description is right; its consequence ("which declines") is refuted.

**Evidence:** `docs/working/research-2026-12-07-git-exec-state-c2.md:121`, `scripts/lib/git-exec-state.sh:121-123`, `scripts/lib/dev-cycle-read.sh:1213-1221`, /tmp/claude-1000/s/749409159764/scratchpad/2026-12-07-git-exec-state-c2/fc-r3/e2e.log
**Legibility-target:** for-author

---

## Claim 9: Commit 1681d9e4 message: "a wrong but real Opened: date, a second entry answer line and `**Q-NNN:** no` all decline now"; "an option against `seen` declines and `seen` with `[1]` accepts; a read fault in the answers files refuses, never declines"; "Size: 654 code lines against the merge base"

**Location:** commit 1681d9e4 (message body)
**Type:** Behavioral / Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the three named A12 shapes, the A14 split and the size figure by pr-prep 1a's own command; does not establish that every second-answer-line shape declines (claim 3b is a counterexample beyond the named `Q-001: [2]` shape).

Bats case 7 (`test/scripts/git-exec-state.bats:142-165`) exercises each named shape and passes (E1): `obj '**Q-001:** no, hold it'`, Opened: 2099-01-01 → `declined:`, `printf -- '- **Answer:** seen\nQ-001: [2]\n'` → `declined: Q-001's answer at docs/working/questions.md:10 reads drop`, seen + `Q-001: [1]` → `baseline written`, unclosed fence → `refuse baseline:`. Size: pr-prep step 1a's command (`git diff --numstat "$BASE"...HEAD -- ':(top)' ':(top,exclude)docs/' …`) gives `e9e38cce: 654` (E5; merge base is e9e38cce).

**Evidence:** `test/scripts/git-exec-state.bats:142-165`, `workflows/pr-prep.md:91`, /tmp/claude-1000/s/749409159764/scratchpad/2026-12-07-git-exec-state-c2/fc-r3/bats.log, /tmp/claude-1000/s/749409159764/scratchpad/2026-12-07-git-exec-state-c2/fc-r3/size.log
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 10: GATE_CODE copies and the release paste count: "all eleven checks counted (the `cd`, the tip, PATHS' eight and the installer)"; no regression from the dispatch-3 change in tag mode / install.sh staging

**Location:** `scripts/lib/dev-cycle-read.sh:1064`, `skills/dev-cycle/SKILL.md:301`, `skills/dev-cycle/SKILL.md:321-327`, `skills/dev-cycle/SKILL.md:918`
**Type:** Configuration / Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers byte-equality of the three GATE_CODE copies (lib, SKILL.md, build-loop-orchestrator.bats pin), the PATHS count (8) and check total (1+1+8+1=11), and that 1681d9e4 touches none of cc-exit-scan.sh, install.sh or GATE_CODE (its stat: research doc, git-exec-state.sh, git-exec-state.bats only); does not establish behavior of the image staging on a real host install.

```
scripts/lib/dev-cycle-read.sh:1064:GATE_CODE='^scripts/(build-loop|d6|dev-cycle|questions)\.sh$|^scripts/lib/|^skills/dev-cycle/|^devcontainer-config/cc-(exit-scan|gitdir)\.sh$'
skills/dev-cycle/SKILL.md:918:  `^scripts/(build-loop|d6|dev-cycle|questions)\.sh$|^scripts/lib/|^skills/dev-cycle/|^devcontainer-config/cc-(exit-scan|gitdir)\.sh$`
```

The PATHS line (`skills/dev-cycle/SKILL.md:301`) lists eight paths, and the paste's `case "$n" in 11)` matches. Tag mode's "only adds fields" test passes (E1, case 8).

**Evidence:** `scripts/lib/dev-cycle-read.sh:1064`, `skills/dev-cycle/SKILL.md:301`, `skills/dev-cycle/SKILL.md:321-327`, `skills/dev-cycle/SKILL.md:918`, `test/scripts/build-loop-orchestrator.bats:614`, /tmp/claude-1000/s/749409159764/scratchpad/2026-12-07-git-exec-state-c2/fc-r3/bats.log
**Legibility-target:** for-orchestrator-synthesis

---

## Claims Requiring Attention

### Incorrect
- **Claim 3b** (`scripts/lib/git-exec-state.sh:112`): a bold label whose first colon precedes `:**` (`**Answer:1:** [2]`, `**Answer:keep:** [2]`) reads keep, not unrecognized; as a second answer line under `seen` the baseline is written though ANSWER_AWK would read drop. Fix the comment or align the span with ANSWER_AWK's (`:**`-before-`: ` rule).
- **Claim 8b** (`docs/working/research-2026-12-07-git-exec-state-c2.md:121`): the same residual sentence ("a shape it parses worse reads unrecognized, which declines") is refuted by the same shapes.

### Mostly Accurate
- **Claim 1** (`scripts/lib/git-exec-state.sh:8-10`): the header's reader-lib list omits `ANS_WHY` (read at :148).

## Goal-Alignment Note

The PR's goal for dispatch 3 is to close ambers A12-A14 so an owner objection can only decline and a fault can only refuse. At 1681d9e4 the three A12 shapes named in the rubric now decline, the A14 split holds (conflict rows 17-19 pass on to the objection reading; read faults of any date refuse), and the A13 comment fixes landed except one name (`ANS_WHY`) still missing from the header. The one claim that matters to the goal and does not hold is the invariant written in the GES_ENTRY_AWK comment and the research doc residual: a second bold answer label with an unusual colon (`**Answer:1:** [2]`) reads keep and lets a baseline through. That is a narrow, contrived shape, but it is exactly the "can only decline" guarantee A12 was about. Also outside the stated grammar, and read by neither reader: a second line `**Answer**: [2]`, `Q-001 [2]` (no colon), or `> Q-001: [2]` in the entry. In those cases the baseline is written too. The comment's narrow definition of answer-like covers this, but the commit's wording ("every answer-like line") reads more broadly. The rest of the branch (tag mode, staging, GATE_CODE copies) is untouched by 1681d9e4, and the 12 bats cases pass.
