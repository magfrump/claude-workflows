Commit: 1681d9e4

# Security Review — feat/git-exec-state-c2 (dispatch 3, final confirming pass)

**Scope:** whole branch, `git diff e9e38cce...HEAD` minus `docs/reviews/`. Focus: the accept rule in `scripts/lib/git-exec-state.sh` (`ges_baseline`, `ges_objection`, `GES_ENTRY_AWK`, `GES_FILE_AWK`), and secret or value leakage. Surrounding code read: `scripts/lib/dev-cycle-read.sh` (`OPTION_AWK`, `ANSWER_AWK`, `ANSWERS_FILE_AWK`, `answers_index`, `check_answer`, `main_file`, `main_entry`, `isanswers`, `nul_list`), `scripts/dev-cycle.sh` (`--git-exec-baseline` wiring), `skills/dev-cycle/SKILL.md` section 7c, and `_snap_fail` in `devcontainer-config/cc-exit-scan.sh`.
**Date:** 2026-12-09
**Based on:** the Stage 1 merged fact-check summary (`docs/reviews/code-fact-check-report-2026-12-09-git-exec-state-c2-d3-r{1,2,3}.md`) and the shared brief.
**Threat model:** `docs/constraints.md` on main: H1, H2 and S1, as quoted in the brief. The branch does not change those lines.

## Trust Boundary Map

```
B1: [loop-writable git state: .git/config, hooks, worktrees/*, embedded repos, ~/.gitconfig] → [git_exec_snapshot tag mode (image copy, runs nothing)] → [raw tagged records]
B2: [raw tagged records] → [GES_PERL: drop by worktree layout, hash values and @-segments] → [digest text, baseline file, committed fyi entry]
B3: [questions entry text on main: Status, answer lines, hash line] → [check_answer + GES_SEEN_AWK (first answer) + GES_ENTRY_AWK (every answer-like line)] → [ges_baseline accept decision]
B4: [owner answers files docs/human-author/answers-* on main] → [answers_index (ANS_BAD) + ges_objection / GES_FILE_AWK] → [ges_baseline decline decision]
B5: [scan stderr on a read failure] → [ges_snapshot GES_WHY: tail -n1, scan_vis, @-segments hidden] → [digest NOT checked line, refuse line]
```

| Label | Source | Mutability | Trust per sink class |
|---|---|---|---|
| S1 | git config, hooks, attributes, worktree private dirs, global config | runtime-mutable (any loop) | UNTRUSTED for exec (never run), display (scan_vis) and secrets (hashed) |
| S2 | questions entry text on main's commit | runtime-mutable (agent-recorded, owner-answered) | UNTRUSTED toward the accept sink: acceptance must be positive, and every objection must decline |
| S3 | answers files on main | runtime-mutable (owner-written) | the owner's authority toward the decline sink; any unparsed mention must decline |
| S4 | the `Q-NNN` argument | request-time (cycle agent) | validated twice (`^Q-[0-9]+$` in dev-cycle.sh:145-146, check_answer row 1) before it reaches an awk program text |
| S5 | `cc-exit-scan.sh`, `cc-gitdir.sh`, `git-exec-state.sh` image copies | deploy-time (root-owned) | trusted (code; H1) |

What enters from outside: S1 git state, which stays data-only, and S2/S3 answer text, which decides the one write. The SKILL makes the baseline write autonomous: section 7c runs `--git-exec-baseline Q-NNN` once the entry is ANSWERED (SKILL.md:446). So the accept rule is the only thing between an owner's objection and a baseline that makes later digests read "unchanged". The assumption under review is that every place an owner objects is read as an objection before that write. For answers files, any line that names the ID declines. For the entry, only two line shapes are read, and the asymmetry is Finding 1.

## Findings

#### 1. An objection in the entry in any shape but `ID:` or `**answer…:` is not read, and the baseline is written over it

**Severity:** Medium
**Location:** `scripts/lib/git-exec-state.sh:110-123` (GES_ENTRY_AWK), `:184-185` (its use in ges_baseline)
**Boundary:** B3
**Move:** 11 (bypasses for the guardrail), 2 (implicit sanitization assumption)
**Confidence:** High (executed)
**Legibility-target:** for-author

