# Code Fact-Check Report

**Repository:** claude-workflows (worktree `/workspace/.worktrees/wt-2026-12-07-git-exec-state-c2`, branch `feat/git-exec-state-c2`)
**Scope:** branch diff `git diff e9e38cce..HEAD` (10 files), plus enclosing code read from the worktree: `devcontainer-config/cc-exit-scan.sh` (whole), `devcontainer-config/install.sh` (`extract_commit`, `assemble`, `install_devcontainer`, `install_claude_home`), `devcontainer-config/Dockerfile` (COPY/RUN), `devcontainer-config/cc-isolated.sh` (`enforcement_files`), `devcontainer-config/link-claude-home.sh`, `scripts/lib/dev-cycle-read.sh` (`git_harden`, `main_entry`, `ANSWER_AWK`, `check_answer`, `rawfile`), and both commit messages
**Commit:** a0585514
**Replication:** k=1 (loop pass, decision 031)
**Checked:** 2026-12-07 (executions ran 2026-12-08T00:59Z to 01:02Z UTC)
**Total claims checked:** 29 (28 numbered, claim 10 split into 10a and 10b)
**Summary:** 20 verified, 5 mostly accurate, 1 stale, 2 incorrect, 1 unverifiable

Hallucination-pattern log (`docs/reviews/hallucination-patterns.md`) read: it holds only the template line, so there are no logged patterns to compare against. No claim below matches a fabrication pattern.

Execution outputs are in the review scratch dir `/tmp/tmp.vyuElcJHiL/2026-12-07-git-exec-state-c2/fc1/` (the brief allows scratch files only there, so no `docs/reviews/execution-logs/` copy was written):
- `bats-ges.txt`: `timeout 600 bats test/scripts/git-exec-state.bats`, cwd the worktree, exit 0, 2026-12-08T00:59:35Z, 8/8 ok
- `bats-cci.txt`: `bats test/cc-isolated-functions.bats -f 'stages committed|Aborted|PAYLOAD is hashed'`, then `-f 'assembles the payload when every source'`, cwd the worktree, exit 0 both, 01:00:50Z, 3/3 ok
- `bats-blo.txt`: `bats test/scripts/build-loop-orchestrator.bats -f "image-lag paths are GATE_CODE|Start and digest|GATE_CODE"`, exit 0, 01:02:17Z, 2/2 ok
- `probe1.sh` / `probe1.out`: `timeout 300 bash probe1.sh <scratch>`, exit 0, 01:00:14Z (a token reaching output; hooks under an absolute hooksPath into a loop worktree)
- `probe2.sh` / `probe2.out`: `timeout 300 bash probe2.sh <scratch>`, exit 0, 01:00:26Z (a renamed scan local under `set -u`)
- `probe3.sh` / `probe3.out`: `timeout 120 bash probe3.sh <scratch>`, exit 0, 01:02:06Z (`--git-exec-baseline` usage and exit codes)
- `digest.txt` / `digest.err`: `timeout 300 bash scripts/dev-cycle.sh`, cwd the worktree, exit 0, 01:01:14Z, 6 s wall clock

All probes ran in `mktemp -d` dirs under the scratch dir. Each one removed its own dir, and no process was left running.

**Legibility-target** (a field the caller asked for): who has to read the claim correctly. *maintainer* is whoever edits the lib or the scan next; *owner* is the human who answers the `you:` entries and reviews releases; *loop* is the dev-cycle agent that follows the skill text.

---

## Claim 1: "scripts/lib/git-exec-state.sh sources the exit scan from ../../devcontainer-config/, as in the repo."

**Location:** `devcontainer-config/install.sh:510-512`
**Type:** Behavioral / Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers that `install_devcontainer` writes the commit's two files into `claude-home/devcontainer-config/` of the stage, mirroring the repo layout the lib resolves; does not establish the image result (that needs a release; see claim 5).
**Legibility-target:** maintainer

```bash
# devcontainer-config/install.sh:511-512
  mkdir "$stage/claude-home/devcontainer-config" || exit 1
  extract_commit "$STAGED_COMMIT" "$stage/claude-home/devcontainer-config" devcontainer-config/cc-exit-scan.sh devcontainer-config/cc-gitdir.sh
```
`extract_commit` writes each path to `<dir>/<basename>`: `mv "$dir/.extract/$item" "$dir/$(basename "$item")"` (`install.sh:294-296`). That gives `claude-home/devcontainer-config/cc-exit-scan.sh`, which is `<lib>/../../devcontainer-config/` once `claude-home/` is the root (`scripts/lib/git-exec-state.sh:14`). The staging tests at `test/cc-isolated-functions.bats:902` and `:921` passed. They assert the staged copy holds the committed bytes, and that an uncommitted edit is not staged (`bats-cci.txt`).

**Evidence:** `devcontainer-config/install.sh:268-330`, `devcontainer-config/install.sh:482-522`, `scripts/lib/git-exec-state.sh:14`, `test/cc-isolated-functions.bats:899-921`, `bats-cci.txt`

---

## Claim 2: "`PAYLOAD` already stages `cc-exit-scan.sh` and `cc-gitdir.sh` into the config dir ...; `CLAUDE_HOME_SRC` entries become `/opt/claude-workflows/<basename>` and `link-claude-home.sh` links a fixed list of seven names."

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:16`
**Type:** Configuration / Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the PAYLOAD and CLAUDE_HOME_SRC lists, the basename staging and link-claude-home's ENTRIES; does not establish the `devcontainer.json` `build.context` value (not opened).
**Legibility-target:** maintainer

`install.sh:121`: `PAYLOAD=(devcontainer.json Dockerfile ... cc-exit-scan.sh cc-gitdir.sh ... claude-home)`. `install.sh:146`: `CLAUDE_HOME_SRC=(global-instructions/CLAUDE.md skills workflows guides patterns hooks scripts)`. These are staged by basename through `extract_commit` (`install.sh:296`). `link-claude-home.sh:50`: `ENTRIES=(skills workflows guides patterns hooks scripts CLAUDE.md)`, which is seven names and no `devcontainer-config`.

**Evidence:** `devcontainer-config/install.sh:121`, `devcontainer-config/install.sh:146`, `devcontainer-config/install.sh:296`, `devcontainer-config/link-claude-home.sh:50-53`

---

## Claim 3: "`COPY claude-home/ /opt/claude-workflows/`, then a RUN that makes the tree root-owned, dirs 0555, `.sh` 0555."

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:17` (also pre-mortem item 2, `:67`)
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the Dockerfile text; does not establish the built image's modes (the research doc's post-release `stat` paste is the check for that).
**Legibility-target:** owner, maintainer

