Commit: 01a51fe6

# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-12-09-git-exec-state-accept-rule (branch feat/git-exec-state-accept-rule)
**Scope:** `git diff refs/heads/main...HEAD -- . ':!docs/reviews'` at HEAD 01a51fe6 (commits c0072034, 3797b4fa, e898d91d), focused on the brief's five claim groups: scripts/lib/git-exec-state.sh:107-245, the two new scripts/lib/dev-cycle-read.sh comments, skills/dev-cycle/SKILL.md 7c and the step-9 rider, research docs section 8 / accept-rule doc, commit messages 3797b4fa and e898d91d
**Checked:** 2026-12-10
**Total claims checked:** 37
**Summary:** 31 verified, 4 mostly accurate, 1 stale, 1 incorrect, 0 unverifiable

Hallucination-pattern log (`docs/reviews/hallucination-patterns.md`, 11 entries) was read first; no claim below matches a logged pattern.

Legibility-target tags name the reader each claim is written for: **maintainer** (someone changing the code next to it), **cycle agent** (an agent following skills/dev-cycle/SKILL.md), **reviewer** (someone judging the branch from its design record or commit log).

Execution provenance (all runs on 2026-12-10, all exit 0; scratch dir `/tmp/claude-1000/s/290376037073/scratchpad/2026-12-09-git-exec-state-accept-rule/final/fc2/`):
- E1 `timeout 900 bats test/scripts/git-exec-state.bats`, cwd the worktree, 09:09:45Z, exit 0, 12/12 ok → `fc2/bats-git-exec-state.txt` (timestamp + exit in `fc2/bats-ts.txt`)
- E2 `timeout 60 bash probe1.txt <worktree>` (sources both libs, runs `ges_ok`, `ges_names`, `GES_ENTRY_AWK`, `ANSWER_AWK`, `GES_ADDED_AWK` on hand inputs under `LC_ALL=C` mawk), cwd `fc2/p1`, ~09:09Z, exit 0 → `fc2/p1/out1.txt`
- E3 `timeout 60 bash probe2.txt` (throwaway repo: `git log -G` over a normal merge and an evil merge), cwd `fc2/p2`, ~09:10Z, exit 0 → `fc2/p2/out2.txt`
- E4 `timeout 300 bash probe3.txt <worktree>` (throwaway repo, `dev-cycle.sh --check-answer` / `--git-exec-baseline` end to end), cwd `fc2/p3`, 09:10:30Z, exit 0 → `fc2/p3/out3.txt`
- E5 numstat sums and the failure-pattern grep, cwd the worktree, 09:11:59Z, exit 0 → `fc2/size-and-grep.txt`

No process was left running (each ran in the foreground under `timeout`).

---

## Claim 1: "`check_answer` finds the entry ANSWERED on main (unchanged; its conflict rows 17 to 19 go on to the reading below)."

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:175`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** reviewer
**Scope:** Covers ges_baseline's case statement on check_answer's output (answered readings and rows 17-19 continue, `open` and every other skip refuse); does not establish row 18 end to end (no test or probe reached it).

```bash
# scripts/lib/git-exec-state.sh:208-214
case "$out" in
  "keep $1"|"done $1"|"drop $1"|"unrecognized $1") ;;
  "open $1"|*" $1 from "*) ges_refuse "$1 is not marked ANSWERED ..."; return ;;
  "skip $1: its entry in docs/working/questions"*" reads "*" but docs/human-author/answers-"*) ;;
  "skip $1: docs/human-author/answers-"*" reads "*" but docs/human-author/answers-"*" reads "*) ;;
  *) out="${out#"skip $1: "}"; ges_refuse "${out//$'\n'/ }"; return ;;
esac
```

E4 shows row 19 (`skip Q-001: its entry in docs/working/questions.md reads unrecognized but docs/human-author/answers-a.txt:1 reads drop`) going on to a `declined:` line, and row 20 refusing. E1 test 7 shows row 17 going on to `baseline written`.

**Evidence:** `scripts/lib/git-exec-state.sh:205-214`, `scripts/lib/dev-cycle-read.sh:1353-1356`, `fc2/p3/out3.txt`, `fc2/bats-git-exec-state.txt`

---

## Claim 2: Rule 2 — at least one line added since filing, every non-blank added line reads ok; added = multiset difference, reordering adds nothing, a duplicated or rewritten filed line is added; Status ANSWERED reads OPEN on both sides; fenced lines count

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:176`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** reviewer
**Scope:** Covers GES_ADDED_AWK over the L records of the filed and current entry; does not establish Status normalisation when `**Status:**` is not the Needs line's last field (it then counts as an added line and declines, fail-closed).

```awk
# scripts/lib/git-exec-state.sh:142-148
{ t = $0; sub(/^[^\t]*\t[^\t]*\t/, "", t); k = t; if (k ~ /^\*\*Needs:\*\* .*\*\*Status:\*\* ANSWERED[ \t]*$/) sub(/ANSWERED[ \t]*$/, "OPEN", k) }
FNR == NR { c[k]++; next }
c[k] > 0 { c[k]--; next }
t ~ /^[ \t]*$/ { next }
!ges_ok(t) { print $2; bad = 1; exit }
{ ok = 1 }
END { if (!bad && ok) print "ok" }
```

E2: swapped lines printed nothing (nothing added); a duplicated `x` printed its line number `6`; Status flip plus blanks printed nothing. GES_ENTRY_AWK emits an L record for fenced lines too (`git-exec-state.sh:133`, before the unfenced-only H rule).

