# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-12-07-git-exec-state-c2 (claude-workflows)
**Scope:** branch diff `git diff e9e38cce..88bd68ab` (scripts/lib/git-exec-state.sh, scripts/dev-cycle.sh, scripts/lib/dev-cycle-read.sh, scripts/build-loop.sh, devcontainer-config/install.sh, skills/dev-cycle/SKILL.md, the tests, docs/working/research-2026-12-07-git-exec-state-c2.md, the five commit messages), plus comments in unchanged files that the branch makes stale; docs/reviews/ files read as context only
**Commit:** 88bd68ab
**Replication:** k=3, run r3
**Checked:** 2026-12-07
**Total claims checked:** 19
**Summary:** 13 verified, 2 mostly accurate, 2 stale, 2 incorrect, 0 unverifiable

Probes ran on an export (`git archive 88bd68ab | tar -x -C $S/tree-r3`), with $S = `/tmp/tmp.vyuElcJHiL/2026-12-07-git-exec-state-c2/g3`. Each probe repo was built in a fresh `mktemp -d` under $S, with HOME redirected there and `GIT_CONFIG_GLOBAL=/dev/null`. Captured output is in `$S/logs-r3/`. Every probe ran under `timeout`, and none was still running at the end. The hallucination log (`docs/reviews/hallucination-patterns.md`) was read first. No claim here matches a logged pattern, and no fabrication was found.

---

## Claim 1: "it is a host tool (decision log row 71), so the bless hashes it into host-tools.sha256, not the boundary manifest"

**Location:** `devcontainer-config/cc-exit-scan.sh:1-6`
**Type:** Staleness / Architectural
**Legibility-target:** agent (code header; a later editor of the scan)
**Verdict:** Stale
**Confidence:** High
**Verification mode:** static
**Scope:** Covers whether the header still describes every consumer and manifest of the file after this branch. It does not establish whether host-tools.sha256 still covers the host copy (it does).

The header reads:
```
# cc-exit-scan.sh — cc-isolated's session-exit scan (Q-069 [3], Q-076), sourced by
# cc-isolated.sh from the directory it is installed in; not run on its own. ...
# PAYLOAD installs it; it is a host tool (decision log row 71), so the bless hashes
# it into host-tools.sha256, not the boundary manifest, and cc-isolated.sh checks it
```
This branch adds a copy staged into `claude-home/devcontainer-config/` (`devcontainer-config/install.sh:511-512`). `enforcement_files` hashes every file under claude-home into the boundary manifest:
```
# devcontainer-config/cc-isolated.sh (enforcement_files)
    if [ -d claude-home ]; then find claude-home \( -type f -o -type l \) | LC_ALL=C sort; fi
```
`scripts/lib/git-exec-state.sh:18` also sources the scan now. So "not the boundary manifest" and "sourced by cc-isolated.sh" are no longer the whole story. The research doc (`docs/working/research-2026-12-07-git-exec-state-c2.md:93`) defers this header edit on purpose, as a host-tool change.

**Evidence:** `devcontainer-config/cc-exit-scan.sh:1-6`, `devcontainer-config/install.sh:510-512`, `devcontainer-config/cc-isolated.sh:180-200`, `docs/working/research-2026-12-07-git-exec-state-c2.md:93`

---

## Claim 2: "the image never copies them: they are not boundary config"

**Location:** `devcontainer-config/cc-isolated.sh:204-206`
**Type:** Staleness
**Legibility-target:** agent (code comment on host_tool_files)
**Verdict:** Stale
**Confidence:** High
**Verification mode:** static
**Scope:** Covers cc-exit-scan.sh and cc-gitdir.sh, two of the four files `host_tool_files` lists. It does not cover cc-push.sh or cc-verify.sh, for which the comment still holds.

```
# Host-only tools (decision log row 71, amending row 45's scope). They run on the
# host, after or outside the container, so no live probe can exercise them and the
# image never copies them: they are not boundary config.
```
After this branch, `COPY claude-home/ /opt/claude-workflows/` (`devcontainer-config/Dockerfile:508`) carries `claude-home/devcontainer-config/cc-exit-scan.sh` and `cc-gitdir.sh` into the image, and the boundary manifest hashes them (Claim 1). The research doc notes the consequence ("for these two files it no longer does") but leaves this comment alone.

