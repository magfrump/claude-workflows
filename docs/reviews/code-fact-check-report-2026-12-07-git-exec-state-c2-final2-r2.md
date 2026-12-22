# Code Fact-Check Report

**Repository:** claude-workflows (worktree `/workspace/.worktrees/wt-2026-12-07-git-exec-state-c2`, branch `feat/git-exec-state-c2`)
**Commit:** 88bd68ab
**Replication:** k=3, run r2
**Scope:** full branch `git diff e9e38cce..88bd68ab`: code comments, `scripts/dev-cycle.sh` header and usage text, the `skills/dev-cycle/SKILL.md` lines, the `devcontainer-config/install.sh` comment, `docs/working/research-2026-12-07-git-exec-state-c2.md`, and the messages of a7bc088a, a0585514, c0c5e0af, c311217d and 88bd68ab. Files under `docs/reviews/` were read as context, not as claims. The enclosing functions of `devcontainer-config/cc-exit-scan.sh` (`git_exec_snapshot`, `_snap_config`, `_snap_file`, `_snap_opt`, `_snap_hooks`, `_snap_path`, `_snap_remote`, `_snap_gitdir`, `_snap_entry_hooks`, `_snap_cfg_hooks`, `_snap_host_config`, `scan_std_worktrees`, `scan_diff`, `scan_vis`) and of `scripts/lib/dev-cycle-read.sh` (`git_harden`, `main_entry`, `rawfile`, `OPTION_AWK`, `ANSWER_AWK`, `check_answer`) were read whole.
**Checked:** 2026-12-07
**Total claims checked:** 39
**Summary:** 30 verified, 7 mostly accurate, 1 stale, 0 incorrect, 1 unverifiable

I read the hallucination log `docs/reviews/hallucination-patterns.md` (7 entries). Two entries are warnings that apply here: the `GIT_CONFIG_COUNT` entry (a claim read off a lib function without reading its caller) and the `build-loop.sh --check-answer` entry (a name asserted without running it). Because of them, I traced every claim about a caller or a mode name through `scripts/dev-cycle.sh` and ran each mode. No claim matches a logged pattern, and no fabrication was found, so the log is unchanged.

Execution provenance: I reviewed an export of 88bd68ab (`git archive 88bd68ab | tar -x`) at `$S/r2tree`, where `$S` is `/tmp/tmp.vyuElcJHiL/2026-12-07-git-exec-state-c2/g2`. Every command ran under `timeout`, between 2026-12-08T01:47:41Z and 01:51:54Z UTC (container clock; 2026-12-07 local). The captured output is in `$S/r2logs/`:
- **E1:** `timeout 900 bats test/scripts/git-exec-state.bats` (cwd `$S/r2tree`) → exit 0, 8/8 ok (`$S/r2logs/bats-ges.out`).
- **E2:** the same file's test 2 (`bats -f 'each write git would act on'`), run with 88bd68ab's tests and c311217d's `scripts/lib/git-exec-state.sh` (cwd `$S/r2old/tree`) → exit 1. It fails at the `in/sub/.git/hooks/pre-commit` case (`$S/r2logs/bats-old.out`).
- **E3:** `bats -f "image-lag paths are GATE_CODE|..."` on `test/scripts/build-loop-orchestrator.bats`, and `bats -f "install.sh stages committed content only|...|every regular file in install.sh"` on `test/cc-isolated-functions.bats` → exit 0, 1/1 and 2/2 ok (`$S/r2logs/bats-pins.out`).
- **E4:** `bats -f "says where the release paste runs|merge-entry slug rule quotes|release paste"` (orchestrator) and `bats -f "assembles the payload when every source"` (cc-isolated-functions) → exit 0, 3/3 and 1/1 ok (`$S/r2logs/bats-pins2.out`).
- **E5:** `--git-exec-baseline` with no argument, a bad argument, and `Q-1` in a fresh repo, plus `--help` (cwd `$S/r2probe/repo`) → exit 1, 1, 1, 0 (`$S/r2logs/probe-args.out`).
- **E6:** the full digest in that repo, with a stat and sha256 listing of the repo taken before and after, then `--git-exec-baseline Q-1` in the same repo with `main` deleted → digest exit 0 and the repo unchanged; then exit 1 "needs a default branch" (`$S/r2logs/probe-ro.out`).
- **E7:** a repo whose `core.hooksPath` is `x/../hk`, with the baseline accepted, then `git worktree add .worktrees/w`, then the digest (cwd `$S/r2probe2/repo`). Section 7c reads "changed: + hook …/.worktrees/w/hk/pre-commit" (`$S/r2logs/probe-dotdot.out`).
- **E8:** the reason rule and the record rule for `@` parts, applied to sample strings (`$S/r2logs/probe-at.out`).
- **E11:** the failure-pattern `rg` pipeline from the research doc's line 5, and per-commit lib line counts and non-docs changed-line totals (`git show` / `git diff --numstat e9e38cce <c> -- . ':!docs/'`) → exit 0 (`$S/r2logs/probe-counts.out`).
- **E9/E10:** each run used a copy of `scripts/` and `devcontainer-config/` in which one scan local was renamed throughout `cc-exit-scan.sh`. The digest's section 7c was captured for `_snap_seen`, `_snap_rwseen`, `_snap_urls` and `_snap_rbases`, with and without a global remote URL and insteadOf rule (cwd `$S/r2probe3/repo`; `$S/r2logs/probe-rename.out`, `probe-rename2.out`).

After the runs, `ps` showed no `bats` or `dev-cycle.sh` process left, and no `tmp.*` directory in `/tmp` was newer than the first run.

---

## Claim 1: "scripts/lib/git-exec-state.sh sources the exit scan from ../../devcontainer-config/, as in the repo."

**Location:** `devcontainer-config/install.sh:510`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the staged layout and the lib's lookup path. It does not establish the released image's owner or mode for the two files, which only the research doc's host `stat` step shows.

`assemble "$stage/claude-home" …` stages `scripts` under `claude-home/`, and the new lines put the two scan files beside it:

```bash
# devcontainer-config/install.sh:511-512
  mkdir "$stage/claude-home/devcontainer-config" || exit 1
  extract_commit "$STAGED_COMMIT" "$stage/claude-home/devcontainer-config" devcontainer-config/cc-exit-scan.sh devcontainer-config/cc-gitdir.sh
```

