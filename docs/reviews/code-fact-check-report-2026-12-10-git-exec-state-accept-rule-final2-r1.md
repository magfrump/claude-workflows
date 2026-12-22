Commit: 35f2a398

# Code Fact-Check Report

**Repository:** claude-workflows (worktree /workspace/.worktrees/wt-2026-12-09-git-exec-state-accept-rule)
**Scope:** `git diff refs/heads/main...HEAD -- . ':!docs/reviews'` at HEAD 35f2a398 (commits c0072034, 3797b4fa, e898d91d, b1ac2e78), with the orchestrator's priority list: scripts/lib/git-exec-state.sh:107-250, scripts/lib/dev-cycle-read.sh:1163-1165 and :1371-1372, skills/dev-cycle/SKILL.md:447 and :1268-1269, docs/working/research-2026-12-07-git-exec-state-c2.md section 8, docs/working/research-2026-12-09-git-exec-state-accept-rule.md, the commit messages of e898d91d and b1ac2e78
**Checked:** 2026-12-10
**Total claims checked:** 36
**Summary:** 28 verified, 4 mostly accurate, 0 stale, 4 incorrect, 0 unverifiable

Execution logs and probe scripts (scratch, not tracked) are in `/tmp/claude-1000/s/290376037073/scratchpad/2026-12-09-git-exec-state-accept-rule/final2/fc1/`: `bats.txt` (start time in `bats-start.txt`), `probe1.txt`/`probe1.out`, `probe2.txt`/`probe2.out`, `probe3.txt`/`probe3.out`, `sizes.out`. Each probe ran under `timeout`, built its repository under `fc1/` (p1.*, p3.*) and never touched /workspace's git dir. awk is mawk (`/usr/bin/mawk`), git 2.39.5, bats 1.8.2. The hallucination-pattern log (`docs/reviews/hallucination-patterns.md`) was read first; the size and count claims here were compared with its "miscounted totals" entries and all reproduce, and no Incorrect verdict below is a fabricated symbol, so nothing is logged.

The one substantive finding is a gap that remains after R1's fix (Claims 1, 15, 27a, 34a). `ges_baseline`'s new Status check greps every L record of the entry, fenced lines included, for a `**Needs:** ... **Status:** ANSWERED` line. `check_answer` (ANSWER_AWK) reads only the first unfenced Needs line. Probe 1 wrote a baseline for an entry whose header still reads `**Status:** OPEN`.

---

## Claim 1: "the entry's Needs line ends `**Status:** ANSWERED` (read here too, because row 17 skips before `check_answer`'s open test: final pass 1, R1)"

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:175`
**Type:** Behavioral / Invariant
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers which line `ges_baseline` reads the Status from, and whether an entry whose header line reads OPEN can reach a written baseline through check_answer's row 17. Does not establish how often a second Needs line occurs in real entries.
**Legibility-target:** for-author

The check is not tied to "the entry's Needs line" (its header). It matches any L record, and GES_ENTRY_AWK emits L records for fenced lines too:

```bash
# scripts/lib/git-exec-state.sh:225-226
grep -qE $'^L\t[0-9]+\t\\*\\*Needs:\\*\\* .*\\*\\*Status:\\*\\* ANSWERED[ \t]*$' <<<"$a" \
  || { ges_refuse "$1 is not marked ANSWERED in the questions files on the default branch"; return; }
