# Code Fact-Check Report

**Repository:** claude-workflows (worktree `/workspace/.worktrees/wt-2026-12-07-git-exec-state-c2`, branch `feat/git-exec-state-c2`)
**Commit:** c0c5e0af
**Replication:** k=3, run r2
**Scope:** full branch `git diff e9e38cce..HEAD` (HEAD c0c5e0af): code comments, `scripts/dev-cycle.sh` header and usage text, `skills/dev-cycle/SKILL.md` changed lines, the `devcontainer-config/install.sh` comment, `docs/working/research-2026-12-07-git-exec-state-c2.md`, and the messages of commits a7bc088a, a0585514 and c0c5e0af. `docs/reviews/` was read as context only.
**Checked:** 2026-12-07
**Total claims checked:** 56
**Summary:** 45 verified, 4 mostly accurate, 3 stale, 4 incorrect, 0 unverifiable

Hallucination pattern log (`docs/reviews/hallucination-patterns.md`, 7 entries) was read before checking. No claim below matches a logged pattern, and none of the Incorrect verdicts is a fabricated symbol, so the log is not updated.

Execution provenance: every executed command ran in `/workspace/.worktrees/wt-2026-12-07-git-exec-state-c2` (or a probe temp dir under the scratch root, named per claim). The brief confined scratch output to `/tmp/tmp.vyuElcJHiL/2026-12-07-git-exec-state-c2/fr2/` (below: `$S`), so captured output lives there, not under `docs/reviews/execution-logs/`. Logs: `$S/bats-ges.out` (`timeout 600 bats test/scripts/git-exec-state.bats`, exit 0, 2026-12-08T01:26:18Z to 01:26:40Z UTC, 8/8 ok); `$S/bats-pins.out` (`timeout 500 bats --filter "image-lag paths are GATE_CODE|GATE_CODE|step 0|install.sh stages" test/scripts/build-loop-orchestrator.bats test/cc-isolated-functions.bats`, exit 0, 01:28:04Z to 01:28:12Z, 9/9 ok); `$S/probe-A.out` (`timeout 300 bash $S/probe.sh $S/pA <worktree>`, exit 0, 01:27:23Z); `$S/probe-A2.out` (baseline write after probe A, exit 0, 01:28Z); `$S/probe-E.out` (`timeout 200 bash $S/probeE.sh`, exit 0, 01:28:57Z); `$S/probe-drop-defaults.out` (01:30:45Z); `$S/fp-grep.out` (01:29:03Z); `$S/timing.out` (two digest runs and a `find` count, 01:29Z to 01:30Z).

---

## Claim 1: "scripts/lib/git-exec-state.sh sources the exit scan from ../../devcontainer-config/, as in the repo."

**Location:** `devcontainer-config/install.sh:510`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the lib's lookup path and the staging that places the two files at `claude-home/devcontainer-config/`; does not establish the image build itself (the Dockerfile COPY and RUN run only at release).

The lib resolves the scan from its own physical directory two levels up: `GES_SCAN="$(cd -P -- "$(dirname -- "${BASH_SOURCE[0]}")/../.." 2>/dev/null && pwd -P)" && GES_SCAN="$GES_SCAN/devcontainer-config/cc-exit-scan.sh"` (`scripts/lib/git-exec-state.sh:11`). The installer stages scripts at `claude-home/scripts` (`assemble` extracts `CLAUDE_HOME_SRC`, which holds `scripts`, `devcontainer-config/install.sh:146`) and the two files beside it: `mkdir "$stage/claude-home/devcontainer-config" || exit 1` / `extract_commit "$STAGED_COMMIT" "$stage/claude-home/devcontainer-config" devcontainer-config/cc-exit-scan.sh devcontainer-config/cc-gitdir.sh` (`devcontainer-config/install.sh:511-512`). `extract_commit` moves each item to its basename: `mv "$dir/.extract/$item" "$dir/$(basename "$item")"` (`devcontainer-config/install.sh:294`, read through to `rm -rf "$dir/.extract"`). The staging tests ("install.sh stages the payload from the repo root", "...committed content only") pass and assert the two staged files.

**Evidence:** `devcontainer-config/install.sh:146`, `devcontainer-config/install.sh:268-296`, `devcontainer-config/install.sh:507-513`, `scripts/lib/git-exec-state.sh:11`, `test/cc-isolated-functions.bats:902`, `test/cc-isolated-functions.bats:921`, `$S/bats-pins.out`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 2: "Failure-pattern grep: `rg -n '^- \*\*FP-' docs/failure-patterns.md | rg -i '...'` matched 7 lines (FP-018, 030, 097, 106, 107, 119, 121), none on this design's subject"

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:5`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the count and IDs of the grep's matches at the base and at HEAD; does not establish the "none on this design's subject" judgment beyond reading the matched slugs (ipset, help output, auth, vacuous assertions).

Re-running the doc's exact pipeline over `git show e9e38cce:docs/failure-patterns.md` and over the HEAD file both print 7 lines: FP-018 `duplicate-ipset-add...`, FP-030 `help-output-splices...`, FP-097 `bare-headless-mode-ignores-oauth-token`, FP-106, FP-107, FP-119, FP-121 (`$S/fp-grep.out`).

**Evidence:** `docs/failure-patterns.md:160`, `docs/failure-patterns.md:172`, `docs/failure-patterns.md:239`, `docs/failure-patterns.md:248-249`, `docs/failure-patterns.md:261`, `docs/failure-patterns.md:263`, `$S/fp-grep.out`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 3: "`git_exec_snapshot` emits tab-separated F (file), C (config entry, value raw) and W (relative-path marker) records; `scan_diff` renders two snapshots' difference; `scan_std_worktrees` decides whether a difference is only standard worktrees (on-disk checks, no hash); `scan_vis` makes control bytes visible. It runs under `set -euo pipefail` in `cc-isolated.sh`, so it is `set -u` clean."

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:15`
**Type:** Architectural / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the record grammar, the four functions' roles and cc-isolated.sh's shell options; does not establish that every scan code path is exercised under `set -u` by some cc-isolated run.

The record grammar is documented at `devcontainer-config/cc-exit-scan.sh:172-176` (`F <kind> <path %q> <attrs>`, `C <config %q> <key> <value>`, `W <kind> <config or path %q>`) and produced, e.g., by `_snap+="C"$'\t'"$(printf '%q' "$f")"$'\t'"${key//$'\t'/?} ${t//$'\t'/?}"$'\n'` (`devcontainer-config/cc-exit-scan.sh:497`). `scan_vis() { LC_ALL=C tr -c '[:print:]\n' '?'; }` (`:1068-1070`). `scan_std_worktrees`'s header lists on-disk checks ("on disk P and worktrees/ are real dirs, P has no hooks, config...") and compares records, not a hash (`:1101-1124`). `cc-isolated.sh:79` is `set -euo pipefail`.

**Evidence:** `devcontainer-config/cc-exit-scan.sh:172-176`, `devcontainer-config/cc-exit-scan.sh:479-532`, `devcontainer-config/cc-exit-scan.sh:1064-1093`, `devcontainer-config/cc-exit-scan.sh:1101-1127`, `devcontainer-config/cc-isolated.sh:79`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 4: "`PAYLOAD` already stages `cc-exit-scan.sh` and `cc-gitdir.sh` into the config dir, which is the Docker build context (`devcontainer.json` `build.context`); `CLAUDE_HOME_SRC` entries become `/opt/claude-workflows/<basename>` and `link-claude-home.sh` links a fixed list of seven names."

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:16`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the PAYLOAD and CLAUDE_HOME_SRC lists, the build context key and link-claude-home.sh's ENTRIES; does not establish the runtime state of any existing container.

`PAYLOAD=(devcontainer.json Dockerfile init-firewall.sh cc-sni-proxy.py cc-isolated.sh cc-exit-scan.sh cc-gitdir.sh cc-push.sh cc-verify.sh link-claude-home.sh egress claude-home)` (`devcontainer-config/install.sh:121`); `"context": "${localEnv:CC_CONFIG_DIR}"` (`devcontainer-config/devcontainer.json:26`); `CLAUDE_HOME_SRC=(global-instructions/CLAUDE.md skills workflows guides patterns hooks scripts)` (`install.sh:146`), extracted by basename (Claim 1); `ENTRIES=(skills workflows guides patterns hooks scripts CLAUDE.md)` (`devcontainer-config/link-claude-home.sh:50`), seven names.

**Evidence:** `devcontainer-config/install.sh:121`, `devcontainer-config/install.sh:146`, `devcontainer-config/devcontainer.json:24-26`, `devcontainer-config/link-claude-home.sh:50`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 5: "`devcontainer-config/Dockerfile`: `COPY claude-home/ /opt/claude-workflows/`, then a RUN that makes the tree root-owned, dirs 0555, `.sh` 0555."

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:17`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the Dockerfile text; does not establish a built image's actual modes (the doc's host step checks that).

