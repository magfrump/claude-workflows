Commit: 1681d9e4

# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-12-07-git-exec-state-c2 (branch feat/git-exec-state-c2)
**Scope:** `git diff e9e38cce...1681d9e4` minus docs/reviews/, focused on the ten claim groups in the shared brief (dispatch-3 commit 1681d9e4 and the code that exercises it: scripts/lib/dev-cycle-read.sh's check_answer, answers_index, main_file, ANSWER_AWK, ANSWERS_FILE_AWK, OPTION_AWK; devcontainer-config/cc-exit-scan.sh's scan_std_worktrees; test/scripts/git-exec-state.bats)
**Checked:** 2026-12-09
**Replication:** k=3 (replicate r2)
**Total claims checked:** 18
**Summary:** 12 verified, 3 mostly accurate, 1 stale, 2 incorrect, 0 unverifiable (counted per atomic claim: 7a/7b and 10a/10b/10c are split)

Execution provenance (all runs under `timeout`, no process left running; logs in the replicate's scratch dir, not the worktree):
- E1 `timeout 600 bats test/scripts/git-exec-state.bats`, cwd the worktree, started 2026-12-09T21:55:13Z, exit 0, 12/12 ok. Output: /tmp/claude-1000/s/749409159764/scratchpad/2026-12-07-git-exec-state-c2/fc-r2/bats.out
- E2 `timeout 300 bash fc-r2/probe.sh <worktree>/scripts/dev-cycle.sh`, cwd the worktree (the probe makes its own `mktemp -d` repo, cd's into it or exits, and removes it), started 2026-12-09T21:57:07Z, exit 0. Script: /tmp/claude-1000/s/749409159764/scratchpad/2026-12-07-git-exec-state-c2/fc-r2/probe.sh; output: /tmp/claude-1000/s/749409159764/scratchpad/2026-12-07-git-exec-state-c2/fc-r2/probe.out
- E3 pr-prep step 1a's size command (`workflows/pr-prep.md:91`) against e9e38cce, plus `git diff --stat 573c4853 1681d9e4`, cwd the worktree, 2026-12-09, exit 0. Output: /tmp/claude-1000/s/749409159764/scratchpad/2026-12-07-git-exec-state-c2/fc-r2/size.out

Hallucination-pattern log (docs/reviews/hallucination-patterns.md, 10 entries) read; no claim below matches a logged pattern.

---

## Claim 1: "Since dispatch 3 ... objections are read from every place the owner answers, with no date window ... Anything but keep prints `declined: ...` naming the line. A fault prints `refuse baseline:` ... `check_answer`'s conflict rows (17 to 19 ...) are not refusals here ... A change in those rows' wording makes them refuse again (the safe direction)." (and the Dispatch 3 paragraph)

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:31-35`
**Type:** Behavioral / Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the documented reading order (entry lines, every answers file, no window), the declined/refuse words, and the fall-through of reworded conflict rows to `*)` (refuse); does not establish the paragraph's implied parity of the loose bold-label parse with ANSWER_AWK (Claim 2/7b), nor the open-entry edge in Claim 10c.
**Legibility-target:** for-orchestrator-synthesis

The case table only passes the three conflict shapes and sends anything else to refuse:
```bash
# scripts/lib/git-exec-state.sh:175-177
    "skip $1: its entry in docs/working/questions"*" reads "*" but docs/human-author/answers-"*) ;;
    "skip $1: docs/human-author/answers-"*" reads "*" but docs/human-author/answers-"*" reads "*) ;;
    *) out="${out#"skip $1: "}"; ges_refuse "${out//$'\n'/ }"; return ;;
