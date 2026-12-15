# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-12-07-git-exec-state-c2
**Commit:** 88bd68ab
**Replication:** k=3, run r1
**Scope:** `git diff e9e38cce..88bd68ab`: code, comments and tests, `docs/working/research-2026-12-07-git-exec-state-c2.md`, `skills/dev-cycle/SKILL.md`, and the five commit messages (a7bc088a, a0585514, c0c5e0af, c311217d, 88bd68ab). `docs/reviews/` was read as context only, not as a source of claims. All probes ran on an export (`git archive 88bd68ab`) at `$S/tree`, where `S=/tmp/tmp.vyuElcJHiL/2026-12-07-git-exec-state-c2/g1/r1`.
**Checked:** 2026-12-07 (runs logged 2026-12-08T01:47Z to 01:53Z UTC)
**Total claims checked:** 45
**Summary:** 38 verified, 5 mostly accurate, 1 stale, 1 incorrect, 0 unverifiable

Legibility-target tags say who acts on each claim: **maintainer** (whoever next edits the lib or the scan), **reviewer** (whoever reviews this branch or the merge entry), **owner** (the human who answers the 7c fyi entry or runs the host step), **cycle-agent** (the dev-cycle orchestrator that follows SKILL.md).

The hallucination pattern log (`docs/reviews/hallucination-patterns.md`, 32 lines) was read. Its closest class is "a specific measured value quoted from an artifact that does not contain it". Claims 9 (timing) and 42 (the 400-line size) were checked against that class, and both hold.

### Execution provenance (shared by the executed claims)

Every run used cwd `$S/tree` unless noted, `TMPDIR=$S` and `timeout`.