**Evidence:** `scripts/lib/git-exec-state.sh:133-148`, `fc2/p1/out1.txt` (GES_ADDED section)

---

## Claim 3: Rule 3 — every answers-file line naming the ID (any case, each run of hyphens and non-ASCII bytes folded to one `-`), and every continuation line (up to a blank line or one starting with a question ID), reads ok; a bare `ID:` line declines

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:177`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** reviewer
**Scope:** Covers GES_FILE_AWK over every isanswers file on main; does not establish reading of objections that neither name the ID nor continue such a line (a stated residual, :203).

```awk
# scripts/lib/git-exec-state.sh:153-157
{ sub(/\r$/, ""); fence($0); t = $0; sub(/^[ \t]*(- )?/, "", t) }
pend && (t ~ /^[ \t]*$/ || ges_ids(t) ~ /^Q-[0123456789]+/) { pend = 0 }
ges_names($0) { pend = 1 }
pend && !bad && !ges_ok($0) { bad = NR }
```

E1 test 7 passes the bare-ID, lower-case, U+2011, soft-hyphen, continuation and fenced cases; E2 shows `q--001`, `Q\xc2\xad001`, `Q-\xc2\xad-001` named, `Q-0010` not.

**Evidence:** `scripts/lib/git-exec-state.sh:119-120,152-157`, `test/scripts/git-exec-state.bats:161-190`, `fc2/p1/out1.txt`

---

## Claim 4: "The entry's unfenced hash lines (identical copies count once) carry the current hash (unchanged)."

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:178`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** reviewer
**Scope:** Covers H extraction and the uniqueness/equality checks; does not establish anything for a hash-like line whose hex run is not exactly 64 characters (it is no H record at all, E2).

```bash
# scripts/lib/git-exec-state.sh:232-237
hs="$(sed -n 's/^H\t//p' <<<"$a" | sort -u)"
[[ -n "$hs" ]] || { ges_refuse "$1 carries no \"$GES_HASHLINE\" line"; return; }
[[ "$hs" != *$'\n'* ]] || { ges_refuse "$1 carries more than one hash"; return; }
...
[[ "$h" == "$hs" ]] || { echo "changed again: ..."; return; }
```

H records come only from unfenced lines: `!f && match($0, /Git exec state hash: [0-9a-f]+/) { ... if (length(v) == 64) o[++n] = "H\t" v }` (`git-exec-state.sh:134`).

**Evidence:** `scripts/lib/git-exec-state.sh:134,232-237`

---

## Claim 5: Design A — "`git log -G` lists the non-merge commits whose diff adds or removes a `### ID` heading line (any filing adds one); the newest one that holds the entry while none of its parents does is the filing ... A move in one commit (the archive step) is not a filing, because the parent holds the entry."

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:186-191`
**Type:** Behavioral / Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** reviewer
**Scope:** Covers candidate selection and the parent test for ordinary histories; does not establish a heading line introduced only by a hand-edited merge resolution (see Claim 24b).

E3: on a normal merge `-G'^### Q-001([[:blank:]]|$)'` listed only the side-branch commit (`c4aa543 side file`), not the merge. E1 test 6's last case (`git mv` to the archive in one commit) writes the baseline, so the archive commit was not taken as the filing.

**Evidence:** `scripts/lib/git-exec-state.sh:174-183`, `test/scripts/git-exec-state.bats:157-159`, `fc2/p2/out2.txt`, `fc2/bats-git-exec-state.txt`

---

## Claim 6: "An odd questions file at the filing commit (a fence never closed, a CR inside a line, the entry's heading quoted in a fence) refuses, as main's does ... A CRLF file is read, its line-end CRs dropped"

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:199`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** reviewer
**Scope:** Covers the three named shapes and CRLF; does not establish that every shape main's ANSWER_AWK refuses is refused at the filing commit (another ID's heading quoted in a fence is read there, see Claim 19a).

`ges_entry` refuses `odd`, `unbalanced`, `dup` and `quoted` (`git-exec-state.sh:165`: `[[ "$GES_OUT" != odd\ * && "$GES_OUT" != unbalanced\ * && "$GES_OUT" != dup && "$GES_OUT" != quoted ]] || { GES_WHY=...; return 1; }`). E2: a CRLF entry printed `E` / `L 4 body`; an unclosed fence printed `unbalanced 5`. E1 test 6 holds the quoted-heading refusal.

**Evidence:** `scripts/lib/git-exec-state.sh:128,135,165`, `fc2/p1/out1.txt`

---

## Claim 7: Residuals — IDs written with full-width digits, no hyphen (`Q451`, `Q 451`) or a leading zero are not read in answers files; an answers file's `seen` reads `unrecognized`, so the cycle leaves the entry open and no baseline follows

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:206,209`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** reviewer
**Scope:** Covers ges_names on those forms and the open-entry file-`seen` path; does not establish the full-width-digit case (not probed; follows from `Q-[0123456789]+`).

E2: `Q 001` → 0, `Q001` → 0, `Q-01` → 0 against id Q-001. E4: an open entry with `Q-001: seen` in an answers file gives `--check-answer` `unrecognized Q-001 from docs/human-author/answers-a.txt:1` and the baseline mode `refuse baseline: Q-001 is not marked ANSWERED ...`.

**Evidence:** `scripts/lib/git-exec-state.sh:120,210`, `fc2/p1/out1.txt`, `fc2/p3/out3.txt`

---

## Claim 8: "697 code lines against main at 3797b4fa (`git diff --numstat refs/heads/main -- . ':!docs'`) ... 699 at 82c52102."

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:215`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** reviewer
**Scope:** Covers the count as added plus deleted numstat lines outside docs/, 3797b4fa against main 4d7dacc0 (the branch base) and 82c52102 against its own merge base e9e38cce; does not establish which convention the ~800 limit intends.

