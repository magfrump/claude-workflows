Commit: 35f2a398

# Code Fact-Check Report

**Repository:** claude-workflows (worktree /workspace/.worktrees/wt-2026-12-09-git-exec-state-accept-rule)
**Scope:** `git diff refs/heads/main...HEAD -- . ':!docs/reviews'` at HEAD 35f2a398, with the orchestrator's priority list: scripts/lib/git-exec-state.sh:108-250, scripts/lib/dev-cycle-read.sh:1163-1165 and :1371-1372, skills/dev-cycle/SKILL.md:446-448 and :1262-1269, docs/working/research-2026-12-07-git-exec-state-c2.md section 8, docs/working/research-2026-12-09-git-exec-state-accept-rule.md, and the commit messages of e898d91d and b1ac2e78
**Checked:** 2026-12-10
**Total claims checked:** 33
**Summary:** 24 verified, 4 mostly accurate, 0 stale, 5 incorrect, 0 unverifiable

Execution logs (scratch, not tracked) are in `/tmp/claude-1000/s/290376037073/scratchpad/2026-12-09-git-exec-state-accept-rule/final2/fc3/`:
- `ges-bats.out`: the branch's `test/scripts/git-exec-state.bats`, 12/12 ok, exit 0, run at 2026-12-10T09:29:36Z.
- `probe.bats` / `probe.out`: probes P1 to P3, exit 0, 09:27:32Z.
- `probe2.bats` / `probe2.out`: probe P4, exit 0, 09:28:48Z.
- `size.txt` and `fpgrep.txt`: the size and grep recounts.

All of them ran from the worktree, or from bats temp repos, under `timeout`. The probes reuse the branch test's `setup()`, with `DC` pointed at the worktree's `scripts/dev-cycle.sh`. None touched /workspace's git dir, and no probe process is left running. awk is mawk, git 2.39.5. I read `docs/reviews/hallucination-patterns.md` first. None of its entries matches a claim here, and none of the Incorrect verdicts below is a fabricated symbol, so nothing is logged.

Five of the Incorrect verdicts share one root (Claims 1, 12, 20a, 21b and 30). `ges_baseline`'s new Status check (b1ac2e78, R1) greps every `L` record of the entry, fenced lines and non-first lines included. It does not read the entry's Needs header line that check_answer reads. Probe P1 got a baseline written for an entry whose header reads `**Status:** OPEN`.

---

## Claim 1: "the entry's Needs line ends `**Status:** ANSWERED` (read here too, because row 17 skips before `check_answer`'s open test: final pass 1, R1)"

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:177`
**Type:** Behavioral / Invariant
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers which line the Status check reads when check_answer passes through on row 17. It does not establish that an honest cycle would file an entry holding a second Needs-shaped line ending ANSWERED; such a shape is contrived.
**Legibility-target:** for-author

The check is a grep over every `L` record of the entry, not over its Needs line:

```bash
# scripts/lib/git-exec-state.sh:225-226
  grep -qE $'^L\t[0-9]+\t\\*\\*Needs:\\*\\* .*\\*\\*Status:\\*\\* ANSWERED[ \t]*$' <<<"$a" \
    || { ges_refuse "$1 is not marked ANSWERED in the questions files on the default branch"; return; }