`COPY claude-home/ /opt/claude-workflows/` (`devcontainer-config/Dockerfile:508`); `chown -R root:root /opt/claude-workflows && find /opt/claude-workflows -type d -exec chmod 0555 {} + && ... -type f \( -name '*.sh' -o -name '*.py' \) -exec chmod 0555 {} +` (`Dockerfile:525-528`).

**Evidence:** `devcontainer-config/Dockerfile:508`, `devcontainer-config/Dockerfile:523-529`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 6: "`scripts/lib/dev-cycle-read.sh`: `git_harden` (GIT_CONFIG_GLOBAL=/dev/null, so the digest's git reads no global file), `GATE_CODE` and its two pinned copies in `skills/dev-cycle/SKILL.md` (tests in `test/scripts/build-loop-orchestrator.bats`), `check_answer`, `main_entry`, `FENCE_AWK`."

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:18`
**Type:** Reference / Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers git_harden's export and the two pin tests; does not establish anything about the other named helpers beyond their existence and use by the lib.

`export GIT_CONFIG_COUNT="$c" ... GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1 GIT_ALLOW_PROTOCOL=none` (`scripts/lib/dev-cycle-read.sh:370`). The two pin tests ("SKILL.md step 0.1's image-lag paths are GATE_CODE's..." and "SKILL.md's merge-entry slug rule quotes the lib's GATE_CODE...") pass (`$S/bats-pins.out`, ok 1 and ok 4).

**Evidence:** `scripts/lib/dev-cycle-read.sh:360-371`, `test/scripts/build-loop-orchestrator.bats:611-617`, `$S/bats-pins.out`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 7: "decision-log row 71 keeps host tools out of the boundary manifest and bars any COPY of one (pinned by `test/cc-isolated-functions.bats` 'every regular file in install.sh's PAYLOAD is hashed')"

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:30`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the row and the test's COPY assertion; does not establish that option B was actually built and refused (history not checked).

The test's comment: "no file the image COPYs may be a host tool", enforced by `if echo "$host" | grep -qx "${copied%/}"; then echo "the image COPYs host tool $copied"; return 1; fi` (`test/cc-isolated-functions.bats:1023`, `:1039-1041`). Row 71 moves `cc-exit-scan.sh`, `cc-gitdir.sh` and `cc-push.sh` into `host_tool_files()` (`docs/decisions/log.md:94`).

**Evidence:** `test/cc-isolated-functions.bats:1016-1045`, `docs/decisions/log.md:94`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 8: "J ... three lines in `install_devcontainer` ...; the files are then part of `claude-home`, which the boundary manifest hashes, so a scan change re-blesses and rebuilds the image; `COPY claude-home/` puts them at `/opt/claude-workflows/devcontainer-config/` ...; the bare-host install is untouched" and "The lib finds the scan at `<lib>/../../devcontainer-config/` by its physical path (`cd -P`), so a run through `~/.claude/scripts` ... cannot pick up a file a session wrote beside the link (tested)."

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:34-36`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the diff size, the manifest's claude-home walk, `install_claude_home`'s use of `CLAUDE_HOME_SRC` only, and the decoy test; does not establish a live re-bless (host step).

The diff adds exactly three lines to `install_devcontainer` (`devcontainer-config/install.sh:510-512`). `enforcement_files` ends with `if [ -d claude-home ]; then find claude-home \( -type f -o -type l \) | LC_ALL=C sort; fi` (`devcontainer-config/cc-isolated.sh:162`), hashed by `compute_manifest` (`:166-201`). `install_claude_home` stages through `assemble "$stage"`, which extracts only `CLAUDE_HOME_SRC` (paraphrased — no quote available because the call is ~94 lines into `install_claude_home` at `install.sh:819+`, found by grep). The bats decoy case ("a scan beside a link to scripts/ is never sourced") passes (`$S/bats-ges.out`, ok 6).

**Evidence:** `devcontainer-config/install.sh:507-513`, `devcontainer-config/install.sh:819-913`, `devcontainer-config/cc-isolated.sh:160-201`, `test/scripts/git-exec-state.bats:132-136`, `$S/bats-ges.out`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 9a: "Every C record's value becomes `#` and 16 hex of its sha256; a key's subsection prints only when it is plain (`[A-Za-z0-9._/-]`), so any URL, `@` or `:` in it is hashed ... W records' values and symlink targets are hashed too. ... The config file's own content hash is dropped from its F record"

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:46`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the C-value, key-subsection, W-field, link-target and config-hash rewrites in `GES_PERL`; does not cover the "path part holding an @" sentence (Claim 9b).

`sub nm { $_[0] =~ m{\A[A-Za-z0-9._/-]+\z} ? $_[0] : hn($_[0]) }` (`scripts/lib/git-exec-state.sh:40`); `$f[2] = "$k " . hn($v);` (`:66`); `elsif ($f[0] eq "W" && @f == 3) { $f[2] = hn($f[2]) }` (`:67`); `$f[3] =~ s/\Alink -> (.*) (file [0-9a-f]{16}|dir|other|dangling)\z/"link -> " . hn($1) . " $2"/se;` (`:62`); `$f[3] =~ s/(file(?: [0-7]+)?) [0-9a-f]{16}\z/$1/ if $f[1] eq "config" || $f[1] eq "include";` (`:63`). Test "secret values and URL key names never reach the output or the baseline" passes (`$S/bats-ges.out`, ok 4).

**Evidence:** `scripts/lib/git-exec-state.sh:37-69`, `test/scripts/git-exec-state.bats:97-107`, `$S/bats-ges.out`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 9b: "File paths stay readable, since they are what the owner acts on, except a path part holding an `@`: an `insteadOf` rule with a relative base turns a URL with userinfo into a local path (review pass 1), so that part is hashed"

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:46`
**Type:** Behavioral / Invariant
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every path-bearing field of the kept records; establishes that F-record paths are hashed but C-record config paths are not, and that the digest display still hides them; does not establish how often such a git dir would exist in practice.

Only the F record's path field is rewritten: `$f[2] =~ s{[^/]*\@[^/]*}{hn($&)}ge;` runs inside the `if ($f[0] eq "F" && @f == 4)` branch (`scripts/lib/git-exec-state.sh:60-63`). The C branch rewrites only the key and value: `elsif ($f[0] eq "C" && @f == 3) { my ($k, $v) = split / /, $f[2], 2; ... $f[2] = "$k " . hn($v); }` (`:64-66`); `$f[1]`, the config file's path, passes through. When the rewritten URL's local path is a git dir, the scan walks its `config` and emits C records carrying that path. Probe A (`$S/probe.sh`): `remote.origin.url=https://u:SECRETA@h/r`, `url.x/.insteadOf=https://`, `git init --bare 'x/u:SECRETA@h/r'`. The digest's 7c shows `remote .../repo/x/#92c8d1cc2318c571/r` with no SECRETA, because `scan_diff` uses the C path only as a sort key and `cut -f3-` drops it (`devcontainer-config/cc-exit-scan.sh:1089-1092`). But after `--git-exec-baseline` writes the baseline, `grep -n SECRETA .git/cw-git-exec-state` prints three lines, e.g. `C	.../repo/x/u:SECRETA@h/r/config	core.bare #b5bea41b6c623f7c` (`$S/probe-A2.out`). So the claim holds for F paths and the printed digest, not for the stored baseline. This also falls short of brief acceptance criterion 3 ("never appears in the output or the baseline"). The fix is to apply the same `@`-part rewrite to the C record's `$f[1]` (and, for completeness, to F `gitdir`/`commondir` attrs, which hold paths).

**Evidence:** `scripts/lib/git-exec-state.sh:60-66`, `devcontainer-config/cc-exit-scan.sh:497`, `devcontainer-config/cc-exit-scan.sh:1076-1093`, `$S/probe-A.out`, `$S/probe-A2.out`
**Legibility-target:** for-author

---

