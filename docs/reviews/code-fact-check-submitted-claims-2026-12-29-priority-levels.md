# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-12-29-priority-levels (read and run in a clone)
**Scope:** 13 claims submitted by critics, numbered 39 to 51 to follow the merged report; 49 and 50 are split. No claims were harvested.
**Checked:** 2026-12-29 (runs stamped 2026-12-30 UTC)
**Total claims checked:** 15
**Summary:** 13 verified, 2 mostly accurate, 0 stale, 0 incorrect, 0 unverifiable

Commit: 1587a2d6

Runs used throwaway repos under `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3s/w/`. Each script and its log, which holds every command with its exit code, is under `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3s/`; that is a scratch directory, because this pass may write no repo file but this report, so copy the logs if they are to be kept. In those logs `repo/` is the clone at 1587a2d6, `base/` one at 69abd2ee, and `mut/` a copy with one word removed (claim 47). No claim matches an entry in docs/reviews/hallucination-patterns.md.

---

## Submitted Claims

## Claim 39: "--start and --prompt refuse a brief whose well-formed line, with its right path, stands under 3."

**Submitted by:** security-reviewer
**Location:** `scripts/build-loop.sh:2285-2286`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a well-formed line under 3 for both modes (and 2, dropped and New for --start); does not establish that the questions route's answers are checked, nor that a list moved after the read stops a run already started.

The refusing branch does not test MODE:

```bash
# scripts/build-loop.sh:2286
elif [[ "$lv" == no\ * ]]; then x="the owner's priority list ($LEVELS) holds it under ${lv##* }, not under 1"
```
(excerpt ends :2286; enclosing dispatch() continues to :2319 — read)

Both runs printed "holds it under 3, not under 1" with exit 2, and no worktree was made. Control: with the line moved under 1, --prompt printed `ok`, exit 0.

Run: `timeout 300 bash disp.sh > logs/dispatch.log 2>&1`, cwd `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3s`, exit 0, 2026-12-30T07:04:36Z.

**Evidence:** `scripts/build-loop.sh:2273-2319`, `scripts/lib/dev-cycle-read.sh:1188-1204`, `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3s/logs/dispatch.log`

---

## Claim 40: "--start refuses an unlisted brief that has no Applied: line."

**Submitted by:** security-reviewer
**Location:** `scripts/build-loop.sh:2288`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a brief with no Applied: line while a well-formed list exists; does not establish that a go on an Applied: line is the owner's or the newest one (see 49b).

With no Applied: line the awk's `w` stays empty, so `END { exit w !~ /=go/ }` (scripts/build-loop.sh:2288) exits 1 and the refusal is set. The run refused with "does not hold it, and its Applied: line holds no go", exit 2, and no branch was left.

Run: `timeout 300 bash disp.sh > logs/dispatch.log 2>&1`, cwd `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3s`, exit 0, 2026-12-30T07:04:36Z.

**Evidence:** `scripts/build-loop.sh:2287-2288`, `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3s/logs/dispatch.log`

---

## Claim 41: "--land-cycle refuses when the owner puts an item under 3 on main while the cycle has it under 1 with --sorted 1:TITLE."

**Submitted by:** security-reviewer
**Location:** `scripts/build-loop.sh:3092-3093`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a cycle branch that moved an item from New to 1 while main moved the same title to 3, with and without --sorted; does not establish a refusal once main is merged into HEAD keeping the cycle's place and --sorted is passed again (that lands), or when the owner also retitles the line (not run).

The merge holds the title twice, and the reader's `bad` line is refused:

```bash
# scripts/build-loop.sh:3093
bad$'\t'*) echo "refuse $LEVELS: its $s copy: ${w#*$'\t'}"; return 1 ;;
```
(excerpt ends :3093; enclosing levels_kept() continues to :3105 — read)

The run printed `its merge copy: line 12 lists "Zeta" again (line 4)`, exit 2. Two neighbouring cases, for the residue: an item already under 1 on the base and left there by the cycle lands under the owner's 3 (no refusal, the owner's move wins); after main is merged into HEAD with the item kept under 1, the land refuses without --sorted ("moved from 3 to 1") and lands with --sorted 1:Zeta.

Run: `timeout 300 bash cyc.sh > logs/cycle.log 2>&1`, cwd `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3s`, exit 0, 2026-12-30T07:05:30Z.