```

GES_ENTRY_AWK emits an `L` record for fenced lines too: `{ o[++n] = "L\t" NR "\t" $0 }` (`scripts/lib/git-exec-state.sh:135`, with no `!f` guard). check_answer's header, by contrast, is the first unfenced `**Needs:**` line: `!header && /^\*\*Needs:\*\*/ { header = 1; ...` (`scripts/lib/dev-cycle-read.sh:1200`, reached only after `fence($0) { next }`).

Probe P1 filed an entry whose header reads `**Status:** OPEN` and which also holds a fenced copy of the line ending `ANSWERED`. It added `Q-001: seen` and wrote two answers files that disagree (`[1]` and `seen`), which makes row 17 fire. Output from `probe.out`:

```
CA: skip Q-001: docs/human-author/answers-12-8-26.txt:1 reads keep but docs/human-author/answers-12-9-26.txt:1 reads unrecognized
BM: baseline written: fc0892c4...
```

An OPEN entry got a baseline. The precise version: "some line of the entry, fenced or not, that starts `**Needs:**` and ends `**Status:** ANSWERED`".

**Evidence:** `scripts/lib/git-exec-state.sh:130-137`, `scripts/lib/git-exec-state.sh:224-226`, `scripts/lib/dev-cycle-read.sh:1194-1212`, `fc3/probe.bats` (P1), `fc3/probe.out`

---

## Claim 2: rule 2: "every non-blank added line reads ok … Added means the multiset difference … a duplicated or rewritten filed line is added. The Needs line's `**Status:** ANSWERED` reads as `OPEN` on both sides … Fenced lines and the heading line count"

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:178`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers GES_ADDED_AWK's multiset comparison, its blank skip, its Status normalisation and the heading and fenced records. It does not establish that the normalisation is limited to the header line: any `**Needs:**`-shaped line ending ANSWERED is normalised.
**Legibility-target:** for-orchestrator-synthesis

The multiset step is `FNR == NR { c[k]++; next }` then `c[k] > 0 { c[k]--; next }`. Blank lines are skipped with `t ~ /^[ \t]*$/ { next }`, and the normalisation is `sub(/ANSWERED[ \t]*$/, "OPEN", k)` (`scripts/lib/git-exec-state.sh:144-147`). Bats test 6 passes. It covers the A19 shapes, the rewritten filed Needs line (`questions.md:4`), the rewritten heading (`questions.md:3`), and an entry filed already ANSWERED, which gives "no line added" (`ges-bats.out`, `ok 6`).

**Evidence:** `scripts/lib/git-exec-state.sh:142-150`, `test/scripts/git-exec-state.bats:124-162`, `fc3/ges-bats.out`

---

## Claim 3: rule 3: answers-file lines naming the ID (case, hyphen runs and non-ASCII folded) or continuing one must read ok; "A bare `ID:` line reads nothing, so it declines"

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:179`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers GES_FILE_AWK over files that ges_files lists. It does not establish reading lines that neither name the ID nor continue such a line (a stated residual).
**Legibility-target:** for-orchestrator-synthesis

The folding is `l = toupper(l); gsub(/(-|[\200-\377])+/, "-", l)` (`scripts/lib/git-exec-state.sh:119`), and it runs under `env LC_ALL=C awk` (`scripts/lib/dev-cycle-read.sh:613`). A bare `Q-001:` leaves `""` after `reads_ok`'s strip, which is not one of the three words. Bats test 7 passes. It covers lower case, U+2011, a soft hyphen, the continuation, a fenced line and a bare `Q-001:` line.

**Evidence:** `scripts/lib/git-exec-state.sh:115-121`, `scripts/lib/git-exec-state.sh:151-159`, `fc3/ges-bats.out`

---

## Claim 4: design option A: "`git log -G` lists the non-merge commits whose diff adds or removes a `### ID` heading line … the newest one that holds the entry while none of its parents does is the filing"; "A move in one commit (the archive step) is not a filing"

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:187`, `:191`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers ges_filed's candidate list and its parent test, including a merge-only filing. It does not establish ordering under committer-date skew; `git log` order is used as is.
**Legibility-target:** for-orchestrator-synthesis

The candidate list is `git log --no-textconv --no-ext-diff --format=%H -G"^### $GES_ID([[:blank:]]|\$)" "$MAIN_SHA" -- …`, and the parent test is `for p in $ps ""; do [[ -n "$p" ]] || { GES_OUT="$f"; return 0; }; ges_at "$p" || return 1; [[ -z "$GES_OUT" ]] || break; done` (`scripts/lib/git-exec-state.sh:177`, `:182`). Probe P4 committed an entry that only a merge's own resolution adds. The result was `refuse baseline: the entry as filed could not be read: no commit on the default branch files Q-001` (`probe2.out`). Bats test 6's last case (archived in one commit) writes the baseline.

**Evidence:** `scripts/lib/git-exec-state.sh:176-185`, `fc3/probe2.out`, `fc3/ges-bats.out`

---

## Claim 5: "An odd questions file at the filing commit (a fence never closed, a CR inside a line, the entry's heading quoted in a fence) refuses … A CRLF file is read, its line-end CRs dropped"

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:198`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers ges_entry's refusal words and the CR strip before `fence()`. It does not establish that the list is exhaustive: any question heading in a fence, not only the entry's, also refuses.
**Legibility-target:** for-orchestrator-synthesis

`{ sub(/\r$/, "") }` runs before `{ f = fence($0) }` (`scripts/lib/git-exec-state.sh:129-131`). ges_entry refuses on `odd`, `unbalanced`, `dup` and `quoted` (`:167`). ges_filed calls ges_at → ges_entry at each candidate commit (`:180`).

**Evidence:** `scripts/lib/git-exec-state.sh:128-137`, `scripts/lib/git-exec-state.sh:162-168`

---

## Claim 6: "`LABEL_AWK` … is reverted … main's `ANSWER_AWK` stays as it was. `GES_SEEN_OPT`, `GES_SEEN_AWK` and `ges_objection` are gone"

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:196`
**Type:** Staleness
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers scripts/ and test/. It does not establish whether historical docs still name these symbols.
**Legibility-target:** for-orchestrator-synthesis

`grep -rn "GES_SEEN_OPT\|GES_SEEN_AWK\|ges_objection\|LABEL_AWK" scripts test` returned nothing (paraphrased — no quote available because the claim covers absence of code). The branch's dev-cycle-read.sh diff touches only comments and GATE_CODE, not ANSWER_AWK (the `git diff refs/heads/main...HEAD -- scripts/lib/dev-cycle-read.sh` hunks at `:1056` and `:1160`, `:1368`).

**Evidence:** `scripts/lib/dev-cycle-read.sh:1188-1235`

---

## Claim 7: residuals: "An ID … with a leading zero, is not read in answers files (`check_answer` does not read them either)"; "An answers file's `seen` reads `unrecognized` to `--check-answer`, so the cycle leaves the entry open and no baseline follows"

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:206`, `:209`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the exact-ID comparison and the `unrecognized … from` refusal. It does not establish full-width-digit behaviour (not run).
**Legibility-target:** for-orchestrator-synthesis

ges_names compares the whole matched `Q-[0-9]+` with `id` (`if (substr(s, RSTART, RLENGTH) == id) return 1`, `scripts/lib/git-exec-state.sh:120`). check_answer's row 21 prints `"$fr $a from $src"` (`scripts/lib/dev-cycle-read.sh:1491`), and ges_baseline refuses `*" $1 from "*` (`scripts/lib/git-exec-state.sh:212`). In probe P1 an open entry's file `seen` produced `unrecognized`, and OPTION_AWK reads `seen` as no option.

**Evidence:** `scripts/lib/git-exec-state.sh:119-120`, `scripts/lib/git-exec-state.sh:210-216`, `scripts/lib/dev-cycle-read.sh:1176-1187`

---

## Claim 8: "697 code lines against main at 3797b4fa (`git diff --numstat refs/heads/main -- . ':!docs'`) … 699 at 82c52102"

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:215`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers added plus deleted lines against each commit's merge base with main. It does not establish the count against main's current tip by a two-dot diff.
**Legibility-target:** for-orchestrator-synthesis

`size.txt` (09:30:06Z, exit 0) has `3797b4fa vs 4d7dacc0: 636+61=697` and `82c52102 vs e9e38cce: 629+70=699`.

**Evidence:** `fc3/size.txt`

---

## Claim 9: "`rg -n '^- \*\*FP-' docs/failure-patterns.md | rg -i '…'` matched 33 lines; FP-033 … and FP-197 … are this unit's class"

**Location:** `docs/working/research-2026-12-09-git-exec-state-accept-rule.md:7`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the count and the two entries' existence. It does not establish the class judgment, which is design rationale.
**Legibility-target:** for-orchestrator-synthesis

The command printed `33` in `fpgrep.txt`, and on main's copy too. `docs/failure-patterns.md:175` has `**FP-033** … symptom:substring-denylist-misses-…`, and `:339` has `**FP-197** … answers-file-parser-passed-over-…`.

**Evidence:** `fc3/fpgrep.txt`, `docs/failure-patterns.md:175`, `docs/failure-patterns.md:339`

---

## Claim 10: "This dispatch changes neither `devcontainer-config/install.sh` nor `cc-exit-scan.sh` beyond the copy from 82c52102 (commit c0072034, both trailers)"; "Rider: added (brief criterion 9), two changed lines in step 9"

**Location:** `docs/working/research-2026-12-09-git-exec-state-accept-rule.md:11`, `:15`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the diff from c0072034 to HEAD under devcontainer-config/, c0072034's trailers and the rider hunk's location. It does not establish the host checks the trailers defer.
**Legibility-target:** for-orchestrator-synthesis

`git diff --stat c0072034 HEAD -- devcontainer-config/` printed nothing. c0072034's message carries `Live-verified: no — …` and `Host-tool-tested: no — …`. The rider hunk replaces `all day):` with two lines at `skills/dev-cycle/SKILL.md:1268-1269`, under `### 9. Record and land` (`:1116`).

