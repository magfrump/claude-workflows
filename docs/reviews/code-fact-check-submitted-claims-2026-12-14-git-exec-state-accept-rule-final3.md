Commit: 486b3096

# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-12-09-git-exec-state-accept-rule (branch feat/git-exec-state-accept-rule)
**Scope:** Submitted claims only (three critic endorsements from the final confirming review, iteration 4); no claims harvested from the diff. Numbered from 16.
**Checked:** 2026-12-14
**Total claims checked:** 4 (claims 16, 17a, 17b, 18)
**Summary:** 2 verified, 1 mostly accurate, 0 stale, 1 incorrect, 0 unverifiable

Hallucination-pattern log: `docs/reviews/hallucination-patterns.md` was read. None of the claims below matches a logged pattern, and none of the verdicts is a fabrication (no new entry).

Execution logs are in the scratch directory, outside the worktree (the brief permits only this one file inside it): `/tmp/claude-1000/s/793368012320/scratchpad/2026-12-09-git-exec-state-accept-rule/sub/logs/`.

---

## Submitted Claims

## Claim 16: "The one place an ID is put into awk program text (scripts/lib/git-exec-state.sh:202, ges_files' BEGIN { id = "%s" }) is reached only after scripts/dev-cycle.sh:146 checks the argument against ^Q-[0-9]+$."

**Submitted by:** security-reviewer
**Location:** `scripts/lib/git-exec-state.sh:202`; `scripts/dev-cycle.sh:145-146`
**Type:** Architectural / Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every path from the command line to the `printf 'BEGIN { id = "%s" }'` at :202: the only caller chain is dev-cycle.sh's arg check, then `ges_run ges_baseline`, then `ges_files`. The claim's "one place" also holds, because the lib's other awk calls take the ID through `-v id=`. Does not establish safety for any future caller of `ges_files` that skips the arg check, or for a GES_ID set some other way in a sourcing script (no such caller exists at 486b3096).

The injection site:

```bash
# scripts/lib/git-exec-state.sh:202
    main_file "$p" "$(printf 'BEGIN { id = "%s" }' "$1")$GES_OK_AWK$GES_FILE_AWK" || { echo "$FILE_WHY"; return 2; }
```

(excerpt ends :202; the enclosing `ges_files()` runs :196-206, all read.) The ID's other awk uses pass it as data: `awk -v id="$GES_ID"` (`git-exec-state.sh:174`) and `awk -F'\t' -v id="$1"` (`:237`).

The gate:

```bash
# scripts/dev-cycle.sh:145-146
    --git-exec-baseline) CHECK="$1"; CHECK_ARGS=("${2:-}")
      [[ $# -eq 2 && "${2:-}" =~ ^Q-[0-9]+$ ]] || { echo "$1 needs one Q-NNN" >&2; exit 1; }; break ;;
```

The only route to `ges_files` is `ges_run ges_baseline "${CHECK_ARGS[0]}"` (`scripts/dev-cycle.sh:238`), then `l="$(ges_files "$1")"` (`git-exec-state.sh:241`). A grep of the repo's `.sh`/`.bats` files finds no other caller (paraphrased — no quote available because the claim is about the absence of other call sites, shown by grep). There is also a second, independent gate before :241. `ges_baseline` runs `check_answer "$1"` first (`git-exec-state.sh:217`). That function prints `skip ...: not a question ID` unless `[[ "$a" =~ ^Q-[0123456789]+$ ]]` (`scripts/lib/dev-cycle-read.sh:1422`), and that output lands in the `*) ... ges_refuse ...; return` arm (`git-exec-state.sh:223`).

Executed check: `bash scripts/dev-cycle.sh --git-exec-baseline <arg>` was run in the worktree for seven hostile or malformed arguments under three locales (C, C.UTF-8, and en_US.UTF-8, which the container lacks), plus two arguments at once. The arguments were an awk-breakout string `Q-1"}{system("touch …/pwn")}{"`, `Q-1` with a trailing newline, `Q-` followed by an Arabic-Indic digit, `Q-1 `, `q-1`, the empty string and `Q-`. Every run printed `--git-exec-baseline needs one Q-NNN` and exited 1, and the marker file was never created. Bash's `=~` anchors `$` at the end of the string (no REG_NEWLINE), so a trailing newline fails the match.