| Log | Command | Exit | Timestamp (UTC) |
|---|---|---|---|
| E1 `$S/logs/bats-ges.out` | `bats test/scripts/git-exec-state.bats` | 0 (8/8 ok) | 2026-12-08T01:47:06Z |
| E2 `$S/logs/bats-old.out` | cwd `$S/old`: the same tree with `scripts/lib/git-exec-state.sh` taken from c311217d; `bats -f 'each write git would act on' test/scripts/git-exec-state.bats` | 1 (fails on the in/sub case) | 2026-12-08T01:49:17Z |
| E3 `$S/logs/bats-old2.out` | cwd `$S/old2`: the lib from c0c5e0af, and test 2's case list cut to five entries including `in/h`; `bats -f 'each write\|samples, loop' ...` | 1 (test 1 fails on in/h; test 2 fails on the `up.git` remote records) | 2026-12-08T01:50:48Z |
| E4 `$S/logs/bats-other.out` | `bats -f "SKILL.md\|GATE_CODE\|image-lag\|paste" test/scripts/build-loop-orchestrator.bats`; `bats -f "install.sh stages\|Aborted\|PAYLOAD is hashed\|host-tool edit" test/cc-isolated-functions.bats`; `bats -f "section\|## 7" test/scripts/dev-cycle.bats` | 0, 0, 0 (21, 4 and 21 ok) | 2026-12-08T01:50:16Z |
| E5 `$S/logs/probe1.out` | `bash $S/scripts/probe1.sh $S` (A: a token in a URL's query or path, made local by `url.x/.insteadOf https://`; B: a NOT checked reason under an `@` path; C: the same with a space; D: the records of a path with a space and an `@`) | 0 | 2026-12-08T01:49:45Z |
| E6 `$S/logs/probe2.out` | `bash $S/scripts/probe2.sh $S` (a key `branch.x.vscode-merge-base y.pushremote` against GES_ALLOW) | 0 | 2026-12-08T01:51:40Z |
| E7 `$S/logs/digest-time.out`, `$S/logs/digest.out` | cwd the worktree: `time timeout 180 bash scripts/dev-cycle.sh` (read-only digest) | 0, 4.347 s total | 2026-12-08T01:52:19Z |

---

## Claim 1: "scripts/lib/git-exec-state.sh sources the exit scan from ../../devcontainer-config/, as in the repo."

**Location:** `devcontainer-config/install.sh:510`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** maintainer
**Scope:** Covers the staged layout (`claude-home/scripts/...` beside `claude-home/devcontainer-config/cc-*.sh`) and the committed-content-only staging. It does not establish the root-owned 0555 modes in a built image, which needs the host `stat` step.

`CLAUDE_HOME_SRC=(global-instructions/CLAUDE.md skills workflows guides patterns hooks scripts)` (`devcontainer-config/install.sh:146`) stages `scripts/` into `claude-home/`. The new lines `mkdir "$stage/claude-home/devcontainer-config" || exit 1` and `extract_commit "$STAGED_COMMIT" "$stage/claude-home/devcontainer-config" devcontainer-config/cc-exit-scan.sh devcontainer-config/cc-gitdir.sh` (`:511-512`) put the two files beside it. The lib resolves `GES_SCAN="$(cd -P -- "$(dirname -- "${BASH_SOURCE[0]}")/../.." ...)/devcontainer-config/cc-exit-scan.sh"` (`scripts/lib/git-exec-state.sh:11`). E4's `install.sh stages the payload from the repo root` asserts the staged files' content, and `install.sh stages committed content only` asserts that an uncommitted edit to the scan is not staged. Both pass.

**Evidence:** `devcontainer-config/install.sh:146`, `:510-512`, `scripts/lib/git-exec-state.sh:11`, `test/cc-isolated-functions.bats:902`, `:921`, `$S/logs/bats-other.out`

---

## Claim 2: "`git_harden` (GIT_CONFIG_GLOBAL=/dev/null, so the digest's git reads no global file)"

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:18`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** maintainer
**Scope:** Covers the global and system config files. It does not establish the scan's own `git config --list` reads, which still see the `GIT_CONFIG_COUNT` entries (harmless: `/dev/null` values resolve outside the checkout).

`export GIT_CONFIG_COUNT="$c" ... GIT_ATTR_NOSYSTEM=1 GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1 GIT_ALLOW_PROTOCOL=none` (`scripts/lib/dev-cycle-read.sh:370`). `HARDEN` also sets `core.attributesFile=/dev/null` (`:360`). `git_harden` runs at `scripts/dev-cycle.sh:157`, before both the `--git-exec-baseline` branch (`:233-238`) and section 7c.

**Evidence:** `scripts/lib/dev-cycle-read.sh:360-371`, `scripts/dev-cycle.sh:157`

---

## Claim 3: "The lib finds the scan at `<lib>/../../devcontainer-config/` by its physical path (`cd -P`), so a run through `~/.claude/scripts` (a link into the image) cannot pick up a file a session wrote beside the link (tested)."

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:36`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** reviewer
**Scope:** Covers a symlinked `scripts/` directory with a decoy scan beside the link. It does not establish behaviour when the image's own `devcontainer-config/` is writable (claim 10).

`cd -P -- "$(dirname -- "${BASH_SOURCE[0]}")/../.."` (`scripts/lib/git-exec-state.sh:11`). The scan then sources its helper by `readlink -f` (`devcontainer-config/cc-exit-scan.sh:12`). E1 test 6 links `$L/scripts` to the real scripts dir, plants `$L/devcontainer-config/cc-exit-scan.sh` that would `touch decoy`, and asserts `[ ! -e "$BATS_TEST_TMPDIR/decoy" ]` and a first-run section (`test/scripts/git-exec-state.bats:133-136`). It passes.

**Evidence:** `scripts/lib/git-exec-state.sh:10-11`, `test/scripts/git-exec-state.bats:132-136`, `$S/logs/bats-ges.out`

---

## Claim 4a: "Every C record's value becomes `#` and 16 hex of its sha256; a key's subsection prints only when it is plain ... W records' values and symlink targets are hashed too ... The config file's own content hash is dropped from its F record"

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:46`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** reviewer
**Scope:** Covers C values, subsection names, W field 2, link targets and the config/include content hash. It does not establish the `@`-part rule (claim 4b), or that path parts without an `@` are free of secrets (claim 8).

The relevant code: `sub hn { "#" . h16($_[0]) }` (`scripts/lib/git-exec-state.sh:38`); `$k = "$s." . nm($u) . ".$v2"` with `nm` keeping only `[A-Za-z0-9._/-]+` (`:39`, `:63`); `$f[2] = "$k " . hn($v)` (`:64`); `elsif ($f[0] eq "W" && @f == 3) { $f[2] = hn($f[2]) }` (`:65`); `s/\Alink -> (.*) (file [0-9a-f]{16}|dir|other|dangling)\z/"link -> " . hn($1) . " $2"/se` (`:60`); and `s/(file(?: [0-7]+)?) [0-9a-f]{16}\z/$1/ if $f[1] eq "config" || $f[1] eq "include"` (`:61`). E1 test 4 asserts `+ url.#` and `+ remote.origin.url #`, with no `SECRET` in the output or the baseline.

**Evidence:** `scripts/lib/git-exec-state.sh:37-66`, `test/scripts/git-exec-state.bats:97-107`, `$S/logs/bats-ges.out`

---

## Claim 4b: "any part holding an `@`, in any field of any record (a config file's path, a `gitdir` target), is hashed, and a NOT checked reason has such parts replaced by `(hidden)`"

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:46`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** reviewer
**Scope:** Covers every field of the printed record, and the reason line. It does not establish that a whole `/`-delimited part is hashed when that part also holds a space or a tab.

In records, the rewrite runs on the joined line: `$o =~ s{[^/\t ]*\@[^/\t ]*}{hn($&)}ge` (`scripts/lib/git-exec-state.sh:66`). So only the run between spaces or tabs that holds the `@` is hashed, not the whole path part. E5 D printed `repo/./sp/a\ #492421bca8e35c97 d/r` for the path `sp/a b@c d/r`, where `a\` and `d` stay readable. The reason rule is `sed -E 's#[^/]*@[^/]*#(hidden)#g'` (`:72`), which hides the whole part (E5 C: `repo/sp/(hidden)/r/hooks`). A more precise version: "in records, the space- and tab-delimited run of a path part that holds an `@` is hashed; in reasons, the whole `/` part is hidden." Real URL userinfo carries no raw space, so in practice no realistic credential leaks this way.

**Evidence:** `scripts/lib/git-exec-state.sh:66`, `:72`, `$S/logs/probe1.out` (sections C, D)

---

## Claim 5: The loop-worktree rule: "`<x>/worktrees/<n>` holds a `../..` commondir, no hooks dir, nothing else, and at most one `.git` file names it ... the hooks under its working tree's relative `core.hooksPath` (... for the relative values main's own config sets, else any recorded config's), and the scan's resolution of a local-path remote inside it ... go too ... the final pass's cases (a relative global value shadowing main's absolute one; a repo nested inside a worktree's hooks dir ...) are too [changes] (tested)"

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:51`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** reviewer
**Scope:** Covers the candidate test, the hook drop at depth 1, the choice of main's config and the drop of local-path remotes, each against the tests and the earlier libs. It does not establish the case where main's `core.hooksPath` comes only from an `include.path` file (then `@lp` is empty and every recorded config's relative values are used, which is the documented fallback).

The candidate test checks the hash of `../..\n` (`scripts/lib/git-exec-state.sh:40`, `:46`); requires `$part{$p}{c} && $part{$p}{h} && !$odd{$p} && @d <= 1` (`:54`); takes main's config first with `@lp = grep { $_->[1] eq "$ws/.git/config" } @hp; @hp = @lp if @lp` (`:41`); drops hook entries with `qr{\A\Q$w$_\E/+[^/]+\z}` (depth 1), matching `_snap_hooks`' `-mindepth 1 -maxdepth 1` (`devcontainer-config/cc-exit-scan.sh:339`); and drops remotes with `$f[2] eq "$w$_" || $f[2] eq "$w$_.git"` (`:59`). E1 passes the `in/sub`, `in/h`, `in/u.git` and `up.git` cases, and test 3. E2 and E3 show the earlier libs failing those cases.

**Evidence:** `scripts/lib/git-exec-state.sh:33-59`, `devcontainer-config/cc-exit-scan.sh:330-345`, `test/scripts/git-exec-state.bats:74-77`, `:86-96`, `$S/logs/bats-ges.out`, `$S/logs/bats-old.out`, `$S/logs/bats-old2.out`

---

## Claim 6: "`ges_global` records `~/.gitconfig`, the XDG config and attributes through the scan's own `_snap_config`, under `git_exec_snapshot`'s locals ... a renamed one kills `ges_run`'s subshell under `set -u` ... tested with a renamed local. Every temp dir lands under `ges_run`'s"

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:52`
**Type:** Behavioral / Error-handling
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Legibility-target:** maintainer
**Scope:** Covers the global files, the death of a renamed `_snap_bytes` in section mode, and TMPDIR scoping. It does not establish that every other renamed local dies (not run), or a death in baseline mode (no bats case).

`for f in "$HOME/.gitconfig" "$xdg/git/config"; do _snap_opt config "$f" ...; _snap_config "$f" "$1"` and `_snap_opt attributes "$xdg/git/attributes"` (`scripts/lib/git-exec-state.sh:26-30`). `( export TMPDIR="$d"; "$1" "$2" "$d" ) || rc=$?` (`:154`). E1 test 6 runs `sed -i 's/_snap_bytes/_snap_nb/g'` on a copy of the scan and asserts `NOT checked** — the check stopped before it finished` (`test/scripts/git-exec-state.bats:151-153`). Test 2's cases `+ core.pager #` and `$HOME/ga` show that global entries are recorded.

**Evidence:** `scripts/lib/git-exec-state.sh:20-32`, `:152-155`, `test/scripts/git-exec-state.bats:69-72`, `:151-153`, `$S/logs/bats-ges.out`

---

## Claim 7: "**The snapshot runs something**: it reads config with `git config --file --no-includes` from `/` and files with find, stat and sha256sum; tested with a planted hook, fsmonitor and filter that write a marker (none written, while unhardened `git status` writes it)."

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:83`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** reviewer
**Scope:** Covers the five planted hooks, `core.fsmonitor` and a clean/smudge filter, in both modes. It does not establish that no other git config key the scan reads can run code (that rests on `git config --file` semantics).

`(cd / && git --no-pager config --file "$f" --no-includes --null --list)` (`devcontainer-config/cc-exit-scan.sh:488`). E1 test 7 asserts `[ ! -e "$M" ]` after `bmode; sec`, then `[ -e "$M" ]` after a plain `git status` (`test/scripts/git-exec-state.bats:163-166`). It passes.

**Evidence:** `devcontainer-config/cc-exit-scan.sh:479-492`, `test/scripts/git-exec-state.bats:155-167`, `$S/logs/bats-ges.out`

---

## Claim 8: Residuals: "value hashes are 64 unsalted bits, so a low-entropy password in a remote URL with the rest of the URL known could be guessed offline from a committed entry (tokens are safe)"

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:88`
**Type:** Invariant
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** owner
**Scope:** Covers tokens in C values and in `@` parts, which are hashed. It does not establish that a token outside URL userinfo is hashed: the residual list leaves out that case, where the token prints in clear.

The hashing claim holds as stated. The residual list is incomplete, though: a remote URL that carries its token in the path or query, rewritten into a local path by a relative-base `insteadOf` rule, has no `@`, so its F `remote` record keeps the token readable. E5 A ran `remote.q.url=https://h/r.git?private_token=SECRETQ`, `remote.p.url=https://h/SECRETP/r.git` and `url.x/.insteadOf=https://`. The section printed `+ remote .../repo/x/h/r.git\?private_token=SECRETQ  missing` and `+ remote .../repo/x/h/SECRETP/r.git  missing`. No repo needs to exist at the path, because `_snap_remote` records `missing` paths (`devcontainer-config/cc-exit-scan.sh:383-385`, `:279`). A more precise version: "tokens in userinfo and in config values are safe; a token in a URL's path or query that a relative `insteadOf` base makes local is printed and stored in clear."

**Evidence:** `scripts/lib/git-exec-state.sh:66`, `devcontainer-config/cc-exit-scan.sh:379-399`, `$S/logs/probe1.out` (section A)

---

## Claim 9: "the full digest took 4 to 14 s on this checkout (warm cache, five measurements ...)"

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:88`
**Type:** Performance
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Legibility-target:** cycle-agent
**Scope:** Covers one warm run inside the stated range. It does not establish the "about 85% of the walk is `external/`" share or the 42 s cold figure (neither was run). The number depends on the time it was measured.

E7 printed `4.347 total`, with exit 0, as of 2026-12-08T01:52Z. The section printed `no baseline: the first run in this repository` for `/workspace`.

**Evidence:** `$S/logs/digest-time.out`, `$S/logs/digest.out`

---

## Claim 10: "a writable one is not detected by the digest (it checks type and syntax, not owner or mode)"

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:100`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** owner
**Scope:** Covers `ges_load`'s checks. It does not establish the image's actual modes.

`[[ -f "$f" && ! -L "$f" ]] && bash -n -- "$f"` (`scripts/lib/git-exec-state.sh:15`). There is no owner or mode test (paraphrased — no quote available because the claim is about an absence: no `stat`, `-O` or `-w` test appears in `ges_load`).

**Evidence:** `scripts/lib/git-exec-state.sh:12-19`

---

## Claim 11: "(the lib's GATE_CODE: ... under scripts/lib/ or skills/dev-cycle/, and devcontainer-config/cc-exit-scan.sh and cc-gitdir.sh)"

**Location:** `scripts/build-loop.sh:556-557`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** maintainer
**Scope:** Covers the regex's alternatives. It does not establish the lower-casing behaviour.

`GATE_CODE='^scripts/(build-loop|d6|dev-cycle|questions)\.sh$|^scripts/lib/|^skills/dev-cycle/|^devcontainer-config/cc-(exit-scan|gitdir)\.sh$'` (`scripts/lib/dev-cycle-read.sh:1064`).

**Evidence:** `scripts/lib/dev-cycle-read.sh:1064`

---

## Claim 12: "--git-exec-baseline write section 7c's baseline (lib/git-exec-state.sh; its only write) once Q-NNN is ANSWERED, not drop, on the default branch with the current hash. One line, exit 0: "baseline written: HASH", "changed again: ..." or "refuse baseline: WHY"."

**Location:** `scripts/dev-cycle.sh:91-92`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** cycle-agent
**Scope:** Covers the refusals tested (OPEN, no hash line, changed again), the write, and exit 0. It does not establish a `drop` refusal (static only: `"drop $1") ges_refuse ...`, `scripts/lib/git-exec-state.sh:133`), or the exit 1 of a missing default branch, which the header states separately.

`ges_ok || { echo "refuse baseline: ..."; exit 0; }; ges_run ges_baseline "${CHECK_ARGS[0]}"; exit` (`scripts/dev-cycle.sh:236-237`). `ges_run` ends with `[[ "$rc" -eq 0 ]] || echo ...` (status 0). E1 test 5 calls `bmode`, which asserts status 0 and the `refuse baseline: ...not marked ANSWERED`, `carries no`, `changed again: ` and `baseline written: $h` outputs, and checks that no other file under `.git` or `$HOME` changed.

**Evidence:** `scripts/dev-cycle.sh:145-146`, `:233-238`, `scripts/lib/git-exec-state.sh:126-155`, `test/scripts/git-exec-state.bats:108-131`, `$S/logs/bats-ges.out`

---

## Claim 13: "Read-only but for --git-exec-baseline: writes nothing to the repo (one temp file and temp directories, removed on exit or after section 7c). Section 7c reads the main checkout's whole working tree"

**Location:** `scripts/dev-cycle.sh:109`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Legibility-target:** reviewer
**Scope:** Covers the lib's writes (all under `ges_run`'s temp dir) and the scan's find over the checkout. It does not establish the writes of other digest sections.

