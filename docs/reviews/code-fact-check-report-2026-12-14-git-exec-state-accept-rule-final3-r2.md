Commit: 486b3096

# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-12-09-git-exec-state-accept-rule (branch feat/git-exec-state-accept-rule)
**Scope:** `git diff refs/heads/main...HEAD -- . ':!docs/reviews'` (13 files), with the claims in fcbrief.md first, plus commit 66fbc237's message
**Checked:** 2026-12-14
**Total claims checked:** 27
**Summary:** 22 verified, 4 mostly accurate, 0 stale, 1 incorrect, 0 unverifiable

The hallucination pattern log (`docs/reviews/hallucination-patterns.md`, 11 entries) was read first. No claim below matches a logged pattern, and no Incorrect verdict here is a fabrication.

**Execution provenance (shared by every `executed` claim).** All runs happened in the scratch dir `/tmp/claude-1000/s/793368012320/scratchpad/2026-12-09-git-exec-state-accept-rule/fc2` (called FC2 below). That dir holds `head/`, a `git archive` export of 486b3096, and `old/`, the same export with `scripts/lib/git-exec-state.sh` replaced by its `66fbc237^` version. Each is `git init`-ed so the tests can resolve the repo. Every process ran in the foreground under `timeout`, and none was still running when this report was written.
- E1: `cd FC2/head && timeout 900 bats test/scripts/git-exec-state.bats`. Started 2026-12-15T00:00:43Z, exit 0, 12/12 ok. Output: FC2/bats-head.log
- E2: `cd FC2/old && timeout 600 bats -x -f 'answers-file line naming|added after filing' test/scripts/git-exec-state.bats`. Exit 1. Output: FC2/bats-old.log
- E3: `cd FC2/old && timeout 600 bats -f 'answers-file line naming' test/scripts/ges-r2only.bats`. ges-r2only.bats is the HEAD test file with only the two A18 `obj` lines removed. Exit 1, failing with `baseline written: a323…`. Output: FC2/bats-old-r2.log
- E4: `cd FC2 && timeout 120 bash probe-s.sh FC2/head`. Started 2026-12-15T00:02:15Z, exit 0. It runs ANSWER_AWK and GES_ENTRY_AWK side by side on 33 entry shapes. Output: FC2/probe-s.out
- E5: `cd FC2 && timeout 60 bash probe-k.sh FC2/head`. Started 2026-12-15T00:02:32Z, exit 0. It compares a filed header with a current header through GES_ENTRY_AWK and GES_ADDED_AWK. Output: FC2/probe-k.out
- E6: `cd FC2 && timeout 60 bash probe-file.sh FC2/head`. Started 2026-12-15T00:03:08Z, exit 0. For each answers-file line it prints the ANSWERS_FILE_AWK option and the GES_FILE_AWK verdict. Output: FC2/probe-file.out
- E7: pr-prep step 1a's count at 66fbc237 and 486b3096, run in the worktree against `refs/heads/main`. Timestamp 2026-12-15T00:04:07Z, exit 0. Output: FC2/size.log

---

## Claim 1: "Tag mode (git_exec_snapshot's third argument "tags"; the dev-cycle digest's section 7c, scripts/lib/git-exec-state.sh, is its one user, and the launcher never sets it)"

**Location:** `devcontainer-config/cc-exit-scan.sh:180-182`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers every `git_exec_snapshot` call site in the repo's shell code. It does not establish anything about copies outside the repo, such as an older installed image.

The flag is set only from the third argument: `[ "${3:-}" != tags ] || _snap_tagon=1` (`devcontainer-config/cc-exit-scan.sh:1002`). The only caller that passes `tags` is `git_exec_snapshot "$ws" "$ws" tags config "$HOME/.gitconfig" ...` (`scripts/lib/git-exec-state.sh:63`). The launcher's two calls pass two arguments: `git_before="$(git_exec_snapshot "$ws" "$lws" 2>"$snap_err")"` (`devcontainer-config/cc-isolated.sh:938`) and `after="$(git_exec_snapshot "$ws" "$lws" 2>"$errf")"` (`devcontainer-config/cc-exit-scan.sh:1341`).

**Evidence:** `devcontainer-config/cc-exit-scan.sh:1001-1002`, `devcontainer-config/cc-exit-scan.sh:1341`, `devcontainer-config/cc-isolated.sh:938`, `scripts/lib/git-exec-state.sh:63`

