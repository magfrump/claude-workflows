Commit: 1681d9e4

# Code Fact-Check Report

**Repository:** claude-workflows (worktree /workspace/.worktrees/wt-2026-12-07-git-exec-state-c2)
**Scope:** branch feat/git-exec-state-c2, `git diff e9e38cce...HEAD` (docs/reviews/ excluded), the ten claim groups in the review's shared context; dispatch-3 commit 1681d9e4 in focus
**Checked:** 2026-12-09
**Replication:** k=3 (replicate r1)
**Total claims checked:** 12
**Summary:** 9 verified, 1 mostly accurate, 0 stale, 2 incorrect, 0 unverifiable

Hallucination-pattern log (`docs/reviews/hallucination-patterns.md`) read first; no claim below matches a logged pattern, and neither Incorrect verdict is a fabricated symbol (no log entry added).

Execution provenance shared by the executed claims (all run with cwd `/workspace/.worktrees/wt-2026-12-07-git-exec-state-c2`; probes create and cd into their own `mktemp -d` repo, remove it, and run under `timeout`; no process left running):
- E1: `timeout 600 bats test/scripts/git-exec-state.bats`, exit 0, 2026-12-09T21:53:22Z, 12/12 ok. Output: `/tmp/claude-1000/s/749409159764/scratchpad/2026-12-07-git-exec-state-c2/fc-r1/bats.log`
- E2: `timeout 300 bash fc-r1/probe.sh "$PWD/scripts/dev-cycle.sh"`, exit 0, 2026-12-09T21:55:29Z. Script: `/tmp/claude-1000/s/749409159764/scratchpad/2026-12-07-git-exec-state-c2/fc-r1/probe.sh`; output: `/tmp/claude-1000/s/749409159764/scratchpad/2026-12-07-git-exec-state-c2/fc-r1/probe.log`
- E3: `timeout 300 bash fc-r1/probe2.sh "$PWD/scripts/dev-cycle.sh"`, exit 0, 2026-12-09T21:56:08Z. Script: `/tmp/claude-1000/s/749409159764/scratchpad/2026-12-07-git-exec-state-c2/fc-r1/probe2.sh`; output: `/tmp/claude-1000/s/749409159764/scratchpad/2026-12-07-git-exec-state-c2/fc-r1/probe2.log`
- E4: `git diff --numstat e9e38cce...1681d9e4`, exit 0, 2026-12-09T21:54Z. Output: `/tmp/claude-1000/s/749409159764/scratchpad/2026-12-07-git-exec-state-c2/fc-r1/numstat.txt`

---

## Claim 1: "uses check_answer, OPTION_AWK, ANSWER_AWK, answers_index (ANS_BAD), isanswers, nul_list, main_file (FILE_OUT, FILE_WHY), main_entry, FENCE_AWK, rawfile and MAIN_SHA (dev-cycle-read.sh)"

**Location:** `scripts/lib/git-exec-state.sh:8-10`
**Type:** Architectural
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers every name defined in `scripts/lib/dev-cycle-read.sh` (functions and upper-case assignments) that appears in git-exec-state.sh's code below its header; does not establish the transitive names those functions use (main_entry's pathform, entry_why, oddwhy), which a "names the lib uses" list need not carry.

Every listed name is used, but one directly used name is missing: `ANS_WHY`, read on the line after `answers_index` fails:

```bash
# scripts/lib/git-exec-state.sh:148
  local ents=() e p n r; answers_index || { echo "$ANS_WHY"; return 2; }
```

`ANS_WHY` is set by the reader lib (`scripts/lib/dev-cycle-read.sh:1280`: `ANS_FOR=""; ANS_ROWS=(); ANS_BAD=(); ANS_WHY=""`). A whole-file scan of git-exec-state.sh lines 11-205 for every name dev-cycle-read.sh defines found exactly the listed set plus `ANS_WHY` (and `ANSWERS_FILE_AWK`, which appears only in a comment at `:131`) (paraphrased — no quote available because the claim covers absence of further names, established by a scripted cross-grep whose output is not a code excerpt). The awk function `fence()` used inside `GES_ENTRY_AWK`/`GES_FILE_AWK` is FENCE_AWK's, which is listed. Precise version: "answers_index (ANS_BAD, ANS_WHY)".