`extract_commit` writes each path "to <dir>/<basename>" (`install.sh:265-267`). The lib resolves `<lib>/../..` physically and appends `devcontainer-config/cc-exit-scan.sh` (`scripts/lib/git-exec-state.sh:11`). So `claude-home/scripts/lib/` → `claude-home/devcontainer-config/cc-exit-scan.sh`, the repo's own layout. In E3, the staging test asserts both staged files' contents (`test/cc-isolated-functions.bats:902`) and passes.

**Evidence:** `devcontainer-config/install.sh:509-513`, `devcontainer-config/install.sh:268-298`, `scripts/lib/git-exec-state.sh:11`, `$S/r2logs/bats-pins.out`, `$S/r2logs/bats-pins2.out`

---

## Claim 2: "matched 7 lines (FP-018, 030, 097, 106, 107, 119, 121), none on this design's subject: they are ipset, help-text, auth and vacuous-assertion entries."

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:5`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers the grep's count, its IDs and the categories named. It does not judge whether an FP entry is "on this design's subject".

Re-running the quoted `rg` pipeline on the export gives exactly 7 lines with those IDs. One entry fits none of the four named kinds: `FP-107 … symptom:grep-c-prints-zero-and-exits-one-yielding-doubled-token cause:exit-code-overloaded` (`docs/failure-patterns.md:249`) is an exit-code entry. The others fit (FP-018 ipset, FP-030 help text, FP-097 auth, FP-106/119/121 vacuous assertion). The fix: add "exit-code" to the list.

**Evidence:** `docs/failure-patterns.md:160,172,239,248,249,261,263`, `$S/r2logs/probe-counts.out`

---

## Claim 3: "`PAYLOAD` already stages `cc-exit-scan.sh` and `cc-gitdir.sh` into the config dir, which is the Docker build context (`devcontainer.json` `build.context`); `CLAUDE_HOME_SRC` entries become `/opt/claude-workflows/<basename>` and `link-claude-home.sh` links a fixed list of seven names." (with lines 17-18: the Dockerfile's RUN; `git_harden` sets `GIT_CONFIG_GLOBAL=/dev/null`)

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:16-18`
**Type:** Configuration / Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the PAYLOAD list, the build context, the seven link names, the Dockerfile's chown/chmod lines and `git_harden`'s export. It does not cover the `GATE_CODE` copies, which are checked under Claim 34.

- `PAYLOAD=(… cc-exit-scan.sh cc-gitdir.sh …)` (`devcontainer-config/install.sh:121`)
- `"context": "${localEnv:CC_CONFIG_DIR}"` (`devcontainer-config/devcontainer.json:26`)
- `ENTRIES=(skills workflows guides patterns hooks scripts CLAUDE.md)` (`devcontainer-config/link-claude-home.sh:50`)
- `COPY claude-home/ /opt/claude-workflows/` (`devcontainer-config/Dockerfile:508`)
- `chown -R root:root /opt/claude-workflows && find … -type d -exec chmod 0555 … -name '*.sh' … chmod 0555` (`devcontainer-config/Dockerfile:525-528`)
- `export … GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1 …` (`scripts/lib/dev-cycle-read.sh:370`)

**Evidence:** `devcontainer-config/install.sh:121,146`, `devcontainer-config/devcontainer.json:24-26`, `devcontainer-config/link-claude-home.sh:50`, `devcontainer-config/Dockerfile:508,525-528`, `scripts/lib/dev-cycle-read.sh:362-371`

---

## Claim 4: "decision-log row 71 keeps host tools out of the boundary manifest and bars any COPY of one (pinned by `test/cc-isolated-functions.bats` "every regular file in install.sh's PAYLOAD is hashed")"

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:30`
**Type:** Reference / Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the test's COPY check and its pass at 88bd68ab. It checks only each COPY line's first source (`awk '{print $2}'`). It does not establish the historical "built first, and refused" sequence.

The test, quoted: `if echo "$host" | grep -qx "${copied%/}"; then echo "the image COPYs host tool $copied"; return 1; fi` (`test/cc-isolated-functions.bats:1040-1042`). `host_tool_files` lists `cc-exit-scan.sh` and `cc-gitdir.sh` (`devcontainer-config/cc-isolated.sh:212-214`). Option B's line `COPY cc-exit-scan.sh cc-gitdir.sh …` (it was in a7bc088a's Dockerfile diff) has `cc-exit-scan.sh` as `$2`, so the test would refuse it. In E3 the test passes.

**Evidence:** `test/cc-isolated-functions.bats:1016-1048`, `devcontainer-config/cc-isolated.sh:205-216`, `git show a7bc088a -- devcontainer-config/Dockerfile`, `$S/r2logs/bats-pins.out`

---

## Claim 5: "D. A symlink in `scripts/lib/` | the installer refuses links in the payload"

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:32`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers `extract_commit`'s refusal of committed symlinks. It does not cover links that appear after staging (`links_in`, a separate check).

`echo "ERROR: the committed payload contains symlinks, which install.sh never installs:" … exit 1` (`devcontainer-config/install.sh:302-307`) runs on every extracted payload, `CLAUDE_HOME_SRC` (`scripts` included) among them.

**Evidence:** `devcontainer-config/install.sh:299-308,348`

---