## Claim 10: "Which checkout to scan: the main checkout (the common dir's parent). ... A bare common dir is NOT checked (stated residual)."

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:50`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers `ges_snapshot`'s choice of checkout; does not establish behavior for a common dir named `.git` that is itself bare.

`c="$(ges_base)" && c="${c%/*}" && [[ -d "$c" ]] || ...` then `[[ "${c##*/}" == .git ]] && ws="${c%/.git}" || { GES_WHY="the common git dir is not a checkout's .git (a bare repository), so there is no checkout to scan"; return 1; }` (`scripts/lib/git-exec-state.sh:73-74`), with `ges_base` from `git rev-parse --path-format=absolute --git-common-dir` (`:83`).

**Evidence:** `scripts/lib/git-exec-state.sh:71-79`, `scripts/lib/git-exec-state.sh:83`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 11: "Loop worktrees: ... `<x>/worktrees/<n>` holds a `../..` commondir, no hooks dir, nothing else, and at most one `.git` file names it. A hooks dir missing under it, and the hooks under its working tree's relative `core.hooksPath` ... go too, which closes C1's R7. Pass 1 found the first rule ... also hid hooks main's config runs from there (an absolute hooksPath into a loop worktree, a bare remote in one); both are now changes (tested)."

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:51`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the perl filter and the three bats cases that exercise it; does not establish equivalence with every check `scan_std_worktrees` makes on disk (back-pointer contents are not records).

Candidate rule: `next unless defined $p && $f[3] =~ /\Afile [0-7]+ \Q$std\E\z/` with `$std = h16("../..\n")` (`scripts/lib/git-exec-state.sh:42-46`); acceptance: `next unless $part{$p}{c} && $part{$p}{h} && !$odd{$p} && @d <= 1;` (`:55`); hook drop limited to `<wt>/<rel>/`: `next if $f[1] =~ /\A(hooksdir|hook)\z/ && grep { my $w = $_; grep { index("$f[2]/", "$w$_/") == 0 } @rel } @wt;` (`:60`). Bats cases "in/h/pre-commit" (absolute hooksPath) and "in/u.git/hooks" (bare remote) in "each write git would act on is a change", and the relative-hooksPath case in test 3, pass (`$S/bats-ges.out`, ok 2 and ok 3).

**Evidence:** `scripts/lib/git-exec-state.sh:37-69`, `test/scripts/git-exec-state.bats:76-77`, `test/scripts/git-exec-state.bats:86-96`, `$S/bats-ges.out`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 12: "`ges_global` records `~/.gitconfig`, the XDG config and attributes through the scan's own `_snap_config`, under `git_exec_snapshot`'s locals. ... a renamed one kills `ges_run`'s subshell under `set -u`, and `ges_run` turns any non-zero exit into a NOT checked line (in baseline mode, `refuse baseline: the state was NOT checked: ...`), tested with a renamed local. Every temp dir lands under `ges_run`'s, so a death leaves none."

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:52`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers section mode (bats) and baseline mode (probe) under a renamed `_snap_bytes`, and an empty TMPDIR after digest runs; does not establish that every possible rename dies rather than silently changing output.

`ges_run() { ... d="$(mktemp -d)" ...; ( export TMPDIR="$d"; "$1" "$2" "$d" ) || rc=$?; rm -rf -- "$d"` / `[[ "$rc" -eq 0 ]] || echo "$w the check stopped before it finished (exit $rc)"; }` (`scripts/lib/git-exec-state.sh:157-159`). Probe B (copy of `scripts/` and `devcontainer-config/` with `_snap_bytes` renamed) printed exactly one stdout line, `refuse baseline: the state was NOT checked: the check stopped before it finished (exit 1)`, exit 0, empty stderr (`$S/probe-A.out`). Bats test 6 covers section mode. `ls -A "$TMPDIR"` after the digest and baseline runs was empty (`$S/probe-A.out`, `$S/probe-E.out`). Minor imprecision: the attributes file goes through `_snap_opt`, not `_snap_config` (see Claim 31).

**Evidence:** `scripts/lib/git-exec-state.sh:21-32`, `scripts/lib/git-exec-state.sh:156-159`, `test/scripts/git-exec-state.bats:151-153`, `$S/probe-A.out`, `$S/bats-ges.out`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 13: "Baseline mode, section wiring, skill lines and the answered-entry check: C1's, unchanged (reviewed there over three passes; its reds were all in the snapshot code this replaces)."

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:54`
**Type:** Staleness
**Verdict:** Stale
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the answered-entry case arm and section/baseline wiring versus C1 (363cb9e9); does not re-review C1's other lines.

C1 accepted a drop answer: `"keep $1"|"drop $1"|"done $1"|"unrecognized $1") ;;` (C1 `scripts/lib/git-exec-state.sh:230` at 363cb9e9, and the same at a7bc088a `:183`). Commit c0c5e0af changed it: `"keep $1"|"done $1"|"unrecognized $1") ;;` / `"drop $1") ges_refuse "$1 is answered drop, which does not accept the state"; return ;;` (`scripts/lib/git-exec-state.sh:136-137`), and wrapped both entry points in the new `ges_run` (`:156-159`; `scripts/dev-cycle.sh:238`, `:811`). The doc's own residuals line (`:76`) records the drop refusal, so this line was true at a7bc088a and is now out of date.

**Evidence:** `scripts/lib/git-exec-state.sh:133-140`, `scripts/lib/git-exec-state.sh:156-159`, `scripts/dev-cycle.sh:236-239`, `scripts/dev-cycle.sh:808-811`, `git show 363cb9e9:scripts/lib/git-exec-state.sh` line 230
**Legibility-target:** for-author

---

## Claim 14: "`GATE_CODE` += `^devcontainer-config/cc-(exit-scan|gitdir)\.sh$`, with its copies in `skills/dev-cycle/SKILL.md` (step 0.1's PATHS line and the release paste's check count, nine to eleven, which tests derive from PATHS; the merge-entry slug rule), the test literals and `build-loop.sh`'s header."

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:61`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the regex, its four copies and the count; does not establish the "no other skill text changes" clause beyond the diff of SKILL.md (which shows only these lines and the 7c lines).

`GATE_CODE='^scripts/(build-loop|d6|dev-cycle|questions)\.sh$|^scripts/lib/|^skills/dev-cycle/|^devcontainer-config/cc-(exit-scan|gitdir)\.sh$'` (`scripts/lib/dev-cycle-read.sh:1064`); the same literal at `skills/dev-cycle/SKILL.md:918` and in `test/scripts/build-loop-orchestrator.bats:614`; the paste reads `case "$n" in 11) ./devcontainer-config/install.sh;; *) echo "release refused: $n of 11 checks passed"` (`SKILL.md:321`). Pin tests pass (`$S/bats-pins.out`, ok 1, 2, 4).

**Evidence:** `scripts/lib/dev-cycle-read.sh:1064`, `skills/dev-cycle/SKILL.md:301`, `skills/dev-cycle/SKILL.md:321`, `skills/dev-cycle/SKILL.md:918`, `scripts/build-loop.sh:553-557`, `$S/bats-pins.out`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 15: Pre-mortem items 1-6: files missing → "NOT checked — devcontainer-config/cc-exit-scan.sh is missing beside scripts/" (tested); physical path and root-owned copy; GATE_CODE + boundary manifest + `Host-tool-tested:`; staging only in `install_devcontainer`; private-name drift → NOT checked (tested); "the snapshot runs something" tested with a planted hook, fsmonitor and filter.

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:66-71`
**Type:** Error-handling / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the six named mitigations as coded and tested; does not establish the image-side ownership live (release-time) or the full bypass enumeration.

Missing scan: `GES_WHY="devcontainer-config/${f##*/} is missing beside scripts/, not a regular file, or does not parse"` (`scripts/lib/git-exec-state.sh:15`), tested at `test/scripts/git-exec-state.bats:148-150`. Host-tool trailer: `host_tools='^devcontainer-config/(cc-exit-scan\.sh|cc-gitdir\.sh|cc-push\.sh|cc-verify\.sh)'` and `need+=("Host-tool-tested")` (`hooks/live-verify-gate.sh:124`, `:196`). Runs nothing: bats test 7 passes, and its control (`git status`) creates the marker. Config reads: `(cd / && git --no-pager config --file "$f" --no-includes --null --list)` (`devcontainer-config/cc-exit-scan.sh:488`).