```dockerfile
# devcontainer-config/Dockerfile:508, 525-528
COPY claude-home/ /opt/claude-workflows/
  chown -R root:root /opt/claude-workflows && \
  find /opt/claude-workflows -type d -exec chmod 0555 {} + && \
  find /opt/claude-workflows -type f -exec chmod 0444 {} + && \
  find /opt/claude-workflows -type f \( -name '*.sh' -o -name '*.py' \) -exec chmod 0555 {} + && \
```
(excerpt from the RUN at `:523-537`, which continues with the cc-egress and sudoers lines; read)

**Evidence:** `devcontainer-config/Dockerfile:508`, `devcontainer-config/Dockerfile:523-537`

---

## Claim 4: "decision-log row 71 keeps host tools out of the boundary manifest and bars any COPY of one (pinned by `test/cc-isolated-functions.bats` "every regular file in install.sh's PAYLOAD is hashed") ... Built first, and refused by that test"

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:30`
**Type:** Reference / Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers row 71's text, the test's COPY check and the test passing at HEAD; does not re-run the test against a7bc088a's Dockerfile COPY ("refused by that test" was read from the test's logic, not re-executed).
**Legibility-target:** maintainer

`docs/decisions/log.md:94` (row 71): "`cc-exit-scan.sh`, `cc-gitdir.sh` and `cc-push.sh` leave `enforcement_files()` for `host_tool_files()`." The test's COPY loop (`test/cc-isolated-functions.bats:1040-1042`) is `if echo "$host" | grep -qx "${copied%/}"; then echo "the image COPYs host tool $copied"; return 1; fi`. It reads the second field of each `^COPY` line, which for a7bc088a's `COPY cc-exit-scan.sh cc-gitdir.sh ...` is `cc-exit-scan.sh`, a host tool. The test passes at HEAD (`bats-cci.txt`, test 2).

**Evidence:** `docs/decisions/log.md:94`, `test/cc-isolated-functions.bats:1016-1048`, `bats-cci.txt`

---

## Claim 5: "the files are then part of `claude-home`, which the boundary manifest hashes, so a scan change re-blesses and rebuilds the image; ... the bare-host install is untouched" (also pre-mortem items 3 and 4: "`install_claude_home` (the bare-host copy) still installs the seven `CLAUDE_HOME_SRC` entries")

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:34`, `:68-69`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `enforcement_files`' claude-home walk and the staging being in `install_devcontainer` only; does not establish the rebuild trigger end to end (that the launcher rebuilds on a manifest change; not traced here).
**Legibility-target:** owner, maintainer

```bash
# devcontainer-config/cc-isolated.sh:161
    if [ -d claude-home ]; then find claude-home \( -type f -o -type l \) | LC_ALL=C sort; fi
```
This lists every file under `claude-home/`, `devcontainer-config/cc-*.sh` included. The bare-host path calls `assemble "$stage"` (`install.sh:912`), which extracts only `CLAUDE_HOME_SRC` (`install.sh:349`). The new `mkdir`/`extract_commit` lines are in `install_devcontainer` alone: `rg -n '^\s*assemble '` finds only `:509` and `:912`, and the staging sits after `:509`. The test "install.sh assembles the payload when every source is present" passed (`bats-cci.txt`).

**Evidence:** `devcontainer-config/cc-isolated.sh:141-163`, `devcontainer-config/install.sh:340-349`, `devcontainer-config/install.sh:509-512`, `devcontainer-config/install.sh:912`, `bats-cci.txt`

---

## Claim 6: "The lib finds the scan at `<lib>/../../devcontainer-config/` by its physical path (`cd -P`), so a run through `~/.claude/scripts` (a link into the image) cannot pick up a file a session wrote beside the link (tested)" / "By physical path: run through a link to scripts/, a logical ../.. names a dir a session can write."

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:36`, `scripts/lib/git-exec-state.sh:13-14`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers resolution through a symlinked `scripts/` dir while `dev-cycle.sh`'s `SCRIPT_DIR` is logical; does not establish behaviour when `lib/` itself, or the lib file, is the link (the lib file is refused by `ges_ok`'s `! -L`; a linked `lib/` dir was not tested).
**Legibility-target:** maintainer

```bash
# scripts/lib/git-exec-state.sh:14
GES_SCAN="$(cd -P -- "$(dirname -- "${BASH_SOURCE[0]}")/../.." 2>/dev/null && pwd -P)" && GES_SCAN="$GES_SCAN/devcontainer-config/cc-exit-scan.sh" || GES_SCAN=""
```
`dev-cycle.sh:118` sets `SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"`, which is logical. `BASH_SOURCE[0]` is therefore `<link>/scripts/lib/git-exec-state.sh`. `cd -P` hands `<link>/scripts/lib/../..` to the kernel without logical canonicalisation, so `..` is taken after `<link>/scripts` resolves to the real tree. Bats test 6 sets this up: a link to `scripts/` with a decoy `cc-exit-scan.sh` beside it that would `touch` a marker. It passed, with no marker and with "no baseline" printed, so the real scan was the one loaded (`bats-ges.txt`). The logical `SCRIPT_DIR` therefore does not matter for the scan path.

**Evidence:** `scripts/lib/git-exec-state.sh:14-22`, `scripts/dev-cycle.sh:118`, `scripts/dev-cycle.sh:233-235`, `test/scripts/git-exec-state.bats:135-154` (worktree lines), `bats-ges.txt`

---

## Claim 7: "every value hashed (GES_PERL: a URL can hold a token)" (lib header); "File paths stay readable: they are what the owner acts on, and a local path is not a credential." (research doc); "values hashed" (`dev-cycle.sh:809`)

