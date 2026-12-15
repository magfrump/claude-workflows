Commit: 486b3096

# Code Fact-Check Report

**Repository:** claude-workflows (worktree /workspace/.worktrees/wt-2026-12-09-git-exec-state-accept-rule, branch feat/git-exec-state-accept-rule)
**Scope:** `git diff refs/heads/main...HEAD -- . ':!docs/reviews'` (13 files) at HEAD 486b3096, with the claims in fcbrief.md items 1-10 prioritised; commit messages 66fbc237 and 486b3096
**Checked:** 2026-12-14
**Total claims checked:** 34
**Summary:** 30 verified, 3 mostly accurate, 0 stale, 1 incorrect, 0 unverifiable

Hallucination-pattern log (`docs/reviews/hallucination-patterns.md`) read first. No claim in scope matches a logged pattern: those are corpus-statistic and test-count fabrications. The one count-type claim here, the commit's "Size: 752", was executed and holds.

Execution provenance (each probe was run under `timeout`, cwd `/tmp/claude-1000/s/793368012320/scratchpad/2026-12-09-git-exec-state-accept-rule/fc3` unless noted, nothing left running, scratch dir only):
- E1: `timeout 900 bats test/scripts/git-exec-state.bats`. cwd: the worktree. Started 2026-12-15T00:01:06Z, exit 0, 12/12 ok. Output: `/tmp/claude-1000/s/793368012320/scratchpad/2026-12-09-git-exec-state-accept-rule/fc3/bats.out`
- E2: `timeout 60 bash probe1.sh` sources both libs and runs ANSWER_AWK and GES_ENTRY_AWK side by side on 24 entry shapes. Exit 0, at 2026-12-15T00:02Z. Output: `.../fc3/probe1.log`
- E3: `timeout 60 bash probe2.sh` runs GES_OK_AWK+GES_FILE_AWK on single answers-file lines. Exit 0. Output: `.../fc3/probe2.log`
- E4: `timeout 60 bash probe3.sh` runs GES_ENTRY_AWK+GES_ADDED_AWK on header edits. Exit 0, at 2026-12-15T00:04:09Z. Output: `.../fc3/probe3.log`
- E5: the R2 snippet (bats lines 197-202, plus the row-17 answers files from lines 189-190) as `r2.bats`, run with `timeout 300 bats test/scripts/r2.bats` in two `git archive HEAD` copies: `old/` holds `66fbc237^:scripts/lib/git-exec-state.sh` and `new/` is HEAD. Started 2026-12-15T00:02:44Z. Old: exit 1, "baseline written: b2c3e6…". New: exit 0. Outputs: `.../fc3/r2-old.out`, `.../fc3/r2-new.out`
- E6: a probe repo `mg/` where only a merge's conflict resolution adds `### Q-001 · x`, then `git log --no-textconv --no-ext-diff -G'^### Q-001([[:blank:]]|$)' main -- docs/working/questions.md`. Exit 0, no commit listed (git 2.39.5), at 2026-12-15T00:03:43Z. Output: `.../fc3/mg.out`
- E7: pr-prep step 1a's count, `git diff --numstat main...$t -- ':(top)' ':(top,exclude)docs/' ':(top,exclude)runs/' ':(top,exclude,glob)test/skills/*/output/**' | awk '{ n += $1 + $2 } END { print n+0 }'`, for t = 66fbc237 and HEAD. cwd: the worktree. Exit 0. Printed 752 and 752 (merge-base 4d7dacc0).

---

## Claim 1: "Tag mode (git_exec_snapshot's third argument "tags"; the dev-cycle digest's section 7c, scripts/lib/git-exec-state.sh, is its one user, and the launcher never sets it) … Off, the records and the walk are as before."

**Location:** `devcontainer-config/cc-exit-scan.sh:180-193`
**Type:** Architectural / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the callers of git_exec_snapshot and whether records are identical with tags off; does not establish that the walk order or the number of directories visited is identical off (only the record set is compared).
**Legibility-target:** for-orchestrator-synthesis

The launcher's two calls pass no third argument: `devcontainer-config/cc-exit-scan.sh:1341` `after="$(git_exec_snapshot "$ws" "$lws" 2>"$errf")"` and `devcontainer-config/cc-isolated.sh:938` `git_before="$(git_exec_snapshot "$ws" "$lws" 2>"$snap_err")"`. Only `scripts/lib/git-exec-state.sh:63` passes `tags`. A misspelt mode is refused (`[ "$#" -le 2 ] || [ -n "$_snap_tagon" ] || { _snap_fail 'unknown snapshot mode %s' "$3"; return 1; }`). E1's test 8 ("tag mode only adds fields") diffs the untagged records against the tagged ones with the tag fields stripped, and passes.

**Evidence:** `devcontainer-config/cc-exit-scan.sh:180-193`, `devcontainer-config/cc-exit-scan.sh:1341`, `devcontainer-config/cc-isolated.sh:938`, `scripts/lib/git-exec-state.sh:63`, `test/scripts/git-exec-state.bats:207-217`, `.../fc3/bats.out`

---

## Claim 2: "--git-exec-baseline  write section 7c's baseline (lib/git-exec-state.sh; its only write) once Q-NNN is ANSWERED seen, [1] or keep on the default branch with the current hash."

**Location:** `scripts/dev-cycle.sh:91-92`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the condition summary in the usage header; does not establish the full rule, which ges_baseline's comment and research section 8 state.
**Legibility-target:** for-author

The condition is stricter than "ANSWERED seen, [1] or keep". Every non-blank line added since filing must read ok (`scripts/lib/git-exec-state.sh:239` `[[ "$l" == ok ]] || { … ges_decline …`), not just the answer. Every answers-file line naming the ID must also read ok (`:243` `[[ "$l" == none ]] || { ges_decline "$1 is named in the owner's answers files at $l, …"`). A reader could take an entry answered `seen` with another added line to be accepted. It is declined. The precise version: "once Q-NNN is ANSWERED on the default branch, every line added to it since filing and every answers-file line naming it reads seen, [1] or keep, and its hash line is the current hash." "Its only write" holds: `cw-git-exec-state` is written only at `:250-251`.

**Evidence:** `scripts/dev-cycle.sh:91-92`, `scripts/lib/git-exec-state.sh:215-253`

---

## Claim 3: "Read-only but for --git-exec-baseline: writes nothing to the repo (one temp file and temp directories, removed on exit or after section 7c)."

**Location:** `scripts/dev-cycle.sh:109`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers section 7c's temp handling through ges_run; does not establish the temp handling of the other digest sections, which predate this branch.
**Legibility-target:** for-orchestrator-synthesis

`scripts/lib/git-exec-state.sh:256` `d="$(mktemp -d)" || …; ( export TMPDIR="$d"; "$1" "$2" "$d" ) || rc=$?; rm -rf -- "$d"`. All of ges_snapshot's files (`"$1.raw"`, `"$1.why"`, `"$1.kept"`, `:64-66`) live under `$d`, and so does the scan's `mktemp -d` (`_snap_tmp`), because TMPDIR is exported into the subshell. The repo write is ges_baseline's alone (`:250-251`). E1 test 9 checks that the baseline mode writes only its own file: `[ "$(snapshot)" == "$before" ]`.

**Evidence:** `scripts/lib/git-exec-state.sh:59-68`, `scripts/lib/git-exec-state.sh:254-257`, `test/scripts/git-exec-state.bats:236-240`

---

## Claim 4: "lib/git-exec-state.sh's GES_ENTRY_AWK copies the heading rule, entry end, the "quoted" refusal and the header line's Status field (ges_baseline reads only that one)"

**Location:** `scripts/lib/dev-cycle-read.sh:1163-1165`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers agreement of heading, entry end, quoted refusal and header Status between ANSWER_AWK and GES_ENTRY_AWK on 24 shapes; does not establish agreement on the answer-line labels, which GES_ENTRY_AWK does not copy and which the claim does not say it copies.
**Legibility-target:** for-orchestrator-synthesis

In E2, every case gives ANSWER_AWK=open exactly where GES has no `S	ANSWERED`. The cases cover trailing blanks, CRLF, two Status fields with the last winning, a fenced Needs line, a later Needs line, text before the header, a leading blank, a double space, lower case, a missing separator blank, `### Q-001` bare and tab-separated headings, `## ` and `#### ` lines, and a dup. GES's quoted rule is a superset: case 13 (`### Q-001` bare inside a fence) gives ANSWER_AWK=`unrecognized`, GES=`quoted`. git-exec-state.sh's own comment documents that addition (Claim 10). ges_baseline reads only the S record from the header: `scripts/lib/git-exec-state.sh:233` `grep -qx $'S\tANSWERED' <<<"$a"`.

**Evidence:** `scripts/lib/dev-cycle-read.sh:1188-1231`, `scripts/lib/git-exec-state.sh:132-145`, `.../fc3/probe1.log`

---

## Claim 5: "lib/git-exec-state.sh's ges_baseline matches rows 17 to 19 by their wording (a reworded row refuses there; git-exec-state.bats holds rows 17 and 19)."

**Location:** `scripts/lib/dev-cycle-read.sh:1371-1372`
**Type:** Architectural / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the case arms and the two bats cases; does not establish a test for row 18, which the claim does not say exists.
**Legibility-target:** for-orchestrator-synthesis

The arms are at `scripts/lib/git-exec-state.sh:221-223`: `"skip $1: its entry in docs/working/questions"*" reads "*" but docs/human-author/answers-"*) ;;` (rows 18 and 19), `"skip $1: docs/human-author/answers-"*" reads "*" but docs/human-author/answers-"*" reads "*) ;;` (row 17), and `*) … ges_refuse …`, which refuses any rewording. Row 17 is asserted directly at `test/scripts/git-exec-state.bats:191`. Row 19 is reached at `:172` (`obj 'Q-001: [2]' 1`). There the entry reads `seen` (unrecognized), the file reads drop, and check_answer's row 19 fires (`[[ -n "$src" && "$hit" != open && "$hit" != "$fr" && "$fr" != unrecognized ]]`, `dev-cycle-read.sh:1494`). The test expects `declined:`, which needs the row-19 arm to pass, and E1 passes.

**Evidence:** `scripts/lib/git-exec-state.sh:217-224`, `scripts/lib/dev-cycle-read.sh:1484-1494`, `test/scripts/git-exec-state.bats:165-192`, `.../fc3/bats.out`

---

## Claim 6: "a line reads ok (reads_ok) when, after blanks, an optional "- " and an optional "ID:" (any case), and without a trailing "(from docs/human-author/answers-...:N)" … all that is left is seen, [1] or keep (any case); anything else, "seen, but revert it" or a bare "No." included, does not."

**Location:** `scripts/lib/git-exec-state.sh:109-112`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers reads_ok on the shapes run in E1 test 6 and E3; does not establish behaviour for a `(from …)` suffix whose path holds a `)`, which the regex `[^)]*` excludes.
**Legibility-target:** for-orchestrator-synthesis

```awk
# scripts/lib/git-exec-state.sh:117-119
function reads_ok(l) { sub(/^[ \t]*(- )?/, "", l); if (toupper(substr(l, 1, length(id) + 1)) == id ":") l = substr(l, length(id) + 2)
  sub(/[ \t]*\(from docs\/human-author\/answers-[^)]*:[0123456789]+\)[ \t]*$/, "", l)
  gsub(/^[ \t]+|[ \t]+$/, "", l); l = tolower(l); return l == "seen" || l == "[1]" || l == "keep" }
```

E3 shows these read ok: `Q-001: seen`, `Q-001: KEEP`, `  - Q-001: [1]  `, `q-001: keep`, and both `(from …)` forms. These do not: `Q-001: 1`, `Q-001: keep, fine`, and a bare `Q-001:`. E1 test 6 shows the 22 declining shapes and the 6 accepting shapes.

**Evidence:** `scripts/lib/git-exec-state.sh:116-123`, `test/scripts/git-exec-state.bats:124-138`, `.../fc3/probe2.log`, `.../fc3/bats.out`

---

## Claim 7: "ges_names: the line names ID, in any case, each run of hyphens and non-ASCII bytes … read as one "-", and with the hyphen optional or blanks around it ("Q001", "Q 001"), so it declines more."

**Location:** `scripts/lib/git-exec-state.sh:112-114`
**Type:** Behavioral / Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers that the iteration-4 change only adds named lines, never removes one (so it cannot turn a decline into an accept); does not establish reading of IDs with leading zeros changed or full-width digits (a documented residual).
**Legibility-target:** for-orchestrator-synthesis

Old: `while (match(s, /Q-[0123456789]+/)) { if (substr(s, RSTART, RLENGTH) == id) return 1; …`. New, `:121-122`: `while (match(s, /Q[- \t]*[0123456789]+/)) { t = substr(s, RSTART, RLENGTH); gsub(/[- \t]/, "", t); if ("Q-" substr(t, 2) == id) return 1; …`. Superset argument (paraphrased — no quote available because it is a property of two regexes, not a code line): a new match that starts before an old `Q-NNN` match can only extend over `[- \t]` and digits, so it cannot cover that match's `Q`. Scanning therefore reaches the same position and matches the same greedy digit run. The continuation reset (`:164`, `ges_ids(t) ~ /^Q-[0123456789]+/`) is unchanged, so more named lines can only set more `pend` and flag more lines. E1 test 7 asserts declines for `Q001: [2]`, `see q 001 first`, a U+2011 hyphen and a soft hyphen under mawk. The `[\200-\377]` bracket works there.

**Evidence:** `scripts/lib/git-exec-state.sh:120-122`, `scripts/lib/git-exec-state.sh:162-167`, `git show 66fbc237 -- scripts/lib/git-exec-state.sh`, `test/scripts/git-exec-state.bats:176-180`

---

## Claim 8: "The header (ANSWER_AWK's: the first unfenced line starting "**Needs:**") gives "S<TAB>STATUS", its last " · "-separated "**Status:** " field trimmed, as ANSWER_AWK reads it"

**Location:** `scripts/lib/git-exec-state.sh:126-127`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers field splitting, leading/trailing trim, last-field-wins, CR handling, fenced/later/leading-blank Needs lines (E2's 24 cases); does not establish agreement on inputs FENCE_AWK refuses (both refuse the file).
**Legibility-target:** for-orchestrator-synthesis

```awk
# scripts/lib/git-exec-state.sh:139-142
!f && !hdr && /^\*\*Needs:\*\*/ { hdr = 1; m = split($0, fld, " · "); last = 0; st = ""; k = ""
  for (i = 1; i <= m; i++) { g = fld[i]; sub(/^[ \t]+/, "", g); if (substr(g, 1, 12) == "**Status:** ") { last = i; st = substr(g, 13) } }
  for (i = 1; i <= m; i++) if (i != last) k = k (k == "" ? "" : " · ") fld[i]
  sub(/[ \t]+$/, "", st); o[++n] = "S\t" st; o[++n] = "L\t" NR "\t" k; next }