```

check_answer's ANSWER_AWK reads only the first unfenced Needs line: `fence($0) { next }` (`scripts/lib/dev-cycle-read.sh:1196`), then `!header && /^\*\*Needs:\*\*/ { header = 1; ...` (`:1200-1201`). GES_ADDED_AWK also rewrites ANSWERED to OPEN on any Needs-shaped line (`k ~ /^\*\*Needs:\*\* .*\*\*Status:\*\* ANSWERED[ \t]*$/`, `scripts/lib/git-exec-state.sh:144`), so flipping a second Needs line adds no line.

Probe 1 used a header reading `**Status:** OPEN` and a fenced example line `**Needs:** you: fyi · **Opened:** 2026-12-01 · **Status:** OPEN`, filed in one commit. In a later commit the fenced line was changed to ANSWERED and `Q-001: seen` was added. Two answers files read `Q-001: [1]` and `Q-001: seen` (row 17). Output, quoted from `probe1.out`:

```
--- check-answer:
skip Q-001: docs/human-author/answers-12-8-26.txt:1 reads keep but docs/human-author/answers-12-9-26.txt:1 reads unrecognized
--- baseline:
baseline written: cda2a24b3c7e014310f233edcee519031a4360bd6faffcc32c4680c85201427b
```

So an entry that is OPEN by the questions grammar was accepted. The precise wording is "some Needs-shaped line in the entry, fenced or not, ends `**Status:** ANSWERED`". The trigger is narrow: it needs a second Needs line in the entry plus a row-17 conflict between answers files.

Command: `timeout 120 bash probe1.txt <fc1>`, cwd `<fc1>` (the scratch dir above), exit 0, 2026-12-10T09:28:37Z.

**Evidence:** `scripts/lib/git-exec-state.sh:144`, `scripts/lib/git-exec-state.sh:224-226`, `scripts/lib/dev-cycle-read.sh:1196-1208`, `/tmp/claude-1000/s/290376037073/scratchpad/2026-12-09-git-exec-state-accept-rule/final2/fc1/probe1.out`

---

## Claim 2: rule 2: "every non-blank added line reads ok ... `seen, but revert it` does not ..., nor `1. **Answer:** [2]`, `#### Answer: [2]`, `**Reply:** [2]`, a bare `No, revert this.`, a table row, or `Q‑001: [2]` ... Added means the multiset difference ... The Needs line's `**Status:** ANSWERED` reads as `OPEN` on both sides ... Fenced lines and the heading line count"

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:176`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers reads_ok's prefixes and suffix, the multiset comparison, the Status normalisation and the inclusion of the heading and fenced lines. Does not establish which Needs line the normalisation applies to: it applies to any Needs-shaped line (see Claim 1).

The multiset comes from `FNR == NR { c[k]++; next }` and `c[k] > 0 { c[k]--; next }` (`scripts/lib/git-exec-state.sh:145-146`). GES_ENTRY_AWK records the heading line (`if (inside) o[++n] = "L\t" NR "\t" $0`, `:132`) and every inside line, fenced or not (`{ o[++n] = "L\t" NR "\t" $0 }`, `:135`). Probe 2 printed `L	1	### Q-001 · x` and the fenced lines `L	3` to `L	5`.

bats test 6 (`test/scripts/git-exec-state.bats:124-162`) declines each listed shape at `questions.md:8`, declines a rewritten Needs line (`:148-149`) and a rewritten heading (`:150-151`), and accepts `[1]`, `Seen`, `keep`, `- q-001: keep` and `  seen  `. In `bats.txt` all 12 tests are `ok`.

Command: `timeout 600 bats test/scripts/git-exec-state.bats`, cwd the worktree, exit 0, started 2026-12-10T09:27:52Z (`bats-start.txt`).

**Evidence:** `scripts/lib/git-exec-state.sh:115-118`, `scripts/lib/git-exec-state.sh:142-150`, `test/scripts/git-exec-state.bats:124-162`, `/tmp/claude-1000/s/290376037073/scratchpad/2026-12-09-git-exec-state-accept-rule/final2/fc1/bats.txt`, `/tmp/claude-1000/s/290376037073/scratchpad/2026-12-09-git-exec-state-accept-rule/final2/fc1/probe2.out`

---

## Claim 3: rule 3: "Every answers-file line on main naming the ID (any case, each run of hyphens and non-ASCII bytes folded to one `-` ...), and every line continuing one (up to a blank line or one starting with a question ID), reads ok. A bare `ID:` line reads nothing, so it declines."

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:177`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers GES_FILE_AWK's naming, continuation and bare-line behaviour on main's answers files. Does not establish anything about text outside the answers files (the A11 residual).

The fold is `gsub(/(-|[\200-\377])+/, "-", l)` (`scripts/lib/git-exec-state.sh:119`). Continuation ends at `pend && (t ~ /^[ \t]*$/ || ges_ids(t) ~ /^Q-[0123456789]+/) { pend = 0 }` (`:156`). The bare `Q-001:` line printed `NO  Q-001:` in probe 2. bats test 7 (`:163-195`) covers lower case, U+2011, a soft hyphen, continuation, fenced lines and `Q-001:\n\n[2]`.

**Evidence:** `scripts/lib/git-exec-state.sh:119-120`, `scripts/lib/git-exec-state.sh:154-159`, `test/scripts/git-exec-state.bats:163-195`, `/tmp/claude-1000/s/290376037073/scratchpad/2026-12-09-git-exec-state-accept-rule/final2/fc1/probe2.out`

---

## Claim 4: rule 4: "The entry's unfenced hash lines (identical copies count once) carry the current hash"

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:178`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the H-record extraction and the dedupe. Does not establish that a hash line has to stand on a line of its own (the match is unanchored).

H records come only from unfenced lines: `!f && match($0, /Git exec state hash: [0-9a-f]+/) { ... if (length(v) == 64) o[++n] = "H\t" v }` (`scripts/lib/git-exec-state.sh:136`). They are deduped by `hs="$(sed -n 's/^H\t//p' <<<"$a" | sort -u)"` (`:236`). In probe 2 the fenced `aaaa…` hash produced no H record and the unfenced `bbbb…` one did.

**Evidence:** `scripts/lib/git-exec-state.sh:136`, `scripts/lib/git-exec-state.sh:236-241`, `/tmp/claude-1000/s/290376037073/scratchpad/2026-12-09-git-exec-state-accept-rule/final2/fc1/probe2.out`

---

## Claim 5: design A: "`git log -G` lists the non-merge commits whose diff adds or removes a `### ID` heading line ...; the newest one that holds the entry while none of its parents does is the filing" (also :191: "A move in one commit (the archive step) is not a filing")

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:186`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers candidate selection, the parent test, the one-commit archive move and a filing that exists only inside a merge. Does not establish behaviour under git's path-limited history simplification when a merge is TREESAME to one parent.

The candidates come from `git log --no-textconv --no-ext-diff --format=%H -G"^### $GES_ID([[:blank:]]|\$)" "$MAIN_SHA" -- docs/working/questions.md docs/working/questions-archive.md` (`scripts/lib/git-exec-state.sh:177`). The parent test is `for p in $ps ""; do [[ -n "$p" ]] || { GES_OUT="$f"; return 0; }; ges_at "$p" || return 1; [[ -z "$GES_OUT" ]] || break; done` (`:182`). bats `:159-161` checks the archive move. Probe 3 added the entry only in a merge commit and printed `refuse baseline: the entry as filed could not be read: no commit on the default branch files Q-001`.

Command: `timeout 120 bash probe3.txt <fc1>`, exit 0, 2026-12-10T09:29:11Z.

**Evidence:** `scripts/lib/git-exec-state.sh:176-185`, `test/scripts/git-exec-state.bats:159-161`, `/tmp/claude-1000/s/290376037073/scratchpad/2026-12-09-git-exec-state-accept-rule/final2/fc1/probe3.out`

---

## Claim 6: "`LABEL_AWK` ... is reverted ... main's `ANSWER_AWK` stays as it was. `GES_SEEN_OPT`, `GES_SEEN_AWK` and `ges_objection` are gone"

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:197`
**Type:** Staleness
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the presence of the named symbols in scripts/ and test/, and the branch's diff of dev-cycle-read.sh. Does not establish anything about docs/reviews/.

`grep -rn 'GES_SEEN\|ges_objection\|LABEL_AWK' scripts test` finds no hit (paraphrased — no quote available because the claim is about the absence of code). The branch's diff of `scripts/lib/dev-cycle-read.sh` against main touches only comments and the `GATE_CODE=` line (paraphrased — no quote available because the claim covers a whole diff; the `git diff refs/heads/main...HEAD -- scripts/lib/dev-cycle-read.sh` output shows three hunks: :1056-1064, :1160-1165 and :1368-1372).

**Evidence:** `scripts/lib/dev-cycle-read.sh:1064`, `scripts/lib/dev-cycle-read.sh:1163-1165`, `scripts/lib/dev-cycle-read.sh:1371-1372`

---

## Claim 7: "Status line: normalised on both sides, so an entry filed already ANSWERED reports 'no line added' ... An odd questions file at the filing commit (... the entry's heading quoted in a fence) refuses ... A CRLF file is read, its line-end CRs dropped"

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:198-199`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the filed-already-ANSWERED decline, the quoted refusal at a filing commit and the CR strip. Does not establish a CRLF file end to end (not executed; static only: `{ sub(/\r$/, "") }` at `scripts/lib/git-exec-state.sh:129`).

bats `:141-144` prints `declined: no line added`, and `:152-158` prints `refuse baseline: the entry as filed could not be read: ...(quoted)`. The refusal comes from ges_entry's `[[ "$GES_OUT" != odd\ * && ... != quoted ]] || { GES_WHY=...; return 1; }` (`scripts/lib/git-exec-state.sh:167`).

**Evidence:** `scripts/lib/git-exec-state.sh:129`, `scripts/lib/git-exec-state.sh:144`, `scripts/lib/git-exec-state.sh:167`, `test/scripts/git-exec-state.bats:141-158`

---

## Claim 8: residuals: "A filed line removed from the entry adds nothing" and "An ID that differs only in its digits' script ..., or is written without its hyphen ... or with a leading zero, is not read in answers files (`check_answer` does not read them either)"

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:204-206`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers GES_ADDED_AWK's handling of a deletion and the ID matching in ges_names and ANSWERS_FILE_AWK. Does not establish other spellings of an ID.

A deletion leaves `c[k]` unconsumed, and GES_ADDED_AWK prints only for current-side lines (`scripts/lib/git-exec-state.sh:146-148`). ges_names compares the whole match: `if (substr(s, RSTART, RLENGTH) == id) return 1` (`:120`). Probe 2 printed `0 Q-0011` and `0 Q 001`. ANSWERS_FILE_AWK matches `^Q-[0123456789]+:` and keys the row on the literal ID (`scripts/lib/dev-cycle-read.sh:1250-1251`), and check_answer compares `[[ "$id" == "$a" ]]` (`:1467`).

**Evidence:** `scripts/lib/git-exec-state.sh:119-120`, `scripts/lib/git-exec-state.sh:142-150`, `scripts/lib/dev-cycle-read.sh:1250-1251`, `scripts/lib/dev-cycle-read.sh:1467`, `/tmp/claude-1000/s/290376037073/scratchpad/2026-12-09-git-exec-state-accept-rule/final2/fc1/probe2.out`

---

## Claim 9: "Rider (brief criterion 9): added, two lines in step 9 of `skills/dev-cycle/SKILL.md`"

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:211`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the line count and the step. Does not establish the rider's content (Claim 32).

The diff replaces `all day):` with two lines, `all day). So a day's file holds iterations past UTC midnight ...` and `local date and the branch name UTC: ...` (`skills/dev-cycle/SKILL.md:1268-1269`), inside `### 9. Record and land` (`:1116`). The next heading is `### 10. Dispatch` at `:1378`.

