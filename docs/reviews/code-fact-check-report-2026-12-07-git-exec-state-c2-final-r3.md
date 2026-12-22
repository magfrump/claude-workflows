# Code Fact-Check Report

**Repository:** claude-workflows (worktree `/workspace/.worktrees/wt-2026-12-07-git-exec-state-c2`, branch `feat/git-exec-state-c2`)
**Commit:** c0c5e0af
**Replication:** k=3, run r3
**Scope:** `git diff e9e38cce..HEAD`, code and docs outside `docs/reviews/` (the review reports there were read as context, not checked), plus the three commit messages and two unchanged comments in `devcontainer-config/` that the branch's staging change bears on
**Checked:** 2026-12-07
**Total claims checked:** 25
**Summary:** 19 verified, 0 mostly accurate, 2 stale, 3 incorrect, 1 unverifiable

Hallucination-pattern log (`docs/reviews/hallucination-patterns.md`, 10 entries) read first: no claim below matches a logged pattern, and no Incorrect verdict here is a fabricated symbol, so the log needs no new entry.

Execution logs (scratch, `/tmp/tmp.vyuElcJHiL/2026-12-07-git-exec-state-c2/fr3/`): `bats-ges.out` (git-exec-state.bats, 8/8 ok, exit 0, 2026-12-08T01:26:11Z), `bats-cci.out`, `bats-2.out`, `bats-blo.out` (staging and SKILL pin tests, exit 0, 01:28Z), `p1.out` (probe `bin/probe1.sh`, 01:27:32Z), `p2.out` (probe `bin/probe2.sh`, 01:29:00Z), `p3.out` (usage probe, 01:30:08Z). All run with the worktree (or the probe's own temp repo) as the cwd, under `timeout`. No process was left running.

Legibility-target tags: **[LT-invariant]** claims an invariant a reader relies on to skip checking; **[LT-image]** image staging; **[LT-doc]** wording a reader acts on.

---

## Claim 1: "scripts/lib/git-exec-state.sh sources the exit scan from ../../devcontainer-config/, as in the repo." [LT-image]

**Location:** `devcontainer-config/install.sh:510`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers where the staged files land in the stage, in the image and on the lib's lookup path; does not establish that a released image actually holds them (the research doc's host `stat` step covers that).

The stage gets the directory and the two files, and `extract_commit` moves each item to its basename inside the target dir:

```bash
# devcontainer-config/install.sh:511-512
mkdir "$stage/claude-home/devcontainer-config" || exit 1
extract_commit "$STAGED_COMMIT" "$stage/claude-home/devcontainer-config" devcontainer-config/cc-exit-scan.sh devcontainer-config/cc-gitdir.sh
```
```bash
# devcontainer-config/install.sh:295-297
for item in "$@"; do
  mv "$dir/.extract/$item" "$dir/$(basename "$item")"
done
```

`COPY claude-home/ /opt/claude-workflows/` (`devcontainer-config/Dockerfile:508`) puts them at `/opt/claude-workflows/devcontainer-config/`, and the lib looks two levels above its own physical directory: `GES_SCAN="$(cd -P -- "$(dirname -- "${BASH_SOURCE[0]}")/../.." ...)" && GES_SCAN="$GES_SCAN/devcontainer-config/cc-exit-scan.sh"` (`scripts/lib/git-exec-state.sh:11`). The staging test asserts both files in the mirror with their committed content (`test/cc-isolated-functions.bats:902`, `:921`); both tests pass.

**Evidence:** `devcontainer-config/install.sh:268-298`, `devcontainer-config/install.sh:482-520`, `devcontainer-config/Dockerfile:508`, `scripts/lib/git-exec-state.sh:11`, `test/cc-isolated-functions.bats:895-923`, `bats-cci.out`, `bats-2.out`

---

## Claim 2: "the image never copies them: they are not boundary config" / "it is a host tool ... so the bless hashes it into host-tools.sha256, not the boundary manifest" [LT-image]

**Location:** `devcontainer-config/cc-isolated.sh:203-206`, `devcontainer-config/cc-exit-scan.sh:3-6` (unchanged by the branch)
**Type:** Staleness / Architectural
**Verdict:** Stale
**Confidence:** High
**Verification mode:** static
**Scope:** Covers whether the image copies the two scan files after this branch; does not establish whether the decision-log row the research doc defers (`docs/working/research-2026-12-07-git-exec-state-c2.md:81`) has been written.

After this branch the image does copy `cc-exit-scan.sh` and `cc-gitdir.sh`, under `claude-home/devcontainer-config/` (Claim 1), and the boundary manifest hashes that copy, because `enforcement_files` walks all of `claude-home`:

```bash
# devcontainer-config/cc-isolated.sh:162
if [ -d claude-home ]; then find claude-home \( -type f -o -type l \) | LC_ALL=C sort; fi
```

The top-level copies are still host tools in `host-tools.sha256`. But the two comments now say the image never copies these files and that they are not boundary config, and both statements are now false for the staged copy. The research doc names this as deferred follow-up (`:81`, "the scan's header should then name this second consumer").

