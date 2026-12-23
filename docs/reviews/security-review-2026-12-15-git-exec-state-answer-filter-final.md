# Security Review — feat/git-exec-state-answer-filter (final confirming pass)

**Scope:** `git diff refs/heads/main...HEAD -- . ':!docs/reviews'` (14 files), plus the enclosing functions of `scripts/lib/dev-cycle-read.sh` (`check_answer`, `answer_word`, `git_harden`) and `devcontainer-config/cc-exit-scan.sh` (`git_exec_snapshot`, `_snap_host_config`, `_snap_entry_hooks`, `git_exit_scan`)
**Date:** 2026-12-15
**Commit:** dffa3867
**Based on:** the merged Stage-1 fact-check of this pass (`code-fact-check-report-2026-12-15-feat-git-exec-state-answer-filter-r1.md`, `-r2.md`, `-r3.md`), via the shared critic context; threat model H1 and S1 from the default branch's `docs/constraints.md` (as pasted in the brief)

## Trust Boundary Map

```
B1 (new): [S1 Q-NNN argument]                         → [dev-cycle.sh arg regex; check_answer's ID regex]   → [the accept decision]
B2 (new): [S2 questions/answers files on main's commit] → [check_answer output, compared whole; heading regex] → [baseline write (ges_baseline, mv into the common git dir)]
B3 (new): [S3 checkout git state, S4 container global config] → [git_exec_snapshot tag mode: reads, no exec, fail closed] → [raw records]
B4 (new): [raw records]                               → [GES_PERL: worktree drop, value/path hashing]         → [digest text → cycle record and 7c entry, committed (pushable to origin)]
B5 (new): [S5 baseline file]                          → [regular-file + header check, ges_split]            → [unchanged / changed verdict]
B6 (new): [S7 lib and scan code]                      → [physical-path resolve, regular file, bash -n]      → [code sourced into the digest]
B7 (moved): [S3 session-written checkout]             → [git_exec_snapshot untagged (launcher exit scan)]   → [host-side exit warning]
```

```
S1: --git-exec-baseline argument            — request-time (the cycle agent types it) — UNTRUSTED for all sinks; only ^Q-[0-9]+$ passes (dev-cycle.sh:147-148, check_answer :1422)
S2: questions/answers files on main         — runtime-mutable (owner and same-uid agents write and merge them) — UNTRUSTED for exec/path sinks;
                                               authoritative for the accept decision only through check_answer's reading
S3: main checkout's .git, config, hooks, attributes, working-tree .git entries — runtime-mutable, agent-writable — UNTRUSTED for exec sinks
                                               (H1: input, never logic); data for the snapshot
S4: $HOME/.gitconfig, $XDG_CONFIG_HOME/git/{config,attributes} — runtime-mutable, agent-writable — UNTRUSTED for exec; data for the snapshot
S5: cw-git-exec-state baseline in the common git dir — runtime-mutable, agent-writable — UNTRUSTED as format; trusted only as "what was accepted"
                                               (any same-uid process can rewrite it: honest-slip detection, not a lock, per S1)
S6: docs/working/cycles/cycle-*.md          — runtime-mutable — used only to decide "first run vs missing baseline"
S7: lib/git-exec-state.sh, cc-exit-scan.sh, cc-gitdir.sh — deploy-time from the root-owned image payload (/opt/claude-workflows, reached by physical path);
                                               in a repo-local run, the checkout's own copy (H1's Q-149 [2] interim exception)
S8: GES_PERL, GES_DATA, GES_ALLOW, GES_DEFAULTS — code-constant — trusted
S9: process environment (HOME, XDG_CONFIG_HOME, PATH, PERL5*, TMPDIR) — session — same-uid session's own; a hostile setting is out of scope (constraints S1)
```