**Evidence:** `scripts/lib/git-exec-state.sh:12-19`, `hooks/live-verify-gate.sh:124`, `hooks/live-verify-gate.sh:196`, `devcontainer-config/cc-exit-scan.sh:488`, `test/scripts/git-exec-state.bats:132-167`, `$S/bats-ges.out`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 16: Residuals: "an answer in prose is accepted (a `you: fyi` entry is answered `seen`, which the option rule reads as unrecognized) ... while `[2]`/`drop` refuses; value hashes are 64 unsalted bits ...; a removed `branch.*` entry counts as data ...; the scan has no time limit"

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:76`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the four named residual behaviors; does not establish the other listed residuals (window, `GIT_CONFIG_*`, symlinked `modules/`), which are statements of non-coverage.

`--check-answer` on `- **Answer:** seen` printed `unrecognized Q-001`; after changing it to `[2]` it printed `drop Q-001` and `--git-exec-baseline Q-001` printed `refuse baseline: Q-001 is answered drop, which does not accept the state`, exit 0 (`$S/probe-A.out`, `$S/probe-drop-defaults.out`). `sub h16 { substr(sha256_hex($_[0]), 0, 16) }` (`scripts/lib/git-exec-state.sh:39`): 16 hex = 64 bits, no salt. Removed branch entries: `($1 == "C" && $3 ~ /^branch\./ && !($0 in c))) ? "bd" : "bm"` (`:90`). No `timeout` appears in `devcontainer-config/cc-exit-scan.sh` or the lib (paraphrased — no quote available because the claim covers absence of code: `grep -n timeout` returned no lines).

**Evidence:** `scripts/lib/git-exec-state.sh:39`, `scripts/lib/git-exec-state.sh:85-91`, `scripts/lib/git-exec-state.sh:134-140`, `scripts/lib/dev-cycle-read.sh:1171-1181`, `$S/probe-A.out`, `$S/probe-drop-defaults.out`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 17a: "the full digest took 6 to 14 s on this checkout (warm cache, three measurements; the snapshot alone took 42 s cold, once, unreproduced)"

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:76`
**Type:** Performance
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers two warm runs of the full digest on the current `/workspace` checkout; does not establish the cold 42 s figure or the original three measurements.

`timeout 200 bash scripts/dev-cycle.sh` ran twice, rc 0, 4.4 s each (`$S/timing.out`), below the stated range. The order of magnitude (seconds, not minutes) holds; the range should read roughly "4 to 14 s" or carry a date. Timings depend on cache and load, so this is a qualifier, not a contradiction.

**Evidence:** `$S/timing.out`, `$S/digest-1.out`, `$S/digest-2.out`
**Legibility-target:** for-author

---

## Claim 17b: "about 85% of the walk is `external/`"

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:76`
**Type:** Performance
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers the share of filesystem entries under `/workspace` that sit in `external/`; does not establish the share of walk time.

`find -P /workspace | wc -l` = 515145, `find -P /workspace/external | wc -l` = 439197, 85.3% (`$S/timing.out`). The scan's walk is `_snap_find "$list" "$_snap_ws" -mindepth 2 -name .git` (`devcontainer-config/cc-exit-scan.sh:990`).

**Evidence:** `devcontainer-config/cc-exit-scan.sh:990`, `$S/timing.out`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 18: "`stat -c '%U:%G %a %n' /opt/claude-workflows/devcontainer-config/cc-exit-scan.sh ...` Expected: two lines, `root:root 555`."

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:84-88`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers what the Dockerfile's RUN sets for a staged `.sh` under `/opt/claude-workflows`; does not establish the released image (the paste is the live check).

`chown -R root:root /opt/claude-workflows` and `find /opt/claude-workflows -type f \( -name '*.sh' -o -name '*.py' \) -exec chmod 0555 {} +` (`devcontainer-config/Dockerfile:525-528`); the staged path follows from Claim 1.

**Evidence:** `devcontainer-config/Dockerfile:508`, `devcontainer-config/Dockerfile:523-529`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 19: "the gate's own code (the lib's GATE_CODE: scripts/build-loop.sh, d6.sh, dev-cycle.sh, questions.sh, anything under scripts/lib/ or skills/dev-cycle/, and devcontainer-config/cc-exit-scan.sh and cc-gitdir.sh)"

**Location:** `scripts/build-loop.sh:552-557`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the header's list against the regex; does not re-verify the merge-message behavior described in the surrounding header.

Matches `GATE_CODE` (`scripts/lib/dev-cycle-read.sh:1064`, quoted in Claim 14) alternative by alternative.

**Evidence:** `scripts/build-loop.sh:552-557`, `scripts/lib/dev-cycle-read.sh:1064`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 20: "--git-exec-baseline  write section 7c's baseline (lib/git-exec-state.sh; its only write) once Q-NNN is ANSWERED on the default branch with the current hash. One line, exit 0: "baseline written: HASH", "changed again: ..." or "refuse baseline: WHY"."

**Location:** `scripts/dev-cycle.sh:15`, `scripts/dev-cycle.sh:90-91`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the three output forms, one line and exit 0 on refuse (missing hash, open, drop, scan death), changed again and written; does not establish the output when bash itself fails to start.

Probes printed one line and exit 0 for each form: `refuse baseline: ... (exit 1)` on a scan death, `changed again: the state now hashes to a860d4..., not Q-001's aaaa...; file a new entry`, `refuse baseline: Q-001 is answered drop, ...`, `baseline written: a860d4...` (`$S/probe-A.out`, `$S/probe-A2.out`, `$S/probe-drop-defaults.out`); bats test 5 checks `refuse`/`changed again`/`baseline written` by whole-output match and that nothing else under `.git` or `$HOME` changes. The qualifier: "once Q-NNN is ANSWERED ... with the current hash" omits that an ANSWERED entry answered `drop` (`[2]`) is refused (`scripts/lib/git-exec-state.sh:137`); the precise version adds "and not answered drop".

**Evidence:** `scripts/dev-cycle.sh:145-146`, `scripts/dev-cycle.sh:236-239`, `scripts/lib/git-exec-state.sh:133-155`, `test/scripts/git-exec-state.bats:108-131`, `$S/probe-A.out`, `$S/probe-A2.out`, `$S/probe-drop-defaults.out`
**Legibility-target:** for-author

---

## Claim 21: "--check-brief, --check-branch, --check-answer and --git-exec-baseline need a default branch found by name (origin/HEAD, main or master): they read its commit."

**Location:** `scripts/dev-cycle.sh:92-93`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the guard; does not establish `resolve_main`'s own name resolution.

`if [[ "$CHECK" == --check-brief || "$CHECK" == --check-branch || "$CHECK" == --check-answer || "$CHECK" == --git-exec-baseline ]] && ! main_by_name; then echo "$CHECK needs a default branch (origin/HEAD, main or master); found none" >&2; exit 1` (`scripts/dev-cycle.sh:230-232`); the baseline reads `git cat-file blob "$MAIN_SHA:$f"` (`scripts/lib/git-exec-state.sh:143`).

**Evidence:** `scripts/dev-cycle.sh:225-232`, `scripts/lib/git-exec-state.sh:141-146`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 22: "Read-only but for --git-exec-baseline: writes nothing to the repo (one temp file and temp directories, removed on exit or after section 7c). Section 7c reads the main checkout's whole working tree (cc-exit-scan.sh's snapshot)."

**Location:** `scripts/dev-cycle.sh:109`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the 7c and baseline paths' writes and the temp cleanup observed after full digest runs; does not re-audit the pre-existing sections' read-only property.

`ges_run` removes its dir after the call (`rm -rf -- "$d"`, `scripts/lib/git-exec-state.sh:158`); the digest's existing temp file/dir are trapped (`trap 'rm -f -- "${qs_err:-/nonexistent}"; [[ -z "$GATE_TMP" ]] || rm -rf -- "$GATE_TMP"' EXIT`, `scripts/dev-cycle.sh:676`). With TMPDIR set to an empty dir, it stayed empty after the digest and baseline runs (`$S/probe-A.out`, `$S/probe-E.out`, and `$S/tmpd` after the two timing runs). The only repo write is `mv -f -- "$t" "$b"` in `ges_baseline` (`scripts/lib/git-exec-state.sh:153`). The whole-tree walk is `_snap_find "$list" "$_snap_ws" -mindepth 2 -name .git` (`devcontainer-config/cc-exit-scan.sh:990`).

**Evidence:** `scripts/dev-cycle.sh:676`, `scripts/lib/git-exec-state.sh:150-159`, `devcontainer-config/cc-exit-scan.sh:985-991`, `$S/probe-A.out`, `$S/probe-E.out`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 23: "Exit: 0 ... --git-exec-baseline's refusals too; 1 bad usage (for --git-exec-baseline, an argument that is not one Q-NNN), ... or no default branch (for the digest, --check-brief, --check-branch, --check-answer and --git-exec-baseline)"

