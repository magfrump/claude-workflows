# API Consistency Review — feat/git-exec-state-answer-filter (final confirming pass)

**Scope:** `git diff refs/heads/main...HEAD -- . ':!docs/reviews'` at HEAD `dffa3867` (14 files), plus the enclosing files of the hunks and their sibling surfaces
**Date:** 2026-12-15
**Based on:** the pass's merged code-fact-check (r1, r2, r3) in `shared-critics.md`

## Baseline Conventions

- **`scripts/dev-cycle.sh` modes** (`--check-path`, `--check-write`, `--check-brief`, `--check-branch`, `--check-fix`, `--check-answer`): all read-only, all named `--check-<noun>`, all take one or more arguments. Each prints one line per argument in the shape `<word> <subject>[: reason]` (`ok PATH`, `skip Q-NNN: why`, `keep Q-NNN`). A skip is an answer: exit 0. Exit 1 is for bad usage, with the message on stderr. An argument that is malformed but well-formed enough to parse, such as `--check-answer foo`, gets a skip line and exit 0.
- **`scripts/build-loop.sh` modes**: modes that write are named with verbs (`--merge`, `--start`, `--land-cycle`, `--free-worktrees`). Refusals are `refuse <SUBJECT>: WHY` (`refuse HEAD`, `refuse state X`, `refuse BRIEF`) and exit **2** (header `build-loop.sh:815-826`). `approval()` (`build-loop.sh:1990-2009`) is the precedent for "an answer pins one object by its heading": it reads `check_answer`, routes on `answer_word`, then checks `ANSWER_HEADING`.
- **Digest sections**: `## N. Title`. When a section could not run, it prints a bold `**X was NOT checked** —` line (sections 2, 3, 5, 6b and 7b). Results are short lines in the form `None: …` / `- pending …`. A lib that is missing beside the script, is a symlink or does not parse is handled by the `[[ -f && ! -L ]] && bash -n && source` check (runtime-log.sh, migrations.sh).
- **Lib naming**: each lib uses a short prefix for its functions (`rt_*`, `mig_*`) and the same prefix in upper case for its globals (`RT_*`, `MIG_*`). There is one persistent file in the git common dir, `health-check.lock` (`scripts/health-check.sh:1076`). The `cw-` prefix is used only for mktemp templates (`cw-new`, `cw-stage`, `cw-devc-stage`, `cw-docker-err`).
- **Owner decision entries the skill files**: each one's options are bold, and its "no" option is the reader word `drop`: `**[1] merge**, **[2] drop**` (SKILL.md:925), `**[1] re-dispatch** and **[2] drop**` (:987), `**[1] keep** … **[2] drop**` (:1423). The `questions.sh` grammar only requires a non-empty slug. `ask_class` buckets `you: judgment` slugs as `merge-*`, `stopped-*`/`blocked-*`, or else "real choice".
- **Scan API** (`cc-exit-scan.sh`): `git_exec_snapshot <ws> [<logical ws>]`. Records are tab-separated `F|C|W` lines, and failures are reported on stderr through `_snap_fail`.

## Name-Pattern Audit

