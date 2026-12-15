Commit: c74f03ff

# Code Fact-Check Report

**Repository:** claude-workflows (worktree `/workspace/.worktrees/wt-2026-12-15-git-exec-state-answer-filter`)
**Scope:** branch `feat/git-exec-state-answer-filter` against main (`git diff refs/heads/main...HEAD -- . ':!docs/reviews'`, 14 files) plus the six commit messages `refs/heads/main..HEAD`
**Checked:** 2026-12-15
**Commit:** c74f03ff
**Replication:** k=1 (loop pass, decision 031)
**Total claims checked:** 54
**Summary:** 41 verified, 8 mostly accurate, 2 stale, 3 incorrect, 0 unverifiable

Hallucination-pattern log read (`docs/reviews/hallucination-patterns.md`, 8 patterns). No claim here matches a logged fabrication; claim 14 resembles the logged count-mismatch family (a stated count that its own list contradicts) but names no fabricated symbol. Nothing is appended to the log (no fabricated symbol, API or flag found; and the brief allows writing only this file).

Execution provenance shared by the executed claims (scratch dir `S=/tmp/claude-1000/s/622962105688/scratchpad/2026-12-15-git-exec-state-answer-filter/p1-fc`):

- E1 (2026-12-15T06:07:05Z, cwd `$S/t`): `timeout 600 bats -f 'accept rule is a filter' corpus.bats`, exit 0. `corpus.bats` is `test/scripts/git-exec-state.bats` with only two edits: `DC` pinned to the worktree's `scripts/dev-cycle.sh`, and `both` appending `LABEL<TAB>outcome-word<TAB>--check-answer line` per case to `$S/corpus.log`. Output: `$S/corpus-run.txt`, `$S/corpus.log`.
- E2 (2026-12-15T06:10:42Z, cwd worktree): `timeout 600 bats test/scripts/git-exec-state.bats`, exit 0, 11/11 ok. Output: `$S/ges-bats.txt`. Same call: `timeout 300 bats -f "image-lag paths are GATE_CODE|Keep its shape|0.1" test/scripts/build-loop-orchestrator.bats`, exit 0, 4/4 ok. Output: `$S/blo-bats.txt`.
- E3 (2026-12-15T06:12:27Z, cwd `$S/mut`): a copy of `scripts/` and `devcontainer-config/` with `ges_baseline`'s first case arm widened to `"keep $1"|"unrecognized $1") ;;`, then `timeout 600 bats -f 'accept rule is a filter' $S/t/mut.bats`, exit 1. The first failure was `seen, then: 1. **Answer:** [2]: written, but --check-answer: unrecognized Q-001`. Output: `$S/mut-run.txt`.
- E4 (2026-12-15T06:12:44Z, cwd `$S/c4241`, `git archive 4241b8c4 scripts devcontainer-config test/scripts/git-exec-state.bats`): `timeout 600 bats -f 'accept rule|baseline mode refuses' test/scripts/git-exec-state.bats`, exit 1, both tests not ok. Output: `$S/c4241-run.txt`.
- E5 (cwd worktree): `git diff --name-only refs/heads/main...6df3f0f4 | sort > $S/a.txt; git show --name-only --format= a51fee8b | sort > $S/b.txt; diff a.txt b.txt` gave 100 = 100 paths and no diff. `git diff --quiet 6df3f0f4 a51fee8b -- P` differs only for the three named paths. Then `git diff --numstat refs/heads/main...C -- . ':!docs'` summed for C in a51fee8b, 6c96f1b8, f9b1bac7 and HEAD: 752, 652, 652 and 652. The output is quoted in claims 13 and 50; the list files are `$S/a.txt` and `$S/b.txt`.

---

## Claim 1: "Tag mode (git_exec_snapshot's third argument "tags"; the dev-cycle digest's section 7c, scripts/lib/git-exec-state.sh, is its one user, and the launcher never sets it): every record ends with one more field, its context ... A C record also gets, before that, its entry's position in its file ... Off, the records and the walk are as before."

**Location:** `devcontainer-config/cc-exit-scan.sh:180-193`
**Type:** Behavioral / Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the record shape in tag mode, that the launcher's two call sites pass two arguments, and that stripping the tag fields from tagged records gives the untagged records on the test fixture. It does not establish that the context assignment is right for every topology (worktree contexts reached through rewrite hits are covered only by code reading).

Every record goes through one appender: `_snap_add() { if [ -n "$_snap_tagon" ]; then _snap+="$1"$'\t'"$_snap_tag"$'\n'; else _snap+="$1"$'\n'; fi }` (`cc-exit-scan.sh:196-198`). `grep -n '_snap+='` finds only that line. The C position: `n=$((n + 1)); [ -z "$_snap_tagon" ] || rec+=$'\t'"$n"` (`:523`). The launcher calls are `git_exec_snapshot "$ws" "$lws"` (`cc-isolated.sh:954`, `cc-exit-scan.sh:1341`). In E2, test 7 ("tag mode only adds fields") passed: tagged records with the last field, and for C the position too, removed equal the plain run's records.

**Evidence:** `devcontainer-config/cc-exit-scan.sh:180-198`, `devcontainer-config/cc-exit-scan.sh:519-524`, `devcontainer-config/cc-isolated.sh:954`, `devcontainer-config/cc-exit-scan.sh:1341`, `test/scripts/git-exec-state.bats:208-218`, `$S/ges-bats.txt`

---

## Claim 2: ""tags" turns on tag mode ...; each kind and file after it is recorded in the main context like the checkout's own (a config walked with its includes, an attributes file), when it exists"

**Location:** `devcontainer-config/cc-exit-scan.sh:993-996`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers `_snap_extra`'s dispatch and the context it runs in. It does not establish include-following for every include form in the global config.

`_snap_extra "${@:4}"` runs in the main block, after `_snap_host_config` and before the embedded-repo loop sets `_snap_tag` (`:1040`), so `_snap_tag` is still `-`. `_snap_extra` handles `config) _snap_opt config "$2" ...; if [ -f "$2" ]; then _snap_config "$2" "$_snap_ws"` and `attributes) _snap_opt attributes "$2"` (`:975-985`). `_snap_opt` records only a path that exists. Tests 2 (`+ alias.z #` from `$HOME/g.inc`, an include of the global config) and 9 passed in E2.

**Evidence:** `devcontainer-config/cc-exit-scan.sh:974-986`, `devcontainer-config/cc-exit-scan.sh:1034-1042`, `test/scripts/git-exec-state.bats:96-99`

---

## Claim 3: "scripts/lib/git-exec-state.sh sources the exit scan from ../../devcontainer-config/, as in the repo."

**Location:** `devcontainer-config/install.sh:510`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the staged layout (scripts at `claude-home/scripts`, the scan at `claude-home/devcontainer-config/`) and `GES_SCAN`'s path. It does not establish the host-side image build after staging (the research doc's host checks, not run).

`extract_commit` moves each item to `"$dir/$(basename "$item")"` (`install.sh:294`). `CLAUDE_HOME_SRC` includes `scripts` (`:146`), so scripts land at `claude-home/scripts`. The new lines extract the two scan files into `$stage/claude-home/devcontainer-config` (`:511-512`). The lib resolves `GES_SCAN="$(cd -P -- "$(dirname -- "${BASH_SOURCE[0]}")/../.." ...)/devcontainer-config/cc-exit-scan.sh"` (`git-exec-state.sh:13`), which is `claude-home/devcontainer-config/cc-exit-scan.sh`. `test/cc-isolated-functions.bats:914` asserts the staged files' contents.

**Evidence:** `devcontainer-config/install.sh:146`, `devcontainer-config/install.sh:268-295`, `devcontainer-config/install.sh:509-513`, `scripts/lib/git-exec-state.sh:13`

---

## Claim 4: "... once answered, run the baseline mode with its ID (the skill's step 0.4 lines)."

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:133`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers where the 7c lines sit in the skill. It does not check the rest of that bullet.

Under `### 0. Start and digest` (`SKILL.md:277`), item `4. **The digest**: ` starts at `SKILL.md:440`, and the 7c lines follow it at `:445-448`.

