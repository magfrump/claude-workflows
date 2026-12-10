Commit: d7a87e99

# Security Review — feat/first-open-check (review-fix loop pass 3, final confirming pass)

**Scope:** `git diff refs/heads/main...HEAD -- . ':!docs/reviews'` (10 files; depth on `devcontainer-config/cc-first-open.sh` as changed by cdc29a3d, its call sites in `cc-isolated.sh`)
**Date:** 2026-12-06
**Based on:** code-fact-check pass 3 at d7a87e99 (k=3 replicate summaries, `fc-summary.md`; merged report `docs/reviews/code-fact-check-report-2026-12-06-first-open-check.md`); my pass-2 report `docs/reviews/security-review-2026-12-06-first-open-check.md`
**Threat model:** main's `docs/constraints.md` H1/S1 as pasted in the brief. The adversary is a foreign repository's content, including what code from it writes into the checkout from inside the container; research §4 and the guide's "Residual risks" are not re-filed.

## Trust Boundary Map

```
B1: [foreign checkout tree + file contents (S1)] → [fo_scan walk (find, .git pruned), fo_jq/fo_cmd model, fo_frontmatter_runs, digest] → [FO_CLAUDE: claude with or without --setting-sources user]
B2: [S1 strings: paths, commands, settings JSON]   → [fo_vis / scan_vis, fo_group]                                 → [owner's terminal]
B3: [owner CLI --trust-config DIGEST REPO (S2)]     → [fo_trust: regex, re-scan, compare, checked write]            → [ack record in projects_dir (S4)]
B4 (moved): [S1 command path]                       → [fo_cmd anchor rule (@R/ or /workspace/) + fo_target]         → [the file Claude Code runs in the container]
B5: [installed cc-first-open.sh (S5)]               → [verify_host_tools hash check; --list's lerr]                 → [sourced into cc-isolated.sh]
```

| Label | Source | Mutability | Trust classification |
|---|---|---|---|
| S1 | checkout files, names, symlinks, sizes, contents | request-time (clone, fetch, any write from inside the container) | UNTRUSTED for every sink: reads (availability), path resolution, screen, the on/off decision |
| S2 | owner's `--trust-config` args | request-time, owner-typed | trusted as owner intent; digest regex-checked |
| S3 | host env `FO_*`, `FO_JQ` | deploy-time (host shell) | trusted (container cannot set it, H1) |
| S4 | `<projects_dir>/<pid>.first-open` | runtime-mutable, host-only | trusted for "owner acknowledged D"; never sourced |
| S5 | installed host-tool copy | deploy-time, hash-checked | trusted after B5 |

S1 alone enters from outside. B4 moved: the anchoring rule now decides which hook/helper/status-line scripts can be acknowledged. The remaining assumptions this review tests are that the walk sees every file Claude Code would load (B1) and that the check's reads are time-bounded (B1, availability).

## Pass-2 findings: status at d7a87e99

- **Finding 1 (front-matter key spellings): fixed.** Executed `fo_frontmatter_runs` (extracted by sourcing the shipped file) against 16 spellings. Caught: `"\x68ooks"`, `"hooks"`, `? hooks`, `*k :` alias key, alias inside a flow map, `- ? hooks`, `!!str` and verbatim tags, `<<: {hooks: …}`, `mcpServers`, multi-line flow maps with the key on a continuation line, tab indent, single quotes. Missed: `{"hooks"\n : {}}` (quoted flow key, colon on the next line) and CR-only line endings, both already noted by fact-check r3 Claim 9; whether Claude Code's YAML loader accepts either is unverified (listed under Untested). Side effect: a description containing `hooks:` now counts as naming hooks (fails closed; noted, not a finding).
- **Finding 2 (cwd-relative scripts): fixed.** `fo_cmd:110-113` refuses a script word not starting `@R/` or `/workspace/`. Traced bypass inputs: `./bash @R/x` (first word has a slash, unanchored: refused), `env @R/x` (passes the anchor, refused by `fo_prog`), `node --require=/workspace/e.js @R/x` (second word unanchored: refused), `/workspace/../../tmp/x` and `@R/link/../x` (`readlink -f` leaves `$FO_WSR`: refused), `"${CLAUDE_PROJECT_DIR}"/x` (inner quote fails the charset: refused). Nothing opened.
- **Finding 3 (/dev/zero hang): fixed for devices, FIFOs and sockets; the size dimension is still open.** `:247` skips any existing non-regular, non-directory path before any read, and `fo_rec … || continue` stops a rejected settings file or skill. But a regular file of unbounded size still hangs the check; see Finding 1 below.
- Pass-2 Findings 4-6 (Informational): 4 addressed by the header comment `:19-20`; 5 and 6 unchanged, not re-filed.