```
ges_objection has no date test (`scripts/lib/git-exec-state.sh:147-159`, read whole) and refuses on any ANS_BAD row: `[[ ${#ANS_BAD[@]} -eq 0 ]] || { echo "an answers file cannot be read, and it may object: ..."; return 2; }` (`:149`). E1 test 7 exercises an Opened: of 2099-01-01, a second entry answer line, `**Q-001:** no, hold it`, a bare line's next line, and an unclosed fence (refuse); all pass.

**Evidence:** `docs/working/research-2026-12-07-git-exec-state-c2.md:31`, `:35`; `scripts/lib/git-exec-state.sh:147-159`, `:169-201`; `test/scripts/git-exec-state.bats:142-165`; bats.out

---

## Claim 2: "An objection reader parses a bold `**answer` label more loosely than `ANSWER_AWK` (the text after its first colon), and a shape it parses worse reads unrecognized, which declines"

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:121`
**Type:** Behavioral / Invariant
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the "parses worse → unrecognized → declines" invariant for bold-label lines that are not the entry's first answer line; does not establish how often such a shape occurs (it needs a colon inside the label before `:**`).
**Legibility-target:** for-author

Same mechanism as Claim 7b (see there for the quoted code). A second entry line `**Answer:keep, x:** drop` is read as `keep` by GES_ENTRY_AWK (text after the first colon) where ANSWER_AWK's label rule (text after `:**`) reads `drop`; with the first answer line `- **Answer:** seen`, E2 case P1 printed `baseline written: ff2ee281...`. The "worse parse" read keep, not unrecognized, so it did not decline.

**Evidence:** `docs/working/research-2026-12-07-git-exec-state-c2.md:121`; `scripts/lib/git-exec-state.sh:121-123`; `scripts/lib/dev-cycle-read.sh:1209-1222`; probe.out line `[P1-second-bold-label-colon-first]`

---

## Claim 3: "536 against main at 09aa2e88, 585 after review pass 1's fixes, 595 after the final pass's ... is about 450 now"

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:39`
**Type:** Staleness
**Verdict:** Stale
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the size section's running tally against HEAD; does not establish the upper-part ("about 450") figure, which was not re-measured.
**Legibility-target:** for-author

The section's last figure is dispatch 2's 595; dispatch 3 added lines and the commit body records 654. E3's step-1a command against e9e38cce prints `654`. The Size section was not updated in 1681d9e4 (paraphrased — no quote available because the claim covers absence of text: `git show 1681d9e4 -- docs/working/research-...md` touches only lines 31-35 and 121).

**Evidence:** `docs/working/research-2026-12-07-git-exec-state-c2.md:37-39`; size.out

---

## Claim 4: "--git-exec-baseline write section 7c's baseline (lib/git-exec-state.sh; its only write) once Q-NNN is ANSWERED seen, [1] or keep on the default branch with the current hash. One line, exit 0: "baseline written: HASH", "changed again: ...", "declined: ..." or "refuse baseline: WHY"."

**Location:** `scripts/dev-cycle.sh:91-92`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the four output words and exit 0 (including ges_run's death line and the missing-lib line, both `refuse baseline:`); does not establish that "seen, [1] or keep" also governs the answers files (true per Claim 9, but the help text does not say so).
**Legibility-target:** for-orchestrator-synthesis

`ges_refuse() { echo "refuse baseline: $1"; }` / `ges_decline() { echo "declined: $1, ..."; }` (`scripts/lib/git-exec-state.sh:167-168`); `echo "changed again: ..."` (`:197`); `echo "baseline written: $h"` (`:200`); ges_run's death text `w="refuse baseline: the state was NOT checked:"` (`:203`); dev-cycle.sh's missing-lib line `echo "refuse baseline: lib/git-exec-state.sh is missing ..."; exit 0` (`scripts/dev-cycle.sh:237`). E2 observed each of written, declined and refuse with exit 0 (probe exit 0, bmode in bats asserts `status -eq 0`).

**Evidence:** `scripts/dev-cycle.sh:91-92`, `:233-239`; `scripts/lib/git-exec-state.sh:167-205`; probe.out; bats.out

---

## Claim 5: "uses check_answer, OPTION_AWK, ANSWER_AWK, answers_index (ANS_BAD), isanswers, nul_list, main_file (FILE_OUT, FILE_WHY), main_entry, FENCE_AWK, rawfile and MAIN_SHA (dev-cycle-read.sh)"

**Location:** `scripts/lib/git-exec-state.sh:8-10`
**Type:** Architectural
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers every identifier the lib reads that dev-cycle-read.sh defines (cross-listed by intersecting the two files' identifiers); does not establish the order of sourcing.
**Legibility-target:** for-author

Every listed name is used and defined in the reader lib, but ANS_WHY is used and not listed:
```bash
# scripts/lib/git-exec-state.sh:148
  local ents=() e p n r; answers_index || { echo "$ANS_WHY"; return 2; }
```
ANS_WHY is set by answers_index: `ANS_FOR=""; ANS_ROWS=(); ANS_BAD=(); ANS_WHY=""` (`scripts/lib/dev-cycle-read.sh:1281`). The precise list adds ANS_WHY beside ANS_BAD. (ANSWERS_FILE_AWK appears in the lib only inside a comment, `:131`, so its absence from the list is correct.)

**Evidence:** `scripts/lib/git-exec-state.sh:8-10`, `:148`; `scripts/lib/dev-cycle-read.sh:1281-1287`

---

## Claim 6: "The scan's scan_std_worktrees has its own layout test (the exit warning's), stricter but for path bytes; the two are not shared."

**Location:** `scripts/lib/git-exec-state.sh:28`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers each layout condition GES_PERL applies (commondir "../..", P/hooks missing, nothing else under P, at most one .git) against scan_std_worktrees' added-worktree branch; does not establish equivalence of their inputs (the scan tests a record diff plus disk, GES_PERL a single snapshot), nor the removed-worktree branch, which GES_PERL has no analogue for.
**Legibility-target:** for-orchestrator-synthesis

GES_PERL accepts any context path of safe bytes, zero or one `.git` file, and any other missing hooksdir under P:
```perl
# scripts/lib/git-exec-state.sh:39-45
for my $p (grep { $_ ne "-" && m{\A/[A-Za-z0-9._/-]+\z} } keys %by) { my ($c, $h, $odd, @d) = (0, 0, 0);
  ...
    elsif ($f->[0] eq "F" && $f->[1] eq "hooksdir" && $f->[3] eq "missing") { $h = 1 if $x eq "$p/hooks" } else { $odd = 1 } }
  next if $odd || !$c || !$h || @d > 1; my $w = "";
  if (@d) { next unless $d[0] =~ m{\A(/[A-Za-z0-9._/-]+)/\.git\z}; $w = $1 } $drop{$p} = $w; }
```
(excerpt elides :40-42, read; loop ends :45.) scan_std_worktrees requires P to be `<common>/worktrees/<n>` (`[[ "$n" =~ ^[A-Za-z0-9._-]+$ ]]`, `cc-exit-scan.sh:1248`), exactly one matching new dotgit record whose bytes are `gitdir: P` (`:1301-1310`), a back-pointer `P/gitdir` (`:1287-1295`), no hooks/config/config.worktree/symlink on disk (`:1283-1284`), and every differing record used (`:1319`), so unpaired hooksdir records decline. Its working-tree path `wtrel` takes any bytes but `.`/`..`/empty parts (`:1297`), where GES_PERL refuses any byte outside `[A-Za-z0-9._/-]`: that is the "but for path bytes" exception. No condition was found where GES_PERL is stricter apart from path bytes.

**Evidence:** `scripts/lib/git-exec-state.sh:25-58`; `devcontainer-config/cc-exit-scan.sh:1187-1330`

---

## Claim 7a: "A LINE READING per answer-like line (after an optional "- ", "ID:" or a bold "**answer" label; the text after its first colon read by option(), GES_SEEN_OPT's)"

**Location:** `scripts/lib/git-exec-state.sh:110-112`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers which lines GES_ENTRY_AWK reads and what text it hands to option(); does not establish that this reading agrees with ANSWER_AWK's label rule (Claim 7b).
**Legibility-target:** for-orchestrator-synthesis

```awk
# scripts/lib/git-exec-state.sh:121-123
{ l = $0; sub(/^- /, "", l)
  if (index(l, id ":") == 1) print "A\t" NR "\t" option(substr(l, length(id) + 2))
  else if (tolower(l) ~ /^\*\*answer(:|ed| \()/) print "A\t" NR "\t" option(index(l, ":") ? substr(l, index(l, ":") + 1) : "") }'
```
The program is the whole GES_ENTRY_AWK (`:114-123`), preceded by FENCE_AWK and GES_SEEN_OPT at its call (`:181`). E2 P6 (`**Answered**` with no colon) printed `declined: ... questions.md:8 reads unrecognized`, and bats test 7's `questions.md:10 reads drop` case passes.

**Evidence:** `scripts/lib/git-exec-state.sh:110-123`, `:181-185`; probe.out `[P6-...]`; bats.out

---

## Claim 7b: "A shape this parses worse than ANSWER_AWK reads unrecognized: it can only decline."

**Location:** `scripts/lib/git-exec-state.sh:112`
**Type:** Invariant
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers bold-label lines after the entry's first answer line (where GES_ENTRY_AWK is the only reader); does not establish behaviour for the first answer line, where `w` (GES_SEEN_AWK, ANSWER_AWK's rule) still declines a divergent read (E2 P1b).
**Legibility-target:** for-author

GES_ENTRY_AWK reads after the first colon (`substr(l, index(l, ":") + 1)`, `:123`), while ANSWER_AWK prefers the text after `:**` when it comes before any `": "`:
```awk
# scripts/lib/dev-cycle-read.sh:1213-1216
  rest = substr(line, 3)
  if ((c = index(rest, ":**")) > 0 && (c < (d = index(rest, ": ")) || !d)) {
    rest = substr(rest, c + 3)
  } else if ((c = index(rest, ": ")) > 0) {
(excerpt ends :1216; enclosing !done block continues to :1222 — read)
```
So for `**Answer:keep, x:** drop` ANSWER_AWK reads ` drop` (drop) and GES_ENTRY_AWK reads `keep, x:** drop`, which OPTION_AWK reads keep (`keep` then `,`, accepted by `r ~ /^[.,;:!)*]/`, `dev-cycle-read.sh:1177`). As a non-first answer line it is read only by GES_ENTRY_AWK, so the objection is missed: E2 P1 (`- **Answer:** seen` then `**Answer:keep, x:** drop`) printed `baseline written: ff2ee281...`. A similar shape: `**Answer (Q-001:[1] superseded):** drop` (static reading, same mechanism). The precise statement: a shape it parses differently can read any option, including keep, when a colon sits inside the label before `:**`. Practical exposure is narrow (an unusual label shape, honest-slip class), but the stated invariant does not hold.

**Evidence:** `scripts/lib/git-exec-state.sh:112`, `:121-123`, `:184-185`; `scripts/lib/dev-cycle-read.sh:1169-1185`, `:1207-1222`; probe.out `[P1-...]`, `[P1b-...]`

---

## Claim 8: "One answers file, for ID: "LINE READING" per line that answers or names ID. A "ID:" line reads its text, or for a bare one its next non-blank line outside fences unless that is another "Q-NNN:" line (ANSWERS_FILE_AWK's HINT rule; none reads unrecognized); any other line naming ID (`**ID:** no`, a note on another question) reads "mentioned"."

**Location:** `scripts/lib/git-exec-state.sh:130-132`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers GES_FILE_AWK's per-line output and its bare-line rule against ANSWERS_FILE_AWK's HINT rule (fence resets, next Q-NNN: line, next non-blank line); does not establish refusal of odd/unbalanced files by this program (it prints no `odd`/`unbalanced`, so main_file's check at `dev-cycle-read.sh:613-616` never fires for it; that refusal comes from answers_index's ANS_BAD, which ges_objection checks first, `:149`).
**Legibility-target:** for-orchestrator-synthesis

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
ANSWERS_FILE_AWK: `fence($0) { pend = 0; next }` and `if (pend && t !~ /^[ \t]*$/) { hint[pend] = option(t); pend = 0 }`, with a new `Q-NNN:` row resetting pend (`dev-cycle-read.sh:1243-1258`). The bare row's own result there is `option("")` = unrecognized, so "none reads unrecognized" matches. The ID match uses the greedy `Q-[0-9]+`, so `Q-0010` does not name `Q-001`. A hint line that names ID is read by its option, not "mentioned" (E2 P5: `Q-001:` then `keep, see Q-001 thread` wrote the baseline); that is the bare-line clause, not an "other line". E2 P7 (`* Q-001: keep`, a star bullet) read `mentioned` and declined; bats test 7 covers `**Q-001:** no` and `Q-002: [1], and see Q-001 first`.

**Evidence:** `scripts/lib/git-exec-state.sh:130-142`; `scripts/lib/dev-cycle-read.sh:1231-1258`; probe.out `[P5-...]`, `[P7-...]`; bats.out

---

## Claim 9: "ges_objection ID: the first answers-file line on main that answers or names ID other than seen, [1] or keep, as "PATH:LINE reads READING" (exit 0); nothing when there is none (exit 1); exit 2, printing why, when a file cannot be read. Every answers file, with no Opened: window"

**Location:** `scripts/lib/git-exec-state.sh:143-146`
**Type:** Behavioral / Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the 0/1/2 contract, the absence of a date window, the refusal of every ANS_BAD row (non-100644 entries, unreadable or fence-refused files, files with no adding commit), and the injected `BEGIN { id = ... }`; does not establish safety of the injected ID for any caller other than ges_baseline (which validates it first through check_answer's `^Q-[0-9]+$` test).
**Legibility-target:** for-orchestrator-synthesis

```bash
# scripts/lib/git-exec-state.sh:148-158
  local ents=() e p n r; answers_index || { echo "$ANS_WHY"; return 2; }
  [[ ${#ANS_BAD[@]} -eq 0 ]] || { echo "an answers file cannot be read, and it may object: ${ANS_BAD[0]#*$'\t'}"; return 2; }
  nul_list ents git ls-tree -z --full-tree "$MAIN_SHA" -- docs/human-author/ || { echo "docs/human-author/ could not be listed on the default branch"; return 2; }
  for e in "${ents[@]}"; do
    p="${e#*$'\t'}"; isanswers "$p" "${e%% *}" || continue
    main_file "$p" "$GES_SEEN_OPT$(printf 'BEGIN { id = "%s" }' "$1")$GES_FILE_AWK" || { echo "$FILE_WHY"; return 2; }
    while IFS=$'\t' read -r n r; do
      [[ -z "$n" || "$r" == keep ]] || { printf '%s:%s reads %s\n' "$p" "$n" "$r"; return 0; }
    done <<<"$FILE_OUT"
  done
```
(excerpt ends :158; function ends :159 `}` after `return 1` — read.) answers_index puts every `isanswers` path that is not mode 100644 into ANS_BAD (`if ! isanswers "$p" "${e%% *}"; then ... ANS_BAD+=(...)`, `dev-cycle-read.sh:1311-1314`), so the `continue` at `:152` only skips entries that :149 has already refused or that are not answers files by name. main_file runs `awk "$FENCE_AWK$2"` with no `-v` (`dev-cycle-read.sh:611`), so the BEGIN block is how `id` is set, and it runs before any line. ID safety: ges_baseline calls ges_objection only after check_answer, which prints `skip ...: not a question ID` for anything but `^Q-[0123456789]+$` (`dev-cycle-read.sh:1410`), and that skip goes to `*)` → refuse. E2 P4 (a directory `answers-dir`) refused; bats test 7 (Opened 2099, unclosed fence) passes.

**Evidence:** `scripts/lib/git-exec-state.sh:143-159`; `scripts/lib/dev-cycle-read.sh:1282-1320`, `:602-617`, `:1407-1410`; probe.out `[P4-...]`; bats.out

---

## Claim 10a: "check_answer's conflict rows (17 to 19: two sources reading different options, which a seen against [1] is to it) go on to that reading, which declines any option but keep."

**Location:** `scripts/lib/git-exec-state.sh:163-164`
**Type:** Behavioral / Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the two case patterns against every check_answer message (rows 1-21) and the seen-vs-[1] path; does not establish anything about a questions path or answers path that itself contains " reads " (hostile shape, out of scope under S1; even then the open/ready checks after it refuse).
**Legibility-target:** for-orchestrator-synthesis

Row 17 prints `skip $a: $src reads $fr but $p:$l reads $res` (both answers-file paths), row 18 `skip $a: its entry in $where reads $hit but $p:$l, a bare $a: line, has $t on its next line`, row 19 `skip $a: its entry in $where reads $hit but $src reads $fr` (`dev-cycle-read.sh:1463`, `:1466`, `:1470`). The lib's patterns `"skip $1: its entry in docs/working/questions"*" reads "*" but docs/human-author/answers-"*` and `"skip $1: docs/human-author/answers-"*" reads "*" but docs/human-author/answers-"*" reads "*` (`git-exec-state.sh:175-176`) match those three; no other row's text has " reads ... but docs/human-author/answers-" (paraphrased — no quote available because the claim covers absence across 21 message templates at `dev-cycle-read.sh:1410-1472`, each read). `seen` reads unrecognized to check_answer, so an entry `seen` with a file `[1]` is row 19 (`$hit != $fr && $fr != unrecognized`, `:1468`); bats test 7 shows it writes the baseline, and E2 P3 (entry `[1]`, file bare `Q-001:` then `[2]`: row 18) declined.

**Evidence:** `scripts/lib/git-exec-state.sh:160-178`; `scripts/lib/dev-cycle-read.sh:1407-1472`; probe.out `[P3-...]`; bats.out

---

## Claim 10b: "an entry with no answer line declines"

**Location:** `scripts/lib/git-exec-state.sh:162`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers an ANSWERED entry with no answer line; does not establish the case of an open entry (which refuses, as "not marked ANSWERED").
**Legibility-target:** for-orchestrator-synthesis

ANSWER_AWK prints `(!answered ? "open" : done ? result : "unrecognized")` (`dev-cycle-read.sh:1228`), so GES_SEEN_AWK gives `w=unrecognized`, and `[[ "$w" == keep ]] || { ges_decline "$1's answer does not start seen, [1] or keep"; return; }` (`git-exec-state.sh:188`). Bats test 6 ("marked ANSWERED with no answer line" → `declined: `) passes.

**Evidence:** `scripts/lib/git-exec-state.sh:179-188`; `scripts/lib/dev-cycle-read.sh:1224-1230`; `test/scripts/git-exec-state.bats:129-131`; bats.out

---

## Claim 10c: "One line, exit 0: written, changed again, declined (an answer other than those: revert or explain), or refuse (a fault, or an entry not ready)."

**Location:** `scripts/lib/git-exec-state.sh:165-166`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers which word each path prints; does not establish any write on the edge below (no baseline is written either way).
**Legibility-target:** for-author

One not-ready entry declines instead of refusing: an entry that is not ANSWERED (Opened: set) whose answers files conflict (row 17) passes the case at `:176`. The entry-line loop then runs before the open check, so a non-keep answer line in the open entry declines first:
```bash
# scripts/lib/git-exec-state.sh:184-187
    l="$(awk -F'\t' -v f="$f" '$1 == "A" && $3 != "keep" { print f ":" $2 " reads " $3; exit }' <<<"$a")"
    [[ -z "$l" ]] || { ges_decline "$1's answer at $l, not seen, [1] or keep"; return; }
  done
  [[ "$w" != open && -n "$w" ]] || { ges_refuse "$1 is not marked ANSWERED in the questions files on the default branch"; return; }
```
E2 P2 (OPEN entry, line `Q-001: drop`, files `[1]` and `[2]`) printed `declined: Q-001's answer at docs/working/questions.md:8 reads drop`; P2b (same, with no answer line) printed `refuse baseline: Q-001 is not marked ANSWERED`. The precise version: "declined" also covers an open entry reached through a row-17 conflict when it holds a non-keep answer line. Both outcomes fail closed.

**Evidence:** `scripts/lib/git-exec-state.sh:165-191`; probe.out `[P2-...]`, `[P2b-...]`

---

## Claim 11: "Section 7c ...: on "changed" or "no baseline", if the newest entry carrying its `Git exec state hash:` line is ANSWERED on main, run `dev-cycle.sh --git-exec-baseline Q-NNN` ... (one answer line, exit 0). Otherwise, or on "changed again", file one `you: fyi` entry ... with the hash line on its own line outside any fence (the baseline mode reads no fenced line) ... a `refuse baseline:` or `declined:` line is one agent work item ..."

**Location:** `skills/dev-cycle/SKILL.md:446-448`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the outcome words the skill branches on and the fenced-line claim; does not establish the skill's own procedure (which entry is "newest") against a live cycle.
**Legibility-target:** for-orchestrator-synthesis

The four words match Claim 4's quoted echoes. The section's own outputs are `changed: ...`, `no baseline: ...`, `unchanged: ...` (`git-exec-state.sh:87`, `:90`, `:98`, `:101`). The baseline mode reads no fenced line: GES_ENTRY_AWK's `fence($0) { next }` (`:116`) and ANSWER_AWK's `fence($0) { next }` (`dev-cycle-read.sh:1194`).

**Evidence:** `skills/dev-cycle/SKILL.md:446-448`; `scripts/lib/git-exec-state.sh:82-107`, `:114-123`, `:167-201`

---

## Claim 12: "A12: ... a wrong but real Opened: date, a second entry answer line and `**Q-NNN:** no` all decline now. A14: ... an option against `seen` declines and `seen` with `[1]` accepts; a read fault in the answers files refuses, never declines."

**Location:** commit 1681d9e4 message
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the six named shapes as the tests and probes exercise them; does not establish that every objection shape declines (Claim 7b is one that does not).
**Legibility-target:** for-orchestrator-synthesis

Bats test 7 asserts each: `obj 'Q-001: [2]'` (option against seen → declined), `obj '**Q-001:** no, hold it'`, Opened `2099-01-01` → declined, `- **Answer:** seen\nQ-001: [2]` → `declined: ... questions.md:10 reads drop`, entry seen + file `Q-001: [1]` → `baseline written`, unclosed fence → `refuse baseline: ` (`test/scripts/git-exec-state.bats:142-165`). E1: `ok 7`. The brief says case 7 fails against the previous lib; that was not re-run here.

**Evidence:** `test/scripts/git-exec-state.bats:142-165`; bats.out

---

## Claim 13: "Size: 654 code lines against the merge base (review-fix loop limit ~800)."

**Location:** commit 1681d9e4 message
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the count from pr-prep step 1a's command at 1681d9e4 against e9e38cce (= `git merge-base main HEAD`); does not establish the ~800 limit beyond `workflows/review-fix-loop.md:78`'s text.
**Legibility-target:** for-orchestrator-synthesis

E3 ran `git diff --numstat e9e38cce...1681d9e4 -- ':(top)' ':(top,exclude)docs/' ':(top,exclude)runs/' ':(top,exclude,glob)test/skills/*/output/**' | awk '{ n += $1 + $2 } END { print n+0 }'` (the command at `workflows/pr-prep.md:91`) and it printed `654`; the same against `main` prints 654. Limit: "The unit's limit is ~800 lines (twice the entry cap)" (`workflows/review-fix-loop.md:78`).

**Evidence:** `workflows/pr-prep.md:91`; `workflows/review-fix-loop.md:78`; size.out

---

## Claim 14: "A13: the layout-test comment and the lib header's list of names."

**Location:** commit 1681d9e4 message
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers whether both A13 comments are now accurate; does not establish the other residuals listed in the brief.
**Legibility-target:** for-author

The layout-test comment is fixed (Claim 6, Verified). The header list was extended, but it still omits ANS_WHY, which the lib reads at `scripts/lib/git-exec-state.sh:148` (Claim 5). A13's second half is not fully closed.

**Evidence:** `scripts/lib/git-exec-state.sh:8-10`, `:28`, `:148`

---

## Claim 15: Brief item 10: the rest of the branch (tag mode in cc-exit-scan.sh, GES_PERL drop/hash, install.sh staging, GATE_CODE copies) is not regressed by the dispatch-3 change

**Location:** `scripts/lib/dev-cycle-read.sh:1064`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the files dispatch 3 touched, the four GATE_CODE copies being identical, and the git-exec-state suite passing at HEAD; does not establish dev-cycle.bats, build-loop-orchestrator.bats or cc-isolated-functions.bats results (not re-run; dispatch 3 did not touch their subjects).
**Legibility-target:** for-orchestrator-synthesis

E3 `git diff --stat 573c4853 1681d9e4` lists only the research doc, `scripts/lib/git-exec-state.sh` and `test/scripts/git-exec-state.bats`. GATE_CODE `'^scripts/(build-loop|d6|dev-cycle|questions)\.sh$|^scripts/lib/|^skills/dev-cycle/|^devcontainer-config/cc-(exit-scan|gitdir)\.sh$'` is the same string at `scripts/lib/dev-cycle-read.sh:1064`, `skills/dev-cycle/SKILL.md:918` and `test/scripts/build-loop-orchestrator.bats:614`, and build-loop.sh's header prose names the same two files (`scripts/build-loop.sh:556-557`). install.sh stages both scan files: `extract_commit "$STAGED_COMMIT" "$stage/claude-home/devcontainer-config" devcontainer-config/cc-exit-scan.sh devcontainer-config/cc-gitdir.sh` (`devcontainer-config/install.sh:512`). E1: 12/12 ok.

**Evidence:** `scripts/lib/dev-cycle-read.sh:1064`; `skills/dev-cycle/SKILL.md:918`; `test/scripts/build-loop-orchestrator.bats:614`; `devcontainer-config/install.sh:510-512`; size.out; bats.out

---

## Claims Requiring Attention

### Incorrect
- **Claim 2** (`docs/working/research-2026-12-07-git-exec-state-c2.md:121`): the residual says a worse bold-label parse "reads unrecognized, which declines". `**Answer:keep, x:** drop` as a second entry answer line reads keep, and the baseline is written (E2 P1).
- **Claim 7b** (`scripts/lib/git-exec-state.sh:112`): "it can only decline" fails for the same shape. GES_ENTRY_AWK reads after the first colon, ANSWER_AWK after `:**`. Either align the label parse with ANSWER_AWK's rule or reword the comment.

### Stale
- **Claim 3** (`docs/working/research-2026-12-07-git-exec-state-c2.md:39`): the size tally stops at dispatch 2's 595; HEAD measures 654.

### Mostly Accurate
- **Claim 5** (`scripts/lib/git-exec-state.sh:8-10`): add ANS_WHY (used at `:148`) to the reader-lib names.
- **Claim 10c** (`scripts/lib/git-exec-state.sh:165-166`): an open entry reached through a row-17 conflict with a non-keep answer line prints `declined:`, not the not-ready `refuse baseline:`.
- **Claim 14** (commit 1681d9e4): A13's header-list fix is incomplete (ANS_WHY, as Claim 5).

### Unverifiable
- None.

---

## Goal-Alignment Note

The PR's goal for dispatch 3 is to close ambers A12 (objections missed), A13 (two comments) and A14 (outcome words), so that no baseline is written over an owner objection and faults refuse. The code mostly achieves this. Every shape A12 named now declines, A14's split holds, and an unreadable answers file of any date refuses (all executed). Three residues:
- One objection path survives. A second bold-label answer line with a colon inside the label (`**Answer:keep, x:** drop`) is read as keep where ANSWER_AWK reads drop, and the baseline is written. The code comment and the research residual both claim this cannot happen. This works against the goal of not writing over an objection. The shape is narrow and honest-slip class, so it is the one thing for the synthesis to weigh.
- A13 is not fully closed: the header list still omits ANS_WHY.
- One edge prints the "wrong" outcome word but still fails closed: an open entry through a row-17 conflict prints `declined:`.

The research doc's Size section is stale (595 vs 654). Nothing outside the three dispatch-3 files changed, and the 12-case suite passes.