## Claim 6: "J. … three lines in `install_devcontainer` …; the files are then part of `claude-home`, which the boundary manifest hashes, so a scan change re-blesses and rebuilds the image; `COPY claude-home/` puts them at `/opt/claude-workflows/devcontainer-config/` …; the bare-host install is untouched" and "The lib finds the scan … by its physical path (`cd -P`), so a run through `~/.claude/scripts` … cannot pick up a file a session wrote beside the link (tested)."

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:34-36`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the three-line count, the `claude-home` walk in `enforcement_files`, the untouched `install_claude_home`, and the physical-path test. It does not establish that a real bless and rebuild happens, which is a host-side launch.

- The branch diff to `install.sh` is `+3` lines inside `install_devcontainer`.
- `if [ -d claude-home ]; then find claude-home \( -type f -o -type l \) | LC_ALL=C sort; fi` (`devcontainer-config/cc-isolated.sh:162`) puts every staged file in the boundary manifest.
- `install_claude_home` stages only `CLAUDE_HOME_SRC` (paraphrased — no quote available because the claim is about the absence of the new lines from that function; `rg -n devcontainer-config/cc-` finds them only at `install.sh:512`).
- `GES_SCAN="$(cd -P -- "$(dirname -- "${BASH_SOURCE[0]}")/../.." …)"` (`scripts/lib/git-exec-state.sh:11`). In E1, test 6 runs `dev-cycle.sh` through a symlinked `scripts/` with a decoy scan beside the link, and passes: the decoy marker is never written.

**Evidence:** `devcontainer-config/install.sh:509-513,819-860`, `devcontainer-config/cc-isolated.sh:141-163`, `scripts/lib/git-exec-state.sh:10-11`, `test/scripts/git-exec-state.bats:132-136`, `$S/r2logs/bats-ges.out`

---

## Claim 7a: "Every C record's value becomes `#` and 16 hex of its sha256; a key's subsection prints only when it is plain (`[A-Za-z0-9._/-]`) … any part holding an `@`, in any field of any record … is hashed, and a NOT checked reason has such parts replaced by `(hidden)`. The config file's own content hash is dropped from its F record"

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:46`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the GES_PERL rewrite of C, F and link records, and the reason substitution. It does not establish secrecy against offline guessing of the 64-bit unsalted hashes (a residual the doc states itself).

- `sub hn { "#" . h16($_[0]) }` and `sub nm { $_[0] =~ m{\A[A-Za-z0-9._/-]+\z} ? $_[0] : hn($_[0]) }` (`scripts/lib/git-exec-state.sh:38-39`)
- `$f[2] = "$k " . hn($v);` (`:64`)
- `$f[3] =~ s/(file(?: [0-7]+)?) [0-9a-f]{16}\z/$1/ if $f[1] eq "config" || $f[1] eq "include";` (`:61`)
- `$o =~ s{[^/\t ]*\@[^/\t ]*}{hn($&)}ge` over the whole joined record (`:66`)
- reasons: `sed -E 's#[^/]*@[^/]*#(hidden)#g'` (`:72`)

In E1, test 4 (secret URLs, an insteadOf base, and a repo at the `u:SECRET1@h` path) passes: there is no `SECRET` in the output or the baseline.

**Evidence:** `scripts/lib/git-exec-state.sh:37-66,72`, `test/scripts/git-exec-state.bats:97-107`, `$S/r2logs/bats-ges.out`

---

## Claim 7b: "W records' values and symlink targets are hashed too."

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:46`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers what the hashed W field holds. It does not change the redaction result: the whole field is hashed either way.

The scan writes `_snap+="W"$'\t'"$1"$'\t'"$(printf '%q' "$2")"` (`devcontainer-config/cc-exit-scan.sh:319`). For `core.hookspath` and `core.attributesfile`, the call is `_snap_wrel "$key" "$f" "$val"` (`:500,510`), so `$2` is the config file's path, not the value. Only the remote kind (`_snap_wrel remote "$p" "$p"`, `:386`) carries a URL there. GES_PERL hashes that field whole (`$f[2] = hn($f[2])`, `scripts/lib/git-exec-state.sh:65`). A precise version: "W records' path-or-URL field and symlink targets are hashed too."

**Evidence:** `devcontainer-config/cc-exit-scan.sh:314-320,386,500,510`, `scripts/lib/git-exec-state.sh:60,65`

---

## Claim 8: "The rule mirrors its layout test on records … and the hooks under its working tree's relative `core.hooksPath` … go too … This copies three scan details (`_snap_path`'s base, `_snap_hooks`' real path and depth, `_snap_entry_hooks`)"

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:51`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers the hook drop for relative `core.hooksPath` values in a standard loop worktree. It does not establish a missed plant: the gap reads as a change (noisy), never as hidden.

`_snap_hooks` lists entries under the physical path: `real="$(cd "$d" … && pwd -P)"`, then `_snap_find "$list" "$real" -mindepth 1 -maxdepth 1` (`devcontainer-config/cc-exit-scan.sh:335-338`). GES_PERL does not resolve paths. It only strips a leading `./` and trailing `/`: `$v =~ s{/+\z}{}; (my $n = $v) =~ s{\A(\./)+}{}` (`scripts/lib/git-exec-state.sh:42`). It then matches hooks against `\A\Q$w$_\E/+[^/]+\z` (`:58`). So "real path" is copied only for `./`-prefixed or plain values. In E7, `core.hooksPath = x/../hk` and a new standard worktree give `changed: … + hook …/.worktrees/w/hk/pre-commit`. The hooksdir record (`<wt>/x/../hk`) was dropped, but the hook under the resolved `<wt>/hk` was not. The depth and `_snap_path` copies hold (Claim 28; E1 test 3).

**Evidence:** `devcontainer-config/cc-exit-scan.sh:302-311,330-345`, `scripts/lib/git-exec-state.sh:41-42,58`, `$S/r2logs/probe-dotdot.out`

---

## Claim 9: "That couples the lib to the scan's private names; a renamed one kills `ges_run`'s subshell under `set -u`, and `ges_run` turns any non-zero exit into a NOT checked line" (also `scripts/lib/git-exec-state.sh:20`: "under the locals it reads (a renamed one dies: ges_run)")

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:52`
**Type:** Error-handling
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers what a rename of a scan local does to section 7c, for the four names tried. It does not establish every rename, nor that each death happens on every run.

In E9/E10, renaming `_snap_seen` (and `_snap_rwseen` when a global remote is present) prints `**Git exec state was NOT checked** — the check stopped before it finished (exit 1)`. E1 test 6 shows the same for `_snap_bytes`. Renaming `_snap_urls` or `_snap_rbases` does not die. `_snap_url` appends (`_snap_urls+=("$1")`, `devcontainer-config/cc-exit-scan.sh:422`), which creates a global under `set -u`, and the section prints normally. Renaming `_snap_rwseen` with no global remote does not die either, because that path never runs. Those arrays are never read back in `ges_global`, which runs no insteadOf pass (`scripts/lib/git-exec-state.sh:21-31`), so no wrong output resulted in these runs. A precise version: "a renamed local that this run reads dies (`set -u`); a renamed append-only array does not, and `ges_global` does not read it."

**Evidence:** `scripts/lib/git-exec-state.sh:20-31,152-155`, `devcontainer-config/cc-exit-scan.sh:417-432`, `test/scripts/git-exec-state.bats:151-153`, `$S/r2logs/probe-rename.out`, `$S/r2logs/probe-rename2.out`

---