**Evidence:** `devcontainer-config/cc-isolated.sh:204-216`, `devcontainer-config/Dockerfile:508`, `devcontainer-config/install.sh:511-512`

---

## Claim 3: "scripts/lib/git-exec-state.sh sources the exit scan from ../../devcontainer-config/, as in the repo."

**Location:** `devcontainer-config/install.sh:510-512`
**Type:** Behavioral / Configuration
**Legibility-target:** reviewer (installer comment)
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the staged layout: `claude-home/devcontainer-config/cc-exit-scan.sh` and `cc-gitdir.sh`, taken from the commit and not the working tree. It does not establish the owner and mode in a built image, which need the research doc's host `stat` step (not run).

```
  mkdir "$stage/claude-home/devcontainer-config" || exit 1
  extract_commit "$STAGED_COMMIT" "$stage/claude-home/devcontainer-config" devcontainer-config/cc-exit-scan.sh devcontainer-config/cc-gitdir.sh
```
`extract_commit` moves each item to `"$dir/$(basename "$item")"` (`install.sh:290-292`, read in full). The files therefore land at `claude-home/devcontainer-config/<name>`. That is `<lib>/../../devcontainer-config/` once `claude-home/scripts/lib/` sits beside it. Executed: `cd $S/tree-r3 && TMPDIR=$S timeout 600 bats -f 'assembles the payload|stages committed content' test/cc-isolated-functions.bats` at 2026-12-08T01:51:14Z, exit 0, 2/2 ok. Those tests assert the staged content is the commit's stub, not an uncommitted edit.

**Evidence:** `devcontainer-config/install.sh:268-293`, `devcontainer-config/install.sh:507-512`, `test/cc-isolated-functions.bats:902`, `test/cc-isolated-functions.bats:921`, `$S/logs-r3/bats-install2.txt`

---

## Claim 4: "the files are then part of claude-home, which the boundary manifest hashes ... COPY claude-home/ puts them at /opt/claude-workflows/devcontainer-config/, the repo's layout, root-owned by the existing RUN (H1); the bare-host install is untouched"

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:34`
**Type:** Architectural / Configuration
**Legibility-target:** owner (research doc design table)
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the manifest listing, the COPY destination, the RUN's chown and chmod, and the absence of staging in `install_claude_home`. It does not establish the state of a built image (no image build ran) or that link-claude-home leaves the dir unlinked at runtime beyond its fixed ENTRIES list.

`enforcement_files` lists `find claude-home \( -type f -o -type l \)` (Claim 1). The Dockerfile has `COPY claude-home/ /opt/claude-workflows/` (`Dockerfile:508`) and then:
```
  chown -R root:root /opt/claude-workflows && \
  find /opt/claude-workflows -type d -exec chmod 0555 {} + && \
  ...
  find /opt/claude-workflows -type f \( -name '*.sh' -o -name '*.py' \) -exec chmod 0555 {} + && \
```
(`Dockerfile:525-528`). `link-claude-home.sh:50` holds `ENTRIES=(skills workflows guides patterns hooks scripts CLAUDE.md)`, which has no devcontainer-config. The staging lines are inside `install_devcontainer` only (`install.sh:482-512`).

**Evidence:** `devcontainer-config/cc-isolated.sh:180-200`, `devcontainer-config/Dockerfile:508`, `devcontainer-config/Dockerfile:523-528`, `devcontainer-config/link-claude-home.sh:50`, `devcontainer-config/install.sh:482-512`

---

## Claim 5: "The snapshot runs something: it reads config with `git config --file --no-includes` from `/` and files with find, stat and sha256sum; tested with a planted hook, fsmonitor and filter that write a marker (none written ...)"

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:83`
**Type:** Behavioral / Invariant
**Legibility-target:** owner (pre-mortem)
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the conclusion (the reads run no planted hook, fsmonitor or filter) and the description of which git calls the scan makes. It does not establish that no other git call path (for example a future scan edit) stays inert.

