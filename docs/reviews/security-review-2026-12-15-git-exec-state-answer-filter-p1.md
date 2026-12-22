Commit: c74f03ff

# Security Review — feat/git-exec-state-answer-filter (pass 1)

**Scope:** `git diff refs/heads/main...HEAD -- . ':!docs/reviews'` (14 files), with enclosing functions in `scripts/lib/dev-cycle-read.sh` (`check_answer`, `answer_word`, `git_harden`), `scripts/build-loop.sh` (`approval()`), `devcontainer-config/cc-exit-scan.sh`, `devcontainer-config/install.sh`
**Date:** 2026-12-15
**Based on:** `docs/reviews/code-fact-check-report.md` (54 claims); threat model H1, H2, S1 from `docs/constraints.md` on main, as pasted in the brief

## Trust Boundary Map

```
B1: [owner answer text: questions/answers files on main] → [check_answer → ges_baseline: printed line == "keep ID", ANSWER_HEADING regex, hash-prefix pin] → [baseline write: <common git dir>/cw-git-exec-state]
B2: [checkout's git exec state: config, hooks, attributes, worktree dirs, ~/.gitconfig (agent-writable)] → [git_exec_snapshot tag mode + GES_PERL hashing/drop + scan_vis] → [digest section 7c → cycle agent → owner's entry]
B3: [baseline file in common git dir (agent-writable)] → [ges_section: header check, ges_split, cmp] → ["unchanged" / "changed" / NOT checked verdict]
B4 (new): [committed repo at STAGED_COMMIT] → [install.sh extract_commit into claude-home/devcontainer-config] → [root-owned /opt/claude-workflows/devcontainer-config (image)]
B5 (new): [path beside the lib (GES_SCAN, cd -P)] → [ges_load: regular file, not a link, bash -n] → [source into dev-cycle.sh's shell (code)]
```

| Label | Source | Mutability | Trust per sink class |
|---|---|---|---|
| S1 | Owner's answer lines (questions.md, archive, `docs/human-author/answers-*` on main's commit) | runtime-mutable | Trusted as the accept authority only through `check_answer`'s grammar; UNTRUSTED for any sink beyond it (the cycle transcribes in-session answers, so the text is one hop from the owner) |
| S2 | Checkout's git config/hooks/attributes/worktree private dirs | runtime-mutable (any same-uid session) | UNTRUSTED for exec/source sinks; data for hash/listing sinks |
| S3 | Container global config (`~/.gitconfig`, XDG config/attributes) | runtime-mutable | as S2 |
| S4 | Baseline file `cw-git-exec-state` | runtime-mutable | UNTRUSTED as integrity input (a loop can write it); data for comparison |
| S5 | `git-exec-state.sh`, `cc-exit-scan.sh`, `cc-gitdir.sh` as run | deploy-time from the image (root-owned); the change's own copy under the health check (Q-149 [2] interim) | trusted for source/exec only from the image |
| S6 | Cycle records `docs/working/cycles/cycle-*.md` (ges_recorded) | runtime-mutable | trusted for availability only (first-run vs changed) |
| S7 | `ANSWER_HEADING` (entry heading on main) | runtime-mutable | UNTRUSTED; matched against an anchored regex |
| S8 | CLI arg `Q-NNN` | request-time | validated `^Q-[0-9]+$` (`scripts/dev-cycle.sh:396`) |
| S9 | Environment (`HOME`, `XDG_CONFIG_HOME`, `TMPDIR`) | session | trusted for path selection only |

The diff adds one write (B1) whose authority is the owner's answer as `check_answer` reads it, and one read (B2/B3) whose inputs are entirely agent-writable. The design treats S2–S4 as data (hashed, compared, listed through `scan_vis`), never as code; code comes from S5. The accept decision delegates all text interpretation to `check_answer`, so whatever `check_answer` reads as keep, including text beside the accept word, is what writes.

## Findings

#### 1. An owner's objection beside, or after, an accept word writes the baseline; the skill dropped the narrowing that kept file answers exact

**Severity:** Medium
**Location:** `skills/dev-cycle/SKILL.md:447`; `scripts/lib/git-exec-state.sh:127-129`; `scripts/lib/dev-cycle-read.sh:1365,1396`; stale text at `docs/working/research-2026-12-07-git-exec-state-c2.md:211`
**Boundary:** B1
**Move:** 11 (bypasses for the accept guardrail), 5 (invert the access model)
**Confidence:** High for the mechanism (executed); Medium for the severity
**Legibility-target:** for-author

