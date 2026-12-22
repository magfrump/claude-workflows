Commit: 09aa2e88

# API Consistency Review — feat/git-exec-state-c2, dispatch 2 loop pass 1

**Scope:** `git diff 88bd68ab..HEAD` (438d1444, 09aa2e88), saved at `/tmp/claude-scratch-c2/2026-12-07-git-exec-state-c2/p1.diff`; review artifacts excluded
**Date:** 2026-12-08
**Based on:** `docs/reviews/code-fact-check-report-2026-12-08-git-exec-state-c2-d2p1.md` (0 Incorrect; Stale: claim 1, the scan header's shared-locals list, and claim 19, the research doc's "Remaining Must Address")

## Baseline Conventions

Surfaces this diff touches, and what consumers already rely on:

- **The scan's record format** (`devcontainer-config/cc-exit-scan.sh:163-189`): tab-separated `F <kind> <path> <attrs>`, `C <config> <key value>` and `W <kind> <path>` records. F kinds are lower-case words joined by hyphens (`gitdir-valid`, `root-repo`, `commondir-file`, `legacy-remote`). The header lists the locals the `_snap_*` helpers share, and it is the list a maintainer of a caller that mirrors them reads (`ges_global`).
- **Function arguments in the scan**: positional. An optional trailing word switches a mode, and any non-empty value counts (`_snap_key "$1" "$2" check` at `:440`/`:449`; `_snap_nested "$real/worktrees" tag` at `:958`).
- **dev-cycle.sh check modes**: each prints one line and exits 0, starting with a fixed prefix that the skill matches on (`refuse d6:`, `refuse baseline:`, `baseline written:`, `changed again:`, and `--check-answer`'s `keep/drop/done/unrecognized/open/skip`). The script header (`scripts/dev-cycle.sh:88-113`) lists each mode's outcomes. The lib's function comments restate them.
- **Answer reading**: `OPTION_AWK` (`scripts/lib/dev-cycle-read.sh:1164-1185`) is described as "one rule for what an answer's text means (S3)". It accepts `[1]`, `1` or `keep` as keep.
- **How the skill files repeat findings**: each "file one … item" clause carries a dedupe condition, for example `SKILL.md:287` "unless an open one quotes the same lines" and `:454` "unless one already reports them".
- **Owner-facing change lines**: the scan's exit report shows records as `+ / - / ~ <kind> <path>` and prints a legend for the F kinds that are not obvious (`cc-exit-scan.sh:1366-1371`: `gitdir-valid ->`, `root-repo ->`).

## Name-Pattern Audit

| New name | Category | Closest existing | Precedent path | Verdict |
|---|---|---|---|---|
| `git_exec_snapshot` 3rd arg `[tags]` (any non-empty value) | parameter | `_snap_key … check`, `_snap_nested … tag`, 2nd arg `[<logical ws>]` | `devcontainer-config/cc-exit-scan.sh:440,958,969` | Consistent: a trailing mode word that any non-empty value turns on. Minor drift: the public word is `tags` and the private one `tag` (Finding 6) |
| context field (last field of every tag-mode record), position field (C only) | record field | the F/C/W field lists | `cc-exit-scan.sh:171-189` | Consistent: appended last, so launcher-mode records keep their shape (fact-check claim 6: byte-identical output) |
| `F entry-order <config> #hash` | record kind | `gitdir-valid`, `root-repo`, `commondir-file` | `cc-exit-scan.sh:905,1007,1009` | Consistent in name. Not explained to the reader of the output (Finding 3) |
| `declined:` outcome | CLI output prefix | `baseline written:`, `changed again:`, `refuse baseline:` | `scripts/lib/git-exec-state.sh:134,148-158`; `scripts/dev-cycle.sh:91-92` | Consistent: one line, exit 0, and a first word no other outcome starts with. It ends with an instruction, as `changed again: …; file a new entry` does |
| `_snap_add`, `_snap_once` | private function | `_snap_file`, `_snap_opt`, `_snap_fail` | `cc-exit-scan.sh:190-200` | Consistent: `_snap_` verb |
| `_snap_tagon`, `_snap_tag`, `_snap_q`, `_snap_utags`, `_snap_ntags`, `_snap_hit_g` | shared local | `_snap_ubases`, `_snap_nbases`, `_snap_hit_b` | `cc-exit-scan.sh:977-985` | Consistent in name. Missing from the header's shared-locals list (Finding 2) |
| `GES_DATA`, `GES_SEEN_AWK` | lib constant | `GES_ALLOW`, `GES_ENTRY_AWK`, `ANSWER_AWK`, `OPTION_AWK` | `scripts/lib/git-exec-state.sh`, `scripts/lib/dev-cycle-read.sh:1168,1185` | Consistent: `GES_` prefix, `_AWK` suffix for awk programs |

## Findings

#### 1. A `declined:` (or `refuse baseline:`) outcome is re-run and re-filed every cycle

**Severity:** Inconsistent
**Location:** `skills/dev-cycle/SKILL.md:446-447`; `scripts/lib/git-exec-state.sh:148`
**Move:** 3 (consumer contract), 7 (asymmetry)
**Confidence:** Medium-High
**Legibility-target:** for-author

Evidence (verbatim):

```
Section 7c (once the image's digest has it): on "changed" or "no baseline", if the newest entry carrying its `Git exec state hash:` line is ANSWERED on main, run `dev-cycle.sh --git-exec-baseline Q-NNN` with that ID through d6 from WT (one answer line, exit 0).
Otherwise, or on "changed again", file one `you: fyi` entry quoting the records and the hash line, unless an open entry already carries that line (the owner accepts with `seen`); a `refuse baseline:` line is an agent work item, and `declined:` one to revert or explain the change in a new entry.
```

Here is the sequence. The owner answers entry Q-A, which carries hash H, with `drop` or a prose objection. Baseline mode prints `declined:`, and the skill files an agent work item. On the next cycle the digest still says "changed" with hash H, and Q-A is still the newest entry carrying H. It is ANSWERED, so the skill runs the baseline mode again, gets `declined:` again, and files another work item. This repeats every cycle until the agent acts on the item. Under step 4's rule (`SKILL.md:648-653`) that waits until an item is older than the last record, at most three items per cycle. Two gaps let it repeat:

- The declined clause has no dedupe. Its sibling clauses in the same skill do: "unless an open entry already carries that line" in the same sentence, "unless one already reports them" at `:454`, and "unless an open one quotes the same lines" at `:287`.
- The clause doesn't say whether "a new entry" carries the hash line. The loop ends only when the explanation is a `you: fyi` entry that carries H. Such an entry is open, so it becomes the newest carrier and the "Otherwise … unless an open entry already carries that line" branch applies. An explanation filed as a roadmap item, or as an entry without the hash line, leaves Q-A as the newest ANSWERED carrier, and the cycle runs again.

`refuse baseline:` has the same no-dedupe gap. For example, "Q-NNN carries more than one hash" re-fires every cycle. That clause predates this diff, but this sentence was rewritten here. The declined case also covers a first run ("no baseline"), where "revert the change" has nothing to revert to, so "explain in a new entry" is the only exit.

**Recommendation:** Spell the exit out in the skill line. Suggested wording: "`declined:` is one agent work item, unless one names that entry: revert the change, or file the explanation as a new `you: fyi` entry quoting the records and the hash line." Add the same "unless one names it" condition to the `refuse baseline:` work item. That makes the newest carrier open, so the next cycle takes the no-op branch.

#### 2. The scan header's shared-locals list leaves out the tag-mode locals that `ges_global` must mirror

**Severity:** Minor
**Location:** `devcontainer-config/cc-exit-scan.sh:163-169` (list), `:187-188` (the note that relies on it)
**Move:** 3 (documentation drift)
**Confidence:** High
**Legibility-target:** for-author

Evidence (verbatim):

```
# (bash dynamic scoping): _snap (the records), _snap_seen (walked dirs), _snap_ws,
...
# and the insteadOf pass's queues (_snap_urls/_snap_ubases, _snap_rbases/
# _snap_rpfx, _snap_hit_t/_snap_hit_b, _snap_rwseen, _snap_k, the _snap_rwn/
```
and
```
# That lib's ges_global also calls _snap_config and _snap_opt itself, declaring
# the locals they read: a renamed local or record field needs the same change there.
```

This builds on fact-check claim 1 (Stale). The header is the contract for an outside caller, `ges_global`. It tells that caller to mirror the locals, but the list leaves out `_snap_tagon`, `_snap_tag`, `_snap_utags`, `_snap_ntags` and `_snap_hit_g`. It also still says `_snap_seen` holds "walked dirs", but `_snap_seen` now holds the `u:`/`t:` keys too, and `_snap_rwseen` keeps only `r:`. A maintainer who renames `_snap_tag` and checks this list will not see that `ges_global` declares it (`scripts/lib/git-exec-state.sh:24`). In tag mode under `set -u`, that rename kills the digest's subshell, which reports NOT checked: it fails closed, but the cause is not obvious.

**Recommendation:** Add the five names, and reword `_snap_seen` as "walked dirs and URLs, keyed by context" and `_snap_rwseen` as "rules". This is a host-tool edit, so it rides the same trailer as the rest of the scan change.

#### 3. The new `entry-order` record kind is not explained in the 7c output, the skill or the script header

**Severity:** Minor
**Location:** `scripts/lib/git-exec-state.sh:69` (emitted), `:41` (only description); `skills/dev-cycle/SKILL.md:446-447`; `test/scripts/git-exec-state.bats:105-110`
**Move:** 3 (documentation for consumers), 7
**Confidence:** Medium
**Legibility-target:** for-owner

Evidence (verbatim):

```
for (keys %seq) { my ($t, $cf) = split /\t/, $_, 2; my $q = $seq{$_}; $out{"F\tentry-order\t$cf\t" . hn(join("\n", map { $q->{$_} } sort { $a <=> $b } keys %$q))} = 1 }
```
```
    git config --add core.sshCommand a  # the same entries as a set
    changed "~ entry-order $R/.git/config"
```

In the repeat or reorder case this record exists to catch, the change list has no `+` or `-` C line, because the C records dedupe as a set. The one line the owner's `you: fyi` entry quotes is `~ entry-order <path>  #<hash>`. No owner-facing text says what this means ("an entry in this file was repeated or reordered; read the file in order"). The only description is a lib comment. The scan's own owner-facing report adds a legend for its non-obvious kinds (`cc-exit-scan.sh:1370-1371`, `gitdir-valid ->`, `root-repo ->`), and section 7c has none. The owner is then asked to answer `seen` to a line they cannot read.

**Recommendation:** Have `ges_section` print one legend line when an `entry-order` record is in the change list (for example "~ entry-order: an entry in this file was repeated, removed or reordered; compare it in order"). Alternatively, have the skill's fyi clause add that gloss. The second option matches the "Gloss every reference" rule.

#### 4. The research doc still describes the replaced answer rule and lists closed items as open

**Severity:** Minor
**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:78`, `:148-152`
**Move:** 3 (documentation drift)
**Confidence:** High
**Legibility-target:** for-author

Evidence (verbatim):

```
- Baseline mode, section wiring, skill lines and the answered-entry check: C1's (reviewed there over three passes; its reds were all in the snapshot code this replaces), plus review pass 1's changes: a `drop` answer refuses, and `ges_run` turns a death into NOT checked.
```
```
## Remaining Must Address

- A4/A12, the baseline's answer rule (section 4's question).
- A13, entry order and count not compared (residuals), needs a host-tool edit.
```

The lib's header names this doc as its design reference ("Residuals: the research doc's"). Under dispatch 2, `drop` no longer refuses: it prints `declined:` (`git-exec-state.sh:136-148`). A4, A12 and A13 are closed, as the doc itself says at `:27` and `:31`. This is fact-check claim 19 (Stale), plus line 78, which the fact-check did not list. A reader who goes from the code to the doc gets the old contract for `drop`.

**Recommendation:** Change line 78 to "a `drop` answer refuses (dispatch 1; now `declined:`, section 6)". Mark "Remaining Must Address" as dispatch 1's state, or strike A4, A12 and A13 there with a pointer to sections 5 and 6.

#### 5. The accept rule is documented narrower than it is, and diverges from `--check-answer`'s reading

**Severity:** Informational
**Location:** `scripts/dev-cycle.sh:91`; `scripts/lib/git-exec-state.sh:127-130,148`; `scripts/lib/dev-cycle-read.sh:1164-1166`
**Move:** 3, 7
**Confidence:** High
**Legibility-target:** for-author

Evidence (verbatim):

```
#   --git-exec-baseline  write section 7c's baseline (lib/git-exec-state.sh; its only write) once Q-NNN is ANSWERED seen, [1] or keep on the
```
```
# ANSWER_AWK with one more word: an answer starting "seen" (the fyi answer) reads as keep, by the option rule's word test.
```

`OPTION_AWK` also accepts a bare `1` or `1.` as keep (fact-check claim 12), so the header, the lib comment and the `declined:` text ("does not start seen, [1] or keep") describe a narrower rule than the code applies. This is harmless, because it accepts more than it says. Separately, `seen` is now keep in `--git-exec-baseline` but still `unrecognized` in `--check-answer`, which uses the same `OPTION_AWK`. `dev-cycle-read.sh:1164-1166` calls `OPTION_AWK` "one rule for what an answer's text means (S3)". The extension is a deliberate local wrapper that the research doc (section 6) justifies, but nothing at the shared rule points to it.

**Recommendation:** Write "seen, [1]/1 or keep" in the three places, or leave it. Add one line to the `OPTION_AWK` comment: "`GES_SEEN_AWK` (lib/git-exec-state.sh) adds `seen` for the fyi baseline answer."

#### 6. The public tag-mode word `tags` and the private `tag` differ, and any value turns tag mode on

**Severity:** Informational
**Location:** `devcontainer-config/cc-exit-scan.sh:969-978`, `:958`; `scripts/lib/git-exec-state.sh:75`
**Move:** 2 (naming)
**Confidence:** Medium
**Legibility-target:** for-author

Precedent: trailing mode word, any non-empty value, used in `devcontainer-config/cc-exit-scan.sh:440,449` (`_snap_key … check`) and `:958` (`_snap_nested … tag`)

Evidence (verbatim):

```
# git_exec_snapshot <ws> [<logical ws>] [tags]: the records above for <ws>, sorted
```
```
  local _snap_tagon="${3:+1}" _snap_tag=- _snap_q