**Evidence:** `scripts/dev-cycle.sh:145-146`, `scripts/dev-cycle.sh:238`, `scripts/lib/git-exec-state.sh:174`, `scripts/lib/git-exec-state.sh:196-206`, `scripts/lib/git-exec-state.sh:217-223`, `scripts/lib/git-exec-state.sh:237`, `scripts/lib/git-exec-state.sh:241`, `scripts/lib/dev-cycle-read.sh:1422`; command `cd /workspace/.worktrees/wt-2026-12-09-git-exec-state-accept-rule && LC_ALL=<loc> timeout 30 bash scripts/dev-cycle.sh --git-exec-baseline <arg>` (per argument and locale), probe exit 0, run at 2026-12-15T00:13:42Z UTC; output `/tmp/claude-1000/s/793368012320/scratchpad/2026-12-09-git-exec-state-accept-rule/sub/logs/claim16.txt`
**Legibility-target:** The comment above `ges_files` (`git-exec-state.sh:194-195`) could say that its ID is spliced into awk text and must already match `^Q-[0-9]+$`. The guard lives 100 lines away in another file.

---

## Claim 17a: "every git call in the scan is `git config --file ... --no-includes`, run from /"

**Submitted by:** security-reviewer
**Location:** `devcontainer-config/cc-exit-scan.sh:379`, `:513`, `:639`, `:719`; `scripts/lib/git-exec-state.sh:59-69`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every git invocation that `ges_snapshot` triggers, through `git_exec_snapshot` and its helpers (four call sites in cc-exit-scan.sh plus `ges_base`). Every scan call does run from `/` with `--no-pager … --no-includes`. The `--file` part fails for one call site, and the snapshot function adds one git call outside the scan. Does not establish what other env the operator's shell hands down (for example a caller-set `GIT_DIR`, which dev-cycle.sh does not clear).

Three of the four scan call sites name a file:

```bash
# devcontainer-config/cc-exit-scan.sh:513 (same form at :719; :379 is the same with --get core.worktree)
  if ! (cd / && git --no-pager config --file "$f" --no-includes --null --list) > "$out" 2> "$out.err"; then
```

The fourth, `_snap_host_config`, adds `--file` only when it is given a file. Its first call is made without one (`_snap_host_config "$_snap_gd" "$_snap_ws/.git" "$_snap_ws" &&`, `cc-exit-scan.sh:1039`), so that call reads git's default scopes:

```bash
# devcontainer-config/cc-exit-scan.sh:637-639
  [ -z "$file" ] || src=(--file "$file")
  out="$_snap_tmp/host.$depth.${#_snap_seen[@]}.$RANDOM"
  if ! (cd / && git --no-pager config "${src[@]}" --no-includes --show-origin --null --list) > "$out" 2> "$out.err"; then
```

(excerpt ends :639; the enclosing `_snap_host_config()` runs to :677, read.) Under dev-cycle.sh's `git_harden`, those default scopes are `GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1` plus the `GIT_CONFIG_COUNT` pairs (`scripts/lib/dev-cycle-read.sh:370`). That call therefore reads the harden pairs and nothing the checkout wrote. Outside the scan, `ges_snapshot` first calls `ges_base`, which is `git rev-parse --path-format=absolute --git-common-dir` (`git-exec-state.sh:69`) run in the checkout, not from `/`, under the same hardening (`core.hooksPath=/dev/null core.fsmonitor=false …`, `dev-cycle-read.sh:360`).

Executed check: a PATH shim logged the argv and cwd of every git call during `ges_load && ges_snapshot` on a hostile fixture repo, with and without `git_harden`. Both runs logged the same calls. One was `cwd=<repo> argv=rev-parse --path-format=absolute --git-common-dir`. One was `cwd=/ argv=--no-pager config --no-includes --show-origin --null --list` (no `--file`). All the others were `cwd=/ argv=--no-pager config --file <f> --no-includes [--show-origin] --null --list`.

Precise version: "every git call in the scan runs `git --no-pager config … --no-includes` from `/` (with `--file` except the first default-scope read, which hardening points at /dev/null); the snapshot's one other git call is ges_base's hardened `rev-parse` in the checkout."