E5: `3797b4fa:4d7dacc0 add 636 del 61 sum 697`; `82c52102:e9e38cce add 629 del 70 sum 699`.

**Evidence:** `fc2/size-and-grep.txt`

---

## Claim 9: "`rg -n '^- \*\*FP-' docs/failure-patterns.md | rg -i '...'` matched 33 lines; FP-033 (a substring denylist misses its subject) and FP-197 (an answers-file parser passed over lines it did not model) ... their fix family (structural parse, rekey the guard)"

**Location:** `docs/working/research-2026-12-09-git-exec-state-accept-rule.md:7`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** reviewer
**Scope:** Covers the count at HEAD, 3797b4fa and e898d91d (33 each) and the two entries' fix tags; does not establish the remaining 31 matches are out of class.

`docs/failure-patterns.md:175`: `- **FP-033** 2026-07-21 symptom:substring-denylist-misses-pathlib-pickle-getattr cause:guard-misses-subject fix:structural-parse`; `:339`: `- **FP-197** ... answers-file-parser-passed-over-any-line ... fix:rekey-the-guard`.

**Evidence:** `docs/failure-patterns.md:175,339`, `fc2/size-and-grep.txt`

---

## Claim 10: Pre-mortem "tested:" items 1-5 (twelve in-entry A19 shapes, a table row, `seen, but revert it`; an earlier-commit objection; a rewritten filed line via the route word; a heading quoted in a fence at the filing commit; a re-filing with an answer already in it; answers-file naming/continuation/fenced)

**Location:** `docs/working/research-2026-12-09-git-exec-state-accept-rule.md:17-21`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** reviewer
**Scope:** Covers each named test's presence and that the suite passes; does not establish item 5's "whatever its exit status" by test (only the unclosed-fence fault is tested; the death path is verified statically in Claim 25). "a table row" is one of the twelve, so it is listed twice.

The twelve A19 in-entry shapes from `docs/reviews/code-review-rubric-2026-12-09-feat-git-exec-state-c2.md:36` all appear in `test/scripts/git-exec-state.bats:127-130`; `'Hold on: [2]'` committed before the status change (`:144-146`); `sed -i 's/fyi/judgment/'` (`:147`); the quoted heading (`:150-156`); "filed already answered" (`:139-142`). E1: 12/12 ok.

**Evidence:** `test/scripts/git-exec-state.bats:124-190`, `fc2/bats-git-exec-state.txt`

---

## Claim 11: "Rider: added (brief criterion 9), two changed lines in step 9 of `skills/dev-cycle/SKILL.md`." (also c2 doc :211 "two lines")

**Location:** `docs/working/research-2026-12-09-git-exec-state-accept-rule.md:11`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** reviewer
**Scope:** Covers the diff hunk at SKILL.md:1265-1269 (one line replaced by two) under `### 9. Record and land` (:1116); does not judge the rider's wording (Claim 30).

**Evidence:** `skills/dev-cycle/SKILL.md:1116,1267-1269`

---

## Claim 12: build-loop.sh header — GATE_CODE covers "anything under scripts/lib/ or skills/dev-cycle/, and devcontainer-config/cc-exit-scan.sh and cc-gitdir.sh"

**Location:** `scripts/build-loop.sh:576-577`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** maintainer
**Scope:** Covers agreement with the lib's regex; does not establish the test pinning the copies.

`scripts/lib/dev-cycle-read.sh:1064`: `GATE_CODE='^scripts/(build-loop|d6|dev-cycle|questions)\.sh$|^scripts/lib/|^skills/dev-cycle/|^devcontainer-config/cc-(exit-scan|gitdir)\.sh$'`.

**Evidence:** `scripts/build-loop.sh:573-578`, `scripts/lib/dev-cycle-read.sh:1059-1064`

---

## Claim 13: dev-cycle.sh header — `--git-exec-baseline` "One line, exit 0: "baseline written: HASH", "changed again: ...", "declined: ..." or "refuse baseline: WHY""; exit 1 for an argument that is not one Q-NNN

**Location:** `scripts/dev-cycle.sh:91-92,111`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** cycle agent
**Scope:** Covers argument parsing and the four output shapes; does not establish behaviour when no default branch is found by name beyond the code path read.

```bash
# scripts/dev-cycle.sh:145-146
--git-exec-baseline) CHECK="$1"; CHECK_ARGS=("${2:-}")
  [[ $# -eq 2 && "${2:-}" =~ ^Q-[0-9]+$ ]] || { echo "$1 needs one Q-NNN" >&2; exit 1; }; break ;;
```

E1 and E4 observed all four shapes with exit 0 (bmode asserts `status -eq 0`).

**Evidence:** `scripts/dev-cycle.sh:145-146,236-239`, `scripts/lib/git-exec-state.sh:203-245`, `fc2/p3/out3.txt`

---

## Claim 14: "lib/git-exec-state.sh's GES_ENTRY_AWK copies the heading rule, entry end and the "quoted" refusal, and its GES_ADDED_AWK the Status field: change them with these."

**Location:** `scripts/lib/dev-cycle-read.sh:1163-1164`
**Type:** Architectural
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** maintainer
**Scope:** Covers the heading rule and entry end (equivalent) and the narrowed "quoted" and Status copies; does not establish build-loop.sh's copies.