```

This mirrors ANSWER_AWK at `scripts/lib/dev-cycle-read.sh:1200-1208`: the same split and the same leading trim, `v = substr(f, 13)` with the last one winning, then `sub(/[ \t]+$/, "", v)`. Both strip a trailing CR first (`{ sub(/\r$/, "") }`). The hdr flag is reached only inside the entry (`!inside { next }` precedes it), as ANSWER_AWK's `header` is. In E2, cases 1-12 and 15-24 agree. Cases 9 and 19 give no S record (the leading blank; the `## Closed` boundary), and ges_baseline's `grep -qx` refuses those.

**Evidence:** `scripts/lib/git-exec-state.sh:132-145`, `scripts/lib/dev-cycle-read.sh:1188-1231`, `.../fc3/probe1.log`

---

## Claim 9: "its L record leaves that one field out, so marking the entry answered adds no line and any other edit to the header does."

**Location:** `scripts/lib/git-exec-state.sh:127-128`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers which header edits produce an added L line; does not establish any accept consequence: no exception lets objection text through.
**Legibility-target:** for-author

The first half holds. "Any other edit to the header does" has small exceptions. E4 shows that moving the Status field elsewhere in the header (`**Needs:** you: fyi · **Status:** ANSWERED · **Opened:** 2026-12-01`) adds no line: `added-rule=[ok]`, because `k` rejoins the other fields in their order (`:141`). So does extra blank before the Status field (`·    **Status:** ANSWERED`). An edit inside the Status value is not an added line either: it changes S (e.g. `ANSWERED no` reads `S	ANSWERED no`) and refuses at `:233`. The exceptions that matter hold: text in a new field (`· no, revert`) and a changed Needs route both give `added-rule=[4]`. Precise version: "…so marking the entry answered adds no line; any edit to the header's other fields or their text is an added line, and any edit to the Status value changes S".