## Claim 10: "So any answer but `[2]`/`drop` accepts the state, a prose objection included …, and an entry marked ANSWERED with no answer line does too. … A `drop` answer refuses, under the same `refuse baseline:` prefix as a tool fault"

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:58`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers `ges_baseline`'s case on `check_answer`'s word and ANSWER_AWK's no-answer branch. It does not cover answers-file conflicts, which `check_answer` turns into `skip` (a refusal).

`print (!answered ? "open" : done ? result : "unrecognized")` (`scripts/lib/dev-cycle-read.sh:1236`): an ANSWERED entry with no answer line reads `unrecognized`. `option()` returns `unrecognized` for prose (`:1173`). `ges_baseline` accepts `"keep $1"|"done $1"|"unrecognized $1"` and refuses drop with `ges_refuse "$1 is answered drop, …"` → `refuse baseline: …` (`scripts/lib/git-exec-state.sh:128,132-133`).

**Evidence:** `scripts/lib/dev-cycle-read.sh:1164-1238`, `scripts/lib/git-exec-state.sh:128-136`

---

## Claim 11: "`scripts/lib/git-exec-state.sh` (new, ~210 lines)"

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:70`
**Type:** Staleness
**Verdict:** Stale
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers the line count only.

`git show a7bc088a:scripts/lib/git-exec-state.sh | wc -l` → 207 and `git show 88bd68ab:… | wc -l` → 155. a0585514 cut the lib to fit the 400-line cap (Claim 35). Update to ~155 or drop the figure.

**Evidence:** `scripts/lib/git-exec-state.sh:1-155`, `$S/r2logs/probe-counts.out`

---

## Claim 12: Pre-mortem items 1-6 ("section 7c prints 'NOT checked — devcontainer-config/cc-exit-scan.sh is missing beside scripts/' (tested…)"; root-owned 0555; "`GATE_CODE` now names both files … a change to the scan also needs its `Host-tool-tested:` trailer"; "`install_claude_home` … still installs the seven `CLAUDE_HOME_SRC` entries"; "the bats suite runs against the real scan"; "tested with a planted hook, fsmonitor and filter that write a marker")

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:78-83`
**Type:** Error-handling / Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers each named mechanism and its test at 88bd68ab. It does not establish the released image's real modes (a host step), nor item 7 (out of scope by S1).

- Item 1: `GES_WHY="devcontainer-config/${f##*/} is missing beside scripts/, not a regular file, or does not parse"` (`scripts/lib/git-exec-state.sh:15`). E1 test 6 asserts the prefix.
- Item 3: `GATE_CODE=…|^devcontainer-config/cc-(exit-scan|gitdir)\.sh$'` (`scripts/lib/dev-cycle-read.sh:1064`) and `host_tools='^devcontainer-config/(cc-exit-scan\.sh|cc-gitdir\.sh|…)'` (`hooks/live-verify-gate.sh:124`).
- Item 4: `CLAUDE_HOME_SRC=(global-instructions/CLAUDE.md skills workflows guides patterns hooks scripts)` (`devcontainer-config/install.sh:146`), seven entries.
- Item 5: the tests source `$(dirname "$DC")/../devcontainer-config` (`test/scripts/git-exec-state.bats:151`).
- Item 6: E1 test 7 passes, and its control `git status` does write the marker.

**Evidence:** `scripts/lib/git-exec-state.sh:12-19`, `scripts/lib/dev-cycle-read.sh:1064`, `hooks/live-verify-gate.sh:124,196`, `devcontainer-config/install.sh:146`, `test/scripts/git-exec-state.bats:132-167`, `$S/r2logs/bats-ges.out`

---

## Claim 13: Residuals: "a removed `branch.*` entry counts as data"; "value hashes are 64 unsalted bits"; "the scan has no time limit, so a hung mount stalls the digest rather than print NOT checked"

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:88`
**Type:** Behavioral / Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers these three atoms. It does not cover the residual list's completeness or its timing figures (Claim 14).

- `($0 ~ re || ($1 == "C" && $3 ~ /^branch\./ && !($0 in c))) ? "bd" : "bm"` (`scripts/lib/git-exec-state.sh:86`): a baseline-only `branch.*` record is filed as data.
- `sub h16 { substr(sha256_hex($_[0]), 0, 16) }` (`:38`): 16 hex digits = 64 bits, with no salt.
- `ges_run` runs `( export TMPDIR="$d"; "$1" "$2" "$d" )` with no `timeout` (`:154`).

**Evidence:** `scripts/lib/git-exec-state.sh:38,80-87,153-155`

---

## Claim 14: "the full digest took 4 to 14 s on this checkout (warm cache, five measurements; the snapshot alone took 42 s cold, once, unreproduced) … about 85% of the walk is `external/`"

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:88`
**Type:** Performance
**Verdict:** Unverifiable
**Confidence:** Low
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers nothing beyond noting the claim. Timings depend on the main checkout's tree and cache state, which an export does not reproduce.

Verifying this would take timed digest runs from a worktree of the real `/workspace` checkout, plus a per-directory count of the `find` walk. I did not run them: they are heavy, and the result would be no more reproducible than the doc's own.

**Evidence:** `devcontainer-config/cc-exit-scan.sh:1006` (the whole-tree `_snap_find … -mindepth 2 -name .git`)

---