The heading rule (`h == id || index(h, id " ") == 1 || index(h, id "\t") == 1`) and entry end match ANSWER_AWK. The "quoted" refusal is narrowed: ANSWER_AWK refuses any question heading inside a fence (`infence && /^### Q-[0123456789]+ / { if (!qline) qline = NR ...}`, `dev-cycle-read.sh:1194`), while GES_ENTRY_AWK refuses only ID's own (`f && substr($0, 1, 4) == "### " && ((h = substr($0, 5)) == id || ...) { quoted = 1 }`, `git-exec-state.sh:129`). E2: a fenced `### Q-002 · y` inside Q-001's entry gives `quoted 7` from ANSWER_AWK but a normal `E`/`L` read from GES_ENTRY_AWK. The Status copy only normalises a Needs line ending in `**Status:** ANSWERED` (`git-exec-state.sh:142`); ANSWER_AWK reads the field anywhere among the ` · ` fields. Both narrowings fail closed or apply only at the filing commit (main's copy is checked by check_answer first). More precise: "copies the heading rule and entry end, and a narrowed quoted refusal (ID's own heading only); GES_ADDED_AWK reads the Status field when it ends the Needs line".

**Evidence:** `scripts/lib/dev-cycle-read.sh:1187-1196`, `scripts/lib/git-exec-state.sh:128-135,142`, `fc2/p1/out1.txt`

---

## Claim 15: "lib/git-exec-state.sh's ges_baseline matches rows 17 to 19 by their wording (a reworded row refuses there; git-exec-state.bats holds rows 17 and 19)."

**Location:** `scripts/lib/dev-cycle-read.sh:1370-1371`
**Type:** Architectural / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** maintainer
**Scope:** Covers the two glob patterns against rows 17, 18 and 19's echo strings, the `*)` refusal fallback, and the tests; does not establish that no other row's text could ever match the globs (row 20's text quotes a recorded line, which only a hand-written, contrived line could shape to match; S1).

Row 17's echo `skip $a: $src reads $fr but $p:$l reads $res` (`dev-cycle-read.sh:1477`) and rows 18/19's `skip $a: its entry in $where reads ...` (`:1480,:1484`) match `git-exec-state.sh:211-212`. Row 17 is tested at `git-exec-state.bats:183-186`; row 19 is reached by `obj 'Q-001: [2]' 1` (`:166`), confirmed in E4 (`skip Q-001: its entry in docs/working/questions.md reads unrecognized but docs/human-author/answers-a.txt:1 reads drop` → `declined:`).

**Evidence:** `scripts/lib/dev-cycle-read.sh:1470-1485`, `scripts/lib/git-exec-state.sh:208-214`, `fc2/p3/out3.txt`

---

## Claim 16: "0 when a plain cycle record (rawfile: the reader lib) holds a hash line."

**Location:** `scripts/lib/git-exec-state.sh:107`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** maintainer
**Scope:** Covers the loop over `docs/working/cycles/cycle-*.md`; does not establish fence handling (a fenced hash line counts too).

`ges_recorded() { local f; for f in docs/working/cycles/cycle-*.md; do rawfile "$f" && grep -qE "$GES_HASHLINE [0-9a-f]{64}([^0-9a-f]|\$)" -- "$f" && return 0; done; return 1; }` (`git-exec-state.sh:108`).

**Evidence:** `scripts/lib/git-exec-state.sh:108`, `scripts/lib/dev-cycle-read.sh:162`

---

## Claim 17: ges_ok — "after blanks, an optional "- " and an optional "ID:" (any case), and without a trailing "(from docs/human-author/answers-...:N)" (how the cycle closes an entry an answers file answered; that file line is read too), all that is left is seen, [1] or keep (any case); anything else, "seen, but revert it" or a bare "No." included, does not."

**Location:** `scripts/lib/git-exec-state.sh:109-112`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** maintainer
**Scope:** Covers ges_ok on the listed forms and the --file-answered close format; "that file line is read too" holds when the cited line exists on main and names the ID: a close line citing a missing file is stripped and accepted without any file line being read (E4 case 4, accepted because the entry's other added line was `Q-001: seen`, and check_answer's row 20 checks only the first answer line).

```awk
# scripts/lib/git-exec-state.sh:116-118
function ges_ok(l) { sub(/^[ \t]*(- )?/, "", l); if (toupper(substr(l, 1, length(id) + 1)) == id ":") l = substr(l, length(id) + 2)
  sub(/[ \t]*\(from docs\/human-author\/answers-[^)]*:[0123456789]+\)[ \t]*$/, "", l)
  gsub(/^[ \t]+|[ \t]+$/, "", l); l = tolower(l); return l == "seen" || l == "[1]" || l == "keep" }
```

E2: `- Q-001: seen`, `q-001: KEEP`, `Q-001: [1] (from docs/human-author/answers-x.txt:12)` → 1; `seen.`, `seen, but revert it`, `No.`, `Q-001 : seen`, `Q-001: [1] (from docs/other:3)` → 0. The close format matches build-loop.sh's `"ID: [N] (from PATH:LINE)"` (`scripts/build-loop.sh:251`, `:3062`).

**Evidence:** `scripts/lib/git-exec-state.sh:116-118`, `scripts/build-loop.sh:3050-3065`, `fc2/p1/out1.txt`, `fc2/p3/out3.txt`

---

## Claim 18: "ges_names: the line names ID, in any case, each run of hyphens and non-ASCII bytes (a Unicode hyphen, a soft hyphen) read as one "-"."

**Location:** `scripts/lib/git-exec-state.sh:112-113`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** maintainer
**Scope:** Covers byte-wise folding under `LC_ALL=C` (both call sites set it: `git-exec-state.sh:225`, `dev-cycle-read.sh:611`); does not establish behaviour under a UTF-8 locale.

`function ges_ids(l) { l = toupper(l); gsub(/(-|[\200-\377])+/, "-", l); return l }` (`:119`). E2: U+2011, U+00AD, `q--001`, `Q-\xc2\xad-001` named; `Q-0010` not.

**Evidence:** `scripts/lib/git-exec-state.sh:119-120`, `fc2/p1/out1.txt`

---

## Claim 19a: GES_ENTRY_AWK — "the heading rule and entry end copied from ANSWER_AWK, its "quoted" refusal too"

**Location:** `scripts/lib/git-exec-state.sh:122`
**Type:** Architectural
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** maintainer
**Scope:** Covers the same narrowing as Claim 14; the comment's own later "(ID's heading inside a fence)" (:124) states the narrowed behaviour correctly, so the inaccuracy is only in "copied".