Evidence (verbatim):
```
121	{ l = $0; sub(/^- /, "", l)
122	  if (index(l, id ":") == 1) print "A\t" NR "\t" option(substr(l, length(id) + 2))
123	  else if (tolower(l) ~ /^\*\*answer(:|ed| \()/) print "A\t" NR "\t" option(index(l, ":") ? substr(l, index(l, ":") + 1) : "") }'
112	# first colon read by option(), GES_SEEN_OPT's). A shape this parses worse than ANSWER_AWK reads unrecognized: it can only decline.
```
Elsewhere in the entry only the first answer line counts (GES_SEEN_AWK). Any later line that is neither `ID:` (after an optional `- `) nor a bold label matching `^\*\*answer(:|ed| \()` is skipped. If that later line is the owner changing their mind, the baseline is written anyway. Executed with a probe (`sec/probe.sh` in the scratch dir: a fresh repo, a real `dev-cycle.sh --git-exec-baseline Q-001`, current hash). The entry had `- **Answer:** seen` followed by one of the lines below. Each printed `baseline written: <hash>`:
`**Answer**: [2]`, `Answer: [2]`, `* Q-001: [2]`, `  - Q-001: [2]`, `> Q-001: [2]`, `Q-001 [2]`, `**Q-001:** [2]`, `- **Update (2026-12-10):** [2], revert it`, and Stage 1's `- **Answer:1:** [2]`. The last one is worse than "not read": GES_ENTRY_AWK reads the text after the label's first colon (`1:** [2]`) as keep.

Answers files close the same hole the other way: GES_FILE_AWK reads any line naming the ID as `mentioned`, which declines. The `**Q-001:** [2]` shape declines in an answers file (test case 7) but is written over in the entry. This is an honest slip, in scope under S1: the owner or the recording agent writes a second answer in an ordinary markdown shape. The cost is that a git-exec change the owner objected to, such as a hooksPath, a filter or an alias, becomes the baseline. Every later digest then reads it as "unchanged" without asking again. The line-112 comment and the research-doc residual claim this cannot happen ("can only decline"). Stage 1 refuted that claim by execution.

**Recommendation:** Make the entry reader fail closed the way GES_FILE_AWK does. Inside the entry, any line after the hash line that names the ID (case-insensitive, any prefix) or starts with an optional `>`, `*`, `-`, indent or `**` before `answer`/`update`/`Q-` reads `mentioned` (declines) unless it parses to keep. For a bold label, also take the text after `:**` when there is one, as ANSWER_AWK does. Then replace the comment at :110-112 and the research-doc residual with the rule as built, and add the shapes above to test case 7. A decline costs one owner line, so over-declining is the cheap error here (H2).

#### 2. A lowercase `q-NNN:` line in an answers file is not read at all

**Severity:** Medium
**Location:** `scripts/lib/git-exec-state.sh:134-142` (GES_FILE_AWK)
**Boundary:** B4
**Move:** 11
**Confidence:** Low (the mechanism is executed; how often an owner types a lowercase ID is unknown)
**Legibility-target:** for-author

Evidence (verbatim):
```
140	index(t, id ":") == 1 { r = substr(t, length(id) + 2); if (r ~ /^[ \t]*$/) pend = NR; else print NR "\t" option(r); next }
141	{ s = $0; while (match(s, /Q-[0123456789]+/)) { if (substr(s, RSTART, RLENGTH) == id) { print NR "\tmentioned"; next } s = substr(s, RSTART + RLENGTH) } }
```
Both the answer match and the mention match are case-sensitive. With the entry at `- **Answer:** seen` and the answers file holding `q-001: [2]`, the probe printed `baseline written`. ANSWERS_FILE_AWK (`/^Q-[0123456789]+:/`) has the same limit, so check_answer does not see the line either. The mention rule's purpose (A12(c)) is that a line not in the grammar still declines, and a case fold is an ordinary slip of that kind.

**Recommendation:** In GES_FILE_AWK's mention scan, compare `toupper()` of the token with the ID, so a lowercase mention reads `mentioned` and declines. Leave check_answer's grammar unchanged, because this reader only has to decline.