Most of the scan's git calls are `(cd / && git --no-pager config --file "$f" --no-includes --null --list)` (`cc-exit-scan.sh:488`, `:692`), plus `--get core.worktree` (`:352`). The doc's description leaves out one call. `_snap_host_config` reads config without `--file`:
```
  if ! (cd / && git --no-pager config "${src[@]}" --no-includes --show-origin --null --list) > "$out" 2> "$out.err"; then
```
(`cc-exit-scan.sh:612`; `src` is empty at the top level). Under the digest's `git_harden` (`GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1`, `scripts/lib/dev-cycle-read.sh:362-372`), that call reads only the HARDEN pairs. `ges_base` also runs `git rev-parse --path-format=absolute --git-common-dir` (`git-exec-state.sh:79`). Neither call runs a program, so the conclusion holds. Executed: the bats case "the reads run nothing" passed (Claim 9's run). The precise wording would add "and one `git config --list` of the hardened global scope, and `git rev-parse`".

**Evidence:** `devcontainer-config/cc-exit-scan.sh:352`, `devcontainer-config/cc-exit-scan.sh:488`, `devcontainer-config/cc-exit-scan.sh:606-613`, `scripts/lib/git-exec-state.sh:79`, `test/scripts/git-exec-state.bats:155-167`, `$S/logs-r3/bats-ges.txt`

---

## Claim 6: "--git-exec-baseline ... One line, exit 0: "baseline written: HASH", "changed again: ..." or "refuse baseline: WHY"" and "1 bad usage (for --git-exec-baseline, an argument that is not one Q-NNN)"

**Location:** `scripts/dev-cycle.sh:91-92`
**Type:** Behavioral / Error-handling
**Legibility-target:** agent (usage header the skill calls through)
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers stdout line count and exit status on the written, changed-again, refused, scan-death, failed-read and missing-lib paths, and the exit 1 for two arguments. It does not establish the exit status when a default branch is missing (documented as exit 1, read only), and it does not cover stderr content.

```
    --git-exec-baseline) CHECK="$1"; CHECK_ARGS=("${2:-}")
      [[ $# -eq 2 && "${2:-}" =~ ^Q-[0-9]+$ ]] || { echo "$1 needs one Q-NNN" >&2; exit 1; }; break ;;
...
  ges_ok || { echo "refuse baseline: lib/git-exec-state.sh is missing beside this script, a symlink, or does not parse"; exit 0; }
  ges_run ges_baseline "${CHECK_ARGS[0]}"; exit
```
Executed with `timeout 600 bash $S/probe4-r3.txt` and `probe4e-r3.txt`, cwd `$S/p4-r3`, at 2026-12-08T01:50:54Z, wrapper exit 0 for probe4 and 2 for probe4e (the 2 is the probe's trailing `ls` of the absent baseline):
- a scan death (a renamed `_snap_bytes`, with a `~/.gitconfig` present) printed exactly one line, `refuse baseline: the state was NOT checked: the check stopped before it finished (exit 1)`, exit 0, and wrote no baseline;
- an unparseable global include printed one `refuse baseline: the state was NOT checked: could not read config ...` line, exit 0;
- a missing lib printed one refuse line, exit 0;
- `--git-exec-baseline Q-1 Q-2` exited 1.

**Evidence:** `scripts/dev-cycle.sh:91-92`, `scripts/dev-cycle.sh:111`, `scripts/dev-cycle.sh:145-146`, `scripts/dev-cycle.sh:248-251`, `$S/logs-r3/probe4.txt`, `$S/logs-r3/probe4e.txt`

---

## Claim 7: "Read-only but for --git-exec-baseline: writes nothing to the repo (one temp file and temp directories, removed on exit or after section 7c). Section 7c reads the main checkout's whole working tree"

**Location:** `scripts/dev-cycle.sh:109`
**Type:** Invariant
**Legibility-target:** agent (script header)
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers section 7c's writes (all under `ges_run`'s temp dir, removed after) and the baseline mode's single write. It does not establish the pre-existing digest sections' write behaviour, which this branch does not change.

`ges_run` creates `d="$(mktemp -d)"`, exports `TMPDIR="$d"` into the subshell and runs `rm -rf -- "$d"` afterwards (`git-exec-state.sh:154`). The scan's `_snap_tmp="$(mktemp -d)"` therefore lands under it. Section 7c writes no baseline (`ges_section`, `:91-115`, read in full). The whole-tree read is `_snap_find "$list" "$_snap_ws" -mindepth 2 -name .git` (`cc-exit-scan.sh:995`). Executed: the bats case at `test/scripts/git-exec-state.bats:126-130` hashes every file under `.git` and `$HOME` around the baseline mode and finds only `cw-git-exec-state` changed. It passed (Claim 9's run).