What enters from outside: the cycle agent's Q-NNN argument, text in the questions and answers files on main, and everything an agent session can write in the checkout and its own global git config. The diff's central assumption is that the baseline write is authorised only by `check_answer` printing exactly `keep ID` for an entry whose heading pins the current hash, and that every read of S3/S4 executes nothing. Both held under execution (below). The one boundary where trust is weaker than the design assumes is B4: the hashed records leave the machine whenever the repo is pushed.

## Findings

#### Unsalted 64-bit value hashes in committed 7c entries, in a repo that has a GitHub remote

**Severity:** Medium
**Location:** `scripts/lib/git-exec-state.sh:33`, `scripts/lib/git-exec-state.sh:51`, `skills/dev-cycle/SKILL.md:446`
**Boundary:** B4
**Move:** #1 (trust per sink: S3/S4 values toward a publication sink), #9 (cryptographic choice), #6 (follow the secrets)
**Confidence:** Low (needs a low-entropy secret in a config value, for example a proxy or remote URL password with the rest of the URL known, and a pushed repo an outsider can read; the repo's visibility could not be checked from this sandbox)
**Evidence:**
```
my ($data) = @ARGV; sub h16 { substr(sha256_hex($_[0]), 0, 16) } sub hn { "#" . h16($_[0]) }
      $f->[2] = "$k " . hn($v); }
None: file one `you: judgment` entry under that heading (Q-NNN the new ID), quoting the records and the hash line, with two options: `[1] accept` (this state becomes the baseline) and `[2] not accepted` (the cycle finds what made the change, then reverts it or reports why it stands).
```
(`:33` and `:51` are lines inside the single-quoted `GES_PERL` string, `:32-58`, all read. The SKILL.md line is an excerpt of line 446, which goes on to the entry body's `git config --show-origin` note.)
**Legibility-target:** for-author

Each config value becomes the first 16 hex digits of a plain SHA-256 of the value, and the skill tells the cycle to quote those records in a `you: judgment` entry that is committed to `docs/working/questions.md`. A value such as `https://user:pw@proxy.example/` or `http.proxyAuthMethod`-style credentials gets a hash that is a dictionary oracle: anyone who reads the committed entry and can guess the URL shape tries candidate passwords offline with no salt and no work factor. The deferral of this item (rubric C5, override-log row of 2026-12-15) rests on "the repo is not pushed", with a revisit trigger "before the repo or its questions files are published". This checkout has `origin https://github.com/magfrump/claude-workflows.git` and a remote-tracking `refs/remotes/origin/main` at bd89ce42 (2026-12-10), so main has reached GitHub at least once, and any 7c entry on main reaches it at the next push. Whether that counts as "published" depends on the repository's visibility, which only the owner can say. The floor rule puts a named mechanism with a reachable path at Medium; the low likelihood sits in Confidence. Tokens (high entropy) stay safe, as the research doc says.

**Recommendation:** Check whether the deferral's premise still holds. If the GitHub repo is readable by anyone but the owner, or will be pushed again, salt the hash with a per-repo key kept beside the baseline in the common git dir (never committed), or keep the hashed values out of the committed entry and quote keys and paths only. Otherwise, reword the override-log row's rationale from "not pushed" to the remote's real state, so the revisit trigger is checkable.
**Verified by:** reading (`GES_PERL` whole, `ges_snapshot`, SKILL.md 446-448) and execution: `git remote -v`, `git for-each-ref refs/remotes` in the worktree; probe 1 (below) shows `+ core.pager #f44725d670589826`-style records, the text the skill tells the cycle to quote.

#### The skill's 7c file-close omits step 7's stay-open rule; the code refuses afterwards, but the questions file gets a close that contradicts the owner's own answer line

**Severity:** Informational
**Location:** `skills/dev-cycle/SKILL.md:447`
**Boundary:** B2
**Move:** #3 (error path), #5 (invert: what the close instruction does not cover)
**Confidence:** High
**Evidence:**
```
Only when it holds the option alone, reading `keep` or `drop`, close the entry in WT as step 7 writes a file close (`Status` to ANSWERED and the `Q-NNN: [N] (from PATH:LINE)` line;
```
(excerpt of line 447, which goes on to "a 7c entry needs no `Applied:` line), under the same image guard, and land it with `--file-answered`")
**Legibility-target:** for-author

This is fact-check caveat r2 ("The skill's 7c close does not repeat step 7's rule that an entry already holding its own answer line stays open"). Executed in probe 2: an OPEN 7c entry holding the owner's own `Q-001: [2]` (or `Q-001: seen`, or prose) plus an answers-file line `Q-001: [1]` makes `--check-answer` print `keep Q-001 from docs/human-author/answers-2026-12-10.txt:1`, which is exactly the shape the 7c text tells the cycle to close on. After the cycle closes it as instructed, `--check-answer` prints `skip Q-001: its entry in docs/working/questions.md reads drop but docs/human-author/answers-2026-12-10.txt:1 reads keep`, and `--git-exec-baseline` prints `refuse baseline: …`. No baseline is written, so the security property holds. The cost is a committed ANSWERED entry whose recorded close contradicts the owner's in-entry `[2]`, plus one more iteration, until the refusal is handled.
**Recommendation:** In line 447, add "unless the entry already holds an answer line of its own (step 7: it stays open)", or point to step 7's rule by name.
**Verified by:** execution (probe 2, four cases; the fourth, with no in-entry line, writes the baseline as designed).

## Untested bypass candidates

Guardrails in the diff and the candidates I enumerated (move #11). The ones I tested or traced are listed with their result, then the ones left untested.

**Accept filter (`ges_baseline` :133-147, `case` on `check_answer`'s whole output)**
- Tested: `keep Q-001 from PATH:LINE` (an open entry a file answers) refuses (probe 2; test 6 corpus). A multi-line output: no `case` arm matches `keep $1` exactly, so it falls to `*`, where `answer_word` returns the text unchanged and the "no known shape" refusal follows (traced, :140-146). A `skip` with embedded newlines is flattened before printing (traced, :139).
- Untested: an ID with leading zeros against an entry written without them (`Q-0001` against `### Q-001 · …`). It would need `ANSWER_AWK`'s ID match to treat them as equal; the heading regex then requires `Q-0001 · `, which I expect refuses. Not run.

**Heading pin (`:148`)**
- Tested: test 8's six non-matching headings (a 15-digit prefix, a 64-digit hash, a trailing note, a capitalised slug, a merge slug, `x`) all refuse. The pattern is fully anchored and its literal part is quoted, so regex metacharacters in `$1` cannot reach it (traced). A trailing CR is dropped by `check_answer` before it sets `ANSWER_HEADING` (contract comment).
- Untested: a heading with a non-breaking space or a lookalike for ` · `. This should refuse, being a byte comparison, and it fails safe. Not run.

**Argument check (`dev-cycle.sh:147-148`)**
- Tested: `'Q-001 x'` exits 1 (test 8). Bash ERE `$` does not match before an embedded newline (traced).
- Untested: none beyond these.

**Worktree drop rule (`GES_PERL` :39-47)**
- Traced: (1) a context path outside `[A-Za-z0-9._/-]` is never dropped (over-reports); (2) more than one `.git` file naming P blocks the drop; (3) main-context records are never dropped, because `_snap_once` re-walks in context `-` anything a worktree context walked first, and the drop keys on the context field; (4) `W/../x` paths count as under W (a documented residual: only a push from W reaches such a repo).
- Out of scope (constraints S1): a `.git` file in the checkout naming an outside worktree's private dir (documented residual, a planted layout).
- Untested: a symlinked `worktrees/` component in the common dir (the context string is the physical path from `pwd -P`, while the `.git` file's target may be logical). Expected to over-report, not hide. Not run.

**Value and path hashing (`GES_PERL` :50-58; `GES_WHY` sed :66)**
- Tested: test 4 (userinfo, tokens in made-local remote paths, URL key names). Probe 1 shows plain subsections and hashed values.
- Traced: fact-check caveat r3 (a config-key subsection made only of `[A-Za-z0-9._/-]` is printed in clear). Every section where git matches a URL in the subsection (`http.<url>`, `credential.<url>`, `url.<base>`) needs a scheme, so a subsection that carries a token carries `:` and is hashed. What prints in clear is a user-chosen remote or branch name, or a URL-less subsection that git ignores. I make it no finding.
- Untested: a NOT-checked reason whose git stderr quotes a config value. I believe `git config --list` errors name only the file and line. Not run.

**Source checks (`ges_ok`, `ges_load`, `GES_SCAN` physical path)**
- Tested: test 10 (a scan beside a link to `scripts/` is never sourced; a missing or partial image says NOT checked; a scan dying under `set -u` says NOT checked).
- Out of scope (constraints S1): repointing `~/.claude/scripts`, a link in the session-writable `~/.claude` (a deliberately hostile session; it affects all of `dev-cycle.sh`, not only this diff).

## Endorsement Claims

- **Claim:** On a repo holding 18 planted program settings (core.pager, core.sshCommand, core.editor, sequence.editor, gpg.program, diff.external, core.askPass, credential.helper, pager.config, pager.rev-parse, uploadpack.packObjectsHook, core.fsmonitor, a textconv, a filter process, a `!` alias, six hooks, a worktree-config pager, and a global config and include with a pager, fsmonitor and sshCommand), neither section 7c nor `--git-exec-baseline` ran any of them.
  **Location:** `scripts/lib/git-exec-state.sh:60-70,130-161`; `scripts/dev-cycle.sh:236-241,810-815`
  **Evidence:** executed
  **Verified:** probe 1: digest, then the mode (it wrote the baseline), then the digest again ("unchanged"), with the marker file absent afterwards. The plants did run for the probe's own unhardened `git commit` (a filter error on stderr), which shows they were live.
  **Not verified:** the image-installed path (`/opt/claude-workflows`), where `cc-exit-scan.sh` is not yet staged; a hooks dir reached only through an embedded repo's relative `core.hooksPath` in global config (a documented residual).
  **route: code-fact-check**

- **Claim:** The untagged snapshot (the launcher's exit-scan path) produces records identical to the default branch's on a repo with an inside and an outside linked worktree, an embedded repo with a relative hooksPath, a relative hooksPath whose hooks exist only in a loop worktree, relative remotes, an insteadOf rule and a bare repo under `.worktrees/`.
  **Location:** `devcontainer-config/cc-exit-scan.sh:999-1092`
  **Evidence:** executed
  **Verified:** probe 3: `main:devcontainer-config/cc-exit-scan.sh` and HEAD's, sourced in turn and run untagged; 54 lines each, byte-identical, rc 0 for both.
  **Not verified:** the fault path's first-named reason when two reads fail, and the oversized embedded `.git` message ("too large to read" against "too large to hash", fact-check r1/r3). Both still return 1, so `git_exit_scan` returns 2 with its "treat the checkout as untrusted" warning (read, `:1341-1356`). I make the reworded message no security finding, because the exit scan's verdict and exit code do not change.
  **route: code-fact-check**

- **Claim:** Across the test corpus (116 cases) and probe 2's four close-path cases, `--git-exec-baseline` wrote the baseline only when `--check-answer` on the same commit printed `keep Q-001`.
  **Location:** `scripts/lib/git-exec-state.sh:130-157`
  **Evidence:** executed
  **Verified:** `timeout 600 bats test/scripts/git-exec-state.bats`: 12/12 ok (test 6 is the differential corpus); probe 2.
  **Not verified:** a separate `--check-answer` process run after main moves (the fact-check's scope caveat: the property holds within one process).
  **route: code-fact-check**

- **Claim:** The baseline write replaces the baseline path itself, not a symlink's target, and refuses when the path is a directory.
  **Location:** `scripts/lib/git-exec-state.sh:154-155`
  **Evidence:** read-static
  **Verified:** read `mktemp -- "$b.XXXXXX"` followed by `mv -f -- "$t" "$b"` (rename(2) over a link replaces the link), and the `[[ ! -d "$b" ]]` guard; the reader side (`:97`) requires a regular non-link file.
  **Not verified:** the mode's behaviour when the common git dir itself is a symlink (the path comes from `git rev-parse --path-format=absolute --git-common-dir`).

- **Claim:** The diff adds `cc-exit-scan.sh` and `cc-gitdir.sh` to GATE_CODE and to the release paste's checked paths, so later changes to the launcher's scan can no longer self-merge without a review entry.
  **Location:** `scripts/lib/dev-cycle-read.sh:1064`; `skills/dev-cycle/SKILL.md:301,321`
  **Evidence:** read-static (plus test 9, executed, which ties `ges_load`, `install.sh` staging and GATE_CODE together)
  **Verified:** the regex text and the 11-check paste.
  **Not verified:** the floor's path matching on a merge that renames one of the two files.

## Primitive sweep

Primitive: code loading / process exec (`source`, `perl -e`, `bash -n`, external commands on agent-written paths)
| Call site | Source | Guard | Disposition |
|---|---|---|---|
| `scripts/dev-cycle.sh:237` `source "$GES_LIB"` | S7 | regular file, not a link, `bash -n` | cleared: image payload by `SCRIPT_DIR`; the `~/.claude/scripts` link is out of scope (S1) |
| `scripts/lib/git-exec-state.sh:20` `source "$GES_SCAN"` | S7 | physical path (`cd -P`), regular non-link file, `bash -n` (test 10) | cleared |
| `scripts/lib/git-exec-state.sh:67` `perl -e "$GES_PERL" "$GES_DATA"` | S8 code; S3/S4 on stdin only | constants; records are data | cleared |
| `scripts/lib/git-exec-state.sh:70` `awk -v re="$GES_ALLOW"` / `:74` | S8 | constant | cleared (gawk turns `\.` into `.` in `-v`; that only loosens a match on data-only key names, and the key must still end in one of the three names) |
| `scripts/lib/git-exec-state.sh:70` `git rev-parse --git-common-dir` | S3 (repo config) | `git_harden` env (hooksPath, fsmonitor and attributesFile nulled; no global or system config) | cleared: probe 1 (`pager.rev-parse` planted, did not run) |
| `devcontainer-config/cc-exit-scan.sh:514,639` `git config --file/--list` from `/` | S3/S4 paths | `cd /`, `--no-includes`, `--no-pager` | cleared: probe 1 |
| `check_answer` `awk -v id="$a"` (`dev-cycle-read.sh:1432`) | S1 | `^Q-[0-9]+$` at `:1422` and at `dev-cycle.sh:148` | cleared |

Primitive: file write / path construction
| Call site | Source | Guard | Disposition |
|---|---|---|---|
| `git-exec-state.sh:154-155` mktemp + `mv -f` to `$b` | S3 (common dir from git) | not a directory; `--` on paths | cleared (Endorsement 4) |
| `git-exec-state.sh:65-68` `$1.raw/.why/.kept` | ges_run's mktemp dir | `TMPDIR` set to it; `rm -rf` at `:160` | cleared |
| `git-exec-state.sh:73-77` awk `print > (d "/" …)` | constant names under the temp dir | — | cleared |
| `install.sh:511-512` mkdir + `extract_commit` into the stage | staged commit (host) | `mkdir` fails on an existing path | cleared |

## Fact-check caveats in this domain

- r3 GES_PERL clear subsection: traced, no finding (see Untested bypass candidates, hashing).
- r1/r3 changed untagged message for an oversized embedded `.git`: no security weakening; exit 2 and the warning are unchanged (Endorsement 2).
- r2 the skill's 7c close omits the stay-open rule: Informational finding 2, executed.
- r3 answers-file line picking no option after a recorded `[1]` still writes (A14): an acknowledged residual. It needs the owner to write `[1]` first, so under S1 it is an owner-intent gap, not a breach. No new finding.
- r1 "reads run nothing" test plants no sshCommand or pager: closed by probe 1 (Endorsement 1).
- Accept property checked in one process: no TOCTOU exposure in the write itself. `ges_baseline` writes the snapshot it hashed (`$2/now`), so a state change between check and write is caught as "changed again" or lands as the accepted snapshot itself.

## Summary Table

| # | Finding | Severity | Boundary | Location | Confidence |
|---|---------|----------|----------|----------|------------|
| 1 | Unsalted 64-bit value hashes in committed 7c entries; the repo has a GitHub remote, which contradicts the deferral's "not pushed" premise | Medium | B4 | `scripts/lib/git-exec-state.sh:33,51`; `skills/dev-cycle/SKILL.md:446` | Low |
| 2 | 7c file-close text omits step 7's stay-open rule (code refuses; record contradicts owner) | Informational | B2 | `skills/dev-cycle/SKILL.md:447` | High |

## Overall Assessment

The security core of the change holds under execution. The baseline's only write is gated on `check_answer`'s whole output plus a fully anchored heading pin. It writes the exact snapshot it hashed, and on every probed path it fails closed. The reads executed none of the 18 planted program settings, the launcher's untagged scan output is byte-identical to the default branch's, and the scan is sourced by physical path from the image payload (H1). Adding the scan to GATE_CODE and to the release paste tightens the gate. The one item I would want actioned before handoff is not new code but a stale premise: the unsalted value hashes were deferred because "the repo is not pushed", while this checkout has a GitHub `origin` whose `main` was last seen at 2026-12-10. The owner should confirm the repo's visibility, then add a per-repo salt or keep values out of the committed entry, or restate the deferral against the real remote. The skill-text gap (finding 2) is fixable in one line and fails safe in code. No findings within the code paths read beyond these; the endorsement claims are pending execution verification by code-fact-check, so this is not an all-clear.

Executed for this review: `timeout 600 bats test/scripts/git-exec-state.bats` (12/12 ok); probe 1 (planted program settings, digest + mode + digest); probe 2 (stay-open close, four cases); probe 3 (untagged snapshot, main vs HEAD); `git remote -v`, `git for-each-ref refs/remotes`. The probes are scripts under `/tmp/claude-1000/s/622962105688/scratchpad/2026-12-15-git-exec-state-answer-filter/p3/sec/`, all run under `timeout`, and none is still running.

## Goal-Alignment Note
- Success criterion (restated verbatim): A markdown report saved to /workspace/.worktrees/wt-2026-12-15-git-exec-state-answer-filter/docs/reviews/security-review-2026-12-15-git-exec-state-answer-filter-final.md, structured per the security-reviewer skill.
- Answered: yes
- Out of scope: hostile-session mechanisms (a repointed `~/.claude/scripts` link, a `.git` file naming an outside worktree, planted PERL5*/PATH), per constraints S1; review-record wording (the fact-check's Incorrect and Stale items), which is not security.
- Escalate: finding 1's premise — does the GitHub `origin` (main pushed as of 2026-12-10) make the repo "published" for the C5 revisit trigger? That is the owner's call on visibility.
- Questions I would have asked: is magfrump/claude-workflows public, and does the owner still push main to it?
- Decisions I made: rated finding 1 Medium under the floor rule (a named mechanism with a reachable path through an existing remote), with Low confidence for the environmental conditions; treated fact-check caveat r3 (clear subsections) as no finding after tracing git's URL-matched sections.