#### 3. An answer that starts `seen` accepts even when the rest of the line objects

**Severity:** Informational
**Location:** `scripts/lib/git-exec-state.sh:127` (GES_SEEN_OPT), `scripts/lib/dev-cycle-read.sh:1169-1184` (OPTION_AWK)
**Boundary:** B3
**Move:** 2
**Confidence:** High (executed)
**Legibility-target:** for-orchestrator-synthesis

Evidence (verbatim):
```
127	GES_SEEN_OPT='function option(span,   s) { s = span; sub(/^[ \t*]+/, "", s); if (tolower(substr(s, 1, 4)) == "seen") s = "keep" substr(s, 5); return option0(s) }
```
`- **Answer:** seen, but revert the hooksPath first` and `- **Answer:** seen — no, revert it` both printed `baseline written`. This follows OPTION_AWK's leading-token rule and the owner's Q-434 [2] wording ("an answer starting seen"). The reader lib lists the same-line prose refusal as a known limit. Nothing here breaks a stated property. The note is that for an fyi acknowledgment, "seen" is often followed by a caveat, and the consequence of the accept here is larger than an option reading.

**Recommendation:** None required. If the owner wants it, accept `seen` only when nothing but punctuation or whitespace follows it, and decline otherwise.

## Untested bypass candidates

- An objection written only in a commit message or a PR reply (the questions grammar says the owner may answer "anywhere"). No reader in the lib looks at these. Not tested, because by design the cycle records answers in the entry or an answers file.
- An objection inside an HTML `<details>` block or a blockquote in an answers file that names the ID. By reading the code it should decline as `mentioned` (line 141 matches any line), but it was not executed.
- An answers file whose objection sits inside a fenced block (fence lines are skipped, as in ANSWERS_FILE_AWK; listed in the research residuals). Not re-tested this pass.

## Endorsement Claims

- **Claim:** The awk program text built at git-exec-state.sh:153 receives an ID that has passed `^Q-[0-9]+$` twice: dev-cycle.sh:145-146 and check_answer row 1, reached first at :171.
  **Location:** `scripts/lib/git-exec-state.sh:153`, `scripts/dev-cycle.sh:145-146`
  **Evidence:** read-static
  **Verified:** the dev-cycle.sh argument test and check_answer's first test; ges_objection is called only from ges_baseline after check_answer.
  **Not verified:** any other caller that sources the lib and calls ges_objection directly (none found by grep in scripts/).
  **Legibility-target:** for-orchestrator-synthesis