**Legibility-target:** for-author
**Evidence:** `scripts/lib/git-exec-state.sh:8-10`, `scripts/lib/git-exec-state.sh:148-150`, `scripts/lib/dev-cycle-read.sh:1280`

---

## Claim 2: "The scan's scan_std_worktrees has its own layout test (the exit warning's), stricter but for path bytes; the two are not shared."

**Location:** `scripts/lib/git-exec-state.sh:28`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the record-level conditions of GES_PERL's drop test (`:39-45`) against scan_std_worktrees' accept conditions (`devcontainer-config/cc-exit-scan.sh:1208-1325`), read whole; does not establish that the scan's tagger only ever tags contexts under the checkout's own common dir (GES_PERL relies on that, the scan checks it), and does not compare runtime behaviour on a corpus.

GES_PERL drops a context P when its only records under P are the `commondir-file` of `../..` and a missing `P/hooks`, with at most one `dotgit`, and requires plain path bytes:

```perl
# scripts/lib/git-exec-state.sh:39,44-45
for my $p (grep { $_ ne "-" && m{\A/[A-Za-z0-9._/-]+\z} } keys %by) { my ($c, $h, $odd, @d) = (0, 0, 0);
  next if $odd || !$c || !$h || @d > 1; my $w = "";
  if (@d) { next unless $d[0] =~ m{\A(/[A-Za-z0-9._/-]+)/\.git\z}; $w = $1 } $drop{$p} = $w; }
```

scan_std_worktrees requires all of that and more: P must be `<common>/worktrees/<n>`, a matching dotgit record is mandatory, on-disk checks run, and every differing record must be accounted for:

```bash
# devcontainer-config/cc-exit-scan.sh:1283-1284,1301-1302,1318
    for k in hooks config config.worktree; do [ ! -e "$p/$k" ] && [ ! -L "$p/$k" ] || return 1; done
    lnk="$(find -P "$p" -type l -print -quit 2>/dev/null)" && [ -z "$lnk" ] || return 1
    dk="${dot["+F"$'\t'"dotgit"$'\t'"$(printf '%q' "$wt/.git")"]:-}"
    [ -n "$dk" ] || return 1
  for rec in "${!left[@]}"; do [ -n "${used[$rec]:-}" ] || return 1; done
```