**Evidence:** `devcontainer-config/cc-exit-scan.sh:379`, `:513`, `:633-677`, `:719`, `:1039`, `:1056`; `scripts/lib/git-exec-state.sh:59-69`; `scripts/lib/dev-cycle-read.sh:360-370`; command `timeout 120 bash probe.sh <worktree> <fixture repo> harden|plain` (cwd `/tmp/claude-1000/s/793368012320/scratchpad/2026-12-09-git-exec-state-accept-rule/sub/c2/repo`, PATH shim `…/sub/c2/bin/git`), probe exit 0 in both modes, run at 2026-12-15T00:14:00Z UTC; output `/tmp/claude-1000/s/793368012320/scratchpad/2026-12-09-git-exec-state-accept-rule/sub/logs/claim17.txt`
**Legibility-target:** The scan's header ("Config is read with `git config --file <f> --no-includes` from cwd /", `cc-exit-scan.sh:111-112`) carries the same imprecision. It could add that the global/system read omits `--file`.

---

## Claim 17b: "The section 7c snapshot reads agent-writable git config, hooks and attributes as data only … so nothing the checkout configures runs."

**Submitted by:** security-reviewer
**Location:** `devcontainer-config/cc-exit-scan.sh` (git_exec_snapshot :999-1094 and its helpers); `scripts/lib/git-exec-state.sh:59-68`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the snapshot's reads of the checkout's `.git/config`, a config include inside the checkout, hooks, `.gitattributes`, and the container's global and XDG config and attributes. With and without `git_harden`, no configured program ran. Does not establish anything about the scan script's own provenance (`ges_load` sources `devcontainer-config/cc-exit-scan.sh` from beside the running `scripts/`, which is checkout code when dev-cycle.sh runs from the checkout), nor about the git config builtin's parsing of hostile bytes.