## Claim 15: "a writable one is not detected by the digest (it checks type and syntax, not owner or mode)"

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:100`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers `ges_load`'s checks. It does not cover `cc-isolated.sh`'s own host-tool hash check, which the digest does not run.

`[[ -f "$f" && ! -L "$f" ]] && bash -n -- "$f"` (`scripts/lib/git-exec-state.sh:15`) is the only check before `source` (`:18`). There is no `stat` of owner or mode.

**Evidence:** `scripts/lib/git-exec-state.sh:12-19`

---

## Claim 16: "(the lib's GATE_CODE: scripts/build-loop.sh, d6.sh, dev-cycle.sh, questions.sh, anything under scripts/lib/ or skills/dev-cycle/, and devcontainer-config/cc-exit-scan.sh and cc-gitdir.sh)"

**Location:** `scripts/build-loop.sh:553-557`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the header's restatement of the regex. It does not cover `--approved`'s use of it.

`GATE_CODE='^scripts/(build-loop|d6|dev-cycle|questions)\.sh$|^scripts/lib/|^skills/dev-cycle/|^devcontainer-config/cc-(exit-scan|gitdir)\.sh$'` (`scripts/lib/dev-cycle-read.sh:1064`) matches the header's list exactly.

**Evidence:** `scripts/build-loop.sh:553-557`, `scripts/lib/dev-cycle-read.sh:1064`

---

## Claim 17: "`--git-exec-baseline` write section 7c's baseline (lib/git-exec-state.sh; its only write) once Q-NNN is ANSWERED, not drop, on the default branch with the current hash. One line, exit 0: "baseline written: HASH", "changed again: ..." or "refuse baseline: WHY"."

**Location:** `scripts/dev-cycle.sh:91-92` (usage line `:15`)
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the mode's outcomes and exit status. It does not cover d6's own refusals when the mode is run through d6.

`ges_run ges_baseline "${CHECK_ARGS[0]}"; exit` (`scripts/dev-cycle.sh:238`). `ges_run`'s last command, `[[ "$rc" -eq 0 ]] || echo …` (`scripts/lib/git-exec-state.sh:155`), always returns 0. Each `ges_baseline` path prints exactly one of `baseline written:`, `changed again:` or `refuse baseline:` (`:128-151`). A grep for `cw-git-exec-state` finds the write only in `ges_baseline` (`:148-149`). E5 gives `refuse baseline: no such entry …`, exit 0. E1 test 5 covers written, changed again and refuse.

**Evidence:** `scripts/dev-cycle.sh:233-239`, `scripts/lib/git-exec-state.sh:126-155`, `$S/r2logs/probe-args.out`, `$S/r2logs/bats-ges.out`

---

## Claim 18: "--check-brief, --check-branch, --check-answer and --git-exec-baseline need a default branch found by name (origin/HEAD, main or master)"

**Location:** `scripts/dev-cycle.sh:93-94` (and the comment at `:226-229`)
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the guard for the new mode. It does not cover the other modes' guards, which this branch did not change.

`if [[ … || "$CHECK" == --git-exec-baseline ]] && ! main_by_name; then echo "$CHECK needs a default branch …" >&2; exit 1` (`scripts/dev-cycle.sh:230-231`). In E6, with only `dev`, the run exits 1 with that message.

**Evidence:** `scripts/dev-cycle.sh:225-232`, `$S/r2logs/probe-ro.out`

---

## Claim 19: "Read-only but for --git-exec-baseline: writes nothing to the repo (one temp file and temp directories, removed on exit or after section 7c). Section 7c reads the main checkout's whole working tree (cc-exit-scan.sh's snapshot)."

**Location:** `scripts/dev-cycle.sh:109`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers one digest run in a fresh repo, and the code paths that create temp files. It does not establish cleanup when the run is killed mid-7c (no trap covers `ges_run`'s dir).

E6's before/after stat and sha256 listing of the repo shows "repo unchanged by digest". The temp paths are `qs_err="$(mktemp)"` (`scripts/dev-cycle.sh:466`), `GATE_TMP` (`:676`), and `ges_run`'s `d="$(mktemp -d)" … rm -rf -- "$d"` (`scripts/lib/git-exec-state.sh:154`). The whole-tree walk is `_snap_find "$list" "$_snap_ws" -mindepth 2 -name .git` (`devcontainer-config/cc-exit-scan.sh:1006`).

**Evidence:** `scripts/dev-cycle.sh:466,676,808-811`, `scripts/lib/git-exec-state.sh:153-155`, `devcontainer-config/cc-exit-scan.sh:1000-1007`, `$S/r2logs/probe-ro.out`

---

## Claim 20: "Exit: 0 … --git-exec-baseline's refusals too); 1 bad usage (for --git-exec-baseline, an argument that is not one Q-NNN), … or no default branch (for the digest, … and --git-exec-baseline)"

**Location:** `scripts/dev-cycle.sh:110-113`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the parser's check and the three exit paths probed. It does not cover argument-splitting cases beyond the parser's `$# -eq 2` test, which was read, not run.

`[[ $# -eq 2 && "${2:-}" =~ ^Q-[0-9]+$ ]] || { echo "$1 needs one Q-NNN" >&2; exit 1; }` (`scripts/dev-cycle.sh:146`). E5: no argument → 1, `q-1` → 1, `Q-1` with no entry → 0 with a refusal. E6: no default branch → 1.

**Evidence:** `scripts/dev-cycle.sh:145-146`, `$S/r2logs/probe-args.out`, `$S/r2logs/probe-ro.out`

---

## Claim 21: "# section 7c and --git-exec-baseline; checked before use, as lib/migrations.sh"

**Location:** `scripts/dev-cycle.sh:233`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the three checks (regular file, not a link, parses). It does not cover the different failure message.

`ges_ok() { [[ -f "$GES_LIB" && ! -L "$GES_LIB" ]] && bash -n -- "$GES_LIB" 2>/dev/null && source "$GES_LIB"; }` (`scripts/dev-cycle.sh:235`) mirrors `[[ ! -f "$MIG_LIB" || -L "$MIG_LIB" ]]` and `bash -n -- "$MIG_LIB"` (`:773-776`).

**Evidence:** `scripts/dev-cycle.sh:233-235,771-778`

---

## Claim 22: "devcontainer-config/cc-exit-scan.sh and cc-gitdir.sh because the digest's section 7c sources them (lib/git-exec-state.sh). All reach a session only from a release"

**Location:** `scripts/lib/dev-cycle-read.sh:1059-1060`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the sourcing chain and the image path. It does not cover a run of a checkout's own `scripts/dev-cycle.sh` outside d6, which would source that checkout's copy.

`source "$GES_SCAN"` (`scripts/lib/git-exec-state.sh:18`). The scan then runs `source "$(dirname -- "$(readlink -f -- "${BASH_SOURCE[0]}")")/cc-gitdir.sh"` (`devcontainer-config/cc-exit-scan.sh:12`), so both files are sourced. The image copy comes from `install.sh`'s staging (Claim 1).

**Evidence:** `scripts/lib/git-exec-state.sh:11-19`, `devcontainer-config/cc-exit-scan.sh:10-12`

---

## Claim 23: lib header: "cc-exit-scan.sh's git_exec_snapshot of the main checkout (the image's copy, which install.sh stages into claude-home/) and this container's global config (ges_global), standard worktrees dropped, … against a baseline in the common git dir that only ges_baseline writes. The reads run nothing (H1); a failed read, or a death in the scan, is "NOT checked — WHY" (H2)." and "Caller: dev-cycle.sh after git_harden; uses check_answer, main_entry, FENCE_AWK, rawfile and MAIN_SHA (dev-cycle-read.sh)."

**Location:** `scripts/lib/git-exec-state.sh:3-8`
**Type:** Architectural / Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the data flow, the sole writer, the no-exec test and the NOT checked paths. "Standard worktrees dropped" holds for normalised hooksPath values only (Claims 8, 27). The header does not establish that the image's copy is root-owned.