**Evidence:** `skills/dev-cycle/SKILL.md:1116`, `skills/dev-cycle/SKILL.md:1262-1269`

---

## Claim 11: "lib/git-exec-state.sh's GES_ENTRY_AWK copies the heading rule, entry end and the "quoted" refusal"

**Location:** `scripts/lib/dev-cycle-read.sh:1163-1164`
**Type:** Architectural
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the heading rule, the entry end and the quoted test against ANSWER_AWK. It does not establish other differences, such as the dup handling, which refuses the same way.
**Legibility-target:** for-author

The heading rule and the entry end match ANSWER_AWK's `heading()` and `/^(#|##|###) /`. The quoted test, however, is a superset. ANSWER_AWK has `infence && /^### Q-[0123456789]+ / { if (!qline) qline = NR; ... }` (`scripts/lib/dev-cycle-read.sh:1195`). GES_ENTRY_AWK has `infence && (/^### Q-[0123456789]+ / || ((h = substr($0, 5)) == id && substr($0, 1, 4) == "### ")) { quoted = 1 }` (`scripts/lib/git-exec-state.sh:130`). In probe P2, a fenced bare `### Q-001` gave `CA: unrecognized Q-001` (check_answer read the entry) but `BM: refuse baseline: … is not read (quoted)`. The precise version: "copies … and the quoted refusal, widened to the ID's bare heading".