`d="$(mktemp -d)" ...; ( export TMPDIR="$d"; ... ); rm -rf -- "$d"` (`scripts/lib/git-exec-state.sh:154`). `_snap_find "$list" "$_snap_ws" -mindepth 2 -name .git` (`devcontainer-config/cc-exit-scan.sh:995`). The baseline write is in `ges_baseline` only (`scripts/lib/git-exec-state.sh:148-149`).

**Evidence:** `scripts/lib/git-exec-state.sh:148-155`, `devcontainer-config/cc-exit-scan.sh:990-996`

---

## Claim 14: "1 bad usage (for --git-exec-baseline, an argument that is not one Q-NNN)"

**Location:** `scripts/dev-cycle.sh:111`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** cycle-agent
**Scope:** Covers the argument check. It does not establish other bad-usage paths.

`[[ $# -eq 2 && "${2:-}" =~ ^Q-[0-9]+$ ]] || { echo "$1 needs one Q-NNN" >&2; exit 1; }` (`scripts/dev-cycle.sh:146`).

**Evidence:** `scripts/dev-cycle.sh:145-146`

---

## Claim 15: "devcontainer-config/cc-exit-scan.sh and cc-gitdir.sh because the digest's section 7c sources them (lib/git-exec-state.sh). All reach a session only from a release"