- `git_exec_snapshot "$ws" "$ws" && ges_global "$ws"` with `ws="${c%/.git}"` (`:70-71`)
- `cw-git-exec-state` is written only at `:148-149`
- `git_harden` (`scripts/dev-cycle.sh:157`) runs before `source "$GES_LIB"` (`:235`)
- `rawfile` (`scripts/lib/dev-cycle-read.sh:162`), `FENCE_AWK` (`:288`), `MAIN_SHA` (`:376`), `main_entry` (`:393`) and `check_answer` (`:1406`) all exist

E1 tests 6 and 7 pass (NOT checked lines; no marker from a plant).

**Evidence:** `scripts/lib/git-exec-state.sh:3-8,68-75,148-149`, `scripts/dev-cycle.sh:157,233-235`, `scripts/lib/dev-cycle-read.sh:162,288,376,393,1406`, `$S/r2logs/bats-ges.out`

---

## Claim 24: "# By physical path: run through a link to scripts/, a logical ../.. names a dir a session can write."

**Location:** `scripts/lib/git-exec-state.sh:10`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers the `cd -P` lookup through a symlinked `scripts/`. It does not cover a link at `lib/` or at the scan itself (the latter `ges_load` refuses with `! -L`).

`cd -P -- "$(dirname -- "${BASH_SOURCE[0]}")/../.."` (`:11`). E1 test 6 shows the decoy scan beside the link is never run.

**Evidence:** `scripts/lib/git-exec-state.sh:10-11`, `test/scripts/git-exec-state.bats:133-136`, `$S/r2logs/bats-ges.out`

---

## Claim 25: "ges_load() { # source the scan and the helper it sources (cc-gitdir.sh)"

**Location:** `scripts/lib/git-exec-state.sh:12`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers both files being checked and loaded. `ges_load` sources only the scan, which sources the helper itself, from the same physical directory.

The check loop is `for f in "$GES_SCAN" "${GES_SCAN%/*}/cc-gitdir.sh"` (`:14`). After it come `source "$GES_SCAN"` and `declare -F git_exec_snapshot _snap_config _snap_opt scan_diff scan_vis` (`:18`). The scan sources `cc-gitdir.sh` from `readlink -f` of itself (`devcontainer-config/cc-exit-scan.sh:12`).

**Evidence:** `scripts/lib/git-exec-state.sh:12-19`, `devcontainer-config/cc-exit-scan.sh:12`

---

## Claim 26: "ges_global WS: ~/.gitconfig, XDG git/config and git/attributes (hardened git reads none) via the scan's _snap_config and _snap_opt"

**Location:** `scripts/lib/git-exec-state.sh:20`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the three files and why `git_exec_snapshot`'s own `_snap_host_config` sees none of them under `git_harden`. It does not cover the "renamed one dies" clause (Claim 9). `ges_global` also runs no insteadOf pass over the URLs it queues.

The loop is `for f in "$HOME/.gitconfig" "$xdg/git/config"; do _snap_opt config "$f" …; _snap_config "$f" "$1"`, followed by `_snap_opt attributes "$xdg/git/attributes"` (`:26-30`). `git_harden` exports `GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1` and sets `core.attributesFile=/dev/null` (`scripts/lib/dev-cycle-read.sh:360,370`). The scan's `_snap_host_config` reads `git config --list` (`devcontainer-config/cc-exit-scan.sh:612`), which under those settings yields only the HARDEN pairs. E1 test 2 has the global `core.pager`, `g.inc` alias, `~/ga` and `.config/git/attributes` cases, and passes.

**Evidence:** `scripts/lib/git-exec-state.sh:20-31`, `scripts/lib/dev-cycle-read.sh:360-371`, `devcontainer-config/cc-exit-scan.sh:606-650`, `$S/r2logs/bats-ges.out`

---

## Claim 27: "<x>/worktrees/<n> (plain bytes) is in git's layout when it holds a "../.." commondir, no hooks dir and nothing else, and at most one .git file names it: its records, hooks dirs missing below it and hooks under its working tree's relative core.hooksPath (main's) or local-path remotes go."

**Location:** `scripts/lib/git-exec-state.sh:33-35`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the layout test and the drop sets. It does not establish the hook drop for relative values that `_snap_hooks` resolves to another physical path.

The layout test is `next unless $part{$p}{c} && $part{$p}{h} && !$odd{$p} && @d <= 1` (`:54`). "Main's" is `my @lp = grep { $_->[1] eq "$ws/.git/config" } @hp; @hp = @lp if @lp;` (`:41`). E1 tests 2 and 3 pass: the worktree's private hooks dir and `config.worktree` read as changes, and `./.githooks/` and `./up.git` worktrees are dropped. In E7, `core.hooksPath = x/../hk` leaves the new worktree's hook as a change (`+ hook …/.worktrees/w/hk/pre-commit`). The drop matches only the literal `<wt>/<value>`, or the value with `./` stripped (`:42,58`), while `_snap_hooks` lists under `pwd -P`. A precise version adds "(a value with `..` or a symlinked part reads as a change)".

**Evidence:** `scripts/lib/git-exec-state.sh:40-58`, `devcontainer-config/cc-exit-scan.sh:330-345`, `$S/r2logs/probe-dotdot.out`, `$S/r2logs/bats-ges.out`

---

## Claim 28: "# the dir and its entries only, as _snap_hooks lists"

**Location:** `scripts/lib/git-exec-state.sh:58`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the depth of the drop. Path normalisation is Claim 27's.

The drop patterns are `qr{\A\Q$w$_\E/+[^/]+\z}` for hooks and `qr{\A\Q$w$_\E/*\z}` for the dir (`:58`). The scan lists `-mindepth 1 -maxdepth 1` (`devcontainer-config/cc-exit-scan.sh:338`). In E1, test 2's `in/sub/.git/hooks/pre-commit` case (a repo nested in a worktree's hooks dir) passes at 88bd68ab. In E2 it fails with c311217d's lib.

**Evidence:** `scripts/lib/git-exec-state.sh:58`, `devcontainer-config/cc-exit-scan.sh:330-345`, `test/scripts/git-exec-state.bats:74`, `$S/r2logs/bats-old.out`

---

## Claim 29: Helper comments: "ges_snapshot OUT: the kept records, sorted, into OUT; 1 with GES_WHY on a read failure"; "Data-only keys (IDE branch metadata git never runs): a digest line only, and outside the hash"; "ges_split … bm and bd, the baseline's (header dropped), where a removed branch.* entry is data too"; "a cut list says so"; "RECORDED 1 (a record holds a hash line) makes a missing baseline a change"

**Location:** `scripts/lib/git-exec-state.sh:67-90`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers each function's stated output. It does not establish that git never reads the three allowlisted keys (true of git itself; IDE extensions are outside the codebase).