**Evidence:** `scripts/lib/dev-cycle-read.sh:1188-1212`, `scripts/lib/git-exec-state.sh:128-137`, `fc3/probe.out`

---

## Claim 12: "its GES_ADDED_AWK and ges_baseline read the Status only at the Needs line's end (narrower, so they refuse or decline more)"

**Location:** `scripts/lib/dev-cycle-read.sh:1164-1165`
**Type:** Invariant
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers ges_baseline's Status grep against ANSWER_AWK's header read. It does not establish that the wider line choice is reachable by an honest cycle.
**Legibility-target:** for-author

The field position is narrower (end of line only), but the line choice is wider. The grep at `scripts/lib/git-exec-state.sh:225` accepts any `L` record, fenced or not and first or not, while ANSWER_AWK reads only the first unfenced `**Needs:**` line (`scripts/lib/dev-cycle-read.sh:1200`). Probe P1 is a case where ges_baseline accepts an entry that check_answer reads as open (see Claim 1). So "they refuse or decline more" does not hold.

**Evidence:** `scripts/lib/git-exec-state.sh:224-226`, `scripts/lib/dev-cycle-read.sh:1200-1210`, `fc3/probe.out`

---

## Claim 13: "lib/git-exec-state.sh's ges_baseline matches rows 17 to 19 by their wording (a reworded row refuses there; git-exec-state.bats holds rows 17 and 19)"

**Location:** `scripts/lib/dev-cycle-read.sh:1371-1372`
**Type:** Architectural / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the two case patterns against rows 17, 18 and 19's echo strings, and the bats coverage of rows 17 and 19. It does not establish row 18 by test (the comment does not claim it).
**Legibility-target:** for-orchestrator-synthesis

Row 17 is `echo "skip $a: $src reads $fr but $p:$l reads $res"` (`scripts/lib/dev-cycle-read.sh:1478`), and it matches `"skip $1: docs/human-author/answers-"*" reads "*" but docs/human-author/answers-"*" reads "*` (`scripts/lib/git-exec-state.sh:214`). Rows 18 and 19 (`dev-cycle-read.sh:1481`, `:1485`) match `:213`. Any other skip falls to `*)`, which refuses. Bats test 7 runs row 17 explicitly (`--check-answer` output asserted) and row 19 through `obj 'Q-001: [2]' 1` (entry `seen`, which is unrecognized, against a file `drop`).

**Evidence:** `scripts/lib/git-exec-state.sh:210-216`, `scripts/lib/dev-cycle-read.sh:1476-1486`, `test/scripts/git-exec-state.bats:163-194`

---

## Claim 14: "0 when a plain cycle record (rawfile: the reader lib) holds a hash line."

**Location:** `scripts/lib/git-exec-state.sh:107`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers ges_recorded. It does not establish the glob's behaviour under a symlinked cycles dir (rawfile checks files only).
**Legibility-target:** for-orchestrator-synthesis

`for f in docs/working/cycles/cycle-*.md; do rawfile "$f" && grep -qE "$GES_HASHLINE [0-9a-f]{64}([^0-9a-f]|\$)" -- "$f" && return 0; done; return 1` (`scripts/lib/git-exec-state.sh:108`). rawfile is at `scripts/lib/dev-cycle-read.sh:162`.

**Evidence:** `scripts/lib/git-exec-state.sh:108`, `scripts/lib/dev-cycle-read.sh:162`

---

## Claim 15: reads_ok: "after blanks, an optional "- " and an optional "ID:" (any case), and without a trailing "(from docs/human-author/answers-...:N)" (how the cycle closes an entry an answers file answered; that file line is read too), all that is left is seen, [1] or keep (any case)"; ges_names folds "each run of hyphens and non-ASCII bytes … as one "-""

**Location:** `scripts/lib/git-exec-state.sh:109-113`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers reads_ok, ges_ids and ges_names, and the close-line shape that build-loop.sh's file_cleared builds. It does not establish a path containing `)` in the close (the regex's `[^)]*` would not strip it, so the line would decline).
**Legibility-target:** for-orchestrator-synthesis

The code is quoted at `scripts/lib/git-exec-state.sh:116-118`: `sub(/^[ \t]*(- )?/, "", l); if (toupper(substr(l, 1, length(id) + 1)) == id ":") …; sub(/[ \t]*\(from docs\/human-author\/answers-[^)]*:[0123456789]+\)[ \t]*$/, "", l)`. file_cleared builds the close as `r="$1: [$n] (from ${raw#"$r from "})"` (`scripts/build-loop.sh:3062`), where SRC is `docs/human-author/answers-…:L`. Bats test 7's `Q-001: [1] (from docs/human-author/answers-12-9-26.txt:1)` writes the baseline, and ges_files reads the file line.

**Evidence:** `scripts/lib/git-exec-state.sh:115-121`, `scripts/build-loop.sh:3053-3064`, `fc3/ges-bats.out`

---