**Evidence:** `devcontainer-config/cc-isolated.sh:130-163`, `devcontainer-config/cc-isolated.sh:198-210`, `devcontainer-config/cc-exit-scan.sh:1-6`, `docs/working/research-2026-12-07-git-exec-state-c2.md:81`

---

## Claim 3: "... anything under scripts/lib/ or skills/dev-cycle/, and devcontainer-config/cc-exit-scan.sh and cc-gitdir.sh)"

**Location:** `scripts/build-loop.sh:555-557`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers this header copy matching GATE_CODE; does not establish other copies (Claims 7, 18).

`GATE_CODE='^scripts/(build-loop|d6|dev-cycle|questions)\.sh$|^scripts/lib/|^skills/dev-cycle/|^devcontainer-config/cc-(exit-scan|gitdir)\.sh$'` (`scripts/lib/dev-cycle-read.sh:1064`) names exactly the listed paths.

**Evidence:** `scripts/build-loop.sh:553-558`, `scripts/lib/dev-cycle-read.sh:1064`

---

## Claim 4: "--git-exec-baseline ... One line, exit 0: "baseline written: HASH", "changed again: ..." or "refuse baseline: WHY"." / "1 bad usage (for --git-exec-baseline, an argument that is not one Q-NNN)"

**Location:** `scripts/dev-cycle.sh:91-92`, `scripts/dev-cycle.sh:111`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the parser, the missing-lib refusal, `ges_baseline`'s return paths and `ges_run`'s death line; does not establish d6.sh passing the exit status through unchanged.

```bash
# scripts/dev-cycle.sh:145-146
--git-exec-baseline) CHECK="$1"; CHECK_ARGS=("${2:-}")
  [[ $# -eq 2 && "${2:-}" =~ ^Q-[0-9]+$ ]] || { echo "$1 needs one Q-NNN" >&2; exit 1; }; break ;;
```
```bash
# scripts/dev-cycle.sh:236-239
if [[ "$CHECK" == --git-exec-baseline ]]; then
  ges_ok || { echo "refuse baseline: lib/git-exec-state.sh is missing beside this script, a symlink, or does not parse"; exit 0; }
  ges_run ges_baseline "${CHECK_ARGS[0]}"; exit
fi
```

Every `ges_baseline` path ends in one `echo` (`scripts/lib/git-exec-state.sh:132-154`). `ges_run`'s last command is `[[ "$rc" -eq 0 ]] || echo ...` (`:159`), so `exit` returns 0. Running the mode with `Q-1 extra`, `foo` and no argument exits 1 with "needs one Q-NNN" (`p3.out`). The bats baseline tests check the three answer lines with exit 0.

**Evidence:** `scripts/dev-cycle.sh:140-150`, `scripts/dev-cycle.sh:227-240`, `scripts/lib/git-exec-state.sh:130-159`, `p3.out`, `bats-ges.out`

---

## Claim 5: "Read-only but for --git-exec-baseline: writes nothing to the repo (one temp file and temp directories, removed on exit or after section 7c). Section 7c reads the main checkout's whole working tree"

**Location:** `scripts/dev-cycle.sh:109`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers `ges_section` writing only under `ges_run`'s temp dir and the scan's whole-tree walk; does not establish anything about the digest's other sections.

`ges_section` writes only `$2/...` files, and `$2` is `ges_run`'s `mktemp -d`, removed after the subshell: `( export TMPDIR="$d"; "$1" "$2" "$d" ) || rc=$?; rm -rf -- "$d"` (`scripts/lib/git-exec-state.sh:158`). The only write to `cw-git-exec-state` is in `ges_baseline` (`:152-153`). The scan's walk is `_snap_find "$list" "$_snap_ws" -mindepth 2 -name .git` (`devcontainer-config/cc-exit-scan.sh:995`). That finds every embedded `.git` under the checkout, which means the whole working tree is read.

**Evidence:** `scripts/lib/git-exec-state.sh:94-119`, `scripts/lib/git-exec-state.sh:156-159`, `devcontainer-config/cc-exit-scan.sh:986-996`

---

## Claim 6: "devcontainer-config/cc-exit-scan.sh and cc-gitdir.sh because the digest's section 7c sources them (lib/git-exec-state.sh)"

**Location:** `scripts/lib/dev-cycle-read.sh:1059-1060`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers which files 7c sources; does not establish the floor's handling of the new GATE_CODE paths beyond the regex.

`source "$GES_SCAN"` (`scripts/lib/git-exec-state.sh:18`). The scan then sources its helper: `source "$(dirname -- "$(readlink -f -- "${BASH_SOURCE[0]}")")/cc-gitdir.sh"` (`devcontainer-config/cc-exit-scan.sh:12`). So `cc-gitdir.sh` is sourced indirectly, and `ges_load` checks it first (`:14-16`).

**Evidence:** `scripts/lib/git-exec-state.sh:12-19`, `devcontainer-config/cc-exit-scan.sh:12`

---

