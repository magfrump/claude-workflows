Commit: 0db1227d

# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-12-07-git-exec-state-c2 (branch feat/git-exec-state-c2)
**Scope:** whole branch, `git diff main...HEAD` (merge base e9e38cce), minus docs/reviews/; commit messages of 09aa2e88, 7468d58b, 721552cc. Replicate r1 of the final confirming pass (final3).
**Checked:** 2026-12-08
**Total claims checked:** 34
**Summary:** 30 verified, 2 mostly accurate, 1 stale, 1 incorrect, 0 unverifiable

Hallucination-pattern log (`docs/reviews/hallucination-patterns.md`) read. Its test-count entries were compared against the "217 tests" claims (Claims 6, 9, 15, 32): the count matches (208 `@test`s in `test/cc-isolated-functions.bats` + 9 in `test/cc-host-tool-sources.bats`; E2 ran all 217, all ok). No claim matches a logged pattern. The one Incorrect (Claim 24) is a wrong comparative, not an invented symbol, so the log is not updated.

Execution logs. All are in the scratch dir `/tmp/claude-scratch-c2/2026-12-07-git-exec-state-c2/g1/`, and every run was under `timeout`, in a fresh temp dir:
- E1 `bats-ges.out`: `bats test/scripts/git-exec-state.bats`. cwd: the worktree. Started 2026-12-08T08:57:06Z. Exit 0, 11/11 ok.
- E2 `bats-launcher.out`: `bats test/cc-isolated-functions.bats test/cc-host-tool-sources.bats`. cwd: the worktree. Started 2026-12-08T08:57:44Z. Exit 0, 217/217 ok.
- E3 `bats-gate.out`: `bats -f "GATE_CODE|image-lag|Keep its shape|merge-gate" test/scripts/build-loop-orchestrator.bats`. cwd: the worktree. Started 2026-12-08T08:59:08Z. Exit 0, 4/4 ok.
- E4 `probe1.out` (script `probe1.sh`, temp dir `probe1b.*`). Runs main's (e9e38cce) and HEAD's scan in launcher mode on one repo. The repo has an inside and an outside linked worktree, an embedded repo, local and insteadOf-rewritten remotes, a relative hooksPath and a repeated key. The probe then runs tag mode, the misspelt and empty modes, and bad extra-file arguments. Run at about 08:59Z. Exit 0. Output: `LAUNCHER_IDENTICAL` (64 records each) and `STRIP_EQUAL`.
- E5 `probe2.out` (`probe2.sh`): runs GES_PERL on E4's tag-mode output, plus malformed records. Run at about 09:00Z. Exit 0.
- E6 `probe3.out` (`probe3.sh`): runs `dev-cycle.sh --git-exec-baseline` on answers-file conflicts, a fenced or inline hash, and bad usage. Run at about 09:00Z, finished 2026-12-08T09:00:13Z. Exit 0.
- E7 `probe4.out` (`probe4.sh`): a copy of the tree with the `realday "$o" || o=""` line deleted, then `bats -f 'only an answer starting seen'`. Started 2026-12-08T09:01:02Z. Script exit 0; the bats test fails at line 138 ("baseline written").
- E8 `probe5.out` (`probe5.sh`): runs `scan_std_worktrees` and GES_PERL on an inside and an outside linked worktree. Finished 2026-12-08T09:01:59Z. Exit 0.

---

## Claim 1: "_snap_seen (walked dirs and the URL and rewrite keys, by context: _snap_once) ... _snap_tagon and _snap_tag (tag mode and the current context), _snap_names/_snap_rnames/_snap_ntags ... _snap_urls/_snap_ubases/_snap_utags ... _snap_hit_t/_snap_hit_b/_snap_hit_g, _snap_rwseen (rule keys)"

**Location:** `devcontainer-config/cc-exit-scan.sh:163-171`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers which shared locals `git_exec_snapshot` declares and which keys go into `_snap_seen` and `_snap_rwseen`. It does not establish that no helper reads a local the list leaves out.
**Legibility-target:** for-orchestrator-synthesis

`git_exec_snapshot` declares the listed names: `local _snap_tagon="" _snap_tag=- _snap_q` (`:1001`), `local -A _snap_seen=() _snap_rnames=() _snap_rwseen=()` (`:1005`) and `local -a _snap_hit_t=() _snap_hit_b=() _snap_hit_g=() _snap_utags=() _snap_ntags=()` (`:1007`). URL and hit keys now go through `_snap_once` (`_snap_once "u:$_snap_k"`, `:446`; `_snap_once "t:$_snap_k"`, `:499`). Rule keys stay in `_snap_rwseen` (`_snap_rwseen["r:$_snap_k"]=1`, `:456`).

**Evidence:** `devcontainer-config/cc-exit-scan.sh:163-171`, `:446`, `:456`, `:499`, `:1000-1009`

---

## Claim 2: "Tag mode (git_exec_snapshot's third argument "tags"; the dev-cycle digest's section 7c, scripts/lib/git-exec-state.sh, is its one user, and the launcher never sets it)"

**Location:** `devcontainer-config/cc-exit-scan.sh:180-182`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers every in-repo caller of `git_exec_snapshot`. It does not establish anything about callers outside this repo.
**Legibility-target:** for-orchestrator-synthesis

The launcher's two calls pass two arguments: `git_before="$(git_exec_snapshot "$ws" "$lws" 2>"$snap_err")"` (`cc-isolated.sh:938`) and `after="$(git_exec_snapshot "$ws" "$lws" 2>"$errf")"` (`cc-exit-scan.sh:1341`). The only `tags` caller is `git_exec_snapshot "$ws" "$ws" tags config ...` (`scripts/lib/git-exec-state.sh:63`). The tag-mode bats test (`test/scripts/git-exec-state.bats`, the "tag mode only adds fields" case) also calls it, but that is a test.