## Claim 16a: GES_ENTRY_AWK output: ""L<TAB>NR<TAB>LINE" per line, the heading and fenced ones too, and "H<TAB>HASH" per unfenced hash line, after an "E" line; else "odd ...", "unbalanced N" (the whole file is refused, entry or not) … or "dup" (two entries); nothing when FILE holds no entry ID"

**Location:** `scripts/lib/git-exec-state.sh:122-126`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the program's records and END order. It does not establish an `H` record for a hash on the heading line itself (`next` skips it there).
**Legibility-target:** for-orchestrator-synthesis

The records come from `if (inside) o[++n] = "L\t" NR "\t" $0; next` (heading), from `{ o[++n] = "L\t" NR "\t" $0 }` with no fence guard, and from `!f && match($0, /Git exec state hash: [0-9a-f]+/) … if (length(v) == 64) o[++n] = "H\t" v`. The END order is odd, unbalanced, quoted, dup, then `E` (`scripts/lib/git-exec-state.sh:132-137`).

**Evidence:** `scripts/lib/git-exec-state.sh:128-137`

---

## Claim 16b: ""quoted" (ANSWER_AWK's rule: a question heading inside a fence, or ID's bare heading there)"

**Location:** `scripts/lib/git-exec-state.sh:124-125`
**Type:** Architectural
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers what the quoted test matches. It does not establish any other divergence from ANSWER_AWK.
**Legibility-target:** for-author

The code matches both shapes (`scripts/lib/git-exec-state.sh:130`). The parenthetical, though, labels both as "ANSWER_AWK's rule". ANSWER_AWK only has `/^### Q-[0123456789]+ /` (`scripts/lib/dev-cycle-read.sh:1195`), and probe P2 shows check_answer reading an entry that GES refuses as quoted. The precise version: "ANSWER_AWK's rule (a question heading inside a fence), plus ID's bare heading there".

**Evidence:** `scripts/lib/git-exec-state.sh:130`, `scripts/lib/dev-cycle-read.sh:1195`, `fc3/probe.out`

---

## Claim 17: GES_ADDED_AWK: ""ok" when a non-blank line was added (beyond the filed copies of it) and every such line reads ok; the first that does not, as its line number; nothing when none was added. A Needs line's Status ANSWERED reads as OPEN on both sides, so marking the entry answered adds no line."

**Location:** `scripts/lib/git-exec-state.sh:138-140`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the program as ges_baseline calls it (`-F'\t'`, filed then current). It does not establish an exact match when the filed OPEN line had trailing blanks (the rewrite drops them, so that line counts as added).
**Legibility-target:** for-orchestrator-synthesis

The program is quoted at `scripts/lib/git-exec-state.sh:143-150`: `!reads_ok(t) { print $2; bad = 1; exit }`, `{ ok = 1 }` and `END { if (!bad && ok) print "ok" }`. `$2` is the current file's NR. Bats test 6's declines name `questions.md:8`, `:7`, `:4` and `:3`.

**Evidence:** `scripts/lib/git-exec-state.sh:142-150`, `fc3/ges-bats.out`

---

## Claim 18: GES_FILE_AWK: "the first line that names ID (ges_names), or continues one (the next lines up to a blank one or one starting with a question ID), and does not read ok, as its line number; fenced lines too. Nothing when there is none."

**Location:** `scripts/lib/git-exec-state.sh:151-152`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the continuation and fence handling. It does not establish the odd and unbalanced outputs reaching a decline: main_file turns them into FILE_WHY, so ges_files refuses.
**Legibility-target:** for-orchestrator-synthesis

The program reads `{ …; fence($0); t = $0; … }`, with the result ignored, so fenced lines are read. It continues with `pend && (t ~ /^[ \t]*$/ || ges_ids(t) ~ /^Q-[0123456789]+/) { pend = 0 }`, then `ges_names($0) { pend = 1 }`, then `pend && !bad && !reads_ok($0) { bad = NR }` (`scripts/lib/git-exec-state.sh:155-158`). Bats test 7 covers continuation line 2, a fenced line 2, and a `Q-002:` line ending the continuation.

**Evidence:** `scripts/lib/git-exec-state.sh:154-159`, `scripts/lib/dev-cycle-read.sh:602-620`, `fc3/ges-bats.out`

---

## Claim 19: ges_filed: "Merges are not listed: an entry that only a merge's own conflict resolution added is not found, so this refuses, or counts from an older filing of the ID. … So an entry re-filed, or moved in two commits, counts from its newest filing."

**Location:** `scripts/lib/git-exec-state.sh:172-175`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the merge-only refusal (P4) and the newest-first walk. It does not establish the "older filing" branch by execution (it follows from the same loop: an older candidate whose parents lack the entry is returned).
**Legibility-target:** for-orchestrator-synthesis

Probe P4 (`probe2.out`): `refuse baseline: the entry as filed could not be read: no commit on the default branch files Q-001`, and `git log -G'^### Q-001'` listed no commit. The code is at `scripts/lib/git-exec-state.sh:177-184` (quoted in Claim 4).