**Evidence:** `skills/dev-cycle/SKILL.md:277`, `skills/dev-cycle/SKILL.md:440-448`

---

## Claim 5: "Replaced by section 9 ...; Its rule, its residuals and the code it describes (`GES_ENTRY_AWK`, `GES_ADDED_AWK`, `GES_FILE_AWK`, `ges_filed`) are no longer in the lib."

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:169`
**Type:** Staleness
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the four named symbols' absence from scripts, tests and skills. It does not re-verify the four overstatements the paragraph attributes to rubric row A23.

`grep -rn 'GES_OK_AWK\|GES_ENTRY_AWK\|GES_ADDED_AWK\|GES_FILE_AWK\|ges_entry\|ges_at\b\|ges_filed\|ges_files' scripts test skills` gives no hits (paraphrased — no quote available because the claim covers absence of code). At a51fee8b they were at `git-exec-state.sh:116`, `:132`, `:150`, `:162`, `:170`, `:178`, `:184` and `:196`.

**Evidence:** `scripts/lib/git-exec-state.sh:1-152`

---

## Claim 6: "Branch `feat/git-exec-state-answer-filter`, from the default branch at 5913dbe1; the unit's paths came over from `feat/git-exec-state-accept-rule` at 6df3f0f4 in one commit (a51fee8b; the three paths main had changed since the branch point took that branch's own diff, applied cleanly)."

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:221`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the merge base, the path set and which paths differ from 6df3f0f4. It does not establish that `git apply -3` produced no conflicts (only that the result differs in exactly those three paths).

`git merge-base HEAD refs/heads/main` is `5913dbe1...`. E5: the path lists of `main...6df3f0f4` and of a51fee8b are identical (100 paths), and a51fee8b differs from 6df3f0f4 only in `devcontainer-config/install.sh`, `test/cc-isolated-functions.bats` and `test/scripts/build-loop-orchestrator.bats`.

**Evidence:** `$S/a.txt`, `$S/b.txt`, `docs/working/research-2026-12-07-git-exec-state-c2.md:221`

---

## Claim 7: "1. `check_answer ID` ... prints exactly `keep ID`. That is: the entry is marked ANSWERED, its first answer line reads `[1]`, `1` or `keep` by the cycle's option rule, and no answers file in its window reads another option."

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:227`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the "That is" restatement of when `check_answer` prints `keep ID`. It does not establish the option rule's full word list (ANSWER_AWK not re-traced).

The mechanism is right: `ges_baseline` writes only on `"keep $1"`. The restatement leaves out conditions `check_answer` also applies before printing `keep ID`. Row 20 skips a closed-from-file entry whose cited file line no longer reads that option: `if [[ "$hit" =~ ^(keep|drop|done)$ && "$rec" == "$a: ["[123]"] (from docs/human-author/answers-"*")" && -z "$cl" ]]; then echo "skip $a: ..."` (`dev-cycle-read.sh:1482-1483`). The corpus case "the file line changed after the close" shows this. Every skip (rows 3-11, 14-15) blocks it too, and a file older than the window but changed since is also compared (`:1466-1467`). Precise version: "prints `keep ID`: the entry is ANSWERED and reads keep, and no skip row of `check_answer`'s table applies (conflicting answers-file lines, an unreadable file, a closed file answer no longer backed, and so on)."

**Evidence:** `scripts/lib/dev-cycle-read.sh:1344-1365`, `scripts/lib/dev-cycle-read.sh:1452-1486`

---

## Claim 8: "Anything else prints one line and writes nothing: `declined: ...` when `check_answer` prints `drop ID`, `done ID` or `unrecognized ID` ...; `refuse baseline: ...` when it prints `open ID`, an answers file's reading of an open entry (`OPTION ID from PATH:LINE`), a skip ... or a line in no known shape, and when the heading is not a 7c heading; `changed again: ...` when the heading names another hash. The property ... holds by construction ... The lib reads no line of the questions files or the answers files itself. The differential test ... asserts the stronger two-way form"

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:233-235`
**Type:** Behavioral / Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `ges_baseline`'s case arms, the single write site, and the differential test over its 114 cases including a widening mutation. It does not establish the two-way property for entry texts outside the corpus (the "only if" direction holds by construction; the "if" direction is tested, not proven).

```bash
# scripts/lib/git-exec-state.sh:127-140
  check_answer "$1" > "$2/answer"; out="$(< "$2/answer")"
  case "$out" in
    "keep $1") ;;
    "drop $1"|"done $1"|"unrecognized $1")
      ges_decline ...; return ;;
    "open $1") ges_refuse ...; return ;;
    "skip $1: "*) ...; ges_refuse "${out//$'\n'/ }"; return ;;
    *)  [[ "$(answer_word "$out" "$1")" == "$out" ]] && ges_refuse "--check-answer printed a line in no known shape for $1" \
        || ges_refuse "$1 is not marked ANSWERED ... an answers file answers it ..."
      return ;;
  esac
  [[ "$ANSWER_HEADING" =~ ^"$1 · $GES_SLUG"([0123456789abcdef]{16})$ ]] || { ges_refuse ...; return; }
(excerpt ends :140; enclosing ges_baseline() continues to :148 — read)
```

The only write is `mv -f -- "$t" "$b"` at `:146`, reached only past `"keep $1"`. `changed again` is at `:144`. E1 passed with 64 writes, 39 declines and 11 refusals. E3 widened the first arm to admit `unrecognized`, and the test failed.

**Evidence:** `scripts/lib/git-exec-state.sh:124-148`, `test/scripts/git-exec-state.bats:48-59`, `$S/corpus-run.txt`, `$S/corpus.log`, `$S/mut-run.txt`

---

## Claim 9: "1. The printed line, compared whole, plus `ANSWER_HEADING` pinned to the hash: `build-loop.sh`'s `approval()` pattern for a merge entry (`keep ID` and the heading `ID · merge-STEM-SHA12`)." (and the table row "✓ the merge gate's mechanism")

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:241`
**Type:** Architectural
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the comparison between `approval()` and `ges_baseline`. It does not judge which is right.

`approval()` does not compare the printed line whole. It strips an answers file's suffix first and accepts `keep ID from PATH:LINE`: `r="$(answer_word "$raw" "$1")"` then `case "$r" in "keep $1") ;;` (`build-loop.sh:1996-2000`). The heading pin is the same pattern: `[[ "$ANSWER_HEADING" == "$1 · $s" ]]` (`:2007`). The same doc's candidate 11 ("also accepting an open entry that an answers file answers ..., as `approval()` does", `:252`) states the difference, so the doc as a whole is not misleading. Precise version: "approval()'s pattern, minus its acceptance of an answers file's reading of an open entry."

**Evidence:** `scripts/build-loop.sh:1990-2009`, `docs/working/research-2026-12-07-git-exec-state-c2.md:241`, `docs/working/research-2026-12-07-git-exec-state-c2.md:252`

---

## Claim 10: "An open entry that an answers file answers (`keep ID from PATH:LINE`) refuses until the cycle has closed it ... The suffix is classified with the lib's `answer_word`" / "R3's case ... reads `drop` ... or `unrecognized` ..., and neither writes." / "the two globs over rows 17 to 19 are gone (rubric row A21)."

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:282-286`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the open-entry file answer, the four R3 corpus cases and the absence of row-wording globs. It does not establish R3-shaped histories beyond the four in the corpus.

`answer_word` is called at `git-exec-state.sh:135`. The arm `"skip $1: "*)` (`:133`) matches only the skip prefix, not row wording. E1 log: `an open entry a file answers	refuse baseline	keep Q-001 from docs/human-author/answers-12-9-26.txt:1`. Also: `R3: Q-001: [2], a two-commit move, Q-001: seen	declined	drop Q-001`, and `R3: No, revert this., a two-commit move, Q-001: seen	declined	unrecognized Q-001`.