(excerpt lines are from scan_std_worktrees, which runs `:1208-1325` — read.) The scan restricts only `<n>` to `[A-Za-z0-9._-]` and compares the common dir and working-tree path as `%q` strings, so it accepts path bytes GES_PERL refuses: the "but for path bytes" exception (paraphrased — no quote available because the path-byte difference is the contrast of two regexes already quoted above with the scan's `%q` comparisons spread over `:1255-1300`). No shared helper exists between the two (paraphrased — no quote available because the claim covers absence: GES_PERL is a self-contained perl string and the scan is bash).

**Legibility-target:** for-orchestrator-synthesis
**Evidence:** `scripts/lib/git-exec-state.sh:25-45`, `devcontainer-config/cc-exit-scan.sh:1208-1325`

---

## Claim 3a: "'A LINE READING' per answer-like line (after an optional '- ', 'ID:' or a bold '**answer' label; the text after its first colon read by option(), GES_SEEN_OPT's)"

**Location:** `scripts/lib/git-exec-state.sh:110-112`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers which lines GES_ENTRY_AWK emits as A rows and which text it hands to option(); does not establish that its reading agrees with ANSWER_AWK's (Claim 3b), and does not cover fenced lines (skipped by `fence($0) { next }`).

```awk
# scripts/lib/git-exec-state.sh:121-123
{ l = $0; sub(/^- /, "", l)
  if (index(l, id ":") == 1) print "A\t" NR "\t" option(substr(l, length(id) + 2))
  else if (tolower(l) ~ /^\*\*answer(:|ed| \()/) print "A\t" NR "\t" option(index(l, ":") ? substr(l, index(l, ":") + 1) : "") }'
```

The rule runs for every line inside the entry (no `done` flag, unlike ANSWER_AWK's `!done`), and option() is GES_SEEN_OPT's because `ges_baseline` concatenates `"$FENCE_AWK$GES_SEEN_OPT$GES_ENTRY_AWK"` (`scripts/lib/git-exec-state.sh:181`).

**Legibility-target:** for-orchestrator-synthesis
**Evidence:** `scripts/lib/git-exec-state.sh:114-123`, `scripts/lib/git-exec-state.sh:181`

---

## Claim 3b: "A shape this parses worse than ANSWER_AWK reads unrecognized: it can only decline."

**Location:** `scripts/lib/git-exec-state.sh:112`
**Type:** Invariant
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers bold-label lines where the first colon is not the label's own `:**` or `: ` boundary; does not establish how likely an owner is to write such a line (the shape is unusual), and does not affect `ID:` lines, whose extraction matches ANSWER_AWK's.

GES_ENTRY_AWK reads from the first colon; ANSWER_AWK reads after `:**` when that precedes the first `": "`, and otherwise trims at the bold's close:

```awk
# scripts/lib/dev-cycle-read.sh:1213-1220 (ANSWER_AWK)
  rest = substr(line, 3)
  if ((c = index(rest, ":**")) > 0 && (c < (d = index(rest, ": ")) || !d)) {
    rest = substr(rest, c + 3)
  } else if ((c = index(rest, ": ")) > 0) {
    e = index(rest, "**"); inbold = !(e > 0 && e < c)   # is the bold of the label still open at ": "?
    rest = substr(rest, c + 2)
    if (inbold && (e = index(rest, "**")) > 0) rest = substr(rest, 1, e - 1)
  } else next
```

(excerpt ends :1220; enclosing `!done` block continues to :1221 `result = option(rest); done = 1` — read.) For `**Answer:1:** [2]`, ANSWER_AWK takes `" [2]"` (drop) while GES_ENTRY_AWK takes `1:** [2]`, whose leading `1` followed by `:` passes OPTION_AWK's word test and reads keep, not unrecognized. A second shape, `**Answer: **keep`, reads unrecognized to ANSWER_AWK (trimmed to "") and keep to GES. So a divergent parse can read keep. Executed (E2): an ANSWERED entry with `- **Answer:** seen` then `**Answer:1:** [2]` printed `baseline written: d931…` (P1), while the same line as the first answer printed `declined: Q-001's answer does not start seen, [1] or keep` (P1b: the decline came from GES_SEEN_AWK's first-answer check at `:188`, not from GES_ENTRY_AWK at `:185`, which shows GES_ENTRY_AWK read keep). A plain second `**Answer:** [2]` declines (P1c), as the test suite expects. Practical exposure is a contrived second-line shape in an honest owner's entry, but the comment's "it can only decline" guarantee does not hold. What the code does: a bold-label line whose text from the first colon starts with an option token reads that token, whatever ANSWER_AWK would read.

**Legibility-target:** for-author
**Evidence:** `scripts/lib/git-exec-state.sh:110-123`, `scripts/lib/git-exec-state.sh:181-188`, `scripts/lib/dev-cycle-read.sh:1205-1222`, `/tmp/claude-1000/s/749409159764/scratchpad/2026-12-07-git-exec-state-c2/fc-r1/probe.log`

---

## Claim 4: "A 'ID:' line reads its text, or for a bare one its next non-blank line outside fences unless that is another 'Q-NNN:' line (ANSWERS_FILE_AWK's HINT rule; none reads unrecognized); any other line naming ID (`**ID:** no`, a note on another question) reads 'mentioned'."

**Location:** `scripts/lib/git-exec-state.sh:130-132`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers GES_FILE_AWK's per-line outputs against ANSWERS_FILE_AWK's HINT rule for bare lines, other Q lines, fences and mentions; does not establish reading of lines inside fences (not read, a documented residual: E2 P4 confirmed a fenced `Q-001: [2]` is not read and a baseline is written).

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

This matches ANSWERS_FILE_AWK's HINT (`scripts/lib/dev-cycle-read.sh:1243-1257`: next non-blank line, none at a fence or another `Q-NNN:` line), with "none" mapped to unrecognized. Executed (E2): bare `Q-001:` then `Q-002: [1]` declined as `answers-12-9-26.txt:1 reads unrecognized` (P2); bare then a fence declined the same way (P3); an indented `  Q-001: [2]` declined as `reads mentioned` (P5). E1 case 7 covers `**Q-001:** no`, `Q-001:\n\n[2]` and `Q-002: [1], and see Q-001 first` (all decline, ok 7).

**Legibility-target:** for-orchestrator-synthesis
**Evidence:** `scripts/lib/git-exec-state.sh:130-142`, `scripts/lib/dev-cycle-read.sh:1243-1257`, `test/scripts/git-exec-state.bats:142-151`, `/tmp/claude-1000/s/749409159764/scratchpad/2026-12-07-git-exec-state-c2/fc-r1/probe.log`, `/tmp/claude-1000/s/749409159764/scratchpad/2026-12-07-git-exec-state-c2/fc-r1/bats.log`

---

## Claim 5: "ges_objection ID: the first answers-file line on main that answers or names ID other than seen, [1] or keep … (exit 0); nothing when there is none (exit 1); exit 2, printing why, when a file cannot be read. Every answers file, with no Opened: window"

**Location:** `scripts/lib/git-exec-state.sh:143-159`
**Type:** Behavioral / Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the exit contract, the absence of a date window, ANS_BAD refusal for unreadable/non-100644/fence-refused files of any date, and the `BEGIN { id = … }` injection; does not establish behaviour for an ID outside `^Q-[0-9]+$` (dev-cycle.sh refuses it before the lib, `scripts/dev-cycle.sh:146`), and relies on answers_index, not main_file's own program, to catch a FENCE_AWK-refused file (GES_FILE_AWK has no `odd`/`unbalanced` END line).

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
  return 1
```

No date is consulted anywhere in the function. answers_index puts every `answers-*` entry that is not mode 100644, has no adding commit, or fails main_file under FENCE_AWK into ANS_BAD with no date filter (`scripts/lib/dev-cycle-read.sh:1308-1318`), so the `isanswers … || continue` skip at `:152` only drops entries that already refused at `:149`. The caller reads the exit code correctly: `l="$(ges_objection "$1")" && rc=0 || rc=$?` (`:189`). Executed (E3), with `Opened: 2099-01-01` so check_answer passes the file over: a directory `answers-dir` printed `refuse baseline: the owner's answers files could not be read: an answers file cannot be read, and it may object: docs/human-author/answers-dir is not a regular file on the default branch` (P8), and an unclosed fence printed `refuse baseline: … the code fence opened at line 1 of docs/human-author/answers-x.txt is never closed` (P9); no baseline was written in either. `--check-answer Q-001` printed `unrecognized Q-001` for both, so the refusal came from ges_objection's exit 2.

**Legibility-target:** for-orchestrator-synthesis
**Evidence:** `scripts/lib/git-exec-state.sh:143-159`, `scripts/lib/git-exec-state.sh:189-191`, `scripts/lib/dev-cycle-read.sh:1282-1321`, `/tmp/claude-1000/s/749409159764/scratchpad/2026-12-07-git-exec-state-c2/fc-r1/probe2.log`

---

## Claim 6: "check_answer's conflict rows (17 to 19 …) go on to that reading, which declines any option but keep … One line, exit 0: written, changed again, declined …, or refuse (a fault, or an entry not ready)"; "an entry with no answer line declines"

**Location:** `scripts/lib/git-exec-state.sh:160-176`
**Type:** Behavioral / Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the two case patterns against check_answer's printed messages for rows 16-19 and rows 1-15, and the declined/refuse split through ges_baseline; does not establish behaviour if check_answer's wording changes (the `*)` arm then refuses, the documented safe direction).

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

Row 17 prints `skip $a: $src reads $fr but $p:$l reads $res` and rows 18/19 print `skip $a: its entry in $where reads $hit but $p:$l, a bare …` / `… but $src reads $fr` (`scripts/lib/dev-cycle-read.sh:1454,1457,1462`), matching the two patterns. Row 16's message (`… is in a file added before the entry opened …`, `:1450`) has no ` but docs/human-author/answers-`, and answers paths cannot hold a space (main_entry's pathform sends such a name to ANS_BAD), so no other skip matches. An entry marked ANSWERED with no answer line reads `unrecognized` to GES_SEEN_AWK, so `w` is not keep and `:188` declines. Executed (E1): case 6 asserts the no-answer-line decline and case 7 asserts that `Q-001: [2]` against the entry's seen declines (row 19 passed on), seen with `[1]` writes the baseline, and an unreadable file refuses; both ok.

**Legibility-target:** for-orchestrator-synthesis
**Evidence:** `scripts/lib/git-exec-state.sh:160-201`, `scripts/lib/dev-cycle-read.sh:1438-1465`, `test/scripts/git-exec-state.bats:117-165`, `/tmp/claude-1000/s/749409159764/scratchpad/2026-12-07-git-exec-state-c2/fc-r1/bats.log`

---

## Claim 7: "--git-exec-baseline … One line, exit 0: 'baseline written: HASH', 'changed again: ...', 'declined: ...' or 'refuse baseline: WHY'" and SKILL.md section 7c's handling of those words

**Location:** `scripts/dev-cycle.sh:91-92`; `skills/dev-cycle/SKILL.md:446-448`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the outcome words and exit status printed by ges_baseline, ges_run and dev-cycle.sh's baseline branch, and the skill's routing of each word; does not establish that the help line's one-clause condition ("ANSWERED seen, [1] or keep") lists the answers-file objection check (it summarises; the lib comment carries it).

Every exit of ges_baseline prints through `ges_refuse` (`refuse baseline: …`), `ges_decline` (`declined: …`), `changed again: …` or `baseline written: $h` (`scripts/lib/git-exec-state.sh:167-200`); ges_run's death path prints `refuse baseline: the state was NOT checked: … the check stopped before it finished` and returns 0 (`:203-205`). dev-cycle.sh:

```bash
# scripts/dev-cycle.sh:236-239
if [[ "$CHECK" == --git-exec-baseline ]]; then
  ges_ok || { echo "refuse baseline: lib/git-exec-state.sh is missing beside this script, a symlink, or does not parse"; exit 0; }
  ges_run ges_baseline "${CHECK_ARGS[0]}"; exit
fi
```

The skill routes `refuse baseline:` and `declined:` to an agent work item and `changed again` to a new `you: fyi` entry, and states "(one answer line, exit 0)" and that "the baseline mode reads no fenced line" — GES_ENTRY_AWK and ANSWER_AWK both skip fenced lines (`fence($0) { next }`, `scripts/lib/git-exec-state.sh:116`) (paraphrased — no quote available because the SKILL.md lines are long prose already shown in the branch diff at `skills/dev-cycle/SKILL.md:446-448`).

**Legibility-target:** for-orchestrator-synthesis
**Evidence:** `scripts/dev-cycle.sh:91-92`, `scripts/dev-cycle.sh:233-239`, `scripts/lib/git-exec-state.sh:167-205`, `skills/dev-cycle/SKILL.md:445-448`

---

## Claim 8a: Research doc section 6 and "Dispatch 3" paragraph: objections read from every answer-like line in the entry and every answers-file line that answers or names ID, no date window; a fault refuses; rows 17-19 go on to the reading, so "an option against `seen` declines and `seen` with `[1]` accepts"; cost: "an old line for a reused ID, or a note naming the ID on another question's line, declines, and an unreadable answers file of any date refuses"

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:31-35`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the section 6 paragraph and the Dispatch 3 paragraph against the code at HEAD; does not cover the Residuals sentence on parse looseness (Claim 8b) or the doc's earlier dispatch history.

The paragraph matches `ges_baseline` (`scripts/lib/git-exec-state.sh:179-191`), `GES_FILE_AWK` (`:134-142`) and `ges_objection` (`:147-159`), as traced in Claims 4-6. Quoted: "A change in those rows' wording makes them refuse again (the safe direction)" — matches the `*)` arm `ges_refuse "${out//$'\n'/ }"` (`:177`). Executed: E1 case 7 (`seen` with `[1]` → `baseline written`; option vs seen → `declined:`; note on another question → `declined:`), E3 P8/P9 (unreadable file dated before Opened: → `refuse baseline:`).

**Legibility-target:** for-orchestrator-synthesis
**Evidence:** `docs/working/research-2026-12-07-git-exec-state-c2.md:31-35`, `scripts/lib/git-exec-state.sh:134-191`, `/tmp/claude-1000/s/749409159764/scratchpad/2026-12-07-git-exec-state-c2/fc-r1/bats.log`, `/tmp/claude-1000/s/749409159764/scratchpad/2026-12-07-git-exec-state-c2/fc-r1/probe2.log`

---

## Claim 8b: "An objection reader parses a bold `**answer` label more loosely than `ANSWER_AWK` (the text after its first colon), and a shape it parses worse reads unrecognized, which declines"

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:121`
**Type:** Invariant
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the residual's safety conclusion for bold-label lines; does not establish how often such lines occur (none in the probe besides the constructed one).