**Evidence:** `scripts/lib/git-exec-state.sh:176-185`, `fc3/probe2.out`

---

## Claim 20a: ges_baseline: "write the baseline only when entry ID is ANSWERED on main's commit"

**Location:** `scripts/lib/git-exec-state.sh:199`
**Type:** Invariant
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the row-17 path with a Needs-shaped ANSWERED line elsewhere in the entry. It does not establish reachability by an honest cycle.
**Legibility-target:** for-author

Probe P1 wrote the baseline for an entry whose header reads `**Status:** OPEN` (see Claim 1). On row 17, `case` passes through at `scripts/lib/git-exec-state.sh:214`, and only the any-line grep at `:225` stands between it and the write.

**Evidence:** `scripts/lib/git-exec-state.sh:209-226`, `fc3/probe.out`

---

## Claim 20b: ges_baseline, the rest of the header: check_answer refuses a malformed or duplicated entry or an unreadable answers file; added lines (GES_ADDED_AWK) and answers-file lines (GES_FILE_AWK) must read ok; "its hash lines (identical copies count once) carry the current hash"; "check_answer's conflict rows (17 to 19 …) go on to that reading. One line, exit 0: written, changed again, declined (revert or explain), or refuse"

**Location:** `scripts/lib/git-exec-state.sh:199-204`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the order of checks and the outputs. It does not establish ges_run's extra line on a death, which is a second line by design (`:249`).
**Legibility-target:** for-orchestrator-synthesis

The hash step is `hs="$(sed -n 's/^H\t//p' <<<"$a" | sort -u)"`, followed by the one-hash test, and then `[[ "$h" == "$hs" ]] || { echo "changed again: …" }` (`scripts/lib/git-exec-state.sh:236-241`). Every exit path is `ges_refuse`, `ges_decline`, `echo "changed again…"` or `echo "baseline written: $h"`, each a single echo. Bats tests 6, 7 and 9 pass.

**Evidence:** `scripts/lib/git-exec-state.sh:205-245`, `fc3/ges-bats.out`

---

## Claim 21a: "check_answer's conflict rows skip before its open test"

**Location:** `scripts/lib/git-exec-state.sh:224`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers row 17 for an OPEN entry. Rows 18 and 19 need H answered, so only row 17 reaches an open entry.
**Legibility-target:** for-orchestrator-synthesis

The row-17 echo (`scripts/lib/dev-cycle-read.sh:1478`) sits inside the file-row loop, before the final `if [[ -n "$src" && "$hit" == open ]]; then echo "$fr $a from $src"` (`:1491`). Probe P1's check_answer printed the row-17 skip for an OPEN entry.

**Evidence:** `scripts/lib/dev-cycle-read.sh:1474-1491`, `fc3/probe.out`

---

## Claim 21b: "so the Status is read here too (end of the Needs line)"

**Location:** `scripts/lib/git-exec-state.sh:224`
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers which line the grep reads. It does not establish reachability by an honest cycle.
**Legibility-target:** for-author

The grep at `:225` reads every `L` record: fenced lines (`:135` has no fence guard) and any line after the header. It does not read the Needs line. Probe P1 accepted on a fenced copy while the header read OPEN (Claim 1).

**Evidence:** `scripts/lib/git-exec-state.sh:135`, `scripts/lib/git-exec-state.sh:225`, `fc3/probe.out`

---

## Claim 22: ges_files: "the first answers-file line on main GES_FILE_AWK flags, as "PATH:LINE", or "none" (exit 0); any other exit is a fault (2 printing why; a death in the subshell too). Every answers file, no Opened: window: a line can only decline."

**Location:** `scripts/lib/git-exec-state.sh:186-187`
**Type:** Behavioral / Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers ges_files and its caller's handling. It does not establish reading answers files that are not mode 100644; ANS_BAD makes those a refusal at `:190`.
**Legibility-target:** for-orchestrator-synthesis

Each fault is `return 2` after an echo (`scripts/lib/git-exec-state.sh:189-194`). The caller has `l="$(ges_files "$1")" && rc=0 || rc=$?; [[ "$rc" -eq 0 && -n "$l" ]] || { ges_refuse … }` (`:233-234`). Bats test 7's unclosed fence refuses.

**Evidence:** `scripts/lib/git-exec-state.sh:188-198`, `scripts/lib/git-exec-state.sh:233-235`, `fc3/ges-bats.out`

---

## Claim 23: 7c: "The baseline mode accepts only when every non-blank line added to the entry since the commit that filed it reads `seen`, `[1]` or `keep` (optionally after `- ` and `Q-NNN:`, or before the `(from PATH:LINE)` of a file answer's close), and so does every answers-file line naming the ID or continuing one"; "the baseline mode reads no fenced hash line"

