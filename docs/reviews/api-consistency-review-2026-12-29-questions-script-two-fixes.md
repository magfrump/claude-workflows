Commit: 7c65e7f9

# API Consistency Review — fix/questions-script-two-fixes

**Scope:** `git diff main...HEAD` at 7c65e7f9; public surface of `scripts/questions.sh` (commands, stdout, stderr, exit codes, usage text, refusals, the `counts` table)
**Date:** 2026-12-29
**Based on:** the code fact-check results in shared1b.md (Incorrect and Mostly Accurate claims), plus my own probe running the script of 01a51b2e against the branch's script

Paths are relative to `/workspace/.worktrees/wt-2026-12-29-questions-script-two-fixes`.

## Baseline Conventions

- **Refusals:** `die` prints `  ✗ questions.sh: <message>` on stderr and exits 1. The message usually names the subcommand or file, then ends with what was not done: `nothing counted`, `nothing written` (`scripts/questions.sh:767-776`, `:1000-1061`).
- **Naming the file:** the sibling read refusals name it inside the `✗` line (`:767`, `:768`, `:1000`, `:1008`). Entry-level refusals in `counts` also say what to run (`:1027`, `:1029`, `:1030`).
- **Usage text:** the header block from `# Usage:` is what the script prints for an unknown command. `migrate` lists its refusals there, and `check` its exit code and special cases.
- **`next-id` output:** the ID alone on stdout, the rules' path on stderr (`test/scripts/questions-table.bats:129`).
- **`counts` rows:** lowercase labels. Judgment classes are chosen by slug prefix and come first; the other owner routes follow, with `n/a` under First option. The digest pastes the table, and watches read it by row and column name.

## Name-Pattern Audit

| New name | Category | Closest existing | Precedent path | Verdict |
|---|---|---|---|---|
| `build go` | counter row | `real choice`, `re-dispatch`, `merge` | `scripts/questions.sh:959-965`, `:1070` | Consistent: short lowercase noun phrase; two words, like `real choice` |
| `approve-*`, `reapprove-*` | slug prefixes read as a class | `merge-*`, `stopped-*`, `blocked-*` | `scripts/questions.sh:961-962` | Consistent: prefix match at the slug's start, judgment entries only |
| `next-id cannot read every questions file; no ID given` | refusal | `cannot read $file; nothing counted`, `migrate could not read $LIVE …; nothing written` | `scripts/questions.sh:767-768`, `:1008` | Shape consistent; the file is missing from the line (Finding 3) |
| `next-id cannot add to Q-…, the highest ID in a heading; no ID given` | refusal | the `$id: …; nothing counted — run: $QS_CMD check` refusals | `scripts/questions.sh:1027-1030` | Shape consistent; no file or next step (Finding 3) |

No new command, flag, column or environment variable.

## Findings

#### 1. `next-id` counts headings that no other command reports, and its usage text does not say so

**Severity:** Minor
**Location:** `scripts/questions.sh:650-653` (also the usage text at `:37-38`)
**Move:** 7 (asymmetry), 3 (documentation drift)
**Confidence:** High
**Legibility-target:** for-author

Evidence (comment, then the pattern at `:659`; the function runs on to `:670`):
```
# everything up to the first " · ". So a malformed heading's number still counts
# as used, and naming the heading stays check's job.
    ids="$(grep -ahoE '^ {0,3}#+[[:blank:]]+Q-[0-9]+' -- "${files[@]}")" || (( $? == 1 )) \
```
Usage text, unchanged:
```
#   ~/.claude/scripts/questions.sh next-id    print the next free Q-NNN (and, on stderr, the
#                                             path of the rules for entries)
```

`next-id` now accepts more heading shapes than `parse_entries`, which `open`, `index` and `counts` use. The fact-check (Claims 7b and 20) found that `check` does not name `####`, indented or two-blank headings and exits 0 on them. So a caller can see the ID jump while `check` passes and `open` lists nothing at that number. My probe shows the same for headings inside a code fence: with a fenced `### Q-050` and a fenced comment `# Q-060 …`, the old script gave Q-051 and the new one gives Q-061. Skipping numbers is the safe direction, so the behavior is fine. The gap is in what the contract says.

**Recommendation:** Narrow the comment as Claim 20 asks. Add one clause to the usage text, for example: "one past the highest number in any heading that starts with an ID, malformed or fenced ones included". Widening `check` is outside this brief; list it under "For the dev cycle" if wanted.

#### 2. The new refusals are missing from the usage text

**Severity:** Minor
**Location:** `scripts/questions.sh:37-38`
**Move:** 3 (documentation drift), 4 (error consistency)
**Confidence:** High
**Legibility-target:** for-author

Evidence (the refusals, `:660` and `:663`):
```
        || die "next-id cannot read every questions file; no ID given"
    (( ${#max} <= 18 )) || die "next-id cannot add to Q-$max, the highest ID in a heading; no ID given"
```

`next-id` used to succeed in cases where it now exits 1. With the archive unreadable, the old script printed Q-004 with exit 0; the new one prints nothing on stdout and exits 1. With an unreadable `watching.md`, the exit code goes from 2 to 1, which matches `die`. The change is intended and fits constraint H2 (fail closed). `migrate`'s usage text lists its refusals (`:41-43`), while `next-id`'s still promises only an ID.

**Recommendation:** Add "refused, with no ID printed, when a file cannot be read or the highest ID has more than 18 digits". One edit can cover Findings 1 and 2.