**Evidence:** `scripts/lib/git-exec-state.sh:139-142`, `scripts/lib/git-exec-state.sh:150-158`, `.../fc3/probe3.log`

---

## Claim 10: ""quoted" (ANSWER_AWK's "quoted" rule, a question heading inside a fence, and also ID's bare heading there, which that rule's "### Q-NNN " does not match)"

**Location:** `scripts/lib/git-exec-state.sh:129-130`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `### Q-NNN ` and the exact bare `### ID` inside a fence; does not establish handling of `### ID<TAB>…` inside a fence, which neither program treats as quoted (E2 case 15).
**Legibility-target:** for-orchestrator-synthesis

`scripts/lib/git-exec-state.sh:134` `infence && (/^### Q-[0123456789]+ / || ((h = substr($0, 5)) == id && substr($0, 1, 4) == "### ")) { quoted = 1 }` is ANSWER_AWK's `infence && /^### Q-[0123456789]+ /` (`dev-cycle-read.sh:1196`) plus the bare form. E2 case 13 (bare, fenced): ANSWER_AWK `unrecognized`, GES `quoted`. Case 14 (`### Q-002 y`, fenced): both quoted. E1 test 6 asserts the refusal at a filing commit (`refuse baseline: the entry as filed could not be read: …(quoted)`).