Same mechanism as Claim 3b: the "text after its first colon" reading can yield keep where ANSWER_AWK yields drop (`**Answer:1:** [2]`) or unrecognized (`**Answer: **keep`), not only unrecognized:

```awk
# scripts/lib/git-exec-state.sh:123
  else if (tolower(l) ~ /^\*\*answer(:|ed| \()/) print "A\t" NR "\t" option(index(l, ":") ? substr(l, index(l, ":") + 1) : "") }'
```

Executed (E2 P1): a second entry line `**Answer:1:** [2]` after `- **Answer:** seen` let `baseline written:` through. The residual as written tells a reader the looser parse is fail-closed; it is not for this shape.

**Legibility-target:** for-author
**Evidence:** `docs/working/research-2026-12-07-git-exec-state-c2.md:121`, `scripts/lib/git-exec-state.sh:121-123`, `/tmp/claude-1000/s/749409159764/scratchpad/2026-12-07-git-exec-state-c2/fc-r1/probe.log`

---

## Claim 9: Commit 1681d9e4: "a wrong but real Opened: date, a second entry answer line and `**Q-NNN:** no` all decline now"; "an option against `seen` declines and `seen` with `[1]` accepts; a read fault in the answers files refuses, never declines"; "Size: 654 code lines against the merge base"