```

The convention is followed. The nit is that the public signature calls the word `tags` while the internal mode word is `tag`, and `${3:+1}` means `git_exec_snapshot ws lws off` (or `0`) also turns tag mode on. Only one caller exists, and it passes `tags`, so nothing breaks today.

**Recommendation:** Optional. Say "any third argument (the lib passes `tags`)" in the signature comment.

## What Looks Good

- **Launcher compatibility.** Tag mode only appends fields, and with it off the output is byte-identical to the 88bd68ab scan (fact-check claim 6; 217 launcher and host-tool tests pass; a bats test strips the two fields and compares). For the host consumer (`cc-isolated.sh:938`, `cc-exit-scan.sh:1315`), the change adds an optional argument and is backward compatible.
- **The record contract is enforced at the consumer.** `GES_PERL` dies on any record shape outside `F/5`, `C/5` (numeric position) or `W/4`, so a change to the scan's format fails closed as NOT checked instead of being misread.
- **`declined:` gets its own word, as dispatch-1 API review pass 2 asked.** A `drop` no longer shares the `refuse baseline:` prefix with tool faults, so the skill can route the owner's choice differently from a fault. The four outcomes match across the script header (`dev-cycle.sh:91-92`), the lib comment (`git-exec-state.sh:131-133`), the research doc (section 6) and the skill line.
- **"newest entry carrying its hash line"** fixes the ambiguity between several entries that carry the same hash. Together with the open-entry dedupe, it makes the `changed again:` → new fyi → `seen` path end after one round.
- **Naming.** `entry-order`, `_snap_add`/`_snap_once`, the `_snap_*tags` queues, `GES_DATA` and `GES_SEEN_AWK` all follow their neighbors' shapes.
- **Reuse.** `GES_SEEN_AWK` is built from `ANSWER_AWK` by renaming the function, not by restating it (S3).

## Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---------|----------|----------|------------|
| 1 | `declined:`/`refuse baseline:` re-run and re-filed each cycle: no dedupe, and the "new entry" is not said to carry the hash line | Inconsistent | `skills/dev-cycle/SKILL.md:446-447` | Medium-High |
| 2 | Scan header's shared-locals list leaves out the five tag-mode locals that `ges_global` mirrors | Minor | `devcontainer-config/cc-exit-scan.sh:163-169` | High |
| 3 | `entry-order` change line is not explained anywhere the owner reads | Minor | `scripts/lib/git-exec-state.sh:69`; `SKILL.md:447` | Medium |
| 4 | Research doc: "a `drop` answer refuses"; A4, A12 and A13 still listed as open | Minor | `docs/working/research-2026-12-07-git-exec-state-c2.md:78,148-152` | High |
| 5 | Accept rule also takes bare `1`; `seen` reads differently in `--check-answer` with no pointer at `OPTION_AWK` | Informational | `scripts/dev-cycle.sh:91`; `dev-cycle-read.sh:1164-1166` | High |
| 6 | Public `tags` vs private `tag`; any value turns tag mode on | Informational | `cc-exit-scan.sh:969-978` | Medium |

## Overall Assessment

The new surfaces follow the codebase's conventions. Tag mode is an optional trailing argument that leaves launcher output byte-identical. The new record kind and outcome word are shaped like their neighbors. The four baseline outcomes are listed the same way in the script header, the lib and the skill. The one consumer-contract problem is in the skill, which consumes these outcomes (Finding 1). After a `declined:` (and, as before, a `refuse baseline:`), the declined entry stays the newest ANSWERED carrier of the hash, and no dedupe clause stops the cycle from re-running the mode and re-filing the work item until the agent acts on it. The fix is one sentence in the skill. The rest is documentation drift, fixable in place: the scan header's locals list, a legend for `entry-order`, and two stale passages in the research doc. No outcome is breaking: the lib has never been on main, so no v1 baseline exists.

## Goal-Alignment Note

- **User goal (restated):** review branch `feat/git-exec-state-c2` in a review-fix loop before merge. This pass is the API-consistency critic.
- **Success criterion:** a report at this path, structured per the api-consistency-reviewer skill, with first line `Commit: 09aa2e88`. Met.
- **Brief's specific asks:** (a) the outcomes are documented the same way in the dev-cycle.sh header, the lib comments and the skill. Checked, and they match: four outcomes everywhere. Finding 5 is a doc-narrowness nit. (b) The skill handles each outcome without loops. Checked: `baseline written:` needs no action; `changed again:` ends after one round because of the "newest" and open-entry dedupe; `declined:` and `refuse baseline:` can repeat every cycle (Finding 1). (c) The `entry-order` record kind. Checked (Finding 3). (d) The tag-mode record format and the third argument. Checked (Findings 2 and 6, What Looks Good).
- **Not covered:** behavior was taken from the fact-check report and not re-executed. Finding 1 is a reading of the skill text, not an observed cycle run.
