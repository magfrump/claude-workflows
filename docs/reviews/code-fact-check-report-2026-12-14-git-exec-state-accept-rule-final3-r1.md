Commit: 486b3096

# Code Fact-Check Report

**Repository:** claude-workflows (worktree /workspace/.worktrees/wt-2026-12-09-git-exec-state-accept-rule, branch feat/git-exec-state-accept-rule)
**Scope:** `git diff refs/heads/main...HEAD -- . ':!docs/reviews'` at 486b3096 (13 files), with the fcbrief's ten focus claims; commit messages 66fbc237 and 486b3096
**Checked:** 2026-12-14
**Total claims checked:** 24
**Summary:** 18 verified, 4 mostly accurate, 0 stale, 2 incorrect, 0 unverifiable

Hallucination-pattern log (`docs/reviews/hallucination-patterns.md`) read first. The closest logged class is test or line counts in commit messages (patterns at lines 28, 30, 33). Commit 66fbc237's only count is "Size: 752", which re-counts exactly (Claim 24). No claim matched a logged pattern. No fabrication was found, so the log is not updated.

Execution provenance (all runs used `timeout` and finished; no process remains):
- E1 (full suite at HEAD): `timeout 900 bats test/scripts/git-exec-state.bats`, cwd `/workspace/.worktrees/wt-2026-12-09-git-exec-state-accept-rule`, 2026-12-15T00:00:27Z to 00:01:06Z UTC, exit 0, 12/12 ok. Output: `/tmp/claude-1000/s/793368012320/scratchpad/2026-12-09-git-exec-state-accept-rule/fc1/bats-head.txt`
- E2 (R2 case against the pre-fix lib): `git archive 486b3096` extracted to `fc1/old`, with `scripts/lib/git-exec-state.sh` replaced by `66fbc237^`'s. Two A18 lines were removed from test 7 (they fail first on the old lib) to give `test/scripts/r2only.bats`. Then `timeout 600 bats -f 'answers-file line naming' test/scripts/r2only.bats`, cwd `fc1/old`, 2026-12-15T00:01:28Z, exit 1. Outputs: `fc1/bats-oldlib-r2.txt`; the unmodified test's run is `fc1/bats-oldlib.txt` (exit 1 at the A18 `Q001: [2]` case: "baseline written").
- E3 (awk-level comparison of GES_ENTRY_AWK with ANSWER_AWK, 21 entry shapes): `timeout 60 bash fc1/probe1.sh`, cwd `fc1`, 2026-12-15T00:01Z, exit 1. The exit 1 comes from the last case's empty `grep`, which is expected. Output was shown inline and reproduces with the same command; the script is `fc1/probe1.sh`.
- E4 (re-filing scenario, end to end through `scripts/dev-cycle.sh`): `timeout 300 bash fc1/probe2.sh`, cwd `fc1`, 2026-12-15T00:01:45Z, exit 0. Output: `fc1/probe2.txt`
- E5 (GES_FILE_AWK against ANSWERS_FILE_AWK, 19 answers-file shapes): `timeout 60 bash fc1/probe3.sh`, cwd `fc1`, exit 0, 2026-12-15T00:02Z. Output: `fc1/probe3.txt`
- E6 (size): `git diff --numstat main...<c> -- ':(top)' ':(top,exclude)docs/' ':(top,exclude)runs/' ':(top,exclude,glob)test/skills/*/output/**' | awk '{ n += $1 + $2 } END { print n+0 }'` for c = 66fbc237 and 486b3096, cwd the worktree, 2026-12-15T00:00:25Z, exit 0. Output was inline: `752` and `752`; merge base 4d7dacc0.

(`fc1` = `/tmp/claude-1000/s/793368012320/scratchpad/2026-12-09-git-exec-state-accept-rule/fc1`.)

---

## Claim 1: "Tag mode (git_exec_snapshot's third argument "tags"; the dev-cycle digest's section 7c, scripts/lib/git-exec-state.sh, is its one user, and the launcher never sets it) … Off, the records and the walk are as before."

**Location:** `devcontainer-config/cc-exit-scan.sh:180-193`
**Type:** Architectural / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the callers that pass `tags` and the claim that untagged output equals tagged output with the tag fields removed, for the bats fixture. Does not establish that this equality holds for every repository shape outside that fixture.
**Legibility-target:** for-orchestrator-synthesis

The only caller that passes `tags` is `scripts/lib/git-exec-state.sh:63`: `git_exec_snapshot "$ws" "$ws" tags config "$HOME/.gitconfig" …`. The launcher's calls pass no third argument: `devcontainer-config/cc-isolated.sh:938` `git_before="$(git_exec_snapshot "$ws" "$lws" 2>"$snap_err")"`, and `cc-exit-scan.sh:1341` `after="$(git_exec_snapshot "$ws" "$lws" 2>"$errf")"`. Bats test 8 diffs the plain snapshot against the tagged one with the extra fields stripped and gets no difference. It also checks that a misspelt mode (`tag`) is refused (`test/scripts/git-exec-state.bats:209-216`). E1 passed it.