**Evidence:** `scripts/build-loop.sh:3083-3105`, `scripts/build-loop.sh:3225-3232`, `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3s/logs/cycle.log`

---

## Claim 42: "--sorted 1:TITLE does not excuse a changed text on a line already under 1."

**Submitted by:** security-reviewer
**Location:** `scripts/build-loop.sh:3075`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers changes of wording, size, title case and appended text on a line that is under 1 on both sides, in --cycle-diff, and one in --land-cycle; does not establish anything for text changed under 2, 3 or dropped, or for the brief itself growing.

The text rule ends with `next` before the `said` rule is reached:

```awk
# scripts/build-loop.sh:3075
$1 == "1" && was != "" && ox[$2] != $4 { no("changed its text under 1, which the owner read as a go" back); next }
# scripts/build-loop.sh:3078
($1, $2) in said || $1 == "new" { next }
```

Five edits, plus one that also moved the line up, were each refused with exit 2 under --sorted for that title; the last was refused by --land-cycle too.

Run: `timeout 300 bash cyc.sh > logs/cycle.log 2>&1`, cwd `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3s`, exit 0, 2026-12-30T07:05:30Z.

**Evidence:** `scripts/build-loop.sh:3069-3082`, `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3s/logs/cycle.log`

---

## Claim 43: "a list that is a symlink reads as skip on main, and --cycle-diff refuses it in the index."

**Submitted by:** security-reviewer
**Location:** `scripts/lib/dev-cycle-read.sh:1192-1193`, `scripts/build-loop.sh:3086-3087`
**Type:** Behavioral / Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a mode 120000 entry on main and in the index (with a regular, absent or symlinked main copy); does not establish the executable or gitlink modes by a run, or a symlinked parent directory.

`main_file` fails on any entry that is not a blob and check_level prints `echo "skip $a: $FILE_WHY"` (scripts/lib/dev-cycle-read.sh:1193). The other side is `cyc_blob`: `[[ "$1" == 100644 ]] && gate_git cat-file blob "$2" > "$3"` (scripts/build-loop.sh:2862).

--check-level printed `skip ... docs/working/priorities.md is not a regular file on the default branch` for a brief and for `all`; --start refused with the same words, exit 2. --cycle-diff printed "a side is not a regular file (mode 100644), or could not be read", exit 2, in all three index cases.

Run: `timeout 300 bash cyc.sh > logs/cycle.log 2>&1`, cwd `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3s`, exit 0, 2026-12-30T07:05:30Z.

**Evidence:** `scripts/lib/dev-cycle-read.sh:603-618`, `scripts/lib/dev-cycle-read.sh:1188-1204`, `scripts/build-loop.sh:2860-2863`, `scripts/build-loop.sh:3083-3087`, `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3s/logs/cycle.log`

---

## Claim 44: "the brief lookups in levels_kept run only for lines the comparison printed, so an unchanged or merely extended list costs no lookup per item."

**Submitted by:** performance-reviewer
**Location:** `scripts/build-loop.sh:3083-3105`
**Type:** Performance
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers git process counts for lists of 5 and 400 briefed lines, unchanged and with one line added under New; does not establish awk time over the list, and a line under 1 that gains a new brief's path is a printed line, so it does cost one lookup.

The lookups stand only in the loop over the comparison's output:

```bash
# scripts/build-loop.sh:3099-3103
while IFS=$'\t' read -r w c b; do
  [[ "$c" != old ]] || gate_git cat-file -e "$3:docs/working/briefs/$b" 2>/dev/null || continue
  [[ "$c" != open ]] || ! side_blob "$3" "docs/working/briefs/$b" "$t.b" || LC_ALL=C grep -q '^Status: *open' "$t.b" || continue
  echo "refuse $LEVELS: $w"; bad=1
done < "$t.w"
```

Through a PATH shim, 5 and 400 lines gave the same counts: 20 git calls unchanged and 21 extended, none naming a brief. Three lines gaining a brief path made 3 lookups.

Run: `timeout 400 bash cyc2.sh > logs/cycle2.log 2>&1`, cwd `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3s`, exit 0, 2026-12-30T07:05:44Z.

**Evidence:** `scripts/build-loop.sh:3083-3105`, `scripts/build-loop.sh:2897-2903`, `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3s/logs/cycle2.log`

---