**Evidence:** `scripts/lib/git-exec-state.sh:91-115`, `scripts/lib/git-exec-state.sh:148-155`, `devcontainer-config/cc-exit-scan.sh:995`, `$S/logs-r3/bats-ges.txt`

---

## Claim 8: "devcontainer-config/cc-exit-scan.sh and cc-gitdir.sh because the digest's section 7c sources them" (GATE_CODE and its copies in build-loop.sh and SKILL.md, "all eleven checks counted (the `cd`, the tip, PATHS' eight and the installer)")

**Location:** `scripts/lib/dev-cycle-read.sh:1059-1064`
**Type:** Configuration / Architectural
**Legibility-target:** agent (gate code list and its pinned copies)
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that the regex, the build-loop.sh header, SKILL.md's PATHS line, the paste's `11)` case and the prose count agree. It does not establish the release paste's runtime behaviour on a host.

```
GATE_CODE='^scripts/(build-loop|d6|dev-cycle|questions)\.sh$|^scripts/lib/|^skills/dev-cycle/|^devcontainer-config/cc-(exit-scan|gitdir)\.sh$'
```
SKILL.md:301 lists eight PATHS. The paste reads `case "$n" in 11) ./devcontainer-config/install.sh;; *) echo "release refused: $n of 11 checks passed"` (`skills/dev-cycle/SKILL.md:321`). The count is 1 (cd) + 1 (tip) + 8 + 1 (installer) = 11. `scripts/build-loop.sh:556-557` names the two files. `test/scripts/build-loop-orchestrator.bats:613-614` pins the literal.

**Evidence:** `scripts/lib/dev-cycle-read.sh:1059-1064`, `scripts/build-loop.sh:553-557`, `skills/dev-cycle/SKILL.md:300-301`, `skills/dev-cycle/SKILL.md:321-327`, `test/scripts/build-loop-orchestrator.bats:611-617`

---

## Claim 9: "The reads run nothing (H1); a failed read, or a death in the scan, is "NOT checked — WHY" (H2)."

**Location:** `scripts/lib/git-exec-state.sh:6-7`
**Type:** Invariant / Error-handling
**Legibility-target:** agent (lib header)
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers planted hooks, fsmonitor and filter not running; a failed read (bad include, unenterable hooks dir, unsearchable dir) and a renamed scan local each giving one NOT checked line. It does not establish behaviour on a hung mount, since the scan has no time limit (a residual the research doc states).

`ges_section` prints `echo "$GES_NC $GES_WHY"; return 0` when `ges_load && ges_snapshot` fails (`:93`). `ges_run` turns a non-zero subshell exit into `"$w the check stopped before it finished (exit $rc)"` (`:155`). Executed: `cd $S/tree-r3 && TMPDIR=$S timeout 600 bats test/scripts/git-exec-state.bats` at 2026-12-08T01:46:53Z, exit 0, 8/8 ok. That run includes "the reads run nothing" (the control `git status` does write the marker) and the NOT checked cases, among them a renamed `_snap_bytes`. Probe 4 also showed the reason for an unlistable dir `sub/a b@tok` as a single line ending `.../sub/(hidden)`.

**Evidence:** `scripts/lib/git-exec-state.sh:91-94`, `scripts/lib/git-exec-state.sh:152-155`, `test/scripts/git-exec-state.bats:132-167`, `$S/logs-r3/bats-ges.txt`, `$S/logs-r3/probe4.txt`

---

## Claim 10: "By physical path: run through a link to scripts/, a logical ../.. names a dir a session can write."

