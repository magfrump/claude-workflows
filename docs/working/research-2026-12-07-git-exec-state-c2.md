# Research: the digest's git exec state section, built on cc-exit-scan's snapshot (C2)

Date: 2026-12-07 · Brief: `docs/working/briefs/2026-12-07-git-exec-state-c2.md` · Branch: `feat/git-exec-state-c2` · Base: e9e38cceef51034a6c72d5c2da9a3e805f55e04f

Failure-pattern grep: `rg -n '^- \*\*FP-' docs/failure-patterns.md | rg -i 'absent|cannot see|unsearch|second implementation|reuse|duplicate|redact|token|secret|private|dynamic scop|internal'` matched 7 lines (FP-018, 030, 097, 106, 107, 119, 121), none on this design's subject: they are ipset, help-text, auth, exit-code and vacuous-assertion entries. The fault class that capped C1 (a path git cannot see read as "nothing there", rubric R5 to R7 on `feat/git-exec-state-digest`) has no FP entry; C2 avoids it by reusing a scan that fails closed on every unlistable directory.

Failure-pattern skip: no fix in this branch repairs a defect that shipped; any fix(...) commit here corrects code this branch itself adds before it merges.

## Motive

The owner answered Q-424 [2] (abandon C1, the new-library design, for C2, reuse of cc-isolated's exit scan), noting they may want the constraints to weigh reuse more. The need is the roadmap's "Git exec-state flag in the digest" (Q-350 R2 [b]): nothing stops a loop writing a hook or a config entry, and a plant runs in later git calls, `install.sh`'s on the host included. The design is `docs/working/research-2026-12-03-git-hooks-config-writes-design.md` at ab327abf, sections C, Decision and "For the dev cycle".

## Dispatch 2: the owner's answers

Dispatch 1 ended at the review cap with `escalate` (sections "Review" onwards). The owner answered Q-433 [1] (redesign: the scan tags each worktree's records and records each file's entry order, and the wrapper drops records by tag) and Q-434 [2] (only an answer starting `seen`, `[1]` or `keep` accepts a baseline). This dispatch builds both; sections 2 to 4 below are updated to match, and the dispatch-1 text that the redesign replaces is cut.

### 5. How the scan tags (divergent design on the mechanism; Path A)

Seeded with H1 to H3, S3 (one code path), S8, S10. The answer fixes the "what" (tags from the scan, an order record); the "how" had three candidates:

| Option | What it takes | Verdict |
|---|---|---|
| A. Tag mode: an opt-in third argument to `git_exec_snapshot` adds a context field to every record (`-`, or the `%q` private git dir of the linked worktree whose walk reached it) and an entry position to C records; seen-sets are keyed by context, and the main context wins (a resource main walked is never re-walked; one a worktree walked first is walked again by main) | 62 added and 34 removed lines in the scan at 09aa2e88; launcher output unchanged with the flag off (the 217 launcher tests, and the fact-check's run of the old and new scan on one repo), and tag mode only adds fields (a test compares the two modes) | **chosen** |
| B. Exclusion mode: the scan skips standard worktrees itself | the scan would own the "standard layout" rule a second time beside `scan_std_worktrees`, and a skipped worktree leaves no record to show a plant | fails S3 and H2 |
| C. A separate tag record per walk root (`T <tag> <record>`) | the same walk changes plus a second record shape for the wrapper to join | dominated by A |

Under A the wrapper's job shrinks to: for each worktree context P whose records under P are only `P/commondir` holding `../..`, `P/hooks` missing and other missing hooks dirs, with at most one `.git` naming P, drop that context's records under P or under the `.git`'s working tree; hash; and turn each config file's entries, in order and without the data-only keys, into one `entry-order` record (closes A13). The candidate matching on dotgit hashes, the hooksPath re-derivation (`@hp`, `@rel`) and the remote re-derivation (`@rr`) are gone, which removes the class every dispatch-1 pass found an edge in (rubric A3, A9, A10, A11, A15, C18, C20). A context's records outside P and its working tree stay (they over-report; nothing is hidden).

### 6. The accept rule (Q-434 [2]) and its outcome word

Superseded by section 8 (Q-451 [2], the added-lines rule); kept as the record of dispatches 2 to 4. `ges_baseline` keeps `check_answer` for the entry's validity (ANSWERED, one entry, readable files) and reads the entry's first answer with `ANSWER_AWK` whose option function also maps a leading `seen` to keep by the same word test (`GES_SEEN_AWK`, built from `ANSWER_AWK` rather than restated: S3). Since dispatch 3 (Q-437 [1], below), objections are read from every place the owner answers, with no date window, because an objection can only decline: every answer-like line in the entry (`ID:` or a bold `**answer` label, not only the first), and every line in every answers file on main that answers ID (a bare `ID:` line by its next line, as `ANSWERS_FILE_AWK`'s hint) or names it anywhere else (`**Q-001:** no`, a note on another question), each read by the seen-aware option rule (`ges_objection`, `GES_FILE_AWK`). Anything but keep prints `declined: ...; revert or explain the change` naming the line. A fault prints `refuse baseline:` (an unreadable answers file anywhere, since it may hold an objection; a listing or read failure). `check_answer`'s conflict rows (17 to 19 in its table: two sources reading different options, which a `seen` against `[1]` is to it, because it reads `seen` as no option) are not refusals here: they go on to the reading above, so an option against `seen` declines and `seen` with `[1]` accepts. A change in those rows' wording makes them refuse again (the safe direction).

### Dispatch 3: the owner's answer Q-437 [1]

Dispatch 2's loop ended at its cap with ambers A12 (three objection shapes the accept rule missed: a real but wrong Opened: date, a second answer line in the entry, an answers-file line outside the `Q-NNN:` grammar), A13 (two wrong comments) and A14 (outcome words: an option conflict refused, a read fault declined). The owner chose one more iteration (fix as the rubric proposed, then one final confirming review). The fix is the rubric's own proposal, so no new design pass: the one choice with options was how to read the three shapes, and reading every line that names the ID with no window dominates (it can only decline; a narrower grammar repeats A12). Its cost: an old line for a reused ID, or a note naming the ID on another question's line, declines, and an unreadable answers file of any date refuses; both are the fail-closed side and the decline names the line.

### Dispatch 4: the owner's answer Q-448 [1]

Dispatch 3's final confirming pass found ambers A15 (the entry reader let a `seen` entry through when a later line in another shape objected), A16 (a lowercase ID in an answers file was not read), A17 and A18 (two doc lines). The owner chose one more iteration. The fix is the rubric's proposal: the entry reader takes the answers-file rule. Every line in the entry that answers or names the ID declines unless it reads `seen`, `[1]` or `keep`: an `ID:` line reads its text; a line that starts like an answer label (the bold one `ANSWER_AWK` reads, or after any `-*+>_` and blanks the word `answer` or `answered` and a colon, with any text but letters and a colon allowed before the colon) reads its text by the bold label rule; any other line naming the ID, in any case, reads `mentioned`. Both mention scans compare the upper-cased token, so `q-001` is the ID.

One choice had three options: how the entry reader gets the bold label's text. (a) Restate `ANSWER_AWK`'s eight lines in the lib; (b) move them into a function `label_text` (`LABEL_AWK` in the reader lib), which `ANSWER_AWK` and the entry reader both call; (c) run `ANSWER_AWK` once per candidate line. (b) dominates under S3 (one source for the rule) at no runtime cost, and `ANSWER_AWK`'s behaviour is unchanged (its suites pass: dev-cycle, build-loop-orchestrator, board, questions-counts, build-loop-check, 362 cases); (a) is the drift A15 came from, and (c) costs a process per line. Path A.

Its cost: a 7c entry that names its own ID in its body, or holds a label-shaped line such as `Answer: ...` that is not the owner's answer, declines unless that line reads seen, [1] or keep. Prose such as "Answer seen to accept" is not a label (letters before the colon) and is read as nothing. Both are the fail-closed side.

### 7. Size

The unit entered the loop at 400 code lines (dispatch 1, a0585514). The redesign is the escalation's chosen fix, so it is measured by the review-fix loop's size re-check (limit ~800, `workflows/review-fix-loop.md`), not as a new unit: 536 against main at 09aa2e88, 585 after review pass 1's fixes, 595 after the final pass's, 654 after dispatch 3's fix (1681d9e4) and 699 after dispatch 4's. A split was considered (the scan's tag mode as a lower unit, the digest above it), but the upper part alone was about 430 at 09aa2e88 and about 556 at 82c52102, so the split does not bring either part under the entry cap. If the cycle reads acceptance criterion 7 as the entry cap, the split is: unit A, `devcontainer-config/cc-exit-scan.sh` with the tag-mode test; unit B, the rest, stacked on A.

## What was read

- `devcontainer-config/cc-exit-scan.sh` (whole): `git_exec_snapshot` emits tab-separated F (file), C (config entry, value raw) and W (relative-path marker) records; `scan_diff` renders two snapshots' difference; `scan_std_worktrees` decides whether a difference is only standard worktrees (on-disk checks, no hash); `scan_vis` makes control bytes visible. It runs under `set -euo pipefail` in `cc-isolated.sh`, so it is `set -u` clean.
- `devcontainer-config/install.sh`: `PAYLOAD` already stages `cc-exit-scan.sh` and `cc-gitdir.sh` into the config dir, which is the Docker build context (`devcontainer.json` `build.context`); `CLAUDE_HOME_SRC` entries become `/opt/claude-workflows/<basename>` and `link-claude-home.sh` links a fixed list of seven names.
- `devcontainer-config/Dockerfile`: `COPY claude-home/ /opt/claude-workflows/`, then a RUN that makes the tree root-owned, dirs 0555, `.sh` 0555.
- `scripts/lib/dev-cycle-read.sh`: `git_harden` (GIT_CONFIG_GLOBAL=/dev/null, so the digest's git reads no global file), `GATE_CODE` and its two pinned copies in `skills/dev-cycle/SKILL.md` (tests in `test/scripts/build-loop-orchestrator.bats`), `check_answer`, `main_entry`, `FENCE_AWK`.
- C1 at 363cb9e9: `scripts/lib/git-exec-state.sh`, its `dev-cycle.sh` hooks, its skill lines, `test/scripts/git-exec-state.bats`, and the blocked marker's R5 to R7.

## Design choices

### 1. How the scan reaches the image (divergent design; Path A)

Seeded with H1 (gate code runs from a copy the change cannot edit), H2, H3, S3 (one code path), S8 (no growth of `install.sh`; small units), S10, S11.

| Option | What it takes | Verdict |
|---|---|---|
| A. `install.sh` `CLAUDE_HOME_SRC` += the two files | they land as `/opt/claude-workflows/cc-exit-scan.sh` by basename, unlike the repo layout, so the lib would look in two places; `CLAUDE_HOME_SRC` also feeds the bare-host install (decision 037), which would put both files into the host's own `~/.claude` as two new top-level entries, and the "seven entries" tests and review would change | dominated |
| B. Dockerfile `COPY cc-exit-scan.sh cc-gitdir.sh /opt/claude-workflows/devcontainer-config/` | one line, but decision-log row 71 keeps host tools out of the boundary manifest and bars any COPY of one (pinned by `test/cc-isolated-functions.bats` "every regular file in install.sh's PAYLOAD is hashed"): a host-tool edit leaves the blessed hash alone, so the image would keep running a stale scan with nothing to trigger a rebuild. Built first, and refused by that test | fails a recorded invariant |
| C. Vendor a copy into `scripts/lib/` | a second copy of a host tool, drifting (S3: one source per rule) | fails S3 |
| D. A symlink in `scripts/lib/` | the installer refuses links in the payload | fails |
| E. Move the scan into `scripts/lib/` | rewrites the host launcher's source path, host manifests and their tests; a host-tool change for no gain | dominated |
| J. `install.sh`'s container stage extracts the commit's two files into `claude-home/devcontainer-config/` | three lines in `install_devcontainer` (S8 asks for no growth of `install.sh`: a small cost, ranked, not a hard line); the files are then part of `claude-home`, which the boundary manifest hashes, so a scan change re-blesses and rebuilds the image; `COPY claude-home/` puts them at `/opt/claude-workflows/devcontainer-config/`, the repo's layout, root-owned by the existing RUN (H1); the bare-host install is untouched | **chosen** |

J is the one option that survives row 71 and S3 with one lookup path; its cost is three lines in an over-cap file. The lib finds the scan at `<lib>/../../devcontainer-config/` by its physical path (`cd -P`), so a run through `~/.claude/scripts` (a link into the image) cannot pick up a file a session wrote beside the link (tested). A consequence worth naming: row 71 let a host-tool change skip the rebuild; for these two files it no longer does, because the image now runs them as gate code.

### 2. How values are hashed or redacted (divergent design; Path A)

| Option | Verdict |
|---|---|
| A. A wrapper (`GES_PERL` in the lib) that rewrites the snapshot's records | **chosen**: no host-tool change for hashing (dispatch 2's scan edit adds tags only), and the host's exit report keeps showing values to the owner who needs them to undo a plant |
| B. Change `git_exec_snapshot` to hash values | the host report would lose the values; needs a host run (S10) |
| C. A mode flag in the host tool | the same host-tool change plus a second output shape to keep in step |

The wrapper uses perl, which `dev-cycle.sh` already requires, with core `Digest::SHA`: one process for all records. Every C record's value becomes `#` and 16 hex of its sha256; a key's subsection prints only when it is plain (`[A-Za-z0-9._/-]`), so any URL, `@` or `:` in it is hashed (the design asked for `@` and `://`; this is stricter). W records' third field (a config path, or a URL for remotes) and symlink targets are hashed too. File paths stay readable, since they are what the owner acts on, except a path part holding an `@`: an `insteadOf` rule with a relative base turns a URL with userinfo into a local path (review pass 1), so any `/`-segment holding an `@`, spaces included, in any field of any record (a config file's path, a `gitdir` target), is hashed, as is the whole path of a remote that does not exist (a URL made local can carry a token outside userinfo), and a NOT checked reason has such parts replaced by `(hidden)`. The config file's own content hash is dropped from its F record, because every entry is already a C record and an IDE's data-only key would otherwise flag the file.

### 3. Other choices, one line each

- Which checkout to scan: the main checkout (the common dir's parent). The digest runs from a fresh linked worktree each iteration, and a snapshot of that would carry its changing path in every record. A bare common dir is NOT checked (stated residual).
- Loop worktrees: dropped by the scan's tags (section 5); a worktree's context is in git's layout only when the scan recorded nothing under its private dir but `commondir` (`../..`) and missing hooks dirs (git's own HEAD, index and gitdir are not records) and at most one `.git` names it, so a plant there keeps every record of that worktree (a change). Hooks or remotes main's own config reaches inside a loop worktree are in main's context and stay (tested: an absolute hooksPath through an include, a bare remote).
- Global config: the scan follows your own config but does not record it (on the host the container cannot write it); in the container a loop can, so the lib passes `~/.gitconfig`, the XDG config and attributes to `git_exec_snapshot` as extra files after `tags`, which records them in the main context like the checkout's own (dispatch 2, review pass 1: this replaced `ges_global`, which re-declared about 35 of the scan's private locals; architecture finding 1). A death in the scan still reads as NOT checked through `ges_run` (tested with a renamed declaration). Every temp dir lands under `ges_run`'s, so a death leaves none.
- Display: the scan's own `scan_diff` and `scan_vis`, so the digest and the exit warning read alike (S3).
- Baseline mode, section wiring, skill lines and the answered-entry check: C1's (reviewed there over three passes; its reds were all in the snapshot code this replaces), plus `ges_run`'s turning a death into NOT checked; dispatch 2 replaced the answer rule (section 6).

### 4. How the owner's answer accepts a baseline

Decided by the owner, Q-434 [2]; built as section 6 describes. (Dispatch 1's options table is in the branch history at ca3f3bce.)

## Plan

Dispatch 2: (1) tag mode in `cc-exit-scan.sh` (`_snap_add`, `_snap_once`, context per nested worktree walk and per embedded `.git` naming one, tags carried through the remote and name queues, C positions); (2) `GES_PERL` rewritten around the tags and the entry-order record; the global config and attributes passed as extra files after `tags` (since review pass 1); (3) the accept rule and `declined:`; (4) the two skill lines and the `dev-cycle.sh` header; (5) tests: tag mode equals launcher mode untagged, a repeated entry is a change, the accept rule, a second `.git` naming a worktree, remote names that are paths. Dispatch 1's plan follows.


1. `scripts/lib/git-exec-state.sh` (new, about 155 lines): load the scan, snapshot, filter and hash, section, baseline mode.
2. `scripts/dev-cycle.sh`: C1's `--git-exec-baseline` mode and section 7c.
3. `devcontainer-config/install.sh`: stage the two files into `claude-home/devcontainer-config/` (enforcement file: `Live-verified: no` trailer, pre-mortem below), with assertions in `test/cc-isolated-functions.bats`'s staging tests.
4. `GATE_CODE` += `^devcontainer-config/cc-(exit-scan|gitdir)\.sh$`, with its copies in `skills/dev-cycle/SKILL.md` (step 0.1's PATHS line and the release paste's check count, nine to eleven, which tests derive from PATHS; the merge-entry slug rule), the test literals and `build-loop.sh`'s header. These skill lines are mechanical copies of GATE_CODE, which acceptance criterion 4 requires and tests pin; no other skill text changes beyond the three 7c lines and the section list.
5. `test/scripts/git-exec-state.bats`: C1's cases, plus embedded repos, local-path remotes, a hook in a worktree's private dir, relative-hooksPath worktrees (R7) and the linked scripts dir.

## Pre-mortem: the scan's tag mode (host tool), by bypass family

1. **The launcher's scan changes behaviour**: tag mode is off unless the third argument is given; with it off `_snap_tag` stays `-`, so `_snap_once` keys every resource once, as the old seen-sets did. Tested: the 217 launcher and host-tool tests pass unchanged, and tag-mode records with the two fields stripped equal launcher-mode records.
2. **A plant hides in a worktree context**: a worktree's records are dropped only when its private dir is in git's layout; anything else there (a hooks dir, config.worktree, a link, a second `.git` naming it) keeps them all. Tested, the link since review pass 1.
3. **A resource main reaches is attributed to a worktree**: main wins in `_snap_once`, and a main walk after a worktree's walks it again; the remote queues carry the context of the URL that queued them. Tested with main's absolute hooksPath into a loop worktree through an include, and a bare remote there.
4. **Order hides a re-added entry**: the entry-order record compares each config file's entries in order (data-only keys left out). Tested.
5. **The context field is forged**: it is the scan's own value, written from paths it resolved; a session controls path names, and a non-plain path context is never dropped (S1: a hostile planted tree is out of scope otherwise).
6. **A renamed local in the scan** kills the snapshot under `set -u`, which prints NOT checked (tested); the lib no longer reads the scan's private names (review pass 1).
7. **An answer reader built on another file's text**: (dispatches 2 to 4) `GES_SEEN_OPT` renamed `function option(` in `OPTION_AWK`. Gone with section 8: the added-lines rule reads its own three words and shares no answer reader.

## Pre-mortem: the image change, by bypass family

1. **The files are missing from the image** (a staging path wrong, a partial build): `ges_load` refuses, and section 7c prints "NOT checked — devcontainer-config/cc-exit-scan.sh is missing beside scripts/" (tested on a copy of `scripts/` with no scan beside it); the skill makes NOT checked an agent work item.
2. **A writable copy is sourced instead**: the image copy arrives with `COPY claude-home/` and the RUN's `chown -R root:root /opt/claude-workflows` and 0555 cover it; the path is resolved physically, so `~/.claude/scripts` does not lead to `~/.claude/devcontainer-config` (tested).
3. **A later scan change alters the gate unreviewed, or not at all**: `GATE_CODE` now names both files, so such a change gets a `merge-gate-` entry and appears in step 0.1's image-lag diff; the staged copy is in the boundary manifest, so the next launch re-blesses and rebuilds rather than keep a stale copy (option B's flaw); a change to the scan also needs its `Host-tool-tested:` trailer.
4. **The host install picks the files up**: the staging is in `install_devcontainer` only; `install_claude_home` (the bare-host copy) still installs the seven `CLAUDE_HOME_SRC` entries.
5. **The scan changes**: a death prints NOT checked through `ges_run` (tested); the bats suite runs against the real scan, so a break shows before a merge.
6. **The snapshot runs something**: it reads config with `git config --no-includes` under `git_harden` (a file with `--file`) from `/`, and files with find, stat, readlink, cat and sha256sum; tested with a planted hook, fsmonitor and filter that write a marker (none written, while unhardened `git status` writes it).
7. **Out of scope (S1)**: a loop that edits the baseline file or forges an answered entry.

## Residuals

The window until the next iteration; a plant undone within one; `git -C` at a repository where no cycle runs; a bare common dir; the root-owned system config; config from the environment (`GIT_CONFIG_*`); a loop worktree's own relative-hooksPath hooks (its tracked files, seen in the main checkout once merged); a symlinked `modules/` or include target outside the checkout, followed by the scan only inside it (C1's R5 is otherwise covered by the scan's symlink walk); an entry marked ANSWERED by inference; value hashes are 64 unsalted bits, so a low-entropy password in a remote URL with the rest of the URL known could be guessed offline from a committed entry (tokens are safe); a removed `branch.*` entry counts as data, so a deleted `branch.<b>.pushremote` does not flag (every remote it could fall back to is recorded). A loop worktree's context reaching something outside its private dir and working tree keeps those records, which over-report rather than hide; a repo inside the checkout that only worktree contexts reach (a `../x.git` remote resolved from `.worktrees/<n>`) is recorded in their contexts, so it appears and goes with loop worktrees, each swing a change (security pass 1, finding 3). A bare repo at a relative remote path inside a loop worktree (`.worktrees/<n>/up.git`) is dropped with the worktree, as intended: only git run in that worktree pushes there (security pass 1, finding 2). The drop matches working-tree paths as recorded, unnormalised (`W/../x` counts as under W); the hooks and config of such a repo are recorded under its real path and still show. `GES_PERL`'s layout test and `scan_std_worktrees`' differ (the scan tags any dir under a `worktrees/` dir); nothing pins them together (architecture pass 1, finding 4). The accept rule's residuals are section 8's (the shape classes the dispatch-4 rule missed are listed there). An embedded repo's hooks under a relative `core.hooksPath` (or a relative `core.attributesFile`) in the container's global config are not recorded: the digest's hardened git reads no global file in each embedded repo, and the extra files resolve relative values against the main checkout only; setting such a value is itself a recorded change (final security pass, finding 2). Out of scope under S1 (an honest loop does not do these): a `.git` file in the checkout naming an outside linked worktree's private dir is dropped as that worktree's, and config values are compared with line breaks and tabs folded to `?` (final security pass, findings 3 and 4). A token in the path of a repo that exists at a made-local URL path is not hashed (only `@` segments are). Cost: a resource only worktree contexts reach is walked once per context (at most N+1 walks for N worktrees, and its bytes count N+1 times against the scan's 1 GiB hash cap, which fails closed); neither trigger exists on this checkout (performance pass 1). The scan walks the main checkout's whole working tree for embedded repos; the full digest took 4 to 14 s on this checkout (warm cache, five measurements; the snapshot alone took 42 s cold, once, unreproduced), once per iteration; about 85% of the walk is `external/`, and the scan has no time limit, so a hung mount stalls the digest rather than print NOT checked.

## For the dev cycle

- Once this merges, it takes effect at the next image release (scripts, the skill and the staged scan ship together). The first digest after it prints "no baseline" with a hash line: file the `you: fyi` entry and, once answered, run the baseline mode with its ID (the skill's step 0.4 lines).
- Record a decision-log row on landing: `devcontainer-config/cc-exit-scan.sh` and `cc-gitdir.sh` are now both host tools (row 71) and image gate code (GATE_CODE, the boundary manifest), so a change to either costs a `merge-gate-` entry, a rebuild and a host test. The scan's header now names the second consumer and the coupling (dispatch 2).
- Host steps, one `you: terminal` entry after the release (two commands, one paste each place):

  Inside the released container:

```
stat -c '%U:%G %a %n' /opt/claude-workflows/devcontainer-config/cc-exit-scan.sh /opt/claude-workflows/devcontainer-config/cc-gitdir.sh
```

  Expected: two lines, `root:root 555`. Anything else (missing, writable) means the staged copy did not land as reviewed. A missing copy makes section 7c say NOT checked; a writable one is not detected by the digest (it checks type and syntax, not owner or mode), so this step is the check for it.

  On the host (the scan's `Host-tool-tested:` check): launch `cc-isolated` on any repository with a linked worktree, exit the session without doing anything, and expect no `WARNING:` line from the exit scan (re-bless first if the launcher asks, since the scan changed). This shows launcher mode is unchanged on the host's git and bash.

## Review

Dispatch 4 rubric: `docs/reviews/code-review-rubric-2026-12-09-feat-git-exec-state-c2.md` (updated in place; dispatch 3's version is at a4824f33): the final confirming pass Q-448 [1] granted was not clean (A19: the accept rule still reads only listed objection shapes, and owner text in unlisted Markdown shapes lets the baseline through; A20: doc wording), so its cap decision is **escalate**, at the brief's last dispatch. Dispatch 3 (a4824f33): the granted final confirming pass (Q-437 [1]) was not clean (ambers A15 to A18: the entry reader skips or misreads objection shapes, a lowercase ID in an answers file, two doc lines), so its cap decision is **escalate**. Dispatch 2 rubric: `docs/reviews/code-review-rubric-2026-12-08-feat-git-exec-state-c2.md`. Dispatch 1's (`code-review-rubric-2026-12-07-...`) ended at the cap with **escalate**; its record follows, kept as history.

## Dispatch 1 iterations (3 completed)

1. Pass 1 (`--loop-pass`, k=1, a0585514): 0 red, 7 amber. Fixed in c0c5e0af: silent death, `@` in F paths, prefix hook drop, drop answers.
2. Final confirming pass 1 (k=3, c0c5e0af): not clean. Fixed in c311217d and 88bd68ab: `@` in other fields, global hooksPath shadowing, relative remotes in new worktrees, a depth regression.
3. Final confirming pass 2 (k=3, 88bd68ab): not clean. The fixes below are in the escalation commit and have had no review pass: `@` rule split on spaces (a regression of c311217d), hooksPath read through an include, missing-remote paths with tokens, `branch.*.remote` paths.

At dispatch 1's escalation the open ambers were A4/A12 (answer rule), A13 (entry order), A5 (decision row), A7 (unsalted hashes) and an unreviewed fix batch; dispatch 2 closes A4, A12 and A13 and reviewed that batch (its rubric).

## Dispatch 1 convergence diagnosis

Every round found a new edge in `GES_PERL`'s standard-worktree drop or secret hashing, because the wrapper re-derives from path shapes what the scan knew while walking (which worktree a record came from, which config set a value, a file's entry order); the red-free core (reads run nothing, fail closed, staging, gate paths) held from pass 1.

## Dispatch 1 recommended action (answered: Q-433 [1])

Pause for redesign of one piece: have the scan tag per-worktree records and emit a per-file order digest (a host-tool edit with its `Host-tool-tested:` trailer, beside the A5 decision row), then shrink `GES_PERL` to dropping by tag and hashing. Or ship with issues: every remaining item either over-reports or needs an unusual config (a password with a space, an include-set hooksPath beside a relative global one, a duplicated single-valued key).

## 8. The added-lines accept rule (brief 2026-12-09-git-exec-state-accept-rule, Q-451 [2])

Branch `feat/git-exec-state-accept-rule`, from the default branch; the C2 paths came over from 82c52102 in one commit (c0072034; the six paths main had changed since the branch point took the branch's own diff, applied cleanly). The owner answered Q-451 with [2], "keep open, redesign": A19 (rubric `docs/reviews/code-review-rubric-2026-12-09-feat-git-exec-state-c2.md`) showed that the dispatch-4 rule, a list of objection shapes over free prose, lets a `seen` entry through when the owner objects in a shape it does not list. Three reviewers said listing more shapes will not converge (failure patterns FP-033 and FP-197 are the same class: a denylist over text with no closed grammar).

### The rule

`ges_baseline ID` accepts only when all of these hold; anything else declines (`declined: ...`, naming the line) or, on a read fault, refuses (`refuse baseline: ...`):

1. `check_answer` finds the entry ANSWERED on main (its conflict rows 17 to 19 go on to the reading below), and the entry's header, the first unfenced line starting `**Needs:**` (the line `check_answer` reads), has `ANSWERED` as its last `**Status:** ` field, trimmed. This is read here too, because row 17 skips before `check_answer`'s open test (final pass 1, R1); a fenced or later Needs line is never read as the Status (iteration 4, R2).
2. At least one line was added to the entry since the commit that filed it, and every non-blank added line reads ok: after blanks, an optional `- ` and an optional `ID:` (any case), and without a trailing `(from docs/human-author/answers-...:N)` (the gate's close of a file answer, whose file line rule 3 reads), what is left is `seen`, `[1]` or `keep` (any case). `seen, but revert it` does not (the old rule's F2 / C29 gap), nor `1. **Answer:** [2]`, `#### Answer: [2]`, `**Reply:** [2]`, a bare `No, revert this.`, a table row, or `Q‑001: [2]` with a non-ASCII hyphen. Added means the multiset difference of the entry's lines now against the entry as filed, so reordering adds nothing and a duplicated or rewritten filed line is added. The header's last Status field is left out of its line on both sides, so marking the entry answered adds no line, while any other edit to the header (text beside the Status field included) is an added line. Fenced lines and the heading line count (the old rule skipped them).
3. Every answers-file line on main naming the ID (any case, each run of hyphens and non-ASCII bytes folded to one `-`, so a Unicode hyphen or a soft hyphen counts, and the hyphen optional, so `Q001` and `Q 001` count), and every line continuing one (up to a blank line or one starting with a question ID), reads ok. A bare `ID:` line reads nothing, so it declines.
4. The entry's unfenced hash lines (identical copies count once) carry the current hash (unchanged).

### Design: how to tell which lines were added after filing (divergent design; Path A)

Seeded with H2 (fail closed), H4 (key on something re-checkable: here git history, not a judgment), S1, S3 (reuse), S8 (small). Candidates:

| Option | What it takes | Verdict |
|---|---|---|
| A. The entry at the commit that filed it, from the default branch's history | `git log -G` lists the non-merge commits whose diff adds or removes a `### ID` heading line (any filing adds one); the newest one that holds the entry while none of its parents does is the filing; its text against today's. Any line added by any route (the cycle, the owner's own edit, an earlier commit than the status change) differs from the filed text | **chosen** |
| B. The `Opened:` line | a date names no lines; comparing commits by date re-derives A with a weaker key that an edit to the line itself moves | fails: cannot say which lines are new |
| C. A sentinel or body hash the cycle writes at filing | the cycle records answers under the Needs line, not below a marker, so a sentinel needs a new recording rule; a body hash tells that something changed, not what, so A's history read is still needed | dominated: a second mechanism (S3) for less |
| D. The entry at the parent of the commit that marked it ANSWERED | sees only the last edit: an objection committed before the status change is missed | fails the brief's "survives an edit by any other route" |

A has prior art in `build-loop.sh`'s `cleared()` (a file against its as-committed blob), as architecture's option C proposed. Newest filing, not oldest: an ID re-filed after a deletion, or moved between the questions files in two commits, counts from its latest filing; the cost is that a pre-filled answer in a re-filing adds nothing, which declines (rule 2 asks for an added line). A move in one commit (the archive step) is not a filing, because the parent holds the entry.

### Other choices, one line each

- Answers files (brief criterion 2): any line naming the ID, or continuing one, declines unless it reads ok: the brief's fail-closed reading. Lines that neither name the ID nor continue such a line are not read (an answers file holds many questions' answers).
- What reads ok: exact words after the two optional prefixes, no trailing text, so `seen.` declines; the cycle records answers as `Q-NNN: seen`, which reads ok.
- `LABEL_AWK` (dispatch 4's refactor of `ANSWER_AWK` in `scripts/lib/dev-cycle-read.sh`) is reverted: the new rule shares no answer reader, so main's `ANSWER_AWK` stays as it was. `GES_SEEN_OPT`, `GES_SEEN_AWK` and `ges_objection` are gone; `GES_FILE_AWK` keeps its name for the new answers-file program.
- Status line: normalised on both sides, so an entry filed already ANSWERED reports "no line added" rather than naming the Needs line.
- An odd questions file at the filing commit (a fence never closed, a CR inside a line, the entry's heading quoted in a fence) refuses, as main's does: the remedy is a new entry. A CRLF file is read, its line-end CRs dropped, as every reader drops them.

### Residuals

- An objection in an answers file that neither names the ID nor continues a line naming it (a note further down the file) is not read. The entry is where the cycle records answers.
- A filed line removed from the entry adds nothing, so a pure deletion does not decline.
- Lines added in the entry before the cycle files it (in the same commit) are part of the filed text: S1 (an honest cycle files the entry as the skill describes).
- An ID that differs only in its digits' script (full-width digits), or is written with a leading zero added or dropped, is not read in answers files (`check_answer` does not read them either). One without its hyphen (`Q451`, `Q 451`) is read (iteration 4, A18).
- The rule reads one entry and the answers files: text naming the ID elsewhere in the questions files (a note below the entry, a line in another entry) is not read (security final pass, F2). The owner never edits the questions files (the questions protocol: the cycle records answers there), so such text is the cycle's transcription, which the skill puts in the entry. Revisit if a cycle ever records an owner's answer outside its entry. In particular, an objection on another entry carrying the same hash line is not read. After a `declined:`, the skill's routes are to revert, or to file the explanation as a new entry the owner answers afresh; a cycle that files that entry over an objection that asked for a revert would let `seen` on it accept (security pass 1, F2; an honest-slip route, traced, not run). Revisit if a 7c baseline is ever written while an earlier entry for the same hash holds an objection.
- `[1]` accepts whatever option 1 says: 7c entries are `you: fyi` with no options table, so `[1]` means acknowledgement (the owner's own word list, Q-434 [2]). Revisit if a 7c entry is ever filed with options (security pass 1, F3).
- An answers file's `seen` reads `unrecognized` to `--check-answer`, so the cycle leaves the entry open and no baseline follows. The skill's 7c line has the cycle close a file answer only when its line reads exactly `Q-NNN: [1]` or `Q-NNN: keep` (what this rule accepts), and name any other (`Q-NNN: 1`, `keep, fine`, `seen`) in its final message; the entry tells the owner to answer `seen` in session, `[1]` or `keep` in a file (api-consistency pass 1 F1, final passes F2 and F1, F3; A16, A17).

Rider (brief criterion 9): added, two lines in step 9 of `skills/dev-cycle/SKILL.md`.

### Size

697 code lines against main at 3797b4fa (`git diff --numstat refs/heads/main -- . ':!docs'`), under the ~800 limit; 699 at 82c52102. Later sizes and the review record (four iterations): `docs/working/research-2026-12-09-git-exec-state-accept-rule.md`.