| New name | Category | Closest existing | Precedent path | Verdict |
|---|---|---|---|---|
| `--git-exec-baseline Q-NNN` | CLI flag | `--check-answer`, `--check-brief` (dev-cycle.sh); `--land-cycle`, `--merge` (build-loop.sh) | `scripts/dev-cycle.sh:9-15`, `scripts/build-loop.sh:889` | Minor: the only writing mode of dev-cycle.sh is a noun phrase. Its siblings are all `--check-*` (readers), and build-loop's writers are verbs. Finding 5 |
| `baseline written:` / `changed again:` / `declined:` / `refuse baseline:` | outcome lines | `keep Q-NNN`, `skip Q-NNN: why`, `refuse HEAD: WHY` | `scripts/dev-cycle.sh:66-73`, `scripts/build-loop.sh:217,354` | `refuse baseline:` matches build-loop's `refuse <SUBJECT>:` but not its exit 2 (Finding 6). The other three put the ID inside prose rather than as the second token. Acceptable for an LLM consumer; noted in Finding 6 |
| `## 7c. Git exec state` | digest section | `## 7b. Pending migrations`, `## 6b. Code landings …` | `scripts/dev-cycle.sh:774-800` | Consistent: lettered sub-section after its neighbour |
| `**Git exec state was NOT checked** —` | NOT-checked line | `**Migrations were NOT checked** —`, `**Out-of-loop landings were NOT checked** —` | `scripts/dev-cycle.sh:669,774` | Consistent |
| `Section 7c took N s.` | digest line | none: no section prints its own timing | none — searched `scripts/dev-cycle.sh` for `took`, `SECONDS` | New convention (Finding 8, Informational) |
| `Git exec state hash:` / `Entry heading:` | digest lines | `Main at:`, `Branch:` (record lines the skill copies) | `skills/dev-cycle/SKILL.md:1276-1303` | Consistent shape (`Label: value`). The record template does not show the line (Finding 4) |
| `git-exec-state-<16 hex>` | entry slug | `merge-STEM-SHA12`, `merge-gate-STEM-SHA12`, `capped-STEM-N` | `skills/dev-cycle/SKILL.md:912-918,1423`; `scripts/questions.sh:911-917` | Consistent pinning pattern (an object's hash prefix in the heading). The counter buckets it as "real choice" (Finding 7) |
| `[1] accept` / `[2] not accepted` | entry options | `**[1] merge**, **[2] drop**`; `**[1] re-dispatch**, **[2] drop**`; `**[1] keep**, **[2] drop**` | `skills/dev-cycle/SKILL.md:925,987,1423` | Inconsistent: `[2]` drops the reader word `drop` (Finding 2) |
| `ges_*` functions / `GES_*` globals | lib names | `rt_section`/`RT_LOG`, `mig_reset`/`MIG_ID` | `scripts/lib/runtime-log.sh:20-47`, `scripts/lib/migrations.sh:49-50` | Consistent (`ges_section` parallels `rt_section`) |
| `cw-git-exec-state` | file in git common dir | `health-check.lock`; `cw-new`, `cw-stage` (temp templates) | `scripts/health-check.sh:1076`, `devcontainer-config/install.sh:770,883` | Informational: first persistent `cw-`-prefixed file. The prefix elsewhere marks temp names (Finding 9) |
| `# git-exec-state baseline v1` | file header | none (first versioned state file) | none — searched `scripts/`, `hooks/` for `baseline v` | Good: versioned header, checked before reading |
| `git_exec_snapshot … tags [config\|attributes FILE]…` | function parameter | `git_exec_snapshot <ws> [<logical ws>]` | `devcontainer-config/cc-exit-scan.sh:988-1003` | Consistent: a positional mode word after the existing optionals, and an unknown third argument fails |
| tag-mode record tail (`\t<context>`; C: `\t<n>\t<context>`) | record format | `F/C/W` records | `devcontainer-config/cc-exit-scan.sh:170-179` | Additive, opt-in only. Untagged output unchanged (see Fact-check response) |
| `_snap_add`, `_snap_once`, `_snap_extra`, `_snap_tagon`, `_snap_tag`, `_snap_utags`, `_snap_ntags`, `_snap_hit_g` | private helpers | `_snap_file`, `_snap_opt`, `_snap_hit_t`/`_snap_hit_b` | `devcontainer-config/cc-exit-scan.sh` | Consistent `_snap_` prefix |
| `GATE_CODE` + `devcontainer-config/cc-(exit-scan\|gitdir)\.sh` | regex constant | existing alternation | `scripts/lib/dev-cycle-read.sh:1064` | Consistent. Its three copies (build-loop.sh header, SKILL.md :301 and :918, the orchestrator test) were updated together |

## Findings

#### 1. `declined:` is printed for an entry that is not a 7c entry, and the skill routes `declined` to revert or re-ask

**Severity:** Minor
**Location:** `scripts/lib/git-exec-state.sh:134-137` (the heading check comes later, at `:148-149`)
**Move:** 3 (consumer contract), 7 (asymmetry)
**Confidence:** High (by execution)
**Legibility-target:** for-author

**Evidence:**
```
    "drop $1"|"done $1"|"unrecognized $1")
      ges_decline "$1's answer on the default branch reads ${out% "$1"} to --check-answer, not keep ([1] or keep alone accepts; seen or prose picks no option)"; return ;;
```
and
```
  [[ "$ANSWER_HEADING" =~ ^"$1 · $GES_SLUG"([0123456789abcdef]{16})$ ]] \
```

The mode reads the answer before it checks the heading. An ID that names some other answered entry therefore gets a `declined:` line, which the skill reads as the owner declining this 7c state. Executed on the worktree: `bash scripts/dev-cycle.sh --git-exec-baseline Q-400` printed `declined: Q-400's answer on the default branch reads done to --check-answer, not keep …`, and `Q-020` printed `declined: … reads unrecognized …`. Neither is a git-exec-state entry. `Q-384`, answered keep, printed `refuse baseline: Q-384 is not a git exec state entry`. So the same wrong ID gets a refuse or a decline depending on its unrelated answer. The skill's 7c line routes `declined` + `drop` to "find what made it, revert it or record why it stands" and routes `done`/`unrecognized` to "file a new entry … that asks again". Both are wrong for a mistyped ID, where `refuse baseline:` → "one agent work item" is the right outcome. `ANSWER_HEADING` is set for every non-skip result (the contract comment at `dev-cycle-read.sh:1366-1367`), so the heading can be checked first. Doing that only narrows the write path and never widens accept, so the brief's filter property holds. `approval()` (`build-loop.sh:1999-2008`) has the same order, but its reasons all go into one `MERGE_WHY`, so it has no routing split. Fails safe (nothing is written), and the skill only runs the mode on an ID it found under the 7c heading, hence Minor.

**Recommendation:** Check the heading's `"$1 · git-exec-state-"` prefix (shape only, not the hash) before the `drop|done|unrecognized` branch, so a non-7c entry always reads `refuse baseline: … is not a git exec state entry`. Add one corpus case for a non-7c entry answered `[2]`.

#### 2. The 7c entry's `[2]` option is labelled `not accepted`, not `drop` like every sibling decision entry

**Severity:** Inconsistent
**Location:** `skills/dev-cycle/SKILL.md:446`
**Move:** 2 (naming), 3
**Confidence:** High (by reading the option rule; the decline path was run in Finding 1)
**Legibility-target:** for-author

Precedent: `**[2] drop**` used in `skills/dev-cycle/SKILL.md:925` (merge entries), `:987` (stopped re-dispatch), `:1423` (capped entries)

**Evidence:**
```
None: file one `you: judgment` entry under that heading (Q-NNN the new ID), quoting the records and the hash line, with two options: `[1] accept` (this state becomes the baseline) and `[2] not accepted` (the cycle finds what made the change, then reverts it or reports why it stands).
```

The cycle reads answers with `OPTION_AWK` (`scripts/lib/dev-cycle-read.sh:1169-1182`), which accepts `[N]`, `N`, `keep`, `drop` and `done` as the first token. Every other two-option decision entry the skill files labels its "no" as the reader word `drop`, so an owner who answers with the option's name is read correctly. Here an owner who answers `Q-NNN: not accepted` (or `accept`) reads `unrecognized`. The mode prints `declined: … reads unrecognized`, and the skill then reverts nothing and re-files the same question. The owner's decline is lost and they are asked again. That is exactly the attention cost the repo works to avoid. `[1] accept` has the same problem, but its siblings also use non-reader labels for `[1]` (`merge`, `re-dispatch`), so only `[2]` breaks the pattern. The sibling entries also bold their options (`**[1] merge**`) where this line uses backticks. The bold is how the questions doc renders options, a cosmetic difference.

**Recommendation:** Label the options `**[1] accept**` and `**[2] drop**` (with the gloss "not accepted: the cycle finds what made the change…"), matching the merge and capped entries. Alternatively, keep the labels and add a line to the entry body saying "answer with the number". The first is the established pattern.

#### 3. The contract comment says the messages never say what the cycle does next; `changed again:` does

**Severity:** Minor
**Location:** `scripts/lib/git-exec-state.sh:122-123`, against `:153`
**Move:** 3 (documentation drift)
**Confidence:** High (by reading; all three fact-check runs found it Incorrect)
**Legibility-target:** for-author

**Evidence:**
```
# read, and "seen" or prose is unrecognized, which declines. The messages below state what was read, never what the
# cycle does next: that is the skill's 7c lines.
```
```
  [[ "${h:0:16}" == "$w" ]] || { echo "changed again: the state now hashes to $h, not the $w in $1's heading; file a new entry"; return; }
```

The instruction agrees with the skill (`changed again:` → "file a new entry under the heading the section now prints"), so nothing routes wrongly. The problem is that the stated contract would lead a future maintainer to either strip the clause or trust a false invariant. The same sentence is repeated in `docs/working/research-2026-12-07-git-exec-state-c2.md:288`.

**Recommendation:** Either drop "; file a new entry" from the message, or change the comment to "state what was read; only `changed again:` names the next step, which the skill repeats". Update the research doc line to match.

#### 4. The record template does not show the `Git exec state hash:` line that the skill says to copy, and that `ges_recorded` reads

**Severity:** Minor
**Location:** `skills/dev-cycle/SKILL.md:448` and the template at `:1272-1278`
**Move:** 3 (documentation drift), 7
**Confidence:** High (by reading)
**Legibility-target:** for-author

**Evidence:**
```
Copy section 7c's `Git exec state hash:` line, or its NOT checked line, into the record below `Main at:`; NOT checked is an agent work item. If the digest says the repo has no
```
```
Main at: MAIN
<the digest's Window line, as printed>
```

`ges_recorded` (`git-exec-state.sh:112`) treats a record that holds the line as proof that this is not a first run, and so turns a missing baseline into "changed". The line is therefore a write-read contract between the cycle and the digest. The template is what an iteration copies, and it puts the Window line directly under `Main at:` with no slot for the hash line, so a cycle that follows the template drops it. No script parses the line after `Main at:` (grep of `scripts/` finds no positional reader), so inserting it breaks nothing.

**Recommendation:** Add `<section 7c's Git exec state hash: line, or its NOT checked line>` under `Main at:` in the template.

#### 5. `--git-exec-baseline` is a noun phrase for dev-cycle.sh's only writing mode

**Severity:** Minor
**Location:** `scripts/dev-cycle.sh:15,147-148`
**Move:** 2
**Confidence:** Medium
**Legibility-target:** for-author

Precedent: read modes named `--check-<noun>` used in `scripts/dev-cycle.sh:9-14`; write modes named by verb (`--merge`, `--start`, `--land-cycle`, `--free-worktrees`) used in `scripts/build-loop.sh:889`

**Evidence:**
```
#        scripts/dev-cycle.sh --git-exec-baseline Q-NNN   (the one mode that writes: section 7c's baseline)
```

Next to six `--check-*` siblings, a reader may take the bare noun as "show the baseline". The usage line's parenthesis compensates, and the skill is the only caller. The name is also embedded in the skill, the tests and the outcome-line contract, so renaming has a cost.

**Recommendation:** Optional: rename to a verb form (`--accept-git-exec-state Q-NNN` or `--write-git-exec-baseline`) if the mode is renamed for any other reason. Otherwise leave it; the usage parenthesis covers it.

#### 6. `refuse baseline:` borrows build-loop's `refuse` word but exits 0; the other outcome lines do not put the ID in a fixed field

**Severity:** Informational
**Location:** `scripts/dev-cycle.sh:93-94,237-239`; `scripts/lib/git-exec-state.sh:124-125`
**Move:** 4 (error consistency)
**Confidence:** High (by execution: `refuse baseline:` with exit 0 for `Q-1`/`Q-384`, exit 1 on stderr for `foo` and `Q-1 Q-2`)
**Legibility-target:** for-orchestrator-synthesis

Precedent: `refuse <SUBJECT>: WHY` with exit 2 used in `scripts/build-loop.sh:815-821`; `skip <subject>: reason` with exit 0 used in `scripts/dev-cycle.sh:66-73`

**Evidence:**
```
ges_refuse() { echo "refuse baseline: $1"; }
```

Within dev-cycle.sh, exit 0 matches the script's own rule ("a skip is an answer"), and the header documents it at `:113`. Someone who knows build-loop's `refuse` lines would expect a non-zero exit. The skill routes only on the printed words, so there is no current consumer impact. The shape also differs from dev-cycle.sh's existing lines: `--check-answer` with a malformed ID prints a skip line and exits 0, while `--git-exec-baseline foo` exits 1 with a stderr message. That is documented as bad usage. Both are deliberate and documented; recorded so the convention is chosen, not inherited.

**Recommendation:** None required. If a script consumer appears, document the exit-0 rule in the outcome-line paragraph next to `refuse baseline:`.

#### 7. The weekly ask counter buckets 7c entries as "real choice"

**Severity:** Informational
**Location:** `scripts/questions.sh:911-917`
**Move:** 3 (consumer contract)
**Confidence:** Medium (by reading)
**Legibility-target:** for-orchestrator-synthesis

Precedent: hash-pinned approval entries get their own bucket (`merge-*` → `merge`) in `scripts/questions.sh:914`

**Evidence:**
```
    elif [[ "$2" == merge-* ]]; then printf merge
```

A 7c entry is an approval pinned by a hash, like a merge entry. Filed as `you: judgment` with slug `git-exec-state-…`, it is counted under "real choice", the bucket the repo reads as owner attention spent on genuine decisions. On a repo whose state churns, this inflates that count. The entry also defaults to "real choice" because `[1]` is "not first" only when the reader word fails (see Finding 2).

**Recommendation:** Consider a `git-exec-state-*` → `approval` (or `merge`-like) bucket in `ask_class` in a follow-up. It is not needed for this merge.

#### 8. `Section 7c took N s.` is the first per-section timing line in the digest

**Severity:** Informational (no precedent; downgraded floor)
**Location:** `scripts/dev-cycle.sh:813-815`
**Move:** 2
**Confidence:** High (by execution: the digest printed `Section 7c took 6 s.`)
**Legibility-target:** for-orchestrator-synthesis

No existing precedent in `scripts/dev-cycle.sh` (searched for `took` and `SECONDS`)

**Evidence:**
```
  echo "Section 7c took $((SECONDS - ges_t)) s."; fi
```

The author's stated reason (the scan dominates the digest's time; handed to the roadmap) is fine. The line is printed for this section only, and the skill does not tell the cycle to copy it. Noted so the convention is deliberate if other sections get timings.

