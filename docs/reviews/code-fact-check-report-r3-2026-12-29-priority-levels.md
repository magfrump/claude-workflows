# Code Fact-Check Report

**Commit:** 1587a2d6
**Repository:** claude-workflows (`/workspace/.worktrees/wt-2026-12-29-priority-levels`, branch `feat/priority-levels`)
**Scope:** full branch, `git diff main...HEAD` with `docs/reviews/` left out (merge base 69abd2ee)
**Checked:** 2026-12-29
**Total claims checked:** 34
**Summary:** 28 verified, 6 mostly accurate, 0 stale, 0 incorrect, 0 unverifiable

No claim matches an entry in `docs/reviews/hallucination-patterns.md`, and none qualifies as a new one. Declined rows C5 to C10 and C15 are not raised again.

---

## Claim 1: "`/pre-mortem`: not triggered; no path here matches the enforcement pattern in `hooks/live-verify-gate.sh`, and the unit is under 500 lines ... [the files] are already over 500 lines"

**Location:** `docs/working/plan-2026-12-29-priority-levels.md:44,73`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the changed-path list against the hook's stated set and the file lengths; does not establish the pre-mortem workflow's other triggers.
**Legibility-target:** for-author

The hook's set is `the ones under devcontainer-config/ that the trust manifest hashes, plus` / `install.sh per decision 035, plus scripts/cc-mod-check.sh` (`hooks/live-verify-gate.sh:14-15`, excerpt of a header comment), with five host tools named after it. No changed path is one of them, the unit is 382 lines outside `docs/`, and the four files hold 3332, 841, 1777 and 1796 lines (paraphrased — no quote available because these are `git diff --numstat` and `wc -l` counts).

**Evidence:** `hooks/live-verify-gate.sh:13-24`

---

## Claim 2: "a typo in one line hides an item and the rest still starts | every unread line makes the file malformed"

**Location:** `docs/working/plan-2026-12-29-priority-levels.md:46`
**Type:** Invariant
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers lines under a heading and lines above the first one; does not establish anything about lines inside a fence above the first heading beyond that they are skipped.
**Legibility-target:** for-author

True under a heading. Above the first heading a line that holds no dated brief name is passed over: `cur == "" || /^[ \t]*$/ { next }` (`scripts/lib/dev-cycle-read.sh:1160`). In the probe `- lost item: typed above`, placed above `## 1, build`, left `ok all 2` with no `skip`. The lib's comment (Claim 22) and the research doc's line 39 say "under a heading", which is right. Precise version: "every unread line under a heading, and one above them that names a dated brief".

**Evidence:** `scripts/lib/dev-cycle-read.sh:1159-1161`; `timeout 300 bats /tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3r3/probe3.bats`, cwd `/workspace/.worktrees/wt-2026-12-29-priority-levels`, exit 0, 2026-12-30T06:55:06Z, output `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3r3/probe3.log`

---

## Claim 3: "`truthrule` answers `cycle` for them, and that one word drives four rules ... `dispatch` ... does not read the go question"

**Location:** `docs/working/research-2026-12-29-priority-levels.md:11-13`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the four named consumers and `dispatch`'s refusal chain; does not establish that no fifth consumer exists.
**Legibility-target:** for-author

`elif writable "$1"; then TRUTH_WHY="cycle"` (`scripts/lib/dev-cycle-read.sh:1015`). `nrules`: `cycle|settings) DENY="one of the dev cycle's own files" ;;`; floor: `if truthrule "$lp"; then FLOOR_WHY="$TRUTH_WHY"` (`scripts/lib/dev-cycle-read.sh:1097`); `--check-fix`: `skip $a: one of the cycle's own files` (`scripts/dev-cycle.sh:236`), printed for the list in the probe; `cycle_rules`: `if truthrule "$lp" && [[ "$TRUTH_WHY" != cycle ]]` (`scripts/build-loop.sh:2975`). `dispatch` calls `check_level` and reads `Applied:`, never a questions file (paraphrased — no quote available because the claim covers absence of a call).

**Evidence:** `scripts/lib/dev-cycle-read.sh:1010-1020`, `scripts/build-loop.sh:2272-2330`, `scripts/build-loop.sh:2975`, `scripts/dev-cycle.sh:231-243`

---

## Claim 4: "`docs/roadmap.md` is 1,372 lines and 248 KB; Next holds 3 items and Ideas 142 ... 145 in all. 108 are listed. 37 are left out ... The 109th line is from Now"