## Claim 45: "dispatch reads the list after the cheaper state, cap and branch checks."

**Submitted by:** performance-reviewer
**Location:** `scripts/build-loop.sh:2279-2288`
**Type:** Performance / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the order of the checks and that a refusal by state never reads the list; does not establish that the whole refused run is cheap (status_fields has already run: 31 git calls for a done brief, 35 for one that reaches the list).

The state, cap and branch tests compare strings already in STATUS, in earlier arms of the same if chain: `elif [[ "${STATUS[state]}" != open ]]` (scripts/build-loop.sh:2281) comes before `elif lv="$(check_level "$a")"; [[ "$lv" == skip\ * ]]` (scripts/build-loop.sh:2285).

With a malformed list on main, a done brief, one at the cap, --start with the branch present and --prompt with it absent each gave its own reason, not the list's. A PATH shim counted 0 git calls naming the list for the done brief and 2 for the open one.

Run: `timeout 300 bash disp.sh > logs/dispatch.log 2>&1`, cwd `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3s`, exit 0, 2026-12-30T07:04:36Z.

**Evidence:** `scripts/build-loop.sh:2273-2288`, `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3s/logs/dispatch.log`

---

## Claim 46: "both scripts read the list only through LEVELS_AWK, and levelkey is the only title normaliser (reader, comparison and --sorted)."

**Submitted by:** architecture-review
**Location:** `scripts/lib/dev-cycle-read.sh:1144-1179`, `scripts/build-loop.sh:3069-3098`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers every use of the list's path and of levelkey in scripts/ and hooks/; does not establish that --sorted accepts every spelling of a title (the reader takes the bold marks off before levelkey, --sorted does not), or how the skill's reader, an agent, reads the file.

There are two parses of the content: `main_file "$LEVELS" "$LEVELS_AWK"` (scripts/lib/dev-cycle-read.sh:1192) and `awk "$FENCE_AWK$LEVELS_AWK" "$t.$s"` (scripts/build-loop.sh:3090). levelkey is defined once (scripts/lib/dev-cycle-read.sh:1144) and called at `k = levelkey(t)` (scripts/lib/dev-cycle-read.sh:1170) and `said[substr($0, 1, i - 1), levelkey(substr($0, i + 1))] = 1` (scripts/build-loop.sh:3072); the comparison uses the reader's own second field, `$2`. No other script or hook names the file (paraphrased — no quote available because the claim is about absence; the grep is in grep.log).

**Evidence:** `scripts/lib/dev-cycle-read.sh:1142-1204`, `scripts/build-loop.sh:3069-3098`, `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3s/logs/grep.log`

---

## Claim 47: "adding priorities there [writable()] is what makes a build branch that touches the file refused; no second protected-path list was needed."

**Submitted by:** architecture-review
**Location:** `scripts/lib/dev-cycle-read.sh:256-258`
**Type:** Architectural / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers --check on a Policy: review branch that modifies the file, against the same script with the word taken out; does not establish a self-merge brief, a deletion or another-case spelling by a run (all go through the same nrules).

`elif writable "$1"; then TRUTH_WHY="cycle"` (scripts/lib/dev-cycle-read.sh:1015) feeds `cycle|settings) DENY="one of the dev cycle's own files" ;;` (scripts/build-loop.sh:1665) in nrules.

At 1587a2d6 --check printed `deny ... M docs/working/priorities.md: one of the dev cycle's own files`, exit 2. A copy that differs only by `priorities|` removed from writable() printed `ok`, exit 0, so that word alone makes the refusal.

Run: `timeout 400 bash cyc2.sh > logs/cycle2.log 2>&1`, cwd `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3s`, exit 0, 2026-12-30T07:05:44Z.

**Evidence:** `scripts/lib/dev-cycle-read.sh:256-258`, `scripts/lib/dev-cycle-read.sh:1008-1020`, `scripts/build-loop.sh:1649-1675`, `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3s/logs/cycle2.log`

---

## Claim 48: "--cycle-diff and --land-cycle apply the same levels_kept rule."

**Submitted by:** architecture-review
**Location:** `scripts/build-loop.sh:2887`, `scripts/build-loop.sh:3232`
**Type:** Architectural / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the shared call and equal verdicts on ten edits with main unmoved; does not establish equal results when main has moved, since the bases differ (merge base and index against main and the merge), as claim 41 shows.