**Location:** `skills/dev-cycle/SKILL.md:447`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the accept rule as the code implements it (Claims 2, 3, 15 and 16a). It does not establish the Status precondition (Claim 21b).
**Legibility-target:** for-orchestrator-synthesis

This is backed by quoted code in Claims 15, 17 and 18. The `H` record is guarded by `!f` (`scripts/lib/git-exec-state.sh:136`).

**Evidence:** `scripts/lib/git-exec-state.sh:115-159`, `fc3/ges-bats.out`

---

## Claim 24: "When `--check-answer` reads the open entry from an answers file (`keep Q-NNN from PATH:LINE`), close it as step 7 closes a file answer and land it with `--file-answered`"

**Location:** `skills/dev-cycle/SKILL.md:447`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the route from a file `keep`-reading line to the baseline. It does not establish step 7's `Applied:` precondition for a `you: fyi` entry.
**Legibility-target:** for-author

The close itself works, and a file line reading literally `[1]` or `keep` is then accepted (bats test 7). OPTION_AWK, however, also reads `1`, `keep.` and `keep — …` as keep (`scripts/lib/dev-cycle-read.sh:1176-1187`), while GES_FILE_AWK declines them. Probe P3, with file line `Q-001: 1`, printed `CA: keep Q-001 from docs/human-author/answers-12-9-26.txt:1`. After the close, `BM: declined: Q-001 is named in the owner's answers files at …:1, not as seen, [1] or keep`. The route leads to a baseline only when the file line reads exactly `[1]` or `keep`. The sentence before it implies that, but the route sentence itself does not say so.

**Evidence:** `skills/dev-cycle/SKILL.md:447`, `scripts/lib/dev-cycle-read.sh:1176-1187`, `fc3/probe.out`

---

## Claim 25: "a file's `seen` reads `unrecognized` and stays open: name it in the final message"

**Location:** `skills/dev-cycle/SKILL.md:447`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the check_answer reading and ges_baseline's refusal. It does not establish what the cycle's final message prints.
**Legibility-target:** for-orchestrator-synthesis

OPTION_AWK returns `"unrecognized"` for anything outside the option words (`scripts/lib/dev-cycle-read.sh:1177`). Row 21 prints `unrecognized Q-NNN from P:L`, which ges_baseline refuses at `scripts/lib/git-exec-state.sh:212`. Step 7 keeps an `unrecognized` file answer open (`skills/dev-cycle/SKILL.md:1012-1013`).

**Evidence:** `scripts/lib/dev-cycle-read.sh:1176-1187`, `scripts/lib/git-exec-state.sh:212`, `skills/dev-cycle/SKILL.md:1006-1013`

---

## Claim 26: step-9 rider: "So a day's file holds iterations past UTC midnight (before it, east of UTC), because the file takes the local date and the branch name UTC"

**Location:** `skills/dev-cycle/SKILL.md:1268-1269`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the two date sources the skill names. It does not establish what the agent actually types.
**Legibility-target:** for-orchestrator-synthesis

The record is dated "(`date +%F`, local time; the branch name's DATE-HHMM is UTC)" (`skills/dev-cycle/SKILL.md:1263`), and the worktree name uses "(UTC time; …)" (`:417`). West of UTC the local date lags the UTC date, so a file holds iterations whose branch date is the next day. East of UTC it is the reverse.

**Evidence:** `skills/dev-cycle/SKILL.md:417`, `skills/dev-cycle/SKILL.md:1262-1269`, `scripts/dev-cycle.sh:165`

---

## Claim 27: e898d91d: "A1: ges_files prints "none" when no line objects; any other result or exit status, a death in its subshell included, refuses"; "Filing commits: git log -G on the heading line, not -S"; "Size: 723 code lines against main"

**Location:** commit e898d91d
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers these three statements at HEAD and the size at e898d91d. It does not establish A7's wording at that commit, which b1ac2e78 later widened.
**Legibility-target:** for-orchestrator-synthesis

The ges_files handling is quoted in Claim 22, and `-G"^### $GES_ID…"` is at `scripts/lib/git-exec-state.sh:177`. `size.txt` has `e898d91d vs 4d7dacc0: 662+61=723`.

**Evidence:** `scripts/lib/git-exec-state.sh:177`, `scripts/lib/git-exec-state.sh:233-235`, `fc3/size.txt`

---

## Claim 28: b1ac2e78: "A10: the entry's heading line is compared with the filed copy too"; "A13 … names a file seen in the final message"; "A14 … A15: the awk line test is reads_ok, not ges_ok"; "Size: 733 code lines against main"

**Location:** commit b1ac2e78
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers these fixes at HEAD. It does not cover R1 and A12 (Claims 29 and 30).
**Legibility-target:** for-orchestrator-synthesis

The heading `L` record is emitted at `scripts/lib/git-exec-state.sh:132`, and bats test 6 declines at `questions.md:3`. `function reads_ok(l)` is at `:116`. `size.txt` has `b1ac2e78 vs 4d7dacc0: 672+61=733`.