ANSWER_AWK refuses any `### Q-NNN ` heading inside a fence; GES_ENTRY_AWK only ID's (`git-exec-state.sh:129`). E2: ANSWER_AWK printed `quoted 7` where GES_ENTRY_AWK read the entry. Precise form: "its quoted refusal narrowed to ID's own heading".

**Evidence:** `scripts/lib/git-exec-state.sh:129`, `scripts/lib/dev-cycle-read.sh:1194`, `fc2/p1/out1.txt`

---

## Claim 19b: GES_ENTRY_AWK output — ""L<TAB>NR<TAB>LINE" per line, fenced ones too, and "H<TAB>HASH" per unfenced hash line, after an "E" line; else "odd ...", "unbalanced N" (the whole file is refused, entry or not), "quoted" (ID's heading inside a fence) or "dup" (two entries); nothing when FILE holds no entry ID."

**Location:** `scripts/lib/git-exec-state.sh:123-125`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** maintainer
**Scope:** Covers each output form; "per unfenced hash line" holds for lines whose hex run is exactly 64 characters (a 65-digit run gives no H, E2).

```awk
# scripts/lib/git-exec-state.sh:135
END { if (odd) print "odd " odd " " oddwhy; else if (infence) print "unbalanced " fline; else if (quoted) print "quoted"; else if (heads > 1) print "dup"; else if (heads) { print "E"; for (i = 1; i <= n; i++) print o[i] } }
```

E2: a file with only Q-002 and an unclosed fence → `unbalanced 5`; an indented fence → `odd 4 fence`; two Q-001 headings → `dup`; fenced lines inside the entry appear as L records, only the unfenced 64-hex line as H.

**Evidence:** `scripts/lib/git-exec-state.sh:127-135`, `fc2/p1/out1.txt`

---

## Claim 20: GES_ADDED_AWK — ""ok" when a non-blank line was added (beyond the filed copies of it) and every such line reads ok; the first that does not, as its line number; nothing when none was added. A Needs line's Status ANSWERED reads as OPEN on both sides"

**Location:** `scripts/lib/git-exec-state.sh:136-138`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** maintainer
**Scope:** Same as Claim 2 (Status normalised only when it ends the Needs line).

See Claim 2's quote (`git-exec-state.sh:142-148`). E2 outputs: blank-only additions → nothing; duplicated filed line → `6`; `seen`/`keep` added → `ok`. `print $2` is the source line number, which ges_baseline reports as `$af:$l` (`:227`).

**Evidence:** `scripts/lib/git-exec-state.sh:140-148,224-228`, `fc2/p1/out1.txt`

---

## Claim 21: GES_FILE_AWK — "the first line that names ID (ges_names), or continues one (the next lines up to a blank one or one starting with a question ID), and does not read ok, as its line number; fenced lines too. Nothing when there is none."

**Location:** `scripts/lib/git-exec-state.sh:149-150`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** maintainer
**Scope:** Covers the program; a fence refusal or an unclosed fence prints `odd`/`unbalanced` rather than nothing, which main_file turns into a fault (Claim 25).

See Claim 3's quote. E1 test 7 (continuation at line 2, fenced line at line 2, `Q-002: [2]` ending a continuation).

**Evidence:** `scripts/lib/git-exec-state.sh:152-157`, `test/scripts/git-exec-state.bats:161-178`

---

## Claim 22: ges_entry — "entry GES_ID's records ... in FILE at COMMIT, into GES_OUT (none for an absent file); 1 with GES_WHY when it cannot be read."

**Location:** `scripts/lib/git-exec-state.sh:158-159`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** maintainer
**Scope:** Covers ls-tree, mode, read and refusal paths; relies on the caller's `pipefail` (set by dev-cycle.sh:115, inherited by ges_run's subshell) for a failed `git cat-file` in the pipe.

```bash
# scripts/lib/git-exec-state.sh:161-165
m="$(git ls-tree --full-tree "$1" -- "$2")" || { GES_WHY=...; return 1; }
[[ -n "$m" ]] || return 0
[[ "$m" == 100644\ blob\ * || "$m" == 100755\ blob\ * ]] || { GES_WHY="$2 is not a regular file at ${1:0:12}"; return 1; }
GES_OUT="$(git cat-file blob "$1:$2" | env LC_ALL=C awk -v id="$GES_ID" "$FENCE_AWK$GES_ENTRY_AWK")" || { ...; return 1; }
[[ "$GES_OUT" != odd\ * && ... != quoted ]] || { GES_WHY="$2 at ${1:0:12} is not read (${GES_OUT%% *})"; return 1; }
```