**Evidence:** `devcontainer-config/cc-isolated.sh:938`, `devcontainer-config/cc-exit-scan.sh:1341`, `scripts/lib/git-exec-state.sh:63`

---

## Claim 3: "every record ends with one more field, its context: "-", or the private git dir (%q) of the linked worktree ... A C record also gets, before that, its entry's position in its file"

**Location:** `devcontainer-config/cc-exit-scan.sh:183-186`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers record shapes on E4's repo and the code paths that add them. It does not establish a record that bypasses `_snap_add` (none found by grep).
**Legibility-target:** for-orchestrator-synthesis

`_snap_add` appends `"$1"$'\t'"$_snap_tag"` in tag mode (`:197`). C records get `rec+=$'\t'"$n"   # the entry's position (tag mode)` (`:523`). In E4 every record ends in `-` or a `.../.git/worktrees/<n>` path, and C records carry 1..12 in file order (for example `core.sshcommand a 6` and `core.sshcommand b 7`). E5's GES_PERL shape check (`F` 5 fields, `C` 5 with a numeric 4th, `W` 4) accepted every E4 record.

**Evidence:** `devcontainer-config/cc-exit-scan.sh:196-198`, `:517-524`; `probe1.out`, `probe2.out`

---

## Claim 4: "What the main context reached is never walked again in a worktree's (_snap_once); a worktree's context covers the nested walk of its private dir and the embedded-repo pass for a .git naming it, with the remotes they queue"