**Location:** `scripts/lib/git-exec-state.sh:7`, `docs/working/research-2026-12-07-git-exec-state-c2.md:46`, `scripts/dev-cycle.sh:809`
**Type:** Invariant / Error-handling
**Verdict:** Incorrect
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers one demonstrated route by which the userinfo of a remote URL reaches section 7c's output (and so the baseline and any entry that quotes the records) as part of an F-record path; does not enumerate every route, and does not decide whether the trigger is in scope under S1.
**Legibility-target:** owner (entries quoting section 7c are committed), maintainer

The scan turns a rewritten URL into a local path when an `insteadOf` base is relative. `_snap_match` builds `"${_snap_rbases[ri]}${u:${#p}}"` (`cc-exit-scan.sh:459`). `_snap_remote` treats `x/u:TOKEN@h/r` as a local path because the part before `:` contains `/` (`cc-exit-scan.sh:378`). It then records it with `_snap_file remote "$c"` (`cc-exit-scan.sh:385`), and the path field is `printf '%q' "$p"` (`:281`). GES_PERL rewrites only F attrs, C keys and values, and W field 3. It leaves an F record's path (field 3) unchanged: `if ($f[0] eq "F" && @f == 4) { ... $f[3] =~ s/...` (`git-exec-state.sh:63-67`). Probe 1, with `remote.origin.url 'https://u:SECRETTOK@h/r'` and `url.x/.insteadOf 'https://'`, printed in section 7c:
```
    + remote <repo>/x/u:SECRETTOK@h/r  missing
    + remote <repo>/x/u:SECRETTOK@h/r.git  missing
```
(`probe1.out`, lines A). The same F-path channel carries other value-derived paths in plain text: `core.hooksPath`, `include.path` and `core.attributesFile` targets (bats test 2 relies on `$HOME/ga` appearing). A `_snap_fail` reason such as `cannot read link %s` or `cannot enter %s` on such a path reaches `GES_WHY` through `tail -n1 ... | scan_vis` (`git-exec-state.sh:79-80`). That last route is paraphrased — no quote available because it was not executed, only traced through `_snap_file` (`cc-exit-scan.sh:252,260`). The C-record hashing itself holds (claim 8). The trigger needs a relative-base `insteadOf` rule, which is uncommon. The flaw is that the stated invariant ("every value", "a local path is not a credential") is broader than the code delivers.

**Evidence:** `devcontainer-config/cc-exit-scan.sh:281`, `devcontainer-config/cc-exit-scan.sh:370-393`, `devcontainer-config/cc-exit-scan.sh:449-463`, `scripts/lib/git-exec-state.sh:63-73`, `scripts/lib/git-exec-state.sh:79-80`, `probe1.sh`, `probe1.out`

---

## Claim 8: "Every C record's value becomes `#` and 16 hex of its sha256; a key's subsection prints only when it is plain (`[A-Za-z0-9._/-]`) ... W records' values and symlink targets are hashed too ... The config file's own content hash is dropped from its F record" / "Values, URL-like key parts and link targets become "#" and 16 hex of their sha256."

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:46`, `scripts/lib/git-exec-state.sh:40`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers GES_PERL's rewrite of C keys and values, W field 3, `link -> T ...` attrs, and the dropped hash on `config`/`include` F records; does not cover F record paths (claim 7). Note: the F hash is also dropped for `include` records, not only "the config file's".
**Legibility-target:** maintainer

```perl
# scripts/lib/git-exec-state.sh:66-71
    $f[3] =~ s/\Alink -> (.*) (file [0-9a-f]{16}|dir|other|dangling)\z/"link -> " . hn($1) . " $2"/se;
    $f[3] =~ s/(file(?: [0-7]+)?) [0-9a-f]{16}\z/$1/ if $f[1] eq "config" || $f[1] eq "include"; }
  elsif ($f[0] eq "C" && @f == 3) { my ($k, $v) = split / /, $f[2], 2; $v //= "";
    if (my ($s, $u, $v2) = $k =~ /\A([a-z0-9-]+)\.(.+)\.([a-z0-9-]+)\z/s) { $k = "$s." . nm($u) . ".$v2" } elsif ($k !~ /\A[a-z0-9-]+\.[a-z0-9-]+\z/) { $k = hn($k) }
    $f[2] = "$k " . hn($v); }
  elsif ($f[0] eq "W" && @f == 3) { $f[2] = hn($f[2]) }
```
The link shapes match the scan: `attrs="link -> $(printf '%q' "$t")"` plus ` file $h` (no mode), ` dir`, ` other` or ` dangling` (`cc-exit-scan.sh:253-266`). A subsection containing a space splits early on `split / /`, but the leftover key then fails both patterns or has a non-plain subsection, so it is hashed, and the rest goes into the hashed value. Bats test 4 (`SECRET1` in a URL value, `SECRET2` in an `insteadOf` subsection, checked in the output and in `.git/cw-git-exec-state`) passed (`bats-ges.txt`).

**Evidence:** `scripts/lib/git-exec-state.sh:42-73`, `devcontainer-config/cc-exit-scan.sh:246-282`, `devcontainer-config/cc-exit-scan.sh:492-497`, `test/scripts/git-exec-state.bats` test 4, `bats-ges.txt`

---

## Claim 9: "<x>/worktrees/<n> (plain bytes only) is in git's layout when it holds a "../.." commondir, no hooks dir and nothing else, and at most one .git file names it: its records, hooks dirs missing below it and its working tree's hooks go." (research: "... A hooks dir missing under it, and its working tree's hooks under a relative `core.hooksPath`, go too")

**Location:** `scripts/lib/git-exec-state.sh:37-39`, `docs/working/research-2026-12-07-git-exec-state-c2.md:51`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the candidate test, the record shapes it matches and the drop set; does not establish that the drop is limited to hooks reached through a relative `core.hooksPath`. It is not: any `hooksdir`/`hook` record under a dropped worktree's root, outside a `/.git/` path, is dropped whichever config named it.
**Legibility-target:** maintainer

The layout test matches the scan's records. A candidate is `F commondir-file <p>/commondir` with attrs `file MODE h16("../..\n")` (`git-exec-state.sh:48-51`), and the scan writes `file $m $h` for a regular file (`cc-exit-scan.sh:271`). "No hooks dir" requires `hooksdir <p>/hooks missing`; any other F record under `<p>/` sets `$odd` (`:56-58`). "At most one .git" is `@d <= 1` (`:60`). The `.git` match compares `file MODE H` with `gitdir: <p>\n` in either the physical or the `/workspace` form (`:54`). The over-statement is in the final pass:
```perl
# scripts/lib/git-exec-state.sh:65
    next if $f[1] =~ /\A(hooksdir|hook)\z/ && grep { index($f[2], $_) == 0 && index(substr($f[2], length($_) - 1), "/.git/") < 0 } @wt;