**Evidence:** `scripts/lib/git-exec-state.sh:116`, `scripts/lib/git-exec-state.sh:132`, `fc3/size.txt`, `fc3/ges-bats.out`

---

## Claim 29: b1ac2e78: "A12: the quoted refusal is ANSWER_AWK's rule (any question heading in a fence)"

**Location:** commit b1ac2e78
**Type:** Architectural
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the quoted test at HEAD. The commit message itself cannot be edited.
**Legibility-target:** for-author

The code also refuses the ID's bare fenced heading, which ANSWER_AWK reads past (Claim 16b, probe P2).

**Evidence:** `scripts/lib/git-exec-state.sh:130`, `fc3/probe.out`

---

## Claim 30: b1ac2e78: "R1: ges_baseline reads the entry's Status itself (ANSWERED at the end of its Needs line), so check_answer's row 17, which skips before its open test, no longer lets an OPEN entry through; tested"

**Location:** commit b1ac2e78
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the plain OPEN entry (blocked, tested) and an OPEN header with a Needs-shaped ANSWERED line elsewhere in the entry (passes, P1). It does not establish reachability by an honest cycle. The commit message itself cannot be edited.
**Legibility-target:** for-author

The tested case, a plain OPEN entry, is refused (bats test 7, `refuse baseline: Q-001 is not marked ANSWERED`). The mechanism, though, is not "its Needs line": probe P1 got a baseline written through row 17 for an entry whose header reads OPEN (Claim 1).

**Evidence:** `scripts/lib/git-exec-state.sh:225`, `test/scripts/git-exec-state.bats:188-190`, `fc3/probe.out`

---

## Claims Requiring Attention

### Incorrect
All five come from one code fact: the Status grep at `scripts/lib/git-exec-state.sh:225` matches any `L` record (fenced or not, any position), not the entry's Needs header. The fix is either a code change (grep only the first unfenced `**Needs:**` record, for example by tagging it in GES_ENTRY_AWK) or rewording all five.
- **Claim 1** (`docs/working/research-2026-12-07-git-exec-state-c2.md:177`): "the entry's Needs line ends ANSWERED". The code reads any entry line, and P1 writes a baseline for an OPEN header.
- **Claim 12** (`scripts/lib/dev-cycle-read.sh:1164-1165`): "narrower, so they refuse or decline more". The line choice is wider than ANSWER_AWK's header, and P1 accepts where check_answer reads open.
- **Claim 20a** (`scripts/lib/git-exec-state.sh:199`): "only when entry ID is ANSWERED on main's commit". This fails on row 17 plus a Needs-shaped ANSWERED line elsewhere (P1).
- **Claim 21b** (`scripts/lib/git-exec-state.sh:224`): "(end of the Needs line)". The grep reads every `L` record, fenced ones included.
- **Claim 30** (commit b1ac2e78): R1's "no longer lets an OPEN entry through". True for a plain OPEN entry, not for P1's shape. The history cannot be edited.

### Stale
- None.

### Mostly Accurate
- **Claim 11** (`scripts/lib/dev-cycle-read.sh:1163-1164`): GES_ENTRY_AWK's quoted refusal is widened (the ID's bare heading too), not copied.
- **Claim 16b** (`scripts/lib/git-exec-state.sh:124-125`): the bare-heading half is GES's own addition, not ANSWER_AWK's rule.
- **Claim 24** (`skills/dev-cycle/SKILL.md:447`): the file-answer route ends in a baseline only when the file line reads exactly `[1]` or `keep`. `Q-NNN: 1` or `keep.` closes the entry as keep and then declines (P3).
- **Claim 29** (commit b1ac2e78): A12's "is ANSWER_AWK's rule" omits the bare-heading widening.

### Unverifiable
- None.

## Goal-Alignment Note
- Success criterion (restated verbatim): a code-fact-check report saved at the output path below (first line "Commit: 35f2a398"), structured per the skill, every claim tagged with Legibility-target, ending with the Goal-Alignment Note.
- Answered: yes. All five priority groups were checked, with the branch bats (12/12 ok) and four probes (P1 to P4) run in temp repos.
- Out of scope: cc-exit-scan.sh, GES_PERL and the ges_section comments (`scripts/lib/git-exec-state.sh:1-106`), and dev-cycle.sh's usage text. Also code quality, per the skill's non-goals.
- Escalate: R1's fix (b1ac2e78) is partial. The Status grep at `scripts/lib/git-exec-state.sh:225` reads any entry line, fenced ones included, so an OPEN header plus a Needs-shaped ANSWERED line elsewhere and a row-17 conflict writes a baseline (probe P1). It is contrived and likely S1-adjacent, but it contradicts four docs and comments. The orchestrator should decide between a code fix and rewording.
- Decisions I made: verdicted the one root as five per-location claims, so each location carries its own fix. Counted "size" as added plus deleted against each commit's merge base, which reproduces 697, 699, 723 and 733.