**Location:** `scripts/dev-cycle.sh:110-112`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the parse check and refusal exits; does not establish every pre-existing exit path.

`--git-exec-baseline) CHECK="$1"; CHECK_ARGS=("${2:-}")` / `[[ $# -eq 2 && "${2:-}" =~ ^Q-[0-9]+$ ]] || { echo "$1 needs one Q-NNN" >&2; exit 1; }; break ;;` (`scripts/dev-cycle.sh:145-146`). Probe B3: `Q-001 extra` and `x` each printed `--git-exec-baseline needs one Q-NNN`, exit 1; refusals exit 0 (`$S/probe-A.out`).

**Evidence:** `scripts/dev-cycle.sh:137-148`, `$S/probe-A.out`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 24: "The check modes run here. --check-brief, --check-branch and --check-answer read the default branch's commit, so they need one found by name (origin/HEAD, main or master), not the current branch; the other modes do not use it."

**Location:** `scripts/dev-cycle.sh:226-229`
**Type:** Staleness
**Verdict:** Stale
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the comment against the guard directly under it; does not affect behavior.

The guard under the comment now also names `--git-exec-baseline` (`scripts/dev-cycle.sh:230`, quoted in Claim 21), and that mode reads main's commit (`git cat-file blob "$MAIN_SHA:$f"`, `scripts/lib/git-exec-state.sh:143`). The comment still lists three modes and says "the other modes do not use it", which now includes a mode that does. The header (`:92`) was updated; this inline comment was not.

**Evidence:** `scripts/dev-cycle.sh:226-232`, `scripts/lib/git-exec-state.sh:143`
**Legibility-target:** for-author

---

## Claim 25: "GES_LIB=... # section 7c and --git-exec-baseline; checked before use, as lib/migrations.sh"

**Location:** `scripts/dev-cycle.sh:233`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the parallel between `ges_ok` and the migrations block; does not establish that d6.sh checks the lib (it does not, as with migrations.sh).

`ges_ok() { [[ -f "$GES_LIB" && ! -L "$GES_LIB" ]] && bash -n -- "$GES_LIB" 2>/dev/null && source "$GES_LIB"; }` (`scripts/dev-cycle.sh:235`) mirrors `if [[ ! -f "$MIG_LIB" || -L "$MIG_LIB" ]]; ... elif ! bash -n -- "$MIG_LIB" 2>/dev/null; ... else source "$MIG_LIB"` (`:773-779`). Both call sites use it (`:237`, `:809`).

**Evidence:** `scripts/dev-cycle.sh:233-239`, `scripts/dev-cycle.sh:771-779`, `scripts/dev-cycle.sh:808-811`, `scripts/d6.sh:46-50`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 26: "# cc-exit-scan.sh's snapshot, values hashed, against --git-exec-baseline's baseline (lib/git-exec-state.sh's header)."

**Location:** `scripts/dev-cycle.sh:809`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the section's call chain; the hashing scope caveat is Claim 28b.

`else rec=0; ges_recorded && rec=1; ges_run ges_section "$rec" || true; fi` (`scripts/dev-cycle.sh:811`), and `ges_section` compares with `b="$(ges_base)"`, the file `ges_baseline` writes (`scripts/lib/git-exec-state.sh:98`, `:152-153`).

**Evidence:** `scripts/dev-cycle.sh:808-811`, `scripts/lib/git-exec-state.sh:95-119`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 27: "devcontainer-config/cc-exit-scan.sh and cc-gitdir.sh because the digest's section 7c sources them (lib/git-exec-state.sh). All reach a session only from a release"

**Location:** `scripts/lib/dev-cycle-read.sh:1059-1061`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the sourcing chain and the image staging path; does not establish the floor's other rules.

`source "$GES_SCAN"` (`scripts/lib/git-exec-state.sh:18`); the scan sources `cc-gitdir.sh` from its own directory (`source "$(dirname -- "$(readlink -f -- "${BASH_SOURCE[0]}")")/cc-gitdir.sh"`, `devcontainer-config/cc-exit-scan.sh:12`). In a session the lib's copy is the image's, staged by `install.sh` (Claim 1). `build-loop.sh`'s header repeats the list (Claim 19).

**Evidence:** `scripts/lib/dev-cycle-read.sh:1056-1064`, `scripts/lib/git-exec-state.sh:12-19`, `devcontainer-config/cc-exit-scan.sh:10-12`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 28a: "cc-exit-scan.sh's git_exec_snapshot of the main checkout (the image's copy, which install.sh stages into claude-home/) and this container's global config (ges_global), standard worktrees dropped, values ... hashed ..., against a baseline in the common git dir that only ges_baseline writes. The reads run nothing (H1); a failed read, or a death in the scan, is "NOT checked — WHY" (H2). ... Caller: dev-cycle.sh after git_harden; uses check_answer, main_entry, FENCE_AWK, rawfile and MAIN_SHA"

**Location:** `scripts/lib/git-exec-state.sh:3-8`
**Type:** Architectural / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each listed property except the "path parts with an @" clause (Claim 28b); H1 is covered for the planted hook, fsmonitor and filter of bats test 7, not every exec-capable key.

Only `ges_baseline` writes `$b` (`{ echo "$GES_HDR"; cat -- "$2/now"; } > "$t" && mv -f -- "$t" "$b"`, `:153`); `ges_section` only reads it. The named helpers are all used: `check_answer` (`:134`), `main_entry` (`:142`), `FENCE_AWK` and `MAIN_SHA` (`:143`), `rawfile` (`:121`). Bats tests 1-8 pass, including the H1 marker test and the NOT checked cases; the death case is also shown for baseline mode in Claim 12.

**Evidence:** `scripts/lib/git-exec-state.sh:3-8`, `scripts/lib/git-exec-state.sh:95-159`, `test/scripts/git-exec-state.bats:132-167`, `$S/bats-ges.out`, `$S/probe-A.out`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 28b: "values and path parts with an @ hashed (GES_PERL: a URL can hold a token)"

**Location:** `scripts/lib/git-exec-state.sh:5-6`
**Type:** Invariant
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every path-bearing field written to the baseline; establishes that C records' config-path field keeps `@` parts in plain text (the printed digest does not show that field); does not establish a leak in the printed digest.

Same defect as Claim 9b: the `@`-part rewrite applies only in the F branch (`$f[2] =~ s{[^/]*\@[^/]*}{hn($&)}ge;`, `:63`), and the C branch leaves `$f[1]` intact (`:64-66`). Probe A2 found `u:SECRETA@h` three times in `.git/cw-git-exec-state` (`$S/probe-A2.out`). The trigger needs a git dir at the rewritten path (here created by `git init --bare 'x/u:SECRETA@h/r'`), so realistic exposure is small, and the baseline sits in the same `.git` as the config that already holds the URL. But the header, read as "no path part with an @ is stored in plain text", misleads.

**Evidence:** `scripts/lib/git-exec-state.sh:60-66`, `$S/probe-A2.out`
**Legibility-target:** for-author

---

## Claim 29: "By physical path: run through a link to scripts/, a logical ../.. names a dir a session can write."

**Location:** `scripts/lib/git-exec-state.sh:10`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the `cd -P` resolution and the decoy test; does not establish behavior when the lib itself is reached by a hard link.

`GES_SCAN="$(cd -P -- "$(dirname -- "${BASH_SOURCE[0]}")/../.." 2>/dev/null && pwd -P)"` (`:11`). Bats test 6 links `scripts` from a dir holding a decoy `devcontainer-config/cc-exit-scan.sh`; the decoy's marker is not created, and the section still runs (`$S/bats-ges.out`, ok 6).

**Evidence:** `scripts/lib/git-exec-state.sh:10-11`, `test/scripts/git-exec-state.bats:133-136`, `$S/bats-ges.out`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 30: "ges_load() {  # source the scan and the helper it sources (cc-gitdir.sh)"

**Location:** `scripts/lib/git-exec-state.sh:12`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the pre-checks and the source; does not establish that `cc-gitdir.sh` is sourced from the checked path when `GES_SCAN` is not physical (it always is, Claim 29).