Both call one function: `cycle_rules "$base" index` (scripts/build-loop.sh:2887) and `cycle_rules "$MAIN_SHA" merge || return 1` (scripts/build-loop.sh:3232), whose one list arm is `"$LEVELS") levels_kept "$i" "$side" "$base" || bad=1; continue ;;` (scripts/build-loop.sh:3000).

Ten edits (seven refused, three passed) gave the same result in both modes, the refusals word for word but for "index copy" against "merge copy".

Run: `timeout 400 bash cyc2.sh > logs/cycle2.log 2>&1`, cwd `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3s`, exit 0, 2026-12-30T07:05:44Z.

**Evidence:** `scripts/build-loop.sh:2865-2888`, `scripts/build-loop.sh:2956-3062`, `scripts/build-loop.sh:3205-3245`, `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3s/logs/cycle2.log`

---

## Claim 49a: "--start agrees with step 10 of skills/dev-cycle/SKILL.md for ... no ... and skip, and a repo with no list (none) dispatches as before."

**Submitted by:** api-consistency-reviewer
**Location:** `scripts/build-loop.sh:2285-2288`, `skills/dev-cycle/SKILL.md:1690-1699`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers no (new), skip (with a recorded go too) and none, compared for none with the script at 69abd2ee; does not establish the 10. line's wording, which the cycle writes, or that step 10's own no-list rules are enforced by the script (they are not, before or after).

Step 10 starts a listed brief "only while `--check-level BRIEF`, run now, prints `go`" (skills/dev-cycle/SKILL.md:1696-1697), and --start refused `no ... new` and `skip` with exit 2. With no list, --start printed `ok`, exit 0, at 1587a2d6 and at the merge base 69abd2ee alike, for a brief with no recorded go.

Run: `timeout 300 bash disp.sh > logs/dispatch.log 2>&1`, cwd `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3s`, exit 0, 2026-12-30T07:04:36Z.

**Evidence:** `scripts/build-loop.sh:2285-2288`, `skills/dev-cycle/SKILL.md:1690-1699`, `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3s/logs/dispatch.log`

---

## Claim 49b: "--start agrees with step 10 of skills/dev-cycle/SKILL.md for go ... unlisted ..."

**Submitted by:** api-consistency-reviewer
**Location:** `scripts/build-loop.sh:2285-2288`, `skills/dev-cycle/SKILL.md:1690-1699`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers go and unlisted for briefs with and without an approve-STEM or reapprove- entry; does not establish that a cycle following the skill would ever make the looser call.

They agree for a brief with no such entry: `go` starts, `unlisted` is refused. They differ for a brief that has one. Step 10 says "every run of a brief with an `approve-STEM` or `reapprove-` entry, starts only when ... its `Applied:` line holds its newest such entry's `Q-NNN=go`" (skills/dev-cycle/SKILL.md:1690-1692). On `go`, no arm of the chain reads the Applied: line (scripts/build-loop.sh:2285-2288), so --start printed `ok`, exit 0, for a level 1 brief with `Applied: Q-7=hold` and for one with Q-7 asked and unanswered. On `unlisted`, it printed `ok` with `Applied: Q-7=go` while a newer Q-9 was asked and unanswered, since the script cannot tell which ID is the newest go entry.

The script's header gives this to the caller: "the questions themselves are the caller's to check" (scripts/build-loop.sh:672). Precise version: --start never starts what step 10's list rule refuses; for a brief that has a go entry, step 10 is stricter and the caller applies it.

Run: `timeout 300 bash disp.sh > logs/dispatch.log 2>&1`, cwd `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3s`, exit 0, 2026-12-30T07:04:36Z.

**Evidence:** `scripts/build-loop.sh:666-673`, `scripts/build-loop.sh:2285-2288`, `skills/dev-cycle/SKILL.md:1690-1699`, `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3s/logs/dispatch.log`

---

## Claim 50a: "--cycle-diff accepts: a move into level 1 with its new brief's path added in the same change; ... a drop said in session; a brief closed as dropped, moved to closed/, and its line removed in one change."

**Submitted by:** api-consistency-reviewer
**Location:** `scripts/build-loop.sh:3069-3105`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the three cases, the first with --sorted 1:TITLE and the second with --sorted dropped:TITLE; does not establish acceptance without those options (both refuse), or of a line whose text changes in the same move.