Hooks and attributes are touched only by file reads: `find -P … -print0` (`cc-exit-scan.sh:323`), with no `-exec`, and hashing. A grep of cc-exit-scan.sh finds no `eval` and no `-exec`, and its only `source` is its sibling `cc-gitdir.sh` (`:12`) (paraphrased — no quote available because the claim covers the absence of code, shown by grep). Config goes only through `git config --list`/`--get` with `--no-includes` (Claim 17a's quotes). That builtin does not run hooks, fsmonitor, filters, pagers (`--no-pager`) or credential helpers.

Executed check: the fixture repo's `.git/config` set `core.fsmonitor`, `core.pager`, `core.sshCommand`, `alias.config`, `filter.x.clean/smudge`, `diff.y.textconv`, `credential.helper` and `include.path` to an in-checkout file that sets `core.fsmonitor`, each as `touch <marker>`. The repo also had executable hooks (pre-commit, post-checkout, reference-transaction, fsmonitor-watchman, pre-push) that touch markers, a `* filter=x diff=y` `.gitattributes`, and a HOME `.gitconfig`, XDG config and include doing the same. After `ges_load && ges_snapshot` (rc=0, 41 records) in both harden and plain modes, the marker directory was empty.

**Evidence:** `devcontainer-config/cc-exit-scan.sh:12`, `:321-327`, `:999-1094`; `scripts/lib/git-exec-state.sh:13-20`, `:59-68`; same command, cwd, exit and timestamp as Claim 17a; output `/tmp/claude-1000/s/793368012320/scratchpad/2026-12-09-git-exec-state-accept-rule/sub/logs/claim17.txt` (the `-- markers:` sections are empty)
**Legibility-target:** none; `cc-exit-scan.sh:109-112` ("THE SCAN RUNS NOTHING FROM THE REPO") already states this, apart from 17a's `--file` detail.

---

## Claim 18: "The widened ges_names pattern stays linear per line (each match advances the scan past it)."

**Submitted by:** performance-reviewer
**Location:** `scripts/lib/git-exec-state.sh:121-122`
**Type:** Performance
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the cost of `ges_names` on one line, as `GES_FILE_AWK` calls it on every line of every answers file (`:165`), under the container's awk (mawk). The parenthetical "each match advances the scan past it" holds, but the conclusion "linear per line" fails: the cost is quadratic in the number of `Q…digits` tokens on the line. Does not establish a practical impact: the path is the owner-run, one-shot `--git-exec-baseline`, and answers-file lines are owner-written and normally short. It also does not establish behaviour under gawk.

```awk
# scripts/lib/git-exec-state.sh:121-122
function ges_names(l,   s, t) { s = ges_ids(l); while (match(s, /Q[- \t]*[0123456789]+/)) { t = substr(s, RSTART, RLENGTH); gsub(/[- \t]/, "", t)
    if ("Q-" substr(t, 2) == id) return 1; s = substr(s, RSTART + RLENGTH) } return 0 }
```

(the whole function.) Each iteration rebinds `s` to `substr(s, RSTART + RLENGTH)`, so the scan does move forward. The cause of the quadratic cost is an inference (paraphrased — no quote available because it is drawn from the timings below, not from mawk's source). The likely cause is that each iteration copies the rest of the line, and k tokens on an n-byte line cost O(n·k).

Executed timing, one line of a pattern repeated n times, `id=Q-999999` (never matched, so no early return):

| pattern | n=10k | n=20k | n=40k | n=80k (240 KB) |
|---|---|---|---|---|
| `Q-1` | 0.066 s | 0.265 s | 1.018 s | 4.099 s |
| `Q1 ` | 0.005 s | 0.014 s | 0.047 s | 0.166 s |
| `Q 1` | 0.005 s | 0.015 s | 0.049 s | 0.173 s |
| `xx ` (no token) | 0.002 s | 0.002 s | 0.002 s | 0.002 s |

Doubling n roughly quadruples the time whenever tokens are present, and the time is flat when there are none.

Precise version: "each match advances the scan past it, so the loop ends after at most one iteration per token; the cost is O(n·k) per line (k tokens), quadratic for a line made of tokens, and negligible for real answers lines."

**Evidence:** `scripts/lib/git-exec-state.sh:120-122`, `:162-167`; command `timeout 900 bash perf.sh /workspace/.worktrees/wt-2026-12-09-git-exec-state-accept-rule <scratch>` (cwd `/tmp/claude-1000/s/793368012320/scratchpad/2026-12-09-git-exec-state-accept-rule/sub`, awk `/usr/bin/mawk`, `LC_ALL=C`), exit 0, run at 2026-12-15T00:14:23Z UTC; output `/tmp/claude-1000/s/793368012320/scratchpad/2026-12-09-git-exec-state-accept-rule/sub/logs/claim18.txt`
**Legibility-target:** The performance review's "linear" wording should change to "O(n·k) per line, quadratic in tokens per line; cold owner-run path". No code comment states linearity, so no code text needs to change.

---

## Claims Requiring Attention

### Incorrect
- **Claim 18** (`scripts/lib/git-exec-state.sh:121-122`): "stays linear per line" is refuted. The time grows quadratically with the number of Q-tokens on a line (4.1 s for a 240 KB `Q-1…` line in mawk). The endorsement should say O(n·k) on a cold path, not linear.

### Mostly Accurate
- **Claim 17a** (`devcontainer-config/cc-exit-scan.sh:639`): one scan call (the first `_snap_host_config` read) omits `--file` and reads the default scopes, which hardening points at /dev/null. `ges_base` adds a hardened `git rev-parse` in the checkout. The run-nothing conclusion (17b) stands.

## Goal-Alignment Note
- Success criterion (restated verbatim): a report saved to /workspace/.worktrees/wt-2026-12-09-git-exec-state-accept-rule/docs/reviews/code-fact-check-submitted-claims-2026-12-14-git-exec-state-accept-rule-final3.md, first line `Commit: 486b3096`, with a `## Submitted Claims` section, each claim with the submitting critic's name, Verdict, Verification mode, Scope, Evidence (file:line), Legibility-target.
- Answered: all three submitted claims, each verified by running it. Claim 16 is Verified. The second security claim was split: 17a (the `--file` mechanism) is Mostly accurate and 17b (runs nothing) is Verified. Claim 18 (linear) is Incorrect, measured as quadratic in tokens per line.
- Out of scope: no claims were harvested from the diff. No code-review findings were filed, though the cold-path quadratic in `ges_names` and the scan script's own provenance are noted only in the Scope fields.
- Escalate: Claim 18's verdict means the performance-reviewer's endorsement cannot stand as written. The orchestrator decides whether the cold-path O(n·k) cost needs a row. Nothing here blocks the security claims.