**Location:** commit `1681d9e4` message
**Type:** Behavioral / Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the three A12 shapes as the tests construct them, the A14 split, and the size count by pr-prep step 1a's rule (exclude `docs/`, `runs/`, test skill output); does not establish that every A12-like shape declines (Claim 3b is a bold-label shape that does not).

E1 case 7 asserts `Opened: 2099-01-01` with a file objection → `declined:`, a second entry line `Q-001: [2]` → `declined: Q-001's answer at docs/working/questions.md:10 reads drop`, `**Q-001:** no, hold it` → `declined:`, `Q-001: [2]` vs entry seen → `declined:`, seen + `[1]` → `baseline written`, unclosed fence → `refuse baseline:`; all pass (ok 7). E3 extends the refusal to a file dated before Opened:. Size: E4 numstat summed over non-`docs/` paths gives 593 added + 61 deleted = 654 (paraphrased — no quote available because the figure is an awk sum over the captured numstat file, not a code line), matching `git diff --numstat "$BASE"...HEAD -- ':(top)' ':(top,exclude)docs/' …` in `~/.claude/workflows/pr-prep.md:91` (no `runs/` or `test/skills/*/output/` paths are in the diff).

**Legibility-target:** for-orchestrator-synthesis
**Evidence:** `test/scripts/git-exec-state.bats:142-165`, `/tmp/claude-1000/s/749409159764/scratchpad/2026-12-07-git-exec-state-c2/fc-r1/bats.log`, `/tmp/claude-1000/s/749409159764/scratchpad/2026-12-07-git-exec-state-c2/fc-r1/numstat.txt`, `/tmp/claude-1000/s/749409159764/scratchpad/2026-12-07-git-exec-state-c2/fc-r1/probe2.log`