**Location:** `devcontainer-config/cc-exit-scan.sh:186-189`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `_snap_once`, `_snap_nested`'s worktrees tag and the embedded pass's tag on E4's repo. It does not establish behaviour for a `.git` whose target's parent is named `worktrees` but is not under a common dir (the residual's S1 case).
**Legibility-target:** for-orchestrator-synthesis

`_snap_once` returns 1 when `_snap_seen["-|$1"]` or `_snap_seen["$_snap_tag|$1"]` is set (`:203`), so main's keys block every context. `_snap_nested "$real/worktrees" tag` (`:963`) sets `_snap_tag="$(printf '%q' "$real/${f%%/*}")"` per git dir (`:889`). The embedded pass sets `_snap_tag="$(printf '%q' "$g")"` when `"${_snap_q##*/}" = worktrees` (`:1054`), then calls `_snap_dotgit`, `_snap_host_config` and `_snap_entry_hooks` under it (`:1055-1059`), and resets `_snap_tag=-` after the loop (`:1061`). In E4, worktree `a`'s context holds its `dotgit`, its private dir's `commondir-file`/`hooksdir` records and the remotes queued from `.worktrees/a` (`../../wr.git`, `./up.git`).

**Evidence:** `devcontainer-config/cc-exit-scan.sh:200-205`, `:880-892`, `:963`, `:1046-1062`; `probe1.out`

---

## Claim 5: "every URL, name and rewrite-hit queue carries its entry's context ...; a rewrite rule has none, and a URL it rewrites keeps its own"

**Location:** `devcontainer-config/cc-exit-scan.sh:189-191`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers every push site of the URL, name, hit and rule queues. It does not establish which context `_snap_remote "$t" "$base"` uses for an insteadOf base walked at `:554`, which is the current one.
**Legibility-target:** for-orchestrator-synthesis

The URL queue pushes `_snap_utags+=("$_snap_tag")` (`:447`). The name queue pushes `_snap_ntags+=("$_snap_tag")` at both sites (`:540`, `:832`). Hits push `_snap_hit_g+=("${_snap_utags[ui]}")`, the URL's tag (`:485`). `_snap_walk_hits` then sets `_snap_tag="${_snap_hit_g[h]}"` (`:498`). `_snap_rule` pushes only `_snap_rbases`/`_snap_rpfx` (`:457`). The drain loop restores each name's tag, `_snap_tag="${_snap_ntags[$i]}"` (`:1072`).

**Evidence:** `devcontainer-config/cc-exit-scan.sh:444-458`, `:475-502`, `:537-541`, `:828-834`, `:1067-1090`

---

## Claim 6: "A resource only worktree contexts reach is walked once per context. Off, the records and the walk are as before."

**Location:** `devcontainer-config/cc-exit-scan.sh:191-193`
**Type:** Behavioral / Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers record identity in launcher mode (E4 old vs new, and E2's 217 tests) and the per-context keys. It does not establish the same failure reason in every failure case: the embedded pass now resolves `_snap_dotgit_target` before `_snap_dotgit` (`:1049-1055`), so a `.git` that fails both reads can name the other reason first (the exit status is the same). It does not establish behaviour on the host's git and bash.
**Legibility-target:** for-orchestrator-synthesis

With tag mode off, `_snap_tag` is only ever `-`: it is set at `:1001`, and `:889` and `:1054` are gated on `_snap_tagon`. So `_snap_once` keys reduce to `-|key`, one per resource. E4: `cmp old.out new.out` printed `LAUNCHER_IDENTICAL` (64 records, main's e9e38cce scan against HEAD's). E2: 217/217 ok.

**Evidence:** `devcontainer-config/cc-exit-scan.sh:200-205`, `:1001-1003`, `:1047-1061`; `probe1.out`, `bats-launcher.out`

---

## Claim 7: "git_exec_snapshot <ws> [<logical ws>] [tags [config|attributes <file>]...] ... "tags" turns on tag mode; each kind and file after it is recorded in the main context like the checkout's own ..., when it exists" (and the misspelt-mode refusal, commit 721552cc)

**Location:** `devcontainer-config/cc-exit-scan.sh:988-998`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the third-argument check, `_snap_extra`'s parsing and its main-context call. It does not establish recording of an extra config's relative values against any tree but the main checkout (the research doc names that as a residual).
**Legibility-target:** for-orchestrator-synthesis

`[ "${3:-}" != tags ] || _snap_tagon=1` and `[ "$#" -le 2 ] || [ -n "$_snap_tagon" ] || { _snap_fail 'unknown snapshot mode %s' "$3"; return 1; }` (`:1002-1003`). `_snap_extra "${@:4}"` runs after `_snap_host_config` and before the embedded loop, while `_snap_tag` is still `-` (`:1040`). `_snap_extra` calls `_snap_opt` (records only an existing path) and `_snap_config "$2" "$_snap_ws"` (`:978-979`). E4 results: `tag` → `unknown snapshot mode tag`, rc 1; `""` → rc 1; `tags config` → `an extra file kind without a file`, rc 1; `tags bogus x` → `unknown extra file kind bogus`, rc 1; a missing extra config → no record.

**Evidence:** `devcontainer-config/cc-exit-scan.sh:974-1003`, `:1040`; `probe1.out`

---

## Claim 8: "scripts/lib/git-exec-state.sh sources the exit scan from ../../devcontainer-config/, as in the repo."

**Location:** `devcontainer-config/install.sh:510`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the stage layout and the lib's lookup path. It does not establish that the root-owned modes hold in a built image (that is the research doc's host step).
**Legibility-target:** for-orchestrator-synthesis

`mkdir "$stage/claude-home/devcontainer-config" || exit 1` and `extract_commit "$STAGED_COMMIT" "$stage/claude-home/devcontainer-config" devcontainer-config/cc-exit-scan.sh devcontainer-config/cc-gitdir.sh` (`install.sh:511-512`). `extract_commit` moves each item to its basename in the target dir (`mv "$dir/.extract/$item" "$dir/$(basename "$item")"`, `:295`). The lib resolves `GES_SCAN="$(cd -P -- "$(dirname -- "${BASH_SOURCE[0]}")/../.." ...)/devcontainer-config/cc-exit-scan.sh"` (`git-exec-state.sh:12`). The Dockerfile has `COPY claude-home/ /opt/claude-workflows/` (`Dockerfile:508`). E2 includes the two staging tests that assert the stub contents land there.

**Evidence:** `devcontainer-config/install.sh:268-296`, `:508-513`, `devcontainer-config/Dockerfile:508`, `:525-528`, `scripts/lib/git-exec-state.sh:12`; `bats-launcher.out`

---

## Claim 9: "62 added and 34 removed lines in the scan at 09aa2e88; launcher output unchanged with the flag off (the 217 launcher tests, and the fact-check's run of the old and new scan on one repo), and tag mode only adds fields (a test compares the two modes)"

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:23`
**Type:** Configuration / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the line count at 09aa2e88, the 217 count and pass at HEAD, old-vs-new identity on E4's repo, and the strip comparison. It does not establish identity on the host's git and bash.
**Legibility-target:** for-orchestrator-synthesis

`git diff --numstat e9e38cce 09aa2e88 -- devcontainer-config/cc-exit-scan.sh` → `62	34` (run in the worktree). E2: 217/217 ok. E4: `LAUNCHER_IDENTICAL`, and with the tag and position stripped the tag-mode records equal launcher mode (`STRIP_EQUAL`). The bats test that compares the two modes passes in E1 (test 7).

**Evidence:** `devcontainer-config/cc-exit-scan.sh`; `probe1.out`, `bats-launcher.out`, `bats-ges.out`

---

## Claim 10: "for each worktree context P whose records under P are only `P/commondir` holding `../..`, `P/hooks` missing and other missing hooks dirs, with at most one `.git` naming P, drop that context's records under P or under the `.git`'s working tree; hash; and turn each config file's entries, in order and without the data-only keys, into one `entry-order` record ... A context's records outside P and its working tree stay"

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:27`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers GES_PERL's drop, hashing and entry-order on E4's records. It does not establish the plain-bytes condition on W (a `.git` path with non-plain bytes is kept, which over-reports).
**Legibility-target:** for-orchestrator-synthesis

The drop test sets `$c` for `commondir-file` at `"$p/commondir"` matching `\Afile [0-7]+ \Q$std\E\z` (`git-exec-state.sh:41`), and `$h` for a missing `"$p/hooks"`. Anything else under P sets `$odd` (`:42`). Then `next if $odd || !$c || !$h || @d > 1` (`:43`). E5 results: no record of worktree `a` or of the outside worktree survives. `wr.git`, reached only from `.worktrees/a`, keeps its records (outside P and W). The surviving `entry-order` lines are one per config file (5). `h16("../..\n")` = `340ddcb67a6204f7`, which equals the commondir hash the scan recorded.

**Evidence:** `scripts/lib/git-exec-state.sh:31-57`; `probe2.out`, `probe1.out`

---

## Claim 11: "`ges_baseline` keeps `check_answer` for the entry's validity ... Every answers-file line for the ID that `check_answer` compares (its window, with an Opened: that is no real day blanked as it does) must read the same way"

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:31`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the window and realday rule against `check_answer`'s. It does not establish the outcome word for every non-accepting case (Claim 12).
**Legibility-target:** for-orchestrator-synthesis

`check_answer` passes over a row only when `[[ -n "$opened" && "$d" < "$opened" ]]` and `[[ "$c" < "$opened" ]]` (`dev-cycle-read.sh:1456-1459`), after `realday "$opened" || opened=""` (`:1437`). `ges_seen_files` uses `[[ -n "$2" && "$d" < "$2" && "$c" < "$2" ]] && continue` (`git-exec-state.sh:131`). `ges_baseline` first runs `realday "$o" || o=""` (`:155`). E7: with `:155` deleted, the bats accept-rule test fails at line 138 with `baseline written`; E1 passes it with the line in place.

**Evidence:** `scripts/lib/dev-cycle-read.sh:1407-1473`, `scripts/lib/git-exec-state.sh:123-135`, `:155-156`; `probe4.out`, `bats-ges.out`

---

## Claim 12: "Anything else, `drop`, `[3]`, prose and an ANSWERED entry with no answer line included, prints `declined: ...; revert or explain the change`, a word of its own"

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:31`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the outcome word for non-accepting answers. It does not establish any safety gap: no baseline is written in either case.
**Legibility-target:** for-author

The listed cases do print `declined:` (E1 test 6). "Anything else" does not hold for one case: an answers-file *option* that conflicts with the entry's answer makes `check_answer` return a skip, which `ges_baseline` turns into `refuse baseline:` before its own accept test runs (`*) out="${out#"skip $1: "}"; ges_refuse ...`, `git-exec-state.sh:146`). E6 results:
- Entry `seen` + answers file `Q-001: [2]` → `refuse baseline: its entry in docs/working/questions.md reads unrecognized but docs/human-author/answers-a.txt:1 reads drop`.
- Entry `[1]` + `[2]` → `refuse baseline: ... reads keep but ... reads drop`.

Neither writes a baseline. A precise version: "...prints `declined:`, except an answers-file option that conflicts with the entry, which `check_answer` refuses (`refuse baseline:`)".

**Evidence:** `scripts/lib/git-exec-state.sh:142-147`, `scripts/lib/dev-cycle-read.sh:1470`; `probe3.out`

---

## Claim 13: "The unit entered the loop at 400 code lines (dispatch 1, a0585514) ... 536 against main at 09aa2e88, 585 after review pass 1's fixes, 595 after the final pass's ... the upper part alone was about 430 at 09aa2e88 and is about 450 now"

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:35`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the counts as added+removed lines outside `docs/`, and the upper part as that minus the scan and its tag-mode test. It does not establish that pr-prep step 1a's command excludes exactly `docs/`.
**Legibility-target:** for-orchestrator-synthesis

`git diff --numstat e9e38cce <c> -- . ':!docs'`, summing added+removed, gives:
- a0585514: 400
- 09aa2e88: 536
- 7468d58b: 585
- 721552cc and HEAD: 595

Without the scan, the totals are 440 (09aa2e88) and 463 (HEAD). The tag-mode `@test` is 9 lines at 09aa2e88 and 11 at HEAD, so the upper part is 431 and 452: "about 430" and "about 450".

**Evidence:** `test/scripts/git-exec-state.bats:142-152`; numstat runs in the worktree (paraphrased — no quote available because the counts are command output, recorded in this report's prose)

---

## Claim 14: "the lib passes `~/.gitconfig`, the XDG config and attributes to `git_exec_snapshot` as extra files after `tags`, which records them in the main context ... A death in the scan still reads as NOT checked through `ges_run` (tested with a renamed declaration). Every temp dir lands under `ges_run`'s, so a death leaves none."

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:76`
**Type:** Behavioral / Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the extra-file arguments, the death path and the temp-dir placement. It does not establish the historical "about 35 of the scan's private locals" count for the removed `ges_global` (not checked).
**Legibility-target:** for-orchestrator-synthesis

The extra-file call is at `git-exec-state.sh:63-64`. `ges_run` runs `( export TMPDIR="$d"; "$1" "$2" "$d" ) || rc=$?; rm -rf -- "$d"` and prints `the check stopped before it finished (exit $rc)` on non-zero (`:169-170`). E1 test 9 renames `local _snap_bytes=0` and asserts `NOT checked** — the check stopped before it finished`. In E1 test 2, edits to `$HOME/.gitconfig`, `$HOME/g.inc`, `$HOME/ga` and the XDG attributes all show as changes.

**Evidence:** `scripts/lib/git-exec-state.sh:59-68`, `:167-170`, `test/scripts/git-exec-state.bats:196-199`; `bats-ges.out`

---

## Claim 15: Pre-mortem (tag mode) items 1, 3, 6, 7: "with it off `_snap_tag` stays `-` ... Tested: the 217 launcher and host-tool tests pass unchanged, and tag-mode records with the two fields stripped equal launcher-mode records"; "main wins in `_snap_once` ..."; "the lib no longer reads the scan's private names"; "a reshaped `OPTION_AWK` empties `GES_SEEN_AWK` and the mode refuses ("the answer reader could not be built")"

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:97-103`
**Type:** Behavioral / Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the four items as they read against the code and E1, E2 and E4. It does not establish that every reshape of `OPTION_AWK` empties the reader: one that keeps `function option(` and the prefix relation passes the guard.
**Legibility-target:** for-orchestrator-synthesis

Items 1 and 3: see Claims 4-6 (E2 217/217, E4 `STRIP_EQUAL`). Item 6: `grep -n '_snap' scripts/lib/git-exec-state.sh scripts/dev-cycle.sh` finds no `_snap_` name outside comments and the `git_exec_snapshot` call. Item 7: the guard `[[ "$ANSWER_AWK" == "$OPTION_AWK"?* && "$GES_SEEN_OPT" == *"function option0("* ]] || GES_SEEN_AWK=""` (`git-exec-state.sh:122`) leads to `ges_refuse "the answer reader could not be built from ANSWER_AWK"` (`:142`). The doc quotes a prefix of that text.

**Evidence:** `scripts/lib/git-exec-state.sh:117-122`, `:142`; `probe1.out`, `bats-launcher.out`

---

## Claim 16: Residuals: "An embedded repo's hooks under a relative `core.hooksPath` (or a relative `core.attributesFile`) in the container's global config are not recorded: the digest's hardened git reads no global file in each embedded repo, and the extra files resolve relative values against the main checkout only; setting such a value is itself a recorded change"; "a `.git` file in the checkout naming an outside linked worktree's private dir is dropped as that worktree's, and config values are compared with line breaks and tabs folded to `?`"

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:117`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the three new residual items against the code. It does not establish what an honest loop would do (the doc's S1 framing).
**Legibility-target:** for-orchestrator-synthesis

The code matches all three items:
- **Hardened git reads no global file.** `git_harden` exports `GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1` (`dev-cycle-read.sh:370`). That is the environment `_snap_host_config`'s plain `git config --list` runs in for each embedded repo (`cc-exit-scan.sh:639`).
- **Extra files resolve against the main checkout only.** `_snap_extra` passes `"$_snap_ws"` as the base (`:979`), and `_snap_config` resolves a relative `core.hookspath` against that base (`:528`).
- **Setting such a value is a recorded change.** Every entry of an extra config becomes a C record in the main context (`:522-524`).
- **An outside worktree is dropped.** For a single `.git` naming an outside worktree's P, `@d == 1`, so W is that `.git`'s dir and is dropped (`git-exec-state.sh:43-44`).
- **Values are folded.** `t="${val//$'\n'/?}"` and `${t//$'\t'/?}` (`cc-exit-scan.sh:521-522`).

**Evidence:** `devcontainer-config/cc-exit-scan.sh:521-528`, `:633-677`, `:974-986`, `scripts/lib/dev-cycle-read.sh:362-370`, `scripts/lib/git-exec-state.sh:38-44`

---

## Claim 17: Residuals: "`GES_PERL`'s layout test and `scan_std_worktrees`' differ (the scan tags any dir under a `worktrees/` dir); nothing pins them together"; cost "at most N+1 walks for N worktrees, and its bytes count N+1 times against the scan's 1 GiB hash cap, which fails closed"

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:117`
**Type:** Architectural / Performance
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers that the two tests differ (E8) and the cap constant. It does not establish the direction of the difference (see Claim 24).
**Legibility-target:** for-orchestrator-synthesis

E8: an outside linked worktree is declined by `scan_std_worktrees` (rc 1) and dropped by GES_PERL (0 records kept), so the tests differ. The cap is `GIT_EXIT_SCAN_MAX_TOTAL_BYTES=$((1024 * 1024 * 1024))` (`cc-exit-scan.sh:235`). `_snap_once` keys per context, so N worktree contexts plus main walk a resource at most N+1 times.

**Evidence:** `devcontainer-config/cc-exit-scan.sh:200-205`, `:234-256`, `:1208-1330`; `probe5.out`

---

## Claim 18: "anything under scripts/lib/ or skills/dev-cycle/, and devcontainer-config/cc-exit-scan.sh and cc-gitdir.sh"

**Location:** `scripts/build-loop.sh:556-557`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the header against `GATE_CODE`. It does not establish `--approved`'s runtime heading check (its own tests).
**Legibility-target:** for-orchestrator-synthesis

The header matches `GATE_CODE='^scripts/(build-loop|d6|dev-cycle|questions)\.sh$|^scripts/lib/|^skills/dev-cycle/|^devcontainer-config/cc-(exit-scan|gitdir)\.sh$'` (`dev-cycle-read.sh:1064`).

**Evidence:** `scripts/build-loop.sh:550-560`, `scripts/lib/dev-cycle-read.sh:1064`

---

## Claim 19: "--git-exec-baseline ... once Q-NNN is ANSWERED seen, [1] or keep on the default branch with the current hash. One line, exit 0: "baseline written: HASH", "changed again: ...", "declined: ..." or "refuse baseline: WHY"." and "1 bad usage (for --git-exec-baseline, an argument that is not one Q-NNN)"

**Location:** `scripts/dev-cycle.sh:91-92`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the outcome lines and exit codes seen in E1 and E6. It does not establish the exit status of earlier failures listed elsewhere in the header (not a git repo, no perl).
**Legibility-target:** for-orchestrator-synthesis

The usage check is `[[ $# -eq 2 && "${2:-}" =~ ^Q-[0-9]+$ ]] || { echo "$1 needs one Q-NNN" >&2; exit 1; }` (`:146`). The run is `ges_run ges_baseline "${CHECK_ARGS[0]}"; exit` (`:238`), and `ges_run` always returns 0 (`git-exec-state.sh:169-170`). E6 results: `--git-exec-baseline Q-001 x` → rc 1, and no argument → rc 1. Each other run printed one line with rc 0 (`refuse baseline: ...`, `baseline written: ...`).

**Evidence:** `scripts/dev-cycle.sh:91-92`, `:111`, `:145-146`, `:233-239`; `probe3.out`, `bats-ges.out`

---

## Claim 20: "devcontainer-config/cc-exit-scan.sh and cc-gitdir.sh because the digest's section 7c sources them (lib/git-exec-state.sh) ... build-loop.sh's header repeats it" (with the pinned copies in SKILL.md and the tests)

**Location:** `scripts/lib/dev-cycle-read.sh:1059-1064`
**Type:** Architectural / Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `GATE_CODE`, its two SKILL.md copies (step 0.1 PATHS and the merge-entry slug rule) and the pinning tests. It does not establish the floor's runtime behaviour on a real merge.
**Legibility-target:** for-orchestrator-synthesis

`ges_load` sources `"$GES_SCAN"`, which sources `cc-gitdir.sh` (`git-exec-state.sh:13-20`). E3 runs the step-0.1 PATHS test and the slug-rule test: both ok.

**Evidence:** `scripts/lib/dev-cycle-read.sh:1059-1064`, `skills/dev-cycle/SKILL.md:301`, `:918`; `bats-gate.out`

---

## Claim 21: "lib/git-exec-state.sh's GES_SEEN_OPT builds on its text (renaming "function option(") to read "seen" as keep too."

**Location:** `scripts/lib/dev-cycle-read.sh:1166-1167`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the text transformation. It does not establish anything beyond Claim 26.
**Legibility-target:** for-orchestrator-synthesis

`GES_SEEN_OPT='function option(span,   s) { ... if (tolower(substr(s, 1, 4)) == "seen") s = "keep" substr(s, 5); return option0(s) }'"${OPTION_AWK/function option(/function option0(}"` (`git-exec-state.sh:120-121`).

**Evidence:** `scripts/lib/git-exec-state.sh:117-122`

---

## Claim 22: "Caller: dev-cycle.sh after git_harden; uses check_answer, OPTION_AWK, ANSWER_AWK, answers_index, main_entry, FENCE_AWK, rawfile and MAIN_SHA (dev-cycle-read.sh)."

**Location:** `scripts/lib/git-exec-state.sh:8-9`
**Type:** Staleness / Architectural
**Verdict:** Stale
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the dependency list against the lib's body. It does not establish anything about the order of sourcing.
**Legibility-target:** for-author

Since 721552cc the lib also calls `realday` from `dev-cycle-read.sh`: `realday "$o" || o=""  # check_answer's date rule` (`git-exec-state.sh:155`). `git log -S'realday "$o"'` names 721552cc. The lib also reads `ANS_ROWS` (`:129`), which `answers_index` sets, so that one is arguably implied. The list should add `realday`.

**Evidence:** `scripts/lib/git-exec-state.sh:8-9`, `:129`, `:155`, `scripts/lib/dev-cycle-read.sh:251`

---

## Claim 23: "A worktree context P (its private git dir, plain bytes) is in git's layout when, under P, it reached only P/commondir holding "../..", P/hooks missing and other missing hooks dirs, and at most one .git file (W/.git) names it: then its records under P or W go ... Each config file's entries, in their order, data-only keys left out, become an entry-order record. Values, URL-like key parts, W paths, link targets, any /-segment with an @ and missing remote paths become #hash."

**Location:** `scripts/lib/git-exec-state.sh:24-26, 28-29`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the GES_PERL body (`:31-57`) and E5. It does not establish that W must be plain bytes (it must, `:44`; otherwise the records are kept).
**Legibility-target:** for-orchestrator-synthesis

The code does each part of the comment:
- **Layout test and drop.** The test is at `:38-43` and the drop at `:46`.
- **Entry order.** `$seq{"$t\t$x"}{$n} = $f->[2] unless $f->[2] =~ /\A(?:$data) /` (`:47`), joined in numeric order into `F\tentry-order\t$cf\t#hash` (`:56`).
- **Key parts.** `nm($u)` hashes a non-plain subsection (`:49`).
- **W paths.** `$f->[2] = hn($f->[2])` for W (`:51`).
- **Link targets.** These are hashed at `:52`.
- **Missing remotes.** A missing remote's path is hashed at `:54`.
- **@ segments.** `s{[^/\t]*\@[^/\t]*}{hn($&)}ge` on every output line (`:57`).

E5 results: no worktree-a or outside records survive, the output records have the untagged shapes (C 3 fields, F 4, W 3), every C value is a `#hash`, and a malformed record dies with `an unknown record` (rc 2). E1 test 4 (SECRET strings) passes.

**Evidence:** `scripts/lib/git-exec-state.sh:24-57`; `probe2.out`, `bats-ges.out`

---

## Claim 24: "The scan's scan_std_worktrees has its own, looser layout test (the exit warning's); the two are not shared."

**Location:** `scripts/lib/git-exec-state.sh:27`
**Type:** Architectural / Behavioral
**Verdict:** Incorrect
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers the "looser" comparative. That `scan_std_worktrees` has its own unshared test is true. It does not establish a full axis-by-axis comparison of the two tests.
**Legibility-target:** for-author

`scan_std_worktrees` is the stricter test on most axes, not the looser one:
- It requires the `.git` file to hold exactly `"gitdir: P\n"`: `re="^file [0-7]+ $h\$"` plus `_snap_file_is "$wt/.git" "$h"` (`cc-exit-scan.sh:1305-1309`).
- It requires a back-pointer `P/gitdir` naming a working tree inside the checkout: `case "$line" in "$wsp"/?*/.git) ... *) return 1` (`:1291-1295`).
- It requires no symlink anywhere in P: `find -P "$p" -type l` (`:1284`).

GES_PERL checks none of these. It accepts zero or one `dotgit` record of any content (`next if ... @d > 1`, `git-exec-state.sh:43`), and so drops a worktree outside the checkout. E8: adding an outside linked worktree → `scan_std_worktrees` rc 1 (a finding), while GES_PERL keeps 0 of its records. `scan_std_worktrees` is looser only in accepting any checkout path (GES_PERL requires P to be plain bytes, `:38`). A reader told GES_PERL's test is the stricter one may rely on it where it is not. Precise version: "has its own layout test, stricter on the `.git` file's content, the back-pointer and links, looser only on path bytes".

**Evidence:** `devcontainer-config/cc-exit-scan.sh:1186-1330`, `scripts/lib/git-exec-state.sh:27`, `:38-44`; `probe5.out`

---

## Claim 25: "This container's own global config and attributes, which a loop can write (hardened git reads none of them)."

**Location:** `scripts/lib/git-exec-state.sh:62`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the three paths passed and that they are recorded. It does not establish recording of a global config named by `GIT_CONFIG_GLOBAL` at some other path.
**Legibility-target:** for-orchestrator-synthesis

The call passes `config "$HOME/.gitconfig" config "${XDG_CONFIG_HOME:-$HOME/.config}/git/config" attributes "${XDG_CONFIG_HOME:-$HOME/.config}/git/attributes"` (`:63-64`). Hardened git exports `GIT_CONFIG_GLOBAL=/dev/null` (`dev-cycle-read.sh:370`). In E1 test 2, the `core.pager`, `alias.z`, `$HOME/ga` and `.config/git/attributes` cases are all changes.

**Evidence:** `scripts/lib/git-exec-state.sh:59-68`, `scripts/lib/dev-cycle-read.sh:370`; `bats-ges.out`

---

## Claim 26: "an answer starting "seen" (the fyi answer) reads as keep, by the option rule's word test (so [1], 1 and keep do too); GES_SEEN_AWK is ANSWER_AWK on it. Empty when either is not in the shape this builds on."

**Location:** `scripts/lib/git-exec-state.sh:117-118`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the word mapping and the guard. It does not establish a reshape that keeps both shapes but changes meaning.
**Legibility-target:** for-orchestrator-synthesis

The mapping is `if (tolower(substr(s, 1, 4)) == "seen") s = "keep" substr(s, 5); return option0(s)` (`:120`), so `seenx` → `keepx` → `unrecognized` by OPTION_AWK's word test (`dev-cycle-read.sh:1175-1179`). `GES_SEEN_AWK="$GES_SEEN_OPT${ANSWER_AWK#"$OPTION_AWK"}"` (`:121`), and the guard is at `:122`. E1 test 6: `seenx`, `[2]`, `drop`, `[3]` and prose decline; `[1]`, `Seen, thanks` and `keep` accept.

**Evidence:** `scripts/lib/git-exec-state.sh:117-122`, `scripts/lib/dev-cycle-read.sh:1169-1183`; `bats-ges.out`

---

## Claim 27: "ges_seen_files ID OPENED: 0 when every answers-file line for ID (answers_index's rows, those check_answer compares: a file changed on or after OPENED, or any when OPENED is empty; the caller blanks an OPENED realday rejects, as check_answer does) also reads seen, [1] or keep; else 1."

**Location:** `scripts/lib/git-exec-state.sh:123-125`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the window and the per-line reading. It does not establish HINT handling: a bare `Q-NNN:` line reads its own empty text as `unrecognized` and so declines, which is stricter than `check_answer`.
**Legibility-target:** for-orchestrator-synthesis

See Claim 11 for the window. Each line is read as `option(substr(s, length(id) + 2))` under `GES_SEEN_OPT`, and anything but `keep` returns 1 (`:132-133`). E7 shows that the caller's blanking matters. E1 shows that a prose objection in an answers file declines and a `seen` line accepts.

**Evidence:** `scripts/lib/git-exec-state.sh:123-135`, `:155-156`; `probe4.out`, `bats-ges.out`

---

## Claim 28: "One line, exit 0: written, changed again, declined (another answer), or refuse (a fault or an entry not ready)."

**Location:** `scripts/lib/git-exec-state.sh:139`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers which outcome word each non-accepting answer gets. It does not establish any baseline write in the mis-labelled case (there is none).
**Legibility-target:** for-author

"Another answer" can also reach `refuse`. When the entry and an answers-file line disagree as options, `check_answer` skips, and `ges_baseline` prints `refuse baseline: its entry in ... reads keep but ... reads drop` (E6 case B; `git-exec-state.sh:146`). This is an answer the owner gave, not a fault and not an entry that is unready. Tighten to "refuse (a fault, an entry not ready, or answers that conflict as options)". Same root as Claim 12.

**Evidence:** `scripts/lib/git-exec-state.sh:136-147`; `probe3.out`

---

## Claim 29: "a failed read, or a death in the scan, is "NOT checked — WHY" (H2)" / "both return 0, so non-zero is a death (set -u): NOT checked."

**Location:** `scripts/lib/git-exec-state.sh:7`, `:167`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the read-failure and set -u death paths exercised in E1 test 9. It does not establish a hang (the scan has no time limit; the research doc names this).
**Legibility-target:** for-orchestrator-synthesis

Every exit path of `ges_section` and `ges_baseline` is `return 0` or a bare `return` after an `echo` (`:83-106`, `:141-165`). `ges_run` prints `$w the check stopped before it finished (exit $rc)` on non-zero (`:170`). E1 test 9 passes four cases: an unparseable global include, `chmod 000 .git/hooks`, an unsearchable worktree dir, and a renamed `_snap_bytes` declaration.

**Evidence:** `scripts/lib/git-exec-state.sh:59-68`, `:80-106`, `:167-170`; `bats-ges.out`

---

## Claim 30: "file one `you: fyi` entry quoting the records, with the hash line on its own line outside any fence (the baseline mode reads no fenced line)"

**Location:** `skills/dev-cycle/SKILL.md:446-448`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the parenthetical (fenced lines are not read). "On its own line" is a filing rule, not a reader requirement: E6 case D shows that an inline hash inside prose is read too.
**Legibility-target:** for-orchestrator-synthesis

`GES_ENTRY_AWK` has `fence($0) { next }` (`git-exec-state.sh:112`), and `FENCE_AWK`'s `fence()` returns 1 for fenced content (`dev-cycle-read.sh:304-313`). E6 results: case C (hash inside a code fence) → `refuse baseline: Q-001 carries no "Git exec state hash:" line`; case D (an inline backticked hash in prose) → `baseline written`.

**Evidence:** `scripts/lib/git-exec-state.sh:108-115`, `scripts/lib/dev-cycle-read.sh:288-319`; `probe3.out`

---

## Claim 31: "the installer runs only after all eleven checks counted (the `cd`, the tip, PATHS' eight and the installer)" and "`case "$n" in 11) ...`"

**Location:** `skills/dev-cycle/SKILL.md:321-327`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the count against the PATHS line. It does not establish the paste's behaviour on a host.
**Legibility-target:** for-orchestrator-synthesis

PATHS has eight entries (`skills/dev-cycle/SKILL.md:301`: four scripts, `scripts/lib/`, `skills/dev-cycle/`, and the two devcontainer files). 1 (`cd`) + 1 (tip) + 8 + 1 (installer) = 11, and the paste reads `case "$n" in 11)`.

**Evidence:** `skills/dev-cycle/SKILL.md:301`, `:321`, `:326-327`

---

## Claim 32: Commit 09aa2e88 message: "Off, the launcher's records and walk are unchanged (all 217 launcher tests pass; a new test compares the two modes) ... GES_PERL drops a worktree context's records ... adds one entry-order record per config file (closes A13) ... --git-exec-baseline accepts only an answer starting seen, [1] or keep; anything else prints "declined: ..." ... Size: 536 code lines against main"

**Location:** `09aa2e88` (commit message)
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers the size at 09aa2e88 and the behaviours as they stand at HEAD. It does not establish the 217 pass at 09aa2e88 itself (re-run at HEAD only). The "anything else prints declined" wording carries Claim 12's exception; at 09aa2e88, before answers files were checked, that exception did not yet apply in the same way.
**Legibility-target:** for-orchestrator-synthesis

The size is 536 by numstat (Claim 13). Tag-mode identity is E4, E2 and E1 test 7. GES_PERL drop and entry order are E5 and E1 test 5.

**Evidence:** `devcontainer-config/cc-exit-scan.sh`, `scripts/lib/git-exec-state.sh:24-57`; `probe1.out`, `probe2.out`, `bats-launcher.out`

---

## Claim 33: Commit 7468d58b message: "Tag mode now needs exactly "tags"", "The context resets after the embedded pass", "GES_SEEN_OPT builds on OPTION_AWK's text with a load-time guard", "An entry-order change prints a one-line legend", "a link planted in a worktree's private dir is tested", "Size: 585"

**Location:** `7468d58b` (commit message)
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers each bullet against the diff of 7468d58b. It does not establish the review-finding numbering it cites.
**Legibility-target:** for-orchestrator-synthesis

The diff changes `local _snap_tagon="${3:+1}"` (any non-empty third argument) to `local _snap_tagon=""` plus `[ "${3:-}" != tags ] || _snap_tagon=1`, and adds `_snap_tag=-` after the loop. The legend is `(entry-order: a config file's entries changed order or count, ...)` (`git-exec-state.sh:102`). The link case is `'worktrees/in/lnk|ln -s x .git/worktrees/in/lnk'` (bats `:79`). The size is 585 (Claim 13). At 7468d58b, a non-`tags` third argument still fell through to launcher mode. 721552cc made it a refusal.

**Evidence:** `git show 7468d58b -- devcontainer-config/cc-exit-scan.sh`, `scripts/lib/git-exec-state.sh:102`, `test/scripts/git-exec-state.bats:79`

---

## Claim 34: Commit 721552cc message: "ges_baseline blanks an Opened: that realday rejects ... Tested; the case fails without the line." / "git_exec_snapshot refuses a third argument other than "tags" (api 3). Tested." / "Scan header: which queues carry a context" / "Size: 595"

**Location:** `721552cc` (commit message)
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the realday mutation (E7), the mode refusal (E4 and E1 test 7), the header and the size. It does not establish the "security 2 precondition is a recorded change" note beyond Claim 16.
**Legibility-target:** for-orchestrator-synthesis

E7: with `realday "$o" || o=""` removed, the accept-rule test fails at line 138 (`baseline written: 6a96...`), so "fails without the line" holds. E4: `unknown snapshot mode tag`, rc 1. The size is 595 (Claim 13).

**Evidence:** `scripts/lib/git-exec-state.sh:155`, `devcontainer-config/cc-exit-scan.sh:1003`; `probe4.out`, `probe1.out`

---

## Claims Requiring Attention

### Incorrect
- **Claim 24** (`scripts/lib/git-exec-state.sh:27`): calls `scan_std_worktrees`' layout test "looser", but it is stricter on the `.git` content, the back-pointer, symlinks and outside worktrees (E8: it declines an outside worktree that GES_PERL drops). It is looser only on path bytes. Fix the comparative.

### Stale
- **Claim 22** (`scripts/lib/git-exec-state.sh:8-9`): the "uses ..." list omits `realday`, which the lib has called since 721552cc (`:155`).

### Mostly Accurate
- **Claim 12** (`docs/working/research-2026-12-07-git-exec-state-c2.md:31`): "Anything else ... prints declined": an answers-file option that conflicts with the entry prints `refuse baseline:` (via `check_answer`'s skip), not `declined:`.
- **Claim 28** (`scripts/lib/git-exec-state.sh:139`): "refuse (a fault or an entry not ready)" leaves out conflicting option answers, which also refuse.

### Unverifiable
- none

## Goal-Alignment Note
- Success criterion (restated verbatim): a code-fact-check report saved to /workspace/.worktrees/wt-2026-12-07-git-exec-state-c2/docs/reviews/code-fact-check-report-2026-12-08-git-exec-state-c2-final3-r1.md, structured per the code-fact-check skill, with `Commit: 0db1227d` at the top.
- Answered: yes. All six focus areas were checked, and most claims were executed in temp repos (E1-E8).
- Out of scope: the "about 35 private locals" history of the removed `ges_global`; the host-side checks (`cc-isolated` launch, image modes), which need the host.
- Escalate: Claim 24 (a wrong comparative in a comment beside the drop rule) and Claims 12/28 (the declined/refuse split). Both are doc fixes; no code defect was found.
- Decisions I made: I counted "code lines" as added+removed outside `docs/`, which reproduces every stated size. I read "upper part" as everything but the scan and its tag-mode test, matching the doc's unit A/B split.