**Evidence:** `scripts/lib/git-exec-state.sh:128-138`, `test/scripts/git-exec-state.bats:168-176`, `test/scripts/git-exec-state.bats:202-205`, `$S/corpus.log`

---

## Claim 11: "The rule touches `check_answer` at two points only: the printed line, compared whole with `keep ID`, and `ANSWER_HEADING`. ... If it adds a new printed shape for an answered entry, `ges_baseline`'s last case arm refuses it as a line in no known shape. The skill's 7c paragraph names `keep Q-NNN from PATH:LINE` once"

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:294`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the lib's coupling points and the `*)` arm's handling of an unknown shape. It does not establish what a future range-line change will print.

`ges_baseline` reads only `$2/answer` and `ANSWER_HEADING` from `check_answer` (`:127`, `:139`). An unknown line that `answer_word` leaves unchanged takes `ges_refuse "--check-answer printed a line in no known shape for $1"` (`:135`). A shape starting `keep ID from ` would take the other refusal at `:136`, which still refuses. `grep -o 'keep Q-NNN from PATH:LINE' SKILL.md | wc -l` gives 1.

**Evidence:** `scripts/lib/git-exec-state.sh:127-139`, `skills/dev-cycle/SKILL.md:447`

---

## Claim 12a: "The corpus holds both forms (64 of its 114 cases write a baseline at 6c96f1b8, 39 decline and 11 refuse"

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:300`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the counts at HEAD, where `scripts`, `test` and `devcontainer-config` are byte-identical to 6c96f1b8 (`git diff --stat 6c96f1b8 HEAD -- scripts test devcontainer-config` is empty). It does not establish counts under another `check_answer` version.

E1's per-case log, counted by outcome word: 64 `baseline written`, 39 `declined`, 11 `refuse baseline`, 114 in all. The three extra lines in the 117-line file are continuation lines of labels that hold a newline. A hand count of the `both` calls in `git-exec-state.bats:144-207` also gives 114 (22 shapes × 3 + 5 + 9 + 2 + 1 + 1 + 1 + 4 + 1 + 1 + 1 + 1 + 1 + 1 + 1 + 4 + 1 + 10 + 1 + 1 + 1).

**Evidence:** `$S/corpus.log`, `test/scripts/git-exec-state.bats:144-207`

---