**Location:** `scripts/lib/git-exec-state.sh:10-11`
**Type:** Behavioral
**Legibility-target:** agent (code comment)
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers resolving the scan through `cd -P` when scripts/ is reached through a symlink. It does not establish that the image copy is unwritable, which the digest does not check (the research doc's host stat step).

```
GES_SCAN="$(cd -P -- "$(dirname -- "${BASH_SOURCE[0]}")/../.." 2>/dev/null && pwd -P)" && GES_SCAN="$GES_SCAN/devcontainer-config/cc-exit-scan.sh" || GES_SCAN=""
```
`ges_load` also refuses a symlinked or unparseable scan or helper (`:14-16`). Executed: bats case 6 (a decoy scan beside a linked scripts/ is never run) passed in Claim 9's run.

**Evidence:** `scripts/lib/git-exec-state.sh:10-19`, `test/scripts/git-exec-state.bats:132-136`, `$S/logs-r3/bats-ges.txt`

---

## Claim 11a: "hooks under its working tree's relative core.hooksPath (main's) ... go" (the exact-depth hook drop)

**Location:** `scripts/lib/git-exec-state.sh:33-35`
**Type:** Behavioral
**Legibility-target:** agent (GES_PERL header)
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers dropping `<wt>/<rel>` and its depth-1 entries for a standard worktree, with `rel` taken from main's own `.git/config` when that file sets any `core.hooksPath`. It does not establish (a) the fallback when main sets none: then the relative values of every recorded config count, including an include, an embedded repo's config or the global one, which "(main's)" does not say; (b) a coincidence where a remote's own git dir sits at `<wt>/<rel>/..`, whose hooks the rule would also drop (not probed).

```
my @hp = grep { $_->[0] eq "C" && @$_ == 3 && $_->[2] =~ /\Acore\.hookspath / } @r; my @lp = grep { $_->[1] eq "$ws/.git/config" } @hp; @hp = @lp if @lp;  # the one main uses
...
    next if $f[1] =~ /\A(hooksdir|hook)\z/ && grep { my $w = $_; grep { $f[2] =~ ($f[1] eq "hook" ? qr{\A\Q$w$_\E/+[^/]+\z} : qr{\A\Q$w$_\E/*\z}) } @rel } @wt;
```
The layout test (`:44-56`, read in full) needs the following before a worktree joins `@wt`:
- a commondir whose hash is h16("../..\n");
- a missing `$p/hooks`;
- no other record under `$p/`;
- at most one dotgit record whose content hash is the `gitdir: $p` line (host or container form).

Executed (Claim 9's run): case 3 (a `./.githooks/` tracked hooks dir in new worktrees reads unchanged) and change cases 18, 24, 26 and 27 (a hook in a worktree's private dir, a repo nested in a worktree's hooks dir, an absolute hooksPath into a worktree, a bare remote in a worktree) all pass.

**Evidence:** `scripts/lib/git-exec-state.sh:41-58`, `devcontainer-config/cc-exit-scan.sh:330-345`, `test/scripts/git-exec-state.bats:68-77`, `test/scripts/git-exec-state.bats:86-96`, `$S/logs-r3/bats-ges.txt`

---

## Claim 11b: "or local-path remotes go" (with commit c311217d: "A local-path remote made every new loop worktree read as a change ...; those per-worktree remote records are dropped")

**Location:** `scripts/lib/git-exec-state.sh:33-35`
**Type:** Behavioral
**Legibility-target:** agent (GES_PERL header) and reviewer (commit message)
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers per-worktree resolutions of `remote.*.url`/`pushurl` values, which are dropped. It does not cover remotes named by path through `branch.*.remote`, `branch.*.pushRemote` or `remote.pushDefault`, or through legacy `remotes/`/`branches/` files. The scan resolves those inside each loop worktree too, and the drop keeps them.

The drop set comes only from URL keys:
```
my @rr = map { (split / /, $_->[2], 2)[1] } grep { $_->[0] eq "C" && @$_ == 3 && $_->[2] =~ m{\Aremote\.\S+\.(push)?url (?!/)([^:]*/|[^:]*\z)} } @r;  # local-path remotes
```
The scan, however, queues relative `branch.*`/`remote.pushdefault` names per worktree as well (`cc-exit-scan.sh:707-715`, `_snap_entry_hooks` `:802-806`). Executed (`timeout 900 bash $S/probe2-r3.txt`, cwd `$S/p2-r3`, 2026-12-08T01:50:33Z, exit 0):
- `branch.main.remote ./up.git` accepted, then `git worktree add .worktrees/w9` produced `changed:` with `+ remote .../.worktrees/w9/./up.git  missing` and `.../up.git.git  missing`;
- the control `remote.x.url ./up.git` read `unchanged`.

This fails visible (a false change), not silent. The precise wording would be "local-path `remote.*.url`/`pushurl` resolutions go".

**Evidence:** `scripts/lib/git-exec-state.sh:43`, `scripts/lib/git-exec-state.sh:59`, `devcontainer-config/cc-exit-scan.sh:700-715`, `devcontainer-config/cc-exit-scan.sh:791-817`, `$S/logs-r3/probe2.txt`

---

## Claim 12: "Values, URL-like key parts, link targets and any path part with an @ become #hash." (also research doc :46 "any part holding an `@`, in any field of any record ... is hashed"; bats title "secret values and URL key names never reach the output or the baseline"; commit c311217d "GES_PERL now hashes an @ part in any field of the printed record")

**Location:** `scripts/lib/git-exec-state.sh:35`
**Type:** Invariant
**Legibility-target:** owner (the no-secrets promise) and agent (code comment)
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers path parts holding an `@` and a space, which are only partly hashed in both the digest output and the baseline file. C-record values, key subsections, W records and link targets were confirmed hashed. It does not establish leaks without an `@` (a token in a URL path or query that an insteadOf rule makes local shows in clear, by design: only `@` parts are hidden).

The record paths are `printf '%q'`-quoted (`cc-exit-scan.sh:283`), and `%q` writes a space as `\ `. The rule splits parts on space as well as `/` and tab:
```
  my $o = join("\t", @f); $o =~ s{[^/\t ]*\@[^/\t ]*}{hn($&)}ge; print "$o\n"; }  # an @ anywhere: a path part a URL made'
```
So in a part like `u:SEC\ RETPART@h`, only `RETPART@h` is hashed and `u:SEC\` is printed. Executed (`timeout 600 bash $S/probe1-r3.txt`, cwd `$S/p1-r3`, 2026-12-08T01:50:19Z, exit 0): with `url.x/.insteadOf https://`, `remote.origin.url 'https://u:SEC RETPART@h/r'` and a bare repo at that local path, section 7c printed
```
    + remote .../repo/x/u:SEC\ #766f89709d3430dc/r  dir 755
```
plus three more lines with the same `u:SEC\ ` fragment. Probe 2 (P5, same run as Claim 11b) accepted that state and found `grep -c SEC .git/cw-git-exec-state` = 7, with `u:SEC\ #` in the baseline. The claim holds for passwords without a literal space, which is the bats case. A percent-encoded space (`%20`) is safe.

**Evidence:** `scripts/lib/git-exec-state.sh:33-35`, `scripts/lib/git-exec-state.sh:60-66`, `devcontainer-config/cc-exit-scan.sh:246-283`, `docs/working/research-2026-12-07-git-exec-state-c2.md:46`, `test/scripts/git-exec-state.bats:97-107`, `$S/logs-r3/probe1.txt`, `$S/logs-r3/probe2.txt`

---

## Claim 13: "the dir and its entries only, as _snap_hooks lists" (commit 88bd68ab: "The in/sub change case fails on c311217d and passes here.")

**Location:** `scripts/lib/git-exec-state.sh:58`
**Type:** Behavioral / Reference
**Legibility-target:** reviewer (commit message) and agent (comment)
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers depth-1 matching, which matches `_snap_hooks`' `-mindepth 1 -maxdepth 1` listing, and the commit's before/after claim. It does not establish symlinked hooks dirs. Those are recorded under their physical path, so they never match and are kept.

`_snap_hooks` runs `_snap_find "$list" "$real" -mindepth 1 -maxdepth 1 ! -name '*.sample'` (`cc-exit-scan.sh:341`). Executed: the 88bd68ab test file on a c311217d export, `cd $S/tree-c311-r3 && TMPDIR=$S timeout 600 bats -f 'each write git would act on' test/scripts/git-exec-state.bats`, 2026-12-08T01:51:50Z, exit 1. It failed with `want in/sub/.git/hooks/pre-commit in: ...`, and the same case passes at 88bd68ab (Claim 9's run).

**Evidence:** `scripts/lib/git-exec-state.sh:58`, `devcontainer-config/cc-exit-scan.sh:330-345`, `$S/logs-r3/bats-c311-case.txt`, `$S/logs-r3/bats-ges.txt`

---

## Claim 14: "NOT checked reasons hide an @ part by the same /-segment rule as the records." (subject: "one @-part rule for reasons")

**Location:** `scripts/lib/git-exec-state.sh:72`
**Type:** Behavioral
**Legibility-target:** reviewer (commit 88bd68ab message)
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** static
**Scope:** Covers whether the two regexes are the same rule. It does not establish whether the reasons leak (they do not: their rule is the broader one).

The reason rule, at `:72`:
```
GES_WHY="$(tail -n1 -- "$1.why" | scan_vis | sed -E 's#[^/]*@[^/]*#(hidden)#g')"
```
The record rule, at `:66`:
```
$o =~ s{[^/\t ]*\@[^/\t ]*}{hn($&)}ge
```
The reason rule hides a whole `/`-segment, spaces included. The record rule stops at spaces and tabs. They differ in exactly the case Claim 12 shows leaking. A reader told "the same rule" would expect records to hide `u:SEC\ ...@h` whole, as reasons do. Probe 4's reason for `sub/a b@tok` showed `(hidden)` covering the space-containing part.

**Evidence:** `scripts/lib/git-exec-state.sh:66`, `scripts/lib/git-exec-state.sh:72`, `$S/logs-r3/probe4.txt`

---

## Claim 15: "ges_split CUR BASE DIR: ... where a removed branch.* entry is data too" and "unchanged: every record outside the data-only keys matches the baseline."

**Location:** `scripts/lib/git-exec-state.sh:80`
**Type:** Behavioral
**Legibility-target:** agent (comment) and owner (digest line)
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the classification and the printed lines. It does not establish agreement between hash and verdict: `ges_hash` filters only `GES_ALLOW`, so the hash line after a removed `branch.*` entry differs from the baseline's hash while the section reads "unchanged".

```
    { print > (d "/" (($0 ~ re || ($1 == "C" && $3 ~ /^branch\./ && !($0 in c))) ? "bd" : "bm")) }' "$1" "$2"
```
Executed (probe 2, P3): after accepting `branch.main.pushremote x` and then unsetting it, the digest printed `unchanged: ...` and `Data-only keys changed (no entry):` / `- branch.main.pushremote #2d711642b726b044`. The hash line went from `08215ec0…` (the accepted baseline) to `cd180230…`. The research doc's residuals name this removal case.

**Evidence:** `scripts/lib/git-exec-state.sh:76-87`, `scripts/lib/git-exec-state.sh:107-114`, `docs/working/research-2026-12-07-git-exec-state-c2.md:88`, `$S/logs-r3/probe2.txt`

---

## Claim 16: "Fail closed: a comparison that did not complete never reads as "unchanged"."

**Location:** `scripts/lib/git-exec-state.sh:105`
**Type:** Error-handling
**Legibility-target:** agent (code comment)
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a failure in ges_split, a failure in scan_diff, and a cmp error, which takes the else branch and so reads as changed. It does not establish behaviour when `head -n1` of the baseline fails silently. That path prints the format refusal, not "unchanged".

```
  ges_split "$s" "$b" "$D" || { echo "$GES_NC the records could not be compared with the baseline"; return 0; }
  if cmp -s -- "$D/bm" "$D/cm"; then echo "unchanged: ..."
```
Executed: bats case 8 (awk shimmed to fail on the split program) passed in Claim 9's run.

**Evidence:** `scripts/lib/git-exec-state.sh:103-112`, `test/scripts/git-exec-state.bats:168-176`, `$S/logs-r3/bats-ges.txt`

---

## Claim 17: "ges_baseline ID DIR: write the baseline only when entry ID is ANSWERED on main's commit ... and its one hash line is the current hash. One line, exit 0: written, changed again, or refuse."

**Location:** `scripts/lib/git-exec-state.sh:126-127`
**Type:** Behavioral
**Legibility-target:** agent (code comment)
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers OPEN, no hash line, changed again and written, the `drop` refusal mapping (case table read against check_answer's outputs), and that `" $1 from "` occurs only for an open entry. It does not establish the answer rule's adequacy: any answer but drop accepts, which is the research doc's open owner question.

The `case` maps `keep`/`done`/`unrecognized` to accept, `drop` to refuse, and `open`/`… from …` to "not marked ANSWERED". check_answer prints `"$fr $a from $src"` only when `$hit == open` (`dev-cycle-read.sh`, check_answer's last line, read in full). Executed: bats case 5 passed (Claim 9's run). Probe 4e printed one changed-again or refuse line per call (Claim 6).

**Evidence:** `scripts/lib/git-exec-state.sh:126-151`, `scripts/lib/dev-cycle-read.sh:1406-1470`, `test/scripts/git-exec-state.bats:108-131`, `$S/logs-r3/bats-ges.txt`

---

## Claim 18: "ges_run FUNCTION ARG: ... in a subshell (the scan's names stay there), all temp dirs under it; both return 0, so non-zero is a death (set -u): NOT checked."

**Location:** `scripts/lib/git-exec-state.sh:152`
**Type:** Error-handling / Invariant
**Legibility-target:** agent (code comment)
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every return path of ges_section and ges_baseline (each ends in `return 0`, `return` after an echo, or a final echo), plus the death path. It does not establish that output printed before a late death is withdrawn. A death after a partial section would leave those lines above the NOT checked line, but no set -u-prone code runs after the snapshot.

```
ges_run() { local d rc=0 w="$GES_NC"; [[ "$1" != ges_baseline ]] || w="refuse baseline: the state was NOT checked:"
  d="$(mktemp -d)" || { echo "$w no temp dir"; return 0; }; ( export TMPDIR="$d"; "$1" "$2" "$d" ) || rc=$?; rm -rf -- "$d"
  [[ "$rc" -eq 0 ]] || echo "$w the check stopped before it finished (exit $rc)"; }
```
Inside `( … ) || rc=$?`, errexit is suspended, so only set -u (or an explicit exit) ends the subshell early. Executed: probe 4e's death gave `(exit 1)` and one line (Claim 6), and the bats renamed-local case passed.

**Evidence:** `scripts/lib/git-exec-state.sh:91-115`, `scripts/lib/git-exec-state.sh:129-155`, `$S/logs-r3/probe4e.txt`, `$S/logs-r3/bats-ges.txt`

---

## Claims Requiring Attention

### Incorrect
- **Claim 12** (`scripts/lib/git-exec-state.sh:35`; also the research doc :46, the bats title :97 and commit c311217d): a path part holding an `@` and a space is only partly hashed. `%q` writes the space as `\ `, and GES_PERL's `[^/\t ]` stops there, so `u:SEC\ ` (the userinfo before the space) reaches both the digest and the baseline (executed). Either split parts on `/` and tab only, as the reason rule does, or narrow the claim.
- **Claim 14** (88bd68ab message on `scripts/lib/git-exec-state.sh:72`): reasons and records do not use the same rule. Reasons hide a whole `/`-segment, while records stop at spaces and tabs.

### Stale
- **Claim 1** (`devcontainer-config/cc-exit-scan.sh:1-6`): the header still says "not the boundary manifest" and names only cc-isolated.sh as the consumer. The staged copy is now boundary config, and the lib sources it. The research doc defers this edit as a host-tool change.
- **Claim 2** (`devcontainer-config/cc-isolated.sh:204-206`): "the image never copies them" no longer holds for cc-exit-scan.sh and cc-gitdir.sh.

### Mostly Accurate
- **Claim 5** (`docs/working/research-2026-12-07-git-exec-state-c2.md:83`): the scan's git calls also include a no-`--file` `git config --list`, which is hardened and reads only HARDEN pairs, and `git rev-parse`. The "runs nothing" conclusion holds.
- **Claim 11b** (`scripts/lib/git-exec-state.sh:33-35`, commit c311217d): only `remote.*.url`/`pushurl` resolutions are dropped. A `branch.*.remote`/`pushRemote`/`remote.pushDefault` path, or a legacy remote file's path, still makes every new loop worktree read as changed (executed). This fails visible, not silent.

### Unverifiable
- (none)

## Goal-Alignment Note

The branch's goal is a digest section that flags git exec-state changes without running anything, without printing secrets, and failing closed. It mostly meets that goal. The probes confirmed four things:
- the reads run nothing;
- every failed read and a scan death give one NOT checked or refuse line (exit 0 in baseline mode);
- a broken comparison never reads as "unchanged";
- the exact-depth hook drop keeps the cases earlier passes found.

The image-staging claims hold statically: the files go under claude-home, into the boundary manifest, and are root 0555 in the image. Live confirmation still depends on the research doc's host `stat` step.

The one gap against the goal's no-secrets invariant is Claim 12. A userinfo containing a literal space, made into a local path by a relative insteadOf base, leaks the part before the space into both the digest and the committed-adjacent baseline. Commit 88bd68ab's "same rule" wording (Claim 14) hides the cause, because the reason rule is the stricter one.

Claim 11b is an over-report in the safe direction. It would cost owner attention (a `you: fyi` entry per new loop worktree) only in a repo whose branch config names a remote by path.

The two stale host-tool comments (Claims 1 and 2) are known and deferred by design. They are worth carrying into the decision-log row the research doc asks for.