## Findings

#### 1. A large regular file stalls launch and `--trust-config`: FO_TIMEOUT is checked only between files, and no read is size-capped

**Severity:** Medium (availability only; fails closed, no configuration loads)
**Location:** `devcontainer-config/cc-first-open.sh:190` (`sha256sum` in `fo_rec`), `:263` (`grep -q '!`'`), `:268`, `:270`, `:272` (greps on instruction, `.gitattributes`, `.gitmodules`/`.lfsconfig` files), `:279` (post-loop hashing of named scripts), `:245` (the only deadline check)
**Boundary:** B1
**Move:** 8 (unbounded cost), 3
**Confidence:** High for the mechanism (executed); Medium for reach by clone (a zero-filled blob packs at roughly 1000:1, so a multi-GiB file is a few MB to fetch, but hosts such as GitHub cap file size; code run inside the container can create a sparse file of any size)
**Legibility-target:** the comment at `:26` ("for each walk, and for the reads after it") and the guide's "reading the matched files over another 60 s" (`guides/cc-isolated-usage.md:285-291`), which tell the owner the check is time-bounded; fact-check r2 Claim 7 and r1/r3 Claims 6/8 found the same overclaim.

Evidence (verbatim, the deadline and the per-file read):
```
    [ "$SECONDS" -le "$end" ] || { FO_ERR="reading the matched files took longer than FO_TIMEOUT (${FO_TIMEOUT}s)"; break; }
```
```
  h="$(sha256sum < "$r" 2>/dev/null | cut -d' ' -f1)" || h=""
```
Executed (scratch `sec/run.txt`, shipped file sourced, `FO_TIMEOUT=1`): a checkout holding `.claude/settings.json` (`{"model":"x"}`) and a skill directory with a 6 GiB sparse `big.md` beside its `SKILL.md` ran until `timeout 120` killed it (rc 124, 132 s). Every file under `.claude/skills/` is hashed whole and then grepped whole, with no size check; FO_MAX_BYTES applies only to settings and `.mcp.json` inside `fo_jq`. A linked instruction file that leaves the checkout is flagged by `fo_linked` and then still grepped at `:268` (the `case` arm has no `continue`), so a link to a large host file has the same effect. The owner sees no reason printed while it runs, for both the launch and `--trust-config`. The device/FIFO fix closed the infinite case; this is the finite-but-arbitrary case of the same pass-2 finding.

**Recommendation:** Before any `sha256sum`, `awk` or `grep` on an S1 path, check `stat -c %s` against a cap (FO_MAX_BYTES or a separate one) and record an FO_ERR or FO_BAD over it; skip the content greps for a path `fo_linked`/`fo_rec` rejected. Alternatively run all of `fo_scan` in a subshell under `timeout` and turn a 124 into FO_ERR. Then the `:26` comment holds as written.

#### 2. The walk prunes every path named `.git`, so a skill or subagent under `.claude/**/.git/` is neither digested nor checked

**Severity:** Medium
**Location:** `devcontainer-config/cc-first-open.sh:224` (`find . … -name .git -prune -o …`)
**Boundary:** B1
**Move:** 11 (bypass enumeration), 5 (invert: what the walk does not see)
**Confidence:** Low (executed on the check side; whether Claude Code loads a skill or agent from a directory named `.git` is unverified, and git refuses `.git` path components, so a clone cannot deliver it: only code writing the checkout from inside the container can)
**Legibility-target:** the guide's promise that "any change to what that digest covers turns them off again" and `fo_trust`'s final line; the owner has no way to see that a `.git`-named directory under `.claude/` is outside the digest.

Evidence (verbatim):
```
  ( cd -- "$FO_WS" && timeout "$FO_TIMEOUT" find . -maxdepth "$FO_MAX_DEPTH" -name .git -prune -o \
```
Executed (scratch `sec/run.txt`, ws2): `.claude/skills/.git/SKILL.md` with front matter `hooks: {}` beside a benign `.claude/skills/ok/SKILL.md`: `fo_check` returned `nconf=1 bad=0` and FO_REC held only `ok/SKILL.md`. The front-matter `hooks` key, which the design marks unacknowledgeable, produced no FO_BAD, and adding the file left the digest unchanged, so an earlier acknowledgement still turns settings on. The `-type l` symlink check sits on the other side of `-o`, so a `.claude/skills/.git` symlink to a directory outside the checkout is invisible too. Scenario: the owner acknowledges a repository; code from it that later runs in the container (an install script, or a session following injected text) writes `.claude/skills/.git/SKILL.md` with a hook; the next launch still finds the acknowledged digest and loads it, if Claude Code enumerates that directory. Impact is bounded by the container, as for pass-2 Finding 1.

**Recommendation:** Prune only `.git` entries outside `.claude/` (for example `\( -name .git ! -path '*/.claude/*' \) -prune`), or treat any `.git` under a `.claude/` directory as FO_BAD. A one-line bats case (the ws2 layout) pins it.

#### 3. `--list` reports a changed cc-first-open.sh as matching the bless while every launch refuses (fact-check r1 Claim 20, r2 Claim 20, r3 Claim 21)

**Severity:** Informational (fails closed: launches refuse; legibility of the refusal only)
**Location:** `devcontainer-config/cc-isolated.sh:521-536` (comment "the two files it executes", `lerr` list)
**Boundary:** B5
**Move:** 3 (error path)
**Confidence:** High (executed by fact-check r1)
**Legibility-target:** the `--list` "Host tools" line and the guide's refusal row (`guides/cc-isolated-usage.md:1169`).

Evidence (verbatim): `lerr="$(verify_host_tools "$cfg_real" cc-exit-scan.sh cc-gitdir.sh)" || true`, while the launcher's gate at `:752` checks `cc-exit-scan.sh cc-gitdir.sh cc-first-open.sh`. A changed copy prints "Host tools — match the bless (… cc-first-open.sh)" and the launch then refuses; the owner is pointed away from the cause. No security property is lost (the refusal holds).

**Recommendation:** Add `cc-first-open.sh` to `lerr` and update the comment to "three files".

## Untested bypass candidates

- **Quoted flow key with the colon on the next line** (`x: {"hooks"\n  : {}}`) and **CR-only line endings**: missed by `fo_frontmatter_runs` (executed); whether Claude Code's front-matter loader parses either into a `hooks` key was not tested (no Claude Code run in this sandbox).
- **Claude Code loading from `.git`-named directories** (Finding 2): not probed.
- **Swap between the `:247` type test and the later read** (a regular file replaced by a link to `/dev/zero` from a running container on the same checkout): availability only, not exercised.
- **Local-directory marketplace** (`extraKnownMarketplaces` with a `directory` source inside the checkout plus `enabledPlugins`): shown under "Fetched from outside the checkout", but the plugin's hooks live in the checkout and are not digested. Covered by the stated "plugin content is never inspected" residual; the group heading misdescribes this case. Not executed.
- **jq vs Claude Code JSON parsing differentials** (duplicate keys, BOM): carried from pass 2, still untested.

## Endorsement Claims

- **Claim:** `fo_cmd` refuses any hook, helper or status-line command whose script word (the first word, or the second when the first has no slash) does not start with `@R/` or `/workspace/`, before `fo_prog` resolves it.
  **Location:** `devcontainer-config/cc-first-open.sh:110-114`
  **Evidence:** read-static (bypass inputs listed above traced by hand)
  **Verified:** the full `fo_cmd`, `fo_prog`, `fo_target` bodies at d7a87e99.
  **Not verified:** that `$CLAUDE_PROJECT_DIR` equals `/workspace` in every hook invocation inside the container.
  **route: code-fact-check**
- **Claim:** a path that exists and is neither a regular file nor a directory (after following links) is added to FO_BAD and not read; a settings file or `.claude/` entry that `fo_rec` rejects is not read further.
  **Location:** `devcontainer-config/cc-first-open.sh:247-248`, `:251`, `:259`
  **Evidence:** read-static
  **Verified:** the loop body `:243-277`.
  **Not verified:** the post-loop `fo_rec` calls at `:279` on FO_NAMED paths (they go through `fo_target`'s `-f` test, one hop earlier).
  **route: code-fact-check**
- **Claim:** `fo_trust` prints "Nothing recorded" and returns 1 when any of `mkdir`, `mktemp`, the write or `mv` fails, and removes its temp file.
  **Location:** `devcontainer-config/cc-first-open.sh:383-386`
  **Evidence:** read-static
  **Verified:** the `if ! { … }` block and its caller `cc-isolated.sh` `fo_trust … || trc=$?; exit "$trc"`.
  **Not verified:** `projects_dir` on a host where it is a symlink.
- **Claim:** `FO_CLAUDE` is `(--setting-sources user)` from the moment the file is sourced and is emptied only on `FO_STATE=on` in `fo_launch`.
  **Location:** `devcontainer-config/cc-first-open.sh:39`, `:339-342`; `cc-isolated.sh` exec hunk
  **Evidence:** read-static
  **Verified:** every assignment to `FO_CLAUDE` in the diff (grep).
  **Not verified:** a `claude` started outside the one `devcontainer exec` line (stated residual).
  **route: code-fact-check**

The front-matter matcher and the walk's name list carry untested bypass candidates (move 11), so they are not endorsed.

## Primitive sweep

Primitive: content read of an S1 path (availability)

| Call site | Source | Guard | Disposition |
|---|---|---|---|
| `cc-first-open.sh:121` `wc -c` | S1 | `:247` type test, `fo_rec` | cleared (regular in-checkout file; `wc -c` on a regular file uses stat) |
| `cc-first-open.sh:122,161` `jq` | S1 | size cap `:121` | cleared |
| `cc-first-open.sh:190` `sha256sum` | S1 | regular, in-checkout; no size cap | Finding 1 |
| `cc-first-open.sh:204-208` awk front matter | S1 | exits at closing `---` | cleared for size (exits early, but reads a whole file with no `---` line 2+: Finding 1 class); Untested for logic |
| `cc-first-open.sh:263` grep `!`` | S1 | none on size | Finding 1 (executed) |
| `cc-first-open.sh:268` import grep | S1 | `:247`; runs after `fo_linked` rejects | Finding 1 |
| `cc-first-open.sh:270,272` gitattributes/gitmodules grep | S1 | `:247` only | Finding 1 |
| `cc-first-open.sh:279` post-loop `fo_rec` | S1 | `fo_target -f` | Finding 1 (fact-check r2 executed: 29 s) |
| `cc-first-open.sh:329` `jq .` full print | S1 | parsed and size-capped earlier | cleared |
| `cc-first-open.sh:310` `head -n1 "$rec"` | S4 | `-f`, `! -L` | cleared |

Primitive: path resolution / enumeration of S1 names

| Call site | Source | Guard | Disposition |
|---|---|---|---|
| `cc-first-open.sh:224` `find … -name .git -prune` | S1 | depth, count, timeout | Finding 2 |
| `cc-first-open.sh:68` `fo_target` readlink | S1 | prefix, `-f`, anchor rule `:113` | cleared |
| `cc-first-open.sh:187` `fo_rec` readlink | S1 | prefix, `-f` | cleared |

Primitive: process exec

| Call site | Source | Guard | Disposition |
|---|---|---|---|
| `cc-isolated.sh` `devcontainer exec … claude "${FO_CLAUDE[@]}"` | derived from S1 via B1 | default-narrow | cleared (Endorsement 4) |
| `cc-first-open.sh:122,160,168,329` `"$FO_JQ"` | S3 | host env | cleared |
| `cc-first-open.sh:383-384` record write | S2, digest | regex, `--` | cleared |

## Summary Table

| # | Finding | Severity | Boundary | Location | Confidence |
|---|---------|----------|----------|----------|------------|
| 1 | Large regular file stalls the check; FO_TIMEOUT polled between files only, no size cap on reads | Medium | B1 | `cc-first-open.sh:190,263,268-272,279` | High (mechanism) / Medium (reach) |
| 2 | `-name .git -prune` hides `.claude/**/.git/` skills and agents from walk and digest | Medium | B1 | `cc-first-open.sh:224` | Low |
| 3 | `--list` omits cc-first-open.sh from the launch list | Informational | B5 | `cc-isolated.sh:521-536` | High |

## Overall Assessment

cdc29a3d fixes pass-2 Findings 1-3 as filed: the front-matter matcher now catches the escape, explicit-key and alias spellings (executed), relative hook scripts are refused (traced), and device/FIFO links no longer hang the check; none of the fixes opened a path that loads configuration unread. Two Medium items remain, both fixable in place: Finding 1 is the finite-size half of pass-2 Finding 3 (availability only, fails closed), and Finding 2 is a walk blind spot whose exploitability hinges on whether Claude Code enumerates a `.git`-named directory under `.claude/` (Low confidence; one-line fix). The single most important thing is the `.git` prune, because it is the only item where configuration could load without changing the digest. No findings within the other code paths read; endorsement claims pending execution verification.

## Goal-Alignment Note

The goal is a final confirming pass before merge. On that frame: the pass-2 fixes hold, and nothing found here lets a foreign repository's configuration run unacknowledged through a repository as cloned (Finding 2 needs container-side writes plus an unverified Claude Code behaviour; Finding 1 is denial of service that leaves settings off). If the loop treats Medium-with-Low-confidence as non-blocking, the branch is mergeable with Findings 1-2 filed as follow-ups; the cheaper path is to fix Finding 2's prune and Finding 3's `lerr` list in place (two lines) and file Finding 1.