**Evidence:** `scripts/lib/git-exec-state.sh:160-166`, `scripts/dev-cycle.sh:115`

---

## Claim 23: ges_at — "entry GES_ID's records in either questions file at COMMIT into GES_OUT, empty when neither holds it."

**Location:** `scripts/lib/git-exec-state.sh:167`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** maintainer
**Scope:** Covers the loop; does not detect the entry in both files at a historical commit (first file wins) and a fault in questions.md refuses even when the entry is in the archive.

`ges_at() { local f; for f in docs/working/questions.md docs/working/questions-archive.md; do ges_entry "$1" "$f" || return 1; [[ -z "$GES_OUT" ]] || return 0; done; }` (`:168-169`).

**Evidence:** `scripts/lib/git-exec-state.sh:168-169`

---

## Claim 24a: ges_filed — "Candidates: git log -G, the non-merge commits whose diff adds or removes a "### ID" heading line (... merges are not listed ...)"

**Location:** `scripts/lib/git-exec-state.sh:171-172`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** maintainer
**Scope:** Covers git 2.39.5's default (no `-m`/`--diff-merges`) and the regex `^### ID([[:blank:]]|$)`; does not establish other git versions' defaults.

`git log --no-textconv --no-ext-diff --format=%H -G"^### $GES_ID([[:blank:]]|\$)" "$MAIN_SHA" -- docs/working/questions.md docs/working/questions-archive.md` (`:175`). E3: neither the normal merge nor the evil merge was listed without `-m`; with `-m` the evil merge was.

**Evidence:** `scripts/lib/git-exec-state.sh:175`, `fc2/p2/out2.txt`

---

## Claim 24b: "(a filing adds one; merges ... add no line of their own)"

**Location:** `scripts/lib/git-exec-state.sh:172`
**Type:** Invariant
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** maintainer
**Scope:** True of every merge git writes itself; does not hold for a merge whose conflict resolution is edited by hand.

E3 built a merge (`--no-commit`, then a `### Q-002 · evil` heading appended before committing): the heading exists only in the merge and `git log -G` (no `-m`) lists no commit for it. ges_filed then refuses (`no commit on the default branch files Q-002`), and for a re-filing made in such a merge the older filing is taken. Both are fail-closed or confined to a hand-edited resolution, so the conclusion stands. A precise form would be "merges add no line of their own unless a resolution is edited by hand; such a filing is not found and refuses".

**Evidence:** `scripts/lib/git-exec-state.sh:174-183`, `fc2/p2/out2.txt`

---

## Claim 24c: "the newest commit reachable from main that holds it while none of its parents does ... 1 with GES_WHY when no commit files it or a read fails. So an entry re-filed, or moved in two commits, counts from its newest filing."

**Location:** `scripts/lib/git-exec-state.sh:170-173`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** maintainer
**Scope:** Covers the newest-first walk with the parent test and the fault paths; does not establish date-skewed histories where `git log`'s commit-date order differs from topology.

```bash
# scripts/lib/git-exec-state.sh:176-182
[[ "${cs[-1]:-}" == ok ]] || { GES_WHY="the default branch's history of the questions files could not be read"; return 1; }
for c in "${cs[@]:0:${#cs[@]}-1}"; do
  ges_at "$c" || return 1; [[ -n "$GES_OUT" ]] || continue; f="$GES_OUT"
  ps="$(git rev-parse "$c^@")" || { ...; return 1; }
  for p in $ps ""; do [[ -n "$p" ]] || { GES_OUT="$f"; return 0; }; ges_at "$p" || return 1; [[ -z "$GES_OUT" ]] || break; done
done
GES_WHY="no commit on the default branch files $GES_ID"; return 1
```

E1 test 6 re-files Q-001 repeatedly in one repo and each case reads the newest filing; the archive move case passes.

**Evidence:** `scripts/lib/git-exec-state.sh:174-183`, `fc2/bats-git-exec-state.txt`

---

## Claim 25: ges_files — "the first answers-file line on main GES_FILE_AWK flags, as "PATH:LINE", or "none" (exit 0); any other exit is a fault (2 printing why; a death in the subshell too). Every answers file, no Opened: window: a line can only decline."

**Location:** `scripts/lib/git-exec-state.sh:184-185`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** maintainer
**Scope:** Covers the function's returns and the caller's test; the death path is verified statically (no probe killed the subshell). An answers file of another mode is skipped by isanswers but caught first through ANS_BAD.

```bash
# scripts/lib/git-exec-state.sh:229-231
l="$(ges_files "$1")" && rc=0 || rc=$?
[[ "$rc" -eq 0 && -n "$l" ]] || { ges_refuse "the owner's answers files could not be read: ${l//$'\n'/ } (exit $rc)"; return; }
[[ "$l" == none ]] || { ges_decline "$1 is named in the owner's answers files at $l, not as seen, [1] or keep"; return; }
```

Every fault branch in ges_files is `echo ...; return 2` (`:187-192`); the loop covers every isanswers entry with no date test. E1 test 7's unclosed fence ends in `refuse baseline:`.

**Evidence:** `scripts/lib/git-exec-state.sh:186-196,229-231`, `scripts/lib/dev-cycle-read.sh:244,1310-1327`, `fc2/bats-git-exec-state.txt`

---