```
This keys on the path prefix only. In probe 1 B, `core.hooksPath` was set in the main config to an **absolute** dir inside loop worktree `.worktrees/in`. The section printed no `myhooks` line, and was byte-identical, hash included, before and after `pre-commit` was added there (`probe1.out`, lines B). The `core.hookspath` C entry itself still shows as a change, so the plant of the setting is seen. The hooks under it are outside both the hash and the diff. The same applies to an embedded repo inside a loop worktree with its own relative hooksPath. Its hooks dir sits outside `/.git/`, so it is dropped too (paraphrased — no quote available because this follows from the same line 65 and was not run separately). Bats test 3, which covers the relative-hooksPath case the comment describes, passed.

**Evidence:** `scripts/lib/git-exec-state.sh:47-65`, `devcontainer-config/cc-exit-scan.sh:271`, `devcontainer-config/cc-exit-scan.sh:329-343`, `devcontainer-config/cc-exit-scan.sh:866-937`, `probe1.sh`, `probe1.out`, `bats-ges.txt`

---

## Claim 10a: "via the scan's _snap_config under git_exec_snapshot's locals" / "`ges_global` records ... through the scan's own `_snap_config`, under `git_exec_snapshot`'s locals"

**Location:** `scripts/lib/git-exec-state.sh:23-28`, `docs/working/research-2026-12-07-git-exec-state-c2.md:52`
**Type:** Invariant
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the comparison of the two `local` lists and the read-before-write status of each omitted name; does not establish behaviour against future scan versions.
**Legibility-target:** maintainer

`git_exec_snapshot` declares `local ws="$1" _snap_lws="${2:-}" ...` and `local _snap_rhs=0 _snap_rhn=0 _snap_rrs=0 _snap_rrn=0 _snap_lgs=0 _snap_lgn=0` (`cc-exit-scan.sh:955,961`). `ges_global` declares every array, associative array and counter, but not `_snap_lws` or those six scalars (`git-exec-state.sh:26-28`). The omission is harmless today. `_snap_lws` is only read as `${_snap_lws:-}` (`cc-exit-scan.sh:560`, and `_snap_logical` is reached only from `_snap_host_config`, which `ges_global` does not call). `_snap_cfg_hooks` assigns `_snap_rhs=...` before any read (`:678`), and `_snap_legacy` assigns `_snap_lgs=` (`:761`). They become globals of the `ges_run` subshell. So it is "the locals the reached code needs", not a reproduction of the full list.

**Evidence:** `devcontainer-config/cc-exit-scan.sh:954-961`, `devcontainer-config/cc-exit-scan.sh:559-565`, `devcontainer-config/cc-exit-scan.sh:673-683`, `devcontainer-config/cc-exit-scan.sh:739-762`, `scripts/lib/git-exec-state.sh:25-35`

---

## Claim 10b: "That couples the lib to the scan's private names; a renamed one fails closed under `set -u` (NOT checked)." / pre-mortem 5: "`ges_global` breaks under `set -u` and the section says NOT checked"

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:52`, `:70`; `scripts/lib/git-exec-state.sh:24` ("a renamed one fails, set -u")
**Type:** Error-handling
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a rename of a scalar the reached code reads (`_snap_bytes`→`_snap_nbytes` in a copy of the scan); does not cover renames read with a `:-` default (those would not fail at all).
**Legibility-target:** loop (the skill tells it to copy the hash line or the NOT checked line), maintainer

An unbound variable under `set -u` exits the whole `ges_run` subshell. The `|| { GES_WHY=...; return 1; }` handler in `ges_snapshot` (`git-exec-state.sh:79-80`) never runs:
```bash
# scripts/lib/git-exec-state.sh:161
ges_run() { local d rc=0; d="$(mktemp -d)" || { echo "$GES_NC no temp dir"; return 0; }; ( "$1" "$2" "$d" ) || rc=$?; rm -rf -- "$d"; return "$rc"; }
```
`dev-cycle.sh` calls it as `ges_run ges_section "$rec" || true` (`:811`). Probe 2 ran the digest with that rename. It printed the `## 7c. Git exec state` heading and then nothing: no NOT checked line and no hash line. The digest exited 0, and stderr was empty, because the error text went into `$1.why` inside the dead subshell (`probe2.out`). A bash control confirmed the mechanism: `( { f; } || echo caught )` with an unbound read in `f` never printed `caught`, subshell rc=1 (GNU bash 5.2.15). "Fails" is true, but "closed ... NOT checked" is not. The section is silent, which the skill's 7c lines ("Copy section 7c's hash line, or its NOT checked line") do not cover. In `--git-exec-baseline` mode the same death prints no line and exits 1, against the header's "One line, exit 0" (paraphrased — no quote available because it follows from `dev-cycle.sh:238`'s `ges_run ges_baseline ...; exit` and was not run separately). The bats suite does run against the real scan, so a rename would show there before a merge, as pre-mortem 5's second half says.

**Evidence:** `scripts/lib/git-exec-state.sh:24-35`, `scripts/lib/git-exec-state.sh:75-83`, `scripts/lib/git-exec-state.sh:161`, `scripts/dev-cycle.sh:236-238`, `scripts/dev-cycle.sh:808-812`, `probe2.sh`, `probe2.out`