- `LC_ALL=C sort -u -- "$1.kept" > "$1"` (`:73`)
- `ges_hash() { awk -v re="$GES_ALLOW" '$0 !~ re' "$1" | sha256sum …` (`:78`)
- `FNR == 1 { next }` drops the header (`:85`)
- `END { if (NR > max) print "… " NR - max " more" }` (`:88`)
- `if [[ ! -e "$b" && ! -L "$b" && "$1" == 1 ]]; then echo "changed: the baseline … is missing …"` (`:95-96`)

E1 tests 3 and 5 pass.

**Evidence:** `scripts/lib/git-exec-state.sh:67-115`, `$S/r2logs/bats-ges.out`

---

## Claim 30: "# Fail closed: a comparison that did not complete never reads as "unchanged"."

**Location:** `scripts/lib/git-exec-state.sh:105`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers `ges_split` and `scan_diff` failures. A `cmp` that fails for another reason reads as "changed", not "unchanged".

`ges_split "$s" "$b" "$D" || { echo "$GES_NC the records could not be compared with the baseline"; return 0; }` (`:106`), and the same for `scan_diff` (`:109`). In E1, test 8, with an awk shim failing the split, passes.

**Evidence:** `scripts/lib/git-exec-state.sh:105-114`, `test/scripts/git-exec-state.bats:168-176`, `$S/r2logs/bats-ges.out`

---

## Claim 31: "0 when a plain cycle record (rawfile: the reader lib) holds a hash line." and "The hash lines in entry ID's body, outside fences (FENCE_AWK); the heading rule copies ANSWER_AWK's."

**Location:** `scripts/lib/git-exec-state.sh:116-118`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the record glob and the heading rule. It does not cover duplicate headings, which `check_answer` refuses before this runs.

The glob loop is `for f in docs/working/cycles/cycle-*.md; do rawfile "$f" && grep -qE …` (`:117`). The heading rule is `inside = (h == id || index(h, id " ") == 1 || index(h, id "\t") == 1)` and `/^(#|##) / { inside = 0; next }` (`:123-124`). It is equivalent to ANSWER_AWK's `heading()` and `/^(#|##|###) / { inside = 0 }` (`scripts/lib/dev-cycle-read.sh:1186-1199`) for any `### ` line.

**Evidence:** `scripts/lib/git-exec-state.sh:116-125`, `scripts/lib/dev-cycle-read.sh:1185-1200`

---

## Claim 32: "ges_baseline ID DIR: write the baseline only when entry ID is ANSWERED on main's commit (check_answer refuses a malformed or duplicated entry) and its one hash line is the current hash."

**Location:** `scripts/lib/git-exec-state.sh:126-127`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the conditions stated. It names one refusal fewer than the code has.

The function also refuses an ANSWERED entry whose answer is drop: `"drop $1") ges_refuse "$1 is answered drop, which does not accept the state"` (`:133`). The `dev-cycle.sh` header says "ANSWERED, not drop" (`scripts/dev-cycle.sh:91`). This comment does not. A precise version: "ANSWERED, and not drop, on main's commit".

**Evidence:** `scripts/lib/git-exec-state.sh:126-136`, `scripts/dev-cycle.sh:91`

---

## Claim 33: "ges_run FUNCTION ARG: FUNCTION ARG TMPDIR in a subshell (the scan's names stay there), all temp dirs under it; both return 0, so non-zero is a death (set -u): NOT checked."

**Location:** `scripts/lib/git-exec-state.sh:152`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the subshell, `TMPDIR` and both functions' return paths. "All temp dirs" excludes `ges_baseline`'s `mktemp -- "$b.XXXXXX"` staging file in the common git dir (a file, renamed into place).

`( export TMPDIR="$d"; "$1" "$2" "$d" ) || rc=$?; rm -rf -- "$d"` (`:154`). Every exit of `ges_section` and `ges_baseline` is `return 0`, a bare `return` after an `echo`, or a final `echo` (`:91-115,129-151`). In E1 test 6 and E9, renamed locals print "the check stopped before it finished (exit 1)".

**Evidence:** `scripts/lib/git-exec-state.sh:91-155`, `$S/r2logs/probe-rename.out`, `$S/r2logs/bats-ges.out`

---

## Claim 34: SKILL.md: the PATHS line with the two scan files; the release paste's `case "$n" in 11)` and "all eleven checks counted (the `cd`, the tip, PATHS' eight and the installer)"; "7c git exec state (below)"; the three 7c lines ("run `dev-cycle.sh --git-exec-baseline Q-NNN` … (one answer line, exit 0)"); the GATE_CODE copy in the merge-entry slug rule

**Location:** `skills/dev-cycle/SKILL.md:301,309,326-327,445-448,918`
**Type:** Configuration / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the copies against `GATE_CODE`, the check count, and the mode's output shape. It does not cover how the skill routes the entry (instructions, not claims).