**Location:** `scripts/lib/dev-cycle-read.sh:1059-1060`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** maintainer
**Scope:** Covers the sourcing and the install-time staging. It does not establish image contents.

`source "$GES_SCAN"` (`scripts/lib/git-exec-state.sh:18`). The scan sources `cc-gitdir.sh` (`devcontainer-config/cc-exit-scan.sh:12`). The staging is in `install_devcontainer` (`devcontainer-config/install.sh:511-512`).

**Evidence:** `scripts/lib/git-exec-state.sh:18`, `devcontainer-config/cc-exit-scan.sh:12`, `devcontainer-config/install.sh:511-512`

---

## Claim 16: Lib header: "standard worktrees dropped, values and path parts with an @ hashed (GES_PERL: a URL can hold a token), against a baseline in the common git dir that only ges_baseline writes. The reads run nothing (H1); a failed read, or a death in the scan, is "NOT checked — WHY" (H2)."

**Location:** `scripts/lib/git-exec-state.sh:3-7`
**Type:** Behavioral / Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** maintainer
**Scope:** Covers the drop, the hashing (with the qualifications in claims 4b and 8), the single writer, the no-exec reads and NOT checked on failure. It does not establish that every token form is hashed (claim 8).

`ges_base` names `cw-git-exec-state` (`:79`), and only `ges_baseline` writes to it (`:148-149`; no other writer, paraphrased — no quote available because the claim is about an absence: grep finds no other write to `ges_base`'s path). E1 tests 6 to 8 pass. The H1 and H2 labels match `docs/constraints.md:3` ("what an agent session writes, including git config, hooks ... is input to those checks") and `:6` ("fails closed and loudly").

**Evidence:** `scripts/lib/git-exec-state.sh:3-7`, `:79`, `:148-149`, `docs/constraints.md:3`, `:6`, `$S/logs/bats-ges.out`

---

## Claim 17: "Caller: dev-cycle.sh after git_harden; uses check_answer, main_entry, FENCE_AWK, rawfile and MAIN_SHA (dev-cycle-read.sh)."

**Location:** `scripts/lib/git-exec-state.sh:8`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** maintainer
**Scope:** Covers the five names and the call order. It does not establish other callers (there are none in the diff).

These are defined in `scripts/lib/dev-cycle-read.sh`: `rawfile()` at `:162`, `FENCE_AWK=` at `:288`, `MAIN_SHA` at `:376`, `main_entry()` at `:393` and `check_answer()` at `:1406`. `git_harden` runs at `scripts/dev-cycle.sh:157`, and the lib is sourced at `:234-235`.

**Evidence:** `scripts/lib/dev-cycle-read.sh:162`, `:288`, `:376`, `:393`, `:1406`, `scripts/dev-cycle.sh:157`, `:233-238`

---

## Claim 18: "By physical path: run through a link to scripts/, a logical ../.. names a dir a session can write."

**Location:** `scripts/lib/git-exec-state.sh:10`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** maintainer
**Scope:** Same as claim 3.

`cd -P -- "$(dirname -- "${BASH_SOURCE[0]}")/../.."` (`:11`). E1 test 6 passes (claim 3).

**Evidence:** `scripts/lib/git-exec-state.sh:11`, `$S/logs/bats-ges.out`

---

## Claim 19: "source the scan and the helper it sources (cc-gitdir.sh)"

**Location:** `scripts/lib/git-exec-state.sh:12`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** maintainer
**Scope:** Covers the pre-checks of both files and the source. It does not establish that the helper the scan sources is the same file that was pre-checked when the scan path itself is a link (`ges_load` refuses a link with `! -L`).

`for f in "$GES_SCAN" "${GES_SCAN%/*}/cc-gitdir.sh"; do [[ -f "$f" && ! -L "$f" ]] && bash -n ...` (`:14-15`). Then `source "$GES_SCAN"`, which runs `source "$(dirname -- "$(readlink -f -- "${BASH_SOURCE[0]}")")/cc-gitdir.sh"` (`devcontainer-config/cc-exit-scan.sh:12`).

**Evidence:** `scripts/lib/git-exec-state.sh:12-19`, `devcontainer-config/cc-exit-scan.sh:12`

---

## Claim 20: "ges_global WS: ~/.gitconfig, XDG git/config and git/attributes (hardened git reads none) via the scan's _snap_config and _snap_opt, under the locals it reads (a renamed one dies: ges_run)."

**Location:** `scripts/lib/git-exec-state.sh:20`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Legibility-target:** maintainer
**Scope:** Covers the three files, the hardened git (`GIT_CONFIG_GLOBAL=/dev/null` plus `core.attributesFile=/dev/null`), and the death of the renamed `_snap_bytes`. It does not establish that the insteadOf pass runs over global rules and URLs: `git_exec_snapshot`'s matching loop is not called here, so queued `_snap_urls` and `_snap_rbases` from global config are never matched.

`local _snap="" _snap_ws="$1" ... local -A _snap_seen=() ...` (`:22-24`). The scan's `_snap_cfg_hooks` and `_snap_legacy` assign `_snap_rhs`, `_snap_rhn`, `_snap_rrs`, `_snap_rrn`, `_snap_lgs` and `_snap_lgn` before reading them (`devcontainer-config/cc-exit-scan.sh:678`, `:761`), so leaving them undeclared does not die. For hardening, see claim 2. E1 test 6 shows the death of a renamed local.

**Evidence:** `scripts/lib/git-exec-state.sh:20-32`, `scripts/lib/dev-cycle-read.sh:360`, `:370`, `devcontainer-config/cc-exit-scan.sh:672-681`, `:742-762`, `$S/logs/bats-ges.out`

---

## Claim 21: GES_PERL comment: "<x>/worktrees/<n> (plain bytes) is in git's layout when it holds a "../.." commondir, no hooks dir and nothing else, and at most one .git file names it: its records, hooks dirs missing below it and hooks under its working tree's relative core.hooksPath (main's) or local-path remotes go."

**Location:** `scripts/lib/git-exec-state.sh:33-35`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** maintainer
**Scope:** Covers every condition named. It does not establish that "main's" holds when main's `core.hooksPath` comes only through an include (then every recorded config's values are used, `:41`), and the `.git` file matches only its exact `gitdir: <p>` bytes (host or container form).