**Recommendation:** None for this merge.

#### 9. `cw-git-exec-state` is the first persistent `cw-`-prefixed file

**Severity:** Informational (no precedent; floor hit)
**Location:** `scripts/lib/git-exec-state.sh:70`
**Move:** 2
**Confidence:** High (by reading)
**Legibility-target:** for-orchestrator-synthesis

No existing precedent in `scripts/`, `hooks/`, `devcontainer-config/*.sh` (grepped `\bcw-[a-z-]*` and `--git-common-dir` writers; the only persistent common-dir file is `health-check.lock`, unprefixed, and `cw-` appears only in mktemp templates)

**Evidence:**
```
ges_hash() { awk -v re="$GES_ALLOW" '$0 !~ re' "$1" | sha256sum | cut -c1-64; }; ges_base() { local c; c="$(git rev-parse --path-format=absolute --git-common-dir 2>/dev/null)" && printf '%s/cw-git-exec-state' "$c"; }
```

A prefix in a directory git itself owns is a reasonable namespacing choice. Recorded only because this sets the convention for the next state file.

**Recommendation:** None. If more state files follow, reuse `cw-`.

#### 10. Loop-record drift (stale line numbers and titles)

**Severity:** Informational
**Location:** `test/scripts/dev-cycle.bats:40`
**Move:** 3 (test drift)
**Confidence:** High (by reading)
**Legibility-target:** for-orchestrator-synthesis

