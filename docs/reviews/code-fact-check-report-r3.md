Commit: d59141d3

# Code Fact-Check Report

**Repository:** claude-workflows (worktree `/workspace/.worktrees/wt-2026-12-03-gate-pin-filter-drivers`, branch `fix/gate-pin-filter-drivers`)
**Scope:** `git diff d76eb925..d59141d3` restricted to `scripts/build-loop.sh`, `test/scripts/build-loop-{check,merge,free,dispatch}.bats`, `docs/working/research-2026-12-03-gate-pin-filter-drivers.md`, and the commit messages of 80cadb08 and 270999db (final confirming pass, replicate k=3)
**Checked:** 2026-12-03 (probes ran 2026-12-04T01:37Z-01:41Z UTC)
**Total claims checked:** 49
**Summary:** 43 verified, 4 mostly accurate, 0 stale, 2 incorrect, 0 unverifiable

Hallucination-pattern log (`docs/reviews/hallucination-patterns.md`) read first. No claim here matches a logged pattern. The closest is the `GIT_CONFIG_COUNT`/`board.sh` entry (an env-var effect claimed without the unset being read). Claims 23 and 44 make the analogous `GIT_CONFIG` claim, and an executed probe confirms both.

**Execution provenance.** All captured outputs sit in the replicate scratch dir `/tmp/claude-1000/s/002656775965/scratchpad/2026-12-03-gate-pin-filter-drivers/review2/fc3/` (abbreviated `FC3/` below). Per the review rules, nothing was written into the worktree except this report, so the logs are not under `docs/reviews/execution-logs/`.