Compared with what the scan records for a linked worktree's private dir (`_snap_gitdir`: `config`/`config.worktree` only if they exist, `info/attributes` if it exists, `hooksdir <p>/hooks`, the relative `core.hooksPath` dirs under `<p>`, `commondir-file`, symlinks; `devcontainer-config/cc-exit-scan.sh:877-938`), the perl code keeps a candidate only when every F record under `<p>/` is `commondir-file <p>/commondir` or a `missing` hooksdir: `else { $odd{$p} = 1 }` (`scripts/lib/git-exec-state.sh:51-53`). The hook drop is depth 1 (claim 5). E1 tests 2 and 3 pass, and E2 and E3 fail on the earlier libs.

**Evidence:** `scripts/lib/git-exec-state.sh:33-59`, `devcontainer-config/cc-exit-scan.sh:870-938`, `$S/logs/bats-ges.out`, `$S/logs/bats-old.out`, `$S/logs/bats-old2.out`

---

## Claim 22: "Values, URL-like key parts, link targets and any path part with an @ become #hash." (with `# an @ anywhere: a path part a URL made`)

**Location:** `scripts/lib/git-exec-state.sh:35`, `:66`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** maintainer
**Scope:** Covers values, subsection names, link targets and the `@` rewrite. It does not establish that a whole path part is hashed when that part holds a space or a tab, or that "URL-like" catches a URL with no `:` or `@` (for example `url.host/path.insteadof`, which is plain and kept).

Same mechanism as claim 4b: `s{[^/\t ]*\@[^/\t ]*}{hn($&)}ge` (`:66`) hashes only the space- and tab-delimited run of the part that holds the `@`. E5 D shows `sp/a\ #492421bca8e35c97 d/r`. A more precise version: "any space-delimited run with an @ inside a path part becomes #hash."

**Evidence:** `scripts/lib/git-exec-state.sh:39`, `:63`, `:66`, `$S/logs/probe1.out` (section D)

---

## Claim 23: "Data-only keys (IDE branch metadata git never runs): a digest line only, and outside the hash."

**Location:** `scripts/lib/git-exec-state.sh:76`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** reviewer
**Scope:** Covers the three IDE keys: hash exclusion, the "Data-only keys changed" line, and no listing on a first run. It does not establish a key with a space in its subsection, which the regex also matches. E6: `branch.x.vscode-merge-base y.pushremote` left the hash unchanged. Git cannot act on it, because a branch name cannot contain a space.

`GES_ALLOW='^C	[^	]*	branch\..*\.(vscode-merge-base|github-pr-base-branch|github-pr-owner-number) '` and `ges_hash() { awk -v re="$GES_ALLOW" '$0 !~ re' "$1" | sha256sum ...}` (`:77-78`). E1 test 3 asserts `Data-only keys changed (no entry):`, and test 5 asserts that the baseline hash still holds after `github-pr-base-branch` is set. E6 printed `SAME-HASH`.

**Evidence:** `scripts/lib/git-exec-state.sh:76-78`, `:113`, `test/scripts/git-exec-state.bats:92-94`, `:124`, `$S/logs/probe2.out`

---

## Claim 24: "ges_split CUR BASE DIR: ... bm and bd, the baseline's (header dropped), where a removed branch.* entry is data too."

**Location:** `scripts/lib/git-exec-state.sh:80`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** maintainer
**Scope:** Covers the split rule. It does not establish the security consequence, which the research doc lists as a residual.

`FNR == 1 { next }` drops the header, and `($0 ~ re || ($1 == "C" && $3 ~ /^branch\./ && !($0 in c))) ? "bd" : "bm"` (`:85-86`).

**Evidence:** `scripts/lib/git-exec-state.sh:80-87`

---

## Claim 25: "Fail closed: a comparison that did not complete never reads as "unchanged"."

**Location:** `scripts/lib/git-exec-state.sh:105`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** reviewer
**Scope:** Covers a failure of `ges_split` and of `scan_diff`. It does not establish the data-only diff line (`:113`), where a failing `scan_diff` prints the header with nothing under it (not an "unchanged" line).

`ges_split "$s" "$b" "$D" || { echo "$GES_NC the records could not be compared with the baseline"; return 0; }` (`:106`). E1 test 8 shims `awk` to fail on the split program and asserts NOT checked and no `unchanged`.