## Claim 7a: "values ... hashed (GES_PERL: a URL can hold a token)" — the C and W record values, the URL-like key parts and link targets [LT-invariant]

**Location:** `scripts/lib/git-exec-state.sh:5-6`, `scripts/lib/git-exec-state.sh:35`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the value field of every C record, URL-like key subsections, the whole W record field and F link targets in output and baseline; does not establish that a value's text never shows up in another field (Claim 7b).

```perl
# scripts/lib/git-exec-state.sh:62
$f[3] =~ s/\Alink -> (.*) (file [0-9a-f]{16}|dir|other|dangling)\z/"link -> " . hn($1) . " $2"/se;
```
```perl
# scripts/lib/git-exec-state.sh:64-67
elsif ($f[0] eq "C" && @f == 3) { my ($k, $v) = split / /, $f[2], 2; $v //= "";
  if (my ($s, $u, $v2) = $k =~ /\A([a-z0-9-]+)\.(.+)\.([a-z0-9-]+)\z/s) { $k = "$s." . nm($u) . ".$v2" } elsif ($k !~ /\A[a-z0-9-]+\.[a-z0-9-]+\z/) { $k = hn($k) }
  $f[2] = "$k " . hn($v); }
elsif ($f[0] eq "W" && @f == 3) { $f[2] = hn($f[2]) }
```

Any other record kind dies (`:68`), so the run fails rather than pass an unknown record through. bats "secret values and URL key names never reach the output or the baseline" passes: `SECRET1`, `SECRET2` and `SECRET3` appear in neither the section nor `.git/cw-git-exec-state`.

**Evidence:** `scripts/lib/git-exec-state.sh:37-69`, `test/scripts/git-exec-state.bats:97-107`, `bats-ges.out`

---

## Claim 7b: "values and path parts with an @ hashed" / "Values, URL-like key parts, path parts with an @ and link targets become "#" and 16 hex" / "File paths stay readable ... except a path part holding an @" / commit c0c5e0af A2: "F-path parts holding an @ are hashed ..., so a URL an insteadOf rule with a relative base made local leaks no userinfo" [LT-invariant]

**Location:** `scripts/lib/git-exec-state.sh:5-6`, `scripts/lib/git-exec-state.sh:35`, `docs/working/research-2026-12-07-git-exec-state-c2.md:46`, commit `c0c5e0af` (A2)
**Type:** Invariant
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers which record fields get the @-part rewrite and which do not, in the section output and the baseline file; does not establish the NOT checked reason channel, which does hide @ parts (`:76`, `sed -E 's#[^/ ]*@[^/ ]*#(hidden)#g'`).

The @-part rewrite applies only to an F record's path field: `$f[2] =~ s{[^/]*\@[^/]*}{hn($&)}ge;` sits inside the F branch (`scripts/lib/git-exec-state.sh:63`). Two path-bearing fields are never rewritten:

- **The C record's config-file field `$f[1]`.** The C branch (`:64-66`) rewrites only `$f[2]`. Probe 1 case B rewrites `https://u:SECRETAT@h/r` through `url.x/.insteadOf=https://` into a local path, then makes that path a repo. The baseline file then holds five lines like `C	.../R/x/u:SECRETAT@h/r/.git/config	core.bare #fcbcf165908dd18a` (`p1.out`). The userinfo reaches the baseline, which A2 says does not happen. It does not reach the section output, because `scan_diff` prints only `p[3]` for C records (`devcontainer-config/cc-exit-scan.sh:1089-1090`).
- **The `gitdir` and `commondir` F records' attribute field `$f[3]`, a raw path.** The scan writes `"$(printf '%q' "$_snap_gd")"` there (`devcontainer-config/cc-exit-scan.sh:975-976`). Probe 2 puts the checkout under `.../u@HOSTPART/R`. The section output shows `+ gitdir .../#7c70519a93b22013/R/.git  .../u@HOSTPART/R/.git`: the path field is hashed and the attribute field is raw, in output and baseline alike (`p2.out`).

A further case: a non-@ part of a remote URL that a relative-base `insteadOf` turns local is printed as a path. `remote.o.url=https://h/TOKENPATHXYZ/r` shows as `+ remote .../R/x/h/TOKENPATHXYZ/r  missing` in the section (`p1.out`). This matches the research doc's explicit "File paths stay readable" rule, so it is not a separate mismatch. But it qualifies the brief's broader reading, "values never reach output", for URL path segments.

Practical exposure is narrow: it needs a planted path inside the checkout, and the baseline sits in the common git dir, uncommitted. The mechanism as stated ("path parts with an @" hashed, "leaks no userinfo") is still refuted for the C-record and gitdir/commondir fields.

**Evidence:** `scripts/lib/git-exec-state.sh:59-69`, `scripts/lib/git-exec-state.sh:75-76`, `devcontainer-config/cc-exit-scan.sh:975-976`, `devcontainer-config/cc-exit-scan.sh:1076-1093`, `bin/probe1.sh` (cmd `timeout 300 $S/bin/probe1.sh`, cwd `$S`, exit 0, 2026-12-08T01:27:32Z) → `p1.out`; `bin/probe2.sh` (exit 0, 01:29:00Z) → `p2.out`