Both files are checked (`for f in "$GES_SCAN" "${GES_SCAN%/*}/cc-gitdir.sh"; do [[ -f "$f" && ! -L "$f" ]] && bash -n -- "$f" ...`, `:14-16`), then `source "$GES_SCAN" && declare -F git_exec_snapshot _snap_config _snap_opt scan_diff scan_vis` (`:18`). The scan sources `cc-gitdir.sh` from `dirname (readlink -f scan)` (`devcontainer-config/cc-exit-scan.sh:12`), which is the checked directory.

**Evidence:** `scripts/lib/git-exec-state.sh:12-19`, `devcontainer-config/cc-exit-scan.sh:10-12`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 31: "ges_global WS: ~/.gitconfig, XDG git/config and git/attributes (hardened git reads none) via the scan's _snap_config, under the locals it reads (a renamed one dies: ges_run)."

**Location:** `scripts/lib/git-exec-state.sh:20`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the three files, the hardening overrides and the death path; does not establish that every scan local `_snap_config` can reach is declared (those assigned before being read, such as `_snap_rhs`, need none).

The two config files go through `_snap_config` (`if [[ -f "$f" ]]; then _snap_config "$f" "$1" ...`, `:28`), but the attributes file goes through `_snap_opt attributes "$xdg/git/attributes"` (`:30`), an F record with no parse. "Hardened git reads none": `GIT_CONFIG_GLOBAL=/dev/null` (`dev-cycle-read.sh:370`) and `core.attributesFile=/dev/null` in `HARDEN` (`:360`). Probe E (a global `remote.g.url` naming a bare repo inside the checkout with a relative `core.hooksPath`, plus a global insteadOf rule) ran without a death and walked `up.git/hk` (`$S/probe-E.out`). The precise version: "config files via `_snap_config`, the attributes file via `_snap_opt`".

**Evidence:** `scripts/lib/git-exec-state.sh:20-32`, `scripts/lib/dev-cycle-read.sh:360`, `scripts/lib/dev-cycle-read.sh:370`, `$S/probe-E.out`
**Legibility-target:** for-author

---

## Claim 32a: "<x>/worktrees/<n> (plain bytes) is in git's layout when it holds a "../.." commondir, no hooks dir and nothing else, and at most one .git file names it: its records, hooks dirs missing below it and hooks under its working tree's relative core.hooksPath go."

**Location:** `scripts/lib/git-exec-state.sh:33-35`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the perl rule as a record filter; does not establish that `@rel` is limited to the main checkout's config (it collects relative `core.hookspath` values from every C record).

See Claim 11 for the quoted code. Bats tests 1, 3 and 5 show standard worktrees (inside and outside the checkout) produce no change, and test 2 shows their non-standard variants do.

**Evidence:** `scripts/lib/git-exec-state.sh:37-69`, `test/scripts/git-exec-state.bats:37-96`, `$S/bats-ges.out`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 32b: "Values, URL-like key parts, path parts with an @ and link targets become "#" and 16 hex of their sha256."

**Location:** `scripts/lib/git-exec-state.sh:35`
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers which fields the rewrite reaches; values, key parts and link targets are hashed as stated, while "path parts with an @" holds for F-record paths only.

C-record config paths keep `@` parts (Claim 9b, `$S/probe-A2.out`). The rest holds: key parts `nm` (`:40`, `:65`), values (`:66`), link targets (`:62`), W fields (`:67`).

**Evidence:** `scripts/lib/git-exec-state.sh:60-67`, `$S/probe-A2.out`
**Legibility-target:** for-author

---

## Claim 33: "ges_snapshot OUT: the kept records, sorted, into OUT; 1 with GES_WHY on a read failure."

**Location:** `scripts/lib/git-exec-state.sh:70`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the sort, the failure branches and the `(hidden)` masking of `@` parts in reasons; does not establish masking of an `@`-free secret in a reason.

`perl -e "$GES_PERL" ... > "$1.kept" && LC_ALL=C sort -u -- "$1.kept" > "$1"` (`:77`); read failures set `GES_WHY="$(tail -n1 -- "$1.why" | scan_vis | sed -E 's#[^/ ]*@[^/ ]*#(hidden)#g')"` (`:76`). Bats test 6 shows the reasons (`could not read config $HOME/g.inc`, `cannot enter $R/.git/hooks`).

**Evidence:** `scripts/lib/git-exec-state.sh:70-79`, `test/scripts/git-exec-state.bats:137-147`, `$S/bats-ges.out`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 34: "Data-only keys (IDE branch metadata git never runs): a digest line only, and outside the hash."

**Location:** `scripts/lib/git-exec-state.sh:80`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the three allowlisted keys in hash and comparison; does not establish whether other IDE keys exist that should be listed.

`ges_hash() { awk -v re="$GES_ALLOW" '$0 !~ re' "$1" | sha256sum | cut -c1-64; }` (`:82`); `ges_split` routes them to `cd`/`bd`, printed under "Data-only keys changed (no entry):" (`:117`). Bats test 3 (`unchanged` plus a data-only line) and test 5 (`github-pr-base-branch` keeps the acknowledged hash) pass.

**Evidence:** `scripts/lib/git-exec-state.sh:80-91`, `scripts/lib/git-exec-state.sh:117`, `test/scripts/git-exec-state.bats:92-94`, `test/scripts/git-exec-state.bats:124-129`, `$S/bats-ges.out`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 35: "ges_split CUR BASE DIR: DIR/cm and cd, the current records off and on the allowlist; bm and bd, the baseline's (header dropped), where a removed branch.* entry is data too."

**Location:** `scripts/lib/git-exec-state.sh:84`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the awk routing; does not establish the case of an empty CUR file (the snapshot always holds records).

`FILENAME == ARGV[1] { c[$0] = 1; print > (d "/" ($0 ~ re ? "cd" : "cm")); next }` / `FNR == 1 { next }` / `{ print > (d "/" (($0 ~ re || ($1 == "C" && $3 ~ /^branch\./ && !($0 in c))) ? "bd" : "bm")) }` (`:88-90`).

**Evidence:** `scripts/lib/git-exec-state.sh:85-91`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 36: "ges_section RECORDED DIR: the section; RECORDED 1 (a record holds a hash line) makes a missing baseline a change."

**Location:** `scripts/lib/git-exec-state.sh:94`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the missing-baseline branch; does not establish `ges_recorded`'s handling of a symlinked cycle record beyond `rawfile`.

`if [[ ! -e "$b" && ! -L "$b" && "$1" == 1 ]]; then echo "changed: the baseline (cw-git-exec-state in the common git dir) is missing, but a cycle record holds a hash line, so this is not a first run."` (`:99-100`). Bats test 5's first assertion passes.

**Evidence:** `scripts/lib/git-exec-state.sh:95-106`, `test/scripts/git-exec-state.bats:110-111`, `$S/bats-ges.out`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 37: "no baseline: the first run in this repository. What git reads to decide what to run, outside git's defaults and the data-only keys (values hashed):"

**Location:** `scripts/lib/git-exec-state.sh:103`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the first-run listing filter; does not affect the hash or later comparisons, which keep these records.

The filter is by key name, whatever the value: `GES_DEFAULTS='^ +\+ core\.(repositoryformatversion|filemode|bare|logallrefupdates|ignorecase|precomposeunicode|symlinks) '` applied with `grep -vE` (`:93`, `:104`). With `core.symlinks=false` and `core.logallrefupdates=false` set (non-default for Linux git), the first-run listing showed no `core.` line (`$S/probe-drop-defaults.out`). The precise version: "outside the keys `git init` writes".

**Evidence:** `scripts/lib/git-exec-state.sh:93`, `scripts/lib/git-exec-state.sh:101-104`, `$S/probe-drop-defaults.out`
**Legibility-target:** for-author

---

## Claim 38: "# Fail closed: a comparison that did not complete never reads as "unchanged"."

**Location:** `scripts/lib/git-exec-state.sh:109`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a failed split and a failed `cmp`; does not establish behavior for a partial write that awk reports as success.

`ges_split "$s" "$b" "$D" || { echo "$GES_NC the records could not be compared with the baseline"; return 0; }` (`:110`); a `cmp -s` error is non-zero and goes to the `changed:` branch (`:111-116`). Bats test 8 (awk failing on the split program) prints NOT checked and no `unchanged`.

**Evidence:** `scripts/lib/git-exec-state.sh:107-118`, `test/scripts/git-exec-state.bats:168-176`, `$S/bats-ges.out`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 39: "# 0 when a plain cycle record (rawfile: the reader lib) holds a hash line."

**Location:** `scripts/lib/git-exec-state.sh:120`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the glob and match; does not establish `rawfile`'s own rules.