The added path is excused by `[[ "$c" != old ]] || gate_git cat-file -e "$3:docs/working/briefs/$b" 2>/dev/null || continue` (scripts/build-loop.sh:3100), as the base lacks the new brief. The removed line is excused at scripts/build-loop.sh:3101, where `side_blob` gives an empty file for the path moved away, so `grep -q '^Status: *open'` finds nothing.

All three printed `ok`, exit 0 (the closed case with one line under 1 and one under 3). Controls: the first two without --sorted, and a line removed with its brief left open, were refused with exit 2.

Run: `timeout 400 bash cyc2.sh > logs/cycle2.log 2>&1`, cwd `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3s`, exit 0, 2026-12-30T07:05:44Z.

**Evidence:** `scripts/build-loop.sh:3069-3105`, `scripts/build-loop.sh:2897-2903`, `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3s/logs/cycle2.log`

---

## Claim 50b: "--cycle-diff accepts ... a reorder of two level 1 lines, whichever --sorted names."

**Submitted by:** api-consistency-reviewer
**Location:** `scripts/build-loop.sh:3081`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a swap of two neighbouring lines and of the first and third of three; does not establish longer lists or several moves at once.

True for neighbours: naming either line printed `ok`. Not true when a line stands between the two. The order rule skips only a named line and compares every other with the last unnamed one:

```awk
# scripts/build-loop.sh:3081
$1 == "1" { if (oi[$2] < last) no("is out of the owner" q "s order under 1"); else last = oi[$2] }
```

Swapping the first and third of three lines was refused, exit 2, with only the first named ("alpha" is out of order) and with only the third named ("beta" is); naming both passed. Precise version: a swap of two neighbouring lines passes whichever is named; otherwise name each line that moved.

Run: `timeout 400 bash cyc2.sh > logs/cycle2.log 2>&1`, cwd `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3s`, exit 0, 2026-12-30T07:05:44Z.

**Evidence:** `scripts/build-loop.sh:3069-3082`, `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3s/logs/cycle2.log`

---

## Claim 51: "check_level comment: "less any closed/" matches what --check-level all prints."

**Submitted by:** api-consistency-reviewer
**Location:** `scripts/lib/dev-cycle-read.sh:1186-1187`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the BRIEF field of all for a line that names a closed/ path; does not establish the single-brief form, which echoes the argument as given, closed/ included.

The comment reads "(BRIEF its path in docs/working/briefs/, less any closed/, or "-")" (scripts/lib/dev-cycle-read.sh:1186-1187). The reader keeps only the file name, `sub(/.*\//, "", b)` (scripts/lib/dev-cycle-read.sh:1165), and check_level puts back `b="docs/working/briefs/$b"` (scripts/lib/dev-cycle-read.sh:1200).

For a line ending `Brief: docs/working/briefs/closed/2026-10-01-x.md`, all printed `1 1 docs/working/briefs/2026-10-01-x.md - **Beta**: ...`; a line with no brief printed `-`.

Run: `timeout 400 bash cyc2.sh > logs/cycle2.log 2>&1`, cwd `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3s`, exit 0, 2026-12-30T07:05:44Z.

**Evidence:** `scripts/lib/dev-cycle-read.sh:1147-1204`, `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3s/logs/cycle2.log`

---

## Claims Requiring Attention

### Incorrect
- None.

### Stale
- None.

### Mostly Accurate
- **Claim 49b** (`scripts/build-loop.sh:2285-2288`): for a brief that has an approve-STEM or reapprove- entry, --start is looser than step 10 (a hold or an unanswered entry does not stop a level 1 brief); the header leaves that check to the caller.
- **Claim 50b** (`scripts/build-loop.sh:3081`): holds for two neighbouring lines; with a line between them, both moved lines must be named.

### Unverifiable
- None.

## Goal-Alignment Note

- **Success criterion met:** yes. All 13 submitted claims have verdicts at 1587a2d6; 14 of the 15 entries rest on runs, and claim 46, about code structure, on reading and a grep.
- **Bearing on the goal:** the claims that keep level 1 the owner's go hold when run. Neither qualified claim lets the cycle sort on the owner's behalf: 49b is a check the skill gives to the caller, and 50b refuses more than the claim says.
- **Not covered:** no new claims were harvested, and the known items listed in the shared brief were not re-raised.