---

## Claim 8: "The reads run nothing (H1)" [LT-invariant]

**Location:** `scripts/lib/git-exec-state.sh:6-7`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers the planted hooks (pre-commit, post-checkout, reference-transaction, post-index-change, pre-auto-gc), the fsmonitor and the clean/smudge filter in the bats test, plus a reading of every git call the lib makes; does not establish every exec-capable config key git has.

The lib's own git calls are `git rev-parse --path-format=absolute --git-common-dir` (`:83`) and `git cat-file blob` (`:143`), both under `git_harden` (`scripts/lib/dev-cycle-read.sh:370`, `GIT_CONFIG_GLOBAL=/dev/null ... core.hooksPath=/dev/null core.fsmonitor=false`). The scan's config reads are `(cd / && git --no-pager config --file "$f" --no-includes --null --list)` (`devcontainer-config/cc-exit-scan.sh:488`). That a `GIT_CONFIG_COUNT` pair is not listed under `--file` was checked directly: only `a.b=c` printed. bats "the reads run nothing" passes, with its control step (unhardened `git status` writes the marker).

**Evidence:** `scripts/lib/git-exec-state.sh:71-83`, `devcontainer-config/cc-exit-scan.sh:479-491`, `test/scripts/git-exec-state.bats:155-167`, `bats-ges.out`

---

## Claim 9: "a failed read, or a death in the scan, is "NOT checked — WHY" (H2)" / "both return 0, so non-zero is a death (set -u): NOT checked" [LT-invariant]