| ID | Command | cwd | Exit | UTC | Output |
|---|---|---|---|---|---|
| E1 | `timeout 60 bash probe1.sh` (git 2.39.5: process-vs-clean, empty pins, GIT_CONFIG and `git config`, `-c` split, grep exit codes, includes) | FC3 | 0 | 2026-12-04T01:37:52Z | `FC3/probe1.out` |
| E2 | `timeout 60 bash probe2.sh` (required=true with and without the required=false pin, GIT_CONFIG and status, racily clean, owner status refresh) | FC3 | 0 | 2026-12-04T01:38:13Z | `FC3/probe2.out` |
| E3 | `timeout 900 bats -f 'gate-pin-filter-drivers' test/scripts/build-loop-{check,merge,free,dispatch}.bats` at d59141d3 | worktree | 0 (8/8 ok) | 2026-12-04T01:38:22Z | `FC3/bats-branch.out` |
| E4 | same command against `git archive d76eb925 scripts test` with d59141d3's four bats files dropped in | `FC3/repro-main` | 1 (7/8 fail; only "--merge into W in a git-lfs-shaped repository" passes) | 2026-12-04T01:38:37Z | `FC3/bats-main.out` |
| E5 | `timeout 900 bats -f 'GIT_CONFIG set' test/scripts/build-loop-check.bats` against `git archive 80cadb08 scripts test` plus d59141d3's bats files | `FC3/repro-80c` | 1 ("the gate ran a filter") | 2026-12-04T01:38:42Z | `FC3/bats-80c.out` |
| E6 | `timeout 60 bash probe3.sh` (gate env vs owner env for `checkout-index -f`: repo-config filter selected by info/attributes, by the user's global attributes file, and global-config filter) | FC3 | 0 | 2026-12-04T01:39:55Z | `FC3/probe3.out` |
| E7 | `timeout 60 bash probe4.sh` (do a parent status's GIT_CONFIG_KEY_n pairs reach the submodule's status child?) | FC3 | 0 | 2026-12-04T01:40:53Z | `FC3/probe4.out` |
| E8 | `timeout 600 bats -f 'ordinary git setup' test/scripts/build-loop-merge.bats` at d59141d3 | worktree | 0 | 2026-12-04T01:41:01Z | `FC3/bats-ordinary.out` |

No probe or bats process of this replicate was left running; `ps` showed only another session's `wt-dev-cycle-health` bats run.

---

## Claim 1: "run against main's `scripts/build-loop.sh` (a `git archive d76eb925 scripts test` copy with this branch's test files dropped in) fails 6 of 7 cases (all but the lfs fast-forward case, which passes on both); on this branch all pass. The GIT_CONFIG case added after review pass 1 also fails without its fix."

**Location:** `docs/working/research-2026-12-03-gate-pin-filter-drivers.md:5`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the 8 cases matching `gate-pin-filter-drivers` (the original 7 plus the GIT_CONFIG case) at d76eb925, at 80cadb08 (GIT_CONFIG case only) and at d59141d3, on git 2.39.5. It does not establish the outcome on other git versions.
**Legibility-target:** for-orchestrator-synthesis

E4: `not ok` for cases 1-5, 7 and 8, and `ok 6 --merge into W in a git-lfs-shaped repository ...`. That is 6 of the original 7 failing, the lfs fast-forward case passing, and the GIT_CONFIG case (3) failing too. E3: `1..8`, all `ok`. E5 (80cadb08's script, before `env -u GIT_CONFIG`): `not ok 1 --check pins a planted filter driver with GIT_CONFIG set ...` with `# the gate ran a filter`.

**Evidence:** `FC3/bats-main.out`, `FC3/bats-branch.out`, `FC3/bats-80c.out`

---

## Claim 2: "`git_harden` ... pins hooks, fsmonitor and `core.attributesFile`, but no filter driver ... The design pass merged at ab327abf ... named five calls."

**Location:** `docs/working/research-2026-12-03-gate-pin-filter-drivers.md:9`
**Type:** Configuration / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers HARDEN's pair list and the ab327abf design doc's residual count. It does not cover other gate env settings, which Claims 11 and 14 take up.
**Legibility-target:** for-orchestrator-synthesis

`scripts/lib/dev-cycle-read.sh:360`: `HARDEN=(core.useReplaceRefs=false core.hooksPath=/dev/null core.fsmonitor=false core.attributesFile=/dev/null log.date=default log.showSignature=false commit.gpgSign=false i18n.logOutputEncoding=UTF-8)`. No `filter.*` key is in it. `git show ab327abf:docs/working/research-2026-12-03-git-hooks-config-writes-design.md` line 199 says "A repository filter ... therefore runs in five of the gate's git calls".

**Evidence:** `scripts/lib/dev-cycle-read.sh:360-371`, `ab327abf:docs/working/research-2026-12-03-git-hooks-config-writes-design.md:199`

---

## Claim 3: Site table line numbers at main: checkout_gate 1642, land W check 2038, restore 2063, fast-forward 2073, free_one 2261, wt_base 2222, dispatch 2187

**Location:** `docs/working/research-2026-12-03-gate-pin-filter-drivers.md:11-19`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers each cited line of `d76eb925:scripts/build-loop.sh`. It does not cover the Mode column beyond the enclosing function's name.
**Legibility-target:** for-orchestrator-synthesis

At d76eb925: 1642 is `git status --porcelain=v1 -z --untracked-files=no --ignore-submodules=none`, 2038 is `git -C "$w" status --porcelain=v1 -z --untracked-files=no`, 2063 is `git -C "$w" checkout-index -f -q -- "$p"`, 2073 is `... merge --ff-only ...`, 2187 is `git worktree add -q --lock ...`, 2222 is `out="$(git -C "$MAINWT" status --porcelain --untracked-files=normal -- "$WT_BASE_NAME" ...`, and 2261 is `git -c status.showUntrackedFiles=normal worktree remove -- "$p"`. Each sits inside the function the table names (checkout_gate at 1634, land 1987, dispatch 2153, wt_base 2204, free_one 2234).

**Evidence:** `d76eb925:scripts/build-loop.sh:1642,2038,2063,2073,2187,2222,2261`

---

## Claim 4: "Confirmed at main by" column (check case: main refuses "git status failed" because the planted process filter ran; lfs case: main passes a stat-stale file; merge case: main merges and the ff overwrites the edit; free and dispatch cases: main leaves the clean marker; restore: scratch probe smudge marker)

**Location:** `docs/working/research-2026-12-03-gate-pin-filter-drivers.md:13-19`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each row's failure mode at d76eb925 as E4 shows it, and the restore row through E6's R1 in the gate's env. It does not establish row 2073's "existing case's clean marker" at main; at the branch, E8 shows that case's clean marker with W's status pinned.
**Legibility-target:** for-orchestrator-synthesis

E4 case 2: `refuse ...: a self-merge brief needs --check run from a clean checkout ...; git status failed or warned in the checkout`. E4 case 1 fails at `touch -d '2001-01-01' a.bin; coref "$STAT$FNOTE"`, so main passed the stale file. E4 case 5 shows `status 0`, `merged docs/working/briefs/2026-10-01-x.md ...`. E4 case 7 shows `# the gate ran a filter`, and case 8 lists `# clean-ran`. E6 R1: `rc=0 a.bin=content` and `smudge-ran` after `checkout-index -f` in the gate env.

**Evidence:** `FC3/bats-main.out`, `FC3/probe3.out`, `FC3/bats-ordinary.out`

---

## Claim 5a: "The writes produce what the owner's own git would."

**Location:** `docs/working/research-2026-12-03-gate-pin-filter-drivers.md:30`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a filter defined in repository config and selected by a repository attribute (`.gitattributes`, `info/attributes`). It does not cover a filter defined globally (the residual at :46 states that case) or selected by the user's global attributes file. It also does not cover what real git-lfs does under the gate's `GIT_CONFIG_GLOBAL=/dev/null` and `GIT_ALLOW_PROTOCOL=none` (credential helper, remote fetch), which was not run.
**Legibility-target:** for-author

The gate env pins `core.attributesFile=/dev/null` and sets `GIT_ATTR_NOSYSTEM=1` (`scripts/lib/dev-cycle-read.sh:360,370`). So an attribute that only the user's `core.attributesFile`, or the XDG `git/attributes` file, assigns is not applied by the unpinned writes. E6 R2 has a repo-config `filter.lfs.smudge` and `*.bin filter=lfs` only in `$XDG_CONFIG_HOME/git/attributes`. The owner's checkout gives `owner: a.bin=content`; the gate env gives `gate:  a.bin=pointer` (`none-ran`). The precise version: "for a filter defined in repository config and selected by a repository attribute file". The global-config half is already qualified at :46 and :50.

**Evidence:** `scripts/lib/dev-cycle-read.sh:360,370`, `FC3/probe3.out`

---

## Claim 5b: "The fast-forward writes again (or deletes) every path the restore wrote (restored paths are paths the merge changes)"

**Location:** `docs/working/research-2026-12-03-gate-pin-filter-drivers.md:30`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the case where the ff completes. It does not cover a ff that fails part way; the residual at :48 states that case.
**Legibility-target:** for-orchestrator-synthesis

`edits()` adds a path to RESTORE only on the branch where it is in CHANGED: `elif [[ -n "${CHANGED[${x:3}]-}" ]]; then if [[ "${x:0:1}" == " " ]] && recoverable ...; then RESTORE+=("${x:3}")` (`scripts/build-loop.sh:2011-2012`). Both callers fill CHANGED from `gate_git diff-tree -r --no-renames --raw -z --ignore-submodules=none "$MAIN_SHA" "$tree"` (`:1878`, set at `:1906`) or from the same diff for `--land-cycle` (`:3042`, `:3051`). `land` then fast-forwards W from MAIN_SHA to NEW, whose tree is that `$tree` (`:2117-2118`, `:2137`). Every restored path therefore differs between HEAD and NEW and is rewritten or deleted.

**Evidence:** `scripts/build-loop.sh:2006-2021`, `:1878-1906`, `:3042-3051`, `:2117-2141`

---

## Claim 6: "`-c` splits at the first `=`, so a driver named `a=b` would pin the wrong key (tested)."

**Location:** `docs/working/research-2026-12-03-gate-pin-filter-drivers.md:38`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers git 2.39.5's `-c` parsing and `GIT_CONFIG_KEY_n` keys that hold `=`. It does not cover other git versions.
**Legibility-target:** for-orchestrator-synthesis

E1 P5: `git -c 'filter.a=b.c.clean=' config --get-regexp '^filter\.a'` prints `filter.a b.c.clean=`, so the key is `filter.a`. E1 P6: an env pair `GIT_CONFIG_KEY_0=filter.a=b.c.clean` lists as `filter.a=b.c.clean=`, which is the intended key with an empty value.

**Evidence:** `FC3/probe1.out`

---

## Claim 7: Name source: `git config --name-only -z --get-regexp '^filter\.'` with GIT_CONFIG unset ("git config alone reads that legacy variable's one file"), includes and `config.worktree` counted, each populated submodule, "git passes the pairs to that child (probed, tested)"

**Location:** `docs/working/research-2026-12-03-gate-pin-filter-drivers.md:39`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers GIT_CONFIG's effect on `git config` versus `git status`, include expansion, and the pairs reaching a submodule's status child (git 2.39.5). `config.worktree` was read from code only (git config's default sources), not probed.
**Legibility-target:** for-orchestrator-synthesis

E1 P4: under `GIT_CONFIG=empty.cfg`, `git config --get-regexp '^filter\.'` lists nothing (rc 1); under `env -u GIT_CONFIG` it lists `filter.f.clean`, `filter.f.process`, `filter.f.required`. E2 C: `git status` under `GIT_CONFIG=empty.cfg` still printed `clean-ran`, so status ignores the variable. E1 P10: an `include.path` file's `filter.inc.clean` is listed. E7: the parent's status without pins gives `sub-clean-ran`; with `filter.sub.clean`/`process` pinned through env pairs it gives `none-ran`. The code matches: `rc=0; env -u GIT_CONFIG git -C "$d" config -z --name-only --get-regexp '^filter\.' > "$GATE_TMP/fk"` (`scripts/build-loop.sh:1053`).

**Evidence:** `FC3/probe1.out`, `FC3/probe2.out`, `FC3/probe4.out`, `scripts/build-loop.sh:1046-1074`

---

## Claim 8: "`clean`, `smudge`, `process` empty (git treats an empty command as no filter) and `required=false`, without which `filter.lfs.required=true` makes status exit 128"

**Location:** `docs/working/research-2026-12-03-gate-pin-filter-drivers.md:40`
**Type:** Behavioral / Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers git 2.39.5's status and checkout with the four pins. It does not cover other git versions.
**Legibility-target:** for-orchestrator-synthesis

E2 A, with required=true and the three commands empty: `fatal: a.txt: clean filter 'f' failed`, `rc=128`. E2 B, with `required=false` added: `rc=0`, `none-ran`. E1 P11: an empty smudge (with the other pins) on `git checkout -- a.txt` gives `no filter ran on checkout`.

**Evidence:** `FC3/probe2.out`, `FC3/probe1.out`

---

## Claim 9: "A failed name read refuses (`FGIT_WHY`), never runs the call unpinned (H2); tested with a git shim."

**Location:** `docs/working/research-2026-12-03-gate-pin-filter-drivers.md:41`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the config read and the ls-files listing failing at `--check`'s site. Claim 30 covers the other sites' wiring.
**Legibility-target:** for-orchestrator-synthesis

`[[ "$rc" -le 1 ]] || { FGIT_WHY="the filter drivers configured in $d could not be read (git config exit $rc)"; return 125; }` (`scripts/build-loop.sh:1054`). The function returns before `env "${pin[@]}" ... git "$@"` (`:1073`). E3 case 4 passes (`coref "the filter drivers configured in . could not be read (git config exit 3)"`, then the ls-files shim). E4 shows the same case failing at main.

**Evidence:** `scripts/build-loop.sh:1053-1061,1073`, `test/scripts/build-loop-check.bats:1036-1043`, `FC3/bats-branch.out`

---

## Claim 10: "In `wt_base` the call is inside `$(...)`, so a failed read surfaces as that function's existing 'git status or check-ignore failed' refusal."

**Location:** `docs/working/research-2026-12-03-gate-pin-filter-drivers.md:42`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers wt_base's handling of fgit's 125. It does not establish that FGIT_NOTE reaches wt_base's "does not ignore" refusal; it does not, because of the same subshell.
**Legibility-target:** for-orchestrator-synthesis

`out="$(fgit "$MAINWT" -C "$MAINWT" status ... 2>/dev/null)" || rc=128` (`scripts/build-loop.sh:2286`), then `if [[ "$rc" -gt 1 ]]; then WT_BASE_WHY="git could not say whether it ignores $b (git status or check-ignore failed)"` (`:2288`). FGIT_WHY, set inside the `$(...)` subshell, is not read (paraphrased — no quote available because the claim is about the absence of any FGIT_WHY read in wt_base `:2268-2293`).

**Evidence:** `scripts/build-loop.sh:2268-2293`

---

## Claim 11: "git_harden sets `GIT_CONFIG_GLOBAL=/dev/null`, so a filter defined only in the owner's global config ... is read by no gate call. The fast-forward ... then writes lfs pointer files where the owner's own git writes content"

**Location:** `docs/working/research-2026-12-03-gate-pin-filter-drivers.md:46`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every gate git call that can apply a filter. It does not cover merge_ident's `git var`, which does read the caller's global config (`env "${CALLER_GLOBAL[@]}" git -c user.useConfigOnly=true var ...`, `scripts/build-loop.sh:1939`) but applies no filter.
**Legibility-target:** for-orchestrator-synthesis

`export GIT_CONFIG_COUNT="$c" ... GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1 ...` (`scripts/lib/dev-cycle-read.sh:370`). E6 R3, with `filter.lfs.smudge` only in global config and the attribute in info/attributes: `owner: a.bin=content`, `gate:  a.bin=pointer`, `none-ran`.

**Evidence:** `scripts/lib/dev-cycle-read.sh:362-371`, `scripts/build-loop.sh:959,1936-1940`, `FC3/probe3.out`

---

## Claim 12: "A filter still runs in the three write calls ... the gate's verdicts no longer depend on it, because the W status that guards the fast-forward is pinned."

**Location:** `docs/working/research-2026-12-03-gate-pin-filter-drivers.md:50`
**Type:** Behavioral / Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the gate's own verdict reads. It does not cover the ff's internal up-to-date check, which still runs clean (E8) and whose filter output can only fail the ff ("the fast-forward in $in failed"), not pass an edit the pinned status saw.
**Legibility-target:** for-orchestrator-synthesis

E8 passes at d59141d3 and asserts `[ -e "$BATS_TEST_TMPDIR/clean-ran" ]` after the merge, while W's status runs through fgit (`scripts/build-loop.sh:2102`). The clean filter therefore ran in the unpinned ff (`:2137`). E3 case 5 shows the pinned W status refusing the edit a lying clean filter hides.

**Evidence:** `FC3/bats-ordinary.out`, `FC3/bats-branch.out`, `scripts/build-loop.sh:2102-2104,2127,2137`

---

## Claim 13: False-refusal residual: "git reads a filtered file whose stat changed (or is racily clean ...) raw ... the refusal now ends with the way forward: the owner's own `git status` there refreshes the index."

**Location:** `docs/working/research-2026-12-03-gate-pin-filter-drivers.md:51`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the racily-clean and stale-timestamp cases and the owner's index-writing status clearing them (git 2.39.5). It does not establish how often this fires.
**Legibility-target:** for-orchestrator-synthesis

E2 E: an lfs-shaped `b.txt` checked out (content; the blob is pointer) shows ` M b.txt` under the pins when racily clean and again with stale timestamps. After the owner's `git update-index -q --refresh`, and separately after an owner `git status` without `GIT_OPTIONAL_LOCKS=0` (E2 F), the pinned status prints nothing. E3 case 1 asserts `coref "$STAT$FNOTE"`.

**Evidence:** `FC3/probe2.out`, `FC3/bats-branch.out`

---

## Claim 14: Other config families: "`diff.*.textconv`/`diff.external` are kept off by `--no-textconv --no-ext-diff` in gate_repo's diffs; merge drivers do not run in a fast-forward; no transport ...; `log.showSignature` and `commit.gpgSign` pinned."

**Location:** `docs/working/research-2026-12-03-gate-pin-filter-drivers.md:52`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the gate's own git calls. It does not cover what a smudge filter that the unpinned writes run (e.g. real git-lfs) may do itself, such as an HTTP fetch or `git credential fill` running a repo-local credential helper.
**Legibility-target:** for-orchestrator-synthesis

`gate_git diff --numstat --diff-algorithm=minimal --no-ext-diff --no-textconv --text` (`scripts/build-loop.sh:1484`), likewise `:1493` and `:2550`. `GIT_ALLOW_PROTOCOL=none` and the `log.showSignature=false commit.gpgSign=false` pairs are set (`scripts/lib/dev-cycle-read.sh:360,370`). A `merge --ff-only` performs no content merge, so no merge driver is consulted (paraphrased — no quote available because this is git's documented ff semantics, not code in this repo).

**Evidence:** `scripts/build-loop.sh:1484,1493,2550,2137`, `scripts/lib/dev-cycle-read.sh:360,370`

---

## Claim 15: "FP-188 (hardened git still honouring a repo-local key: this bug's class) and FP-113 (a guard refusing every existing clone ...)"

**Location:** `docs/working/research-2026-12-03-gate-pin-filter-drivers.md:56-60`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the two entries the doc characterises. It does not verify the full grep list.
**Legibility-target:** for-orchestrator-synthesis

`docs/failure-patterns.md:330`: `**FP-188** ... symptom:hardened-git-log-in-a-checkout-still-honours-repo-local-i18n-logOutputEncoding...`. `:255`: `**FP-113** ... symptom:every-existing-clone-fails-the-new-pre-run-gate cause:overbroad-guard`.

**Evidence:** `docs/failure-patterns.md:255,330`

---

## Claim 16: "or the filter drivers it pins off unreadable ... git status runs with no filter driver, so a filtered file it must hash again (its timestamps changed) reads as modified unless its raw bytes match, and the line then says so."

**Location:** `scripts/build-loop.sh:405-413`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `--check`'s checkout refusal causes and the appended note. It does not cover the submodule-listing failure as a separately named cause, though that is part of reading the drivers.
**Legibility-target:** for-author

The mechanism is right: `CHECKOUT_WHY="${FGIT_WHY:-git status failed or warned in the checkout}"` and `...(git status)$FGIT_NOTE` (`scripts/build-loop.sh:1707-1708`). But git also hashes again a racily-clean entry whose timestamps did not change (E2 E: ` M b.txt` right after checkout). fgit's own comment (`:1041`) and FGIT_NOTE ("or that was just written", `:1072`) name that case, and pass 1's C9 fixed it there; the header's parenthetical "(its timestamps changed)" still omits it. The precise version: "(its timestamps changed, or it was just written)".

**Evidence:** `scripts/build-loop.sh:405-413,1041,1072,1706-1708`, `FC3/probe2.out`

---

## Claim 17: kept line: "the filter drivers it pins off unreadable, or git refused"

**Location:** `scripts/build-loop.sh:708-709`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers free_one's reporting when fgit fails, including the lock being put back. It does not cover the exact line text, which wraps FGIT_WHY as `git refused (...)`.
**Legibility-target:** for-orchestrator-synthesis

`why="${FGIT_WHY:-$(head -n 1 "$GATE_TMP/err")$FGIT_NOTE}"`, then `git worktree lock --reason "${lk#locked }" "$p" ... || why+="; its lock could not be put back"`, then `echo "kept $b $p: git refused ($why)"` (`scripts/build-loop.sh:2327-2329`).

**Evidence:** `scripts/build-loop.sh:2298-2330`

---

## Claim 18: "fgit pins every filter driver off in the calls that only read a work tree ... A filter runs in three calls alone ... land's checkout-index and merge --ff-only in W, and --start's worktree add."

**Location:** `scripts/build-loop.sh:978-982`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every git call in `scripts/build-loop.sh` and `scripts/lib/dev-cycle-read.sh`. It does not cover `scripts/questions.sh archive`, which `recoverable` runs on copies in GATE_TMP and which makes only `rev-parse`/`log` calls.
**Legibility-target:** for-orchestrator-synthesis

A grep for git subcommands that touch a work tree (status, diff, add, checkout(-index), reset, stash, merge, hash-object, worktree add/remove, commit, apply, read-tree, update-index, restore, switch, rm, mv) over both files leaves these work-tree calls: the four fgit sites (`:1706`, `:2102`, `:2286`, `:2326`), `checkout-index` (`:2127`), `merge --ff-only` (`:2137`) and `worktree add` (`:2251`) (paraphrased — no quote available because the claim covers the absence of other calls across two files). Everything else is index-only or object-only: `diff-index --cached` (`:2757`, `:3030`), `check-ignore`, and `gate_git hash-object --no-filters` in gate_repo, which has no attributes. E3 shows no marker at the four pinned sites.

**Evidence:** `scripts/build-loop.sh:1706,2102,2127,2137,2251,2286,2326,2757,3030`, `scripts/lib/dev-cycle-read.sh:513,1293`, `FC3/bats-branch.out`

---

## Claim 19: "For a filter in the repository's own config (git lfs install --local, nbstripout --install) each writes the content the owner's own git would, where an empty smudge would leave git-lfs pointer files."

**Location:** `scripts/build-loop.sh:982-985`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers repo-config filters selected by repo attributes (the shapes the two installers write). It does not cover a repo-config filter selected only by the user's `core.attributesFile`/XDG attributes, or real git-lfs's own network or credential behaviour under the gate env.
**Legibility-target:** for-author

Same finding as Claim 5a. The gate env pins `core.attributesFile=/dev/null` (`scripts/lib/dev-cycle-read.sh:360`), and E6 R2 gives `owner: a.bin=content` versus `gate:  a.bin=pointer` when the attribute comes from `$XDG_CONFIG_HOME/git/attributes`. Within the qualifier it holds: E6 R1 gives `content` with `smudge-ran`, and E3's merge-lfs and dispatch cases pass. The precise version adds "and assigned by the repository's own attributes".

**Evidence:** `scripts/lib/dev-cycle-read.sh:360,370`, `FC3/probe3.out`, `FC3/bats-branch.out`

---

## Claim 20: "A filter in global or system config no gate call reads (git_harden), so content set up that way already arrives as pointers."

**Location:** `scripts/build-loop.sh:985-986`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every gate call that can apply a filter. It does not cover merge_ident's `git var`, which reads the caller's global config (line 961 of the same comment block names that exception) but applies no filter.
**Legibility-target:** for-orchestrator-synthesis

`GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1` (`scripts/lib/dev-cycle-read.sh:370`). E6 R3: `gate:  a.bin=pointer`, `none-ran`.

**Evidence:** `scripts/lib/dev-cycle-read.sh:370`, `scripts/build-loop.sh:959-961,1939`, `FC3/probe3.out`

---

## Claim 21: "The ff writes again (or deletes) every path the restore wrote, so a pin on the restore would not keep the filter off those paths."

**Location:** `scripts/build-loop.sh:986-988`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Same as Claim 5b: covers a completed ff, not one that fails part way.
**Legibility-target:** for-orchestrator-synthesis

Same trace as Claim 5b: RESTORE ⊆ CHANGED (`scripts/build-loop.sh:2011-2012`), and CHANGED is `diff-tree MAIN_SHA tree` (`:1878`, `:3042`), which is exactly what the ff to NEW changes (`:2118`, `:2137`).

**Evidence:** `scripts/build-loop.sh:1878-1906,2006-2021,2117-2141,3042-3051`

---

## Claim 22: "Pinned: clean, smudge and process empty, which git treats as no filter, and required false, so a git-lfs repository (filter.lfs.required=true) is read, not refused."

**Location:** `scripts/build-loop.sh:1030-1032`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the four pinned keys per name and their effect on status (git 2.39.5).
**Legibility-target:** for-orchestrator-synthesis

`for v in clean= smudge= process= required=false; do pin+=("GIT_CONFIG_KEY_$c=filter.${k#x}.${v%%=*}" "GIT_CONFIG_VALUE_$c=${v#*=}"); c=$((c + 1))` (`scripts/build-loop.sh:1068-1069`). E2 A/B gives rc 128 without `required=false` and rc 0 with it.

**Evidence:** `scripts/build-loop.sh:1067-1071`, `FC3/probe2.out`

---

## Claim 23: "The names come from git config at DIR, includes counted (with GIT_CONFIG unset: git config alone reads that one file in place of the repository's, which would hide every name), and from each populated submodule below it at any depth, whose own status git runs with these pairs."

**Location:** `scripts/build-loop.sh:1032-1036`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the read, the work-list recursion and the pairs reaching a submodule status. "Populated" means `$d/$p/.git` exists or is a symlink; a gitlink whose directory lacks `.git` is skipped (git's status does not recurse into it either).
**Legibility-target:** for-orchestrator-synthesis

`[[ "$k" != 160000\ * || ! ( -e "$d/$p/.git" || -L "$d/$p/.git" ) ]] || todo+=("$d/$p")` inside `while [[ ${#todo[@]} -gt 0 ]]` (`scripts/build-loop.sh:1051-1066`). E1 P4, E1 P10 and E7 as in Claim 7. E5 confirms the GIT_CONFIG blinding at 80cadb08, and E3 case 3 confirms the fix.

**Evidence:** `scripts/build-loop.sh:1046-1066`, `FC3/probe1.out`, `FC3/probe4.out`, `FC3/bats-80c.out`, `FC3/bats-branch.out`

---

## Claim 24: "A name written between this read and the call is not pinned"

**Location:** `scripts/build-loop.sh:1036-1037`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the ordering inside fgit. It does not judge S1's acceptance of the window.
**Legibility-target:** for-orchestrator-synthesis

The pin list is built from the files read at `:1053-1065` before `env "${pin[@]}" "GIT_CONFIG_COUNT=$c" git "$@"` at `:1073`, and nothing re-reads in between (paraphrased — no quote available because the claim is about ordering across the whole function `:1046-1074`).

**Evidence:** `scripts/build-loop.sh:1046-1074`

---

## Claim 25: "They ride git_harden's GIT_CONFIG_KEY_n pairs, after its own: a -c pair would split a driver name holding '='."

**Location:** `scripts/build-loop.sh:1037-1038`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers numbering from the exported count (git_harden always runs first, at `:964`, so `${GIT_CONFIG_COUNT:-0}` is never the `0` fallback inside the gate) and the `-c` split. It does not cover callers' `git -c` pairs, which git applies after env pairs.
**Legibility-target:** for-orchestrator-synthesis

`local d="$1" c="${GIT_CONFIG_COUNT:-0}"` (`scripts/build-loop.sh:1047`) continues after `export GIT_CONFIG_COUNT="$c"` set by git_harden (`scripts/lib/dev-cycle-read.sh:370`). The final `env ... "GIT_CONFIG_COUNT=$c"` (`:1073`) applies to the one call only. E1 P5/P6 show the `-c` split.

**Evidence:** `scripts/build-loop.sh:964,1047,1073`, `scripts/lib/dev-cycle-read.sh:362-371`, `FC3/probe1.out`

---

## Claim 26: "A read that fails sets FGIT_WHY and returns 125 without running git (H2)."

**Location:** `scripts/build-loop.sh:1038-1039`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the config read (exit ≥2), ls-files failure, and grep exit ≥2. grep exit 1 (no gitlinks) is treated as success, correctly. It does not cover a `GATE_TMP` write failure on `> "$GATE_TMP/fk"`, which fails the redirect, gives a nonzero rc and still refuses.
**Legibility-target:** for-orchestrator-synthesis

`rc=0; LC_ALL=C grep -z '^160000 ' "$GATE_TMP/fs" > "$GATE_TMP/fg" || rc=$?` then `[[ "$rc" -le 1 ]] || { FGIT_WHY="the submodules in $d could not be listed"; return 125; }` (`scripts/build-loop.sh:1060-1061`). E1 P9: grep no-match rc 1, missing file rc 2. E1 P7: `git config --get-regexp` with no match rc 1. E3 case 4 passes.

**Evidence:** `scripts/build-loop.sh:1053-1061`, `FC3/probe1.out`, `FC3/bats-branch.out`

---

## Claim 27: "FGIT_NOTE, set when any driver was pinned, is the way forward for a status refusal: git reads a filtered file whose timestamps changed, or that is racily clean, raw, so it can show as modified until the owner's own git status (one that may write the index) refreshes it. It is a fragment starting '; '"

**Location:** `scripts/build-loop.sh:1039-1044`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers when FGIT_NOTE is set, its shape, and the refresh behaviour. It does not establish that a pinned driver applies to the refused path; the note is appended whenever any name was pinned (pass 1 C9, accepted).
**Legibility-target:** for-orchestrator-synthesis

`[[ ${#pin[@]} -eq 0 ]] || FGIT_NOTE="; the gate reads tracked files without ..."` (`scripts/build-loop.sh:1072`). E2 E/F: raw ` M` while racily clean or stale, and clean after an owner `git status` that may write the index.

**Evidence:** `scripts/build-loop.sh:1072`, `FC3/probe2.out`

---

## Claim 28: "Gitlinks only (mode 160000), filtered by grep: bash's read is slow on a large index."

**Location:** `scripts/build-loop.sh:1058`
**Type:** Performance
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the mechanism (grep before the bash loop). The speed figure comes from pass 1's bench (0.69 s vs 0.004 s per 100k entries), not re-run here.
**Legibility-target:** for-orchestrator-synthesis

`LC_ALL=C grep -z '^160000 ' "$GATE_TMP/fs" > "$GATE_TMP/fg"`, and the loop reads `< "$GATE_TMP/fg"` (`scripts/build-loop.sh:1060-1065`).

**Evidence:** `scripts/build-loop.sh:1058-1065`, `docs/reviews/performance-review-2026-12-03-gate-pin-filter-pass1.md:32`

---

## Claim 29: checkout_gate: "a change git status shows ..., read by fgit with no filter driver. ... checkout conversions (autocrlf; filters, read raw) ... are allowed"

**Location:** `scripts/build-loop.sh:1690-1696`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the status call and its refusal. "Allowed" holds for a filtered file git need not hash again; a stale one reads raw (Claims 13 and 16).
**Legibility-target:** for-orchestrator-synthesis

`fgit . status --porcelain=v1 -z --untracked-files=no --ignore-submodules=none > "$GATE_TMP/status" ...` (`scripts/build-loop.sh:1706`).

**Evidence:** `scripts/build-loop.sh:1697-1709`

---

## Claim 30: Each of the four call sites refuses on a failed fgit read with FGIT_WHY (falling back to the old text) and appends FGIT_NOTE to its status-based refusal

**Location:** `scripts/build-loop.sh:1706-1708`, `:2019`, `:2102-2103`, `:2286-2288`, `:2326-2327`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers checkout_gate, land and free_one: FGIT_WHY fallback plus FGIT_NOTE. In wt_base, by design, neither is carried (subshell, Claim 10). In land, FGIT_NOTE is appended in `edits()` to the "tracked edits" refusal, including one caused by an unmerged path, which no filter explains.
**Legibility-target:** for-orchestrator-synthesis

`CHECKOUT_WHY="${FGIT_WHY:-git status failed or warned in the checkout}"` / `...(git status)$FGIT_NOTE` (`:1707-1708`); `MERGE_WHY="${FGIT_WHY:-git status failed or warned in $in}"` (`:2103`) and `MERGE_WHY="$in has tracked edits the land can neither carry nor restore:$bad$FGIT_NOTE"` (`:2019`); `why="${FGIT_WHY:-$(head -n 1 "$GATE_TMP/err")$FGIT_NOTE}"` (`:2327`). fgit resets both variables on entry (`:1050`), so no stale value leaks between calls.

**Evidence:** `scripts/build-loop.sh:1050,1706-1708,2006-2021,2102-2104,2286-2288,2326-2329`

---

## Claim 31: "fgit: remove's clean check is a git status in the worktree, run with these pairs."

**Location:** `scripts/build-loop.sh:2325`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers git 2.39.5's `worktree remove` clean check receiving the env pairs. It does not cover names configured only in a submodule of the removed worktree other than through fgit's recursion.
**Legibility-target:** for-orchestrator-synthesis

E4 case 7 (main, unpinned remove): `# the gate ran a filter`. E3 case 7 (`fgit "$p" -c status.showUntrackedFiles=normal worktree remove -- "$p"`, `:2326`): ok, no marker.

**Evidence:** `scripts/build-loop.sh:2326`, `FC3/bats-main.out`, `FC3/bats-branch.out`

---

## Claim 32: "lfs_filter: filter.lfs as git lfs install --local writes it (required true; its process key left out, which fgit pins all the same) ... FNOTE: the way forward a status refusal then adds."

**Location:** `test/scripts/build-loop-check.bats:969-978`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers fgit pinning `process` for every seen name and FNOTE equalling FGIT_NOTE. It does not claim the helper matches git-lfs's exact config, which also sets `process`.
**Legibility-target:** for-orchestrator-synthesis

fgit pins `clean= smudge= process= required=false` for every seen name (`scripts/build-loop.sh:1068`). The FNOTE string is byte-identical to the FGIT_NOTE text at `scripts/build-loop.sh:1072` (paraphrased — no quote available because the string is about 200 characters and both are quoted in full in the diff). E3 cases 1 and 5 assert it.

**Evidence:** `test/scripts/build-loop-check.bats:969-978`, `scripts/build-loop.sh:1068-1072`, `FC3/bats-branch.out`

---

## Claim 33: Test "an honest setup passes every gated mode: git-lfs's local filter config, filter.lfs.required true among it, whose filter the gate does not run" and its comment "Not racily clean (an entry as new as the index git hashes again, raw under the pin)"

**Location:** `test/scripts/build-loop-check.bats:988,992`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the test's pass on the branch, its failure at main, and the racily-clean mechanism (E2 E).
**Legibility-target:** for-orchestrator-synthesis

E3 `ok 1`; E4 `not ok 1` at the `coref "$STAT$FNOTE"` step; E2 E ` M b.txt` when racily clean under the pins.

**Evidence:** `FC3/bats-branch.out`, `FC3/bats-main.out`, `FC3/probe2.out`

---

## Claim 34: Test "--check runs no filter driver planted in the repository's config, a submodule's or an include, by info/attributes or a .gitattributes, whatever its name" and comment "a process command, which git would run in place of clean, breaks git's protocol once it has marked"

**Location:** `test/scripts/build-loop-check.bats:1004,1009-1011`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the plant, include (`a=b.c` with process) and submodule (`.gitattributes`) drivers, whose setup is checked effective before the gate runs.
**Legibility-target:** for-orchestrator-synthesis

E1 P1: with both `clean` and `process` set, the owner's status gives `process-ran` only. E4 case 2 at main: "git status failed or warned in the checkout" (the broken process protocol). E3 `ok 2`.

**Evidence:** `FC3/probe1.out`, `FC3/bats-main.out`, `FC3/bats-branch.out`

---

## Claim 35: Test "--check pins a planted filter driver with GIT_CONFIG set in the caller's environment, which git config alone reads in place of the repository's config"

**Location:** `test/scripts/build-loop-check.bats:1026`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers an empty and a missing GIT_CONFIG file.
**Legibility-target:** for-orchestrator-synthesis

E3 `ok 3`; E5 fails at 80cadb08 with `# the gate ran a filter`; E1 P4 and E2 C show GIT_CONFIG affects `git config` but not `git status`.

**Evidence:** `FC3/bats-branch.out`, `FC3/bats-80c.out`, `FC3/probe1.out`, `FC3/probe2.out`

---

## Claim 36: Test "--check refuses, naming the gap, when it cannot read the filter drivers it pins or list the submodules"

**Location:** `test/scripts/build-loop-check.bats:1036`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a config-read failure (exit 3) and an ls-files failure (exit 128). It does not cover the grep exit ≥2 branch, which was checked statically (Claim 26).
**Legibility-target:** for-orchestrator-synthesis

E3 `ok 4`; E4 `not ok 4`.

**Evidence:** `FC3/bats-branch.out`, `FC3/bats-main.out`

---

## Claim 37: Test "--start's base check runs no clean filter, and the loop's new worktree gets its lfs-shaped files through the smudge filter, as the owner's git would"

**Location:** `test/scripts/build-loop-dispatch.bats:46`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a repo-config filter selected by `.gitattributes`. "As the owner's git would" carries Claim 19's attributes-file qualifier.
**Legibility-target:** for-orchestrator-synthesis

E3 `ok 8`; E4 `not ok 8` with `# clean-ran` listed.

**Evidence:** `FC3/bats-branch.out`, `FC3/bats-main.out`

---

## Claim 38: Test "merged and clean: worktree remove's clean check runs no filter driver, a git-lfs one with required true included, so its view is git's raw one"

**Location:** `test/scripts/build-loop-free.bats:55`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the clean-and-freed path with required=true.
**Legibility-target:** for-orchestrator-synthesis

E3 `ok 7`; E4 `not ok 7`, `# the gate ran a filter`.

**Evidence:** `FC3/bats-branch.out`, `FC3/bats-main.out`

---

## Claim 39: Test "--merge reads W's tracked files without its filter drivers, so a planted clean filter cannot hide an edit the fast-forward would overwrite; the way forward is named" and comment "the owner's own git status sees no edit of the same size (a size change alone shows as one)"

**Location:** `test/scripts/build-loop-merge.bats:74,78-79`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the same-size lying-clean case, whose setup the test asserts is effective. The size-change half rests on git's stat check (a size mismatch is reported as modified without hashing), not probed separately here.
**Legibility-target:** for-orchestrator-synthesis

E3 `ok 5`. E4 case 5 at main: `status 0`, `merged ...`, so the edit was overwritten.

**Evidence:** `FC3/bats-branch.out`, `FC3/bats-main.out`

---

## Claim 40: Test "--merge into W in a git-lfs-shaped repository (filter.lfs.required true): no refusal, and the fast-forward writes W's new files through the smudge filter, as the owner's git would"

**Location:** `test/scripts/build-loop-merge.bats:89`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a repo-config filter selected by `.gitattributes`. "As the owner's git would" carries Claim 19's qualifier.
**Legibility-target:** for-orchestrator-synthesis

E3 `ok 6` (it passes at main too, E4, as the research doc says).

**Evidence:** `FC3/bats-branch.out`, `FC3/bats-main.out`

---

## Claim 41: 80cadb08: "The gate's git status calls (checkout_gate, land's W check, wt_base) and worktree remove's clean check ran any filter driver repository config named ... at main a lying clean filter hid an owner's edit that the fast-forward then overwrote."

**Location:** commit 80cadb08 (message body, paragraph 1)
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the four read sites at d76eb925.
**Legibility-target:** for-orchestrator-synthesis

E4 cases 2, 5, 7 and 8 fail at main for exactly these reasons (Claim 4).

**Evidence:** `FC3/bats-main.out`

---

## Claim 42: 80cadb08: "fgit runs those calls with clean/smudge/process empty and required=false for every driver git config names (includes and submodules counted), as GIT_CONFIG_KEY_n pairs after HARDEN's."

**Location:** commit 80cadb08 (message body, paragraph 1)
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the mechanism as committed. At 80cadb08 the name read honoured a caller's GIT_CONFIG and found no names under it (E5); 270999db fixed that, and its body records the fix (Claim 44).
**Legibility-target:** for-orchestrator-synthesis

`git show 80cadb08:scripts/build-loop.sh` has the same pin loop and `env "${pin[@]}" "GIT_CONFIG_COUNT=$c" git "$@"` (paraphrased — no quote available because the claim concerns the commit's version, whose pin code matches HEAD `scripts/build-loop.sh:1067-1073` apart from the name read).

**Evidence:** `scripts/build-loop.sh:1046-1074`, `FC3/bats-80c.out`

---

## Claim 43: 80cadb08: "The three writes (restore, fast-forward, worktree add) stay unpinned so the owner's and loops' checkouts get the content their own git would (git-lfs)."

**Location:** commit 80cadb08 (message body, paragraph 1)
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the unqualified claim. It does not imply any action beyond what 270999db's body already did: a commit message cannot be amended without a rewrite, and 270999db's body corrects it.
**Legibility-target:** for-author

E6 R3: with lfs in global config (plain `git lfs install`), the owner's checkout gets `content` and the gate's gets `pointer`. E6 R2 shows the same split for a user-level attributes file. Pass 1 already found this (rubric A2), and the 270999db body corrects the global-config half: "Correction to 80cadb08's body: the unpinned writes give the content the owner's own git would only for a filter in the repository's own config". No further fix is needed beyond Claim 46's qualifier.

**Evidence:** `FC3/probe3.out`, commit 270999db body

---

## Claim 44: 270999db: "security F1: git config alone honours GIT_CONFIG, which hid every driver name, so the call ran filters unpinned with no refusal; the read now runs under env -u GIT_CONFIG, with a bats case"

**Location:** commit 270999db (message body)
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the empty-file and missing-file GIT_CONFIG cases.
**Legibility-target:** for-orchestrator-synthesis

E1 P4 (`git config` under GIT_CONFIG gives rc 1 with no names, so it is treated as "none", not as a failure). E2 C (status still runs the filter). E5 shows the case failing at 80cadb08, and E3 shows it passing at HEAD. Code: `env -u GIT_CONFIG git -C "$d" config ...` (`scripts/build-loop.sh:1053`).

**Evidence:** `FC3/probe1.out`, `FC3/probe2.out`, `FC3/bats-80c.out`, `FC3/bats-branch.out`

---

## Claim 45: 270999db: "performance F1: gitlinks are found with grep -z before bash reads them; comments, the usage header and the research doc corrected (fact-check claims 1, 9b, 10, 11, 16, 18; api-consistency 1, 3, 5)"

**Location:** commit 270999db (message body)
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the presence of the grep and the rubric's mapping of each cited finding to "Fixed". Whether each fix is complete is covered by Claims 1, 16, 19, 27 and 32.
**Legibility-target:** for-orchestrator-synthesis

`scripts/build-loop.sh:1060` has the grep. The rubric maps fact-check 1 to A3, 9b to A2, 10/11/18 to C13 and 16 to C9, and api-consistency 1 to A4, 3 to C9 and 5 to C10, all `Fixed` (paraphrased — no quote available because the mapping spans rows 20-42 of the rubric table).

**Evidence:** `scripts/build-loop.sh:1060`, `docs/reviews/code-review-rubric-2026-12-03-fix-gate-pin-filter-drivers.md:19-42`

---

## Claim 46: 270999db: "the unpinned writes give the content the owner's own git would only for a filter in the repository's own config; a filter in global config no gate call reads, so lfs set up that way already arrives as pointers"

**Location:** commit 270999db (message body, "Correction" paragraph)
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the global-config half (verified, E6 R3) and the repo-config half. The latter needs the attribute-source qualifier: E6 R2 shows a repo-config filter selected only by the user's attributes file giving pointers in the gate.
**Legibility-target:** for-author

Same finding as Claims 5a and 19. Because "only for" states a necessary condition, the sentence stays true, but readers will take it as sufficient. It is not: the attribute must also come from the repository. Fixing it means touching the comment at `scripts/build-loop.sh:982-985` and research doc :30; the commit message itself needs no rewrite.

**Evidence:** `FC3/probe3.out`, `scripts/lib/dev-cycle-read.sh:360`

---

## Claim 47a: 270999db Notes: "the enumeration window (security F2) [is a] deferred residual, named in the research doc"

**Location:** commit 270999db (Notes)
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the research doc's residual list at d59141d3, identical to 270999db's (the merge commit changed no file in scope).
**Legibility-target:** for-orchestrator-synthesis

`docs/working/research-2026-12-03-gate-pin-filter-drivers.md:47`: "Enumeration window: a filter name written to the shared config, or a submodule populated, between fgit's read and its call is not pinned."

**Evidence:** `docs/working/research-2026-12-03-gate-pin-filter-drivers.md:47`

---

## Claim 47b: 270999db Notes: "wt_base's whole-index scan (perf F3) ... [is a] deferred residual, named in the research doc"

**Location:** commit 270999db (Notes)
**Type:** Reference
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the research doc at 270999db and d59141d3. It does not cover the rubric, which does record the deferral (C3).
**Legibility-target:** for-author

`grep -n -i 'scan\|whole-index\|whole index\|perf\|F3'` over the research doc returns nothing, and `git diff --stat 270999db d59141d3` shows the doc unchanged. Its only `wt_base` lines are the site-table row (:18) and the refusal note (:42) (paraphrased — no quote available because the claim covers the absence of text). The deferral is recorded only in `docs/reviews/code-review-rubric-2026-12-03-fix-gate-pin-filter-drivers.md:32` (C3, "Deferred: cost now ~ls-files time ... revisit if --start is measured slow"). The fix is a one-line residual in the research doc, or accepting the rubric as the record.

**Evidence:** `docs/working/research-2026-12-03-gate-pin-filter-drivers.md:18,42,44-52`, `docs/reviews/code-review-rubric-2026-12-03-fix-gate-pin-filter-drivers.md:32`

---

## Claims Requiring Attention

### Incorrect
- **Claim 43** (commit 80cadb08 body): "checkouts get the content their own git would" is false for lfs in global config. 270999db's body already corrects it. No action unless Claim 46's qualifier is added.
- **Claim 47b** (commit 270999db Notes): says wt_base's whole-index scan (perf F3) is a residual named in the research doc. It is not; only the rubric's C3 records it. Add a residual line to the research doc (or accept the rubric as the record).

### Stale
- (none)

### Mostly Accurate
- **Claim 5a** (`docs/working/research-2026-12-03-gate-pin-filter-drivers.md:30`): "The writes produce what the owner's own git would" holds only when the selecting attribute is a repository one. The gate's `core.attributesFile=/dev/null` drops a user-level attribute (E6 R2: owner content, gate pointer).
- **Claim 16** (`scripts/build-loop.sh:405-413`): the usage header's "(its timestamps changed)" omits the racily-clean case ("or it was just written"), which fgit's comment and FGIT_NOTE name.
- **Claim 19** (`scripts/build-loop.sh:982-985`): "For a filter in the repository's own config ... each writes the content the owner's own git would". Add "and assigned by the repository's own attributes".
- **Claim 46** (commit 270999db correction): the same attribute-source qualifier; fix it in the comment and the research doc, not the message.

### Unverifiable
- (none). Real git-lfs's behaviour under the gate env (no global config, `GIT_ALLOW_PROTOCOL=none`) was not run. It is named in the Scope fields of Claims 5a, 14 and 19 as not established, not verdicted.

---

## Goal-Alignment Note

**Success criterion (verbatim):** a code-fact-check report saved at the output path below, in the code-fact-check skill's format, first line `Commit: d59141d3`, every claim tagged with a Legibility-target, ending with a Goal-Alignment Note.

**Answered:** All 8 areas in the fact-check brief were checked. Area 1 (state_gate block): "three calls alone" was enumerated across both files, and the ff-rewrites-restore and global-config claims were verified; the repo-config "owner's own git" claim is Mostly accurate. Area 2 (fgit doc): all verified by executed probes, including `-c` splitting, GIT_CONFIG being honoured only by `git config`, exit 128 without required=false, submodule pair pass-through and racily-clean refresh. Area 3 (fgit code): grep and git exit handling, the gitlink/populated test and pair numbering. Area 4 (usage header): one Mostly accurate. Area 5 (call-site wiring and wt_base): verified. Area 6 (research doc reproduction, line numbers, residuals): reproduced 6 of 7 plus the GIT_CONFIG case at main and at 80cadb08. Area 7 (commit messages): one Incorrect already self-corrected, and one new Incorrect (perf F3 not in the research doc). Area 8 (test names and comments): all verified by the bats runs. Pass 1's fixes A1-A4 are present and correct. A2's fix is correct for global config but misses the attribute-source qualifier.

**Out of scope:** code quality and design merit (the critics' job); hostile-author filters (S1); behaviour on git versions other than 2.39.5; real git-lfs network and credential behaviour.

**Escalate:** nothing blocking. The two Incorrect findings are commit-message or doc-record accuracy, and the four Mostly accurate findings are wording qualifiers. None of them changes what the gate does or refutes a mechanism the code relies on.

**Questions/Decisions:** whether to add the attribute-source qualifier (Claims 5a, 19, 46) and a perf-F3 residual line (Claim 47b) before landing, or accept them as recorded here. Both are author-side wording fixes.