**Evidence:** `scripts/lib/git-exec-state.sh:63`, `devcontainer-config/cc-isolated.sh:938`, `devcontainer-config/cc-exit-scan.sh:1341`, `test/scripts/git-exec-state.bats:209-216`, E1 `fc1/bats-head.txt`

---

## Claim 2: Rule 1: "the entry's header, the first unfenced line starting `**Needs:**` (the line `check_answer` reads), has `ANSWERED` as its last `**Status:** ` field, trimmed … a fenced or later Needs line is never read as the Status (iteration 4, R2)."

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:175`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the header and Status reading in GES_ENTRY_AWK compared with ANSWER_AWK, over 21 entry shapes (E3) and the R2 bats case (E1, E2). Does not establish what check_answer reads as the answer: see Claim 5.
**Legibility-target:** for-orchestrator-synthesis

GES_ENTRY_AWK takes only the first unfenced, in-entry Needs line: `!f && !hdr && /^\*\*Needs:\*\*/ { hdr = 1; m = split($0, fld, " · ") …` (`scripts/lib/git-exec-state.sh:139-142`; the program runs to its END at `:145`, read). ANSWER_AWK has the same shape: `!header && /^\*\*Needs:\*\*/ { header = 1; … n = split($0, fld, " · ")` (`scripts/lib/dev-cycle-read.sh:1199-1207`). E3 fed the same input to both programs. The two agreed on every shape that has an entry. Shapes tested: Status as a middle field; two Status fields in both orders (the last one counts in both); a doubled blank after the label (` ANSWERED`, open in both); trailing tab; CRLF; text inside the field (open in both); a fenced Needs line first; a later Needs line; a Needs line after `####`; an indented, lower-case or NBSP-separated Needs line (none of them a header in either program). E2: before the fix, the R2 case wrote "baseline written". E1: at HEAD it refuses.

**Evidence:** `scripts/lib/git-exec-state.sh:132-145`, `scripts/lib/dev-cycle-read.sh:1188-1224`, E3 `fc1/probe1.sh`, E2 `fc1/bats-oldlib-r2.txt`, E1 `fc1/bats-head.txt`

---

## Claim 3: Rule 2: "The header's last Status field is left out of its line on both sides, so marking the entry answered adds no line, while any other edit to the header (text beside the Status field included) is an added line. Fenced lines and the heading line count."

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:176`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the header's L record, the heading's L record and fenced lines as L records. Does not establish that a filed line which was deleted declines; the doc lists that as a residual, and the code does not decline it.
**Legibility-target:** for-orchestrator-synthesis

The header's L record rebuilds the line without field `last`: `for (i = 1; i <= m; i++) if (i != last) k = k (k == "" ? "" : " · ") fld[i]` (`scripts/lib/git-exec-state.sh:141`). Other in-entry lines are recorded whether fenced or not: `{ o[++n] = "L\t" NR "\t" $0 }` (`:143`). The heading is recorded too (`:136`). In E3, the "two" shape gives `L 4 **Needs:** fyi · **Status:** OPEN`, so a second Status field appended later is an added line. Bats test 6 passes for `· no, revert this` beside the Status field (declined at `questions.md:4`) and for a rewritten heading (declined at `:3`) (`test/scripts/git-exec-state.bats:147-150`; E1).

**Evidence:** `scripts/lib/git-exec-state.sh:136-143`, `test/scripts/git-exec-state.bats:147-150`, E1, E3

---

## Claim 4: Rule 3: answers-file lines naming the ID "(any case, each run of hyphens and non-ASCII bytes folded to one `-` … and the hyphen optional, so `Q001` and `Q 001` count)", and continuing lines, must read ok; "A bare `ID:` line reads nothing, so it declines."

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:177`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers ges_names, ges_ids and the continuation rule in GES_FILE_AWK. Does not establish that IDs with leading zeros or full-width digits are read; the doc lists both as residuals, and E5's `Q-0001: [2]` is not flagged.
**Legibility-target:** for-orchestrator-synthesis

`function ges_ids(l) { l = toupper(l); gsub(/(-|[\200-\377])+/, "-", l); return l }` and `while (match(s, /Q[- \t]*[0123456789]+/)) { … gsub(/[- \t]/, "", t); if ("Q-" substr(t, 2) == id) return 1 …` (`scripts/lib/git-exec-state.sh:120-122`). Bats test 7 covers `q-001`, U+2011, a soft hyphen, `Q001`, `see q 001`, a continuation line, a fenced line and a bare `Q-001:` line (`test/scripts/git-exec-state.bats:171-183`; E1). E5 adds `Q-001 [2]` and `Q-001 — [2]`, both flagged.

**Evidence:** `scripts/lib/git-exec-state.sh:116-123,162-167`, `test/scripts/git-exec-state.bats:171-183`, E1, E5 `fc1/probe3.txt`

---

## Claim 5: "Newest filing, not oldest: an ID re-filed after a deletion, or moved between the questions files in two commits, counts from its latest filing; the cost is that a pre-filled answer in a re-filing adds nothing, which declines (rule 2 asks for an added line)."

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:191`
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the consequence the doc states for a pre-filled answer in a re-filed entry. Does not establish how often a two-commit move happens in practice (the archive step is one commit).
**Legibility-target:** for-author

"Adds nothing" is true. "Which declines" holds only until any line that reads ok is added after the re-filing. After that, the pre-filled objection sits in the filed copy, so GES_ADDED_AWK subtracts it (`FNR == NR { c[t]++; next }` / `c[t] > 0 { c[t]--; next }`, `scripts/lib/git-exec-state.sh:153-154`), and the baseline is written even though `check_answer` reads the objection. The first case arm lets that happen: `"keep $1"|"done $1"|"drop $1"|"unrecognized $1") ;;` (`:219`). E4 ran this sequence on main:
1. Q-001 filed OPEN.
2. `Q-001: [2]` added and the entry marked ANSWERED (result: `declined:`).
3. The entry removed from questions.md in one commit and added to questions-archive.md in the next (result: `declined: no line added`).
4. `Q-001: seen` appended.

After step 4, `--check-answer Q-001` printed `drop Q-001` and `--git-exec-baseline Q-001` printed `baseline written: dbf0ac74…` (`fc1/probe2.txt`). An accurate version would say: a pre-filled answer in a re-filing is never read, so the entry declines only until a `seen`, `[1]` or `keep` line is added; the baseline mode does not compare check_answer's reading (`drop`, `done`) with the rule.

**Evidence:** `scripts/lib/git-exec-state.sh:150-158,184-193,215-240`, E4 `fc1/probe2.txt`

---

## Claim 6: "The skill's 7c line has the cycle close a file answer only when its line reads exactly `Q-NNN: [1]` or `Q-NNN: keep` (what this rule accepts)"

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:209`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers whether the lines the skill closes are lines GES_FILE_AWK accepts. Does not establish the skill's own wording (Claims 19a and 19b).
**Legibility-target:** for-author

The line itself is accepted: E5 shows `Q-001: [1]`, `- Q-001: keep` and `Q-001: KEEP` all unflagged. The rule also accepts more than these, for example `  Q-001: [1]` with leading blanks and `Q-001:[1]` (E5). However, the rule reads continuation lines as well: `Q-001: [1]` followed by `thanks` on the next line is flagged at line 2 (E5), while check_answer reads `keep` from it. A close the skill allows can therefore still end in `declined:`. That outcome fails safe. Precise version: "only when its line reads exactly … (a line this rule accepts, unless a continuation line follows it)".

**Evidence:** `scripts/lib/git-exec-state.sh:162-167`, E5 `fc1/probe3.txt`

---

## Claim 7: "--git-exec-baseline  write section 7c's baseline (lib/git-exec-state.sh; its only write) once Q-NNN is ANSWERED seen, [1] or keep on the default branch with the current hash."

**Location:** `scripts/dev-cycle.sh:91-92`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the help text's summary of when the write happens and its exit and usage lines (`:91-92`, `:111`, `:145-146`). Does not establish the "only write" part beyond bats test 9's snapshot of `.git` and `$HOME`.
**Legibility-target:** for-author

The rule is about added lines, not about the answer check_answer reads. E4 wrote the baseline while `--check-answer` read `drop Q-001` (Claim 5). The usage check holds: `[[ $# -eq 2 && "${2:-}" =~ ^Q-[0-9]+$ ]] || { echo "$1 needs one Q-NNN" >&2; exit 1; }` (`scripts/dev-cycle.sh:145-146`). Bats test 9 checks that only `cw-git-exec-state` changes. Precise version: "once Q-NNN is ANSWERED and every line added since filing reads seen, [1] or keep".

**Evidence:** `scripts/dev-cycle.sh:91-92,111,145-146,234-238`, E4 `fc1/probe2.txt`, `test/scripts/git-exec-state.bats:241-249`

---

## Claim 8: "lib/git-exec-state.sh's GES_ENTRY_AWK copies the heading rule, entry end, the "quoted" refusal and the header line's Status field (ges_baseline reads only that one)"

**Location:** `scripts/lib/dev-cycle-read.sh:1163-1165`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the four copied parts and the claim that only the Status field is used from the header (Opened is not read). Does not establish that GES's quoted rule is an exact copy: it is broader (Claim 12).
**Legibility-target:** for-orchestrator-synthesis

The heading test is `h == id || index(h, id " ") == 1 || index(h, id "\t") == 1` in both files (`git-exec-state.sh:136`, `dev-cycle-read.sh:1190-1194`). The entry ends at `#`/`##`/`###` in both (`:136-137`; `:1197`). The S record carries only Status (`:139-142`). E3: the two programs agree on every shape except a bare `### Q-001` inside a fence, which GES alone refuses, and the comment at `git-exec-state.sh:129-130` documents that difference.

**Evidence:** `scripts/lib/git-exec-state.sh:132-145`, `scripts/lib/dev-cycle-read.sh:1188-1224`, E3

---

## Claim 9: "lib/git-exec-state.sh's ges_baseline matches rows 17 to 19 by their wording (a reworded row refuses there; git-exec-state.bats holds rows 17 and 19)."

**Location:** `scripts/lib/dev-cycle-read.sh:1371-1372`
**Type:** Architectural / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the two case arms against the row 17-19 echo strings and the bats coverage. Does not establish that no other skip line matches the arms. A row 20 line whose cited answers-file name contains " reads " and " but docs/human-author/answers-" would match arm 1; that takes a contrived file name (S1, out of scope).
**Legibility-target:** for-orchestrator-synthesis

The arms are `"skip $1: its entry in docs/working/questions"*" reads "*" but docs/human-author/answers-"*) ;;` and `"skip $1: docs/human-author/answers-"*" reads "*" but docs/human-author/answers-"*" reads "*) ;;`, with `*)` refusing (`git-exec-state.sh:221-223`). Row 17's wording is `echo "skip $a: $src reads $fr but $p:$l reads $res"` (`dev-cycle-read.sh:1475`). Rows 18 and 19 are `:1478` and `:1482`. Bats asserts row 17 for two disagreeing files (`git-exec-state.bats:189-191`). It reaches row 19 through `obj 'Q-001: [2]'`: an entry that reads `unrecognized` against a file `drop` gives `declined`, which only arm 1 can produce, and row 18 needs H to be keep, drop or done. E1 passed both.

**Evidence:** `scripts/lib/git-exec-state.sh:217-224`, `scripts/lib/dev-cycle-read.sh:1469-1489`, `test/scripts/git-exec-state.bats:173,189-191`, E1

---

## Claim 10: "a line reads ok (reads_ok) when, after blanks, an optional "- " and an optional "ID:" (any case), and without a trailing "(from docs/human-author/answers-...:N)" …, all that is left is seen, [1] or keep (any case)"

**Location:** `scripts/lib/git-exec-state.sh:109-112`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers reads_ok on entry and answers-file lines. Does not establish which lines reads_ok is applied to (Claims 13 and 14).
**Legibility-target:** for-orchestrator-synthesis

`sub(/^[ \t]*(- )?/, "", l); if (toupper(substr(l, 1, length(id) + 1)) == id ":") l = substr(l, length(id) + 2)`, then the `(from …:[0-9]+)` suffix strip, a trim and `tolower` (`:117-119`). Bats test 6 accepts `[1]`, `Seen`, `keep`, `Q-001: [1]`, `- q-001: keep` and `  seen  `, and declines 22 other shapes. The suffixed close `Q-001: [1] (from …:1)` is accepted (test 7). E1.

**Evidence:** `scripts/lib/git-exec-state.sh:116-123`, `test/scripts/git-exec-state.bats:124-137,186-188`, E1

---

## Claim 11: "ges_names: the line names ID, in any case, each run of hyphens and non-ASCII bytes … read as one "-", and with the hyphen optional or blanks around it ("Q001", "Q 001"), so it declines more."

**Location:** `scripts/lib/git-exec-state.sh:112-114`
**Type:** Behavioral / Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the claim that the broader naming can only add declines. Does not establish matching of IDs with leading zeros (residual).
**Legibility-target:** for-orchestrator-synthesis

ges_names is used only to set `pend = 1` (`:165`), and `pend` only gates `bad = NR` (`:166`). Naming more lines therefore checks more lines and cannot clear a flag (paraphrased — no quote available because the claim is a monotonicity property inferred from the three rules at `:164-166`). The continuation-end test still requires a hyphenated ID (`ges_ids(t) ~ /^Q-[0123456789]+/`, `:164`), so `Q002: [2]` after `Q-001: [1]` continues the entry and is flagged (E5): another decline, never an accept.

**Evidence:** `scripts/lib/git-exec-state.sh:120-122,162-167`, E5

---

## Claim 12: GES_ENTRY_AWK: S is the header's "last " · "-separated "**Status:** " field trimmed, as ANSWER_AWK reads it, and its L record leaves that one field out …; "quoted" (ANSWER_AWK's "quoted" rule … and also ID's bare heading there, which that rule's "### Q-NNN " does not match)

**Location:** `scripts/lib/git-exec-state.sh:124-130`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers field splitting, leading-blank stripping per field, last-wins, trailing trim, CR handling, fence handling, Needs-line position and the quoted rule (E3). Does not establish behaviour for a header with no Status field: no S record is produced, and ges_baseline then refuses.
**Legibility-target:** for-orchestrator-synthesis

Per field: `g = fld[i]; sub(/^[ \t]+/, "", g); if (substr(g, 1, 12) == "**Status:** ") { last = i; st = substr(g, 13) }`, then `sub(/[ \t]+$/, "", st)` (`:140-142`). ANSWER_AWK: `f = fld[i]; sub(/^[ \t]+/, "", f); if (substr(f, 1, 12) == "**Status:** ") v = substr(f, 13)` … `sub(/[ \t]+$/, "", v)` (`dev-cycle-read.sh:1201-1206`). Both drop a line-end CR first (`:133`; `:1195`). The quoted rule is `infence && (/^### Q-[0123456789]+ / || ((h = substr($0, 5)) == id && substr($0, 1, 4) == "### "))` (`:134`). The side-effect assignment to `h` is overwritten before its next use at `:136`. E3's `bareheading-fence` case gives `quoted` for GES and `unrecognized` for ANSWER_AWK, which is the documented extra refusal.

**Evidence:** `scripts/lib/git-exec-state.sh:132-145`, `scripts/lib/dev-cycle-read.sh:1188-1224`, E3

---

## Claim 13: GES_ADDED_AWK: ""ok" when a non-blank line was added (beyond the filed copies of it) and every such line reads ok; the first that does not, as its line number; nothing when none was added. The header's L record has no Status field …"

**Location:** `scripts/lib/git-exec-state.sh:146-148`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the multiset difference over L records and the output forms. Does not establish what the filed copy holds after a re-filing (Claim 5).
**Legibility-target:** for-orchestrator-synthesis

`FNR == NR { c[t]++; next }` / `c[t] > 0 { c[t]--; next }` / `t ~ /^[ \t]*$/ { next }` / `!reads_ok(t) { print $2; bad = 1; exit }` / `END { if (!bad && ok) print "ok" }` (`:153-158`). `$2` is the current file's line number, and the decline message cites it as `$af:$l` (`:239`). Bats test 6 asserts `questions.md:8`, `:7`, `:4` and `:3`, plus "no line added". E1.

**Evidence:** `scripts/lib/git-exec-state.sh:150-158,236-240`, `test/scripts/git-exec-state.bats:131-150`, E1

---

## Claim 14: GES_FILE_AWK: "the first line that names ID (ges_names), or continues one (the next lines up to a blank one or one starting with a question ID), and does not read ok, as its line number; fenced lines too."

**Location:** `scripts/lib/git-exec-state.sh:159-160`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the naming, continuation, fence and fault outputs. Does not establish that "a question ID" includes hyphenless forms: it does not (`Q002` continues the entry), and that errs toward declining.
**Legibility-target:** for-orchestrator-synthesis

`{ sub(/\r$/, ""); fence($0); t = $0; … }` calls fence() but never skips on its result, so fenced lines are read (`:163`). The continuation ends on `t ~ /^[ \t]*$/ || ges_ids(t) ~ /^Q-[0123456789]+/` (`:164`). A fault outranks a flag: `END { if (odd) … else if (infence) … else if (bad) print bad }` (`:167`). E5: `Q-001: [1]\n\nthanks` gives no flag; `Q-001: [1]\nQ-002: [2]` gives no flag; `Q-001: [1]\nthanks` flags line 2. Bats: a fence never closed gives `refuse baseline:` (E1).

**Evidence:** `scripts/lib/git-exec-state.sh:162-167`, E5, `test/scripts/git-exec-state.bats:203-206`, E1

---

## Claim 15: ges_filed: "the newest commit reachable from main that holds it while none of its parents does … Merges are not listed … So an entry re-filed, or moved in two commits, counts from its newest filing."

**Location:** `scripts/lib/git-exec-state.sh:180-183`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the selection of the filing commit. Does not establish that counting from the newest filing is safe when the re-filed copy carries an earlier answer (Claim 5).
**Legibility-target:** for-orchestrator-synthesis

`git log --no-textconv --no-ext-diff --format=%H -G"^### $GES_ID([[:blank:]]|\$)" "$MAIN_SHA" -- …` with no `-m`, so merges are not diffed. The loop `for p in $ps ""; do [[ -n "$p" ]] || { GES_OUT="$f"; return 0; }; ges_at "$p" || return 1; [[ -z "$GES_OUT" ]] || break; done` (`:185-190`). In E4 the two-commit move was taken as the filing: "no line added" until `seen` was appended (`fc1/probe2.txt`). Bats test 6 shows that a one-commit archive move is not a filing. E1.

**Evidence:** `scripts/lib/git-exec-state.sh:184-193`, E4, E1

---

## Claim 16: ges_baseline: "check_answer's conflict rows 17 to 19 (two sources reading different options) go on to that reading; 18 and 19 arise only for an ANSWERED entry."

**Location:** `scripts/lib/git-exec-state.sh:210-211`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers check_answer's row conditions and code for rows 17-19. Does not establish the "go on" behaviour for row-20 skips. Those refuse via `*)`, except for the contrived file name noted in Claim 9.
**Legibility-target:** for-orchestrator-synthesis

Row 18's code requires `"$hit" =~ ^(keep|drop|done)$` (`dev-cycle-read.sh:1477`). Row 19's requires `"$hit" != open` (`:1482`). Both values exist only when the header reads ANSWERED (`print (!answered ? "open" : …)`, `:1223`). Row 17 sits inside the line loop and does not test `hit` (`:1474-1475`), so it can arise for an open entry. That is why `:232-234` re-reads the Status.

**Evidence:** `scripts/lib/dev-cycle-read.sh:1460-1489`, `scripts/lib/git-exec-state.sh:217-234`

---

## Claim 17: "write the baseline only when entry ID is ANSWERED on main's commit" (fcbrief item 5: after 66fbc237, can any path write with a header Status other than ANSWERED?)

**Location:** `scripts/lib/git-exec-state.sh:207,232-234`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every path to `baseline written:` in ges_baseline. Does not establish that the answer check_answer reads is keep (Claim 5: a `drop` reading can still be written).
**Legibility-target:** for-orchestrator-synthesis

The only write is at `:250-252`, after `grep -qx $'S\tANSWERED' <<<"$a" || { ges_refuse …; return; }` (`:233-234`). `$a` comes from ges_entry at `$MAIN_SHA`. GES_ENTRY_AWK emits at most one S record (`hdr` is set once, `:139`), and every L or H record starts with `L\t` or `H\t`, so `-x` can match only the S record (paraphrased — no quote available because this is inferred from the record formats at `:136-145`). E1 at HEAD: an OPEN row-17 entry and the R2 shapes refuse. E2 shows the pre-fix lib wrote a baseline in the R2 case.

**Evidence:** `scripts/lib/git-exec-state.sh:215-253`, E1, E2 `fc1/bats-oldlib-r2.txt`

---

## Claim 18: Skill 7c: the entry "tells the owner to accept with `seen` in session, or `Q-NNN: [1]` or `Q-NNN: keep` in an answers file"; "The baseline mode accepts only when every non-blank line added to the entry since the commit that filed it reads `seen`, `[1]` or `keep` (optionally after `- ` and `Q-NNN:`, or before the `(from PATH:LINE)` of a file answer's close), and so does every answers-file line naming the ID or continuing one"

**Location:** `skills/dev-cycle/SKILL.md:447`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the skill's summary of the added-lines rule and the answers-file rule. Does not establish that "accepts only when" is a complete list of conditions: the header Status, hash and check_answer gates also apply (`git-exec-state.sh:217-249`).
**Legibility-target:** for-orchestrator-synthesis

This matches GES_ADDED_AWK and GES_FILE_AWK (Claims 10, 13 and 14). Each answer route the entry names is accepted. A session `seen` is added as an entry line and read ok (bats `entry ANSWERED`). A file line `Q-001: [1]` or `Q-001: keep` is unflagged (E5).

**Evidence:** `scripts/lib/git-exec-state.sh:116-167`, E1, E5

---

## Claim 19a: "When `--check-answer` reads the open entry from an answers file (`keep Q-NNN from PATH:LINE`) and that line, after an optional `- `, reads `Q-NNN: [1]` or `Q-NNN: keep` and nothing more, close it as step 7 closes a file answer"; "`Q-NNN: 1`, `keep, fine` … would decline"

**Location:** `skills/dev-cycle/SKILL.md:447`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the close condition against GES_FILE_AWK and reads_ok, and the decline of `Q-NNN: 1` and `keep, fine`. Does not establish anything about `seen` (Claim 19b).
**Legibility-target:** for-author

E5: `Q-001: 1` and `Q-001: keep, fine` are flagged at line 1 (they decline), while check_answer reads both as `keep`. The lines the skill closes are unflagged. The step-7 close line `Q-001: [1] (from docs/human-author/answers-…:1)` is accepted (bats test 7). The gap is the same as in Claim 6: the close test looks only at the file line, but GES_FILE_AWK also reads the lines that continue it, so `Q-001: [1]` with `thanks` on the next line is closed and then declines (E5, line 2). This fails safe. Precise version: add "and no non-blank line follows it before a blank line or another question's line".

**Evidence:** `skills/dev-cycle/SKILL.md:447`, `scripts/lib/git-exec-state.sh:162-167`, E5, `test/scripts/git-exec-state.bats:186-188`

---

## Claim 19b: "any other file answer (… or a `seen`, which reads `unrecognized`) would decline, so it stays open"

**Location:** `skills/dev-cycle/SKILL.md:447`
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers what the baseline mode does with an answers-file `Q-NNN: seen`. Does not establish that the outcome is unsafe: the entry does stay open, and so the baseline mode refuses.
**Legibility-target:** for-author

The answers-file line `Q-001: seen` is not flagged by GES_FILE_AWK (E5: `GES_FILE=[]`), so it would not decline. It stays open for a different reason. check_answer reads it as `unrecognized` (E5: `ANSWERS_FILE=[Q-001 1 unrecognized]`), so the skill does not close it, and step 7's close line needs an option number (`Q-NNN: [N] (from PATH:LINE)`, `SKILL.md:1010`). The baseline mode then refuses the entry as not ANSWERED. Bats test 7 even shows a file `Q-001: seen` beside an entry `seen` giving `baseline written`. The research doc's residual (`:209`) words this correctly: "reads `unrecognized` … so the cycle leaves the entry open and no baseline follows". Fix: move `seen` out of the "would decline" list, for example "(`Q-NNN: 1` and `keep, fine` would decline; a `seen` reads `unrecognized`, so it cannot be closed)".

**Evidence:** `skills/dev-cycle/SKILL.md:447,1010`, `scripts/lib/git-exec-state.sh:162-167`, E5 `fc1/probe3.txt`, `test/scripts/git-exec-state.bats:184-185`

---

## Claim 20: Step 9 rider: "So a day's file holds iterations past UTC midnight (before it, east of UTC), because the file takes the local date and the branch name UTC"

**Location:** `skills/dev-cycle/SKILL.md:1268-1269`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers consistency with the skill's own dating rules. Does not establish the actual timezone of any host.
**Legibility-target:** for-orchestrator-synthesis

The record is "dated as the digest dates (`date +%F`, local time; the branch name's DATE-HHMM is UTC)" (`:1262-1263`), and the branch is `WTB/wt-dev-cycle-DATE-HHMM` "(UTC time …)" (`:417`). West of UTC, the local date lags UTC, so a file holds branches named for the next UTC day. East of UTC it is the reverse, which the parenthesis states.

**Evidence:** `skills/dev-cycle/SKILL.md:417,1262-1269`

---

## Claim 21: Commit 66fbc237: R2 "tested with check_answer's row 17 (fails on the old lib: baseline written)"

**Location:** `git show 66fbc237` (message body); test at `test/scripts/git-exec-state.bats:196-202`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the R2 assertion against `66fbc237^`'s lib. Does not establish that the unmodified test reaches that assertion on the old lib: it fails earlier, at the A18 `Q001: [2]` case.
**Legibility-target:** for-orchestrator-synthesis

E2 removed only the two A18 lines and ran test 7 on the old lib. It failed at the R2 assertion (r2only line 200, original line 202) with `baseline written: a6222017…`. The unmodified test fails first at `Q001: [2]: baseline written` (`fc1/bats-oldlib.txt`). Both failures show the old lib wrote baselines that HEAD refuses or declines.

**Evidence:** E2 `fc1/bats-oldlib-r2.txt`, `fc1/bats-oldlib.txt`, `test/scripts/git-exec-state.bats:196-202`

---

## Claim 22: Commit 66fbc237: "Text beside the Status field declines."

**Location:** `git show 66fbc237` (message body)
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers text in a separate ` · ` field and text inside the Status field's value. Does not establish the outcome for other header edits (they are added lines: Claim 3).
**Legibility-target:** for-author

A separate field (`**Status:** ANSWERED · no, revert this`) declines at `questions.md:4` (bats test 6, E1). Text inside the field's value (`**Status:** ANSWERED, no revert`) gives `S ANSWERED, no revert` (E3), so `grep -qx $'S\tANSWERED'` fails and the result is `refuse baseline: … not marked ANSWERED` (`git-exec-state.sh:233-234`), not `declined:`. Neither outcome accepts. Precise version: "Text in another header field declines; text in the Status value refuses."

**Evidence:** `scripts/lib/git-exec-state.sh:139-142,233-234`, `test/scripts/git-exec-state.bats:147-148`, E1, E3

---

## Claim 23: Commit 66fbc237: A18 "an answers-file line naming the ID without its hyphen, or with blanks for it (Q001, q 001), is read (declines more); tested"

**Location:** `git show 66fbc237` (message body); `test/scripts/git-exec-state.bats:179-180`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the two bats cases and their failure on the old lib. Does not establish leading-zero forms (residual).
**Legibility-target:** for-orchestrator-synthesis

`obj 'Q001: [2]' 1` and `obj 'see q 001 first' 1` pass at HEAD (E1). The old lib writes a baseline for `Q001: [2]` (`fc1/bats-oldlib.txt`).

**Evidence:** `test/scripts/git-exec-state.bats:179-180`, E1, `fc1/bats-oldlib.txt`

---

## Claim 24: Commit 66fbc237: "Size: 752 code lines against main"

**Location:** `git show 66fbc237` (message body)
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers pr-prep step 1a's command (`workflows/pr-prep.md:88-92`) at 66fbc237 and at HEAD against merge base 4d7dacc0. Does not establish a waiver for 752 against the ~800 re-check limit (not claimed).
**Legibility-target:** for-orchestrator-synthesis

E6 printed `752` for both commits. 486b3096 touches only `docs/`.

**Evidence:** `workflows/pr-prep.md:88-92`, E6 (inline output: 752, 752)

---

## Claims Requiring Attention

### Incorrect
- **Claim 5** (`docs/working/research-2026-12-07-git-exec-state-c2.md:191`): "a pre-filled answer in a re-filing adds nothing, which declines" holds only until any ok line is added. In E4, an entry moved in two commits with `Q-001: [2]` already in it, then given `Q-001: seen`, gets `baseline written` while `--check-answer` reads `drop Q-001`. ges_baseline's arm `"keep $1"|"done $1"|"drop $1"|"unrecognized $1"` (`git-exec-state.sh:219`) does not check check_answer's reading against the rule.
- **Claim 19b** (`skills/dev-cycle/SKILL.md:447`): a file `seen` would not decline (GES_FILE_AWK accepts it). It stays open because check_answer reads it `unrecognized` and step 7's close needs an option number.

### Stale
(none)

### Mostly Accurate
- **Claim 6** (`docs/working/research-2026-12-07-git-exec-state-c2.md:209`): "(what this rule accepts)". A closed `Q-NNN: [1]` line followed by a continuation line still declines.
- **Claim 7** (`scripts/dev-cycle.sh:91-92`): "once Q-NNN is ANSWERED seen, [1] or keep". The rule is about added lines; E4 wrote a baseline on a `drop` reading.
- **Claim 19a** (`skills/dev-cycle/SKILL.md:447`): the close test looks only at the file line, so a following continuation line makes the closed entry decline. This fails safe.
- **Claim 22** (commit 66fbc237): text in another header field declines; text inside the Status value refuses instead.

### Unverifiable
(none)

## Goal-Alignment Note
- Success criterion (restated verbatim): a code-fact-check report saved to /workspace/.worktrees/wt-2026-12-09-git-exec-state-accept-rule/docs/reviews/code-fact-check-report-2026-12-14-git-exec-state-accept-rule-final3-r1.md, with a `Commit: 486b3096` line at the top, in the skill's format.
- Answered: all ten fcbrief items. Items 1, 2, 3, 6: Claims 2, 8, 11, 12. Item 4: Claims 9, 16. Item 5: Claim 17. Item 7: Claims 18, 19a, 19b. Item 8: Claims 21-24. Item 9: Claims 2-6. Item 10: Claims 1, 7, 13-15, 20. The convergence question ("any remaining copy whose breadth … accepts more than check_answer/ANSWER_AWK") was answered by execution. The entry grammar copies (header, Status, heading, entry end, quoted) now match or are stricter on all 21 E3 shapes, and the answers-file reader is broader (more declines) on all 19 E5 shapes. The one place that accepts more than check_answer is not a copied grammar: it is the filed-copy baseline together with the case arm that admits `drop` and `done` readings (Claim 5, E4).
- Out of scope: code quality and design merit; the research-2026-12-09 doc's Review and Size lines (excluded by shared.md); the GES_PERL hashing details beyond what the bats suite exercises; contrived answers-file names that would match case arm 1 (S1, hostile author).
- Escalate: E4's path. A pre-filled objection carried in a two-commit re-filing, followed by any `seen`, `[1]` or `keep` line, writes the baseline while check_answer reads `drop`. Whether that warrants a code change (for example, refusing when check_answer reads `drop` or `done`, or comparing against the entry at the oldest filing) or only a correction to the doc and residual is a judgment for the orchestrator. It needs an honest two-commit move plus a later ok line; the archive step's one-commit move is not affected.