- **Claim:** An unreadable answers file of any date, a non-100644 entry or a listing failure makes ges_baseline print `refuse baseline:` and write nothing.
  **Location:** `scripts/lib/git-exec-state.sh:148-153,189-190`
  **Evidence:** executed (bats case 7's never-closed fence case; Stage 1 replicates)
  **Verified:** ANS_BAD non-empty → exit 2 → refuse; a failed main_file → exit 2.
  **Not verified:** a `git ls-tree` that succeeds but omits an entry (a partial-clone tree).
  **route: code-fact-check**
  **Legibility-target:** for-orchestrator-synthesis
- **Claim:** The two pass-through case patterns at :175-176 match check_answer rows 17-19 and none of rows 12, 14-16 (a `/` cannot sit inside an answers-file NAME, so ` but docs/human-author/answers-` cannot come from a path).
  **Location:** `scripts/lib/git-exec-state.sh:172-178`
  **Evidence:** read-static
  **Verified:** each check_answer message text in dev-cycle-read.sh:1407-1466 compared with the patterns; an open entry that reaches them is refused later at :187.
  **Not verified:** messages from a future change to check_answer's wording.
  **Legibility-target:** for-orchestrator-synthesis
- **Claim:** Decline and refuse lines print only paths, line numbers and fixed reading words (`keep`, `drop`, `done`, `unrecognized`, `mentioned`), never answer or config text. GES_WHY prints the scan's one-line `_snap_fail` text with `@`-segments hidden.
  **Location:** `scripts/lib/git-exec-state.sh:66,155,184-191`
  **Evidence:** read-static, plus the probe's output lines
  **Verified:** the printf formats and the awk print statements; `_snap_fail` folds non-printable bytes.
  **Not verified:** a token in a non-`@` path segment that appears in a `cannot stat %s` reason (the research doc's acknowledged made-local-path residual).
  **Legibility-target:** for-orchestrator-synthesis

## Primitive sweep

Primitive: an awk or perl program built from shell text (code injection)
| Call site | Source | Guard | Disposition |
|---|---|---|---|
| `git-exec-state.sh:153` `printf 'BEGIN { id = "%s" }' "$1"` | S4 | `^Q-[0-9]+$` twice | cleared |
| `git-exec-state.sh:181-182` `awk -v id="$1"` | S4 | passed as a -v value, not program text | cleared |
| `git-exec-state.sh:184` `awk -v f="$f"` | constant path | none needed | cleared |
| `git-exec-state.sh:67` `perl -e "$GES_PERL" "$GES_DATA"` | code constants | none needed | cleared (DATA is a constant regex) |
| `git-exec-state.sh:70,74` `awk -v re="$GES_ALLOW"` | code constant | none needed | cleared |

Primitive: file write
| Call site | Source | Guard | Disposition |
|---|---|---|---|
| `git-exec-state.sh:198-199` mktemp + `mv -f` to `cw-git-exec-state` | common git dir (git rev-parse) | `! -d`, the accept rule | the write itself is cleared (the rename replaces a link, never follows it); the accept gate in front of it is Findings 1-2 |

Primitive: source (exec of code)
| Call site | Source | Guard | Disposition |
|---|---|---|---|
| `git-exec-state.sh:20` `source "$GES_SCAN"` | S5 | physical-path resolution, regular file, `bash -n` | cleared (converged in earlier passes; unchanged in 1681d9e4) |
| `dev-cycle.sh:235` `source "$GES_LIB"` | S5 | regular file, not a link | cleared (unchanged) |

## Summary Table

| # | Finding | Severity | Boundary | Location | Confidence |
|---|---------|----------|----------|----------|------------|
| 1 | An entry objection in any shape but `ID:`/`**answer…:` is not read; the baseline is written over it | Medium | B3 | `scripts/lib/git-exec-state.sh:110-123,184-185` | High |
| 2 | A lowercase `q-NNN:` line in an answers file is not read | Medium | B4 | `scripts/lib/git-exec-state.sh:134-142` | Low |
| 3 | An answer starting `seen` accepts even when the rest of the line objects (per Q-434 [2]) | Informational | B3 | `scripts/lib/git-exec-state.sh:127` | High |

## Overall Assessment

Dispatch 3 closes what it set out to close. The Opened: window is gone. Answers-file lines outside the grammar decline. A second `ID:` or `**Answer…:` line in the entry is read. Faults refuse, and conflicts decline. No regression was found elsewhere: the scan, GES_PERL, staging and the source paths are unchanged in 1681d9e4, and the leak surfaces print only fixed words and paths. One asymmetry is left. The answers-file reader fails closed on any mention, but the entry reader recognizes only two line shapes. A second, ordinary-markdown objection in the entry (`**Answer**: [2]`, `**Q-001:** [2]`, `> Q-001: [2]`) lets the cycle write the baseline autonomously. The research residual and the :112 comment say this cannot happen. This is fixable in place: give GES_ENTRY_AWK GES_FILE_AWK's "anything that names the ID declines" rule, and fold case in both readers. No findings beyond these within the code paths read; endorsement claims are pending execution verification.

## Goal-Alignment Note
- Success criterion (restated verbatim): a security review saved at the path below, structured per the security-reviewer skill, with a Goal-Alignment Note.
- Answered: yes. Accept rule and leakage reviewed, with executed probes; the rest of the branch was checked for regression from 1681d9e4.
- Out of scope: hostile-loop forgery of entries and the baseline (S1); acknowledged residuals A7, A8 and A10.
- Escalate: Finding 1 refutes the A12 closure claim for the entry side (Stage 1's Incorrect verdict plus r3's escalation, confirmed with seven more shapes). The orchestrator should treat A12 as still amber.
- Decisions I made: Finding 2 is rated Medium under the floor rule despite Low likelihood; Finding 3 is Informational because it matches the owner's own Q-434 [2] wording.