PATHS has 8 entries, so 1 (`cd`) + 1 (tip) + 8 + 1 (installer) = 11. E3 and E4 run the pin tests (PATHS = GATE_CODE, the paste's refusals and install, "all eleven checks counted", the slug-rule copy), and all pass. "One answer line, exit 0" holds per Claim 17. `ges_recorded` reads `docs/working/cycles/cycle-*.md` for the hash line the skill tells the agent to copy (`scripts/lib/git-exec-state.sh:117`).

**Evidence:** `skills/dev-cycle/SKILL.md:301,309,326-327,445-448,917-918`, `scripts/lib/dev-cycle-read.sh:1064`, `$S/r2logs/bats-pins.out`, `$S/r2logs/bats-pins2.out`

---

## Claim 35: Commit messages a7bc088a and a0585514: "The Dockerfile copies the two scan files to /opt/claude-workflows/devcontainer-config/ (root-owned by the existing RUN)"; "hashes every config value, URL-like key part and link target (perl Digest::SHA) before anything is printed or stored"; "A Dockerfile COPY … broke decision-log row 71's invariant … (pinned by cc-isolated-functions.bats)"; "The release paste's check count follows GATE_CODE's two new paths (nine to eleven)"; "Size trimmed to the 400-line cap"

**Location:** commit a7bc088a, commit a0585514
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers each statement as of its own commit. a7bc088a's Dockerfile COPY was removed by a0585514 and is not in 88bd68ab. a7bc088a's hashing list did not then include `@` path parts (added in c0c5e0af and c311217d).

- a7bc088a's diff adds `COPY cc-exit-scan.sh cc-gitdir.sh /opt/claude-workflows/devcontainer-config/` before the RUN at `Dockerfile:525`.
- `git diff --numstat e9e38cce a0585514 -- . ':!docs/'` gives 382 + 18 = 400 changed lines (468 at a7bc088a). Log row 62's gate "fires above 400" (`docs/decisions/log.md:85`).
- The count change is Claim 34's.

**Evidence:** `git show a7bc088a -- devcontainer-config/Dockerfile`, `docs/decisions/log.md:85`, `$S/r2logs/probe-counts.out`, `test/cc-isolated-functions.bats:1040-1042`

---

## Claim 36: Commit messages c0c5e0af and c311217d: A1-A6 ("Tested with a renamed _snap_bytes"; "@ … hashed … Tested"; "an absolute hooksPath into one, or a bare remote in one, is now a change. Tested."; "a drop answer refuses"; "/workspace comes from GIT_EXIT_SCAN_CONTAINER_WS"); "GES_PERL now hashes an @ part in any field of the printed record. Tested with a bare repo at that path."; "It now uses main's own config's values when it has any. Tested."; "those per-worktree remote records are dropped. Tested."

**Location:** commit c0c5e0af, commit c311217d
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers each named fix and its test at 88bd68ab. It does not re-run the tests at those two commits.

- `perl -e "$GES_PERL" "$ws" "$GIT_EXIT_SCAN_CONTAINER_WS"` (`scripts/lib/git-exec-state.sh:73`)
- `@hp = @lp if @lp` (`:41`)
- the `remote` drop at `:59`
- the drop refusal at `:133`
- tests: `sed -i 's/_snap_bytes/_snap_nb/g'` (`test/scripts/git-exec-state.bats:151`); `git init -q --bare 'x/u:SECRET1@h/r'` (`:99`); cases `in/h/pre-commit` and `in/u.git/hooks` (`:76-77`); `git remote add up ./up.git` plus new worktrees reading unchanged (`:87-95`)

E1 passes all of them.

**Evidence:** `scripts/lib/git-exec-state.sh:41,59,73,133`, `test/scripts/git-exec-state.bats:76-77,87-99,151`, `$S/r2logs/bats-ges.out`

---

## Claim 37a: "c0c5e0af's drop matched any depth under <worktree>/<relative hooksPath>, so a repo nested in a worktree's hooks dir hid its hooks. The drop now takes the dir and its entries only, as _snap_hooks lists them. The in/sub change case fails on c311217d and passes here."

**Location:** commit 88bd68ab
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the depth fix and the stated fail/pass pair. Path normalisation is Claim 27's.

E2 (c311217d's lib, 88bd68ab's tests) fails with `want in/sub/.git/hooks/pre-commit in: …`. That output lists the nested repo's config but not its hook. E1 at 88bd68ab passes.

**Evidence:** `scripts/lib/git-exec-state.sh:58`, `test/scripts/git-exec-state.bats:74`, `$S/r2logs/bats-old.out`, `$S/r2logs/bats-ges.out`

---

## Claim 37b: "NOT checked reasons hide an @ part by the same /-segment rule as the records."

**Location:** commit 88bd68ab
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers the two regexes. The difference makes reasons hide more, never less, so no `@` part escapes.

The records use `s{[^/\t ]*\@[^/\t ]*}{hn($&)}ge` (`scripts/lib/git-exec-state.sh:66`), which stops at `/`, tab and space. The reasons use `sed -E 's#[^/]*@[^/]*#(hidden)#g'` (`:72`), which stops only at `/`. In E8, on `/r/a b@c/cfg` the record rule gives `/r/a #H/cfg` and the reason rule gives `/r/(hidden)/cfg`. A precise version: "by a /-segment rule like the records' (it also spans spaces)".

**Evidence:** `scripts/lib/git-exec-state.sh:66,72`, `$S/r2logs/probe-at.out`

---

## Claims Requiring Attention

### Incorrect
(none)

### Stale
- **Claim 11** (`docs/working/research-2026-12-07-git-exec-state-c2.md:70`): the "~210 lines" plan figure. The lib is 155 lines since a0585514's trim.

### Mostly Accurate
- **Claim 2** (`docs/working/research-2026-12-07-git-exec-state-c2.md:5`): FP-107 is an exit-code entry. Add it to the list of kinds.
- **Claim 7b** (`docs/working/research-2026-12-07-git-exec-state-c2.md:46`): a W record holds a config path (or a URL, for remotes), not a value. Name the field correctly.
- **Claim 8** (`docs/working/research-2026-12-07-git-exec-state-c2.md:51`): the "real path" copy is only `./` stripping. A `..` or symlinked hooksPath makes every new loop worktree read as a change (E7).
- **Claim 9** (`docs/working/research-2026-12-07-git-exec-state-c2.md:52`, `scripts/lib/git-exec-state.sh:20`): a renamed local dies only when this run reads it. Renamed append-only arrays (`_snap_urls`, `_snap_rbases`) do not die.
- **Claim 27** (`scripts/lib/git-exec-state.sh:33-35`): the hook drop holds for normalised relative values only. Say that others read as changes.
- **Claim 32** (`scripts/lib/git-exec-state.sh:126-127`): add "not drop" to the acceptance condition.
- **Claim 37b** (commit 88bd68ab): the reason rule also spans spaces, so it is stricter than the records' rule, not the same.

### Unverifiable
- **Claim 14** (`docs/working/research-2026-12-07-git-exec-state-c2.md:88`): the digest timings and the `external/` share. Verifying them needs timed runs against the real `/workspace` checkout.

## Goal-Alignment Note

The branch's goal is a digest section that does four things: it fails closed, it flags any new thing git would run, it never shows a secret, and only an owner's answer accepts the state. At 88bd68ab:
- **The claims bearing on that goal hold under execution.** These are the no-exec reads, the NOT checked paths (including a death in the scan), the redaction of values and `@` parts, the sole writer of the baseline, and the answer and drop rules.
- **The 88bd68ab fix works.** The nested-repo case fails on c311217d and passes here.

The findings are wording drift, plus one behaviour narrower than its description. The worktree hook drop matches only normalised relative `core.hooksPath` values. Its failure direction is noise, not concealment: E7's `x/../hk` worktree reads as "changed", which costs an fyi entry per new loop worktree in a repo configured that way, and hides nothing. The "renamed local dies" coupling note is true for the names a run actually reads. Where a rename does not die, the lib does not read that array, so no wrong output was produced in these probes. No claim names a symbol, option or file that does not exist.