**Evidence:**
```
@test "prints all eight sections in a repo with no docs" {
```

The test now asserts ten headings, so the title is stale. Other drift of the same kind, from the fact-check: `research-2026-12-15-…:24` cites `dev-cycle.sh:91-92` (now `:93-94`), and `research-2026-12-07-…:322` points to an unfilled Review section. These only concern the loop's records and titles. Updating the title is a one-word fix.

**Recommendation:** Change "eight" to "all" or "ten" in the title.

## Fact-check caveats in this domain

- **The untagged scan output the launcher consumes** (`cc-exit-scan.sh:192-193`, Mostly accurate). The tag mode is opt-in: an unknown third argument fails with `unknown snapshot mode` (`:1003`), and the launcher calls `git_exec_snapshot "$ws" "$lws"` (`cc-isolated.sh:954`). The only untagged change is the stderr reason for an oversized embedded `.git` ("too large to read" where main says "too large to hash"). The launcher shows that reason only to a person (`cc-isolated.sh:955-960`), exits 1 in both cases, and does not parse the text. **Not a finding:** the record contract is unchanged. Byte-identity of the untagged records was executed by the fact-check, not by me: `[unverified — submitted as claim]` for my part.
- **"[1] or keep alone accepts"** (`git-exec-state.sh:137,145`): loose wording inside prose. Nothing routes on it, and `approval()` words the same rule "[1], 1 or keep approve". Informational. Aligning on approval()'s wording would be the consistent choice.
- **"never what the cycle does next"**: Finding 3.
- **Every word the skill routes on is printed by the mode.** Checked by reading `SKILL.md:446-448` against `git-exec-state.sh:124-156`, and in part by execution (`declined: … reads done …`, `declined: … reads unrecognized …`, `refuse baseline: …`). The words are `declined:` + the word after "reads" (`drop`/`done`/`unrecognized`), `changed again:`, `refuse baseline:` naming an answers-file line (from check_answer's skip text or `ges_baseline:144-145`), and the 7c section's `changed`/`no baseline`/`Entry heading:`. `baseline written:` is printed, but the skill gives it no instruction (there is nothing to do; the next digest reads `unchanged`). That gap is harmless. I did not trigger `baseline written:` or `changed again:` myself, because that needs a matching 7c entry on main; the bats corpus covers them (fact-check: 12/12).

## What Looks Good

- The mode is a pure filter on `check_answer`. It compares the printed line whole and classifies the ` from PATH:LINE` suffix only through the reader's own `answer_word`, the same way `approval()` does. No second option parser was introduced.
- The `check_answer` contract table was extended rather than forked: rows 21/22 now name t20, a paragraph states the two properties `ges_baseline` relies on, with "change them together", and the caller list was updated.
- `GATE_CODE` was extended in all of its synced copies (the lib, the build-loop.sh header, SKILL.md:301 and :918, the orchestrator test literal, and the release paste's count of nine → eleven).
- The digest section follows the house shape: `## 7c.`, the bold `NOT checked —` line, the same lib-load check as runtime-log.sh and migrations.sh, and "fail closed" on a partial comparison.
- The usage text, the `Exit:` paragraph and the default-branch requirement were all updated for the new mode. Bad usage keeps the script's stderr + exit 1 convention.
- The scan's tag mode is additive and opt-in, the launcher's call is untouched, and `_snap_*` naming is kept for every new helper.
- The baseline file has a versioned header (`v1`) that is checked before it is read.

## Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---------|----------|----------|------------|
| 2 | `[2] not accepted` instead of the sibling `[2] drop` label; the owner's decline by option name reads unrecognized | Inconsistent | `skills/dev-cycle/SKILL.md:446` | High |
| 1 | `declined:` printed for a non-7c entry (heading checked after the answer) | Minor | `scripts/lib/git-exec-state.sh:134-149` | High |
| 3 | Contract says messages never name the next step; `changed again:` does | Minor | `scripts/lib/git-exec-state.sh:122-123,153` | High |
| 4 | Record template lacks the `Git exec state hash:` line that `ges_recorded` reads | Minor | `skills/dev-cycle/SKILL.md:448,1272-1278` | High |
| 5 | Writing mode named as a noun among `--check-*` readers | Minor | `scripts/dev-cycle.sh:15,147` | Medium |
| 6 | `refuse` word with exit 0, unlike build-loop's exit 2 (documented) | Informational | `scripts/lib/git-exec-state.sh:124` | High |
| 7 | 7c entries counted as "real choice" by `ask_class` | Informational | `scripts/questions.sh:911-917` | Medium |
| 8 | First per-section timing line | Informational | `scripts/dev-cycle.sh:815` | High |
| 9 | First persistent `cw-` file in the common git dir | Informational | `scripts/lib/git-exec-state.sh:70` | High |
| 10 | Stale test title "eight sections" (and research line refs) | Informational | `test/scripts/dev-cycle.bats:40` | High |

## Overall Assessment

The branch's public surface fits the repo's conventions. The CLI mode reuses dev-cycle.sh's usage, exit and default-branch conventions. The lib follows the prefix and lib-loading patterns. The scan's tag mode is opt-in and leaves the launcher's contract intact. The consumer contract with `check_answer` is documented on both sides. No breaking change was found. The issues that matter to consumers are two:

1. The 7c entry's `[2] not accepted` label (Inconsistent). It departs from the `[2] drop` pattern that lets an owner's answer by option name be read, and the cost is a re-asked question.
2. The ordering in `ges_baseline` (Minor). A non-7c ID can produce `declined:`, which the skill routes as a decision on the state.

Both fail safe (nothing is written) and both can be fixed in place in a few lines. The rest is documentation drift and conventions worth setting on purpose. None blocks the hand-off.

Executed: `git diff --stat`/diffs; `bash scripts/dev-cycle.sh` (digest, read-only, output to my scratch dir: section 7c printed `no baseline`, the hash, the `Entry heading:` line and `Section 7c took 6 s.`); `bash scripts/dev-cycle.sh --git-exec-baseline` with `Q-1`, `Q-999999`, `Q-384`, `Q-020`, `Q-400`, `foo` and `Q-1 Q-2`; `--check-answer` with `Q-384`, `Q-020` and `Q-400`. I did not run the bats file (the fact-check ran it three times, 12/12). All processes were under `timeout` and finished; `ps` shows none still running.

## Goal-Alignment Note
- Success criterion (restated verbatim): A markdown report saved to /workspace/.worktrees/wt-2026-12-15-git-exec-state-answer-filter/docs/reviews/api-consistency-review-2026-12-15-git-exec-state-answer-filter-final.md, structured per the api-consistency-reviewer skill.
- Answered: yes
- Out of scope: security and exploitability of GES_PERL's unhashed subsections and worktree-drop rule (security critic); scan cost (performance critic); the override-log and rubric cells beyond noting that record drift is Informational
- Escalate: Finding 2 (the `[2]` label) and Finding 1 (heading check order) for the author; the record-template slot (Finding 4)
- Questions I would have asked: whether the route change to `you: judgment` intended to keep sibling option labels (`[2] drop`)
- Decisions I made: treated the skill's entry text as public surface (the owner and the answer reader consume it); did not trigger `baseline written:` on the live repo, to avoid writing to /workspace's common git dir