---

## Claim 2: "scripts/lib/git-exec-state.sh sources the exit scan from ../../devcontainer-config/, as in the repo."

**Location:** `devcontainer-config/install.sh:510`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the path the lib computes and the two files install.sh stages. It does not establish anything about a live install (`test/cc-isolated-functions.bats` was not run here).

The lib resolves `GES_SCAN="$(cd -P -- "$(dirname -- "${BASH_SOURCE[0]}")/../.." ...)/devcontainer-config/cc-exit-scan.sh` (`scripts/lib/git-exec-state.sh:12`). In the image that is claude-home/scripts/lib/../.. = claude-home, which is where install.sh puts both files: `extract_commit "$STAGED_COMMIT" "$stage/claude-home/devcontainer-config" devcontainer-config/cc-exit-scan.sh devcontainer-config/cc-gitdir.sh` (`devcontainer-config/install.sh:511-512`). ges_load sources the scan and `"${GES_SCAN%/*}/cc-gitdir.sh"` (`scripts/lib/git-exec-state.sh:15`).

**Evidence:** `scripts/lib/git-exec-state.sh:12-19`, `devcontainer-config/install.sh:510-512`

---

## Claim 3: Rule 1: "the entry's header, the first unfenced line starting `**Needs:**` (the line `check_answer` reads), has `ANSWERED` as its last `**Status:** ` field, trimmed … a fenced or later Needs line is never read as the Status (iteration 4, R2)."

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:175`
**Type:** Behavioral / Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the Status reading for 33 entry shapes run through both programs (E4) and the R2 regression test (E1, E3). It does not establish equivalence on inputs outside those shapes beyond what reading the two programs side by side shows.

GES reads the header once, as ANSWER_AWK does: `!f && !hdr && /^\*\*Needs:\*\*/ { hdr = 1; m = split($0, fld, " · ") ...` (`scripts/lib/git-exec-state.sh:139-142`), against ANSWER_AWK's `!header && /^\*\*Needs:\*\*/ { header = 1; ... n = split($0, fld, " · ")` (`scripts/lib/dev-cycle-read.sh:1200-1208`). Both strip leading blanks from each field, keep the last `**Status:** ` field (`substr(..., 13)`), and then strip trailing blanks only. ges_baseline accepts only `grep -qx $'S\tANSWERED'` (`scripts/lib/git-exec-state.sh:233`).

E4 checked plain, two Status fields in either order, trailing or leading blanks, a double inner space, a tab separator, a fenced Needs line first, a later Needs line, an indented Needs line, CRLF, an `####` subheading, entry ends at `##` and `###`, a tab or bare heading, a trailing NBSP, `**Status:**<TAB>`, Status before Needs, no Needs line, and a dup. ANSWER_AWK's answered/open and GES's S agreed in every case except `quoted-bare`, where GES refuses and ANSWER_AWK reads answered; that difference is documented and stricter (Claim 15). E3 shows the R2 case wrote a baseline on the old lib, and E1 shows it refuses at HEAD.

**Evidence:** `scripts/lib/git-exec-state.sh:132-145`, `scripts/lib/git-exec-state.sh:232-234`, `scripts/lib/dev-cycle-read.sh:1188-1231`, FC2/probe-s.out, FC2/bats-head.log, FC2/bats-old-r2.log

---

## Claim 4: Rule 2: "The header's last Status field is left out of its line on both sides, so marking the entry answered adds no line, while any other edit to the header (text beside the Status field included) is an added line."

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:176`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the header's L record under the edits probed in E5. It does not establish a safety gap: every exception found carries no new text, and a changed Status value fails rule 1.

The L record joins every field except the last Status field: `for (i = 1; i <= m; i++) if (i != last) k = k (k == "" ? "" : " · ") fld[i]` (`scripts/lib/git-exec-state.sh:141`). Moving the Status field is therefore not an added line. In E5 the `reorder` case (`**Needs:** a · **Status:** OPEN · **Opened:** X` changed to `**Needs:** a · **Opened:** X · **Status:** ANSWERED`) printed `added-rule=ok`. Blank changes inside the Status field (`status-blanks`) also add nothing. A changed Needs value, a new field (`· no, revert this`, `· seen`) and a second Status field each add a line (`added-rule=4`). A precise version would say: "any other edit to the header's text outside the last Status field, except a move of that field, is an added line."

**Evidence:** `scripts/lib/git-exec-state.sh:139-142`, FC2/probe-k.out

---

## Claim 5: Rule 3: "Every answers-file line on main naming the ID (any case, each run of hyphens and non-ASCII bytes folded to one `-` …, and the hyphen optional, so `Q001` and `Q 001` count), and every line continuing one (up to a blank line or one starting with a question ID), reads ok."

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:177`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers GES_FILE_AWK's naming and continuation rules and the test cases in E1. It does not establish which files are listed (ges_files with isanswers), which was only read.

The code: `function ges_names(l,   s, t) { s = ges_ids(l); while (match(s, /Q[- \t]*[0123456789]+/)) { ... gsub(/[- \t]/, "", t)` and `ges_ids`: `gsub(/(-|[\200-\377])+/, "-", l)` (`scripts/lib/git-exec-state.sh:120-122`). Continuation ends at `pend && (t ~ /^[ \t]*$/ || ges_ids(t) ~ /^Q-[0123456789]+/) { pend = 0 }` (`scripts/lib/git-exec-state.sh:164`). The E1 cases `obj 'Q001: [2]' 1`, `obj 'see q 001 first' 1`, the non-ASCII and soft hyphens, a continuation line and a fenced line all pass.

**Evidence:** `scripts/lib/git-exec-state.sh:116-123`, `scripts/lib/git-exec-state.sh:162-167`, `test/scripts/git-exec-state.bats:165-182`, FC2/bats-head.log

---

## Claim 6: "What reads ok: exact words after the two optional prefixes, no trailing text, so `seen.` declines"

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:196`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers reads_ok's word test. It does not establish the third allowance (the `(from …)` suffix); rule 2 states that one.

The test is `gsub(/^[ \t]+|[ \t]+$/, "", l); l = tolower(l); return l == "seen" || l == "[1]" || l == "keep"` (`scripts/lib/git-exec-state.sh:119`). `seen.` is not equal to any of the three.

**Evidence:** `scripts/lib/git-exec-state.sh:117-119`

---

## Claim 7: "Status line: normalised on both sides, so an entry filed already ANSWERED reports "no line added" rather than naming the Needs line."

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:198`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the header line's L record when only the last Status field differs. It does not establish the outcome when other lines were also added.

Both the filed and the current entry go through the same GES_ENTRY_AWK, whose header L record leaves out the last Status field (`scripts/lib/git-exec-state.sh:141`). In E5 the `status-only` pair gives identical header records, and GES_ADDED_AWK prints `ok` only when some other line was added. Otherwise it prints nothing, and ges_baseline turns that into `ges_decline "no line added to $1's entry after it was filed reads seen, [1] or keep"` (`scripts/lib/git-exec-state.sh:240`).

**Evidence:** `scripts/lib/git-exec-state.sh:141`, `scripts/lib/git-exec-state.sh:150-158`, `scripts/lib/git-exec-state.sh:239-240`, FC2/probe-k.out

---

## Claim 8: "An ID … written with a leading zero added or dropped, is not read in answers files … One without its hyphen (`Q451`, `Q 451`) is read (iteration 4, A18)."

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:206`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers ges_names' comparison. It does not establish check_answer's reading of these shapes beyond its `^Q-[0123456789]+:` match.

The comparison is exact on the digits: `if ("Q-" substr(t, 2) == id) return 1` (`scripts/lib/git-exec-state.sh:122`). So `Q0451` becomes `Q-0451`, which is not `Q-451`. Full-width digits are non-ASCII bytes that ges_ids folds to `-`, so the digit regex never matches them (`scripts/lib/git-exec-state.sh:120-121`).

**Evidence:** `scripts/lib/git-exec-state.sh:120-122`

---

## Claim 9: "The skill's 7c line has the cycle close a file answer only when its line reads exactly `Q-NNN: [1]` or `Q-NNN: keep` (what this rule accepts)"

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:209`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers what GES_FILE_AWK accepts for a file line that check_answer reads as keep. It does not establish any unsafe accept: the skill's set is the narrower one, so the difference only keeps entries open.

The parenthetical presents the two exact forms as the set the rule accepts. reads_ok accepts more: any case and any blanks (`l = tolower(l)`, `gsub(/^[ \t]+|[ \t]+$/, "", l)`, `scripts/lib/git-exec-state.sh:119`). E6 shows `Q-001: Keep`, `Q-001: KEEP`, `Q-001:keep` and `Q-001:   [1]   ` all read `keep` to check_answer and `reads ok (no decline)` to GES_FILE_AWK. The precise version: the exact forms are a subset of what the rule accepts.

**Evidence:** `scripts/lib/git-exec-state.sh:117-119`, FC2/probe-file.out

---

## Claim 10: "lib/git-exec-state.sh's GES_ENTRY_AWK copies the heading rule, entry end, the "quoted" refusal and the header line's Status field (ges_baseline reads only that one): change them with these."

**Location:** `scripts/lib/dev-cycle-read.sh:1163-1165`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the four copied rules (E4) and ges_baseline's only Status read (line 233). It does not establish that the "quoted" copy is identical: GES adds the bare-heading case, and this comment does not mention it (git-exec-state.sh:129-130 does).

Heading rule: `inside = (h == id || index(h, id " ") == 1 || index(h, id "\t") == 1)` (`scripts/lib/git-exec-state.sh:136`), which matches ANSWER_AWK's `heading()` (`scripts/lib/dev-cycle-read.sh:1189-1193`). Entry end: `!f && /^(#|##) / { inside = 0; next }`, together with the `### ` branch. The Status field is shown in Claim 3. ges_baseline's only Status read is `grep -qx $'S\tANSWERED'` (`scripts/lib/git-exec-state.sh:233`). E4 found the two agree except for the documented quoted-bare case.

**Evidence:** `scripts/lib/git-exec-state.sh:132-145`, `scripts/lib/git-exec-state.sh:233`, `scripts/lib/dev-cycle-read.sh:1188-1231`, FC2/probe-s.out

---

## Claim 11: "lib/git-exec-state.sh's ges_baseline matches rows 17 to 19 by their wording (a reworded row refuses there; git-exec-state.bats holds rows 17 and 19)."

**Location:** `scripts/lib/dev-cycle-read.sh:1371-1372`
**Type:** Architectural / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the match between the case arms and the echo strings of rows 17 to 19, and the bats coverage of rows 17 and 19. It does not establish that row 18 is tested (the comment does not claim it is).

The arms are `"skip $1: its entry in docs/working/questions"*" reads "*" but docs/human-author/answers-"*` and `"skip $1: docs/human-author/answers-"*" reads "*" but docs/human-author/answers-"*" reads "*` (`scripts/lib/git-exec-state.sh:221-222`); the catch-all `*)` refuses. They match row 17's `echo "skip $a: $src reads $fr but $p:$l reads $res"`, row 18's `"skip $a: its entry in $where reads $hit but $p:$l, a bare $a: line, ..."` and row 19's `"skip $a: its entry in $where reads $hit but $src reads $fr"` (`scripts/lib/dev-cycle-read.sh:1478-1485`). In E1, row 17 is the test's explicit `--check-answer` assertion. Row 19 comes from `obj 'Q-001: [2]' 1`: the entry reads `unrecognized` (seen) and the file reads `drop`, and the test expects `declined:`, which is only reachable through that arm.

**Evidence:** `scripts/lib/git-exec-state.sh:217-224`, `scripts/lib/dev-cycle-read.sh:1470-1486`, `test/scripts/git-exec-state.bats:172`, `test/scripts/git-exec-state.bats:188-191`, FC2/bats-head.log

---

## Claim 12: "ges_names: the line names ID, in any case, … and with the hyphen optional or blanks around it ("Q001", "Q 001"), so it declines more."

**Location:** `scripts/lib/git-exec-state.sh:112-114`
**Type:** Behavioral / Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers whether the iteration-4 widening can only add declines. It does not establish recall for ID forms outside the regex (Claim 8).

ges_names is used in exactly one place: `ges_names($0) { pend = 1 }`, and `pend` can only lead to `bad = NR` (`scripts/lib/git-exec-state.sh:165-166`). The reset on line 164 does not call ges_names. The new regex `Q[- \t]*[0123456789]+` matches every span the old `Q-[0123456789]+` matched (diff 66fbc237^..66fbc237). A match span contains only one `Q`, so a new match cannot swallow an old one. So the widening only adds declines, never accepts. On the old lib, E2 fails at `obj 'Q001: [2]' 1`; at HEAD, E1 passes.

**Evidence:** `scripts/lib/git-exec-state.sh:120-122`, `scripts/lib/git-exec-state.sh:162-167`, FC2/bats-old.log, FC2/bats-head.log

---

## Claim 13: "The header (ANSWER_AWK's: the first unfenced line starting "**Needs:**") gives "S<TAB>STATUS", its last " · "-separated "**Status:** " field trimmed, as ANSWER_AWK reads it"

**Location:** `scripts/lib/git-exec-state.sh:126-127`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the S record's agreement with ANSWER_AWK's `answered` on the E4 shapes (CR, blanks, fences, order, entry end). It does not establish agreement for a file FENCE_AWK refuses: both refuse it.

The code and evidence are those of Claim 3. "Trimmed" means leading blanks off the field and trailing blanks off the value, in both programs (`sub(/^[ \t]+/, "", g)` … `sub(/[ \t]+$/, "", st)`, `scripts/lib/git-exec-state.sh:140-142`; `sub(/^[ \t]+/, "", f)` … `sub(/[ \t]+$/, "", v)`, `scripts/lib/dev-cycle-read.sh:1203-1207`). A double space after the label gives `S=[ ANSWERED]` in both, and both read it as not answered (E4 `extra-inner-space`).

**Evidence:** `scripts/lib/git-exec-state.sh:139-142`, `scripts/lib/dev-cycle-read.sh:1200-1208`, FC2/probe-s.out

---

## Claim 14: "its L record leaves that one field out, so marking the entry answered adds no line and any other edit to the header does."

**Location:** `scripts/lib/git-exec-state.sh:127-128`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Same finding as Claim 4, in the code comment. It does not establish any accept that adds text.

`for (i = 1; i <= m; i++) if (i != last) k = ...` (`scripts/lib/git-exec-state.sh:141`). Moving the Status field to another position in the header, or changing blanks inside it, adds no line (E5 `reorder`, `status-blanks`: `added-rule=ok`). Every edit that adds or changes text outside that field adds a line (E5 `needs-change`, `new-field`, `second-status`, `field-seen`). The precise version: "any other edit to the header's text does; moving the Status field does not."

**Evidence:** `scripts/lib/git-exec-state.sh:139-142`, FC2/probe-k.out

---

## Claim 15: ""quoted" (ANSWER_AWK's "quoted" rule, a question heading inside a fence, and also ID's bare heading there, which that rule's "### Q-NNN " does not match)"

**Location:** `scripts/lib/git-exec-state.sh:129-130`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the quoted refusal for a numbered heading and for the bare heading inside a fence. It does not cover `### ID<TAB>…` inside a fence, which neither program refuses (E4 `quoted-tab`), and the comment does not claim it is covered.

`infence && (/^### Q-[0123456789]+ / || ((h = substr($0, 5)) == id && substr($0, 1, 4) == "### ")) { quoted = 1 }` (`scripts/lib/git-exec-state.sh:134`), against ANSWER_AWK's `infence && /^### Q-[0123456789]+ / { if (!qline) qline = NR; inside = 0 }` (`scripts/lib/dev-cycle-read.sh:1195`). Both run before `fence($0)` on the same line. In E4, `quoted-other` is refused by both, and `quoted-bare` is refused by GES only.

**Evidence:** `scripts/lib/git-exec-state.sh:134`, `scripts/lib/dev-cycle-read.sh:1195`, FC2/probe-s.out

---

## Claim 16: "The header's L record has no Status field (GES_ENTRY_AWK), so marking the entry answered adds no line."

**Location:** `scripts/lib/git-exec-state.sh:148`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the L record of a header holding more than one Status field. It does not establish any accept: a kept earlier Status field can only make an added line.

Only the last Status field is left out (`if (i != last)`, `scripts/lib/git-exec-state.sh:141`). In E5 `second-status`, the header L record is `**Needs:** a · **Status:** OPEN`, which still holds a Status field. The commit's Notes line says the same: "left out of the comparison only for its last occurrence". The precise version: "has no last Status field".

**Evidence:** `scripts/lib/git-exec-state.sh:141`, FC2/probe-k.out

---

## Claim 17: "One answers file: the first line that names ID (ges_names), or continues one (the next lines up to a blank one or one starting with a question ID), and does not read ok, as its line number; fenced lines too. Nothing when there is none."

**Location:** `scripts/lib/git-exec-state.sh:159-160`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers GES_FILE_AWK's flagged-line output. It does not establish how a FENCE_AWK refusal is reported: the END rule prints `odd`/`unbalanced`, and main_file turns that into a fault (`scripts/lib/dev-cycle-read.sh:613-616`).

The code: `{ sub(/\r$/, ""); fence($0); t = $0; ...}` reads fenced lines too, since fence's result is not used to skip. Then `pend && !bad && !reads_ok($0) { bad = NR }` (`scripts/lib/git-exec-state.sh:163-166`). In E6, `$'Q-001: [1]\nthanks, but revert it'` flags line 2, and in E1 a fenced `Q-001: [2]` declines.

**Evidence:** `scripts/lib/git-exec-state.sh:162-167`, FC2/probe-file.out, FC2/bats-head.log

---

## Claim 18: "ges_baseline ID DIR: write the baseline only when entry ID is ANSWERED on main's commit …"

**Location:** `scripts/lib/git-exec-state.sh:207`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every path to the write at lines 250-252. It does not establish that the S record and ANSWER_AWK agree outside the E4 shapes, though reading the code found no difference.

The only write is `mv -f -- "$t" "$b"` (`scripts/lib/git-exec-state.sh:251`). It is reached only after `grep -qx $'S\tANSWERED' <<<"$a" || { ges_refuse ...; return; }` (`:233-234`). `$a` is the one entry's GES_ENTRY_AWK output, and an entry found in both files refuses (`:229`). GES_ENTRY_AWK emits at most one S record (`!hdr`, `:139`), and L/H records start with `L`/`H`, so no other line can match `S<TAB>ANSWERED` exactly. E3 shows the R2 shape wrote a baseline on the old lib; E1 shows it refuses at HEAD.

**Evidence:** `scripts/lib/git-exec-state.sh:215-253`, FC2/bats-old-r2.log, FC2/bats-head.log

---

## Claim 19: "check_answer's conflict rows 17 to 19 (two sources reading different options) go on to that reading; 18 and 19 arise only for an ANSWERED entry."

**Location:** `scripts/lib/git-exec-state.sh:210-211`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers rows 17 to 19 in check_answer's code. It does not establish anything about rows whose wording might drift later (the reader-lib comment records that dependency).

Row 18 is guarded by `[[ "$hit" =~ ^(keep|drop|done)$ && ...` and row 19 by `[[ -n "$src" && "$hit" != open && ...` (`scripts/lib/dev-cycle-read.sh:1480`, `:1485`). ANSWER_AWK prints `open` for any entry that is not answered (`print (!answered ? "open" : ...)`, `:1242`). So `hit` is not `open` only for an ANSWERED entry. Row 17 (`:1478`) has no `hit` guard, which is why `:232-234` reads the Status again.

**Evidence:** `scripts/lib/dev-cycle-read.sh:1470-1486`, `scripts/lib/dev-cycle-read.sh:1230`, `scripts/lib/git-exec-state.sh:217-234`

---

## Claim 20: "with the hash line on its own line outside any fence (the baseline mode reads no fenced hash line)"

**Location:** `skills/dev-cycle/SKILL.md:447`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers H records. It does not establish anything about the digest's own hash line (ges_section), which is a different reader.

`!f && match($0, /Git exec state hash: [0-9a-f]+/) { ... o[++n] = "H\t" v }` (`scripts/lib/git-exec-state.sh:144`), and ges_baseline reads only the H records (`sed -n 's/^H\t//p'`, `:244`).

**Evidence:** `scripts/lib/git-exec-state.sh:144`, `scripts/lib/git-exec-state.sh:244-246`

---

## Claim 21a: "When `--check-answer` reads the open entry from an answers file … and that line … reads `Q-NNN: [1]` or `Q-NNN: keep` and nothing more, close it …; any other file answer (`Q-NNN: 1`, `keep, fine` …) would decline"

**Location:** `skills/dev-cycle/SKILL.md:447`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the two exact forms (accepted) and the two named examples `Q-NNN: 1` and `keep, fine` (declined). It does not establish that a closed `Q-NNN: [1]` always accepts: a continuation line under it declines (E6), which the preceding sentence of the skill covers.

E6 output: `Q-001: [1]` and `Q-001: keep` → `reads ok`. `Q-001: 1` and `Q-001: keep, fine` → check_answer option `keep`, GES_FILE_AWK `flags line 1 (decline)`. The close line step 7 writes, `Q-NNN: [N] (from PATH:LINE)` (`skills/dev-cycle/SKILL.md:1010`), reads ok through reads_ok's suffix strip, and the E1 case "the cycle's close of a file answer" writes the baseline.

**Evidence:** `scripts/lib/git-exec-state.sh:116-119`, `skills/dev-cycle/SKILL.md:1008-1012`, FC2/probe-file.out, FC2/bats-head.log

---

## Claim 21b: "any other file answer (… or a `seen`, which reads `unrecognized`) would decline, so it stays open"

**Location:** `skills/dev-cycle/SKILL.md:447`
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers what GES_FILE_AWK does with the file lines this sentence leaves open. It does not establish an unsafe accept: these entries stay open, so the baseline mode refuses (`not marked ANSWERED`); the effect is an extra round with the owner, not a wrong baseline.

The sentence says every file answer other than the exact `Q-NNN: [1]` / `Q-NNN: keep` "would decline". E6 shows several that do not. `Q-001: Keep`, `Q-001: KEEP`, `Q-001:keep` and `Q-001:   [1]   ` all read `keep` to check_answer and `reads ok (no decline)` to GES_FILE_AWK, and the entry's close line would read ok too. So these would accept, not decline. For `Q-001: seen` and `Q-001: SEEN`, check_answer reads `unrecognized` and GES_FILE_AWK reads `reads ok (no decline)`. Such an entry stays open because step 7 closes only keep, drop or done (`An unrecognized answer ... stay open`, `skills/dev-cycle/SKILL.md:1012-1013`), not because the line would decline. The mechanism is refuted for these forms (case-insensitive `tolower(l)` and blank trimming in reads_ok, `scripts/lib/git-exec-state.sh:119`). A precise version: "any other file answer stays open: `Q-NNN: 1` and `keep, fine` would decline, and `seen` reads `unrecognized`, which step 7 never closes." Alternatively, the close test could match reads_ok's case-insensitive, blank-tolerant reading.

**Evidence:** `scripts/lib/git-exec-state.sh:117-119`, `skills/dev-cycle/SKILL.md:447`, `skills/dev-cycle/SKILL.md:1008-1013`, FC2/probe-file.out

---

## Claim 22: Commit 66fbc237: "tested with check_answer's row 17 (fails on the old lib: baseline written)"

**Location:** `git show 66fbc237` (message, R2 bullet); test at `test/scripts/git-exec-state.bats:196-202`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the R2 test block run against `66fbc237^`'s lib. It does not establish that the rest of the test passes on the old lib (it fails earlier, on A18, so the A18 lines were removed for E3).

E3 ran the HEAD test on the old lib with only the two A18 `obj` lines removed. It failed at `bmode; [[ "$output" == "refuse baseline: Q-001 is not marked ANSWERED"* ...` with output `baseline written: a3237227…`. E1 passes at HEAD.

**Evidence:** `test/scripts/git-exec-state.bats:196-202`, FC2/bats-old-r2.log, FC2/bats-head.log

---

## Claim 23: Commit 66fbc237: "Text beside the Status field declines."

**Location:** `git show 66fbc237` (message, R2 bullet); test at `test/scripts/git-exec-state.bats:150-151`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers text in a separate ` · ` field beside the Status (the tested shape, `**Status:** ANSWERED · no, revert this`). It does not cover text inside the Status field itself (`**Status:** ANSWERED, no revert`), which refuses rather than declines because S is not `ANSWERED` (E4 `text-same-field`); either way no baseline is written.

The test expects `declined: …questions.md:4, ` and passes at HEAD (E1). On the old lib it gets `refuse baseline: Q-001 is not marked ANSWERED` (E2, FC2/bats-old.log line 866).

**Evidence:** `test/scripts/git-exec-state.bats:150-151`, FC2/bats-head.log, FC2/bats-old.log, FC2/probe-s.out

---

## Claim 24: Commit 66fbc237: "A18: an answers-file line naming the ID without its hyphen, or with blanks for it (Q001, q 001), is read (declines more); tested."

**Location:** `git show 66fbc237` (message, A18 bullet); test at `test/scripts/git-exec-state.bats:179-180`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the two test cases and the declines-only direction (Claim 12). It does not establish recall for other ID spellings.

`obj 'Q001: [2]' 1` and `obj 'see q 001 first' 1` pass at HEAD (E1). The first fails on the old lib (E2: `` `obj 'Q001: [2]' 1 ...' failed ``).

**Evidence:** `test/scripts/git-exec-state.bats:179-180`, FC2/bats-head.log, FC2/bats-old.log

---

## Claim 25: Commit 66fbc237: "Size: 752 code lines against main"

**Location:** `git show 66fbc237` (message)
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers pr-prep step 1a's command against today's `refs/heads/main` (merge base 4d7dacc079a0). It does not establish the count against the main of the commit date, if main has moved since.

The command `git diff --numstat refs/heads/main...66fbc237 -- ':(top)' ':(top,exclude)docs/' ':(top,exclude)runs/' ':(top,exclude,glob)test/skills/*/output/**' | awk '{ n += $1 + $2 } END { print n+0 }'` (`workflows/pr-prep.md:90`) prints 752. It also prints 752 at 486b3096.

**Evidence:** `workflows/pr-prep.md:87-91`, FC2/size.log

---

## Claim 26: Commit 66fbc237: "ges_baseline reads only the S record and GES_ADDED_AWK drops its own rewrite"

**Location:** `git show 66fbc237` (message, R2 bullet)
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the diff 66fbc237^..66fbc237 in GES_ADDED_AWK and the Status read in ges_baseline. It does not establish anything beyond those two units.

The diff removes `k = t; if (k ~ /^\*\*Needs:\*\* .*\*\*Status:\*\* ANSWERED[ \t]*$/) sub(/ANSWERED[ \t]*$/, "OPEN", k)` and replaces the L-record grep with `grep -qx $'S\tANSWERED'`. GES_ADDED_AWK now keys on `t` alone (`FNR == NR { c[t]++; next }`, `scripts/lib/git-exec-state.sh:153`).

**Evidence:** `scripts/lib/git-exec-state.sh:150-158`, `scripts/lib/git-exec-state.sh:233`

---

## Claims Requiring Attention

### Incorrect
- **Claim 21b** (`skills/dev-cycle/SKILL.md:447`): "any other file answer … would decline". `Q-NNN: Keep`/`KEEP`/`:keep`/blank-padded `[1]` and `Q-NNN: seen` all read ok in GES_FILE_AWK. The first group would accept; `seen` stays open only because step 7 never closes `unrecognized`. The effect is conservative (the entry stays open), but the stated mechanism is wrong. Reword (for example, "stays open: `Q-NNN: 1` and `keep, fine` would decline, and `seen` reads `unrecognized`"), or widen the close test to reads_ok's case and blank handling.

### Stale
- None.

### Mostly Accurate
- **Claim 4** (`docs/working/research-2026-12-07-git-exec-state-c2.md:176`): "any other edit to the header … is an added line". Moving the Status field, or changing blanks inside it, adds no line.
- **Claim 9** (`docs/working/research-2026-12-07-git-exec-state-c2.md:209`): "(what this rule accepts)". The rule accepts a superset of the exact forms (any case, blanks).
- **Claim 14** (`scripts/lib/git-exec-state.sh:127-128`): the same as Claim 4, in the GES_ENTRY_AWK comment.
- **Claim 16** (`scripts/lib/git-exec-state.sh:148`): "has no Status field". It has no *last* Status field; an earlier one stays.

### Unverifiable
- None.

## Goal-Alignment Note
- Success criterion (restated verbatim): a code-fact-check report saved to /workspace/.worktrees/wt-2026-12-09-git-exec-state-accept-rule/docs/reviews/code-fact-check-report-2026-12-14-git-exec-state-accept-rule-final3-r2.md, with a `Commit: 486b3096` line at the top, in the skill's format.
- Answered: all ten fcbrief items. 1 (Claims 3, 13, 14), 2 (15), 3 (12), 4 (19, 11), 5 (18), 6 (10), 7 (21a, 21b, 9), 8 (22-26), 9 (3-9), 10 (1, 2, 16, 17, 20). On shared.md's convergence question: E4 ran ANSWER_AWK and GES_ENTRY_AWK side by side on 33 entry shapes and found no copy that accepts more than ANSWER_AWK. The only difference (the bare heading in a fence) refuses more. The one breadth mismatch found is between the skill's close rule and reads_ok, and the skill's side is the narrower one: it leaves entries open, it never accepts.
- Out of scope: code quality and design; cc-exit-scan.sh's tag-mode walk beyond its comment's caller claim; the iteration-3 Review/Size lines of research-2026-12-09 (excluded by shared.md); `test/cc-isolated-functions.bats` (not run).
- Escalate: none blocking-grade. Claim 21b is a doc fix (or a choice to widen the close test). It affects owner round-trips, not baseline safety.