**Evidence:** `scripts/lib/git-exec-state.sh:105-113`, `test/scripts/git-exec-state.bats:168-176`, `$S/logs/bats-ges.out`

---

## Claim 26: "The hash lines in entry ID's body, outside fences (FENCE_AWK); the heading rule copies ANSWER_AWK's."

**Location:** `scripts/lib/git-exec-state.sh:118`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** maintainer
**Scope:** Covers the heading match and fence skip. It does not establish duplicate-heading handling, which is left to `check_answer`.

`inside = (h == id || index(h, id " ") == 1 || index(h, id "\t") == 1)` (`:123`) matches `return h == id || index(h, id " ") == 1 || index(h, id "\t") == 1` (`scripts/lib/dev-cycle-read.sh:1189`).

**Evidence:** `scripts/lib/git-exec-state.sh:118-125`, `scripts/lib/dev-cycle-read.sh:1185-1195`

---

## Claim 27: "write the baseline only when entry ID is ANSWERED on main's commit (check_answer refuses a malformed or duplicated entry) and its one hash line is the current hash. One line, exit 0: written, changed again, or refuse."

**Location:** `scripts/lib/git-exec-state.sh:126-127`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** maintainer
**Scope:** Covers the necessary conditions, as tested in E1 test 5. It does not name the `drop` refusal, which the code adds at `:133`; "only when" stays true.

`[[ -n "$hs" ]] || ...; [[ "$hs" != *$'\n'* ]] || ...; [[ "$h" == "$hs" ]] || { echo "changed again: ..."; return; }` (`:143-147`). For the test, see claim 12.

**Evidence:** `scripts/lib/git-exec-state.sh:126-151`, `$S/logs/bats-ges.out`

---

## Claim 28: "an fyi answer ("seen") reads unrecognized"

**Location:** `scripts/lib/git-exec-state.sh:132`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Legibility-target:** cycle-agent
**Scope:** Covers the `- **Answer:** seen` shape in the tests. It does not establish every answer shape.

The test entry writes `- **Answer:** seen` (`test/scripts/git-exec-state.bats:31`), and `bmode` reaches `baseline written:` (tests 1 and 5), which the `case` admits only for `keep`, `done` or `unrecognized` (`:132`).

**Evidence:** `scripts/lib/git-exec-state.sh:131-136`, `test/scripts/git-exec-state.bats:30-35`, `$S/logs/bats-ges.out`

---

## Claim 29: "ges_run FUNCTION ARG: FUNCTION ARG TMPDIR in a subshell (the scan's names stay there), all temp dirs under it; both return 0, so non-zero is a death (set -u): NOT checked."

**Location:** `scripts/lib/git-exec-state.sh:152`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** maintainer
**Scope:** Covers section mode's death path and the claim that both functions return 0 on every path. It does not establish the baseline-mode death line, which is untested: its prefix `refuse baseline: the state was NOT checked:` is read statically.

Every exit path of `ges_section` and `ges_baseline` ends in `echo` or a bare `return` after `echo` (`:93-114`, `:130-150`). See also `( export TMPDIR="$d"; "$1" "$2" "$d" ) || rc=$?` (`:154`). E1 test 6 shows the death line.

**Evidence:** `scripts/lib/git-exec-state.sh:91-155`, `$S/logs/bats-ges.out`

---

## Claim 30: Step 0.1's PATHS line now includes the two scan paths, and "Keep its shape: the installer runs only after all eleven checks counted (the `cd`, the tip, PATHS' eight and the installer)"

**Location:** `skills/dev-cycle/SKILL.md:301`, `:321`, `:326-327`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** cycle-agent
**Scope:** Covers the PATHS literal against GATE_CODE and the count. It does not establish a host run of the paste.