**Location:** `docs/working/research-2026-12-29-priority-levels.md:15,99-107`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the counts, the five groups' sizes and names, and the title match at 69abd2ee; does not establish each group's reason beyond a spot check (most "parked" ones carry the owner's answer), nor the sizes and suggested levels, which the doc calls estimates.
**Legibility-target:** for-author

Recomputed at 69abd2ee: 1372 lines, 247,604 bytes, 3 numbered Next items, 142 Ideas. All 109 list titles match a roadmap title: 105 in Ideas, 3 in Next, 1 in Now. 37 Ideas are unlisted, and the named groups account for each (7 + 11 + 8 + 3 + 8 = 37) (paraphrased — no quote available because these are computed counts). The `## 3` items at Next include `3. **The dev-cycle skill, unit 2 of its split`.

**Evidence:** `docs/roadmap.md` at 69abd2ee; `python3 /tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3r3/nums.py`, cwd `/workspace/.worktrees/wt-2026-12-29-priority-levels`, exit 0, 2026-12-30 about 06:52Z, script and roadmap copy in `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3r3/` (`nums.py`, `rm.md`)

---

## Claim 5: "No `approve-STEM` question is open today, and the only open brief is this one (the later-no build's reads `done`)"

**Location:** `docs/working/research-2026-12-29-priority-levels.md:16`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers main at bab5f45d; does not establish the state at any later commit.
**Legibility-target:** for-author

No `### ` heading in main's questions file holds `approve` and only this brief matches `Status: open` (paraphrased — no quote available because the claim covers absence of matches). `docs/working/briefs/2026-12-29-later-no-stops-build.md:1` reads `Status: done`; its `Applied: Q-554=go, Q-571=merged` and this brief's `Applied: Q-570=go` also bear out "both In flight items have a recorded go" (line 107).

**Evidence:** `docs/working/briefs/2026-12-29-later-no-stops-build.md:1,54`, `docs/working/briefs/2026-12-29-priority-levels.md:1,56`

---

## Claim 6: "Without the file, a repo keeps its questions and every rule it has ... Only the usage lines and one sentence of the loop prompt change, and a build branch that would create the file is refused"

**Location:** `docs/working/research-2026-12-29-priority-levels.md:20`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers dispatch without a list, the diff's other touched output, and the path rule that refuses a new file; does not establish how a model reads the skill without the file.
**Legibility-target:** for-author

With no list `check_level` prints `none $a` (`scripts/lib/dev-cycle-read.sh:1193`), which none of `dispatch`'s three new branches matches (`skip\ *`, `no\ *`, `unlisted\ *`, `scripts/build-loop.sh:2284-2288`); the probe's by-hand brief started (`[no list, by hand] rc=0 ok`). The creation refusal is `nrules`' path test, which does not look at whether the file exists.

**Evidence:** `scripts/build-loop.sh:2284-2288`, `scripts/lib/dev-cycle-read.sh:1192-1194`; `timeout 300 bats /tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3r3/probe.bats`, cwd `/workspace/.worktrees/wt-2026-12-29-priority-levels` (each case in its own throwaway repo), exit 1, 2026-12-30T06:52:43Z, output `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3r3/probe.log` (exit 1 is a `cp` into a folder the probe itself had emptied, after the lines used here; the rest was re-run as probe2)

---

## Claim 7: "the gate refuses any change by the cycle to a level 1 line's text, even one the owner just moved in session ... `--sorted LEVEL:TITLE` ... so that "Zeta to 3" cannot land under 1"

**Location:** `docs/working/research-2026-12-29-priority-levels.md:69-72`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers lines the base has; does not establish a text check for a line that is new to the list and named by `--sorted` (none exists; the skill has the final message quote it whole).
**Legibility-target:** for-author

The text rule comes before the `said` exemption: `$1 == "1" && was != "" && ox[$2] != $4 { no("changed its text under 1` (`scripts/build-loop.sh:3075`, one awk rule; whole program :3069-3082 read). Probe: `--sorted 1:Zeta` with changed text refused; the bats case refuses `--sorted 3:Zeta` for a line put under 1.

**Evidence:** `scripts/build-loop.sh:3069-3082`; `timeout 550 bats test/scripts/priority-levels.bats`, cwd `/workspace/.worktrees/wt-2026-12-29-priority-levels`, exit 0, 2026-12-30T06:51:52Z, output `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3r3/bats.log`; `timeout 300 bats /tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3r3/probe.bats`, cwd `/workspace/.worktrees/wt-2026-12-29-priority-levels` (each case in its own throwaway repo), exit 1, 2026-12-30T06:52:43Z, output `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3r3/probe.log` (exit 1 is a `cp` into a folder the probe itself had emptied, after the lines used here; the rest was re-run as probe2)

---

## Claim 8: "`--check-level all` reads this text as 109 items; nothing is in level 1 until the owner puts it there ... To add an item, type "- a few words" under any heading ... If the file cannot be read, nothing starts ... only your commit can fix it"

**Location:** `docs/working/research-2026-12-29-priority-levels.md:97,111-122`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the list and how-to text run through the real reader and gate; does not establish the model-side promises (which line the final message names, merges asking as before), nor each item's plain-language claim.
**Legibility-target:** for-author

Probe: `ok all 109`, all 109 `new`; `- a few words` reads as an item; the text as the cycle's first list passes `--cycle-diff` (`first list by cycle: 0 ok`); a malformed list refuses a level 1 brief, and one from before the list that holds a go; and a cycle that repairs the owner's malformed list is refused with `its base copy: line 9 is not an item`, which is what makes "only your commit can fix it" true.

**Evidence:** `scripts/lib/dev-cycle-read.sh:1147-1204`, `scripts/build-loop.sh:3083-3105`; `timeout 300 bats /tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3r3/probe.bats`, cwd `/workspace/.worktrees/wt-2026-12-29-priority-levels` (each case in its own throwaway repo), exit 1, 2026-12-30T06:52:43Z, output `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3r3/probe.log` (exit 1 is a `cp` into a folder the probe itself had emptied, after the lines used here; the rest was re-run as probe2); `timeout 300 bats /tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3r3/probe2.bats`, cwd `/workspace/.worktrees/wt-2026-12-29-priority-levels`, both cases ok, exit 1, 2026-12-30T06:53:25Z, output `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3r3/probe2.log` (exit 1 comes with bats' "Executed 3 instead of expected 2 tests" warning, not from a failed case)

---

## Claim 9: "In its **Slots** bullet, replace the sentence that starts "No loop starts until you answer its brief's `approve-STEM` entry" (it ends "until you answer `[1]`.")"

**Location:** `docs/working/research-2026-12-29-priority-levels.md:247`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the present wording of `docs/dev-cycle.md` on this branch; does not establish the wording after the owner makes the later-no build's edits, which lengthen this sentence's end (the research doc's item 4 warns of the overlap).
**Legibility-target:** for-author

The sentence stands there: `No loop starts` / `until you answer its brief's `approve-STEM` entry with `[1] go`` ... `until you answer `[1]`.` (`docs/dev-cycle.md:41-44`, line breaks inside).

**Evidence:** `docs/dev-cycle.md:39-47`

---

## Claim 10: "Only level 1 briefs fill the queue."

**Location:** `docs/working/research-2026-12-29-priority-levels.md:249`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the settings text against the skill's queue rule; does not establish how the queue is counted in practice (no script counts it).
**Legibility-target:** for-author

The skill counts one more kind: `the queue counts only level 1 briefs and those from before the list` (`skills/dev-cycle/SKILL.md:1377`, excerpt of a bullet, read whole). The settings text's next sentence says such briefs keep their question, but not that they fill the queue. Precise version: "Only level 1 briefs, and those from before the list, fill the queue." The owner is asked to paste this line, so it is worth the few words.

**Evidence:** `skills/dev-cycle/SKILL.md:1375-1384`, `docs/dev-cycle.md:44-47`

---

## Claim 11: "For the dev cycle, items 1 to 4"

**Location:** `docs/working/research-2026-12-29-priority-levels.md:253-256`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the marks the measure counts, what the two modes refuse and what is left; does not establish that the measure will be computable from real records.
**Legibility-target:** for-author

Step 10 writes both marks: `its `10.` line adds `(level 1)`` and `named once on the `7.` line as `taken back: STEM`` (`skills/dev-cycle/SKILL.md:1697-1699`), the second only for the owner's moves. Item 3's gap is real: a level 1 brief is started without a look at its own question (`elif [[ "$lv" == unlisted\ * ]] &&` is the only branch that reads `Applied:`, `scripts/build-loop.sh:2288`). Item 4: the later-no doc says `Items 1 and 2 are edits to `docs/dev-cycle.md`, under **Slots**` (its line 107).

**Evidence:** `skills/dev-cycle/SKILL.md:1696-1699`, `scripts/build-loop.sh:2284-2288`

---

## Claim 12: "No `approve-` or `reapprove-` entry is filed, but for a brief that already has one: that one keeps its answers and its questions"

**Location:** `guides/owner-questions.md:49`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers agreement with the skill; does not establish agent behaviour.
**Legibility-target:** for-author

Matches `no `approve-STEM` or `reapprove-` entry is filed (but see "From before the list")` and `keeps the question route until it closes, `reapprove-` entries included` (`skills/dev-cycle/SKILL.md:1364`, `:1381-1382`, line break inside).

**Evidence:** `skills/dev-cycle/SKILL.md:1363-1384`

---

## Claim 13: "Where the repo has a priority list ... there is no question: the cycle gives the brief a line under `## New, not sorted`, and you move it under `## 1, build`, which is the go"

**Location:** `guides/parallel-sessions.md:49`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a hand-written brief with no go entry; does not establish the case of a hand-written brief for an item the list already holds under the same title.
**Legibility-target:** for-author

The skill says so: `brief that is `unlisted` and has no go entry (written by hand, say) gets its own line under New, with its path` (`skills/dev-cycle/SKILL.md:1371`). Until then it does not start (probe `[by hand] rc=2 ... does not hold it, and its Applied: line holds no go`), and under 1 it does (`[start x at 1 no Applied] rc=0 ok`).

**Evidence:** `skills/dev-cycle/SKILL.md:1370-1371`, `scripts/build-loop.sh:2286-2288`; `timeout 300 bats /tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3r3/probe.bats`, cwd `/workspace/.worktrees/wt-2026-12-29-priority-levels` (each case in its own throwaway repo), exit 1, 2026-12-30T06:52:43Z, output `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3r3/probe.log` (exit 1 is a `cp` into a folder the probe itself had emptied, after the lines used here; the rest was re-run as probe2)

---

## Claim 14: "docs/working/priorities.md (the owner's priority list): a line stands under a heading other than New, not sorted, only where BASE has it, unless --sorted LEVEL:TITLE names it there ... Deleting the file refuses, as does a copy the lib's LEVELS_AWK calls bad"

**Location:** `scripts/build-loop.sh:285-297`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every clause, each by a passing test or probe; does not establish limits on a line under New (its text, brief and removal are free, as the header's "Outside New" implies), nor on text under 2, 3 or Dropped.
**Legibility-target:** for-author

Placement: `was == "" { no("is new under " $1 own); next }` and `was != $1 { no("moved from "`. Text under 1: Claim 7. Order: `if (oi[$2] < last) no("is out of the owner"`, after the `said` exemption. Added brief: the `old` mark, tested with `cat-file -e "$3:docs/working/briefs/$b"`. Brief kept: `$1 != "new" && was != "" && ob[$2] != "-" && ob[$2] != $3`. Deletion: `ol[k] != "new"` with the `open` mark, where `! side_blob ... ||` makes an unreadable brief refuse. Deleted file and either malformed copy refuse at once. An unused `--sorted 1:Nowhere` printed `ok`. All quotes from `scripts/build-loop.sh:3069-3105`, read whole. The unreadable-brief branch was read, not run.

**Evidence:** `scripts/build-loop.sh:3063-3105`, `scripts/build-loop.sh:2894-2903`; `timeout 550 bats test/scripts/priority-levels.bats`, cwd `/workspace/.worktrees/wt-2026-12-29-priority-levels`, exit 0, 2026-12-30T06:51:52Z, output `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3r3/bats.log`; `timeout 300 bats /tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3r3/probe.bats`, cwd `/workspace/.worktrees/wt-2026-12-29-priority-levels` (each case in its own throwaway repo), exit 1, 2026-12-30T06:52:43Z, output `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3r3/probe.log` (exit 1 is a `cp` into a folder the probe itself had emptied, after the lines used here; the rest was re-run as probe2); `timeout 300 bats /tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3r3/probe3.bats`, cwd `/workspace/.worktrees/wt-2026-12-29-priority-levels`, exit 0, 2026-12-30T06:55:06Z, output `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3r3/probe3.log`

---

## Claim 15: "is judged against main by --cycle-diff's rules with these --answered, --file-answered, --migrated and --sorted values"

**Location:** `scripts/build-loop.sh:345-352`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the merge being judged against main, with an owner's move made meanwhile kept; does not establish a `--sorted` value given to `--land-cycle` itself by a run (the option loop and `SORTED` are shared, read only).
**Legibility-target:** for-author

One parse loop serves both modes: `elif [[ "$1" == --sorted && $# -ge 2 && "$2" =~ ^(1|2|3|dropped):[^[:space:]] ]]; then SORTED+=("$2")` (`scripts/build-loop.sh:932`; excerpt of the loop, read whole), and both call `cycle_rules`. The bats case lands while Alpha was moved to 3 on main, and it stays there.

**Evidence:** `scripts/build-loop.sh:925-940`, `scripts/build-loop.sh:2958-3000`; `timeout 550 bats test/scripts/priority-levels.bats`, cwd `/workspace/.worktrees/wt-2026-12-29-priority-levels`, exit 0, 2026-12-30T06:51:52Z, output `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3r3/bats.log`

---

## Claim 16: "idea log, docs/working/watching.md, priorities.md and ... [and the loop prompt:] Never write ... docs/working/priorities.md"

**Location:** `scripts/build-loop.sh:503,2522`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a build branch that changes the file; does not establish a branch that creates or deletes it by a run (same path test, read only).
**Legibility-target:** for-author

The bats case gets `deny $BX M $L: one of the dev cycle's own files`; the rule is `cycle|settings) DENY="one of the dev cycle's own files" ;;` in `nrules` (excerpt; function read whole).

**Evidence:** `scripts/build-loop.sh:1650-1676`; `timeout 550 bats test/scripts/priority-levels.bats`, cwd `/workspace/.worktrees/wt-2026-12-29-priority-levels`, exit 0, 2026-12-30T06:51:52Z, output `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3r3/bats.log`

---

## Claim 17: "--start ... where there is a priority list (the lib's check_level), the brief under its level 1, or unlisted with a Q-NNN=go on its Applied: line and no hold or drop after it (both checked for --prompt too; the questions themselves are the caller's to check)"

**Location:** `scripts/build-loop.sh:666-672`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers levels 1, 3, New, unlisted, malformed and no list; does not establish a race between the check and a later push to main.
**Legibility-target:** for-author

The branches carry no `MODE` test: `elif [[ "$lv" == no\ * ]]; then x="the owner's priority list ($LEVELS) holds it under ${lv##* }, not under 1"` (`:2286`, excerpt of the chain, `dispatch` read whole). Probe: `--prompt` refused under New and on a malformed list.

**Evidence:** `scripts/build-loop.sh:2272-2330`; `timeout 550 bats test/scripts/priority-levels.bats`, cwd `/workspace/.worktrees/wt-2026-12-29-priority-levels`, exit 0, 2026-12-30T06:51:52Z, output `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3r3/bats.log`; `timeout 300 bats /tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3r3/probe.bats`, cwd `/workspace/.worktrees/wt-2026-12-29-priority-levels` (each case in its own throwaway repo), exit 1, 2026-12-30T06:52:43Z, output `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3r3/probe.log` (exit 1 is a `cp` into a folder the probe itself had emptied, after the lines used here; the rest was re-run as probe2)

---

## Claim 18: "# From before the list: its go is the last answer its Applied: line records."

**Location:** `scripts/build-loop.sh:2287`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers go, hold and drop items in either order; does not establish that the recorded answer still matches the question, which this mode does not read.
**Legibility-target:** for-author

`for (i = 1; i <= n; i++) if (a[i] ~ / Q-[0-9]+=(go|hold|drop)[ \t\r]*$/) w = a[i]` keeps the last such item, and `exit w !~ /=go/` decides (`:2288`). Go then hold refuses; hold, go, redispatch starts.

**Evidence:** `scripts/build-loop.sh:2286-2288`; `timeout 550 bats test/scripts/priority-levels.bats`, cwd `/workspace/.worktrees/wt-2026-12-29-priority-levels`, exit 0, 2026-12-30T06:51:52Z, output `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3r3/bats.log`; `timeout 300 bats /tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3r3/probe.bats`, cwd `/workspace/.worktrees/wt-2026-12-29-priority-levels` (each case in its own throwaway repo), exit 1, 2026-12-30T06:52:43Z, output `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3r3/probe.log` (exit 1 is a `cp` into a folder the probe itself had emptied, after the lines used here; the rest was re-run as probe2)

---

## Claim 19: "LEVELS_DIFF_AWK prints one refusal per line; one that ends in "<TAB>old|open<TAB>BRIEF" counts only if BASE has that brief's file, or if the file is open after the change. A list the base lacks is judged as if every line were new. Prints refuse lines; returns 1 on any."

**Location:** `scripts/build-loop.sh:3063-3067`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers both marks, the missing base and the return; does not establish a match with the brief reader's own `Status:` reading for fenced or odd briefs.
**Legibility-target:** for-author

`[[ "$c" != old ]] || gate_git cat-file -e "$3:docs/working/briefs/$b" 2>/dev/null || continue` and `[[ "$c" != open ]] || ! side_blob ... || LC_ALL=C grep -q '^Status: *open' "$t.b" || continue` (`:3100-3101`); an absent base leaves an empty `$t.lo`. The bats case with no base list gives five "is new under" refusals.

**Evidence:** `scripts/build-loop.sh:3069-3105`; `timeout 550 bats test/scripts/priority-levels.bats`, cwd `/workspace/.worktrees/wt-2026-12-29-priority-levels`, exit 0, 2026-12-30T06:51:52Z, output `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3r3/bats.log`

---

## Claim 20: "--check-level  where the owner's priority list ... holds a brief, or the whole list (all): "go BRIEF N" ... or "skip BRIEF: WHY"; the lib's check_level comment says more, and gives all's lines"

**Location:** `scripts/dev-cycle.sh:103-107`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the printed words and the default-branch reading; does not establish `all`'s `none all` and `skip all: WHY`, which neither comment spells out.
**Legibility-target:** for-author

`--check-level) check_level "$a" ;;` (`:268`) prints the function's line unchanged, and the bats case shows that a list only in the working tree still gives `none`.

**Evidence:** `scripts/dev-cycle.sh:103-107,246-272`; `timeout 550 bats test/scripts/priority-levels.bats`, cwd `/workspace/.worktrees/wt-2026-12-29-priority-levels`, exit 0, 2026-12-30T06:51:52Z, output `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3r3/bats.log`

---

## Claim 21: "writable: ... priorities.md the owner's priority list (check_level)"

**Location:** `scripts/lib/dev-cycle-read.sh:252-257`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the regex and `--check-write`'s answer (also its header list, `scripts/dev-cycle.sh:28-31`); does not establish that every other prose list of the cycle's files names it.
**Legibility-target:** for-author

The pattern holds `(questions|questions-archive|idea-log|watching|priorities|roadmap-from-questions)` (`:257`); the probe's `--check-write` printed `ok docs/working/priorities.md`.

**Evidence:** `scripts/lib/dev-cycle-read.sh:252-258`; `timeout 300 bats /tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3r3/probe.bats`, cwd `/workspace/.worktrees/wt-2026-12-29-priority-levels` (each case in its own throwaway repo), exit 1, 2026-12-30T06:52:43Z, output `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3r3/probe.log` (exit 1 is a `cp` into a folder the probe itself had emptied, after the lines used here; the rest was re-run as probe2)

---

## Claim 22: "TITLE is the bold text the line opens with, else what stands before its first ": " ... prints per item ... or one line "bad<TAB>WHY". Any line under a heading that is neither blank nor an item is bad, never passed over"

**Location:** `scripts/lib/dev-cycle-read.sh:1131-1141`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the title rule, the outputs and the malformed cases; does not establish that a brief path without a date is caught (`Brief: docs/working/briefs/foo.md` is accepted, and names no brief).
**Legibility-target:** for-author

Every "bad" case holds (the bats file runs 16 of them). Two outcomes are left out: a line with no `: ` has its whole text as title, since `else if (i = index(t, ": ")) t = substr(t, 1, i - 1)` (`:1169`) then changes nothing, which is the form the how-to tells the owner to type; and the program can also print `print "odd " odd " " oddwhy` or `print "unbalanced " fline` (`:1177-1178`), which both callers handle. Precise version: "else what stands before its first ": ", or the whole line", and "or one line bad, odd or unbalanced".

**Evidence:** `scripts/lib/dev-cycle-read.sh:1142-1181`; `timeout 550 bats test/scripts/priority-levels.bats`, cwd `/workspace/.worktrees/wt-2026-12-29-priority-levels`, exit 0, 2026-12-30T06:51:52Z, output `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3r3/bats.log`; `timeout 300 bats /tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3r3/probe2.bats`, cwd `/workspace/.worktrees/wt-2026-12-29-priority-levels`, both cases ok, exit 1, 2026-12-30T06:53:25Z, output `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3r3/probe2.log` (exit 1 comes with bats' "Executed 3 instead of expected 2 tests" warning, not from a failed case)

---

## Claim 23: "check_level BRIEF|all: ... "go BRIEF N" ... "no BRIEF LEVEL" ... "unlisted BRIEF", "none BRIEF" ... or "skip BRIEF: WHY" ... For all: "ok all COUNT", then "LEVEL N BRIEF LINE" per item"

**Location:** `scripts/lib/dev-cycle-read.sh:1182-1187`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each printed form; does not establish, because the comment does not say, that `all` prints `none all` or `skip all: WHY`, and that an argument that is no brief also gets a `skip`.
**Legibility-target:** for-author

The code prints `none $a`, `skip $a: $FILE_WHY`, `ok all $(grep -c . <<<"$FILE_OUT" || true)`, `r="no $a $l"`, `r="go $a ${n[$l]}"` and `${r:-unlisted $a}` (`:1191-1203`, the whole function read). An empty list prints `ok all 0`.

**Evidence:** `scripts/lib/dev-cycle-read.sh:1188-1204`; `timeout 550 bats test/scripts/priority-levels.bats`, cwd `/workspace/.worktrees/wt-2026-12-29-priority-levels`, exit 0, 2026-12-30T06:51:52Z, output `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3r3/bats.log`; `timeout 300 bats /tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3r3/probe.bats`, cwd `/workspace/.worktrees/wt-2026-12-29-priority-levels` (each case in its own throwaway repo), exit 1, 2026-12-30T06:52:43Z, output `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3r3/probe.log` (exit 1 is a `cp` into a folder the probe itself had emptied, after the lines used here; the rest was re-run as probe2); `timeout 300 bats /tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3r3/probe2.bats`, cwd `/workspace/.worktrees/wt-2026-12-29-priority-levels`, both cases ok, exit 1, 2026-12-30T06:53:25Z, output `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3r3/probe2.log` (exit 1 comes with bats' "Executed 3 instead of expected 2 tests" warning, not from a failed case)

---

## Claim 24: "[Steps 6 and 7] no such entry is filed ... Each new Next item or Idea then gets its line under New ... A `no` from `--check-level BRIEF` is a no ... but for `new` ... So too when it is `unlisted` with no go entry. On its `skip`, no run starts, but a merge goes ahead. A `go` is the `keep` of a brief with no go entry"

**Location:** `skills/dev-cycle/SKILL.md:862-864,935-940`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers agreement of steps 6 and 7 with steps 8 and 10, the final message and the printed words, for a listed brief, one from before the list, one by hand, a fix brief and one sent back to New; does not establish how a session applies them, nor any script refusal of the merge half (none exists; the research doc says so).
**Legibility-target:** for-author

Each word lands the same way in the script: `no`, `skip` and `unlisted` without a recorded go all refuse a start (Claims 18, 17). Step 10 repeats it: `it starts only while `--check-level BRIEF`, run now,` / `prints `go`` (`skills/dev-cycle/SKILL.md:1696-1697`). Sent back to New reads `no BRIEF new`, so no run starts, its finished branch gets a merge entry, and it is not counted as taken back.

**Evidence:** `skills/dev-cycle/SKILL.md:927-956,1363-1384,1688-1699`

---

## Claim 25: "`--check-level all` prints it, and `--check-level BRIEF` prints `go BRIEF N`, `no BRIEF LEVEL`, `unlisted`, `none` ... or `skip` ... No other line names a brief by path or dated name (that makes the list malformed)"

**Location:** `skills/dev-cycle/SKILL.md:1365-1372`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the words and the malformed forms the tests name; does not establish that `unlisted` and `none` are printed bare (each is followed by the brief's path).
**Legibility-target:** for-author

See Claims 22 and 23. The rule is `if (dated($0) || tolower($0) ~ /(^|[^a-z])brief:|docs\/working\/briefs\//) bad(` (`scripts/lib/dev-cycle-read.sh:1167`, excerpt of one statement).

**Evidence:** `scripts/lib/dev-cycle-read.sh:1159-1167,1188-1204`; `timeout 550 bats test/scripts/priority-levels.bats`, cwd `/workspace/.worktrees/wt-2026-12-29-priority-levels`, exit 0, 2026-12-30T06:51:52Z, output `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3r3/bats.log`

---

## Claim 26a: "The cycle may send any line back there, add ` Brief: PATH` at a line's end as it writes that brief ... gets its own line under New, with its path ... [an owner's words] the cycle writes at once, the line's text unchanged"

**Location:** `skills/dev-cycle/SKILL.md:1368-1374`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers whether `--cycle-diff` lets each of these edits land, at levels 1 and 2 and under New, a rider's line taken from New and a dropped brief's line included; does not establish adding a path in a later change than the brief itself, which level 1 refuses.
**Legibility-target:** for-author

Probes, all `ok`: Beta sent back with new text and its brief; a new brief and its path in one change on a level 1 and a level 2 line; a new brief's path on a line moved with `--sorted 1:Zeta`; a line new to the list with `--sorted`; a reorder with `--sorted`; a New line deleted; a line deleted as its brief is set to dropped and moved to `closed/` (paraphrased — no quote available because these are fourteen probe lines, kept in the logs).

**Evidence:** `scripts/build-loop.sh:3069-3105`; `timeout 300 bats /tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3r3/probe.bats`, cwd `/workspace/.worktrees/wt-2026-12-29-priority-levels` (each case in its own throwaway repo), exit 1, 2026-12-30T06:52:43Z, output `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3r3/probe.log` (exit 1 is a `cp` into a folder the probe itself had emptied, after the lines used here; the rest was re-run as probe2); `timeout 300 bats /tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3r3/probe2.bats`, cwd `/workspace/.worktrees/wt-2026-12-29-priority-levels`, both cases ok, exit 1, 2026-12-30T06:53:25Z, output `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3r3/probe2.log` (exit 1 comes with bats' "Executed 3 instead of expected 2 tests" warning, not from a failed case); `timeout 300 bats /tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3r3/probe3.bats`, cwd `/workspace/.worktrees/wt-2026-12-29-priority-levels`, exit 0, 2026-12-30T06:55:06Z, output `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3r3/probe3.log`

---

## Claim 26b: "[The cycle may] take out a line whose brief is done or dropped"

**Location:** `skills/dev-cycle/SKILL.md:1370`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a brief that is done on main but not yet in the cycle's worktree; does not establish how often an iteration tries it.
**Legibility-target:** for-author

It lands when the cycle's own tree reads the brief as closed. For a self-merge or approved merge made in the same iteration it does not: the skill itself notes that such a brief `reads `done` only on main, WT's copy still reads` / ``Status: open`` (`skills/dev-cycle/SKILL.md:811-812`), so `--cycle-diff` printed `refuse ...: "beta" is gone from 1, and names no closed brief`; after main was merged into the worktree the same edit printed `ok`. The remedy step 9 gives (fix the change, or merge main in) recovers it. Precise version: "take out a line whose brief is done or dropped (one merged this iteration: the next iteration takes it out, as with its move to `closed/`)".

**Evidence:** `skills/dev-cycle/SKILL.md:810-815`, `scripts/build-loop.sh:3100-3102`; `timeout 300 bats /tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3r3/probe2.bats`, cwd `/workspace/.worktrees/wt-2026-12-29-priority-levels`, both cases ok, exit 1, 2026-12-30T06:53:25Z, output `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3r3/probe2.log` (exit 1 comes with bats' "Executed 3 instead of expected 2 tests" warning, not from a failed case)

---

## Claim 27: "In place of Now and Next items, take level 1 from the top ... sends the line back to New ... A brief with an `approve-STEM` entry gets no line and keeps the question route until it closes ... under 1 it still waits for its entry's go"

**Location:** `skills/dev-cycle/SKILL.md:1375-1384`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers agreement with step 10 and what the scripts allow; does not establish that a script holds a level 1 brief for its older question's go (`--start` starts it, as the header and research doc say).
**Legibility-target:** for-author

Step 10's first bullet keeps `every run of a brief with an `approve-STEM`` / `or `reapprove-` entry` on its `Q-NNN=go` (`skills/dev-cycle/SKILL.md:1690-1692`), and the list bullet is limited to `a brief with no such entry` (`:1696`). An unlisted brief with a recorded go starts (`[w unlisted go] rc=0 ok`).

**Evidence:** `skills/dev-cycle/SKILL.md:1339-1384,1688-1699`; `timeout 300 bats /tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3r3/probe.bats`, cwd `/workspace/.worktrees/wt-2026-12-29-priority-levels` (each case in its own throwaway repo), exit 1, 2026-12-30T06:52:43Z, output `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3r3/probe.log` (exit 1 is a `cp` into a folder the probe itself had emptied, after the lines used here; the rest was re-run as probe2)

---

## Claim 28: "[Riders] nor stands on the priority list anywhere but under New ... delete it from Ideas in the same edit (and its line under New)"

**Location:** `skills/dev-cycle/SKILL.md:1392-1396`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers whether the edit lands; does not establish title matching between the two files (no script compares them; declined as C8).
**Legibility-target:** for-author

The deletion rule skips New: `if (!(k in here) && ol[k] != "new")` (`scripts/build-loop.sh:3082`); the probe's `[delete New line] rc=0 ok`.

**Evidence:** `scripts/build-loop.sh:3082`; `timeout 300 bats /tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3r3/probe.bats`, cwd `/workspace/.worktrees/wt-2026-12-29-priority-levels` (each case in its own throwaway repo), exit 1, 2026-12-30T06:52:43Z, output `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3r3/probe.log` (exit 1 is a `cp` into a folder the probe itself had emptied, after the lines used here; the rest was re-run as probe2)

---

## Claim 29: "[Step 9] `--sorted LEVEL:TITLE` for each item the owner placed in session ... LEVEL (1, 2, 3 or dropped) ... [refuses] a priority list sorted by the cycle, or malformed ... `--land-cycle --main M`, with the same ... and `--sorted`"

**Location:** `skills/dev-cycle/SKILL.md:1618,1637,1654`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the option's values and the refusals; does not establish that the list is complete (it leaves out a deleted list, which the header has).
**Legibility-target:** for-author

The option takes `^(1|2|3|dropped):[^[:space:]]` and the bats case shows exit 1 for an empty value, `Zeta`, `4:Zeta`, `new:Zeta` and `1:`.

**Evidence:** `scripts/build-loop.sh:925-940,3069-3105`; `timeout 550 bats test/scripts/priority-levels.bats`, cwd `/workspace/.worktrees/wt-2026-12-29-priority-levels`, exit 0, 2026-12-30T06:51:52Z, output `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3r3/bats.log`

---

## Claim 30: "[Step 10 and the final message] its `10.` line adds `(level 1)`, or reads `held: STEM (level LEVEL)` on a `no`, `awaiting go: STEM` when `unlisted`, `answer not read: STEM (WHY)` on a `skip` ... with a priority list: its line under New, suggested 1 ... level 1 in order ... then the lines under New"

**Location:** `skills/dev-cycle/SKILL.md:1696-1699,1751,1778`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers one outcome for each printed word but `none`, for which the bullet does not apply, and the fix brief's route; does not establish order between a fix brief under 1 and a lower N beyond the text's own "first the fix brief".
**Legibility-target:** for-author

The fix brief gets `its line under New, suggested 1, saying so` (`:1751`) and `once the owner gives the go it takes the next free slot`, which matches step 10's opening `first the fix brief that the newest` (`:1686`) and the list's `prints `go`, the lowest N first` for the rest. Its line is one the gate lets land (New is free).

**Evidence:** `skills/dev-cycle/SKILL.md:1683-1699,1748-1752,1778`

---

## Claim 31: "The cycle can no longer delete the line of an open brief, nor add an existing brief to a line already in the list under level 1. Dispatch takes the last answer on the Applied: line"

**Location:** commit 69220125
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers this message's sentences on deletion, added briefs and dispatch; does not establish its closing notes on the skill's go check beyond Claim 24.
**Legibility-target:** for-author

The first sentence holds outside New only: a line under New that names an open brief was deleted with `ok`, by `ol[k] != "new"` (`scripts/build-loop.sh:3082`). It then reads `unlisted`, which starts nothing without a recorded go, so no held brief starts. The other two sentences hold (Claims 14, 18). The script header words it right ("Outside New").

**Evidence:** `scripts/build-loop.sh:3082`; `timeout 300 bats /tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3r3/probe3.bats`, cwd `/workspace/.worktrees/wt-2026-12-29-priority-levels`, exit 0, 2026-12-30T06:55:06Z, output `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3r3/probe3.log`

---

## Claim 32: "Size: 381 code lines against main"

**Location:** commit 1587a2d6
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the three size lines on this branch; does not establish the review cost they stand for.
**Legibility-target:** for-author

The count by pr-prep step 1a (`docs/` left out) is 349 added and 33 deleted, 382; the sizes in b83da449 (358) and 69220125 (379) are exact (paraphrased — no quote available because these are `git diff --numstat` sums). Nothing turns on it.

**Evidence:** `workflows/pr-prep.md:86-91`; `git diff --shortstat main...HEAD -- . ':!docs'`, cwd `/workspace/.worktrees/wt-2026-12-29-priority-levels`, exit 0, 2026-12-30 about 06:56Z, printed "7 files changed, 349 insertions(+), 33 deletions(-)" (copied to `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3r3/size.log`)

---

## Claim 33: "All but the third fail on this commit ... [and the subjects of ef340c43, 3986319a, 56a2cd27, 2a2d4326, 69b09af0]"

**Location:** commit caabb3e9
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the red run at caabb3e9, and the other messages by reading the diff; does not establish the full suite, which was not run. b83da449's two wide phrases are declined as C15 and are not raised again.
**Legibility-target:** for-author

In an export of caabb3e9 the suite printed `not ok` for cases 1, 2, 4, 5, 6 and 7 and `ok 3` (paraphrased — no quote available because the output is seven result lines).

**Evidence:** `test/scripts/priority-levels.bats` at caabb3e9; `timeout 300 bats test/scripts/priority-levels.bats`, cwd `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3r3/t1`, bats exit not kept (piped to grep), 2026-12-30 about 06:52Z, re-run output `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3r3/red.log`

---

## Claims Requiring Attention

### Incorrect
- None.

### Stale
- None.

### Mostly Accurate
- **Claim 2** (`docs/working/plan-2026-12-29-priority-levels.md:46`): say "every unread line under a heading"; an undated item above the first heading is passed over silently.
- **Claim 10** (`docs/working/research-2026-12-29-priority-levels.md:249`): text for the owner to paste; add "and those from before the list".
- **Claim 22** (`scripts/lib/dev-cycle-read.sh:1131-1141`): add "or the whole line" for a line with no ": ", and the `odd` and `unbalanced` outputs.
- **Claim 26b** (`skills/dev-cycle/SKILL.md:1370`): a brief merged in the same iteration still reads open in the worktree, so `--cycle-diff` refuses the edit until main is merged in; say that the next iteration takes the line out.
- **Claim 31** (commit 69220125): true outside New only; a commit message, so nothing to change on the branch.
- **Claim 32** (commit 1587a2d6): 382 by the workflow's own command; nothing turns on it.

### Unverifiable
- None.

## Goal-Alignment Note

- **Success criterion:** "a report saved to the output path below per the skill's format, and its verdict summary returned in your final message."
- **Answered:** the five claim groups in the brief, against the code and its callers, with the branch's own suite (7 of 7), three probe files in throwaway repos and a recount of the roadmap numbers.
- **Out of scope:** code quality; the full test suite; whether each first-list line describes its roadmap item fairly (titles and counts were checked, not the plain sentences, sizes or levels); how a session follows the skill's prose.
- **Escalate:** none to security-reviewer, performance-reviewer, api-consistency-reviewer or architecture-review.