---

## Claim 10: Rest of the branch — GATE_CODE copies agree (lib, SKILL.md, build-loop.sh header, orchestrator test) and the image-lag paste's check count is "eleven … (the `cd`, the tip, PATHS' eight and the installer)"; install.sh stages the two scan files where the lib looks

**Location:** `scripts/lib/dev-cycle-read.sh:1064`; `skills/dev-cycle/SKILL.md:301,321-327,918`; `devcontainer-config/install.sh:510-512`
**Type:** Configuration / Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers textual agreement of the GATE_CODE copies, the paste's count arithmetic, and the staging path against the lib's `../..` lookup; does not establish a regression check of cc-exit-scan.sh's tag-mode internals (E1 cases 1-12 pass, including case 8 "tag mode only adds fields").

```bash
# scripts/lib/dev-cycle-read.sh:1064
GATE_CODE='^scripts/(build-loop|d6|dev-cycle|questions)\.sh$|^scripts/lib/|^skills/dev-cycle/|^devcontainer-config/cc-(exit-scan|gitdir)\.sh$'
```

The same literal sits at `skills/dev-cycle/SKILL.md:918` and `test/scripts/build-loop-orchestrator.bats:614`. PATHS at `skills/dev-cycle/SKILL.md:301` lists eight paths; the paste loops over PATHS plus `devcontainer-config/install.sh` (9) after the `cd` and tip checks (2): `case "$n" in 11)` — 11 checks, as the prose says. install.sh stages into `$stage/claude-home/devcontainer-config` (`mkdir "$stage/claude-home/devcontainer-config" || exit 1` then `extract_commit … devcontainer-config/cc-exit-scan.sh devcontainer-config/cc-gitdir.sh`), which is `scripts/../..` + `/devcontainer-config/` from the lib (`GES_SCAN="$(cd -P -- "$(dirname -- "${BASH_SOURCE[0]}")/../.." …)"`, `scripts/lib/git-exec-state.sh:13`, where `scripts/` sits in `claude-home/`) (paraphrased — no quote available because the claude-home/scripts layout is established by install.sh's `assemble` list, not a single line).

**Legibility-target:** for-orchestrator-synthesis
**Evidence:** `scripts/lib/dev-cycle-read.sh:1056-1064`, `skills/dev-cycle/SKILL.md:301`, `skills/dev-cycle/SKILL.md:321-327`, `skills/dev-cycle/SKILL.md:918`, `scripts/build-loop.sh:553-557`, `devcontainer-config/install.sh:510-512`, `scripts/lib/git-exec-state.sh:13`, `test/scripts/build-loop-orchestrator.bats:611-617`

---

## Claims Requiring Attention

### Incorrect
- **Claim 3b** (`scripts/lib/git-exec-state.sh:112`): "it can only decline" is false; GES_ENTRY_AWK's first-colon reading of a bold label reads keep for `**Answer:1:** [2]` (ANSWER_AWK: drop), so that line as a second entry answer lets a baseline through (executed). Fix the reading (e.g. reuse ANSWER_AWK's label extraction) or the comment.
- **Claim 8b** (`docs/working/research-2026-12-07-git-exec-state-c2.md:121`): the residual's "a shape it parses worse reads unrecognized, which declines" has the same defect; update with the code.