`for f in docs/working/cycles/cycle-*.md; do rawfile "$f" && grep -qE "$GES_HASHLINE [0-9a-f]{64}([^0-9a-f]|\$)" -- "$f" && return 0; done; return 1;` (`:121`).

**Evidence:** `scripts/lib/git-exec-state.sh:120-121`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 40: "# The hash lines in entry ID's body, outside fences (FENCE_AWK); the heading rule copies ANSWER_AWK's."

**Location:** `scripts/lib/git-exec-state.sh:122`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the heading match expression; does not establish identical duplicate-heading handling (check_answer refuses duplicates before this runs).

`inside = (h == id || index(h, id " ") == 1 || index(h, id "\t") == 1)` (`:127`) matches `return h == id || index(h, id " ") == 1 || index(h, id "\t") == 1` in `ANSWER_AWK` (`scripts/lib/dev-cycle-read.sh:1189`).

**Evidence:** `scripts/lib/git-exec-state.sh:124-129`, `scripts/lib/dev-cycle-read.sh:1185-1196`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 41: "ges_baseline ID DIR: write the baseline only when entry ID is ANSWERED on main's commit (check_answer refuses a malformed or duplicated entry) and its one hash line is the current hash. One line, exit 0: written, changed again, or refuse." and "# an fyi answer ("seen") reads unrecognized"

**Location:** `scripts/lib/git-exec-state.sh:130-136`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the necessary conditions and the output forms; "only when" lists necessary conditions, so the extra drop refusal (`:137`) does not contradict it.

`check_answer` prints `skip ID: more than one entry with this heading in F` for duplicates (`scripts/lib/dev-cycle-read.sh:1422`) and the open-with-file-answer form `"$fr $a from $src"` only when the heading status is open (`:1471`), which `ges_baseline` refuses (`:138`). `--check-answer` on a `seen` answer printed `unrecognized Q-001` (`$S/probe-A.out`). Output forms: Claim 20.

**Evidence:** `scripts/lib/git-exec-state.sh:130-155`, `scripts/lib/dev-cycle-read.sh:1406-1471`, `$S/probe-A.out`, `$S/probe-drop-defaults.out`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 42: "ges_run FUNCTION ARG: FUNCTION ARG TMPDIR in a subshell (the scan's names stay there), all temp dirs under it; both return 0, so non-zero is a death (set -u): NOT checked."

**Location:** `scripts/lib/git-exec-state.sh:156`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every return path of `ges_section` and `ges_baseline` (each ends in `return 0`, a bare `return` after an `echo`, or a final `echo`) and the death case; the baseline's own temp file is created in the common git dir by an explicit template, not under TMPDIR (it is a file, not a dir).

Read whole: every `ges_section` exit is `return 0` or the final `echo; echo "$GES_HASHLINE $h"` (`:97-119`); every `ges_baseline` exit is `ges_refuse ...; return`, an `echo ...; return`, or the final `echo "baseline written: $h"` (`:133-155`). Because the subshell runs on the left of `||`, `set -e` is ignored inside it, so only `set -u` (or an explicit exit) ends it early. Death output is shown in Claim 12.

**Evidence:** `scripts/lib/git-exec-state.sh:95-159`, `$S/probe-A.out`, `$S/bats-ges.out`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 43: "PATHS being GATE_CODE's (a test pins the line): `scripts/build-loop.sh ... skills/dev-cycle/ devcontainer-config/cc-exit-scan.sh devcontainer-config/cc-gitdir.sh`"

**Location:** `skills/dev-cycle/SKILL.md:297-301`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the PATHS line and its pin; does not establish the image-lag step's behavior.

The pin test checks the line once and that each path matches GATE_CODE (`for p in $P; do [[ "$p" =~ $g || "${p}x" =~ $g ]] ...`, `test/scripts/build-loop-orchestrator.bats:616`) and passes (`$S/bats-pins.out`, ok 1).

**Evidence:** `skills/dev-cycle/SKILL.md:301`, `test/scripts/build-loop-orchestrator.bats:611-617`, `$S/bats-pins.out`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 44: "the installer runs only after all eleven checks counted (the `cd`, the tip, PATHS' eight and the installer)"

**Location:** `skills/dev-cycle/SKILL.md:321`, `skills/dev-cycle/SKILL.md:326-327`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the arithmetic and the paste's `case`; does not run the paste on a host.

1 (`cd`) + 1 (tip) + 8 (PATHS: four scripts, `scripts/lib/`, `skills/dev-cycle/`, two scan files) + 1 (`devcontainer-config/install.sh`) = 11, matching `case "$n" in 11) ./devcontainer-config/install.sh;;` (`SKILL.md:321`). The release-paste test (ok 2) and the wording test pass (`$S/bats-pins.out`).

**Evidence:** `skills/dev-cycle/SKILL.md:321`, `skills/dev-cycle/SKILL.md:326-327`, `test/scripts/build-loop-orchestrator.bats:756-760`, `$S/bats-pins.out`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 45: "7c git exec state (below)" and "Section 7c (once the image's digest has it): on "changed" or "no baseline", if an entry carrying its `Git exec state hash:` line is ANSWERED on main, run `dev-cycle.sh --git-exec-baseline Q-NNN` with that ID through d6 from WT (one answer line, exit 0). ... a `refuse baseline:` line is an agent work item. Copy section 7c's `Git exec state hash:` line, or its NOT checked line, into the record below `Main at:`"

**Location:** `skills/dev-cycle/SKILL.md:445-448`
**Type:** Architectural / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the strings the skill names, d6's acceptance of the call from a linked worktree and the one-line/exit-0 contract; does not judge the routing guidance itself.

d6 accepts `dev-cycle.sh` with any arguments and refuses only the main worktree for it (`[[ ! "$gd" -ef "$cm" ]] || no "the current directory is in the main worktree ..."`, `scripts/d6.sh:66`), then `exec ... bash "$D6_OPT/scripts/$s" "$@"` (`:75`). The named strings exist: `"## 7c. Git exec state"` (`scripts/dev-cycle.sh:808`), `GES_HASHLINE='Git exec state hash:'` (`scripts/lib/git-exec-state.sh:9`), `refuse baseline:` (`:132`), `changed again:` (`:151`). One line, exit 0: Claim 20. `ges_recorded` reads the copied hash line from cycle records (Claim 39).

**Evidence:** `skills/dev-cycle/SKILL.md:445-448`, `scripts/d6.sh:58-75`, `scripts/dev-cycle.sh:808-811`, `scripts/lib/git-exec-state.sh:9`, `scripts/lib/git-exec-state.sh:121`, `$S/probe-A.out`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 46: "matches the lib's GATE_CODE (a test holds this copy to it ...): `^scripts/(build-loop|d6|dev-cycle|questions)\.sh$|^scripts/lib/|^skills/dev-cycle/|^devcontainer-config/cc-(exit-scan|gitdir)\.sh$`"

**Location:** `skills/dev-cycle/SKILL.md:916-918`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the literal copy; does not establish `--approved`'s heading check.

Byte-identical to `scripts/lib/dev-cycle-read.sh:1064`; the merge-entry slug rule test passes (`$S/bats-pins.out`, ok 4).

**Evidence:** `skills/dev-cycle/SKILL.md:918`, `scripts/lib/dev-cycle-read.sh:1064`, `$S/bats-pins.out`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 47: Commit c0c5e0af, A1: "`ges_run` turns a non-zero subshell exit (set -u on a renamed scan local) into a NOT checked line, or a refuse baseline line, exit 0; all temp dirs live under its own. Tested with a renamed _snap_bytes."

**Location:** commit `c0c5e0af` message
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers both modes (bats for the section, probe for baseline mode); the branch's test covers only section mode.

See Claim 12 (`scripts/lib/git-exec-state.sh:156-159`, `$S/probe-A.out`, `test/scripts/git-exec-state.bats:151-153`).

**Evidence:** `scripts/lib/git-exec-state.sh:156-159`, `test/scripts/git-exec-state.bats:151-153`, `$S/probe-A.out`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 48: Commit c0c5e0af, A2: "F-path parts holding an @ are hashed and NOT checked reasons hide them, so a URL an insteadOf rule with a relative base made local leaks no userinfo. Tested."

**Location:** commit `c0c5e0af` message
**Type:** Behavioral / Invariant
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** The mechanism (F paths hashed, reasons masked) is right; the conclusion "leaks no userinfo" fails for the stored baseline when the made-local path is a git dir. The printed digest does not leak.