**Evidence:**
- `skills/dev-cycle/SKILL.md:447`: "When `--check-answer` reads the open entry from an answers file (`keep Q-NNN from PATH:LINE`), close it as step 7 closes a file answer (under the same image guard) and land it with `--file-answered`; the baseline mode refuses an open entry, so it runs at the next iteration."
- `scripts/lib/git-exec-state.sh:127-129`: `check_answer "$1" > "$2/answer"; out="$(< "$2/answer")"` / `case "$out" in` / `"keep $1") ;;`
- `scripts/lib/dev-cycle-read.sh:1365`: `# 22 | otherwise: H with every file line agreeing, or R1 unrecognized against a recorded H | H ID | t1 t2 t3 t4 t7`
- `docs/working/research-2026-12-07-git-exec-state-c2.md:211`: "The skill's 7c line has the cycle close a file answer only when its line reads exactly `Q-NNN: [1]` or `Q-NNN: keep` (what this rule accepts), and name any other (`Q-NNN: 1`, `keep, fine`, `seen`) in its final message"

Executed (probe over the branch's own helpers, scratch `p2.bats`):
- Entry OPEN; answers file `Q-001: [1], but revert the hooksPath change first` → `--check-answer`: `keep Q-001 from docs/human-author/answers-x.txt:1`; baseline mode: `refuse baseline: ... the cycle closes the entry first`. After the step-7 close (`Q-001: [1] (from docs/human-author/answers-x.txt:1)`, Status ANSWERED): `--check-answer`: `keep Q-001`; baseline mode: `baseline written: 58d12f77…`.
- Entry ANSWERED `[1]`, then an answers file `Q-001: no wait, revert it instead` → `keep Q-001`; `baseline written: f9fad3bc…` (row 22: a prose line cannot change a recorded option).

The previous branch's skill text (a51fee8b, the carried-over version) closed a 7c file answer only when the line read exactly `Q-NNN: [1]` or `Q-NNN: keep` "and nothing more"; that condition was the cycle-level narrowing behind the section 8 residual. Commit f9b1bac7's rewrite replaced it with "close it as step 7 closes a file answer", and step 7 closes on the option rule's leading token (`skills/dev-cycle/SKILL.md:1006-1011`). So a 7c state the owner asked to revert becomes the baseline, after which section 7c prints "unchanged" for the hook or command the owner objected to: the detection signal for exactly that change is silenced until it changes again. The honest-slip path needs no hostile actor: the owner writes a qualified accept, and the cycle closes and runs the baseline as the skill says. The rule still satisfies the brief's property (it never widens `check_answer`), and section 9 records "text beside the accept word" as a residual, but the record does not mention that the skill-level narrowing which bounded it for file answers was removed, and section 8's bullet still says it is there.

**Recommendation:** Restore the narrowing in the skill, where it costs no second reader in the lib: for a 7c entry, close a file answer, and record an in-session answer, only when the owner's line is exactly `Q-NNN: [1]` or `Q-NNN: keep` (after an optional `- `); any other text stays open and is named in the final message. Alternatively, file 7c entries as `you: judgment` with `[1] accept` / `[2] revert` rows, so an objection has an option word `check_answer` honours (rows 17–19 then refuse a later `[2]`). Either way, correct the stale bullet at research-2026-12-07 `:211` and state in section 9 which narrowing, if any, remains.

#### 2. The owner accepts an opaque, possibly truncated listing

**Severity:** Informational
**Location:** `scripts/lib/git-exec-state.sh:79,94,104-105`
**Boundary:** B2
**Move:** 1 (trust boundaries: what the authority actually sees)
**Confidence:** Medium
**Legibility-target:** for-author

**Evidence:**
- `scripts/lib/git-exec-state.sh:79`: `ges_list() { awk -v max=50 'NR <= max { print } END { if (NR > max) print "… " NR - max " more" }'; }  # a cut list says so`
- `scripts/lib/git-exec-state.sh:104`: `e=1; echo "changed: what git reads to decide what to run differs from the baseline (+ new, - removed, ~ changed; values hashed):"`

Every config value is shown only as a 16-hex hash, and the list is cut at 50 lines, while the hash pin accepts the whole state. For a flagged key (`~ core.sshcommand #…  <- can run a program`) the owner cannot see from the entry what will run; an informed accept needs a host-side look the entry does not prompt. Hashing exists to keep tokens out of the digest, which is a sound reason; this is a hardening note, not a bypass.

**Recommendation:** In the fyi entry body, tell the owner how to see a flagged key's value locally (for example `git config --file <file> --get-all <key>` on the host, read only), or show values in clear for keys the scan's label list marks as running a program when they hold no `@`, `:` or `//`.

#### 3. Unsalted 64-bit value hashes are a dictionary oracle for low-entropy config secrets

**Severity:** Low
**Location:** `scripts/lib/git-exec-state.sh:33,51,57`
**Boundary:** B2
**Move:** 6 (follow the secrets), 9
**Confidence:** Medium
**Legibility-target:** for-author

**Evidence:**
- `scripts/lib/git-exec-state.sh:33`: `my ($data) = @ARGV; sub h16 { substr(sha256_hex($_[0]), 0, 16) } sub hn { "#" . h16($_[0]) }`
- `scripts/lib/git-exec-state.sh:51`: `$f->[2] = "$k " . hn($v); }`

Each value (for example `http.proxy = http://user:pass@proxy:3128`) becomes `#` plus the first 16 hex digits of an unsalted SHA-256; the skill quotes these records into a questions entry that is committed. Anyone holding the committed file can test guesses for a low-entropy value offline. Below the floor because the plaintext lives on the same host as the committed file and the project does not push (a reader of one can read the other); it becomes Medium if the repository or its questions files are ever published.

**Recommendation:** Key `h16` with a random per-repository salt kept beside the baseline in the common git dir (created on the first run, in the baseline header), or keep values out of the committed entry and quote only key names and the hash line.

#### 4. The comment claims parity with `approval()`; the rule is narrower (coverage note)

**Severity:** Informational
**Location:** `scripts/lib/git-exec-state.sh:115-117`
**Boundary:** B1
**Move:** 2
**Confidence:** High
**Legibility-target:** for-orchestrator-synthesis

**Evidence:**
- `scripts/lib/git-exec-state.sh:116`: `# build-loop.sh's approval(): check_answer's printed line compared whole, and the entry's heading (ANSWER_HEADING) pinning`

Fact-check claim 33 (Incorrect) holds: `approval()` runs `answer_word` first and accepts `keep ID from PATH:LINE`; `ges_baseline` refuses it (`:134-137`). The difference is in the safe direction, so it is not a security defect. The escalation for the naming question belongs to api-consistency-reviewer; from the security side, keep the narrower rule and fix the comment ("approval()'s pattern without its answers-file acceptance").

#### 5. The baseline's integrity rests on convention (out of scope)

**Severity:** Informational
**Location:** `scripts/lib/git-exec-state.sh:145-146`
**Boundary:** B3
**Move:** 5
**Confidence:** High
**Legibility-target:** for-orchestrator-synthesis

**Evidence:**
- `scripts/lib/git-exec-state.sh:146`: `{ echo "$GES_HDR"; cat -- "$2/now"; } > "$t" && mv -f -- "$t" "$b" || { rm -f -- "$t"; ges_refuse "the baseline could not be written"; return; }`

Any same-uid session can write `cw-git-exec-state` directly; only a deliberately hostile loop would. Out of scope (constraints S1). No accidental writer was found: nothing else in the diff names the path, and git does not touch unknown files in the common dir.

### Escalation addressed: to security-reviewer (the measured residual)

The fact-check's measured residual is confirmed and extended. Objection text beside an accept word writes the baseline (44–45 of 64 corpus writes, `test/scripts/git-exec-state.bats:151-176`). A later answers-file prose retraction of a recorded `[1]` writes too (row 22). Two further steps are new here, both executed. First, an answers-file `Q-001: [1], but revert …` on an open entry becomes a write after the skill's step-7 close. Second, that close path lost its "exactly, nothing more" condition in this unit (Finding 1). My verdict is that the residual is a reachable honest-slip path, not just a documented limitation. It is Medium, and the skill-level narrowing is cheap enough to restore. An option-shaped retraction in a file (`Q-001: [2]`) still refuses (row 19), and `seen` declines. That much of the residual is bounded as recorded.

## Untested bypass candidates

- **A full or failing TMPDIR during `ges_split`** (`scripts/lib/git-exec-state.sh:73-77`). If awk's write to `bm`/`cm` fails without a non-zero exit, both files could be truncated alike, and `cmp -s` would print "unchanged" (H2). Untested: whether gawk/mawk exit non-zero on ENOSPC at close was not checked, and test 11 covers a failed comparison, not a silent short write.
- **A token in an existing made-local remote path segment without `@`** (for example an `insteadOf` turning `https://h/TOKEN/r` into a local path that exists). Only missing made-local paths and `@`-segments are hashed (`:55`, `:58`). Untested: it needs a real directory at that path, which is unlikely.
- **`GES_WHY` from the scan's stderr** (`:66`): `@`-segments are hidden, but a query-string token in a path named by an error message would print. Untested: no `_snap_fail` format prints a config value (read lines 222–1114), but git's own `$out.err` text was not exercised.

Accept-rule candidates that were tested: objection beside `[1]`, in the entry and in a file (executed); a later prose retraction (executed); an open entry with a file answer (executed, refuses); `seen` (corpus); a heading with trailing text or upper-case hex (read: the regex at `:139` is anchored, with a lower-case class); multi-line output (read: whole-string compare); a failed redirect (read: empty `out` falls to the `*)` refuse arm); leading-zero IDs and an archived entry (the fact-check's runs).

## Endorsement Claims

- **Claim:** The baseline write at `:145-146` is reached only after `check_answer`'s whole output equals `keep ID`, `ANSWER_HEADING` matches `^ID · git-exec-state-[0-9a-f]{16}$`, and those 16 digits equal the prefix of a hash computed from the same `$2/now` file that is written.
  **Location:** `scripts/lib/git-exec-state.sh:124-147`
  **Evidence:** executed
  **Verified:** read the whole function; suite 11/11 (`timeout 600 bats test/scripts/git-exec-state.bats`), including test 6's differential corpus and test 8's pin; two probes above.
  **Not verified:** `check_answer` reading a main that moves between `resolve_main` and the call (MAIN_SHA is fixed once per process; a separate `--check-answer` process may differ).
  **route: code-fact-check**
- **Claim:** The 7c reads invoke git only as `git config --file F --no-includes` (or `--show-origin --list`) from `/`, plus `git rev-parse --git-common-dir`, under `git_harden`'s environment; the perl program is a constant with repo bytes on stdin and the constant `GES_DATA` as its one argument.
  **Location:** `devcontainer-config/cc-exit-scan.sh:379,513,639,719`; `scripts/lib/git-exec-state.sh:67,70`
  **Evidence:** read-static (and test 10, executed)
  **Verified:** grep of every `git` invocation in `cc-exit-scan.sh`/`cc-gitdir.sh`; test 10 plants hooks, fsmonitor and a filter, and no marker appears.
  **Not verified:** keys outside test 10's plants, such as `core.sshCommand` (fact-check note on claim 29).
  **route: code-fact-check**
- **Claim:** Tag mode is entered only when the third argument is `tags`; the launcher's two-argument calls (`cc-isolated.sh:954`, `cc-exit-scan.sh:1341`) take the untagged path, and `_snap_extra` receives no arguments there.
  **Location:** `devcontainer-config/cc-exit-scan.sh:1001-1003,1048`
  **Evidence:** executed (test 7) and read-static
  **Verified:** the mode test and the `${@:4}` call; test 7 compares untagged records with the launcher's.
  **Not verified:** the reordered `_snap_dotgit` call (`:1050-1055`) on a `_snap_container_target` failure path in the launcher (both orders end in `rc=1`; not run).
- **Claim:** `GES_SCAN` resolves by physical path, and `ges_load` sources it only when it and `cc-gitdir.sh` are regular files, not links, that parse.
  **Location:** `scripts/lib/git-exec-state.sh:13-21`
  **Evidence:** executed (test 9)
  **Verified:** the code and test 9 (a scan beside a link to `scripts/` is never sourced).
  **Not verified:** the image build: `install.sh`'s new staging (`:332-334`) was read, not run on a host; the `COPY claude-home/ /opt/claude-workflows/` and root-ownership lines (`Dockerfile:508,525-528`) were read.

## Primitive sweep

Primitive: source/exec of code

| Call site | Source | Guard | Disposition |
|---|---|---|---|
| `scripts/lib/git-exec-state.sh:20` `source "$GES_SCAN"` | S5 | regular file, not a link, `bash -n`, physical path | cleared: image copy under d6 (H1); the health check's interim exception (Q-149 [2]) |
| `devcontainer-config/cc-exit-scan.sh:12` `source …/cc-gitdir.sh` | S5 | `ges_load` checks it first | cleared |
| `scripts/dev-cycle.sh:416` `source "$GES_LIB"` | S5 | regular file, not a link, `bash -n` | cleared |
| `scripts/lib/git-exec-state.sh:67` `perl -e "$GES_PERL" "$GES_DATA"` | S2/S3 on stdin | static program, constant argument | cleared: data only |
| `cc-exit-scan.sh:379,513,639,719` `git config` | S2/S3 file paths as argv | `cd /`, `--no-includes`, harden env | cleared |
| `scripts/lib/git-exec-state.sh:70` `git rev-parse --git-common-dir` | S2 (repo config) | `git_harden` (no hooks, no fsmonitor) | cleared |

Primitive: file write / path construction

| Call site | Source | Guard | Disposition |
|---|---|---|---|
| `scripts/lib/git-exec-state.sh:145-146` mktemp + `mv -f` into the common dir | S2 (common-dir path), S1 (authority) | not a directory; atomic rename replaces a link, never follows it | Finding 1 (authority); write mechanics cleared |
| `scripts/lib/git-exec-state.sh:65-68,73-77,92` temp files under `$2` | S9 `TMPDIR`=ges_run's mktemp -d | private dir, removed by `ges_run` | cleared; ENOSPC case untested |
| `scripts/lib/git-exec-state.sh:151` `rm -rf -- "$d"` | mktemp -d output | non-empty by construction | cleared |
| `devcontainer-config/install.sh:333-334` mkdir + extract_commit | committed tree (B4) | `extract_commit`'s link and NUL checks; reviewed diff; hash before bless | cleared |

## Summary Table

| # | Finding | Severity | Boundary | Location | Confidence |
|---|---------|----------|----------|----------|------------|
| 1 | Objection beside/after accept word writes; skill dropped the exact-line narrowing | Medium | B1 | `skills/dev-cycle/SKILL.md:447` | High (mechanism) / Medium (severity) |
| 3 | Unsalted 64-bit value hashes in a committed entry | Low | B2 | `scripts/lib/git-exec-state.sh:33` | Medium |
| 2 | Owner accepts an opaque, capped listing | Informational | B2 | `scripts/lib/git-exec-state.sh:79` | Medium |
| 4 | Comment claims parity with approval(); rule is narrower | Informational | B1 | `scripts/lib/git-exec-state.sh:116` | High |
| 5 | Baseline integrity by convention, out of scope (constraints S1) | Informational | B3 | `scripts/lib/git-exec-state.sh:146` | High |

## Overall Assessment

The read side is well bounded. The 7c reads run no repository code, take their logic from the image copy, hash every value, and fail closed on every read fault tested. The accept rule holds the brief's property by construction. The one actionable issue is at the policy layer, not in the lib. The rule now inherits `check_answer`'s leading-token reading. In the same rewrite, the skill dropped the cycle-level condition that a 7c file answer close only an exact `[1]`/`keep`. So an owner's qualified accept ("[1], but revert it first") writes the baseline and silences the very change they objected to. Restore that narrowing in the skill, or file 7c entries with an explicit revert option. The other findings are hardening notes. Verdict: no findings within the code paths read beyond Finding 1; endorsement claims pending execution verification.

## Goal-Alignment Note
- Success criterion (restated verbatim): A markdown report saved to docs/reviews/security-review-2026-12-15-git-exec-state-answer-filter-p1.md, structured per the security-reviewer skill.
- Answered: yes
- Out of scope: hostile-loop bypasses (direct baseline writes, 64-bit collision grinding), per constraints S1; performance of the whole-tree scan.
- Escalate: Finding 1 is a skill-text fix, and it touches the research doc's recorded residuals (section 9 and the stale section 8 bullet); the author should decide between restoring the exact-line close and moving to a `you: judgment` route, which the owner passed over before (Q-434 [3]).
- Decisions I made: rated the escalated residual Medium (floor rule: an executed honest-slip path) rather than accepting the record's framing; rated hash-oracle Low because the committed file stays on the host that holds the plaintext.