PATHS has eight entries, and 1 + 1 + 8 + 1 = 11. The paste reads `case "$n" in 11) ./devcontainer-config/install.sh;;` (`:321`). E4's orchestrator tests 7 (the PATHS line equals GATE_CODE's) and 9 (the paste's refusals and count) pass.

**Evidence:** `skills/dev-cycle/SKILL.md:301`, `:321`, `:326-327`, `test/scripts/build-loop-orchestrator.bats:611-618`, `$S/logs/bats-other.out`

---

## Claim 31: "run `dev-cycle.sh --git-exec-baseline Q-NNN` with that ID through d6 from WT (one answer line, exit 0)."

**Location:** `skills/dev-cycle/SKILL.md:446`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** cycle-agent
**Scope:** Covers the mode's output shape. It does not establish the d6 wrapper's handling.

See claim 12.

**Evidence:** `scripts/dev-cycle.sh:233-238`, `$S/logs/bats-ges.out`

---

## Claim 32: Test name: "samples, loop worktrees and their relative-hooksPath hooks, and data-only keys are not changes"

**Location:** `test/scripts/git-exec-state.bats:86`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** reviewer
**Scope:** Covers a `.sample` hook, two added worktrees (inside and outside), two removed, a `./.githooks/` hooksPath, the local-path remote `./up.git` and a data-only key. It does not establish a nested repo or a hooks dir that is a symlink inside a worktree.

The test asserts `unchanged: ` with no `w2`, `w3` or `sample` (`:94-95`). It passes at HEAD and fails with the c0c5e0af lib on the `up.git` remote records (E3).

**Evidence:** `test/scripts/git-exec-state.bats:86-96`, `$S/logs/bats-ges.out`, `$S/logs/bats-old2.out`

---

## Claim 33: Test name: "secret values and URL key names never reach the output or the baseline"

**Location:** `test/scripts/git-exec-state.bats:97`
**Type:** Invariant
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** reviewer
**Scope:** Covers secrets in URL userinfo (in values, in key subsections, and through a relative `insteadOf` base with a repo at the path) in the output and the baseline. It does not establish secrets outside userinfo, which E5 A shows printed.

The test uses only `u:SECRET1@h`, `x-access-token:SECRET2@h` and `u:SECRET3@h` (`:98-104`). A token in a URL path or query that a relative base makes local is printed (claim 8). A more precise name: "secret URL userinfo and URL key names never reach the output or the baseline."

**Evidence:** `test/scripts/git-exec-state.bats:97-107`, `$S/logs/probe1.out` (section A)

---

## Claim 34: Commit 88bd68ab: "c0c5e0af's drop matched any depth under <worktree>/<relative hooksPath>, so a repo nested in a worktree's hooks dir hid its hooks. The drop now takes the dir and its entries only, as _snap_hooks lists them. The in/sub change case fails on c311217d and passes here."

**Location:** commit 88bd68ab message
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** reviewer
**Scope:** Covers the in/sub case at both commits. It does not establish other nesting shapes.

E2 (the c311217d lib) fails with `want in/sub/.git/hooks/pre-commit in: ## 7c...` (the "case 2" text in that log is the test's own `$i` diagnostic, not the case index). E1 (HEAD) passes. The depth-1 regex is `qr{\A\Q$w$_\E/+[^/]+\z}` (`scripts/lib/git-exec-state.sh:58`).

**Evidence:** `scripts/lib/git-exec-state.sh:58`, `test/scripts/git-exec-state.bats:74`, `$S/logs/bats-old.out`, `$S/logs/bats-ges.out`

---

## Claim 35: Commit 88bd68ab: "NOT checked reasons hide an @ part by the same /-segment rule as the records."

**Location:** commit 88bd68ab message (code at `scripts/lib/git-exec-state.sh:66`, `:72`)
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** reviewer
**Scope:** Covers the two regexes and their effect on a part with a space. It does not establish any realistic credential leak, since userinfo carries no raw spaces.

The two rules are not the same. Records use `$o =~ s{[^/\t ]*\@[^/\t ]*}{hn($&)}ge` (`:66`), which stops at `/`, tab and space. Reasons use `sed -E 's#[^/]*@[^/]*#(hidden)#g'` (`:72`), which stops at `/` only. At c311217d the reason rule was `[^/ ]*@[^/ ]*`, which had the same effect as the records' rule (`scan_vis` has already turned every tab into `?`). This commit changed the reasons to `[^/]*`, apparently against the pre-c311217d perl rule `[^/]*\@[^/]*`, so the two now differ. E5 C/D on the path `sp/a b@c d/r`: the reason printed `sp/(hidden)/r/hooks`, and the records printed `sp/a\ #492421bca8e35c97 d/r`. The conclusion still holds (no `@` run is shown in either), but the stated mechanism ("the same rule") does not. A reader who aligns one rule to "match" the other is misled about which rule each one is.

**Evidence:** `scripts/lib/git-exec-state.sh:66`, `:72`, `git show c311217d:scripts/lib/git-exec-state.sh` line 72, `$S/logs/probe1.out` (sections C, D)

---

## Claim 36: Commit c311217d: "GES_PERL now hashes an @ part in any field of the printed record. Tested with a bare repo at that path."

**Location:** commit c311217d message
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** reviewer
**Scope:** Covers every field (the C config path, the gitdir and commondir targets) for userinfo. It does not establish a part with a space (claim 22) or tokens without an `@` (claim 8).

The rewrite runs on `join("\t", @f)` (`scripts/lib/git-exec-state.sh:66`). E1 test 4 runs `git init -q --bare 'x/u:SECRET1@h/r'` and `run ! grep -q SECRET .git/cw-git-exec-state` (`test/scripts/git-exec-state.bats:99`, `:103`), and passes.

**Evidence:** `scripts/lib/git-exec-state.sh:66`, `test/scripts/git-exec-state.bats:97-107`, `$S/logs/bats-ges.out`

---

## Claim 37: Commit c311217d: "The worktree hook drop took a relative core.hooksPath from any config, so a relative global value hid main's absolute one into a loop worktree. It now uses main's own config's values when it has any. Tested."

**Location:** commit c311217d message
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** reviewer
**Scope:** Covers the in/h case. It does not establish main's hooksPath reached through an include.

The fix is `@lp = grep { $_->[1] eq "$ws/.git/config" } @hp; @hp = @lp if @lp` (`scripts/lib/git-exec-state.sh:41`). E3 (the c0c5e0af lib) fails with `want in/h/pre-commit`. E1 passes.

**Evidence:** `scripts/lib/git-exec-state.sh:41-42`, `test/scripts/git-exec-state.bats:76`, `$S/logs/bats-old2.out`, `$S/logs/bats-ges.out`

---

## Claim 38: Commit c311217d: "A local-path remote made every new loop worktree read as a change (the scan resolves it inside each); those per-worktree remote records are dropped. Tested."

**Location:** commit c311217d message
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** reviewer
**Scope:** Covers `./up.git` in a new worktree. It does not establish that a remote named in a config other than main's is excluded, since `@rr` collects values from every C record.

E3's test 2, with the c0c5e0af lib, shows `+ remote .../.worktrees/w2/./up.git  missing`. At HEAD the drop is `next if $f[1] eq "remote" && grep { ... $f[2] eq "$w$_" || $f[2] eq "$w$_.git" } @rr` (`scripts/lib/git-exec-state.sh:59`), and E1 test 3 passes.

**Evidence:** `scripts/lib/git-exec-state.sh:43`, `:59`, `$S/logs/bats-old2.out`, `$S/logs/bats-ges.out`

---

## Claim 39: Commit c0c5e0af: "A1: ges_run turns a non-zero subshell exit (set -u on a renamed scan local) into a NOT checked line, or a refuse baseline line, exit 0; all temp dirs live under its own. Tested with a renamed _snap_bytes."

**Location:** commit c0c5e0af message
**Type:** Error-handling / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** reviewer
**Scope:** Covers section mode. The refuse-baseline variant is untested (static: `:153`).

See claim 29. E1 test 6 shows the renamed `_snap_bytes` case.

**Evidence:** `scripts/lib/git-exec-state.sh:152-155`, `test/scripts/git-exec-state.bats:151-153`, `$S/logs/bats-ges.out`

---

## Claim 40: Commit c0c5e0af: "A2: F-path parts holding an @ are hashed and NOT checked reasons hide them, so a URL an insteadOf rule with a relative base made local leaks no userinfo. Tested."

**Location:** commit c0c5e0af message
**Type:** Behavioral / Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** reviewer
**Scope:** Covers the hashed F path (tested). It does not establish the reason hiding by test: no bats case produces a NOT checked reason under an `@` path. Probe E5 B shows that it works at HEAD.

The test covers the records only (`test/scripts/git-exec-state.bats:97-107`; no `(hidden)` assertion appears anywhere in the file — paraphrased, no quote available because the claim is about an absence). E5 B printed `.../repo/x/(hidden)/r/hooks???: Permission denied`. A more precise version: "the hashed F path is tested; the hidden reason is not."

**Evidence:** `scripts/lib/git-exec-state.sh:72`, `test/scripts/git-exec-state.bats:97-107`, `$S/logs/probe1.out` (section B)

---

## Claim 41: Commit c0c5e0af: "A3: only hooks under <worktree>/<relative core.hooksPath> are dropped for a standard loop worktree; an absolute hooksPath into one, or a bare remote in one, is now a change. Tested."

**Location:** commit c0c5e0af message
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** reviewer
**Scope:** Covers the in/h and in/u.git cases at HEAD. It does not establish their status at c0c5e0af itself (not run as a whole).

The `in/h/pre-commit` and `in/u.git/hooks` cases (`test/scripts/git-exec-state.bats:76-77`) pass in E1.

**Evidence:** `test/scripts/git-exec-state.bats:76-77`, `$S/logs/bats-ges.out`

---

## Claim 42: Commit a0585514: "A Dockerfile COPY of cc-exit-scan.sh broke decision-log row 71's invariant that no image COPY source is a host tool (pinned by cc-isolated-functions.bats) ... install_devcontainer now extracts the commit's two files into claude-home/devcontainer-config/, under the boundary manifest, which COPY claude-home/ puts at /opt/claude-workflows/devcontainer-config/. The release paste's check count follows GATE_CODE's two new paths (nine to eleven). Size trimmed to the 400-line cap"

**Location:** commit a0585514 message
**Type:** Architectural / Configuration / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** reviewer
**Scope:** Covers the row 71 test, the staging, the COPY line, the count and the size. It does not establish a built image.

The test asserts `"the image COPYs host tool $copied"` (`test/cc-isolated-functions.bats:1016-1042`, E4 ok). The Dockerfile copies with `COPY claude-home/ /opt/claude-workflows/` (`devcontainer-config/Dockerfile:508`) and has no other COPY of the scan (paraphrased — no quote available because the claim is about an absence, per grep). The code diff (excluding `docs/`) is 382+18 = 400 lines at a0585514 and 379+21 = 400 at 88bd68ab, which is at the cap, not over it (`git diff --numstat e9e38cce..<c> -- . ':!docs'`). The `workflows/pr-prep.md:96` rule reads "The gate fires above 400".

**Evidence:** `devcontainer-config/Dockerfile:508`, `devcontainer-config/install.sh:510-512`, `test/cc-isolated-functions.bats:1016-1042`, `workflows/pr-prep.md:86`, `:96`, `$S/logs/bats-other.out`

---

## Claim 43: Commit a7bc088a: "The Dockerfile copies the two scan files to /opt/claude-workflows/devcontainer-config/ (root-owned by the existing RUN)"

**Location:** commit a7bc088a message
**Type:** Architectural
**Verdict:** Stale
**Confidence:** High
**Verification mode:** static
**Legibility-target:** reviewer
**Scope:** Covers the final branch state. It does not establish what a7bc088a's tree held (true there, and superseded within the branch).

At 88bd68ab the Dockerfile holds only `COPY claude-home/ /opt/claude-workflows/` (`devcontainer-config/Dockerfile:508`). The files now arrive through `install.sh`'s staging (claim 42), which a0585514's message states. The destination and root ownership still hold.

**Evidence:** `devcontainer-config/Dockerfile:508`, `:525-528`

---

## Claim 44: Commit a7bc088a: "loads the scan by its physical path, adds the container's global config through the scan's _snap_config, drops standard linked-worktree records, and hashes every config value, URL-like key part and link target (perl Digest::SHA) before anything is printed or stored."

**Location:** commit a7bc088a message
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** reviewer
**Scope:** Covers the four mechanisms at HEAD. It does not establish hashing of path-borne tokens without an `@` (claim 8).

See claims 3, 6, 21 and 4a. `perl -e "$GES_PERL" ... > "$1.kept"` runs before `sort` and before any print or the baseline write (`scripts/lib/git-exec-state.sh:73`, `:149`).

**Evidence:** `scripts/lib/git-exec-state.sh:11`, `:21-32`, `:37-66`, `:73`, `:149`, `$S/logs/bats-ges.out`

---

## Claims Requiring Attention

### Incorrect
- **Claim 35** (commit 88bd68ab; `scripts/lib/git-exec-state.sh:66`, `:72`): the reason rule `[^/]*@[^/]*` is not the records' rule `[^/\t ]*\@[^/\t ]*`. This commit made them diverge (at c311217d they matched). Either align them, or reword the message and the rubric's C14 "Fixed" note.

### Stale
- **Claim 43** (commit a7bc088a): the Dockerfile COPY was replaced by `install.sh` staging in a0585514.

### Mostly Accurate
- **Claim 4b** (`docs/working/research-2026-12-07-git-exec-state-c2.md:46`): in records, only the space- or tab-delimited run of an `@` part is hashed.
- **Claim 8** (research doc `:88`, residuals): a token in a URL's path or query that a relative `insteadOf` base makes local prints in clear. "Tokens are safe" holds only for userinfo and values.
- **Claim 22** (`scripts/lib/git-exec-state.sh:35`, `:66`): "any path part with an @" should be "any space-delimited run with an @".
- **Claim 33** (`test/scripts/git-exec-state.bats:97`): the test name claims all secret values, but the test covers URL userinfo only.
- **Claim 40** (commit c0c5e0af A2): "Tested" covers the F path only. The `(hidden)` reason has no bats case (the probe shows it works).

### Unverifiable
- None.

## Goal-Alignment Note

The branch's goal is a digest section that flags new git exec state without running anything and without exposing secrets, built on the reviewed exit scan. The load-bearing claims hold under execution: the reads run nothing (claim 7), every failure path prints NOT checked (claims 25, 29), standard loop worktrees drop out at exact depth (claims 5, 21, 34, 37, 38), and the GATE_CODE copies and the release paste stay in step (claims 30, 42). The remaining gaps all concern the no-secret claim's wording or reach, not the exec-state detection:
1. One mechanism claim is wrong. Claim 35: the reason and record `@` rules differ, and this last commit caused the difference.
2. The secret guarantee is narrower than the test name and the residual list say. A path or query token is printed (claims 8, 33).
3. Two "Tested" statements cover less than they say (claim 40, and the baseline-mode death in claims 29 and 39).

None of these weakens H1 or H2. Gap 2 is the only one that changes what reaches a committed fyi entry, and it needs an unusual relative-base `insteadOf` rule.