---

## Claim 11: "The reads run nothing (H1)" / pre-mortem 6: "it reads config with `git config --file --no-includes` from `/` and files with find, stat and sha256sum; tested with a planted hook, fsmonitor and filter that write a marker (none written, while unhardened `git status` writes it)"

**Location:** `scripts/lib/git-exec-state.sh:8-9`, `docs/working/research-2026-12-07-git-exec-state-c2.md:71`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the scan's config reads, the lib's own git calls (`git rev-parse --git-common-dir` in `ges_base`, `git cat-file` in `ges_baseline`, both under `git_harden`) and the planted-hook/fsmonitor/filter test; does not establish freedom from every exec-capable git setting (the scan's own LIMITS apply).
**Legibility-target:** owner, maintainer

`cc-exit-scan.sh:488` runs `(cd / && git --no-pager config --file "$f" --no-includes --null --list)`. The lib's own repo git calls run after `git_harden` (`dev-cycle.sh:157`), which exports `core.hooksPath=/dev/null core.fsmonitor=false core.attributesFile=/dev/null` and `GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1` (`dev-cycle-read.sh:360,372`). Bats test 7 plants hooks, `core.fsmonitor` and a clean/smudge filter that touch a marker. It runs both modes, asserts no marker, then shows that unhardened `git status` creates it. It passed (`bats-ges.txt`).

**Evidence:** `devcontainer-config/cc-exit-scan.sh:488`, `scripts/lib/dev-cycle-read.sh:360-373`, `scripts/dev-cycle.sh:157`, `scripts/lib/git-exec-state.sh:87`, `test/scripts/git-exec-state.bats` test 7, `bats-ges.txt`

---

## Claim 12: "the full digest took 14 s on this checkout (warm cache; the snapshot alone took 42 s cold), once per iteration"

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:76`
**Type:** Performance
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers one warm run of the full digest at HEAD; does not reproduce the 42 s cold figure (the cache state cannot be reset here).
**Legibility-target:** owner

`timeout 300 bash scripts/dev-cycle.sh` took 6 s wall clock, exit 0, at 2026-12-08T01:01:14Z (`digest.txt`). That is within the claim's order of magnitude, but the figure varies with the machine and the cache. To verify the 42 s, a cold-cache run on the same host is needed.

**Evidence:** `docs/working/research-2026-12-07-git-exec-state-c2.md:76`, `digest.txt`, `digest.err`

---

## Claim 13: "C1's R5 is otherwise covered by the scan's symlink walk" / "... which closes C1's R7"

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:51`, `:76`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers R5 (no `-H` on the modules walk, depth-blind prune) and R7 (hash and diff silencing different worktree records) as written in the C1 rubric at 363cb9e9; does not cover a symlinked `modules/` whose target is outside the checkout, which the doc names as a residual.
**Legibility-target:** owner

The C1 rubric at 363cb9e9 defines R5 as "The modules walk's `find` has no `-H` ... and prunes `objects`/`refs`/`logs` at any depth" and R7 as "The hash and the diff silence different worktree records". The scan has no prune: `_snap_find "$list" "$real" -mindepth 2 -name HEAD` (`cc-exit-scan.sh:859`). Its link loop walks a linked dir inside the checkout for git dirs: `if [ -n "$_snap_linkdir" ] && _snap_inside_ws "$_snap_linkdir"; then ... _snap_nested "$c"` (`:929-932`). In the lib, one filtered record set (`$1`) feeds both `ges_hash` and `ges_split` (`git-exec-state.sh:103,115`), so hash and diff cannot disagree. Bats test 3 (relative-hooksPath loop worktrees, unchanged) passed (`bats-ges.txt`).

**Evidence:** `git show 363cb9e9:docs/reviews/code-review-rubric-2026-12-03-feat-git-exec-state-digest.md` lines 20-22, `devcontainer-config/cc-exit-scan.sh:852-864`, `devcontainer-config/cc-exit-scan.sh:922-936`, `scripts/lib/git-exec-state.sh:100-124`, `bats-ges.txt`

---

## Claim 14: "(the lib's GATE_CODE: scripts/build-loop.sh, d6.sh, dev-cycle.sh, questions.sh, anything under scripts/lib/ or skills/dev-cycle/, and devcontainer-config/cc-exit-scan.sh and cc-gitdir.sh)"

**Location:** `scripts/build-loop.sh:554-557`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the paraphrase against the regex; does not establish `--approved`'s use of it (unchanged code).
**Legibility-target:** maintainer

`dev-cycle-read.sh:1064`: `GATE_CODE='^scripts/(build-loop|d6|dev-cycle|questions)\.sh$|^scripts/lib/|^skills/dev-cycle/|^devcontainer-config/cc-(exit-scan|gitdir)\.sh$'`. Each alternative maps to one item of the header paraphrase.

**Evidence:** `scripts/build-loop.sh:552-557`, `scripts/lib/dev-cycle-read.sh:1064`

---

## Claim 15: "--git-exec-baseline write section 7c's baseline ... once Q-NNN is ANSWERED on the default branch with the current hash. One line, exit 0: "baseline written: HASH", "changed again: ..." or "refuse baseline: WHY"." and "1 bad usage (for --git-exec-baseline, an argument that is not one Q-NNN) ... or no default branch (for ... --git-exec-baseline)"

**Location:** `scripts/dev-cycle.sh:91-93`, `scripts/dev-cycle.sh:111-113`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the argument checks, the default-branch requirement, the refusal, the changed-again and written outcomes, and exit codes on those paths; does not cover the `set -u` death path (claim 10b) or `ges_run`'s "no temp dir" line, which is a fourth line shape.
**Legibility-target:** loop

`dev-cycle.sh:145-146`: `--git-exec-baseline) CHECK="$1"; CHECK_ARGS=("${2:-}")` and `[[ $# -eq 2 && "${2:-}" =~ ^Q-[0-9]+$ ]] || { echo "$1 needs one Q-NNN" >&2; exit 1; }`. Probe 3: `foo`, `Q-1 extra` and no argument each gave rc=1. A repo with only `trunk` gave "needs a default branch ... found none", rc=1. With `main` and no entry: "refuse baseline: no such entry ...", rc=0 (`probe3.out`). Bats test 5's `bmode` asserts status 0 for refusal, "changed again" and "baseline written" (`bats-ges.txt`).

**Evidence:** `scripts/dev-cycle.sh:91-93`, `scripts/dev-cycle.sh:145-146`, `scripts/dev-cycle.sh:230-238`, `scripts/lib/git-exec-state.sh:135-159`, `probe3.sh`, `probe3.out`, `bats-ges.txt`

---

## Claim 16: "Read-only but for --git-exec-baseline: writes nothing to the repo (one temp file and temp directories, removed on exit or after section 7c). Section 7c reads the main checkout's whole working tree (cc-exit-scan.sh's snapshot)."

**Location:** `scripts/dev-cycle.sh:109`
**Type:** Invariant
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the repo-write property and temp cleanup on the normal and `return 1` paths; does not hold for the `set -u` death path, where `ges_global`'s own `mktemp -d` (made in `$TMPDIR`, not inside `ges_run`'s dir) is left behind.
**Legibility-target:** maintainer

