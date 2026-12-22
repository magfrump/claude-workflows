Commit: 014fab74

# API Consistency Review — feat/git-exec-state-c2, final confirming pass

**Scope:** the whole branch, `git diff main...HEAD` (merge base e9e38cce), as saved at `/tmp/claude-scratch-c2/2026-12-07-git-exec-state-c2/final.diff` (review reports excluded)
**Date:** 2026-12-08
**Based on:** `docs/reviews/code-fact-check-report-2026-12-08-git-exec-state-c2-final-r{1,2,3}.md` (k=3); prior pass `docs/reviews/api-consistency-review-2026-12-08-git-exec-state-c2-d2p1.md` and rubric `docs/reviews/code-review-rubric-2026-12-08-feat-git-exec-state-c2.md` (advisory)

## Baseline Conventions

Surveyed `scripts/dev-cycle.sh` (header, argument loop, sections 6b/7b), `scripts/build-loop.sh` (mode header, `refuse state` lines), `scripts/d6.sh`, `scripts/lib/{migrations,landings,runtime-log,dev-cycle-read}.sh`, `devcontainer-config/{cc-exit-scan,install}.sh` and `skills/dev-cycle/SKILL.md` step 0.4.

- **CLI modes**: kebab-case `--long-flags`. dev-cycle.sh's read modes are `--check-<noun>` and print one `<word> <arg>` line per argument (`ok`, `skip ARG: WHY`, `keep Q-NNN`), exit 0 when every argument was answered and exit 1 for bad usage. build-loop.sh's modes that write are mostly verb-led (`--merge`, `--start`, `--land-cycle`, `--free-worktrees`), but noun names occur too (`--prompt`, `--approved`). Every mode is listed in the header's `Usage:` block, and the header's `Exit:` paragraph lists which modes need a default branch.
- **Refusal lines**: `refuse <noun>: WHY` on stdout (`refuse d6:` d6.sh:39, `refuse registry:` migrations.sh:122, `refuse state <x>:` build-loop.sh:1007).
- **Digest sections**: `## <n><letter>. <Title>` headings, filled by a lib function named `<prefix>_section` (`rt_section`, `landings_section`). A lib the script cannot load prints a bold `**<Thing> was(were) NOT checked** — WHY` line, and the script checks the lib's file before sourcing it ("as lib/migrations.sh").
- **Lib globals**: a prefix plus `_WHY` for the reason a call failed (`RT_WHY`, `FLOOR_WHY`, `TRUTH_WHY`).
- **Scan internals**: `_snap_<verb>` helpers. Records are tab-separated and their kinds are kebab-case (`gitdir-valid`, `root-repo`, `commondir-file`, `hooksdir`). Every unreadable input fails closed through `_snap_fail` (H2).
- **Questions-file readers**: an awk program is FENCE_AWK plus a body, so fenced content is never read as text (FENCE_AWK's `fence()`: "1: a fence line or fenced content (not text)").
- **install.sh errors**: every fatal path prints `ERROR: … Nothing was installed.` on stderr before `exit 1` (for example install.sh:517-520).
- **GATE_CODE**: one regex in `dev-cycle-read.sh`. Copies of it are pinned by tests: SKILL.md step 0.1's PATHS line and the merge-entry rule, the release paste's check count, the build-loop.sh header prose and the `build-loop-orchestrator.bats` literals.

## Name-Pattern Audit

| New name | Category | Closest existing | Precedent path | Verdict |
|---|---|---|---|---|
| `--git-exec-baseline Q-NNN` | CLI flag | `--check-answer`, `--land-cycle`, `--free-worktrees` | `scripts/dev-cycle.sh:8-14`, `scripts/build-loop.sh:306,689` | Acceptable: kebab-case. It is a noun phrase for a mode that writes, where most writing modes are verb-led, but `--prompt` and `--approved` show nouns are used too. Single-argument and exit 1 on a non-ID (`--check-answer` skips instead); the header documents both. |
| `refuse baseline: WHY` | outcome word | `refuse d6:`, `refuse registry:`, `refuse state X:` | `scripts/d6.sh:39`, `scripts/lib/migrations.sh:122`, `scripts/build-loop.sh:1007` | Consistent |
| `declined:`, `changed again:`, `baseline written:` | outcome words | `ok`, `skip`, `absent`, `keep` (check-mode words) | `scripts/dev-cycle.sh:21-90` | New category (a write mode's result). The prefixes are distinct and unambiguous, and the header lists all four. |
| `## 7c. Git exec state` | digest section | `## 7b. Pending migrations`, `## 6b. …` | `scripts/dev-cycle.sh` (section printf lines) | Consistent |
| `**Git exec state was NOT checked** —` | digest line | `**Migrations were NOT checked** —`, `**Out-of-loop landings were NOT checked** —` | `scripts/dev-cycle.sh:667,772`; `scripts/lib/landings.sh:59` | Consistent |
| `Git exec state hash:` | record/entry line | `Main at:`, `Branch:` | `skills/dev-cycle/SKILL.md` (record template) | Consistent: a label with a colon, copied into the record |
| `(entry-order: …)` legend, `entry-order` F kind | record kind | `gitdir-valid`, `root-repo`, `commondir-file` | `devcontainer-config/cc-exit-scan.sh` | Consistent |
| `tags` (3rd arg), `config`/`attributes <file>` extras | function params | `_snap_opt config`, `_snap_opt attributes`; private `_snap_nested … tag` | `devcontainer-config/cc-exit-scan.sh:975-983` | The extras reuse the F kinds (consistent). The third argument's validation is weaker than the extras' (Finding 3). |
| `_snap_add`, `_snap_once`, `_snap_extra` | private helpers | `_snap_opt`, `_snap_file`, `_snap_fail` | `devcontainer-config/cc-exit-scan.sh` | Consistent |
| `ges_section`, `ges_run`, `ges_baseline`, `ges_*` | lib functions | `rt_section`, `landings_section`, `mig_reset` | `scripts/lib/{runtime-log,landings,migrations}.sh` | Consistent |
| `GES_WHY`, `GES_NC`, `GES_*` | lib globals | `RT_WHY`, `FLOOR_WHY`, `TRUTH_WHY` | `scripts/lib/runtime-log.sh`, `scripts/lib/dev-cycle-read.sh` | Consistent |
| `cw-git-exec-state` (baseline file in the common git dir) | on-disk name | `cw-devc-stage.XXXXXX` | `devcontainer-config/install.sh:506` | Consistent `cw-` prefix. It is the first file the cycle writes in a git dir. |
| `^devcontainer-config/cc-(exit-scan\|gitdir)\.sh$` (GATE_CODE alternative) | config regex | `^scripts/(build-loop\|d6\|dev-cycle\|questions)\.sh$` | `scripts/lib/dev-cycle-read.sh:1064` | Consistent shape. Every pinned copy is updated (SKILL.md:301, :918, build-loop.sh:556, the bats literal, paste count 11 = cd + tip + 8 PATHS + installer). |

## Findings

#### 1. The skill says to quote the hash line in the fyi entry, but the baseline mode does not read a hash line inside a fence

**Severity:** Inconsistent
**Location:** `skills/dev-cycle/SKILL.md:447`; `scripts/lib/git-exec-state.sh:110-115`, `:149`, `:155`
**Move:** 3 (consumer contract), 7 (asymmetry)
**Confidence:** High on the mechanism (probed); Medium on how often it happens
**Legibility-target:** for-author

The skill tells the cycle to "file one `you: fyi` entry quoting the records and the hash line, unless an open entry already carries that line". The digest's records are indented diff lines (`    + hook …`), so an agent is likely to put them, and the hash line after them, in a fenced block. The baseline mode reads the hash line with `"$FENCE_AWK$GES_ENTRY_AWK"`, and `GES_ENTRY_AWK` begins `fence($0) { next }`. Fenced content is therefore never read. Probe (an entry with the hash line inside a ```` ``` ```` block, the lib's own awk): `fenced: []`, `unfenced: [aaaa…]`. The consequence: the owner answers `seen`, and the mode prints `refuse baseline: Q-NNN carries no "Git exec state hash:" line`. That line becomes an agent work item, and the owner has to answer a re-filed entry. There is also an asymmetry. The skill's own dedupe test ("an open entry already carries that line") is an agent reading, which does see fenced text, so the lib and the agent disagree about whether an entry "carries" the line. No loop results, because the work item is deduped per entry, but one owner answer is wasted.

**Evidence:** SKILL.md:447 `file one \`you: fyi\` entry quoting the records and the hash line, unless an open entry already carries that line`; git-exec-state.sh:112 `fence($0) { next }`; :149 `awk -v id="$1" "$FENCE_AWK$GES_ENTRY_AWK"`; probe output `fenced: []` / `unfenced: [aaaa…]` (scratch `/tmp/claude-scratch-c2/2026-12-07-git-exec-state-c2/fapi/p.*`).

**Recommendation:** In the skill line, say the hash line goes on its own line outside any fence (for example "the hash line unfenced, below the quoted records"). Optionally, have `refuse baseline: … carries no … line` mention fences.

#### 2. The accept-rule contract ("declined" for any objection) does not hold when an entry's `Opened:` date is not a real day

**Severity:** Inconsistent
**Location:** `scripts/lib/git-exec-state.sh:122-123`, `:129`, `:134-136`, `:151`; contract text at `scripts/dev-cycle.sh:91-92` and `skills/dev-cycle/SKILL.md:447`
**Move:** 3 (consumer contract: documented behaviour against code)
**Confidence:** High (the fact-check ran it: r1 Claim 13, r2 Claim 27, r3 Claims 29/37/38)
**Legibility-target:** for-author

The public contract is stated in three places. The dev-cycle.sh header says "once Q-NNN is ANSWERED seen, [1] or keep"; `ges_baseline`'s comment says "in every answers-file line check_answer compares"; the skill routes `declined:`. The fact-check (all three runs) found that `ges_baseline` passes the raw `Opened:` field, `o="$(sed -n 3p <<<"$t")"` (`:151`), to `ges_seen_files`, which skips rows with `[[ -n "$2" && "$d" < "$2" && "$c" < "$2" ]] && continue` (`:129`). `check_answer` normalises the date first, `realday "$opened" || opened=""` (`dev-cycle-read.sh:1437`). With `Opened: 2026-13-45`, an answers-file objection that `check_answer` compares is skipped here, and the mode prints `baseline written:` where the contract promises `declined:`. The trigger is narrow (an owner-written `Opened:` that looks like a date but is not a real one), but it is the one path by which an objection reaches neither of the outcome words that signal an objection.

**Evidence:** git-exec-state.sh:151 `o="$(sed -n 3p <<<"$t")"`; :129 `[[ -n "$2" && "$d" < "$2" && "$c" < "$2" ]] && continue`; dev-cycle-read.sh:1437 `realday "$opened" || opened=""  # the lib's one date rule: 2026-00-12 is no date`; dev-cycle.sh:91 `once Q-NNN is ANSWERED seen, [1] or keep`; fact-check r3 Claim 29 (E4): `declined:` with `Opened: 2026-12-01`, `baseline written: c158c178...` with `Opened: 2026-13-45`.

**Recommendation:** Pass `ges_seen_files` the same effective date `check_answer` uses (apply `realday` to `o`, or empty it), and add the fact-check's `Opened: 2026-13-45` case to the accept-rule bats test.

#### 3. `git_exec_snapshot` ignores an unknown third argument but still reads the extras after it

**Severity:** Minor
**Location:** `devcontainer-config/cc-exit-scan.sh:1001`, `:1038`, `:975-983`
**Move:** 4 (error consistency), 3
**Confidence:** High
**Legibility-target:** for-author

The documented signature is `<ws> [<logical ws>] [tags [config|attributes <file>]...]`, so extras exist only after `tags`. The code turns tag mode on only when `$3` is `tags`: `[ "${3:-}" != tags ] || _snap_tagon=1`. It passes `"${@:4}"` to `_snap_extra` unconditionally. A misspelled `tag` or `--tags` therefore runs an untagged snapshot that still records the extras. `GES_PERL` would then die with "an unknown record", so the lib still fails closed, but a future caller would get a silently untagged result. This is inconsistent with the function's own extras parser, which refuses an unknown kind (`*) _snap_fail 'unknown extra file kind %s' "$1"; return 1`), and with H2's "unmodelled input refuses". The prior pass's C7 fix (only `tags` turns the mode on) narrowed this without closing it.

**Evidence:** cc-exit-scan.sh:1001 `[ "${3:-}" != tags ] || _snap_tagon=1`; :1038 `_snap_extra "${@:4}" &&`; :980 `*) _snap_fail 'unknown extra file kind %s' "$1"; return 1 ;;`.

**Recommendation:** Refuse a third argument that is non-empty and not `tags` through `_snap_fail`, keeping the two-argument launcher call unchanged.

#### 4. The new staging step in install.sh exits without the script's `ERROR: … Nothing was installed.` line

**Severity:** Minor
**Location:** `devcontainer-config/install.sh:511`
**Move:** 4 (error consistency)
**Confidence:** High
**Legibility-target:** for-author

The diff adds `mkdir "$stage/claude-home/devcontainer-config" || exit 1`. Every other fatal path in `install_devcontainer` and `extract_commit` prints an `ERROR:` line that ends "Nothing was installed." (for example install.sh:517-520: `echo "ERROR: could not recreate $SRC/claude-home (something reappeared there). Nothing was installed." >&2`). The directory is fresh inside a new temp dir, so a failure is improbable. If it does fail, the owner, who runs this on the host, sees only mkdir's own message and no statement of what was or was not installed.

**Evidence:** install.sh:511 `mkdir "$stage/claude-home/devcontainer-config" || exit 1`; install.sh:517-519 `if ! mkdir "$SRC/claude-home"; then` / `echo "ERROR: could not recreate $SRC/claude-home (something reappeared there). Nothing was installed." >&2`.

**Recommendation:** Use the same `if ! mkdir …; then echo "ERROR: … Nothing was installed." >&2; exit 1; fi` form.

#### 5. The skill's routing of `changed again` and `declined` has unclear wording at two edges

**Severity:** Informational
**Location:** `skills/dev-cycle/SKILL.md:447`; `scripts/lib/git-exec-state.sh:153`, `:159`
**Move:** 3, 7
**Confidence:** Medium
**Legibility-target:** for-author

(a) On "changed again" the skill says "file one `you: fyi` entry quoting the records and the hash line". The `changed again:` line carries the new hash but no records (`changed again: the state now hashes to $h, not $1's $hs; file a new entry`). The digest's records and hash line describe the earlier state. An entry could pair the digest's records with the new hash, or file the digest's old hash, which the next digest will not match. Either way the next cycle converges by filing again, so this is not a loop, only a possibly wasted owner read. (b) `declined:` says "revert or explain the change", and the skill says "revert the change, or file the explanation". On a first run ("no baseline") there is no change to revert, so only the explanation path applies. Both paths terminate: I traced changed, no baseline, changed again, declined, refuse and NOT checked through the skill's lines, and each ends in an open entry, a deduped work item, or `baseline written`. None re-files indefinitely.

**Evidence:** SKILL.md:447 `Otherwise, or on "changed again", file one \`you: fyi\` entry quoting the records and the hash line`; git-exec-state.sh:159 `echo "changed again: the state now hashes to $h, not $1's $hs; file a new entry"`; :153 `echo "declined: $1's answer does not start seen, [1] or keep, so the state is not accepted; revert or explain the change"`.

**Recommendation:** Say that on "changed again" the cycle files the next digest's records and hash line (or waits one iteration), and that on a first run `declined` means file the explanation.

#### 6. Docs the fact-check marked stale or imprecise (consumer-facing descriptions)

**Severity:** Informational
**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:86`; `devcontainer-config/cc-exit-scan.sh:189`
**Move:** 3 (documentation drift)
**Confidence:** High (the fact-check verdicts)
**Legibility-target:** for-author

- The research Plan still reads "`ges_global` in tag mode". `ges_global` was replaced by `_snap_extra` (rubric A2, 7468d58b). The fact-check marks this Stale.
- The scan header's tag-mode description says "every queue carries its entry's context", but the insteadOf rule queue (`_snap_rbases`/`_snap_rpfx`) has no context field. A hit takes the URL's context through `_snap_hit_g`. Mostly accurate. This header is the contract a third tag-mode consumer would read.
- The research doc's "about 430" (§7) is the earlier count. Mostly accurate.

**Evidence:** research doc :86 `` `GES_PERL` rewritten around the tags and the entry-order record; `ges_global` in tag mode ``; cc-exit-scan.sh:189 `with the remotes they queue; every queue carries its entry's context (a queue`; research §7 `the upper part alone is about 430`.

**Recommendation:** Update these three phrases, for example "every URL and name queue carries its entry's context; a rule match takes its URL's".

## What Looks Good

- The outcome vocabulary follows the repo's conventions. `refuse baseline:` matches the `refuse <noun>:` family. The NOT checked line, the section heading and `ges_section`/`GES_WHY` match the 7b/6b siblings exactly. The dev-cycle.sh header, the lib header, the skill line and the code agree on the four outcome words and on "one line, exit 0". `ges_run` turns a death in the scan into a line with the same `refuse baseline:` prefix, so a consumer's prefix match is complete.
- The `--git-exec-baseline` wiring follows its siblings: it is in `Usage:`, it is added to the `Exit:` paragraph's default-branch list and to the `main_by_name` check, and the lib is checked before use "as lib/migrations.sh". Its stricter single-argument rule is stated in the header.
- GATE_CODE and every pinned copy were updated together and remain test-held: step 0.1 PATHS, the merge-entry regex, the build-loop.sh header, the release paste's 9→11 count with "PATHS' eight", and the bats literals.
- Tag mode is additive and opt-in: the record shape only gains trailing fields, and a test strips them back to the launcher's records. `cc-isolated.sh:938` calls with two arguments and is unaffected. The extras reuse existing F kinds (`config`, `attributes`) rather than adding new ones.
- install.sh staging reuses `extract_commit` (committed content, the symlink and NUL checks), and the bats staging tests pin the path. The prior pass's fixes hold: A4 (skill dedupe "unless one names that entry", and the fyi entry carries the hash line), C6 (the entry-order legend is printed), C7 (only `tags` turns the mode on) and A5 (the scan header's locals list now names the tag-mode locals).

## Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---------|----------|----------|------------|
| 1 | A hash line quoted in a fence is invisible to `--git-exec-baseline`; the skill does not say to keep it unfenced | Inconsistent | `skills/dev-cycle/SKILL.md:447`; `scripts/lib/git-exec-state.sh:110-115` | High (mechanism) / Medium (likelihood) |
| 2 | An unreal `Opened:` date lets an answers-file objection through to `baseline written:` (contract says `declined:`) | Inconsistent | `scripts/lib/git-exec-state.sh:129,151` | High |
| 3 | An unknown third argument to `git_exec_snapshot` is ignored while the extras are still read | Minor | `devcontainer-config/cc-exit-scan.sh:1001,1038` | High |
| 4 | install.sh's new `mkdir … \|\| exit 1` lacks the `ERROR: … Nothing was installed.` line | Minor | `devcontainer-config/install.sh:511` | High |
| 5 | Skill wording at the `changed again` and first-run `declined` edges (no loop) | Informational | `skills/dev-cycle/SKILL.md:447` | Medium |
| 6 | Stale or imprecise docs: research Plan `ges_global`, scan header "every queue", "about 430" | Informational | research doc :86; `cc-exit-scan.sh:189` | High |

## Overall Assessment

The branch's public surfaces are consistent with the repo's conventions: the CLI mode, its outcome words, the digest section, the NOT checked line, the lib naming, the record kinds, the GATE_CODE copies and the install staging. The four documents that describe them (the dev-cycle.sh header, the lib comments, the skill's 7c lines and the scan header) agree with each other and with the code, with one exception the fact-check proved: the accept rule's "every answers-file line check_answer compares" fails for an unreal `Opened:` date (Finding 2). The skill handles every outcome without a loop. The one real interface gap between the skill and the lib is fencing (Finding 1): the skill tells the agent to quote what the lib will not read inside a fence, which costs an owner answer when it happens. Everything here can be fixed in place with a few lines and needs no convention survey. There are no breaking changes for existing consumers: the launcher's two-argument call and its records are unchanged.

## Goal-Alignment Note

The branch's goal is a digest section that flags writes git would act on, accepted only by the owner's `seen`/`[1]`/`keep` (Q-433 [1], Q-434 [2]), with the launcher unchanged. The API surface serves that goal. Findings 1 and 2 bear on it directly. Finding 2 is the only route found by which an owner's written objection does not produce `declined:`. Finding 1 is the only route by which an owner's `seen` does not take effect. Both are small, local fixes. Findings 3-6 concern hygiene and legibility and do not affect whether the goal is met.