**Evidence:** `scripts/lib/git-exec-state.sh:134`, `scripts/lib/dev-cycle-read.sh:1196`, `test/scripts/git-exec-state.bats:154-160`, `.../fc3/probe1.log`

---

## Claim 11: "Over the filed entry's L records, then the current one's: "ok" when a non-blank line was added (beyond the filed copies of it) and every such line reads ok; the first that does not, as its line number; nothing when none was added."

**Location:** `scripts/lib/git-exec-state.sh:146-148`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the multiset comparison and the three outputs; does not establish that removed filed lines are seen (they are not: a documented residual).
**Legibility-target:** for-orchestrator-synthesis

`:153-158`: `FNR == NR { c[t]++; next }` / `c[t] > 0 { c[t]--; next }` / `t ~ /^[ \t]*$/ { next }` / `!reads_ok(t) { print $2; bad = 1; exit }` / `{ ok = 1 }` / `END { if (!bad && ok) print "ok" }`. `exit` runs END with `bad` set, so no "ok" follows a line number. The caller passes `filed` then `cur` (`:237`). E1 test 6 asserts all three outputs: line 8 declines, `baseline written`, and `no line added`.

**Evidence:** `scripts/lib/git-exec-state.sh:150-158`, `scripts/lib/git-exec-state.sh:236-240`, `test/scripts/git-exec-state.bats:124-153`

---

## Claim 12: "One answers file: the first line that names ID (ges_names), or continues one (the next lines up to a blank one or one starting with a question ID), and does not read ok, as its line number; fenced lines too."

**Location:** `scripts/lib/git-exec-state.sh:159-160`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the continuation and fence behaviour; does not establish that a continuation ends at a hyphenless `Q002…` line (it does not, since the reset tests `^Q-` after folding; that only declines more).
**Legibility-target:** for-orchestrator-synthesis