Section 7c's writes all go to `ges_run`'s temp dir (`$1.raw`, `.why`, `.kept`, `cm`/`cd`/`bm`/`bd`, `git-exec-state.sh:79-81,91`), which is removed after the subshell (`:161`). `git_exec_snapshot` and `ges_global` each remove their own `mktemp -d` on return (`cc-exit-scan.sh:1037`, `git-exec-state.sh:35`). If the subshell dies mid-`ges_global` (claim 10b), line 35's `rm -rf -- "$_snap_tmp"` never runs, so a temp dir outlives the run. "Whole working tree" is accurate: `_snap_find "$list" "$_snap_ws" -mindepth 2 -name .git` (`cc-exit-scan.sh:995`).

**Evidence:** `scripts/dev-cycle.sh:109`, `scripts/lib/git-exec-state.sh:25-35`, `scripts/lib/git-exec-state.sh:75-83`, `scripts/lib/git-exec-state.sh:161`, `devcontainer-config/cc-exit-scan.sh:986-1037`

---

## Claim 17: "devcontainer-config/cc-exit-scan.sh and cc-gitdir.sh because the digest's section 7c sources them (lib/git-exec-state.sh). All reach a session only from a release"

**Location:** `scripts/lib/dev-cycle-read.sh:1059-1061`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the sourcing chain and that the session's copy is the image's; does not establish how the host launcher's separate copy is updated (host tools, row 71).
**Legibility-target:** maintainer

`git-exec-state.sh:21`: `source "$GES_SCAN"`. `cc-exit-scan.sh:12` in turn runs `source "$(dirname -- "$(readlink -f -- "${BASH_SOURCE[0]}")")/cc-gitdir.sh"`. In a session, `GES_SCAN` resolves physically under `/opt/claude-workflows/` (claim 6), which only an image build fills (claim 3).

**Evidence:** `scripts/lib/dev-cycle-read.sh:1056-1064`, `scripts/lib/git-exec-state.sh:14-22`, `devcontainer-config/cc-exit-scan.sh:12`

---

## Claim 18: "(sourced from the image's copy, which the Dockerfile adds)"

**Location:** `scripts/lib/git-exec-state.sh:5`
**Type:** Architectural / Staleness
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers who places the file in the image; does not affect behaviour.
**Legibility-target:** maintainer

The Dockerfile adds it only as part of `COPY claude-home/` (`Dockerfile:508`), after `install.sh` stages it into `claude-home/devcontainer-config/` (`install.sh:511-512`). The wording is left over from a7bc088a, where a dedicated `COPY cc-exit-scan.sh cc-gitdir.sh /opt/claude-workflows/devcontainer-config/` existed. a0585514 removed it. Precise version: "the image's copy, which install.sh stages into claude-home/".

**Evidence:** `scripts/lib/git-exec-state.sh:5`, `devcontainer-config/Dockerfile:508`, `devcontainer-config/install.sh:510-512`, `git show a7bc088a -- devcontainer-config/Dockerfile`

---

## Claim 19: "compared with a baseline in the common git dir that only ges_baseline writes"

**Location:** `scripts/lib/git-exec-state.sh:7-8`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the lib's code paths; does not establish that nothing else writes that path (S1).
**Legibility-target:** maintainer

The only write to `$b` is `{ echo "$GES_HDR"; cat -- "$2/now"; } > "$t" && mv -f -- "$t" "$b"` inside `ges_baseline` (`git-exec-state.sh:156-157`). `ges_section` only tests and reads `$b` (`:104-115`). Bats test 5 snapshots every file under `.git` and `$HOME` around the baseline write and asserts nothing else changed (`bats-ges.txt`).

**Evidence:** `scripts/lib/git-exec-state.sh:87`, `scripts/lib/git-exec-state.sh:100-124`, `scripts/lib/git-exec-state.sh:138-159`, `bats-ges.txt`

---

## Claim 20: "a failed read is "NOT checked — WHY" (H2)"

**Location:** `scripts/lib/git-exec-state.sh:9`
**Type:** Error-handling
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every failure the scan reports through `_snap_fail`/`return 1` and the lib's own `||` arms; does not hold for an unbound-variable death in the sourced code (claim 10b), which prints nothing.
**Legibility-target:** loop, maintainer

```bash
# scripts/lib/git-exec-state.sh:79-80
  { git_exec_snapshot "$ws" "$ws" && ges_global "$ws"; } > "$1.raw" 2> "$1.why" \
    || { GES_WHY="$(tail -n1 -- "$1.why" | scan_vis)"; GES_WHY="${GES_WHY:-a read failed}"; return 1; }
```
`ges_section` turns that into `echo "$GES_NC $GES_WHY"` (`:102`). Bats test 6 passed for an unparseable global include, a `chmod 000` hooks dir, an unsearchable `worktrees/lw` and a missing scan. Test 8 passed for a failing comparison (`bats-ges.txt`). The exception is in claim 10b.