**Evidence:** `skills/dev-cycle/SKILL.md:1116`, `skills/dev-cycle/SKILL.md:1268-1269`, `skills/dev-cycle/SKILL.md:1378`

---

## Claim 10: "697 code lines against main at 3797b4fa (`git diff --numstat refs/heads/main -- . ':!docs'`) ...; 699 at 82c52102"

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:215`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers added plus deleted lines from `--numstat` against each commit's merge base with main. Does not establish the 699 against today's main: 82c52102 against today's refs/heads/main sums to 2741, because main has moved on.

`sizes.out` shows `3797b4fa base=4d7dacc079a0 / add 636 del 61 sum 697` and `82c52102 base=e9e38cceef51 / add 629 del 70 sum 699`.

Command: a loop of `git diff --numstat $(git merge-base refs/heads/main C) C -- . ':!docs'`, cwd the worktree, exit 0, 2026-12-10T09:30:36Z.

**Evidence:** `/tmp/claude-1000/s/290376037073/scratchpad/2026-12-09-git-exec-state-accept-rule/final2/fc1/sizes.out`

---

## Claim 11: "Failure-pattern grep: ... matched 33 lines; FP-033 (a substring denylist misses its subject) and FP-197 (an answers-file parser passed over lines it did not model)"

**Location:** `docs/working/research-2026-12-09-git-exec-state-accept-rule.md:7`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the count and the two entries' existence and gist. Does not establish that the other 31 matches are out of class.

The grep prints 33 (`sizes.out`, `fp-grep:` block, exit 0). `docs/failure-patterns.md:175` reads `- **FP-033** 2026-07-21 symptom:substring-denylist-misses-pathlib-pickle-getattr`, and `:339` reads `- **FP-197** 2026-11-26 symptom:answers-file-parser-passed-over-any-line...`.

**Evidence:** `docs/failure-patterns.md:175`, `docs/failure-patterns.md:339`, `/tmp/claude-1000/s/290376037073/scratchpad/2026-12-09-git-exec-state-accept-rule/final2/fc1/sizes.out`

---

## Claim 12: "This dispatch changes neither `devcontainer-config/install.sh` nor `cc-exit-scan.sh` beyond the copy from 82c52102 (commit c0072034, both trailers)"

**Location:** `docs/working/research-2026-12-09-git-exec-state-accept-rule.md:15`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the two files across c0072034..HEAD, their equality with 82c52102 and c0072034's trailers. Does not establish anything about cc-first-open.sh, which differs only because main changed it.

`git diff --stat c0072034 HEAD -- devcontainer-config` is empty. `git diff --stat c0072034 82c52102 -- devcontainer-config` lists only `devcontainer-config/cc-first-open.sh` (paraphrased — no quote available because the claim is about diff listings, not file text). c0072034's message carries `Live-verified: no — ...` and `Host-tool-tested: no — ...`.

**Evidence:** `devcontainer-config/cc-exit-scan.sh`, `devcontainer-config/install.sh`

---

## Claim 13: pre-mortem: "(tested: the twelve in-entry A19 shapes, a table row, `seen, but revert it`)", "(tested)" for another route, "tested with the Needs line's route word", "tested: a heading quoted in a fence at the filing commit", "a re-filing with an answer already in it adds nothing and declines (tested)", answers files "fenced or not (tested); a fault in that read refuses"

**Location:** `docs/working/research-2026-12-09-git-exec-state-accept-rule.md:17-21`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers that each named case is in the bats file and passes. Does not establish the "whatever its exit status" fault path, which is tested only through the unclosed-fence refusal.

The A19 rubric row (`docs/reviews/code-review-rubric-2026-12-09-feat-git-exec-state-c2.md:36`) names twelve in-entry shapes, and all twelve are in `test/scripts/git-exec-state.bats:127-130`. The table row is one of the twelve, so "a table row" double-counts. The other route is at `:145-147`, the route word at `:148`, the quoted heading at `:152-158`, the re-filing at `:141-144`, the fenced file line at `:178` and the fault at `:192-194`. All pass (`bats.txt`).

**Evidence:** `test/scripts/git-exec-state.bats:124-195`, `/tmp/claude-1000/s/290376037073/scratchpad/2026-12-09-git-exec-state-accept-rule/final2/fc1/bats.txt`

---

## Claim 14: "lib/git-exec-state.sh's GES_ENTRY_AWK copies the heading rule, entry end and the "quoted" refusal"

**Location:** `scripts/lib/dev-cycle-read.sh:1163-1164`
**Type:** Architectural
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the heading test, the entry-end test and the quoted test in both programs. Does not establish the dup handling, which is equivalent in effect.

The heading and the entry end match: ANSWER_AWK's `return h == id || index(h, id " ") == 1 || index(h, id "\t") == 1` (`scripts/lib/dev-cycle-read.sh:1192`) and `/^(#|##|###) / { inside = 0; next }` (`:1198`), against GES's `inside = (h == id || index(h, id " ") == 1 || index(h, id "\t") == 1)` (`scripts/lib/git-exec-state.sh:132`) and `!f && /^(#|##) /` (`:133`). The quoted refusal is a superset, not a copy. ANSWER_AWK has `infence && /^### Q-[0123456789]+ /` (`dev-cycle-read.sh:1195`), and GES adds `|| ((h = substr($0, 5)) == id && substr($0, 1, 4) == "### ")` (`git-exec-state.sh:130`). In probe 2, a fenced bare `### Q-001` gave `unrecognized` from ANSWER_AWK and `quoted` from GES_ENTRY_AWK. The precise version is "copies ... the quoted refusal, plus ID's bare heading in a fence". The extra case only refuses more.

**Evidence:** `scripts/lib/dev-cycle-read.sh:1189-1198`, `scripts/lib/git-exec-state.sh:130-133`, `/tmp/claude-1000/s/290376037073/scratchpad/2026-12-09-git-exec-state-accept-rule/final2/fc1/probe2.out`

---

## Claim 15: "its GES_ADDED_AWK and ges_baseline read the Status only at the Needs line's end (narrower, so they refuse or decline more)"

**Location:** `scripts/lib/dev-cycle-read.sh:1164-1165`
**Type:** Invariant
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers whether the GES Status reads are only narrower than ANSWER_AWK's. Does not establish the real-world frequency of the broader case.

On one axis they are narrower: the field must be last on its line, where ANSWER_AWK takes any ` · `-separated field (`scripts/lib/dev-cycle-read.sh:1201-1207`). On another they are broader. They read every Needs-shaped L record, fenced or not and not only the first (`scripts/lib/git-exec-state.sh:144`, `:225`), and they do not require ` · ` separation (`.*\*\*Status:\*\*`). ANSWER_AWK reads only the first unfenced Needs line. So they can also accept more. Probe 1 wrote a baseline for an entry whose header reads OPEN (Claim 1). The precise version is that they read any Needs-shaped line in the entry, fenced included, whose end is `**Status:** ANSWERED`, which can disagree with ANSWER_AWK in either direction.

**Evidence:** `scripts/lib/dev-cycle-read.sh:1196-1208`, `scripts/lib/git-exec-state.sh:144`, `scripts/lib/git-exec-state.sh:224-226`, `/tmp/claude-1000/s/290376037073/scratchpad/2026-12-09-git-exec-state-accept-rule/final2/fc1/probe1.out`

---

## Claim 16: "lib/git-exec-state.sh's ges_baseline matches rows 17 to 19 by their wording (a reworded row refuses there; git-exec-state.bats holds rows 17 and 19)"

**Location:** `scripts/lib/dev-cycle-read.sh:1371-1372`
**Type:** Architectural / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the two case patterns against rows 17, 18 and 19's echo strings, the fallthrough to refuse, and the tests. Does not establish a test for row 18.

Row 17 echoes `"skip $a: $src reads $fr but $p:$l reads $res"` (`scripts/lib/dev-cycle-read.sh:1478`), matched by `"skip $1: docs/human-author/answers-"*" reads "*" but docs/human-author/answers-"*" reads "*` (`scripts/lib/git-exec-state.sh:214`). Rows 18 and 19 (`dev-cycle-read.sh:1481`, `:1485`) start `skip $a: its entry in $where reads $hit but <answers path>` and are matched by `git-exec-state.sh:213`. Any other skip falls to `*) ... ges_refuse` (`:215`). bats `:186-188` holds row 17. Row 19 is reached by `obj 'Q-001: [2]' 1` (`:170`): the entry reads unrecognized, the file reads drop, and the result is declined, not refused.

**Evidence:** `scripts/lib/dev-cycle-read.sh:1478-1485`, `scripts/lib/git-exec-state.sh:210-216`, `test/scripts/git-exec-state.bats:170`, `test/scripts/git-exec-state.bats:186-188`

---

## Claim 17: "0 when a plain cycle record (rawfile: the reader lib) holds a hash line."

**Location:** `scripts/lib/git-exec-state.sh:107`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers ges_recorded's loop. Does not establish rawfile's own checks beyond its definition.

`for f in docs/working/cycles/cycle-*.md; do rawfile "$f" && grep -qE "$GES_HASHLINE [0-9a-f]{64}([^0-9a-f]|\$)" -- "$f" && return 0; done; return 1` (`scripts/lib/git-exec-state.sh:108`). rawfile is defined at `scripts/lib/dev-cycle-read.sh:162`.

**Evidence:** `scripts/lib/git-exec-state.sh:108`, `scripts/lib/dev-cycle-read.sh:162`

---

## Claim 18: "a line reads ok (reads_ok) when, after blanks, an optional "- " and an optional "ID:" (any case), and without a trailing "(from docs/human-author/answers-...:N)" ..., all that is left is seen, [1] or keep (any case)"

**Location:** `scripts/lib/git-exec-state.sh:109-112`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers reads_ok on the probed inputs. Does not establish blanks between `- ` and `ID:`: `-  Q-001: seen` (two spaces) does not read ok, which is consistent with "after blanks, an optional '- '" read strictly.

Probe 2 printed `ok` for `seen`, `- Q-001: seen`, `  - q-001: KEEP`, `Q-001: [1] (from docs/human-author/answers-x.txt:3)` and `seen (from docs/human-author/answers-x:12)`. It printed `NO` for `Q-001: seen.`, `-  Q-001: seen`, `Q-001:` and `Q-001: [1] (from docs/other:3)`. The code is `sub(/^[ \t]*(- )?/, "", l); if (toupper(substr(l, 1, length(id) + 1)) == id ":") ...` (`scripts/lib/git-exec-state.sh:116`), then `sub(/[ \t]*\(from docs\/human-author\/answers-[^)]*:[0123456789]+\)[ \t]*$/, "", l)` (`:117`).

Command: `timeout 60 bash probe2.txt <fc1>`, exit 0, 2026-12-10T09:28:55Z.

**Evidence:** `scripts/lib/git-exec-state.sh:115-118`, `/tmp/claude-1000/s/290376037073/scratchpad/2026-12-09-git-exec-state-accept-rule/final2/fc1/probe2.out`

---

## Claim 19: "ges_names: the line names ID, in any case, each run of hyphens and non-ASCII bytes (a Unicode hyphen, a soft hyphen) read as one "-"."

**Location:** `scripts/lib/git-exec-state.sh:112-113`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the fold and the whole-number match. Does not establish word boundaries: `XQ-001y` names the ID.

Probe 2 printed `1` for `Q-001`, `q—001 note` and `Q\xc2\xad001`, `0` for `Q-0011` and `Q 001`, and `1` for `XQ-001y`. The code is `l = toupper(l); gsub(/(-|[\200-\377])+/, "-", l)` (`scripts/lib/git-exec-state.sh:119`).

**Evidence:** `scripts/lib/git-exec-state.sh:119-120`, `/tmp/claude-1000/s/290376037073/scratchpad/2026-12-09-git-exec-state-accept-rule/final2/fc1/probe2.out`

---

## Claim 20: "Entry ID's body (after FENCE_AWK ...): "L<TAB>NR<TAB>LINE" per line, the heading and fenced ones too, and "H<TAB>HASH" per unfenced hash line, after an "E" line; else "odd ...", "unbalanced N" (the whole file is refused, entry or not), ... or "dup" (two entries); nothing when FILE holds no entry ID."

**Location:** `scripts/lib/git-exec-state.sh:122-126`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the output contract of GES_ENTRY_AWK's END block and its records. Does not establish the "quoted" parenthetical (Claim 21).

The END block is `if (odd) print "odd " ...; else if (infence) print "unbalanced " fline; else if (quoted) print "quoted"; else if (heads > 1) print "dup"; else if (heads) { print "E"; for (...) print o[i] }` (`scripts/lib/git-exec-state.sh:137`). Probe 2 printed `E`, then L records for the heading and fenced lines, then one H record for the unfenced hash only.

**Evidence:** `scripts/lib/git-exec-state.sh:128-137`, `/tmp/claude-1000/s/290376037073/scratchpad/2026-12-09-git-exec-state-accept-rule/final2/fc1/probe2.out`

---

## Claim 21: ""quoted" (ANSWER_AWK's rule: a question heading inside a fence, or ID's bare heading there)"

**Location:** `scripts/lib/git-exec-state.sh:124-125`
**Type:** Architectural
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers what GES_ENTRY_AWK refuses as quoted and what ANSWER_AWK refuses. Does not establish anything about other readers' copies.

GES refuses both shapes (`scripts/lib/git-exec-state.sh:130`). ANSWER_AWK refuses only the first, `infence && /^### Q-[0123456789]+ /` (`scripts/lib/dev-cycle-read.sh:1195`). In probe 2, a fenced bare `### Q-001` gave `unrecognized` from ANSWER_AWK and `quoted` from GES. The precise wording is "ANSWER_AWK's rule (a question heading inside a fence), plus ID's bare heading there".

**Evidence:** `scripts/lib/git-exec-state.sh:130`, `scripts/lib/dev-cycle-read.sh:1195`, `/tmp/claude-1000/s/290376037073/scratchpad/2026-12-09-git-exec-state-accept-rule/final2/fc1/probe2.out`

---

## Claim 22: "Over the filed entry's L records, then the current one's: "ok" when a non-blank line was added (beyond the filed copies of it) and every such line reads ok; the first that does not, as its line number; nothing when none was added. A Needs line's Status ANSWERED reads as OPEN on both sides, so marking the entry answered adds no line."

**Location:** `scripts/lib/git-exec-state.sh:138-140`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers GES_ADDED_AWK's comparison and output. Does not establish which Needs line is the entry's header: the normalisation applies to any Needs-shaped line, so flipping a fenced or second one also adds no line (see Claim 1).

The program is `FNR == NR { c[k]++; next }` / `c[k] > 0 { c[k]--; next }` / `t ~ /^[ \t]*$/ { next }` / `!reads_ok(t) { print $2; bad = 1; exit }` / `END { if (!bad && ok) print "ok" }` (`scripts/lib/git-exec-state.sh:145-150`). The bats line-number declines are at `:132`, `:147`, `:149` and `:151`.

**Evidence:** `scripts/lib/git-exec-state.sh:142-150`, `test/scripts/git-exec-state.bats:124-162`

---

## Claim 23: "One answers file: the first line that names ID (ges_names), or continues one (the next lines up to a blank one or one starting with a question ID), and does not read ok, as its line number; fenced lines too. Nothing when there is none."

**Location:** `scripts/lib/git-exec-state.sh:151-152`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the flagged-line output. Does not establish the "odd"/"unbalanced" outputs (`:159`), which main_file turns into a failure (`scripts/lib/dev-cycle-read.sh:613-616`) and which the comment does not mention.

The code is `ges_names($0) { pend = 1 }` / `pend && !bad && !reads_ok($0) { bad = NR }` (`scripts/lib/git-exec-state.sh:157-158`). `fence($0)` is called but never skips a line (`:155`). bats `:177-181` covers continuation and its end.

**Evidence:** `scripts/lib/git-exec-state.sh:154-159`, `scripts/lib/dev-cycle-read.sh:602-617`, `test/scripts/git-exec-state.bats:177-181`

---

## Claim 24: ges_entry "(none for an absent file); 1 with GES_WHY when it cannot be read" and ges_at "empty when neither holds it"

**Location:** `scripts/lib/git-exec-state.sh:160-161`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers both functions in full. Does not establish git's own failure modes.

ges_entry has `[[ -n "$m" ]] || return 0` for an absent path (`scripts/lib/git-exec-state.sh:164`) and returns 1 with GES_WHY on a list, mode, read or odd/unbalanced/dup/quoted failure (`:163`, `:165-167`). ges_at returns 0 on the first file holding the entry and falls through with GES_OUT empty (`:170-171`).

**Evidence:** `scripts/lib/git-exec-state.sh:160-171`

---

## Claim 25: ges_filed: "Merges are not listed: an entry that only a merge's own conflict resolution added is not found, so this refuses, or counts from an older filing of the ID. 1 with GES_WHY when no commit files it or a read fails. So an entry re-filed, or moved in two commits, counts from its newest filing."

**Location:** `scripts/lib/git-exec-state.sh:172-175`
**Type:** Behavioral / Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the merge-only refusal (executed), the read-fault returns and the newest-first order. Does not establish the "older filing" branch by execution.

Probe 3 put the entry only in a merge commit and printed `refuse baseline: the entry as filed could not be read: no commit on the default branch files Q-001`. The failure paths are `|| return 1` on ges_at and rev-parse (`scripts/lib/git-exec-state.sh:180-182`) and `GES_WHY="no commit on the default branch files $GES_ID"; return 1` (`:184`).

**Evidence:** `scripts/lib/git-exec-state.sh:176-185`, `/tmp/claude-1000/s/290376037073/scratchpad/2026-12-09-git-exec-state-accept-rule/final2/fc1/probe3.out`

---

## Claim 26: "ges_files ID: the first answers-file line on main GES_FILE_AWK flags, as "PATH:LINE", or "none" (exit 0); any other exit is a fault (2 printing why; a death in the subshell too). Every answers file, no Opened: window"

**Location:** `scripts/lib/git-exec-state.sh:186-187`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers ges_files and its caller's handling. Does not establish a death path by execution.

Each fault does `echo ...; return 2` (`scripts/lib/git-exec-state.sh:189-191`, `:194`), and the success paths are `printf '%s:%s\n' "$p" "$FILE_OUT"; return 0` and `echo none` (`:195`, `:197`). The caller refuses on anything but exit 0 with output: `[[ "$rc" -eq 0 && -n "$l" ]] || { ges_refuse ...` (`:233-234`). No date filter is applied in the loop (`:192-196`).

**Evidence:** `scripts/lib/git-exec-state.sh:188-198`, `scripts/lib/git-exec-state.sh:233-235`

---

## Claim 27a: "write the baseline only when entry ID is ANSWERED on main's commit" (with :224's "the Status is read here too (end of the Needs line)")

**Location:** `scripts/lib/git-exec-state.sh:199`
**Type:** Invariant
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the ANSWERED precondition as the questions grammar defines it (the header, the first unfenced Needs line). Does not establish other preconditions (Claim 27b).

This is the same finding as Claim 1. The Status grep at `:225` matches any L record, fenced included. With check_answer's row 17, probe 1 wrote `baseline written: cda2a24b…` for an entry whose header line reads `**Status:** OPEN`. The `--git-exec-baseline` usage line in `scripts/dev-cycle.sh` ("once Q-NNN is ANSWERED seen, [1] or keep") carries the same precondition.

**Evidence:** `scripts/lib/git-exec-state.sh:199-204`, `scripts/lib/git-exec-state.sh:224-226`, `/tmp/claude-1000/s/290376037073/scratchpad/2026-12-09-git-exec-state-accept-rule/final2/fc1/probe1.out`

---

## Claim 27b: ges_baseline's other preconditions: "check_answer refuses a malformed or duplicated entry, or an unreadable answers file in its window ... a line was added ... every added line reads seen, [1] or keep ..., so does every answers-file line naming ID ..., and its hash lines (identical copies count once) carry the current hash. check_answer's conflict rows (17 to 19 ...) go on to that reading. One line, exit 0: written, changed again, declined (revert or explain), or refuse"

**Location:** `scripts/lib/git-exec-state.sh:199-204`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the sequence of gates in ges_baseline and the one-line output. Does not establish the Status precondition (Claim 27a).

The gates run in order: the case on check_answer (`scripts/lib/git-exec-state.sh:210-216`), the entry read (`:217-223`), ges_filed and GES_ADDED_AWK (`:227-232`), ges_files (`:233-235`), the hash (`:236-241`), then the write (`:242-244`). Every exit path is a single `echo`, `ges_refuse` or `ges_decline`. All bats baseline cases pass.

**Evidence:** `scripts/lib/git-exec-state.sh:205-245`, `/tmp/claude-1000/s/290376037073/scratchpad/2026-12-09-git-exec-state-accept-rule/final2/fc1/bats.txt`

---

## Claim 28: "check_answer's conflict rows skip before its open test"

**Location:** `scripts/lib/git-exec-state.sh:224`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers which of rows 17 to 19 can skip for an entry whose header is open. Does not establish the Status read itself (Claim 27a).

Only row 17 can skip an open entry. Row 18 requires `[[ "$hit" =~ ^(keep|drop|done)$ ...` (`scripts/lib/dev-cycle-read.sh:1480`), and row 19 requires `"$hit" != open` (`:1485`). Row 17 checks no H: `elif [[ "$res" != "$fr" ]]; then echo "skip $a: $src reads $fr but $p:$l reads $res"` (`:1478`), and it fires before the open result `echo "$fr $a from $src"` (`:1491`). The research doc's own wording ("row 17 skips") is the precise one.

**Evidence:** `scripts/lib/dev-cycle-read.sh:1465-1491`, `scripts/lib/git-exec-state.sh:224`

---

## Claim 29: "ges_run FUNCTION ARG: ... both return 0, so non-zero is a death (set -u): NOT checked."

**Location:** `scripts/lib/git-exec-state.sh:246`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers ges_section's and ges_baseline's return paths. Does not establish signals during the run.

Every return in ges_baseline follows an `echo` or a `ges_refuse`/`ges_decline` (both `echo`), as in `{ ges_refuse "$GES_WHY"; return; }` (`scripts/lib/git-exec-state.sh:219`). ges_section ends `echo; echo "$GES_HASHLINE $h"` (`:105`). ges_run prints `"$w the check stopped before it finished (exit $rc)"` on a non-zero status (`:249`).

**Evidence:** `scripts/lib/git-exec-state.sh:81-106`, `scripts/lib/git-exec-state.sh:207-249`

---

## Claim 30: 7c: "on 'changed' or 'no baseline' ... run `dev-cycle.sh --git-exec-baseline Q-NNN` ... (one answer line, exit 0) ... with the hash line on its own line outside any fence (the baseline mode reads no fenced hash line) ... The baseline mode accepts only when every non-blank line added ... reads `seen`, `[1]` or `keep` (optionally after `- ` and `Q-NNN:`, or before the `(from PATH:LINE)` of a file answer's close), and so does every answers-file line naming the ID or continuing one"

**Location:** `skills/dev-cycle/SKILL.md:446-447`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the outputs it names, the fenced-hash rule and the accept-rule summary. Does not establish the ANSWERED precondition (Claim 27a), and `(from PATH:LINE)` is accepted only for PATH under `docs/human-author/answers-` (always true for a file answer's close).

ges_section prints `changed: ...` and `no baseline: the first run ...` (`scripts/lib/git-exec-state.sh:86`, `:89`, `:100`). The fenced hash produces no H record (probe 2). The accept rule matches Claims 18, 22 and 23.

**Evidence:** `scripts/lib/git-exec-state.sh:86-100`, `scripts/lib/git-exec-state.sh:136`, `/tmp/claude-1000/s/290376037073/scratchpad/2026-12-09-git-exec-state-accept-rule/final2/fc1/probe2.out`

---

## Claim 31: "When `--check-answer` reads the open entry from an answers file (`keep Q-NNN from PATH:LINE`), close it as step 7 closes a file answer and land it with `--file-answered`; a file's `seen` reads `unrecognized` and stays open"

**Location:** `skills/dev-cycle/SKILL.md:447`
**Type:** Behavioral / Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers check_answer's output form, step 7's close shape against reads_ok, `--file-answered`'s accepted change and the seen reading. Does not establish acceptance for every file line that check_answer reads as keep: `Q-NNN: 1` or `Q-NNN: keep.` reads keep, so step 7 closes the entry, but ges_files then declines it, because reads_ok wants exactly seen, [1] or keep (consistent with the sentence before it).

check_answer prints `echo "$fr $a from $src"` (`scripts/lib/dev-cycle-read.sh:1491`). Step 7's close is `Q-NNN: [N] (from PATH:LINE)` under the Needs line with Status OPEN to ANSWERED (`skills/dev-cycle/SKILL.md:1009-1011`). That matches the one change `--file-answered` accepts, `its one Status OPEN to ANSWERED and one added line "$i: [N] (from PATH:LINE)"` (`scripts/build-loop.sh:3120`), and it reads ok. bats `:182-184` closes it and prints `baseline written`. `seen` is not in OPTION_AWK's words (`dev-cycle-read.sh:1177`), so it reads `unrecognized`.

**Evidence:** `scripts/lib/dev-cycle-read.sh:1171-1186`, `scripts/lib/dev-cycle-read.sh:1491`, `scripts/build-loop.sh:3119-3121`, `skills/dev-cycle/SKILL.md:1004-1013`, `test/scripts/git-exec-state.bats:182-184`

---

## Claim 32: "So a day's file holds iterations past UTC midnight (before it, east of UTC), because the file takes the local date and the branch name UTC"

**Location:** `skills/dev-cycle/SKILL.md:1268-1269`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the two date sources. Does not establish DEV_CYCLE_TODAY overrides.

The record date is `(`date +%F`, local time; the branch name's DATE-HHMM is UTC)` (`skills/dev-cycle/SKILL.md:1263`). The branch is `wt-dev-cycle-DATE-HHMM` `(UTC time; ...)` (`:417`). The digest uses `TODAY="${DEV_CYCLE_TODAY:-$(date +%F)}"` (`scripts/dev-cycle.sh:165`). West of UTC, after UTC midnight, the local file is a day behind the branch date. East of UTC, before UTC midnight, it is a day ahead.

**Evidence:** `skills/dev-cycle/SKILL.md:417`, `skills/dev-cycle/SKILL.md:1263-1269`, `scripts/dev-cycle.sh:165`

---

## Claim 33: commit e898d91d: "A1: ges_files prints "none" when no line objects; any other result or exit status ... refuses", "A2: ... reads ok", "A7: the entry reader refuses the entry's heading quoted in a fence", "Filing commits: git log -G on the heading line, not -S", "Size: 723 code lines against main"

**Location:** `e898d91d` (commit message)
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the bullets against HEAD's code and the size at e898d91d. Does not establish the bullets against e898d91d's own tree, beyond the size.

`-G` is at `scripts/lib/git-exec-state.sh:177`, and A1's refusal is at `:233-235`. `sizes.out` shows `e898d91d base=4d7dacc079a0 / add 662 del 61 sum 723`.

**Evidence:** `scripts/lib/git-exec-state.sh:177`, `scripts/lib/git-exec-state.sh:233-235`, `/tmp/claude-1000/s/290376037073/scratchpad/2026-12-09-git-exec-state-accept-rule/final2/fc1/sizes.out`

---

## Claim 34a: commit b1ac2e78: "R1: ges_baseline reads the entry's Status itself (ANSWERED at the end of its Needs line), so check_answer's row 17, which skips before its open test, no longer lets an OPEN entry through; tested."

**Location:** `b1ac2e78` (commit message)
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the "no longer lets an OPEN entry through" conclusion. The tested shape (one Needs line, bats `:189-191`) does refuse; the conclusion fails only when the entry holds a second Needs-shaped line.

Probe 1 still passes an entry whose header reads OPEN through row 17 to `baseline written: …`, because the grep reads any Needs-shaped L record, fenced included (`scripts/lib/git-exec-state.sh:225`). See Claim 1.

**Evidence:** `scripts/lib/git-exec-state.sh:224-226`, `test/scripts/git-exec-state.bats:189-191`, `/tmp/claude-1000/s/290376037073/scratchpad/2026-12-09-git-exec-state-accept-rule/final2/fc1/probe1.out`

---

## Claim 34b: commit b1ac2e78's other bullets: "A10: the entry's heading line is compared", "A12: the quoted refusal is ANSWER_AWK's rule (any question heading in a fence)", A13, A14, "A15: the awk line test is reads_ok", "Size: 733 code lines against main"

**Location:** `b1ac2e78` (commit message)
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each bullet against HEAD and the size. Does not establish the A11 residual's adequacy.

A10 holds (`if (inside) o[++n] = "L\t" NR "\t" $0`, `scripts/lib/git-exec-state.sh:132`), as do A13 (`skills/dev-cycle/SKILL.md:447`), A14 (`git-exec-state.sh:174-175`) and A15 (`function reads_ok(l)`, `:116`). `sizes.out` shows `b1ac2e78 ... sum 733`. A12 is imprecise in the same way as Claims 14 and 21: GES also refuses ID's bare heading in a fence, which ANSWER_AWK does not.

**Evidence:** `scripts/lib/git-exec-state.sh:116`, `scripts/lib/git-exec-state.sh:130-132`, `scripts/lib/git-exec-state.sh:174-175`, `/tmp/claude-1000/s/290376037073/scratchpad/2026-12-09-git-exec-state-accept-rule/final2/fc1/sizes.out`

---

## Claims Requiring Attention

### Incorrect
- **Claim 1** (`docs/working/research-2026-12-07-git-exec-state-c2.md:175`): the Status is read from any Needs-shaped line in the entry, fenced included, not from the entry's Needs line. With row 17, an entry whose header is OPEN got a baseline (probe 1).
- **Claim 15** (`scripts/lib/dev-cycle-read.sh:1164-1165`): "narrower, so they refuse or decline more" is false in one direction. The GES Status reads take any Needs-shaped line, so they can also accept more.
- **Claim 27a** (`scripts/lib/git-exec-state.sh:199`, with `:224`): "only when entry ID is ANSWERED on main's commit" does not hold when a second or fenced Needs line ends ANSWERED and the header is OPEN.
- **Claim 34a** (`b1ac2e78`): R1 is not fully closed. The same probe gets an OPEN-header entry through row 17.

### Stale
- None.

### Mostly Accurate
- **Claim 14** (`scripts/lib/dev-cycle-read.sh:1163-1164`): GES_ENTRY_AWK's quoted refusal is a superset of ANSWER_AWK's (it adds ID's bare heading in a fence), not a copy.
- **Claim 21** (`scripts/lib/git-exec-state.sh:124-125`): the bare-heading case is GES's addition, not part of ANSWER_AWK's rule.
- **Claim 28** (`scripts/lib/git-exec-state.sh:224`): of the conflict rows, only row 17 can skip an open entry (rows 18 and 19 require H answered).
- **Claim 34b** (`b1ac2e78`): A12's "is ANSWER_AWK's rule" has the same superset imprecision.

### Unverifiable
- None.

## Goal-Alignment Note
- Success criterion (restated verbatim): a code-fact-check report saved at the output path below (first line "Commit: 35f2a398"), structured per the skill, every claim tagged with Legibility-target, ending with the Goal-Alignment Note.
- Answered: yes. All five priority groups were checked, 27 claims by execution (bats 12/12, three probes, the size and grep recounts).
- Out of scope: GES_PERL, ges_snapshot and ges_section (lines 1-106) and cc-exit-scan.sh, which were carried over from 82c52102 and lie outside the priority range. Also code quality, per the skill's non-goals.
- Escalate: the R1 residual (Claims 1, 15, 27a, 34a). The Status grep in ges_baseline and the normalisation in GES_ADDED_AWK read any Needs-shaped L record, fenced included, while check_answer reads only the first unfenced Needs line. The trigger is narrow (a second Needs line plus a row-17 conflict), and the orchestrator decides between restricting the read to the first unfenced Needs line and rewording.
- Decisions I made: counted "size" as added plus deleted against each commit's merge base with main, the metric that reproduces 697, 699, 723 and 733; verdicted the R1 residual Incorrect rather than Mostly accurate because each claim states a universal (OPEN entries cannot pass) that execution refutes.