## Claim 26: ges_baseline — "write the baseline only when entry ID is ANSWERED on main's commit (...), a line was added ... every added line reads seen, [1] or keep (GES_ADDED_AWK), so does every answers-file line naming ID (GES_FILE_AWK), and its hash lines (identical copies count once) carry the current hash. check_answer's conflict rows (17 to 19 ...) go on to that reading. One line, exit 0: written, changed again, declined (revert or explain), or refuse"

**Location:** `scripts/lib/git-exec-state.sh:197-202`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** maintainer
**Scope:** Covers the order of checks and the four outputs; row 18 is not exercised (see Claim 1).

The body runs check_answer, the single-entry read, ges_filed, GES_ADDED_AWK, ges_files, the hash checks, then writes via `mktemp` + `mv` (`:207-240`). E1 tests 6, 7 and 9 and E4 observed each outcome.

**Evidence:** `scripts/lib/git-exec-state.sh:205-241`, `fc2/bats-git-exec-state.txt`, `fc2/p3/out3.txt`

---

## Claim 27: ges_run — "both return 0, so non-zero is a death (set -u): NOT checked."

**Location:** `scripts/lib/git-exec-state.sh:242`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Legibility-target:** maintainer
**Scope:** Covers every explicit return in ges_section and ges_baseline (each ends in an echo then a bare `return`); does not establish that `set -e` aborts inside the subshell (it runs in a `||` context, so only `set -u` and fatal errors end it early).

`( export TMPDIR="$d"; "$1" "$2" "$d" ) || rc=$?; rm -rf -- "$d"; [[ "$rc" -eq 0 ]] || echo "$w the check stopped before it finished (exit $rc)"` (`:244-245`).

**Evidence:** `scripts/lib/git-exec-state.sh:81-106,203-245`

---

## Claim 28: Release paste — PATHS gains the two devcontainer files; "the installer runs only after all eleven checks counted (the `cd`, the tip, PATHS' eight and the installer)"

**Location:** `skills/dev-cycle/SKILL.md:301,321,326-327`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** cycle agent
**Scope:** Covers the count (1 + 1 + 8 + 1 = 11) and the `case "$n" in 11)` paste; does not run the paste.

PATHS lists `scripts/build-loop.sh scripts/d6.sh scripts/dev-cycle.sh scripts/questions.sh scripts/lib/ skills/dev-cycle/ devcontainer-config/cc-exit-scan.sh devcontainer-config/cc-gitdir.sh` (8); the paste reads `case "$n" in 11) ./devcontainer-config/install.sh;; *) echo "release refused: $n of 11 checks passed"`.

**Evidence:** `skills/dev-cycle/SKILL.md:300-327`

---

## Claim 29: Section 7c sentence — accepts only when every added line reads `seen`, `[1]` or `keep` (optionally after `- ` and `Q-NNN:`, or before the `(from PATH:LINE)` of a file answer's close), and so does every answers-file line naming the ID or continuing one; "(an answers file's `seen` stays open, as any unrecognized file answer does)"; the baseline mode reads no fenced hash line

**Location:** `skills/dev-cycle/SKILL.md:447`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** cycle agent
**Scope:** Covers the rule summary against GES_OK/ADDED/FILE_AWK and the recording rule at :1012; does not check the routing of `refuse`/`declined` lines to work items (agent procedure, not code).

The recording rules say "An `unrecognized` answer (prose or a [4]), a `skip` ... stay open" (`SKILL.md:1012-1013`); E4 shows a file `seen` read as `unrecognized Q-001 from ...` and the baseline mode refusing. The `(from PATH:LINE)` paths check_answer prints are always `docs/human-author/answers-*`, which is what the strip regex requires (`git-exec-state.sh:117`).

**Evidence:** `skills/dev-cycle/SKILL.md:447,1003-1013`, `scripts/lib/git-exec-state.sh:116-118,134`, `fc2/p3/out3.txt`

---

## Claim 30: Step-9 rider — "So a day's file holds iterations past UTC midnight (before it, east of UTC), because the file takes the local date and the branch name UTC"

**Location:** `skills/dev-cycle/SKILL.md:1268-1269`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** cycle agent
**Scope:** Covers the date sources; does not establish the record writer's actual zone on any host.

The record is dated "`date +%F`, local time; the branch name's DATE-HHMM is UTC" (`SKILL.md:1263`), and the worktree name is "`WTB/wt-dev-cycle-DATE-HHMM` (UTC time ...)" (`:417`); `dev-cycle.sh:165` uses `TODAY="${DEV_CYCLE_TODAY:-$(date +%F)}"`. West of UTC a local evening is the next UTC day; east of UTC a local morning is the previous UTC day, which is what the sentence says.

**Evidence:** `skills/dev-cycle/SKILL.md:417,1262-1269`, `scripts/dev-cycle.sh:165`

---

## Claim 31: Commit 3797b4fa — "The filing commit is ... (git log -S on the heading)."

**Location:** `3797b4fa` (commit message)
**Type:** Staleness
**Verdict:** Stale
**Confidence:** High
**Verification mode:** static
**Legibility-target:** reviewer
**Scope:** Covers the message against code then and now; commit messages cannot be edited, and e898d91d records the change.

At 3797b4fa the code read `-S"### $GES_ID"` (`git show 3797b4fa:scripts/lib/git-exec-state.sh:170`); HEAD uses `-G"^### $GES_ID([[:blank:]]|\$)"` (`git-exec-state.sh:175`), as e898d91d says ("git log -G on the heading line, not -S").

**Evidence:** `scripts/lib/git-exec-state.sh:175`