**Location:** `scripts/lib/git-exec-state.sh:7`, `scripts/lib/git-exec-state.sh:156-159`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a scan or ges_global read failure (stderr's last line as WHY), an unparseable config, an unreadable hooks dir, an unsearchable worktrees dir, a missing scan, a set -u death and a failed comparison; does not establish a hang (the scan has no time limit, a stated residual).

```bash
# scripts/lib/git-exec-state.sh:75-76
{ git_exec_snapshot "$ws" "$ws" && ges_global "$ws"; } > "$1.raw" 2> "$1.why" \
  || { GES_WHY="$(tail -n1 -- "$1.why" | scan_vis | sed -E 's#[^/ ]*@[^/ ]*#(hidden)#g')"; GES_WHY="${GES_WHY:-a read failed}"; return 1; }
```
```bash
# scripts/lib/git-exec-state.sh:157-159
ges_run() { local d rc=0 w="$GES_NC"; [[ "$1" != ges_baseline ]] || w="refuse baseline: the state was NOT checked:"
  d="$(mktemp -d)" || { echo "$w no temp dir"; return 0; }; ( export TMPDIR="$d"; "$1" "$2" "$d" ) || rc=$?; rm -rf -- "$d"
  [[ "$rc" -eq 0 ]] || echo "$w the check stopped before it finished (exit $rc)"; }
```

Every return in `ges_section` (`:95-119`) and `ges_baseline` (`:133-155`) is `return 0` or follows an `echo`. bats tests 6 and 8 pass: the `_snap_bytes` rename prints "the check stopped before it finished", and the failing-awk shim prints NOT checked and never "unchanged".

**Evidence:** `scripts/lib/git-exec-state.sh:71-79`, `scripts/lib/git-exec-state.sh:95-119`, `scripts/lib/git-exec-state.sh:156-159`, `test/scripts/git-exec-state.bats:132-154`, `test/scripts/git-exec-state.bats:168-176`, `bats-ges.out`

---

## Claim 10: "against a baseline in the common git dir that only ges_baseline writes"

**Location:** `scripts/lib/git-exec-state.sh:6`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers this lib's writes; does not establish that another script never writes `cw-git-exec-state` (no other match by reading the diff).

`ges_base` prints `<common dir>/cw-git-exec-state` (`:83`). The only write is `{ echo "$GES_HDR"; cat -- "$2/now"; } > "$t" && mv -f -- "$t" "$b"` (`:153`), inside `ges_baseline`. bats test 5 asserts that the mode changes no other file under `.git` or `$HOME`.

**Evidence:** `scripts/lib/git-exec-state.sh:83`, `scripts/lib/git-exec-state.sh:149-154`, `test/scripts/git-exec-state.bats:126-130`, `bats-ges.out`

---

## Claim 11: "By physical path: run through a link to scripts/, a logical ../.. names a dir a session can write."

**Location:** `scripts/lib/git-exec-state.sh:10-11`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the scan's lookup through a symlinked `scripts/`; does not establish that `dev-cycle.sh`'s own `GES_LIB` (built from the logical `SCRIPT_DIR`, `scripts/dev-cycle.sh:118,233`) resists a link inside `scripts/`.

`cd -P -- ".../../.." && pwd -P` (`:11`). bats test 6 plants a decoy `cc-exit-scan.sh` beside a link to `scripts/`. The decoy is never run, and the section prints "no baseline".

**Evidence:** `scripts/lib/git-exec-state.sh:11`, `test/scripts/git-exec-state.bats:133-136`, `bats-ges.out`

---

## Claim 12: "ges_global WS: ~/.gitconfig, XDG git/config and git/attributes (hardened git reads none) via the scan's _snap_config, under the locals it reads (a renamed one dies: ges_run)."

**Location:** `scripts/lib/git-exec-state.sh:20`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the three files and the death path; does not establish that every scan local `_snap_config` can reach is declared (`_snap_rhs`, `_snap_lgs` and their siblings are not declared in `ges_global`; they are assigned before they are read, so they leak into the subshell rather than die).

```bash
# scripts/lib/git-exec-state.sh:26-30
for f in "$HOME/.gitconfig" "$xdg/git/config"; do
  _snap_opt config "$f" || { rc=1; break; }
  if [[ -f "$f" ]]; then _snap_config "$f" "$1" || { rc=1; break; }; fi
done
[[ "$rc" -ne 0 ]] || _snap_opt attributes "$xdg/git/attributes" || rc=1
```

`git_harden` exports `GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1` (`scripts/lib/dev-cycle-read.sh:370`). bats cases 69-72 (global pager, include alias, attributesFile, XDG attributes) each read as a change. Test 6's rename produces a NOT checked line.

**Evidence:** `scripts/lib/git-exec-state.sh:20-32`, `scripts/lib/dev-cycle-read.sh:362-371`, `test/scripts/git-exec-state.bats:69-72`, `bats-ges.out`

---

## Claim 13: "<x>/worktrees/<n> (plain bytes) is in git's layout when it holds a "../.." commondir, no hooks dir and nothing else, and at most one .git file names it: its records, hooks dirs missing below it and hooks under its working tree's relative core.hooksPath go." [LT-invariant]

**Location:** `scripts/lib/git-exec-state.sh:33-35`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers the rule as stated: candidate detection, the odd/part checks, the `@d <= 1` test and the three drop kinds plus the relative-hooksPath prefix drop; does not establish that these are all the records a new loop worktree adds to the snapshot (Claim 20 shows they are not).

Candidates need `F commondir-file <p>/commondir` hashing `../..\n` (`:44-47`). Any F record under `<p>/` other than the commondir and missing hooksdirs marks it odd (`:51-54`). The drop applies only with `$part{$p}{c} && $part{$p}{h} && !$odd{$p} && @d <= 1` (`:56`). Hooks are dropped by `index("$f[2]/", "$w$_/") == 0` for each relative value (`:61`). This matches what `_snap_gitdir` records for a private worktree dir: config and config.worktree only when present (`_snap_opt`), `hooksdir` missing, `commondir-file`, and relative hooksPath dirs walked in the git dir itself as missing (`devcontainer-config/cc-exit-scan.sh:875-883`). bats test 3 (w2, w3, relative `./.githooks/`) reads as unchanged. Cases 68, 76 and 77 (a private hooks dir, an absolute hooksPath into a loop worktree, a bare remote in one) read as changes.

**Evidence:** `scripts/lib/git-exec-state.sh:37-63`, `devcontainer-config/cc-exit-scan.sh:870-937`, `test/scripts/git-exec-state.bats:68`, `test/scripts/git-exec-state.bats:76-77`, `test/scripts/git-exec-state.bats:86-96`, `bats-ges.out`

---

## Claim 14: "Data-only keys (IDE branch metadata git never runs): a digest line only, and outside the hash."

**Location:** `scripts/lib/git-exec-state.sh:80-82`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the hash and the section's comparison; does not establish that the baseline file omits them (it stores them; only the hash and the comparison skip them).

`ges_hash() { awk -v re="$GES_ALLOW" '$0 !~ re' "$1" | sha256sum | cut -c1-64; }` (`:82`), and `ges_split` routes them to `cd`/`bd` (`:88-90`). bats test 3 shows "unchanged" plus a "Data-only keys changed" line, and test 5 writes the baseline at the acknowledged hash after a `github-pr-base-branch` key is added.

**Evidence:** `scripts/lib/git-exec-state.sh:80-91`, `scripts/lib/git-exec-state.sh:117`, `test/scripts/git-exec-state.bats:92-94`, `test/scripts/git-exec-state.bats:124-129`, `bats-ges.out`

---

## Claim 15: "RECORDED 1 (a record holds a hash line) makes a missing baseline a change." / "Fail closed: a comparison that did not complete never reads as "unchanged"."

**Location:** `scripts/lib/git-exec-state.sh:94`, `scripts/lib/git-exec-state.sh:109`
**Type:** Behavioral / Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the `$1 == 1` branch and the `ges_split` / `scan_diff` failure branches; does not establish `ges_recorded` behaviour when a cycle record fails `rawfile` (it is skipped, so a missing baseline then reads as a first run).

```bash
# scripts/lib/git-exec-state.sh:99-100
if [[ ! -e "$b" && ! -L "$b" && "$1" == 1 ]]; then
  echo "changed: the baseline (cw-git-exec-state in the common git dir) is missing, but a cycle record holds a hash line, so this is not a first run."
```
```bash
# scripts/lib/git-exec-state.sh:110-111
ges_split "$s" "$b" "$D" || { echo "$GES_NC the records could not be compared with the baseline"; return 0; }
if cmp -s -- "$D/bm" "$D/cm"; then echo "unchanged: every record outside the data-only keys matches the baseline."
```

bats tests 5 and 8 pass.

**Evidence:** `scripts/lib/git-exec-state.sh:95-121`, `test/scripts/git-exec-state.bats:108-111`, `test/scripts/git-exec-state.bats:168-176`, `bats-ges.out`

---

## Claim 16: "ges_baseline ID DIR: write the baseline only when entry ID is ANSWERED on main's commit (check_answer refuses a malformed or duplicated entry) and its one hash line is the current hash."

**Location:** `scripts/lib/git-exec-state.sh:130-131`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the accept set (`keep`/`done`/`unrecognized`), the `drop` and open refusals, one-hash enforcement and the hash comparison; does not establish that a prose refusal is refused (it is accepted as `unrecognized`, a residual the research doc states at `:76`).

```bash
# scripts/lib/git-exec-state.sh:135-140
case "$out" in
  "keep $1"|"done $1"|"unrecognized $1") ;;  # an fyi answer ("seen") reads unrecognized
  "drop $1") ges_refuse "$1 is answered drop, which does not accept the state"; return ;;
  "open $1"|*" $1 from "*) ges_refuse "$1 is not marked ANSWERED in the questions files on the default branch"; return ;;
  *) out="${out#"skip $1: "}"; ges_refuse "${out//$'\n'/ }"; return ;;
esac
```

`check_answer` prints `skip ID: more than one entry with this heading` on duplicates (`scripts/lib/dev-cycle-read.sh:1424`). `[[ "$hs" != *$'\n'* ]]` enforces one hash (`:148`) and `[[ "$h" == "$hs" ]]` compares it (`:151`). bats test 5 covers open, no hash line, changed again and written.

**Evidence:** `scripts/lib/git-exec-state.sh:122-155`, `scripts/lib/dev-cycle-read.sh:1406-1470`, `test/scripts/git-exec-state.bats:108-131`, `bats-ges.out`

---

## Claim 17: "The hash lines in entry ID's body, outside fences (FENCE_AWK); the heading rule copies ANSWER_AWK's."

**Location:** `scripts/lib/git-exec-state.sh:122`
**Type:** Reference
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the heading-match expression; does not establish identical scoping, because ANSWER_AWK takes only the first matching heading (`count == 1`) and GES_ENTRY_AWK reads every one. That difference does not matter while check_answer refuses duplicates first.

GES: `inside = (h == id || index(h, id " ") == 1 || index(h, id "\t") == 1)` (`scripts/lib/git-exec-state.sh:127`). ANSWER_AWK: `return h == id || index(h, id " ") == 1 || index(h, id "\t") == 1` (`scripts/lib/dev-cycle-read.sh:1189`). Same expression.

**Evidence:** `scripts/lib/git-exec-state.sh:124-129`, `scripts/lib/dev-cycle-read.sh:1185-1196`

---

## Claim 18: "the installer runs only after all eleven checks counted (the `cd`, the tip, PATHS' eight and the installer)" and the PATHS / GATE_CODE copies

**Location:** `skills/dev-cycle/SKILL.md:301`, `skills/dev-cycle/SKILL.md:321-327`, `skills/dev-cycle/SKILL.md:918`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the count arithmetic (1 + 1 + 8 + 1 = 11), the paste's `11)` case and both GATE_CODE copies; does not establish the paste on a real host.

The PATHS line lists eight paths, ending `devcontainer-config/cc-exit-scan.sh devcontainer-config/cc-gitdir.sh`. The paste reads `case "$n" in 11) ./devcontainer-config/install.sh;; *) echo "release refused: $n of 11 checks passed"`. The pinning tests (`test/scripts/build-loop-orchestrator.bats:611-618`, the "release paste" tests) pass.

**Evidence:** `skills/dev-cycle/SKILL.md:298-330`, `skills/dev-cycle/SKILL.md:915-919`, `test/scripts/build-loop-orchestrator.bats:611-618`, `bats-blo.out`, `bats-2.out`

---

## Claim 19: research doc, staging facts: "PAYLOAD already stages cc-exit-scan.sh and cc-gitdir.sh into the config dir, which is the Docker build context"; "CLAUDE_HOME_SRC entries become /opt/claude-workflows/<basename> and link-claude-home.sh links a fixed list of seven names"; Dockerfile "root-owned, dirs 0555, .sh 0555"; option J "the files are then part of claude-home, which the boundary manifest hashes ... the bare-host install is untouched"; pre-mortem 2 and 4 [LT-image]

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:16-17`, `:34`, `:36`, `:67`, `:69`
**Type:** Architectural / Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the repo's staging, Dockerfile, link and manifest code; does not establish the built image's state.

- `PAYLOAD=(... cc-exit-scan.sh cc-gitdir.sh ... claude-home)` (`devcontainer-config/install.sh:121`), and `"context": "${localEnv:CC_CONFIG_DIR}"` (`devcontainer-config/devcontainer.json:26`).
- `ENTRIES=(skills workflows guides patterns hooks scripts CLAUDE.md)` (`devcontainer-config/link-claude-home.sh`): seven names, with no `devcontainer-config`.
- `chown -R root:root /opt/claude-workflows && find ... -type d -exec chmod 0555 ... -name '*.sh' ... -exec chmod 0555` (`devcontainer-config/Dockerfile:525-528`).
- The manifest walks all of claude-home (`devcontainer-config/cc-isolated.sh:162`).
- The new lines sit in `install_devcontainer` only (`devcontainer-config/install.sh:510-512`). `CLAUDE_HOME_SRC` still has seven entries (`:146`).
- Because `link-claude-home.sh` links `scripts` (into the image) but not `devcontainer-config`, `~/.claude/scripts/lib/../..` resolves physically to `/opt/claude-workflows`.

**Evidence:** `devcontainer-config/install.sh:121`, `devcontainer-config/install.sh:146`, `devcontainer-config/install.sh:482-520`, `devcontainer-config/devcontainer.json:24-26`, `devcontainer-config/link-claude-home.sh:43-56`, `devcontainer-config/Dockerfile:508-528`, `devcontainer-config/cc-isolated.sh:141-163`

---

## Claim 20: "Loop worktrees: the snapshot's records of a linked worktree in git's own layout are dropped before hashing" / test comment "so does a build loop's worktree starting" (the acknowledged hash still holds) [LT-invariant]

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:51`, `test/scripts/git-exec-state.bats:125`
**Type:** Invariant
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a relative local remote in repo config when a loop worktree is added inside the checkout; does not establish other uncovered record families (relative legacy remotes and relative remote names take the same `_snap_entry_hooks` path by reading, but were not run).

For every embedded `.git`, including a new loop worktree's, the scan resolves the repo config's relative remotes in that worktree's tree: `[ -z "$g" ] || _snap_entry_hooks "$g" "${f%/*}"` (`devcontainer-config/cc-exit-scan.sh:1007`). That leads to `_snap_url "${v#u}" "$wt"` (`:804`) and then `_snap_file remote "$c"` for `<wt>/./up.git` and `<wt>/./up.git.git` (`:383-385`), recorded as `missing`. GES_PERL drops only `dotgit`, `commondir-file` and `hooksdir` records it marked, plus `hooksdir`/`hook` records under a relative hooksPath (`scripts/lib/git-exec-state.sh:60-61`). `F remote` records are not dropped. Probe 1 case A ran `git remote add up ./up.git`, accepted the baseline, then ran `git worktree add .worktrees/w5`. The section printed:

```
changed: what git reads to decide what to run differs from the baseline (+ new, - removed, ~ changed; values hashed):
    + remote .../R/.worktrees/w5/./up.git  missing
    + remote .../R/.worktrees/w5/./up.git.git  missing
```

(`p1.out`). In a repo with a relative remote, each build-loop worktree that starts therefore reads as a change, and the skill files a `you: fyi` entry for it (`skills/dev-cycle/SKILL.md:446`). The bats test that pins "worktree starting is not a change" has no relative remote. The lib's own description of the rule (Claim 13) stays accurate. The overreach is in the doc's and the test comment's general statement, and the residuals list (`research ...:76`) does not name it.

**Evidence:** `devcontainer-config/cc-exit-scan.sh:370-393`, `devcontainer-config/cc-exit-scan.sh:791-815`, `devcontainer-config/cc-exit-scan.sh:997-1009`, `scripts/lib/git-exec-state.sh:55-63`, `bin/probe1.sh` (cmd `timeout 300 $S/bin/probe1.sh`, cwd `$S`, exit 0, 2026-12-08T01:27:32Z) → `p1.out`

---

## Claim 21: "ges_global ... a renamed one kills ges_run's subshell under set -u, and ges_run turns any non-zero exit into a NOT checked line ... Every temp dir lands under ges_run's, so a death leaves none."

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:52`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the death path and where temp dirs go; does not establish cleanup after a SIGKILL of the parent.

`export TMPDIR="$d"` precedes the call, and every `mktemp` in the scan and in `ges_global` uses the default template, which honours `TMPDIR`. Then `rm -rf -- "$d"` follows (`scripts/lib/git-exec-state.sh:158`). bats test 6 passes.

**Evidence:** `scripts/lib/git-exec-state.sh:25`, `scripts/lib/git-exec-state.sh:156-159`, `devcontainer-config/cc-exit-scan.sh:986`, `bats-ges.out`

---

## Claim 22: "the full digest took 6 to 14 s on this checkout ... the snapshot alone took 42 s cold ... about 85% of the walk is external/"

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:76`
**Type:** Performance
**Verdict:** Unverifiable
**Confidence:** Low
**Verification mode:** static
**Scope:** Covers nothing beyond noting the figures are measurements; does not establish them.

Timings depend on cache state and host load. They were not re-measured here, and other sessions share this host, which would make a re-measurement unreliable (paraphrased — no quote available because the claim is a runtime measurement, not code).

**Evidence:** `docs/working/research-2026-12-07-git-exec-state-c2.md:76`

---

## Claim 23: "Expected: two lines, `root:root 555`. Anything else (missing, writable) means the staged copy did not land as reviewed; the digest's section 7c would then say NOT checked." [LT-doc]

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:88`
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the "writable" half; the "missing" half is right (bats test 6, "missing beside scripts/"); does not establish the expected `root:root 555` in a built image (Unverifiable here; it follows from `Dockerfile:525-528`).

`ges_load` refuses only a file that is missing, not regular, a symlink, or unparseable: `[[ -f "$f" && ! -L "$f" ]] && bash -n -- "$f" 2>/dev/null || { GES_WHY=...; return 1; }` (`scripts/lib/git-exec-state.sh:15`). Neither the lib nor `dev-cycle.sh` checks owner or mode, so a writable but parseable copy is sourced and 7c prints a normal result, not NOT checked. A reader who trusts the digest to flag a writable copy would be misled. The `stat` step itself is the only check for that case.

**Evidence:** `scripts/lib/git-exec-state.sh:12-19`, `scripts/dev-cycle.sh:235`

---

## Claim 24: commit a7bc088a: "The Dockerfile copies the two scan files to /opt/claude-workflows/devcontainer-config/ (root-owned by the existing RUN)"

**Location:** commit `a7bc088a` message
**Type:** Staleness
**Verdict:** Stale
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the mechanism at HEAD; does not establish anything about the reverted intermediate state.

`git diff --stat e9e38cce..HEAD -- devcontainer-config/Dockerfile` is empty. The next commit, a0585514 ("stage the exit scan through install.sh, not a Dockerfile COPY"), replaced the COPY with install.sh staging (Claim 1). The destination path and root ownership still hold, through `COPY claude-home/` (paraphrased — no quote available because the claim concerns the absence of a Dockerfile change in the branch diff).

**Evidence:** `devcontainer-config/Dockerfile:508`, `devcontainer-config/install.sh:510-512`

---

## Claims Requiring Attention

### Incorrect
- **Claim 7b** (`scripts/lib/git-exec-state.sh:5-6,35,63`; research `:46`; commit c0c5e0af A2): the @-part hash applies only to the F path field. A C record's config-path field (baseline file) and the `gitdir`/`commondir` attribute paths (output and baseline) keep @ parts raw. A relative-base insteadOf URL made into an existing local repo puts its userinfo into the baseline. Either hash those fields too, or narrow the wording to "F record paths".
- **Claim 20** (research `:51`; `test/scripts/git-exec-state.bats:125`): a relative local remote in repo config makes every new loop worktree add `F remote ... missing` records, so starting a worktree reads as "changed". Either drop those records too, or name this as a residual and qualify the test comment.
- **Claim 23** (research `:88`): a writable staged copy does not make 7c print NOT checked; only a missing, non-regular, linked or unparseable one does.

### Stale
- **Claim 2** (`devcontainer-config/cc-isolated.sh:203-206`, `devcontainer-config/cc-exit-scan.sh:3-6`): "the image never copies them" / "not the boundary manifest" are no longer true for the staged claude-home copy. The research doc defers this edit to a decision-log row and a host-tool change.
- **Claim 24** (commit a7bc088a): the Dockerfile COPY it describes was replaced by install.sh staging in a0585514.

### Mostly Accurate
- None.

### Unverifiable
- **Claim 22** (research `:76`): the timing and walk-share figures would need a controlled re-measurement on an idle host.

---

## Goal-Alignment Note

The branch's goal is a digest flag for exec-capable git state that fails closed and keeps secrets out of output and the baseline. Measured against that goal:

- **The fail-closed and run-nothing invariants hold.** The fail-closed (H2) and run-nothing (H1) claims verified by execution, including the death path and the comparison path.
- **The secret invariant is narrower than stated.** The *section output* stayed free of @-userinfo in every probe except the main checkout's own `gitdir`/`commondir` attribute paths. The *baseline file* is not: C-record config paths carry it (Claim 7b). Because the baseline is uncommitted and sits in the common git dir, this is a precision gap more than an exposure. A reader relying on "leaks no userinfo" would still be wrong.
- **The noise-floor claim breaks on relative remotes.** The doc and test say starting a loop worktree is not a change, but a relative remote makes each new worktree read as one (Claim 20). That converts routine build-loop activity into `you: fyi` entries. This is the attention cost the repo's constraints weigh most, so it is the finding most relevant to the goal.
- **The image staging is coherent.** The install.sh, COPY, physical-path lookup, manifest and GATE_CODE copies all agree. Two follow-ons remain: the host-tool comments are now stale, as the doc acknowledges and defers, and the "writable → NOT checked" line overstates what 7c detects.