The test (`test/scripts/git-exec-state.bats:99`) has no git dir at the rewritten path, so no C records carry it. With one present, the baseline holds `.../x/u:SECRETA@h/r/config` three times (`$S/probe-A2.out`; mechanism in Claim 9b, `scripts/lib/git-exec-state.sh:63-66`).

**Evidence:** `scripts/lib/git-exec-state.sh:60-66`, `test/scripts/git-exec-state.bats:97-107`, `$S/probe-A2.out`
**Legibility-target:** for-author

---

## Claim 49: Commit c0c5e0af, A3/A4/A6 and Notes: "only hooks under <worktree>/<relative core.hooksPath> are dropped ...; an absolute hooksPath into one, or a bare remote in one, is now a change. Tested." / "a drop answer refuses the baseline." / "/workspace comes from GIT_EXIT_SCAN_CONTAINER_WS." / "prose answers stay accepted (fyi entries are answered "seen")"

**Location:** commit `c0c5e0af` message
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the four statements; the deferrals named in Notes are plans, not checked.

A3: Claim 11. A4: probe printed `refuse baseline: Q-001 is answered drop, ...` (`$S/probe-drop-defaults.out`). A6: `perl -e "$GES_PERL" "$ws" "$GIT_EXIT_SCAN_CONTAINER_WS"` (`scripts/lib/git-exec-state.sh:77`) with `GIT_EXIT_SCAN_CONTAINER_WS=/workspace` in the scan (`devcontainer-config/cc-exit-scan.sh:1098`). Prose answers: Claim 16.

**Evidence:** `scripts/lib/git-exec-state.sh:77`, `scripts/lib/git-exec-state.sh:136-137`, `devcontainer-config/cc-exit-scan.sh:1098`, `$S/probe-drop-defaults.out`, `$S/bats-ges.out`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 50: Commit a0585514: "A Dockerfile COPY of cc-exit-scan.sh broke decision-log row 71's invariant that no image COPY source is a host tool (pinned by cc-isolated-functions.bats) ... install_devcontainer now extracts the commit's two files into claude-home/devcontainer-config/, under the boundary manifest, which COPY claude-home/ puts at /opt/claude-workflows/devcontainer-config/. The release paste's check count follows GATE_CODE's two new paths (nine to eleven). Size trimmed to the 400-line cap"

**Location:** commit `a0585514` message
**Type:** Reference / Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the invariant's test, the staging, the count and the size; does not cover the `Live-verified: no` host step.

Row 71 pin: Claim 7. Staging and manifest: Claims 1 and 8. Count: Claim 44. Size: pr-prep step 1a's pathspec (excluding `docs/`, `runs/`, `test/skills/*/output/`) counts `e9e38cce..a0585514` at exactly 400 changed lines (and 400 at c0c5e0af), at the cap and not over it (paraphrased — no quote available because the number comes from `git diff --numstat` output summed by awk, run in the worktree, not from a source line).

**Evidence:** `test/cc-isolated-functions.bats:1016-1045`, `devcontainer-config/install.sh:510-512`, `devcontainer-config/cc-isolated.sh:162`, `workflows/pr-prep.md:86-96`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 51a: Commit a7bc088a: "The Dockerfile copies the two scan files to /opt/claude-workflows/devcontainer-config/ (root-owned by the existing RUN)"

**Location:** commit `a7bc088a` message
**Type:** Staleness
**Verdict:** Stale
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the delivery mechanism at HEAD; the commit message cannot change without a rebase (rubric C2, Won't-Fix).

At HEAD the Dockerfile has no COPY of the scan files (its only `claude-home` COPY is `COPY claude-home/ /opt/claude-workflows/`, `devcontainer-config/Dockerfile:508`); `install.sh` stages them instead (`devcontainer-config/install.sh:510-512`), as a0585514's message records.

**Evidence:** `devcontainer-config/Dockerfile:499-508`, `devcontainer-config/install.sh:510-512`
**Legibility-target:** for-author

---

## Claim 51b: Commit a7bc088a: "scripts/lib/git-exec-state.sh loads the scan by its physical path, adds the container's global config through the scan's _snap_config, drops standard linked-worktree records, and hashes every config value, URL-like key part and link target (perl Digest::SHA) before anything is printed or stored. ... GATE_CODE names them, with its pinned copies in the skill and test."

**Location:** commit `a7bc088a` message
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the named fields at HEAD; the message makes no claim about `@` path parts (see Claims 9b, 28b).

`use Digest::SHA qw(sha256_hex);` (`scripts/lib/git-exec-state.sh:37`); the rest is Claims 9a, 11, 12, 14 and 29.

**Evidence:** `scripts/lib/git-exec-state.sh:11`, `scripts/lib/git-exec-state.sh:21-32`, `scripts/lib/git-exec-state.sh:37-69`, `$S/bats-ges.out`
**Legibility-target:** for-orchestrator-synthesis

---

## Claims Requiring Attention

### Incorrect
- **Claim 9b** (`docs/working/research-2026-12-07-git-exec-state-c2.md:46`): "a path part holding an @ ... is hashed": true for F-record paths, but C records keep their config path's `@` part, so a token-bearing path reaches the stored baseline when the made-local path is a git dir. Hash `$f[1]` of C records too, or narrow the sentence.
- **Claim 28b** (`scripts/lib/git-exec-state.sh:5-6`): the same defect in the lib header's "values and path parts with an @ hashed".
- **Claim 32b** (`scripts/lib/git-exec-state.sh:35`): the same in the GES_PERL comment's field list.
- **Claim 48** (commit `c0c5e0af`, A2): "leaks no userinfo" fails for the baseline in that case (the commit is immutable; the fix belongs in code and the test, which has no git dir at the rewritten path).

### Stale
- **Claim 13** (`docs/working/research-2026-12-07-git-exec-state-c2.md:54`): "Baseline mode, section wiring ... C1's, unchanged": c0c5e0af added the drop refusal and `ges_run`.
- **Claim 24** (`scripts/dev-cycle.sh:226-229`): the inline comment lists three modes that need a default branch by name and says the others do not use it; `--git-exec-baseline` now does too.
- **Claim 51a** (commit `a7bc088a`): describes the Dockerfile COPY that a0585514 replaced (rubric C2, Won't-Fix).

### Mostly Accurate
- **Claim 17a** (`docs/working/research-2026-12-07-git-exec-state-c2.md:76`): the digest measured 4.4 s twice here, below "6 to 14 s"; widen or date the range.
- **Claim 20** (`scripts/dev-cycle.sh:90-91`): add "and not answered drop" to "once Q-NNN is ANSWERED".
- **Claim 31** (`scripts/lib/git-exec-state.sh:20`): the attributes file goes through `_snap_opt`, not `_snap_config`.
- **Claim 37** (`scripts/lib/git-exec-state.sh:103`): "outside git's defaults" filters seven `core.*` keys by name whatever their value; "outside the keys git init writes" is precise.

### Unverifiable
- None.

---

## Goal-Alignment Note

The branch's goal (brief `docs/working/briefs/2026-12-07-git-exec-state-c2.md`) is a digest section that flags git exec-state changes, reuses `cc-exit-scan.sh`, runs nothing (H1), fails closed (H2), and never exposes a secret "in the output or the baseline, only its hash" (acceptance criterion 3). The code meets the first four as claimed, and the tests run against the real scan: 8/8 in `test/scripts/git-exec-state.bats` and 9/9 in the pin and staging tests. My probes also confirmed the baseline-mode death path (one line, exit 0) and the drop refusal, which the branch's tests do not cover. Two gaps:

1. **The baseline half of criterion 3 fails in one case** (Claims 9b, 28b, 32b, 48). C-record config paths are not passed through the `@`-part rewrite. So when an `insteadOf` rule with a relative base turns a userinfo URL into a local path *and a git dir exists there*, the userinfo is stored in plain text in `.git/cw-git-exec-state`. The printed digest and the committed hash line are unaffected. Exposure is small: the git dir must exist at a token-named path, and the file sits beside the `.git/config` that already holds the URL. Reaching it on purpose is close to the hostile-author case S1 puts out of scope. The cost is a one-line fix plus a test case, so I would list it as an amber, not a red.
2. **Three doc lines drifted from the pass-1 fixes** (Claims 13, 24, 51a) and four are imprecise (17a, 20, 31, 37). None of them changes behavior. Claim 20 matters most to an operator: the header implies any ANSWERED entry writes the baseline, but a `[2]` answer refuses.

Nothing found contradicts the reuse design or the fail-closed contract.