**Evidence:** `scripts/lib/git-exec-state.sh:75-83`, `scripts/lib/git-exec-state.sh:100-124`, `bats-ges.txt`, `probe2.out`

---

## Claim 21: "records of ~/.gitconfig, XDG git/config and git/attributes (hardened git reads none)"

**Location:** `scripts/lib/git-exec-state.sh:23`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the three paths and that hardened git skips global and system config; does not cover `GIT_CONFIG_*` environment config (a named residual).
**Legibility-target:** maintainer

`git_harden` exports `GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1` (`dev-cycle-read.sh:372`), so the scan's `_snap_host_config` (`git config --list` with no `--file`) reads none. `ges_global` walks `"$HOME/.gitconfig" "$xdg/git/config"` and then `_snap_opt attributes "$xdg/git/attributes"` (`git-exec-state.sh:30-34`). Bats test 2 cases `core.pager` in `~/.gitconfig`, `alias.z` in a global include, `$HOME/ga` and `.config/git/attributes` all register as changes (`bats-ges.txt`).

**Evidence:** `scripts/lib/dev-cycle-read.sh:362-373`, `scripts/lib/git-exec-state.sh:23-36`, `bats-ges.txt`

---

## Claim 22: "the heading rule copies ANSWER_AWK's"

**Location:** `scripts/lib/git-exec-state.sh:127`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the heading match and the reset on `#`/`##` headings; does not cover ANSWER_AWK's duplicate counting or in-fence heading refusal, which `check_answer` applies before `ges_baseline` reads the file.
**Legibility-target:** maintainer

`GES_ENTRY_AWK`: `inside = (h == id || index(h, id " ") == 1 || index(h, id "\t") == 1)` (`git-exec-state.sh:132`). ANSWER_AWK's `heading()`: `return h == id || index(h, id " ") == 1 || index(h, id "\t") == 1` (`dev-cycle-read.sh:1189`).

**Evidence:** `scripts/lib/git-exec-state.sh:127-134`, `scripts/lib/dev-cycle-read.sh:1185-1196`

---

## Claim 23: "write the baseline only when entry ID is ANSWERED on main's commit (check_answer refuses a malformed or duplicated entry) and its one hash line is the current hash."

**Location:** `scripts/lib/git-exec-state.sh:135-136`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the outcome mapping from `check_answer`'s lines and the single-hash check; does not establish `check_answer`'s own correctness (unchanged code).
**Legibility-target:** loop, maintainer

`case "$out" in "keep $1"|"drop $1"|"done $1"|"unrecognized $1") ;; "open $1"|*" $1 from "*) ges_refuse ...` and `*) out="${out#"skip $1: "}"; ges_refuse ...` (`git-exec-state.sh:140-144`). `check_answer` prints `skip $a: more than one entry with this heading in $f` for a duplicate (`dev-cycle-read.sh:1422`). `[[ "$hs" != *$'\n'* ]] || { ges_refuse "$1 carries more than one hash"` (`:152`), and `[[ "$h" == "$hs" ]] || { echo "changed again: ..."` (`:155`). Bats test 5 passed (`bats-ges.txt`).

**Evidence:** `scripts/lib/git-exec-state.sh:135-159`, `scripts/lib/dev-cycle-read.sh:1406-1470`, `bats-ges.txt`

---

## Claim 24: "ges_split CUR BASE DIR: ... where a branch.* entry since removed (its branch deleted) is data too."

**Location:** `scripts/lib/git-exec-state.sh:88-89`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the awk classification; does not establish that every removed `branch.*` entry is inert (a removed `branch.*.remote` is also classed as data; a removal can only narrow what git runs).
**Legibility-target:** maintainer

`print > (d "/" (($0 ~ re || ($1 == "C" && $3 ~ /^branch\./ && !($0 in c))) ? "bd" : "bm"))` (`git-exec-state.sh:95`) sends to the data file any baseline C record whose key starts with `branch.` and is absent from the current set.

**Evidence:** `scripts/lib/git-exec-state.sh:88-96`

---

## Claim 25: SKILL.md step 0.1: PATHS line with the eight GATE_CODE paths; "the installer runs only after all eleven checks counted (the `cd`, the tip, PATHS' eight and the installer)"; the paste's `case "$n" in 11)` / "of 11 checks"

**Location:** `skills/dev-cycle/SKILL.md:301`, `skills/dev-cycle/SKILL.md:321`, `skills/dev-cycle/SKILL.md:326-327`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the count arithmetic and the PATHS/GATE_CODE pin; does not run the paste itself (host-only).
**Legibility-target:** owner (runs the paste), loop

The PATHS line lists 8 paths (`build-loop.sh d6.sh dev-cycle.sh questions.sh lib/ skills/dev-cycle/ cc-exit-scan.sh cc-gitdir.sh`). The paste counts `cd` (1), the tip (1), and `for p in PATHS devcontainer-config/install.sh` (8 + 1), which is 11, and `case "$n" in 11)` matches. The pin test "SKILL.md step 0.1's image-lag paths are GATE_CODE's" and the merge-entry slug-rule test passed (`bats-blo.txt`).

**Evidence:** `skills/dev-cycle/SKILL.md:299-327`, `test/scripts/build-loop-orchestrator.bats:611-617`, `bats-blo.txt`

---

## Claim 26: "Section 7c ...: on "changed" or "no baseline", if an entry carrying its `Git exec state hash:` line is ANSWERED on main, run `dev-cycle.sh --git-exec-baseline Q-NNN` ... (one answer line, exit 0). Otherwise, or on "changed again", file one `you: fyi` entry ...; a `refuse baseline:` line is an agent work item. Copy section 7c's `Git exec state hash:` line, or its NOT checked line, into the record"

**Location:** `skills/dev-cycle/SKILL.md:445-448`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers that every output word the skill keys on exists in the code (`changed`, `no baseline`, `changed again`, `refuse baseline:`, the hash line, NOT checked); does not cover the silent-section case of claim 10b, for which the skill has no instruction.
**Legibility-target:** loop