---

## Claim 32: Commit 3797b4fa — "Tests: every A19 example"

**Location:** `3797b4fa` (commit message)
**Type:** Reference
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** static
**Legibility-target:** reviewer
**Scope:** Covers the test list at 3797b4fa against the rubric's A19 row; HEAD holds all twelve (Claim 10), and e898d91d's Notes already say 3797b4fa's line "cannot be edited".

A19 names twelve in-entry shapes (`docs/reviews/code-review-rubric-2026-12-09-feat-git-exec-state-c2.md:36`). 3797b4fa's loop held five of them (`'1. **Answer:** [2]' '#### Answer: [2]' '**Reply:** [2]' 'No, revert this.' ... '| Answer | [2] |'`); e898d91d added the other seven (`'- [ ] Answer: [2]' '**Answer** [2]' 'Answered on 12-9: [2]' '**Answers:** [2]' '**Owner answer:** [2]' '~~Answer: [2]~~' '- **Answering "x" (date):** [2]'`).

**Evidence:** `test/scripts/git-exec-state.bats:127-130`

---

## Claim 33: Commit 3797b4fa — "Size: 694 code lines against main"

**Location:** `3797b4fa` (commit message)
**Type:** Configuration
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** reviewer
**Scope:** Covers the add-plus-delete numstat count outside docs/ against main 4d7dacc0; the conclusion (under ~800) holds either way.

E5 measures 697 (636 + 61), the figure the research doc carries (Claim 8); the message is 3 short.

**Evidence:** `fc2/size-and-grep.txt`

---

## Claim 34: Commit e898d91d — "Size: 723 code lines against main"; "Filing commits: git log -G on the heading line, not -S"; "A1: ges_files prints "none" when no line objects; any other result or exit status, a death in its subshell included, refuses"; "Tests: the seven untested A19 shapes, a soft hyphen, a file answer's close, check_answer's row 17, a quoted heading at the filing commit"

**Location:** `e898d91d` (commit message)
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** reviewer
**Scope:** Covers the size, the -G switch, the A1 caller logic and the test diff 3797b4fa..e898d91d; does not cover the message's doc-only items beyond Claims 8-11.

E5: `e898d91d:4d7dacc0 add 662 del 61 sum 723`. The test diff adds exactly the seven shapes, `$'Q\xc2\xad001: [2]'`, the `(from docs/human-author/answers-12-9-26.txt:1)` close, the row-17 `--check-answer` assertion and the quoted-heading case (`git diff 3797b4fa e898d91d -- test/scripts/git-exec-state.bats`). A1: see Claim 25's quote.

**Evidence:** `test/scripts/git-exec-state.bats:127-130,150-156,169,179-186`, `scripts/lib/git-exec-state.sh:175,229-231`, `fc2/size-and-grep.txt`

---

## Claims Requiring Attention

### Incorrect
- **Claim 32** (commit 3797b4fa): "Tests: every A19 example". That commit tested 5 of A19's 12 in-entry shapes. e898d91d added the other 7 and says so; the message can't be edited, so nothing needs fixing.

### Stale
- **Claim 31** (commit 3797b4fa): "git log -S on the heading". The code now uses `-G` on the heading line (e898d91d).

### Mostly Accurate
- **Claim 14** (`scripts/lib/dev-cycle-read.sh:1163-1164`): GES_ENTRY_AWK's "quoted" refusal is narrowed to ID's own heading (ANSWER_AWK refuses any question heading in a fence). GES_ADDED_AWK reads Status only when it ends the Needs line. Say "a narrowed copy".
- **Claim 19a** (`scripts/lib/git-exec-state.sh:122`): same narrowing. "its "quoted" refusal too" should say it covers ID's own heading only; :124 already says this.
- **Claim 24b** (`scripts/lib/git-exec-state.sh:172`): "merges ... add no line of their own" fails for a hand-edited merge resolution (executed). Such a filing is not listed and refuses, or for a re-filing the older filing is read. Add the qualifier.
- **Claim 33** (commit 3797b4fa): "Size: 694". The measured count is 697 (the research doc's figure). Immutable, and the conclusion holds.

### Unverifiable
- None.

---

## Goal-Alignment Note

The PR's goal is a positive accept rule: the baseline is written only when every line added to the 7c entry since it was filed, and every answers-file line naming or continuing the ID, reads `seen`, `[1]` or `keep`. It replaces the denylist that did not converge (A19). The comments, docs and skill sentence describe that rule accurately. Each mechanism the rule depends on was executed and matches its description:
- the multiset diff
- Status normalisation
- hyphen folding
- the continuation scope
- the `(from …)` close strip
- the filing-commit walk
- the row-17/19 continuation
- the fault-to-refuse path

Pass 1's fixes are present and tested: A1 (ges_files fault refuses), A2 (file-answer close reads ok), A7 (quoted heading at the filing commit refuses), and A8/A9 (row-table pointer, size, grep count).

None of the four Mostly-accurate findings weakens the property the loop exists for (no baseline over an objection). Both narrowings (Claims 14/19a) apply only to the filing-commit read, because main's copy passes check_answer's full refusal first. The evil-merge case (Claim 24b) fails closed. One residual sits outside the stated ones and is not a defect against the goal: a `(from docs/human-author/answers-…:N)` suffix citing a file line that does not exist is stripped and accepted. The rest of that line must still read `[1]`/`seen`/`keep`, so it cannot carry an objection (Claim 17's Scope). The two commit-message findings are in immutable history, and e898d91d already corrects them.