### Stale
- (none)

### Mostly Accurate
- **Claim 1** (`scripts/lib/git-exec-state.sh:8-10`): the list of reader-lib names omits `ANS_WHY`, used at `:148`; write "answers_index (ANS_BAD, ANS_WHY)".

### Unverifiable
- (none)

---

## Goal-Alignment Note

The dispatch-3 goal was to close rubric ambers A12 (three objection shapes missed), A13 (two wrong comments) and A14 (outcome-word split). A14 holds fully: conflict rows 17-19 pass through to the objection reading, options against seen decline, and every read fault refuses, including an unreadable answers file of any date (executed). A12 holds for the three named shapes (executed), and the no-window, read-everything design works as documented. But the new objection reader adds a near-miss of the same kind as A12: GES_ENTRY_AWK's looser bold-label parse can read keep where ANSWER_AWK reads drop, and the comment and research residual that call it fail-closed are wrong (Claims 3b, 8b). The shape is contrived and needs an honest owner to write an unusual second answer line, so the practical risk is low. Still, it contradicts a stated invariant of the accept rule. A13 is half closed: the layout-test comment is now right (Claim 2), but the header's name list still misses `ANS_WHY` (Claim 1). No regression in the rest of the branch was found: the 12/12 test suite passes and the GATE_CODE copies, the paste count and install staging agree.