`ges_section` prints `changed: ...`, `no baseline: ...`, `unchanged: ...`, `$GES_NC ...` and `$GES_HASHLINE $h` (`git-exec-state.sh:105-124`). `ges_baseline` prints `baseline written:`, `changed again:` or `refuse baseline:` (`:137-158`).

**Evidence:** `skills/dev-cycle/SKILL.md:445-448`, `scripts/lib/git-exec-state.sh:100-159`

---

## Claim 27: commit a7bc088a: "The Dockerfile copies the two scan files to /opt/claude-workflows/devcontainer-config/ (root-owned by the existing RUN)"

**Location:** commit `a7bc088a` message body
**Type:** Reference / Staleness
**Verdict:** Stale
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the message against the branch tip; it was accurate at a7bc088a.
**Legibility-target:** owner (reads the merged history)

a7bc088a added `COPY cc-exit-scan.sh cc-gitdir.sh /opt/claude-workflows/devcontainer-config/` (`git show a7bc088a -- devcontainer-config/Dockerfile`). a0585514 replaced it with install.sh staging, and the Dockerfile at HEAD has no such line (`rg -n 'COPY' devcontainer-config/Dockerfile` shows only `link-claude-home.sh` and `claude-home/` copies in that region). A non-squash merge keeps both messages, and a0585514's message records the change.

**Evidence:** `git show a7bc088a -- devcontainer-config/Dockerfile`, `devcontainer-config/Dockerfile:499-508`

---

## Claim 28: commit a0585514: "A Dockerfile COPY of cc-exit-scan.sh broke decision-log row 71's invariant that no image COPY source is a host tool (pinned by cc-isolated-functions.bats) ... install_devcontainer now extracts the commit's two files into claude-home/devcontainer-config/, under the boundary manifest ... The release paste's check count follows GATE_CODE's two new paths (nine to eleven)."

**Location:** commit `a0585514` message body
**Type:** Reference / Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the row 71 invariant, the staging location, the boundary-manifest coverage and the 9→11 count; does not verify "Size trimmed to the 400-line cap" (no cap rule or file was identified for it).
**Legibility-target:** owner

These are claims 4, 1, 5 and 25 above, verified by the passing tests in `bats-cci.txt` and `bats-blo.txt`. The `Live-verified: no` trailer is consistent with the research doc's post-release `stat` paste (`research ...:81-87`).

**Evidence:** `devcontainer-config/install.sh:510-512`, `devcontainer-config/cc-isolated.sh:161`, `test/cc-isolated-functions.bats:1040-1042`, `skills/dev-cycle/SKILL.md:321`, `bats-cci.txt`, `bats-blo.txt`

---

## Claims Requiring Attention

### Incorrect
- **Claim 7** (`scripts/lib/git-exec-state.sh:7`, `docs/working/research-2026-12-07-git-exec-state-c2.md:46`): "every value hashed" / "a local path is not a credential". A remote URL's userinfo reaches section 7c's output in plain text as an F `remote` record path when an `insteadOf` rule with a relative base rewrites it (probe 1 printed `x/u:SECRETTOK@h/r`). Either narrow the claim or hash F paths derived from remote URLs.
- **Claim 10b** (`docs/working/research-2026-12-07-git-exec-state-c2.md:52,70`; `scripts/lib/git-exec-state.sh:24`): a renamed scan local does not give "NOT checked". `set -u` kills the `ges_run` subshell, and section 7c prints only its heading (no NOT checked line, no hash line, digest exit 0). In baseline mode the run prints no line and exits 1.

### Stale
- **Claim 27** (commit a7bc088a): describes the Dockerfile COPY that a0585514 replaced with install.sh staging.

### Mostly Accurate
- **Claim 9** (`scripts/lib/git-exec-state.sh:37-39,65`): the hook drop under a standard worktree is by path prefix. Hooks reached by any config (an absolute hooksPath, or an embedded repo's relative one) under the worktree root are dropped too. Probe 1 B: a hook added there left section 7c and the hash unchanged; only the hooksPath C entry shows.
- **Claim 10a** (`scripts/lib/git-exec-state.sh:23-28`): `ges_global` omits `_snap_lws` and six `_snap_rh*/_snap_rr*/_snap_lg*` scalars of `git_exec_snapshot`'s locals. This is harmless today, because each is assigned before it is read or read with `:-`.
- **Claim 16** (`scripts/dev-cycle.sh:109`): temp cleanup does not happen on the `set -u` death path (`ges_global`'s temp dir is left behind).
- **Claim 18** (`scripts/lib/git-exec-state.sh:5`): "which the Dockerfile adds" should say install.sh stages it into claude-home/, which the Dockerfile's `COPY claude-home/` carries.
- **Claim 20** (`scripts/lib/git-exec-state.sh:9`): H2 holds for every `_snap_fail` path but not for an unbound-variable death (see 10b).

### Unverifiable
- **Claim 12** (`docs/working/research-2026-12-07-git-exec-state-c2.md:76`): the timings depend on the machine and the cache. This pass measured 6 s warm for the full digest. The 42 s cold figure needs a cold-cache run on the same host.

## Goal-Alignment Note

The branch's goal is a digest section that reliably reports writes git would act on, without leaking values, by reusing cc-exit-scan's snapshot instead of a second implementation. The reuse, staging and gating claims hold: physical-path loading, install.sh staging under the boundary manifest, GATE_CODE and its pinned copies, read-only reads, and the baseline being written only by `ges_baseline`. All 8 of the branch's own tests and the touched install/orchestrator tests pass. Two gaps work against the goal:
1. **No-leak invariant.** It holds for C, W and link records but not for F paths built from remote URLs (claim 7). Digest output is meant to be quoted into committed `you: fyi` entries.
2. **Fail-closed coupling.** The coupling to the scan's private names, the stated price of reuse, fails silently rather than closed (claim 10b), and the skill's 7c instructions have no case for an empty section.

The worktree hook drop (claim 9) is the smaller one. It widens what "unchanged" can hide to hooks under a loop worktree, while the config entry naming them stays visible. None of these needs a design change. Each is either a narrower claim or a local fix in the lib, such as hashing F paths of `remote` kind and printing a NOT checked line when `ges_run`'s subshell exits non-zero without output.