`:163-167`: `{ sub(/\r$/, ""); fence($0); t = $0; sub(/^[ \t]*(- )?/, "", t) }` (fence's return is ignored, so fenced lines are read), `pend && (t ~ /^[ \t]*$/ || ges_ids(t) ~ /^Q-[0123456789]+/) { pend = 0 }`, `ges_names($0) { pend = 1 }`, `pend && !bad && !reads_ok($0) { bad = NR }`. E1 test 7 asserts a continuation line (`Q-001: seen\nbut revert it first` → line 2), a fenced line (→ line 2), and the end at another ID (`Q-001: seen\nQ-002: [2]` → baseline written).

**Evidence:** `scripts/lib/git-exec-state.sh:162-167`, `test/scripts/git-exec-state.bats:181-185`

---

## Claim 13: "Candidates: git log -G, the non-merge commits whose diff adds or removes a "### ID" heading line … Merges are not listed: an entry that only a merge's own conflict resolution added is not found"

**Location:** `scripts/lib/git-exec-state.sh:180-183`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers git 2.39.5's default (no merge diffs in `git log -G`); does not establish behaviour under a git whose log default `--diff-merges` differs.
**Legibility-target:** for-orchestrator-synthesis

`:185` `git log --no-textconv --no-ext-diff --format=%H -G"^### $GES_ID([[:blank:]]|\$)" "$MAIN_SHA" -- …`, with no `-m`/`--diff-merges`. In E6, a merge whose conflict resolution alone adds `### Q-001 · x` is not listed. Output: `-G hits:` followed by nothing, exit 0. The parent test (`:190`, `for p in $ps ""; do … ges_at "$p" … [[ -z "$GES_OUT" ]] || break; done`) makes a one-commit move (a parent holds it) not a filing, as the comment says. E1 test 6 covers the archive move (`:161-163`).

**Evidence:** `scripts/lib/git-exec-state.sh:184-193`, `.../fc3/mg.out`

---

## Claim 14: "ges_baseline ID DIR: write the baseline only when entry ID is ANSWERED on main's commit"

**Location:** `scripts/lib/git-exec-state.sh:207`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every path to the write at :250-251 for the header Status; does not establish behaviour under a hostile author (S1, out of scope) or under a future rewording of check_answer's rows (which refuses).
**Legibility-target:** for-orchestrator-synthesis

The only write is at `:250-251`. It is reached only past `:233-234`: `grep -qx $'S\tANSWERED' <<<"$a" || { ges_refuse "$1 is not marked ANSWERED …"; return; }`. Here `$a` is GES_ENTRY_AWK's output for the one questions file holding the entry at MAIN_SHA (`:225-231`). An L/H/E record cannot equal `S	ANSWERED` (they start `L`, `H`, `E`), and only one S is emitted (`hdr` is set once). E2 shows S agrees with ANSWER_AWK's answered test on 24 shapes. In E5 the iteration-3 lib writes a baseline for an entry whose header is OPEN while a fenced and a later Needs line read ANSWERED (row 17 conflict): `baseline written: b2c3e6…`. HEAD refuses (`ok 1 R2 probe`).

**Evidence:** `scripts/lib/git-exec-state.sh:215-253`, `.../fc3/r2-old.out`, `.../fc3/r2-new.out`, `.../fc3/probe1.log`

---

## Claim 15: "check_answer's conflict rows 17 to 19 (two sources reading different options) go on to that reading; 18 and 19 arise only for an ANSWERED entry."

**Location:** `scripts/lib/git-exec-state.sh:210-211`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers rows 17-19's wording against the arms and their preconditions in check_answer; does not establish that no other check_answer skip text matches an arm, except by the analysis below (rows 12, 16 and 20 were checked; they do not match unless a crafted REC or path is involved, which S1 places out of scope).
**Legibility-target:** for-orchestrator-synthesis

Row 18 is `if [[ "$hit" =~ ^(keep|drop|done)$ && … ]]; then echo "skip $a: its entry in $where reads $hit but $p:$l, a bare $a: line, has $t on its next line"` (`dev-cycle-read.sh:1489-1491`). Row 19 is `[[ -n "$src" && "$hit" != open && … ]]` (`:1494`). Both need `hit` other than open, i.e. ANSWERED (`answered = (v == "ANSWERED")` → `!answered ? "open"`, `:1208`, `:1229`). Row 17 (`elif [[ "$res" != "$fr" ]]; then echo "skip $a: $src reads $fr but $p:$l reads $res"`, `:1487`) has no such test. That is why `:232-234` re-reads the Status.

**Evidence:** `scripts/lib/git-exec-state.sh:217-234`, `scripts/lib/dev-cycle-read.sh:1478-1502`

---

## Claim 16: "check_answer's row 17 skips before its open test, so the Status is read here too, from the header (GES_ENTRY_AWK's S)."

**Location:** `scripts/lib/git-exec-state.sh:232`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers row 17 for an open entry with an Opened: date; does not establish the order for other skip rows (not claimed).
**Legibility-target:** for-orchestrator-synthesis

In check_answer the row-17 `echo "skip …"; return` (`dev-cycle-read.sh:1487`) sits in the ANS_ROWS loop, before the final `if [[ -n "$src" && "$hit" == open ]]; then echo "$fr $a from $src"` (`:1502`). E1 test 7 (`:193-195`) and E5 assert that an OPEN entry under row 17 refuses `not marked ANSWERED`.

**Evidence:** `scripts/lib/dev-cycle-read.sh:1478-1502`, `test/scripts/git-exec-state.bats:193-202`, `.../fc3/r2-new.out`

---

## Claim 17: "PATHS being GATE_CODE's … `scripts/build-loop.sh … devcontainer-config/cc-exit-scan.sh devcontainer-config/cc-gitdir.sh` … the installer runs only after all eleven checks counted (the `cd`, the tip, PATHS' eight and the installer)"

**Location:** `skills/dev-cycle/SKILL.md:301-327`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the count arithmetic and that the paths match GATE_CODE; does not establish the paste's behaviour when run (host-only).
**Legibility-target:** for-orchestrator-synthesis

PATHS lists 8 entries. 1 (cd) + 1 (tip) + 8 + 1 (`devcontainer-config/install.sh`) = 11, and the paste reads `case "$n" in 11) ./devcontainer-config/install.sh;; *) echo "release refused: $n of 11 checks passed"`. GATE_CODE (`scripts/lib/dev-cycle-read.sh:1064`) is `^scripts/(build-loop|d6|dev-cycle|questions)\.sh$|^scripts/lib/|^skills/dev-cycle/|^devcontainer-config/cc-(exit-scan|gitdir)\.sh$`, which matches these 8 paths. The SKILL.md copy at line 918 is the same string.

**Evidence:** `skills/dev-cycle/SKILL.md:301`, `skills/dev-cycle/SKILL.md:321-327`, `skills/dev-cycle/SKILL.md:918`, `scripts/lib/dev-cycle-read.sh:1064`

---

## Claim 18: "it tells the owner to accept with `seen` in session, or `Q-NNN: [1]` or `Q-NNN: keep` in an answers file … The baseline mode accepts only when every non-blank line added to the entry since the commit that filed it reads `seen`, `[1]` or `keep` (optionally after `- ` and `Q-NNN:`, or before the `(from PATH:LINE)` of a file answer's close), and so does every answers-file line naming the ID or continuing one"

**Location:** `skills/dev-cycle/SKILL.md:447`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the accept condition as the skill states it and the owner instruction's routes; does not establish the looser shapes reads_ok also accepts (leading blanks, any case), which the sentence does not exclude.
**Legibility-target:** for-orchestrator-synthesis

E1 test 6 shows session `Q-001: seen` accepted. E1 test 7 (`:186-188`) shows a file `Q-001: [1]` with the cycle's `Q-001: [1] (from docs/human-author/answers-12-9-26.txt:1)` close accepted. The quoted condition matches reads_ok (Claim 6) and GES_FILE_AWK (Claim 12).

**Evidence:** `skills/dev-cycle/SKILL.md:447`, `scripts/lib/git-exec-state.sh:116-123`, `test/scripts/git-exec-state.bats:134-138`, `test/scripts/git-exec-state.bats:186-188`

---

## Claim 19a: "When `--check-answer` reads the open entry from an answers file (`keep Q-NNN from PATH:LINE`) and that line, after an optional `- `, reads `Q-NNN: [1]` or `Q-NNN: keep` and nothing more, close it as step 7 closes a file answer"

**Location:** `skills/dev-cycle/SKILL.md:447`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers that every line this close admits, and the close line step 7 writes, read ok to the baseline mode; does not establish the converse (Claim 19b).
**Legibility-target:** for-orchestrator-synthesis

`Q-NNN: [1]` and `Q-NNN: keep`, with or without `- `, read ok (E3: `[  - Q-001: [1]  ] -> flags: []`). Step 7's close writes `Q-NNN: [N] (from PATH:LINE)` (`skills/dev-cycle/SKILL.md:1010`), and N is 1 for keep. That reads ok (E3: `[Q-001: [1] (from docs/human-author/answers-x.txt:3)] -> flags: []`). E1 `:186-188` ends in `baseline written`.

**Evidence:** `skills/dev-cycle/SKILL.md:1006-1011`, `.../fc3/probe2.log`, `test/scripts/git-exec-state.bats:186-188`

---

## Claim 19b: "any other file answer (`Q-NNN: 1`, `keep, fine`, or a `seen`, which reads `unrecognized`) would decline, so it stays open"

**Location:** `skills/dev-cycle/SKILL.md:447`
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers how GES_FILE_AWK and GES_ADDED_AWK read the file answers the sentence lists, plus case and blank variants; does not establish any accept of an objection: the error runs the conservative way (lines kept open that would accept), so the cost is an unneeded open entry, not a wrong baseline.
**Legibility-target:** for-author

`Q-NNN: 1` and `keep, fine` do decline (E3: `flags: [1]`). A file `Q-001: seen` does not: E3 gives `[Q-001: seen] -> GES_FILE_AWK flags: []`. With the entry answered `seen` in session, the bats suite's own case `printf 'Q-001: seen\nQ-002: [2]\n…'` ends in `baseline written` (`test/scripts/git-exec-state.bats:183-185`, E1 ok). The same holds for other lines this close excludes: `Q-001: KEEP`, `q-001: keep`, and `  - Q-001: [1]  ` all read ok (E3). The listed `seen` does not decline. It reads `unrecognized` to `--check-answer`, so step 7 cannot close it (`An unrecognized answer … stay[s] open`, `SKILL.md:1012`), and the baseline mode refuses it as `not marked ANSWERED`. Precise version: "any other file answer stays open: `Q-NNN: 1` or `keep, fine` would decline; a `seen` reads `unrecognized`, which step 7 does not close; case or spacing variants are left for the owner to restate."

**Evidence:** `skills/dev-cycle/SKILL.md:447`, `skills/dev-cycle/SKILL.md:1006-1013`, `scripts/lib/git-exec-state.sh:116-123`, `scripts/lib/git-exec-state.sh:162-167`, `test/scripts/git-exec-state.bats:183-185`, `.../fc3/probe2.log`

---

## Claim 20: "So a day's file holds iterations past UTC midnight (before it, east of UTC), because the file takes the local date and the branch name UTC"

**Location:** `skills/dev-cycle/SKILL.md:1268-1269`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers consistency with the skill's own date rules (record `date +%F` local, `:1263`; branch `DATE-HHMM` UTC, `:417`); does not establish what the scripts that name branches actually emit.
**Legibility-target:** for-orchestrator-synthesis

`:1262-1263`: "dated as the digest dates (`date +%F`, local time; the branch name's DATE-HHMM is UTC)". `:417`: "`WTB/wt-dev-cycle-DATE-HHMM` (UTC time…)". West of UTC the local date lags the UTC date, so a local-dated file holds iterations whose branch dates are the next UTC day. East of UTC it is the reverse. The sentence follows from these.

**Evidence:** `skills/dev-cycle/SKILL.md:417`, `skills/dev-cycle/SKILL.md:1262-1269`

---

## Claim 21: GATE_CODE copy in SKILL.md "a test holds this copy to it"

**Location:** `skills/dev-cycle/SKILL.md:918`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers string identity of the copy with the lib's GATE_CODE at HEAD; does not establish that the holding test ran in this pass.
**Legibility-target:** for-orchestrator-synthesis

The SKILL.md copy `^scripts/(build-loop|d6|dev-cycle|questions)\.sh$|^scripts/lib/|^skills/dev-cycle/|^devcontainer-config/cc-(exit-scan|gitdir)\.sh$` is identical to `scripts/lib/dev-cycle-read.sh:1064`. The build-loop.sh header (`scripts/build-loop.sh:573-577`) adds `devcontainer-config/cc-exit-scan.sh and cc-gitdir.sh` to its prose list.

**Evidence:** `skills/dev-cycle/SKILL.md:918`, `scripts/lib/dev-cycle-read.sh:1064`, `scripts/build-loop.sh:573-577`

---

## Claim 22: "tested with check_answer's row 17 (fails on the old lib: baseline written)"

**Location:** commit 66fbc237 message (R2 bullet)
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the R2 test snippet under the parent commit's lib and under HEAD's; does not establish the full bats file under the old lib (its A18 cases would fail first for an unrelated reason).
**Legibility-target:** for-orchestrator-synthesis

E5 under `66fbc237^`'s lib: `not ok 1 R2 probe … # baseline written: b2c3e60d28a2…`. Under HEAD: `ok 1 R2 probe`.

**Evidence:** `test/scripts/git-exec-state.bats:196-202`, `.../fc3/r2-old.out`, `.../fc3/r2-new.out`

---

## Claim 23: "Text beside the Status field declines."

**Location:** commit 66fbc237 message (R2 bullet)
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers text in a separate " · " field after Status; does not establish text inside the Status value itself, which refuses (`not marked ANSWERED`) rather than declines.
**Legibility-target:** for-orchestrator-synthesis

E1 test 6: `sed -i 's/\*\*Status:\*\* OPEN/**Status:** ANSWERED · no, revert this/'` then `[[ "$output" == "declined: "*"questions.md:4, "* ]]` (`test/scripts/git-exec-state.bats:150-151`) passes. E4 gives `added-rule=[4]` for the same shape.

**Evidence:** `test/scripts/git-exec-state.bats:150-151`, `.../fc3/probe3.log`, `.../fc3/bats.out`

---

## Claim 24: "A18: an answers-file line naming the ID without its hyphen, or with blanks for it (Q001, q 001), is read (declines more); tested."

**Location:** commit 66fbc237 message (A18 bullet)
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the two bats shapes; the "declines more" part is Claim 7.
**Legibility-target:** for-orchestrator-synthesis

`test/scripts/git-exec-state.bats:179` `obj 'Q001: [2]' 1` and `:180` `obj 'see q 001 first' 1` both assert `declined:`. E1 passes.

**Evidence:** `test/scripts/git-exec-state.bats:179-180`, `.../fc3/bats.out`

---

## Claim 25: "Size: 752 code lines against main"

**Location:** commit 66fbc237 message
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers pr-prep step 1a's command against main's current tip (merge-base 4d7dacc0) at 66fbc237 and at HEAD; does not establish the count against a different BASE.
**Legibility-target:** for-orchestrator-synthesis

E7 prints `752` for both 66fbc237 and HEAD, using the command quoted at `workflows/pr-prep.md:90-92`. That is under the 800 re-check limit.

**Evidence:** `workflows/pr-prep.md:86-92`, E7 (command and output above)

---

## Claim 26: Research section 8, rule 1: "the entry's header, the first unfenced line starting `**Needs:**` (the line `check_answer` reads), has `ANSWERED` as its last `**Status:** ` field, trimmed … a fenced or later Needs line is never read as the Status (iteration 4, R2)."

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:175`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** As Claims 8, 14 and 15.
**Legibility-target:** for-orchestrator-synthesis

The same mechanism as `scripts/lib/git-exec-state.sh:139-142` and `:233` (quoted in Claims 8 and 14). E2 cases 6-7 (a fenced or later Needs line set to ANSWERED, header OPEN) give `S	OPEN`.

**Evidence:** `scripts/lib/git-exec-state.sh:139-142`, `scripts/lib/git-exec-state.sh:233`, `.../fc3/probe1.log`

---

## Claim 27: Research section 8, rule 2 (added lines, multiset, header Status left out, "text beside the Status field included", "Fenced lines and the heading line count")

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:176`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the rule's statements against GES_ENTRY_AWK/GES_ADDED_AWK; the "any other edit to the header" breadth carries Claim 9's small exceptions (moving the Status field, blanks before it), which add no line and accept nothing.
**Legibility-target:** for-orchestrator-synthesis

L records include fenced and heading lines (`:136` `if (inside) o[++n] = "L\t" NR "\t" $0`; `:143` `{ o[++n] = "L\t" NR "\t" $0 }`, which f does not guard). E1 test 6 asserts that a rewritten heading declines at line 3 and a rewritten filed line at line 4. The listed decline shapes are in the bats loop at `:127-130`.

**Evidence:** `scripts/lib/git-exec-state.sh:132-158`, `test/scripts/git-exec-state.bats:124-153`

---

## Claim 28: Research section 8, rule 3 (answers-file lines naming the ID, hyphen folding and optional, continuation, bare `ID:` declines)

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:177`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** As Claims 7 and 12.
**Legibility-target:** for-orchestrator-synthesis

See Claims 7 and 12 for the quoted code. E3 shows a bare `Q-001:` flagged at line 1. E1 `:174` asserts it too.

**Evidence:** `scripts/lib/git-exec-state.sh:116-123`, `scripts/lib/git-exec-state.sh:162-167`, `.../fc3/probe2.log`

---

## Claim 29: "Status line: normalised on both sides, so an entry filed already ANSWERED reports "no line added" rather than naming the Needs line."

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:198`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the mechanism wording and the stated outcome; does not establish anything beyond the header line.
**Legibility-target:** for-author

The outcome holds (E1 `:141-144`: filed already ANSWERED → `declined: no line added`). "Normalised" is the iteration-3 mechanism, though: GES_ADDED_AWK used to rewrite any `**Needs:** … **Status:** ANSWERED` line to OPEN (`git show 66fbc237`, removed line `if (k ~ /^\*\*Needs:\*\* .*\*\*Status:\*\* ANSWERED[ \t]*$/) sub(/ANSWERED[ \t]*$/, "OPEN", k)`). Now only the header's last Status field is left out of its L record (`scripts/lib/git-exec-state.sh:141`), as rule 2 on line 176 already says. Precise version: "Status field: the header's last one is left out of its line on both sides, so …".

**Evidence:** `scripts/lib/git-exec-state.sh:141`, `test/scripts/git-exec-state.bats:141-144`, `git show 66fbc237 -- scripts/lib/git-exec-state.sh`

---

## Claim 30: "`LABEL_AWK` … is reverted … main's `ANSWER_AWK` stays as it was. `GES_SEEN_OPT`, `GES_SEEN_AWK` and `ges_objection` are gone"

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:197`
**Type:** Staleness / Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the branch diff of dev-cycle-read.sh and a repo grep outside docs/; does not establish anything about docs/ mentions (historical text).
**Legibility-target:** for-orchestrator-synthesis

`git diff refs/heads/main...HEAD -- scripts/lib/dev-cycle-read.sh` changes only GATE_CODE and comment lines, so ANSWER_AWK is unchanged. `rg -n 'GES_SEEN_OPT|GES_SEEN_AWK|ges_objection|LABEL_AWK' --glob '!docs/**'` returns nothing (paraphrased — no quote available because the claim is about absence: no matching grep results).

**Evidence:** `scripts/lib/dev-cycle-read.sh:1056-1068`, `scripts/lib/dev-cycle-read.sh:1160-1166`, `scripts/lib/dev-cycle-read.sh:1371-1372`

---

## Claim 31: "A CRLF file is read, its line-end CRs dropped, as every reader drops them."

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:199`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers GES_ENTRY_AWK and GES_FILE_AWK; does not establish a CR inside a line (FENCE_AWK refuses it, as the same sentence says).
**Legibility-target:** for-orchestrator-synthesis

Both programs strip the CR before FENCE_AWK's `index(l, "\r")` refusal sees it: `scripts/lib/git-exec-state.sh:133` `{ sub(/\r$/, "") }` and `:163` `{ sub(/\r$/, ""); fence($0); …`. E2 case 3 (`ANSWERED\r\n`) gives `S	ANSWERED`.

**Evidence:** `scripts/lib/git-exec-state.sh:133`, `scripts/lib/git-exec-state.sh:163`, `scripts/lib/dev-cycle-read.sh:304-306`, `.../fc3/probe1.log`

---

## Claim 32: "An ID that differs only in its digits' script (full-width digits), or is written with a leading zero added or dropped, is not read in answers files (`check_answer` does not read them either)."

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:206`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers ges_names and ANSWERS_FILE_AWK/check_answer's exact ID compare; does not establish a test (none exists).
**Legibility-target:** for-orchestrator-synthesis

ges_names compares `"Q-" substr(t, 2) == id` with ASCII digits only (`:121-122`), so `Q-01` ≠ `Q-001`. Full-width digit bytes are folded to `-` by `gsub(/(-|[\200-\377])+/, "-", l)` (`:120`), so no `[0-9]+` follows. check_answer keeps a row only when `[[ "$id" == "$a" ]]` (`dev-cycle-read.sh:1474`), and ANSWERS_FILE_AWK matches `^Q-[0123456789]+:`.

**Evidence:** `scripts/lib/git-exec-state.sh:120-122`, `scripts/lib/dev-cycle-read.sh:1248-1256`, `scripts/lib/dev-cycle-read.sh:1472-1475`

---

## Claim 33: "An answers file's `seen` reads `unrecognized` to `--check-answer`, so the cycle leaves the entry open and no baseline follows. The skill's 7c line has the cycle close a file answer only when its line reads exactly `Q-NNN: [1]` or `Q-NNN: keep` (what this rule accepts), and name any other"

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:209`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the open-entry route for a file `seen` and that the closable lines are accepted lines; does not establish the converse (the rule also accepts lines the close leaves open: see Claim 19b, where the skill, not this residual, says they decline).
**Legibility-target:** for-orchestrator-synthesis

OPTION_AWK reads `seen` as `unrecognized` (`dev-cycle-read.sh:1176` `if (!match(s, /^(1|2|3|keep|drop|done)/)) return "unrecognized"`). Step 7 closes only keep, drop or done (`SKILL.md:1008-1012`). An open entry refuses at `scripts/lib/git-exec-state.sh:220`/`:233`. That `[1]`/`keep` lines are accepted is Claim 19a.

**Evidence:** `scripts/lib/dev-cycle-read.sh:1170-1185`, `skills/dev-cycle/SKILL.md:1006-1013`, `scripts/lib/git-exec-state.sh:218-234`, `.../fc3/probe2.log`

---

## Claims Requiring Attention

### Incorrect
- **Claim 19b** (`skills/dev-cycle/SKILL.md:447`): "any other file answer (`Q-NNN: 1`, `keep, fine`, or a `seen` …) would decline". A file `seen` (and `KEEP`, `q-001: keep`, an indented `- Q-001: [1]`) reads ok to GES_FILE_AWK, and the suite's own case at `git-exec-state.bats:183-185` writes a baseline with a file `Q-001: seen`. `seen` stays open because step 7 cannot close an `unrecognized` answer, not because it would decline. This is conservative, so nothing is wrongly accepted. Reword as Claim 19b's precise version.

### Mostly Accurate
- **Claim 2** (`scripts/dev-cycle.sh:91-92`): "once Q-NNN is ANSWERED seen, [1] or keep" leaves out that every added line and every answers-file line naming the ID must read ok.
- **Claim 9** (`scripts/lib/git-exec-state.sh:127-128`): "any other edit to the header does [add a line]" has exceptions: moving the Status field, blanks before it, or an edit to the Status value (which refuses instead). None accepts objection text.
- **Claim 29** (`docs/working/research-2026-12-07-git-exec-state-c2.md:198`): "Status line: normalised on both sides" describes iteration 3's ANSWERED→OPEN rewrite. Now the header's last Status field is left out of its line. The outcome holds.

### Unverifiable
- None.

## Goal-Alignment Note
- Success criterion (restated verbatim): a code-fact-check report saved to /workspace/.worktrees/wt-2026-12-09-git-exec-state-accept-rule/docs/reviews/code-fact-check-report-2026-12-14-git-exec-state-accept-rule-final3-r3.md, with a `Commit: 486b3096` line at the top, in the skill's format.
- Answered: all ten fcbrief items. Item 1 is Claims 8, 9 and 26; 2 is Claim 10; 3 is Claim 7; 4 is Claims 5 and 15; 5 is Claim 14 (executed, old lib versus new); 6 is Claim 4; 7 is Claims 18, 19a and 19b; 8 is Claims 22-25; 9 is Claims 26-33; 10 is Claims 1-3, 11-13, 16, 17, 20 and 21. On the convergence question (any remaining copy whose breadth accepts more than check_answer/ANSWER_AWK): none found. Every copy checked (heading, entry end, quoted, header Status, answers-file naming, continuation) is equal to or stricter than ANSWER_AWK/ANSWERS_FILE_AWK. The one breadth gap runs the other way: the skill's close rule is narrower than what the baseline accepts (Claim 19b).
- Out of scope: GES_PERL's worktree-drop and hashing details beyond the cited tests, the cc-exit-scan.sh walk internals beyond the tag-mode comment, docs/working/research-2026-12-09-git-exec-state-accept-rule.md's Review and Size lines (per shared.md), and hostile-author shapes (S1), such as a crafted REC or path text matching an arm.
- Escalate: none blocking. Claim 19b is a one-sentence doc fix in skills/dev-cycle/SKILL.md:447, and the error runs in the conservative direction.