#### 3. The two new refusals do not say which file to fix

**Severity:** Minor
**Location:** `scripts/questions.sh:660`, `:663`
**Move:** 4 (error consistency)
**Confidence:** Medium
**Legibility-target:** for-author

Evidence: the two lines quoted in Finding 2, against the sibling at `:1008`:
```
        if [[ ! -r "$file" ]] || ! entries="$(parse_entries "$file")"; then die "cannot read $file; nothing counted"; fi
```

- **Unreadable file:** the path does reach stderr, but only in grep's own line (`grep: …/questions-archive.md: Permission denied`), not in the `✗ questions.sh:` line. A caller quoting only the `✗` line loses it.
- **ID too long:** nothing on stderr says which of the three files holds the heading. One such heading, even in the archive, stops every new ID in that repository, so the reader has to search for it.
- **Edge case:** the test counts characters, so `### Q-0000000000000000000004` is refused too, where the old script gave the right Q-005. No ordinary ID comes near that length, so this needs no fix alone.

**Recommendation:** For `:663`, name the three files searched or tell the reader to correct that heading. For `:660`, grep's line is adequate; adding the path would match the siblings.

#### 4. `real choice` changes meaning for one live reader, whose rule must change with the merge

**Severity:** Minor
**Location:** `scripts/questions.sh:963`; reader at `docs/working/watching.md:404`
**Move:** 3 (consumer contract), 6 (versioning impact)
**Confidence:** High on the overlap; Low that it would change a reading
**Legibility-target:** for-orchestrator-synthesis

Evidence:
```
    elif [[ "$2" == approve-* || "$2" == reapprove-* ]]; then printf 'build go'
```
`docs/working/watching.md:404` (excerpt; the line continues on both sides):
```
N is `re-dispatch` plus `real choice`, M is `merge`. Leave out of N only entries filed because the owner chose, after 2026-12-22, to be asked before each build loop starts
```

Watch Q-498 (it reopens how many questions reach the owner) tells its reader to take go entries out of N by hand. After this merge `real choice` already excludes them, so doing both subtracts them twice, and the watch could miss its bar of 12. The branch handles this correctly within its brief, which forbids editing `watching.md`: the research doc gives replacement wording, covers output from an older script with no `build go` row, and quotes anchor phrases that I found verbatim in the watch. The exposure is only the time between the merge and that edit.

**Recommendation:** No change on the branch. The dev cycle should apply the replacement wording when it lands the merge, before the next weekly digest is read.

## What Looks Good

- `[unverified — submitted as claim]` The table's header, columns and every other row are unchanged. For 2026-12-21 to 2026-12-31 on this repository, the only stdout difference is `real choice | 15 | 13 | 10 | 0 | 10` becoming `build go | 8 | 5 | 4 | 0 | 0` plus `real choice | 7 | 8 | 6 | 1 | 10`. Opened, Answered and First option add up; stderr is identical.
- `[unverified — submitted as claim]` The new row sits among the judgment rows and prints a First option number; `walkthrough`, `terminal` and `fyi` still print `n/a`.
- `[unverified — submitted as claim]` For an ordinary file, `next-id` keeps its stdout, stderr form and exit code. A missing archive gives the same refusal as before.
- `[unverified — submitted as claim]` Both refusals leave stdout empty and exit 1, so a caller capturing stdout never gets a wrong ID.
- `[unverified — submitted as claim]` The usage text for `counts` defines both `build go` and what remains in `real choice`.
- `[unverified — submitted as claim]` I found no script in `scripts/` or `hooks/` that parses the output of `counts` or `next-id`. `scripts/dev-cycle.sh` uses `open`; `scripts/lib/board-collect.sh` uses `check` and `open`.

## Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---|---|---|---|
| 1 | `next-id` counts headings no other command reports; usage text silent | Minor | `scripts/questions.sh:650-653`, `:37-38` | High |
| 2 | New refusals missing from the usage text | Minor | `scripts/questions.sh:37-38` | High |
| 3 | New refusals do not say which file to fix | Minor | `scripts/questions.sh:660`, `:663` | Medium |
| 4 | Watch Q-498's rule must change with the merge | Minor | `scripts/questions.sh:963`, `docs/working/watching.md:404` | High / Low |

## Overall Assessment

The change is consistent with the script's conventions, and I found nothing Breaking or Inconsistent. The row name, slug-prefix test, refusal form and exit code all follow their neighbors. `next-id` refuses in more cases than before, but each is one where a printed ID could already be in use. Findings 1 to 3 are small wording fixes in `scripts/questions.sh`. Finding 4 needs no branch change, only the follow-up edit the branch already wrote out.

## Goal-Alignment Note

- **Success criterion:** "an API-consistency critique structured per the api-consistency-reviewer skill, returned as your final message (not written to a file)."
- **Answered:** the commands, stdout, stderr, exit codes, usage text and refusal messages that the diff touches; the `counts` table and its readers in `watching.md`, the weekly digest, scripts, guides and skills. Old and new scripts were run side by side on nine `next-id` cases and one real `counts` window.
- **Out of scope:** security, performance and test quality; the test suites and health check were not run; the fact-check's findings were relied on, not re-derived. No tracked file was edited and no probe is still running; its files remain in the scratch directory `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-questions-script-two-fixes/api`.
- **Escalate:** the dev cycle must apply the Q-498 replacement wording when this merges (Finding 4). Whether `check` should also name the headings only `next-id` sees is a separate decision outside this brief (Finding 1).