## Claim 12b: "41 of those have an objection-shaped line beside `Q-001: [1]`"

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:300`
**Type:** Configuration
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers the writing cases from the shapes loop. It does not settle which other cases the author meant to count as "objection-shaped".

In E1, 41 of the 44 shapes-loop cases (`[1], then: SHAPE` and `SHAPE, then [1]`) write. The three that do not are `Q-001: seen, but revert it, then [1]` and `- **Answer:** seen, then [1]`, both `unrecognized`, and `Q-001: [2] (from ...), then [1]`, a row-20 skip. Other writing cases also carry an objection beside an accept word. `R3: No, revert this., a two-commit move, Q-001: [1]` has a separate objection line beside `Q-001: [1]` and writes. `Q-001: [1], but revert it` and `Q-001: keep, but revert it` put it on the same line. So 41 is the shapes-loop count. Under the sentence's own wording the count is at least 42 (43 to 44 if same-line text counts as "beside"). Precise version: "41 of the shapes loop's cases, plus R3's prose-objection case and the two same-line cases".

**Evidence:** `$S/corpus.log`, `test/scripts/git-exec-state.bats:151-155`, `test/scripts/git-exec-state.bats:160`, `test/scripts/git-exec-state.bats:176`

---

## Claim 13: "752 code lines at the carry-over commit a51fee8b, limit ~800" (section 9's Size), with commit 6c96f1b8's "Size: 652 code lines against main (752 at a51fee8b)"

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:303-305`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `git diff --numstat refs/heads/main...C -- . ':!docs'` added+removed. It does not establish the two-dot form the doc quotes (main has moved; the three-dot form matches the branch's own change).

E5: a51fee8b `691 61 752`; 6c96f1b8, f9b1bac7 and HEAD `589 63 652`.

**Evidence:** E5 output above, `docs/working/research-2026-12-07-git-exec-state-c2.md:303-305`

---

## Claim 14: "`scripts/lib/git-exec-state.sh` (257 lines at the carry-over commit a51fee8b) ... Lines 109 to 253 are the added-lines rule: three awk programs that read the entry and the answers files (`GES_OK_AWK`, `GES_ENTRY_AWK`, `GES_ADDED_AWK`, `GES_FILE_AWK`) and five functions (`ges_entry`, `ges_at`, `ges_filed`, `ges_files`, `ges_baseline`)."

**Location:** `docs/working/research-2026-12-15-git-exec-state-answer-filter.md:14`
**Type:** Configuration
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the counts in this sentence at a51fee8b. It does not affect any code (doc only).

The sentence says "three awk programs" and names four. At a51fee8b there are four awk definitions: `116:GES_OK_AWK='`, `132:GES_ENTRY_AWK='`, `150:GES_ADDED_AWK='`, `162:GES_FILE_AWK='`. The same doc's plan says "delete the four awk programs" (`:59`). The function range also holds `ges_refuse` and `ges_decline` (`213:ges_refuse()`, `214:ges_decline()`), so it has seven functions, not five. The 257-line total is right. This is a doc/comment-only claim; no caller relies on it.

**Evidence:** `git show a51fee8b:scripts/lib/git-exec-state.sh` lines 116-215, `docs/working/research-2026-12-15-git-exec-state-answer-filter.md:59`

---

## Claim 15: "`check_answer` (`scripts/lib/dev-cycle-read.sh:1419`) prints one line per ID ..."

**Location:** `docs/working/research-2026-12-15-git-exec-state-answer-filter.md:15`
**Type:** Staleness
**Verdict:** Stale
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the line reference. The behavioural description in the same bullet (printed shapes, ANSWER_HEADING set for every non-skip) checks out against `:1414-1486`.

At a51fee8b `check_answer()` was at line 1419. 6c96f1b8 removed comment lines above it, and it is now at `scripts/lib/dev-cycle-read.sh:1414` (`check_answer() {`). The "What exists" section describes the carried state, but it is not marked as such.

**Evidence:** `scripts/lib/dev-cycle-read.sh:1414`

---

## Claim 16: "`build-loop.sh`'s `approval()` (`scripts/build-loop.sh:1990-2009`) is the gate's reader for a merge entry: `check_answer` in its own shell with its output to a file, `keep ID` required, and `ANSWER_HEADING` compared whole ..."

**Location:** `docs/working/research-2026-12-15-git-exec-state-answer-filter.md:17` (and "Prior art", `:31`: "The new rule is that pattern with a fingerprint in place of a tip.")
**Type:** Architectural
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers `approval()`'s accept condition. It does not establish anything about `file_cleared`, the other `answer_word` caller.

The line range and the in-shell call are right: `check_answer "$1" > "$GATE_TMP/answer"; raw="$(< "$GATE_TMP/answer")"` (`build-loop.sh:1995`). But "keep ID required" holds only after `answer_word` strips an answers file's suffix (`r="$(answer_word "$raw" "$1")"`, `:1996`; `case "$r" in "keep $1") ;;`, `:2000`). So `approval()` also accepts `keep ID from PATH:LINE` for an open entry, which `ges_baseline` refuses. "That pattern" (`:31`) needs the qualifier "without the answers-file acceptance".

**Evidence:** `scripts/build-loop.sh:1990-2009`

---

## Claim 17: "The reads run nothing ... (H1, H2; tests 10 to 12 of `test/scripts/git-exec-state.bats`)" and "The baseline file `cw-git-exec-state` ... is written only by `ges_baseline` (test 9's "writes only its own file")."

**Location:** `docs/working/research-2026-12-15-git-exec-state-answer-filter.md:23`, `:27`
**Type:** Staleness
**Verdict:** Stale
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers the test numbers. The invariants themselves are Verified (claims 29 and 30).

At a51fee8b there were 12 tests, and 10 to 12 were the scan-link, reads-run-nothing and failed-comparison tests. Commit 4241b8c4 merged two tests into one, so at HEAD those tests are 9 to 11, and "writes only its own file" is in test 8. E2's listing: `ok 8 the baseline mode refuses unless ...`, `ok 9 a scan beside a link ...`, `ok 10 the reads run nothing ...`, `ok 11 a comparison that fails ...`. The Invariants section reads as current, so its numbers drifted with this branch's own step 1.

**Evidence:** `$S/ges-bats.txt`, `test/scripts/git-exec-state.bats:219-291`

---

## Claim 18: "`--git-exec-baseline` prints one line and exits 0: `baseline written: HASH`, `changed again: ...`, `declined: ...` or `refuse baseline: WHY` (`scripts/dev-cycle.sh:91-92`...)"

**Location:** `docs/working/research-2026-12-15-git-exec-state-answer-filter.md:24`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers stdout for a valid ID once a default branch is found. It does not cover the exit-1 usage and no-default-branch paths (claim 25), or stderr.

Same evidence as claims 24 and 36. The header text now runs to `:93`.

**Evidence:** `scripts/dev-cycle.sh:91-93`, `scripts/dev-cycle.sh:236-240`, `$S/ges-bats.txt`

---

## Claim 19: Failure-modes table: "A `check_answer` output shape the rule does not model | The `*)` arm refuses, naming the line (H2)"

**Location:** `docs/working/research-2026-12-15-git-exec-state-answer-filter.md:88`
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers what the `*)` arm prints. It does not affect the refusal itself, which holds.

The arm refuses but does not name the line. It prints only the ID: `ges_refuse "--check-answer printed a line in no known shape for $1"` (`git-exec-state.sh:135`). `$out` does not appear in that message. A reader who expects the unknown line in the refusal (to diagnose it, as H2 "NOT checked — WHY" suggests) will not find it. This is doc-only (the code's behaviour is a safe refusal), and no caller depends on the text.

**Evidence:** `scripts/lib/git-exec-state.sh:134-137`

---

## Claim 20: Failure-modes table: "An answer for an older fingerprint writes today's state | The heading pin: `changed again` unless the heading names the current hash's first 16 digits; a corpus case"

**Location:** `docs/working/research-2026-12-15-git-exec-state-answer-filter.md:87`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers where the `changed again` case is tested. The guard itself is Verified (claim 36).

The guard is right (`git-exec-state.sh:144`). But the differential corpus never changes the state (`h` is computed once, `:145`), so no corpus case reaches `changed again`. The tested case is in test 8: `git config core.sshCommand ssh; bmode; [[ "$output" == "changed again: "*...` (`git-exec-state.bats:234-236`). Precise version: "a test-8 case".

**Evidence:** `test/scripts/git-exec-state.bats:145`, `test/scripts/git-exec-state.bats:233-237`

---

## Claim 21: Pre-mortem bypass families 1-6 and their named defences ("Covered (differential test)", "Covered (tested)", "Not covered, by design")

**Location:** `docs/working/research-2026-12-15-git-exec-state-answer-filter.md:101-106`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each named defence's existence in code and a passing test for each "Covered (tested)". It does not establish completeness of the family list.

1 is the single write site behind `"keep $1"`, with E1 and E3. 2 is the corpus `-` cases; E1 shows `[1], then: No, revert this.` written. 3: `a file line that reads another option` refuses with a row-17 skip. 4: test 8's `changed again`. 5: test 8's `merge-x-0123456789ab` heading refuses (`git-exec-state.bats:227-230`). 6: `an answer line in an entry still OPEN` and `an open entry a file answers` refuse (E1 log).

**Evidence:** `$S/corpus.log`, `$S/ges-bats.txt`, `test/scripts/git-exec-state.bats:162`, `test/scripts/git-exec-state.bats:193`, `test/scripts/git-exec-state.bats:202`, `test/scripts/git-exec-state.bats:227-237`

---

## Claim 22: "`seen` no longer accepts, in session or in a file" / "Rubric rows A21 ... and A22 ...: both are closed by removal, the matched wording and the copy are gone"

**Location:** `docs/working/research-2026-12-15-git-exec-state-answer-filter.md:112-113`
**Type:** Behavioral / Staleness
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `seen` as the owner's answer (entry line, filed-answered entry, or an answers file answering an open entry) and the removal of the globs and the entry-grammar copy. It does not cover an answers-file `seen` beside an entry already answered `[1]`: that writes, because the entry's `[1]` is the answer (E1: `a file line --check-answer may not read: Q-001: seen	baseline written	keep Q-001`).

E1: `Q-001: seen	declined	unrecognized Q-001`; `filed already answered seen	declined`. An open entry's file answer refuses whatever it reads (claim 10). A21's two `"skip $1: its entry ... reads "*" but docs/human-author/answers-"*)` globs (a51fee8b `:219-220`) are gone, and `GES_ENTRY_AWK` (A22's copy) is gone (claim 5). The brief also asked about A24: neither research doc claims A24 is closed. Its subject, `ges_names`, is also absent from the lib (`grep -n ges_names` gives no hits), so it is closed by removal too, though not recorded as such.

**Evidence:** `$S/corpus.log`, `scripts/lib/git-exec-state.sh:124-148`

---

## Claim 23: build-loop.sh header: GATE_CODE covers "scripts/build-loop.sh, d6.sh, dev-cycle.sh, questions.sh, anything under scripts/lib/ or skills/dev-cycle/, and devcontainer-config/cc-exit-scan.sh and cc-gitdir.sh"

**Location:** `scripts/build-loop.sh:573-577`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the header against `GATE_CODE`. It does not test case-folding of paths.

`GATE_CODE='^scripts/(build-loop|d6|dev-cycle|questions)\.sh$|^scripts/lib/|^skills/dev-cycle/|^devcontainer-config/cc-(exit-scan|gitdir)\.sh$'` (`dev-cycle-read.sh:1064`).

**Evidence:** `scripts/lib/dev-cycle-read.sh:1064`, `scripts/build-loop.sh:573-577`

---

## Claim 24: "--git-exec-baseline  write section 7c's baseline (lib/git-exec-state.sh; its only write) when --check-answer's reading of Q-NNN is "keep Q-NNN" and the entry's heading is "Q-NNN · git-exec-state-" and the current hash's first 16 digits ... One line, exit 0: "baseline written: HASH", "changed again: ...", "declined: ..." or "refuse baseline: WHY"."

**Location:** `scripts/dev-cycle.sh:91-93`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers dispatch, the accept condition and stdout on the exit-0 path, including a lib that fails to load and a scan death. It does not cover stderr (git or mktemp may write there) or the exit-1 cases in claim 25.

Dispatch: `ges_ok || { echo "refuse baseline: lib/git-exec-state.sh is missing ..."; exit 0; }; ges_run ges_baseline "${CHECK_ARGS[0]}"; exit` (`dev-cycle.sh:237-240`). `ges_run` ends with `[[ "$rc" -eq 0 ]] || echo "$w the check stopped ..."` and returns 0 (`git-exec-state.sh:150-152`). The subshell runs on the left of `||`, so `set -e` is suspended inside it and only a `set -u` death makes it non-zero. That gives one line ("refuse baseline: the state was NOT checked: the check stopped..."). Every `ges_baseline` branch prints one line and returns. The skip text is flattened with `${out//$'\n'/ }`. `bmode` in E1 and E2 asserts exit 0 for every case.

**Evidence:** `scripts/dev-cycle.sh:142-147`, `scripts/dev-cycle.sh:233-240`, `scripts/lib/git-exec-state.sh:119-152`, `$S/ges-bats.txt`

---

## Claim 25: "Read-only but for --git-exec-baseline: writes nothing to the repo (one temp file and temp directories, removed on exit or after section 7c). Section 7c reads the main checkout's whole working tree ... Exit: 0 ... (... --git-exec-baseline's refusals too); 1 bad usage (for --git-exec-baseline, an argument that is not one Q-NNN), ... or no default branch (for ... --git-exec-baseline)"

**Location:** `scripts/dev-cycle.sh:110-114`
**Type:** Behavioral / Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the argument check, the default-branch check, the temp paths and the working-tree walk. It does not establish the no-perl and no-lib exit paths (pre-existing, not re-run).

Arguments: `[[ $# -eq 2 && "${2:-}" =~ ^Q-[0123456789]+$ ]] || { echo "$1 needs one Q-NNN" >&2; exit 1; }` (`:146-147`). Test 8 runs `'Q-001 x'` and gets status 1. No default branch: `... || "$CHECK" == --git-exec-baseline ]] && ! main_by_name; then ... exit 1` (`:231-232`). Temp paths: `qs_err` (`:467`) is the one temp file in the digest. `ges_run`'s `mktemp -d` is removed with `rm -rf -- "$d"` (`git-exec-state.sh:151`). The baseline mode's `mktemp -- "$b.XXXXXX"` in the common git dir is renamed to the baseline (`:145-146`), which is the "but for". The walk: `_snap_find ... "$_snap_ws"` over the working tree for embedded `.git` entries (paraphrased — no quote available because the walk is split across `git_exec_snapshot`'s list step at `cc-exit-scan.sh:1042-1060`).

**Evidence:** `scripts/dev-cycle.sh:142-147`, `scripts/dev-cycle.sh:231-240`, `scripts/lib/git-exec-state.sh:145-151`, `test/scripts/git-exec-state.bats:232`, `$S/ges-bats.txt`

---

## Claim 26: "A caller that also reads ANSWER_HEADING ... runs check_answer in its own shell, its output to a file, since a $(...) would drop the value; check_answer reaches no need_root ..., so nothing exits there, and set -e need not hold"

**Location:** `scripts/lib/dev-cycle-read.sh:36-41`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers `check_answer`'s body and both ANSWER_HEADING readers. It does not re-trace `main_entry` and `answers_index` for an exit.

`check_answer` returns after every echo and calls no `need_root` (`:1414-1486`). Both readers call it as `check_answer "$1" > FILE; ...="$(< FILE)"` (`build-loop.sh:1995`, `git-exec-state.sh:127`). `ges_baseline` runs inside `ges_run`'s `( ... ) || rc=$?`, so `set -e` is suspended there.

**Evidence:** `scripts/lib/dev-cycle-read.sh:1414-1486`, `scripts/build-loop.sh:1995`, `scripts/lib/git-exec-state.sh:127`, `scripts/lib/git-exec-state.sh:151`

---

## Claim 27: "devcontainer-config/cc-exit-scan.sh and cc-gitdir.sh because the digest's section 7c sources them (lib/git-exec-state.sh)."

**Location:** `scripts/lib/dev-cycle-read.sh:1059-1060`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the source chain. It does not establish the floor's handling of those paths in a merge (tests in build-loop suites, not run here).

`ges_load` runs `source "$GES_SCAN"` (`git-exec-state.sh:20`), and the scan runs `source "$(dirname -- "$(readlink -f -- "${BASH_SOURCE[0]}")")/cc-gitdir.sh"` (`cc-exit-scan.sh:12`).

**Evidence:** `scripts/lib/git-exec-state.sh:14-21`, `devcontainer-config/cc-exit-scan.sh:11-12`

---

## Claim 28: "a caller that reads it (build-loop.sh --approved, lib/git-exec-state.sh's ges_baseline) calls check_answer in its own shell, its output to a file."

**Location:** `scripts/lib/dev-cycle-read.sh:1330-1331`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the two readers of ANSWER_HEADING. It does not cover callers that do not read it (`file_cleared` calls the same way but reads only the line).

`ANSWER_HEADING` is read at `build-loop.sh:2007` (`approval()`, used by `--approved`) and at `git-exec-state.sh:139` (paraphrased — no quote available because the claim is a caller census from a repo-wide grep of `ANSWER_HEADING`, whose other hits are the setter and comments).

**Evidence:** `scripts/build-loop.sh:2007`, `scripts/lib/git-exec-state.sh:139`, `scripts/lib/dev-cycle-read.sh:1412-1485`

---

## Claim 29: "cc-exit-scan.sh's git_exec_snapshot of the main checkout in tag mode ... values and path parts with an @ hashed ..., against a baseline in the common git dir that only ges_baseline writes. The reads run nothing (H1); a failed read, or a death in the scan, is "NOT checked — WHY" (H2)."

**Location:** `scripts/lib/git-exec-state.sh:3-7`
**Type:** Behavioral / Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the single writer of the baseline (repo-wide grep), the hashing (test 4), the plant test (five hooks, fsmonitor, a clean/smudge filter) and the NOT checked paths in tests 9 and 11. It does not establish H1 for program-running config the plant test does not plant (for example `core.sshCommand` is not reached because nothing fetches).

`grep -rln cw-git-exec-state` outside docs finds only the lib and its test. Within the lib, the only write is `ges_baseline`'s `mv` (`:146`); `ges_section` only reads `$b`. E2 tests 4, 9, 10 and 11 pass. Test 10 asserts no marker after `bmode; sec`, then shows that unhardened `git status` creates it.

**Evidence:** `scripts/lib/git-exec-state.sh:60-69`, `scripts/lib/git-exec-state.sh:85-110`, `scripts/lib/git-exec-state.sh:145-146`, `test/scripts/git-exec-state.bats:127-137`, `test/scripts/git-exec-state.bats:247-291`, `$S/ges-bats.txt`

---

## Claim 30: "Caller: dev-cycle.sh after git_harden and resolve_main; uses check_answer (and its ANSWER_HEADING), answer_word and rawfile (dev-cycle-read.sh)."

**Location:** `scripts/lib/git-exec-state.sh:8-9`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers call order and the reader-lib symbols used. It does not list the scan symbols (`scan_diff`, `scan_vis`), which line 20 checks.

`git_harden` runs at `dev-cycle.sh:158`, `resolve_main` at `:226`, `ges_ok` and `ges_run` at `:236-240` and `:811-812`. The lib uses `check_answer` (`:127`), `ANSWER_HEADING` (`:139`), `answer_word` (`:135`) and `rawfile` (`:112`).

**Evidence:** `scripts/dev-cycle.sh:158`, `scripts/dev-cycle.sh:226-240`, `scripts/dev-cycle.sh:809-812`, `scripts/lib/git-exec-state.sh:112-139`

---

## Claim 31: "ges_tail HASH ENTRY: the section's last lines: the hash line and, when the state needs an entry (ENTRY non-empty: a change or a first run), the heading to file it under" / "ges_section RECORDED DIR: ... RECORDED 1 (a record holds a hash line) makes a missing baseline a change."

**Location:** `scripts/lib/git-exec-state.sh:81-84`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the three paths (first run, missing after a record, changed) and the unchanged path. It does not cover the NOT checked paths, which print neither line by design.

`ges_tail() { echo; echo "$GES_HASHLINE $1"; [[ -z "$2" ]] || echo "Entry heading: Q-NNN · $GES_SLUG${1:0:16}"; }` (`:83`). A missing baseline reaches `[[ -e "$b" || -L "$b" ]] || { ges_tail "$h" 1; return 0; }` (`:96`) whether it is a first run or "changed: the baseline ... is missing". A diff sets `e=1` (`:104`) before `ges_tail "$h" "$e"` (`:109`). Test 1 asserts the heading on a first run and on a change, and its absence on `unchanged`. Test 8 asserts the missing-after-record "changed".

**Evidence:** `scripts/lib/git-exec-state.sh:81-110`, `test/scripts/git-exec-state.bats:60-72`, `test/scripts/git-exec-state.bats:219-222`, `$S/ges-bats.txt`

---

## Claim 32: "The accept rule ... is a filter on the cycle's answer reader, with no reading of its own: for every entry text and history, if ges_baseline writes the baseline, then check_answer on the same commit printed "keep ID" for that entry (git-exec-state.bats runs both over one corpus)."

**Location:** `scripts/lib/git-exec-state.sh:113-115`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the in-process property (the write is reachable only after `$out == "keep $1"`, with `$out` the same call's output on `MAIN_SHA`), the corpus and the widening mutation. It does not establish agreement with a separate `--check-answer` process if main moves between the two runs.

See claim 8's quote. I looked for widening inputs and found none. The ID is restricted to `^Q-[0123456789]+$` at dispatch, and both comparisons use the same `$1`. A leading-zero ID is a different literal in both. `ANSWER_HEADING` is reset at `check_answer`'s start (`dev-cycle-read.sh:1416`) and set only next to a non-skip echo. A CR file is a skip (t15). A second entry with the same ID is a skip (corpus "two entries with the heading" refuses). An archived entry reads as `check_answer` reads it (corpus "archived in one commit" writes with `keep Q-001`). Multi-line output cannot equal `keep $1`. A failed redirect leaves `$out` empty, which takes the `*)` refusal. In E3, admitting `unrecognized` made the corpus test fail.

**Evidence:** `scripts/lib/git-exec-state.sh:124-148`, `scripts/dev-cycle.sh:146`, `scripts/lib/dev-cycle-read.sh:1414-1486`, `$S/corpus.log`, `$S/mut-run.txt`

---

## Claim 33: "It is build-loop.sh's approval(): check_answer's printed line compared whole, and the entry's heading (ANSWER_HEADING) pinning the answer to one state, as a merge entry's pins a tip"

**Location:** `scripts/lib/git-exec-state.sh:115-117`
**Type:** Architectural
**Verdict:** Incorrect
**Confidence:** Medium
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the equivalence the comment asserts between the two accept checks. The comment's description of `ges_baseline`'s own check (line compared whole, heading pinned) is accurate.

`approval()` does not compare `check_answer`'s printed line whole. It compares the line after `answer_word` drops an answers file's suffix:

```bash
# scripts/build-loop.sh:1995-2000
  check_answer "$1" > "$GATE_TMP/answer"; raw="$(< "$GATE_TMP/answer")"
  r="$(answer_word "$raw" "$1")"  # an answers file's answer names it after " from ": the same answer
  ...
  case "$r" in
    "keep $1") ;;
(excerpt ends :2000; enclosing approval() continues to :2009 — read)
```

So `approval()` accepts `keep ID from PATH:LINE` (an open entry answered in a file), and `ges_baseline` refuses it (`git-exec-state.sh:134-137`; corpus "an open entry a file answers" refuses). The two checks accept different sets; `ges_baseline` is the narrower. This is a comment-only claim, but it bears on a contract. A maintainer who takes "it is approval()" at face value and unifies the two would re-admit an open entry, which the brief's line U forbids (R1 of the earlier branch). Medium confidence on the verdict class because the comment may mean "approval()'s pattern" loosely. Precise version: "approval()'s pattern, except that an answers file's reading of an open entry refuses here".

**Evidence:** `scripts/build-loop.sh:1990-2009`, `scripts/lib/git-exec-state.sh:115-117`, `scripts/lib/git-exec-state.sh:134-137`

---

## Claim 34: "This lib reads no line of the questions files or the answers files."

**Location:** `scripts/lib/git-exec-state.sh:117-118`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers every function and program in the lib (`ges_load`, `GES_PERL`, `ges_snapshot`, `ges_hash`, `ges_base`, `ges_split`, `ges_list`, `ges_tail`, `ges_section`, `ges_recorded`, `ges_refuse`, `ges_decline`, `ges_baseline`, `ges_run`). It does not cover what `check_answer` reads on the lib's behalf, which is the point of the design.

The only file reads are: the scan's output (`$1.raw`, `$1.why`, `$1.kept`), the baseline `$b`, the split files under `$D`, `$2/answer` (check_answer's own stdout), and `docs/working/cycles/cycle-*.md` in `ges_recorded` (`:112`), which are cycle records, not questions or answers files. `GES_PERL` reads only STDIN, the scan records. The scan walks the working tree for `.git` entries and does not read `docs/` contents (paraphrased — no quote available because the claim covers absence of reads across the 14 functions of the lib).

**Evidence:** `scripts/lib/git-exec-state.sh:14-152`

---

## Claim 35: "check_answer reads "seen" as unrecognized, so it declines."

**Location:** `scripts/lib/git-exec-state.sh:118`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `Q-001: seen` (and `Seen`, `seen, but revert it`) as the entry's answer line. It does not cover `seen` in an answers file beside an entry answered `[1]` (writes; see claim 22).

E1: `Q-001: seen	declined	unrecognized Q-001`; `Seen	declined	unrecognized Q-001`.

**Evidence:** `$S/corpus.log`, `scripts/lib/git-exec-state.sh:130-131`

---

## Claim 36: "ges_baseline ID DIR: one line, exit 0. "baseline written: HASH"; "declined: ..." (answered, and not keep); "changed again: ..." (the heading pins another state); "refuse baseline: ..." (an entry still open, an answers file's reading of one included; a skip, in check_answer's words; a line in no known shape; a heading that is not 7c's; a fault)."

**Location:** `scripts/lib/git-exec-state.sh:121-123`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each case's outcome word in code and, for all but the "no known shape" arm, in tests. It does not have a test for the "no known shape" arm (unreachable with the current `check_answer`).

The case arms map as stated (claim 8's quote). Faults: `ges_load`/`ges_snapshot` failure (`:142`), hash (`:143`), path (`:145`) and write (`:146`) all `ges_refuse`. A skip passes `check_answer`'s text through (`:133`); test 8 shows `refuse baseline: no such entry`. A non-7c heading gives the heading refusal (test 8's six slugs).

**Evidence:** `scripts/lib/git-exec-state.sh:119-148`, `test/scripts/git-exec-state.bats:219-246`, `$S/ges-bats.txt`

---

## Claim 37: "In this shell, to a file: ANSWER_HEADING would not leave a $(...)."

**Location:** `scripts/lib/git-exec-state.sh:126`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers why the call is not `$(check_answer ...)`. It does not apply to `ges_run`'s outer subshell, which holds both the call and the read.

A `$(...)` is a subshell, so a global set there is lost. The call `check_answer "$1" > "$2/answer"` runs in `ges_baseline`'s shell, and the heading is read at `:139`. All corpus `w` cases pass (E1), which they could not if the heading were empty.

**Evidence:** `scripts/lib/git-exec-state.sh:127`, `scripts/lib/git-exec-state.sh:139`, `$S/corpus-run.txt`

---

## Claim 38: The decline message: "...reads ${out% "$1"} to --check-answer, not keep (only [1], 1 or keep accept; seen does not)"

**Location:** `scripts/lib/git-exec-state.sh:131`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers which answer lines the corpus shows accepting. It does not re-derive ANSWER_AWK's full option rule.

The printed text is runtime output the cycle relays. The corpus shows more accepting forms than the three it names: `- Q-001: Keep.` and `**Answer:** [1]` both write (E1 log: `- Q-001: Keep.	baseline written	keep Q-001`, `**Answer:** [1]	baseline written	keep Q-001`), and so do `Q-001: [1], but revert it` and `Q-001: keep, but revert it` (leading token). Precise version: "only an answer line leading with [1], 1 or keep (any case) accepts; seen does not".

**Evidence:** `$S/corpus.log`, `test/scripts/git-exec-state.bats:156`, `test/scripts/git-exec-state.bats:160`

---

## Claim 39: "ges_run FUNCTION ARG: FUNCTION ARG TMPDIR in a subshell (the scan's names stay there), all temp dirs under it; both return 0, so non-zero is a death (set -u): NOT checked."

**Location:** `scripts/lib/git-exec-state.sh:149`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the subshell and the death path for the section. It does not separately test the baseline mode's death line (same code, different prefix).

`( export TMPDIR="$d"; "$1" "$2" "$d" ) || rc=$?; rm -rf -- "$d"` (`:151`). `ges_section` and `ges_baseline` end every branch with `return 0`, `return` after an echo, or an echo. Test 9's last case renames a local in a copied scan and gets "NOT checked** — the check stopped before it finished" (E2).

**Evidence:** `scripts/lib/git-exec-state.sh:149-152`, `test/scripts/git-exec-state.bats:266-268`, `$S/ges-bats.txt`

---

## Claim 40: "the installer runs only after all eleven checks counted (the `cd`, the tip, PATHS' eight and the installer)" and the paste's `case "$n" in 11)` / PATHS line

**Location:** `skills/dev-cycle/SKILL.md:301`, `:321-327`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the count and the PATHS line against GATE_CODE. It does not run the paste on a host.

The PATHS line lists 8 paths. The loop runs over `PATHS devcontainer-config/install.sh` (9 counts), and with `cd` and the tip that makes 11. E2: `build-loop-orchestrator.bats` tests "image-lag paths are GATE_CODE's" and "release paste ..." pass. The "Keep its shape ... eleven checks" phrase test is the `sect` grep at `build-loop-orchestrator.bats:760`, in the same suite (not separately selected).

**Evidence:** `skills/dev-cycle/SKILL.md:301`, `skills/dev-cycle/SKILL.md:321-327`, `test/scripts/build-loop-orchestrator.bats:611-618`, `$S/blo-bats.txt`

---

## Claim 41: "Section 7c ...: on "changed" or "no baseline" it ends with an `Entry heading:` line, `Q-NNN · git-exec-state-` and the hash's first 16 digits."

**Location:** `skills/dev-cycle/SKILL.md:446`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the section's last line on those outcomes. It does not cover "unchanged" with changed data-only keys (no heading, correctly).

See claim 31.

**Evidence:** `scripts/lib/git-exec-state.sh:83`, `scripts/lib/git-exec-state.sh:96`, `scripts/lib/git-exec-state.sh:109`, `test/scripts/git-exec-state.bats:60-72`

---

## Claim 42: "The baseline mode is a filter on the answer reader: it writes only when `--check-answer` prints `keep Q-NNN` for the entry and its heading names the current hash (`--approved`'s check, with the state's hash where a merge entry has the tip)."

**Location:** `skills/dev-cycle/SKILL.md:447`
**Type:** Architectural
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the parenthetical comparison. The main clause is Verified (claim 32).

As in claim 33, `--approved`'s `approval()` also accepts `keep Q-NNN from PATH:LINE`. The skill's very next sentences say the baseline mode refuses that, so a cycle reading the paragraph is not misled; only the parenthetical overstates the equivalence. Precise version: "(`--approved`'s check without its answers-file acceptance, ...)".

**Evidence:** `scripts/build-loop.sh:1995-2008`, `skills/dev-cycle/SKILL.md:447`

---

## Claim 43: "When `--check-answer` reads the open entry from an answers file (`keep Q-NNN from PATH:LINE`), close it ...; the baseline mode refuses an open entry, so it runs at the next iteration. `declined:` (the answer reads `drop`, `done` or `unrecognized`) ... `changed again:` (the state changed after the entry was filed) ... A `refuse baseline:` line is one agent work item"

**Location:** `skills/dev-cycle/SKILL.md:447`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers what the mode prints in each named situation. It does not verify the step-7 close procedure or `--file-answered`.

E1: `an open entry a file answers	refuse baseline	keep Q-001 from ...`, then after the close `the cycle's close of that file answer	baseline written	keep Q-001`. The `declined:` arm is `"drop $1"|"done $1"|"unrecognized $1"` (`git-exec-state.sh:130`). `changed again` is in test 8.

**Evidence:** `scripts/lib/git-exec-state.sh:128-144`, `test/scripts/git-exec-state.bats:202-205`, `test/scripts/git-exec-state.bats:233-237`, `$S/corpus.log`

---

## Claim 44: The GATE_CODE copy "`^scripts/(build-loop|d6|dev-cycle|questions)\.sh$|^scripts/lib/|^skills/dev-cycle/|^devcontainer-config/cc-(exit-scan|gitdir)\.sh$`" ("a test holds this copy to it")

**Location:** `skills/dev-cycle/SKILL.md:918`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers byte-equality with the lib's GATE_CODE. It does not run the test that pins this copy (not located in this pass).

It is identical to `dev-cycle-read.sh:1064` (paraphrased — no quote available because the two strings are the same and quoted in claim 23).

**Evidence:** `skills/dev-cycle/SKILL.md:918`, `scripts/lib/dev-cycle-read.sh:1064`

---

## Claim 45: "So a day's file holds iterations past UTC midnight (before it, east of UTC), because the file takes the local date and the branch name UTC: look for an iteration in the file of its local date, not its branch's date"

**Location:** `skills/dev-cycle/SKILL.md:1268-1269`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the two date sources and a live instance. It does not establish behaviour at DST changes.

The record is dated by "`date +%F`, local time; the branch name's DATE-HHMM is UTC" (`SKILL.md:1263`), and the worktree name is `WTB/wt-dev-cycle-DATE-HHMM` (UTC time) (`:417`). On main, commit 30cd61d4 (`2026-12-14 21:35:45 -0800`), titled "iteration 2026-12-15-0514", adds `docs/working/cycles/cycle-2026-12-14.md`. That is a branch dated past UTC midnight in the previous local day's file, west of UTC.

**Evidence:** `skills/dev-cycle/SKILL.md:417`, `skills/dev-cycle/SKILL.md:1262-1269`, `scripts/dev-cycle.sh:166`

---

## Claim 46: "$1 status, $2 the state's hash, $3 a heading slug in place of the pinned one: Q-001 filed OPEN on main afresh (no answers file left), then for ANSWERED answered [1]"

**Location:** `test/scripts/git-exec-state.bats:30`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the helper body. It does not cover callers that append further lines.

`git rm -rq --ignore-unmatch docs/working/questions.md docs/working/questions-archive.md docs/human-author; ...` and the heading `"${3:-git-exec-state-${2:0:16}}"`, then `[[ "$1" == OPEN ]] || ans 'Q-001: [1]'` (`:31-34`).

**Evidence:** `test/scripts/git-exec-state.bats:30-35`

---

## Claim 47: "both LABEL WANT: the rule and --check-answer on the same commit, the heading pinned to the current state. The rule writes the baseline if and only if --check-answer prints "keep Q-001" ... NW counts the writes."

**Location:** `test/scripts/git-exec-state.bats:45-47`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the helper's assertions and that a failure stops the test. It does not establish that `h` stays current for the whole test beyond the corpus (no step in the corpus changes git exec state, and 64 writes print `baseline written: $h`).

No commit happens between the two runs (`:50-51`). Write branch: `[[ "$ca" == "keep Q-001" && -e .git/cw-git-exec-state ]] || { ...; return 1; }`. Non-write branch: `[[ "$ca" != "keep Q-001" && ! -e .git/cw-git-exec-state ]]` (`:52-56`). `both` is called as a plain command, so its `return 1` fails the test under bats' errexit. E3 shows that: the widened rule failed at `both`'s line 53. `NW` increments only on a write, and the floor `[ "$NW" -ge 30 ]` (`:206`) is met with 64.

**Evidence:** `test/scripts/git-exec-state.bats:45-59`, `test/scripts/git-exec-state.bats:206`, `$S/mut-run.txt`, `$S/corpus.log`

---

## Claim 48: Test title "the accept rule is a filter on --check-answer: over one corpus of entries and histories it writes exactly when that prints keep"

**Location:** `test/scripts/git-exec-state.bats:144`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the 114 corpus cases with the heading pinned and the state unchanged. It does not cover the heading-mismatch and changed-state cases (test 8).

E1 and E2 pass. E3 and E4 fail on code that breaks the property.

**Evidence:** `$S/corpus-run.txt`, `$S/mut-run.txt`, `$S/c4241-run.txt`

---

## Claim 49: Test title "the baseline mode refuses unless the entry's heading pins the current hash; a missing baseline after a recorded hash is a change"

**Location:** `test/scripts/git-exec-state.bats:219`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the title against the assertions. It does not affect test strength.

When the heading pins another hash, the mode prints `changed again:` (asserted at `:236`), not a `refuse baseline:` line. "Refuses" holds only in the loose sense of "does not write". The test also checks an OPEN entry, a skip, bad usage and "writes only its own file", which the title does not mention.

**Evidence:** `test/scripts/git-exec-state.bats:219-246`

---

## Claim 50: Commit a51fee8b: "Copies every path that feat/git-exec-state-accept-rule at 6df3f0f4 changes against the default branch, as they stand there (git checkout 6df3f0f4 -- PATHS, 97 paths). For the three paths the default branch changed since the branch point 4d7dacc0 (...) the branch's own diff from that merge base was applied instead ... That branch's brief file is not among the paths"

**Location:** commit `a51fee8b`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the path set (100 = 97 + 3), byte-identity of the 97, the three differing paths and the merge base. It does not re-apply the three diffs to confirm "all clean".

E5: identical 100-path lists, and only the three named paths differ from 6df3f0f4. `git merge-base refs/heads/main 6df3f0f4` is `4d7dacc0...`. No `docs/working/briefs/` path is in the list.

**Evidence:** `$S/a.txt`, `$S/b.txt`

---

## Claim 51: Commit 4241b8c4: "Each case runs --git-exec-baseline and --check-answer on the same commit and fails unless the baseline is written exactly when --check-answer prints "keep Q-001". ... These fail on the carried lib; the next commit rewrites it."

**Location:** commit `4241b8c4`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the two rewritten tests failing at 4241b8c4 (whose lib is a51fee8b's). It does not show which corpus case failed first.

E4: `not ok 1 the accept rule is a filter ...` and `not ok 2 the baseline mode refuses unless ...`, exit 1.

**Evidence:** `$S/c4241-run.txt`

---

## Claim 52: Commit 6c96f1b8: removed `GES_OK_AWK, GES_ENTRY_AWK, GES_ADDED_AWK, GES_FILE_AWK, ges_entry, ges_at, ges_filed, ges_files` and the two globs; "check_answer itself is unchanged"; "Size: 652 code lines against main (752 at a51fee8b)"; "A mutation that let "unrecognized" through failed the differential test."

**Location:** commit `6c96f1b8`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the removals, the size, `check_answer`'s body (the diff against main touches only comments and `GATE_CODE` in `dev-cycle-read.sh`) and a re-run of the mutation. It does not compare the commit's diff line by line for the "two comments" removed.

Claims 5 and 13 give the removals and the sizes. `git diff refs/heads/main...HEAD -- scripts/lib/dev-cycle-read.sh` changes only the comment at `:1056-1060`, `GATE_CODE` at `:1064` and the comment at `:1330-1331`. E3 reproduced the mutation's failure.

**Evidence:** `scripts/lib/dev-cycle-read.sh:1056-1064`, `scripts/lib/dev-cycle-read.sh:1330-1331`, `$S/mut-run.txt`

---

## Claim 53: Commits f9b1bac7 and c74f03ff: "Size: 652 code lines against main."; f9b1bac7: "the mode writes only when --check-answer prints keep for the entry and its heading names the current hash"

**Location:** commits `f9b1bac7`, `c74f03ff`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the size at each commit and the rule statement. It does not cover the A20 sentence that f9b1bac7 says it removed, beyond its absence from the 7c paragraph.

E5: f9b1bac7 and HEAD (c74f03ff) both `589 63 652`. The rule statement matches claim 32.

**Evidence:** E5 output above

---

## Claims Requiring Attention

### Incorrect
- **Claim 14** (`docs/working/research-2026-12-15-git-exec-state-answer-filter.md:14`): says "three awk programs" and lists four (the plan at `:59` says four); the line range holds seven functions, not five. Doc only, high confidence.
- **Claim 19** (`docs/working/research-2026-12-15-git-exec-state-answer-filter.md:88`): the `*)` arm refuses without naming the unknown line (`git-exec-state.sh:135` prints only the ID). Doc only, high confidence.
- **Claim 33** (`scripts/lib/git-exec-state.sh:115-117`): "It is build-loop.sh's approval(): check_answer's printed line compared whole". `approval()` compares `answer_word`'s output and accepts `keep ID from PATH:LINE`; `ges_baseline` refuses it. The comment is wrong, but it describes a contract (open entries never write), and unifying the two on its word would widen the rule. Medium confidence on the verdict class.

### Stale
- **Claim 15** (`docs/working/research-2026-12-15-git-exec-state-answer-filter.md:15`): `check_answer` is at `dev-cycle-read.sh:1414`, not `:1419` (the a51fee8b position).
- **Claim 17** (`docs/working/research-2026-12-15-git-exec-state-answer-filter.md:23`, `:27`): the H1/H2 tests are now 9 to 11, and "writes only its own file" is in test 8 (the numbers are from before step 1 merged two tests).

### Mostly Accurate
- **Claim 7** (`docs/working/research-2026-12-07-git-exec-state-c2.md:227`): the "That is" restatement of `keep ID` leaves out row 20 and the other skip rows.
- **Claim 9** (`docs/working/research-2026-12-07-git-exec-state-c2.md:241`): "approval()'s pattern" needs "minus its answers-file acceptance" (the same doc's candidate 11 says so).
- **Claim 12b** (`docs/working/research-2026-12-07-git-exec-state-c2.md:300`): 41 is the shapes loop's count; R3's prose-objection case and the two same-line cases also write with objection text beside an accept word (42 to 44).
- **Claim 16** (`docs/working/research-2026-12-15-git-exec-state-answer-filter.md:17`, `:31`): `approval()` requires keep after `answer_word`, so it accepts file answers; "that pattern" needs the qualifier.
- **Claim 20** (`docs/working/research-2026-12-15-git-exec-state-answer-filter.md:87`): the `changed again` case is in test 8, not the corpus.
- **Claim 38** (`scripts/lib/git-exec-state.sh:131`): the decline message's "only [1], 1 or keep accept" leaves out case and labels (`- Q-001: Keep.`, `**Answer:** [1]` write).
- **Claim 42** (`skills/dev-cycle/SKILL.md:447`): "`--approved`'s check" needs "without its answers-file acceptance".
- **Claim 49** (`test/scripts/git-exec-state.bats:219`): another hash gives `changed again:`, not a refusal line.

### Unverifiable
- None.

## Goal-Alignment Note
- Success criterion (restated verbatim): A markdown report saved to docs/reviews/code-fact-check-report.md, structured per the code-fact-check skill, with a verdict, verification mode and Scope line on every claim.
- Answered: yes
- Out of scope: claims in `research-2026-12-09-git-exec-state-accept-rule.md` and in sections 1-8 of the 2026-12-07 doc that are history of earlier rules (only the lines this unit changed, and those naming current code, were checked). Execution logs stay in the scratch dir, not `docs/reviews/execution-logs/`, because the brief allows writing only this file. The hallucination-pattern log was not updated (no fabrication found, and the brief forbids other writes).
- Escalate: api-consistency-reviewer, on whether the 7c accept rule should stay narrower than `approval()` (refusing `keep ID from PATH:LINE`) and whether the comment at `git-exec-state.sh:115-117` should say so (claim 33). Security-reviewer, on the recorded residual measured here: in 44 to 45 of the corpus's 64 writing cases, objection text sits beside an accept word (by the counts in claim 12b), and an answers-file `Q-001: seen` or `Q-001: [1]\nbut revert it first` beside an entry answered `[1]` writes.
- Decisions I made: I split section 9's corpus sentence into 12a (counts, Verified) and 12b ("41", Mostly accurate). I treated the "What exists" line references as describing a51fee8b and verdicted only the Invariants section's test numbers as Stale. I counted A24 as closed by removal in fact (`ges_names` is gone) but noted that no doc states it.
