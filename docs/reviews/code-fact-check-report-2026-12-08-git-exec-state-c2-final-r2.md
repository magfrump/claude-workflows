Commit: 014fab74

# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-12-07-git-exec-state-c2 (claude-workflows)
**Scope:** branch feat/git-exec-state-c2, `git diff main...HEAD` (merge base e9e38cce, HEAD 014fab74), minus docs/reviews/; plus commit messages of 09aa2e88 and 7468d58b
**Checked:** 2026-12-08
**Total claims checked:** 46
**Summary:** 35 verified, 8 mostly accurate, 0 stale, 3 incorrect, 0 unverifiable

Hallucination-pattern log read (`docs/reviews/hallucination-patterns.md`, 7 entries). No claim below matches a logged pattern; the closest family (counts quoted in docs, e.g. "All 85 tests") was checked for "217 tests", "585 lines", "about 430" and "about 35".

Execution provenance (all runs in this sandbox; outputs captured under `/tmp/claude-scratch-c2/2026-12-07-git-exec-state-c2/f2/`; every probe ran in a fresh `mktemp -d` dir under that scratch dir, under `timeout`; all finished, none left running):

- E1 `timeout 900 bats test/scripts/git-exec-state.bats` · cwd worktree root · exit 0 · 2026-12-08T08:36:16Z · `ges-bats.log` (11/11 ok)
- E2 `timeout 900 bats test/cc-isolated-functions.bats test/cc-host-tool-sources.bats` · cwd worktree root · exit 0 · 2026-12-08T08:36:16Z · `launcher-bats.log` (217/217 ok)
- E3 `timeout 1200 bats test/scripts/build-loop-orchestrator.bats` · cwd worktree root · exit 0 · ~2026-12-08T08:39Z · `blo-bats.log` (63/63 ok, incl. ok 30 and ok 39, the GATE_CODE copy tests)
- E4 `timeout 300 bash probe-opened.sh <scratch>` · cwd scratch · exit 0 · 2026-12-08T08:38:02Z · `probe-opened.log` (script `probe-opened.sh`)
- E5 `timeout 300 bash probe-launcher.sh <scratch>` · cwd scratch · exit 0 · 2026-12-08T08:38:37Z · `probe-launcher.log` (old scan from e9e38cce vs HEAD scan, launcher mode)
- E6 `timeout 300 bash probe-tags.sh <scratch>` · cwd scratch · exit 0 · 2026-12-08T08:38:47Z · `probe-tags.log` (tag-mode contexts, GES_PERL output)
- E7 reshaped-OPTION_AWK guard probe (`bash -c` sourcing dev-cycle-read.sh, renaming `function option(` to `function option (`, sourcing the lib, calling `ges_baseline`) · cwd `p4.nOgoY7` · exit 0 · ~2026-12-08T08:39Z · `p4.nOgoY7/out`
- E8 `git diff --numstat e9e38cce <c> -- . ':!docs'` for a0585514, 09aa2e88, 7468d58b, 014fab74, and `-- devcontainer-config/cc-exit-scan.sh` · cwd worktree root · exit 0 · ~2026-12-08T08:37Z · output quoted inline in claims 15 and 16 (the numbers are the whole output)

---

## Claim 1: "_snap_seen (walked dirs and the URL and rewrite keys, by context: _snap_once), ... _snap_tagon and _snap_tag ..., _snap_names/_snap_rnames/_snap_ntags ..., _snap_urls/_snap_ubases/_snap_utags, ... _snap_hit_t/_snap_hit_b/_snap_hit_g, _snap_rwseen (rule keys)"

**Location:** `devcontainer-config/cc-exit-scan.sh:163-171`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers that each listed shared local is declared in `git_exec_snapshot` and used for the stated purpose; does not establish that no other helper reads an unlisted local.

The locals are declared at `devcontainer-config/cc-exit-scan.sh:1000-1005`: `local _snap_tagon="" _snap_tag=- _snap_q` and `local -a _snap_hit_t=() _snap_hit_b=() _snap_hit_g=() _snap_utags=() _snap_ntags=()`. `_snap_seen` now holds `u:` and `t:` keys through `_snap_once` (`:445` `_snap_once "u:$_snap_k"`, `:498` `_snap_once "t:$_snap_k"`), and `_snap_rwseen` is left with rule keys only (`:454-455` `_snap_rwseen["r:$_snap_k"]`; no other `_snap_rwseen` use — paraphrased — no quote available because the claim covers absence of other uses, from `rg -n _snap_rwseen`).

**Evidence:** `devcontainer-config/cc-exit-scan.sh:445`, `:454-455`, `:498`, `:1000-1005`

---

## Claim 2: "Tag mode (git_exec_snapshot's third argument "tags"; the dev-cycle digest's section 7c, scripts/lib/git-exec-state.sh, is its one user, and the launcher never sets it)"

**Location:** `devcontainer-config/cc-exit-scan.sh:180-182`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers every non-test, non-doc call of `git_exec_snapshot` in the repo; does not cover callers outside this repo.

`[ "${3:-}" != tags ] || _snap_tagon=1` (`devcontainer-config/cc-exit-scan.sh:1001`). The three callers: `cc-isolated.sh:938` `git_before="$(git_exec_snapshot "$ws" "$lws" 2>"$snap_err")"`, `cc-exit-scan.sh:1339` `after="$(git_exec_snapshot "$ws" "$lws" 2>"$errf")"` (two arguments each), and `scripts/lib/git-exec-state.sh:62` `git_exec_snapshot "$ws" "$ws" tags config ...`.

**Evidence:** `devcontainer-config/cc-exit-scan.sh:1001`, `:1339`, `devcontainer-config/cc-isolated.sh:938`, `scripts/lib/git-exec-state.sh:62`

---

## Claim 3: "every record ends with one more field, its context: "-", or the private git dir (%q) of the linked worktree (a dir directly under a worktrees/ dir) whose walk reached it. A C record also gets, before that, its entry's position in its file"

**Location:** `devcontainer-config/cc-exit-scan.sh:183-186`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers F, C and W records built through `_snap_add` and `_snap_config` in a repo with one inside and one outside linked worktree; does not establish tag values for worktree private dirs with deeper nesting (a git dir below `worktrees/<n>/...`).

`_snap_add` appends `$'\t'"$_snap_tag"` in tag mode (`:195-197`); `_snap_config` adds `rec+=$'\t'"$n"` before `_snap_add` (`:522-523`). Every record write goes through `_snap_add` (the four direct `_snap+=` lines in `git_exec_snapshot` were converted, `:1021-1031`). E6 shows records tagged `-` (27), `.../r/.git/worktrees/in` (9) and `.../r/.git/worktrees/lw` (2), and C records such as `C	T/home/.gitconfig	alias.q !true	2	-`.

**Evidence:** `devcontainer-config/cc-exit-scan.sh:195-197`, `:522-523`, `:1021-1031`; `probe-tags.log`

---

## Claim 4: "What the main context reached is never walked again in a worktree's (_snap_once)"

**Location:** `devcontainer-config/cc-exit-scan.sh:186-187`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the keys guarded by `_snap_once` (h:, c:, g:, n:, u:, t:); does not cover F records written without a `_snap_once` guard (for example `_snap_file remote`/`dotgit` inside `_snap_remote`), which are re-recorded in every context that reaches them.

```bash
# devcontainer-config/cc-exit-scan.sh:201-204
_snap_once() {
  [ -z "${_snap_seen["-|$1"]:-}" ] && [ -z "${_snap_seen["$_snap_tag|$1"]:-}" ] || return 1
  _snap_seen["$_snap_tag|$1"]=1
}
```

**Evidence:** `devcontainer-config/cc-exit-scan.sh:201-204`, `:363`, `:445`, `:498`, `:510`, `:883`, `:900`

---

## Claim 5: "a worktree's context covers the nested walk of its private dir and the embedded-repo pass for a .git naming it, with the remotes they queue"

**Location:** `devcontainer-config/cc-exit-scan.sh:187-189`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers `_snap_nested "$real/worktrees" tag`, the embedded loop's tag assignment, and name/URL queues; does not cover rule (insteadOf) queue context (Claim 6).

`_snap_nested` sets `_snap_tag="$(printf '%q' "$real/${f%%/*}")"` for a `worktrees/` dir in tag mode (`:888`), called from `_snap_gitdir` as `_snap_nested "$real/worktrees" tag` (`:962`). The embedded loop sets the tag when the `.git` target's parent is named `worktrees` (`:1051-1052`) before `_snap_dotgit`, `_snap_host_config` and `_snap_entry_hooks` (`:1053-1057`). E6: `F	dotgit	T/r/.worktrees/in/.git ...	T/r/.git/worktrees/in` and `W	remote	./up.git	T/r/.git/worktrees/in` (a remote resolved from the worktree and queued in its context).

**Evidence:** `devcontainer-config/cc-exit-scan.sh:879-891`, `:962`, `:1045-1059`; `probe-tags.log`

---

## Claim 6: "every queue carries its entry's context (a queue that does not would put a worktree's records in another context)"

**Location:** `devcontainer-config/cc-exit-scan.sh:189-190`
**Type:** Invariant
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the name, URL and hit queues and the rule queue; does not establish any record misattribution (none was found).

The name, URL and hit queues carry a tag: `_snap_names+=("$val"); _snap_ntags+=("$_snap_tag")` (`:539`), `_snap_utags+=("$_snap_tag")` (`:446`), `_snap_hit_g+=("${_snap_utags[ui]}")` (`:484`). The insteadOf rule queue does not: `_snap_rbases+=("$1"); _snap_rpfx+=("$2")` (`:456`), deduped context-free in `_snap_rwseen["r:$_snap_k"]` (`:454-455`). A rewritten URL takes the URL's context, not the rule's (`:484`, `:497`). The precise version: "every name and URL queue carries its entry's context; a rewrite hit takes its URL's".

**Evidence:** `devcontainer-config/cc-exit-scan.sh:446`, `:454-456`, `:484`, `:497`, `:539`, `:831`

---

## Claim 7: "A resource only worktree contexts reach is walked once per context."

**Location:** `devcontainer-config/cc-exit-scan.sh:190-191`
**Type:** Performance
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers `_snap_once`-guarded walks; does not measure cost.

`_snap_once` marks `"$_snap_tag|$1"` and refuses only on that context's or main's key (`:202-203`), so each worktree context walks a resource once.

**Evidence:** `devcontainer-config/cc-exit-scan.sh:201-204`

---

## Claim 8a: "Off, the records ... are as before."

**Location:** `devcontainer-config/cc-exit-scan.sh:191-192`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers successful launcher-mode snapshots on the probe repo (worktrees inside and outside, embedded repo, bare local remote, insteadOf rule, path-valued pushRemote, relative hooksPath) and the 217-test suite; does not establish identity on every possible checkout.

E5 ran the e9e38cce scan and the HEAD scan, both without `tags`, on one repo: `records identical (50 lines)`. E2: 217/217 ok. In launcher mode `_snap_tag` stays `-` (only set when `_snap_tagon` is non-empty, `:888`, `:1052`; the queues store `-`).

**Evidence:** `devcontainer-config/cc-exit-scan.sh:888`, `:1052`; `probe-launcher.log`, `launcher-bats.log`

---

## Claim 8b: "Off, ... the walk [is] as before."

**Location:** `devcontainer-config/cc-exit-scan.sh:191-192`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers the embedded-repo loop's call order; does not establish any record difference on success (none: Claim 8a).

The embedded loop used to run `_snap_dotgit "$f"` first; it now resolves `_snap_dotgit_target` and `_snap_container_target` first and calls `_snap_dotgit "$f"` after the tag is set (`devcontainer-config/cc-exit-scan.sh:1047-1053`). This holds in launcher mode too, so on a failure the reason can change. E5, an embedded `.git` file of 70 MB: old `... is too large to hash (73400320 bytes, over 67108864)`, new `... is too large to read (73400320 bytes, over 67108864)`. Both fail closed (rc=1). The precise version: "Off, the records are as before; only the embedded pass's order of reading a `.git` changed, which can change a failure's reason."

**Evidence:** `devcontainer-config/cc-exit-scan.sh:251-266`, `:1045-1059`; `probe-launcher.log`

---

## Claim 9: "With a second argument (a worktrees/ dir) in tag mode, each git dir is walked in the context of the linked worktree it sits in: <real>/<first part>."

**Location:** `devcontainer-config/cc-exit-scan.sh:877-878`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers `_snap_nested`'s tag assignment; does not cover git dirs found by the link loop's untagged `_snap_nested "$c"` (`:958`).

`if [ -n "${2:-}" ] && [ -n "$_snap_tagon" ]; then f="${g#"$real"/}"; _snap_tag="$(printf '%q' "$real/${f%%/*}")"; fi` (`:888`), with `_snap_tag` declared local in that function (`:880`), so the main context comes back on return.

**Evidence:** `devcontainer-config/cc-exit-scan.sh:879-891`

---

## Claim 10: ""tags" turns on tag mode ...; each kind and file after it is recorded in the main context like the checkout's own (a config walked with its includes, an attributes file), when it exists"

**Location:** `devcontainer-config/cc-exit-scan.sh:994-997`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers `_snap_extra` for `config` and `attributes`; does not establish that a relative path in the extra config is resolved the way git resolves it for global config (it uses `$_snap_ws` as the base).

`_snap_extra "${@:4}"` runs after `_snap_host_config` with `_snap_tag` still `-` (`:1038`). `config) _snap_opt config "$2" ... _snap_config "$2" "$_snap_ws"` and `attributes) _snap_opt attributes "$2"` (`:977-979`). `_snap_opt` records only an existing path (`:313-315`). E6: `C	T/home/.gitconfig	core.hookspath gh	1	-` and no record for the nonexistent `attributes "$3/nope"`.

**Evidence:** `devcontainer-config/cc-exit-scan.sh:974-985`, `:1038`; `probe-tags.log`

---

## Claim 11: "Tag mode: a .git naming a linked worktree's private dir is in its context." (plus the reset after the embedded pass)

**Location:** `devcontainer-config/cc-exit-scan.sh:1050-1059`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the tag set per `.git` and the reset to `-` after the loop; does not cover a `.git` whose target cannot be resolved (`g` empty: main context).

`_snap_tag=-; _snap_q="${g%/*}"` then the worktrees test (`:1051-1052`); `_snap_tag=-` after `done < "$list"` (`:1059`). The name queue loop then sets `_snap_tag="${_snap_ntags[$i]}"` (`:1070`). E6 shows the `.worktrees/in/.git` dotgit record in the worktree context.

**Evidence:** `devcontainer-config/cc-exit-scan.sh:1045-1072`; `probe-tags.log`

---

## Claim 12: "scripts/lib/git-exec-state.sh sources the exit scan from ../../devcontainer-config/, as in the repo."

**Location:** `devcontainer-config/install.sh:510`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the staging lines and the lib's lookup path; does not establish the built image's contents (needs a host build).

`mkdir "$stage/claude-home/devcontainer-config"` then `extract_commit "$STAGED_COMMIT" "$stage/claude-home/devcontainer-config" devcontainer-config/cc-exit-scan.sh devcontainer-config/cc-gitdir.sh` (`:511-512`); `extract_commit` writes each path to `<dir>/<basename>` (`:265-266`). The lib: `GES_SCAN="$(cd -P -- "$(dirname -- "${BASH_SOURCE[0]}")/../.." ...)" && GES_SCAN="$GES_SCAN/devcontainer-config/cc-exit-scan.sh"` (`scripts/lib/git-exec-state.sh:12`). The staging assertions in `test/cc-isolated-functions.bats:902`, `:921` pass (E2).

**Evidence:** `devcontainer-config/install.sh:265-299`, `:509-513`; `scripts/lib/git-exec-state.sh:12`; `launcher-bats.log`

---

## Claim 13: "62 added and 34 removed lines in the scan at 09aa2e88; launcher output unchanged with the flag off (the 217 launcher tests, and the fact-check's run of the old and new scan on one repo), and tag mode only adds fields (a test compares the two modes)"

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:23`
**Type:** Configuration / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the line counts, the test count and pass, and the mode-comparison test; the walk-order nuance is Claim 8b.

E8: `62	34	devcontainer-config/cc-exit-scan.sh` (e9e38cce..09aa2e88). 217 = 208 tests in `test/cc-isolated-functions.bats` + 9 in `test/cc-host-tool-sources.bats`, all ok (E2). The test `tag mode only adds fields: untagged, its records are the launcher's` (`test/scripts/git-exec-state.bats`) passes (E1, ok). E5 independently reproduced identical records.

**Evidence:** `test/scripts/git-exec-state.bats` (tag-mode test), `launcher-bats.log`, `ges-bats.log`, `probe-launcher.log`

---

## Claim 14: "for each worktree context P whose records under P are only P/commondir holding ../.., P/hooks missing and other missing hooks dirs, with at most one .git naming P, drop that context's records under P or under the .git's working tree"

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:27`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Same rule and finding as Claim 34 (the lib comment); does not establish anything beyond it.

Counting differs as in Claim 34: the code counts every `F dotgit` record in P's context, `if ($f->[0] eq "F" && $f->[1] eq "dotgit") { push @d, $x; next }` (`scripts/lib/git-exec-state.sh:39`). It does not count only the `.git` that names P, and it also requires plain bytes (`:43`). Both differences keep a context that would otherwise be dropped, so it over-reports.

**Evidence:** `scripts/lib/git-exec-state.sh:37-45`

---

## Claim 15: "Every answers-file line for the ID that check_answer compares must read the same way"

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:31`
**Type:** Invariant
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers an entry whose `Opened:` is not a real day; for a real or empty `Opened:` the windows agree (traced, and the bats case at a real date declines).

`check_answer` drops an `Opened:` value that is not a real day: `realday "$opened" || opened=""` (`scripts/lib/dev-cycle-read.sh:1437`). It then compares every answers-file line for the ID. `ges_baseline` passes the raw value instead: `o="$(sed -n 3p <<<"$t")"` (`scripts/lib/git-exec-state.sh:151`) → `ges_seen_files "$1" "$o"` (`:153`). That function skips by string order: `[[ -n "$2" && "$d" < "$2" && "$c" < "$2" ]] && continue` (`:129`). E4, same repo, an entry answered `seen` with `Q-001: no, find out who added this first` in an answers file committed 2026-12-08:
- `Opened=2026-12-01 baseline: declined: ...`
- `Opened=2026-12-32 baseline: baseline written: 2eaa30c1...` (check_answer printed `unrecognized Q-001` in both cases)

So an objection that `check_answer` compares is skipped, and the baseline is accepted. The fix is to apply `realday` to `o` before passing it, or take the window from `check_answer`.

**Evidence:** `scripts/lib/dev-cycle-read.sh:1437`, `:1453-1460`; `scripts/lib/git-exec-state.sh:125-133`, `:149-153`; `probe-opened.log`, `probe-opened.sh`

---

## Claim 16: "Anything else, `drop`, `[3]`, prose and an ANSWERED entry with no answer line included, prints `declined: ...; revert or explain the change`"

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:31`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the entry's own answer line; the answers-file part is Claim 15.

`[[ "$w" == keep ]] && ges_seen_files ... || { echo "declined: $1's answer does not start seen, [1] or keep, so the state is not accepted; revert or explain the change"; return; }` (`scripts/lib/git-exec-state.sh:153`). The bats test `only an answer starting seen, [1] or keep accepts the state` (prose, `[2]`, drop, `[3]`, `seenx`, no answer line) passes (E1).

**Evidence:** `scripts/lib/git-exec-state.sh:139-163`; `ges-bats.log`

---

## Claim 17a: "The unit entered the loop at 400 code lines (dispatch 1, a0585514) ... 536 against main at 09aa2e88, 585 after review pass 1's fixes"

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:35`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers added+removed lines outside docs/ (tests included), the measure these numbers use; does not judge the measure.

E8 (`-- . ':!docs'`): a0585514 `382 18 400`; 09aa2e88 `481 55 536`; 7468d58b `524 61 585`; 014fab74 `524 61 585`.

**Evidence:** E8 output above

---

## Claim 17b: "the upper part alone is about 430"

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:35`
**Type:** Configuration
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers unit B as the doc defines it (everything but the scan and its tag-mode test), at HEAD; does not establish the figure at 09aa2e88.

E8 gives the scan 91+39 = 130 lines at HEAD (`91	39	devcontainer-config/cc-exit-scan.sh`). The tag-mode test is 9 lines (paraphrased — no quote available because this is a line count of one `@test` block in `test/scripts/git-exec-state.bats`). 585 − 130 − 9 = 446. The conclusion (still over the entry cap) holds. The figure should read "about 445".

**Evidence:** E8 output; `test/scripts/git-exec-state.bats` (tag-mode test)

---

## Claim 18: "the lib passes `~/.gitconfig`, the XDG config and attributes to `git_exec_snapshot` as extra files after `tags`, which records them in the main context ... A death in the scan still reads as NOT checked through `ges_run` (tested with a renamed declaration). Every temp dir lands under `ges_run`'s, so a death leaves none."

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:76`
**Type:** Behavioral / Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the call, the main-context tagging, the death path and temp dirs; the historical "about 35 locals" is consistent with 31 distinct `_snap_` names in the 09aa2e88 lib (not counted per declaration); does not cover `ges_baseline`'s temp *file* beside the baseline (`mktemp -- "$b.XXXXXX"`, `:160`), which lives in the common git dir.

`git_exec_snapshot "$ws" "$ws" tags config "$HOME/.gitconfig" config "${XDG_CONFIG_HOME:-$HOME/.config}/git/config" \ attributes "${XDG_CONFIG_HOME:-$HOME/.config}/git/attributes"` (`scripts/lib/git-exec-state.sh:62-63`). `ges_run`: `( export TMPDIR="$d"; "$1" "$2" "$d" ) || rc=$?; rm -rf -- "$d"` (`:166`). The bats test with `sed -i 's/local _snap_bytes=0/local _snap_nb=0/'` asserts `NOT checked** — the check stopped before it finished` and passes (E1).

**Evidence:** `scripts/lib/git-exec-state.sh:58-67`, `:164-167`; `ges-bats.log`, `probe-tags.log`

---

## Claim 19: "Tested: the 217 launcher and host-tool tests pass unchanged, and tag-mode records with the two fields stripped equal launcher-mode records."

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:97`
**Type:** Reference / Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers the count, the pass, and whether the suite changed on this branch; does not cover the walk-order nuance (Claim 8b).

All 217 pass (E2). This branch changed two of them, both install-staging tests rather than scan tests: `[ "$(cat ".../claude-home/devcontainer-config/cc-exit-scan.sh" ...)" = $'stub cc-exit-scan.sh\nstub cc-gitdir.sh' ]` (`test/cc-isolated-functions.bats:902`) and the uncommitted-edit assertion (`:921`). The precise version: "pass, with no scan test changed".

**Evidence:** `test/cc-isolated-functions.bats:899-921`; `launcher-bats.log`

---

## Claim 20: Pre-mortem 2 and 3 — "anything else there (a hooks dir, config.worktree, a link, a second `.git` naming it) keeps them all. Tested"; "Tested with main's absolute hooksPath into a loop worktree through an include, and a bare remote there."

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:98-99`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers that the named cases exist and pass; does not cover untested layouts.

The `each write git would act on is a change` cases include `'+ hook '"$R"'/.git/worktrees/in/hooks/x|mkdir .git/worktrees/in/hooks ...'`, `'+ a.b #|git config --file .git/worktrees/lw/config.worktree a.b c'`, `'x/.git  file|mkdir x && cp .worktrees/in/.git x/.git'`, `'worktrees/in/lnk|ln -s x .git/worktrees/in/lnk'`, `'in/h/pre-commit|...core.hooksPath "$PWD/.worktrees/in/h"...'` and `'in/u.git/hooks|git init -q --bare .worktrees/in/u.git && git remote add u ./.worktrees/in/u.git'`. The test passes (E1).

**Evidence:** `test/scripts/git-exec-state.bats` (cases array); `ges-bats.log`

---

## Claim 21: "the lib no longer reads the scan's private names (review pass 1)"

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:102`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers `_snap_*` names in the lib; does not cover the public functions it calls (`git_exec_snapshot`, `scan_diff`, `scan_vis`).

`rg -n "_snap_" scripts/lib/git-exec-state.sh` returns nothing (paraphrased — no quote available because the claim covers absence of matches).

**Evidence:** `scripts/lib/git-exec-state.sh:1-167`

---

## Claim 22: "a reshaped `OPTION_AWK` empties `GES_SEEN_AWK` and the mode refuses ("the answer reader could not be built")"

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:103`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers a reshape that removes the literal `function option(`; does not cover a reshape that keeps that text but changes what `option` returns.

`[[ "$ANSWER_AWK" == "$OPTION_AWK"?* && "$GES_SEEN_OPT" == *"function option0("* ]] || GES_SEEN_AWK=""` (`scripts/lib/git-exec-state.sh:121`); `[[ -n "$GES_SEEN_AWK" ]] || { ges_refuse "the answer reader could not be built from ANSWER_AWK"; return; }` (`:140`). E7: `normal: built`, `reshaped: []`, `refuse baseline: the answer reader could not be built from ANSWER_AWK`.

**Evidence:** `scripts/lib/git-exec-state.sh:116-121`, `:140`; `p4.nOgoY7/out`

---

## Claim 23: Image pre-mortem 1 and 2 — missing scan prints "NOT checked — devcontainer-config/cc-exit-scan.sh is missing beside scripts/" (tested); "the path is resolved physically, so `~/.claude/scripts` does not lead to `~/.claude/devcontainer-config` (tested)"

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:107-108`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the message and the physical-path lookup; does not cover image ownership and modes (host step).

`GES_WHY="devcontainer-config/${f##*/} is missing beside scripts/, not a regular file, or does not parse"` (`scripts/lib/git-exec-state.sh:16`). The test `a scan beside a link to scripts/ is never sourced; ...` asserts the decoy is not run and the missing-scan message, and passes (E1).

**Evidence:** `scripts/lib/git-exec-state.sh:12-20`; `ges-bats.log`

---

## Claim 24: "`install_claude_home` (the bare-host copy) still installs the seven `CLAUDE_HOME_SRC` entries."

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:110`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the array; does not trace `install_claude_home`'s body.

`CLAUDE_HOME_SRC=(global-instructions/CLAUDE.md skills workflows guides patterns hooks scripts)` (`devcontainer-config/install.sh:146`): seven entries, unchanged by this branch.

**Evidence:** `devcontainer-config/install.sh:146`

---

## Claim 25: Residuals — "An answer `seen` in an answers file with no answer line in the entry declines"; "value hashes are 64 unsalted bits"; "the scan's 1 GiB hash cap"; "The drop matches working-tree paths as recorded, unnormalised"

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:117`
**Type:** Behavioral / Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers these four residual statements; does not verify the timing figures (4–14 s, 42 s) or the "85% external/" share.

With no answer line, `ANSWER_AWK` prints `unrecognized` for an ANSWERED entry (`print (!answered ? "open" : done ? result : "unrecognized")`, `scripts/lib/dev-cycle-read.sh:1228`), so `w` is not `keep` → declined (`scripts/lib/git-exec-state.sh:153`). `sub h16 { substr(sha256_hex($_[0]), 0, 16) }` (`:31`). `GIT_EXIT_SCAN_MAX_TOTAL_BYTES=$((1024 * 1024 * 1024))` (`devcontainer-config/cc-exit-scan.sh:234`). The drop uses `index($x, "$t/") == 0` on the recorded paths (`scripts/lib/git-exec-state.sh:45`).

**Evidence:** `scripts/lib/dev-cycle-read.sh:1222-1228`; `scripts/lib/git-exec-state.sh:31`, `:45`, `:153`; `devcontainer-config/cc-exit-scan.sh:234`

---

## Claim 26: "Expected: two lines, `root:root 555` ... a writable one is not detected by the digest (it checks type and syntax, not owner or mode)"

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:131`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the Dockerfile's RUN and `ges_load`'s checks; does not establish the built image (host step).

`COPY claude-home/ /opt/claude-workflows/` (`devcontainer-config/Dockerfile:508`); `chown -R root:root /opt/claude-workflows` and `-name '*.sh' ... -exec chmod 0555` (`:525-528`). `ges_load`: `[[ -f "$f" && ! -L "$f" ]] && bash -n -- "$f"` (`scripts/lib/git-exec-state.sh:16`), with no owner or mode test.

**Evidence:** `devcontainer-config/Dockerfile:508-528`; `scripts/lib/git-exec-state.sh:13-20`

---

## Claim 27: "under scripts/lib/ or skills/dev-cycle/, and devcontainer-config/cc-exit-scan.sh and cc-gitdir.sh"

**Location:** `scripts/build-loop.sh:556-557`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the header against GATE_CODE; no test pins this header copy.

GATE_CODE ends `|^devcontainer-config/cc-(exit-scan|gitdir)\.sh$'` (`scripts/lib/dev-cycle-read.sh:1064`).

**Evidence:** `scripts/build-loop.sh:553-560`; `scripts/lib/dev-cycle-read.sh:1064`

---

## Claim 28: "--git-exec-baseline write section 7c's baseline ... once Q-NNN is ANSWERED seen, [1] or keep on the default branch with the current hash. One line, exit 0: "baseline written: HASH", "changed again: ...", "declined: ..." or "refuse baseline: WHY"."

**Location:** `scripts/dev-cycle.sh:91-92`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the outcomes and exit status; the answers-file gap is Claim 15/41 (this header does not claim answers-file agreement).

`ges_run ges_baseline "${CHECK_ARGS[0]}"; exit` (`scripts/dev-cycle.sh:238`); `ges_run` ends `[[ "$rc" -eq 0 ]] || echo "$w the check stopped..."` → 0 (`scripts/lib/git-exec-state.sh:167`). Every branch of `ges_baseline` echoes one line and returns (`:139-163`). The bats `bmode` helper asserts status 0 (E1); E4 shows `declined:` and `baseline written:` lines with exit 0.

**Evidence:** `scripts/dev-cycle.sh:145-146`, `:230-239`; `scripts/lib/git-exec-state.sh:139-167`; `ges-bats.log`, `probe-opened.log`

---

## Claim 29: "Read-only but for --git-exec-baseline: writes nothing to the repo (one temp file and temp directories, removed on exit or after section 7c)."

**Location:** `scripts/dev-cycle.sh:109`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers section 7c's temp dirs (`ges_run`); does not re-verify the pre-existing temp file.

`d="$(mktemp -d)" ... rm -rf -- "$d"` (`scripts/lib/git-exec-state.sh:166`). The bats test asserts that `bmode` writes only `cw-git-exec-state` (`[ "$(snapshot)" == "$before" ]`, passes, E1).

**Evidence:** `scripts/lib/git-exec-state.sh:164-167`; `ges-bats.log`

---

## Claim 30: "devcontainer-config/cc-exit-scan.sh and cc-gitdir.sh because the digest's section 7c sources them" / GATE_CODE value

**Location:** `scripts/lib/dev-cycle-read.sh:1059-1064`
**Type:** Architectural / Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the regex and its pinned copies (skill PATHS line, slug-rule copy); does not cover the floor's behaviour on these paths.

`source "$GES_SCAN"` (`scripts/lib/git-exec-state.sh:19`), and the scan sources `cc-gitdir.sh` (`devcontainer-config/cc-exit-scan.sh:12`). E3: `ok 30 SKILL.md step 0.1's image-lag paths are GATE_CODE's ...` and `ok 39 SKILL.md's merge-entry slug rule quotes the lib's GATE_CODE ...`.

**Evidence:** `scripts/lib/dev-cycle-read.sh:1064`; `blo-bats.log`

---

## Claim 31: "lib/git-exec-state.sh's GES_SEEN_OPT builds on its text (renaming "function option(") to read "seen" as keep too."

**Location:** `scripts/lib/dev-cycle-read.sh:1166-1167`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the consumer note; nothing beyond.

`'"${OPTION_AWK/function option(/function option0(}"` (`scripts/lib/git-exec-state.sh:120`).

**Evidence:** `scripts/lib/git-exec-state.sh:119-121`

---

## Claim 32: lib header — "cc-exit-scan.sh's git_exec_snapshot of the main checkout in tag mode ... and this container's global config, standard worktrees dropped by the scan's tags, values and path parts with an @ hashed ... against a baseline in the common git dir that only ges_baseline writes. The reads run nothing (H1); a failed read, or a death in the scan, is "NOT checked — WHY" (H2)."

**Location:** `scripts/lib/git-exec-state.sh:3-9`
**Type:** Architectural / Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the writer of `cw-git-exec-state`, the run-nothing test and the NOT checked paths; does not establish that git never runs anything on a host outside these tests.

Only `ges_baseline` writes `$b` (`mv -f -- "$t" "$b"`, `:161`; paraphrased — no quote available because "only" is the absence of other writes, from reading the whole lib). The tests `the reads run nothing: ...` and the NOT checked cases pass (E1).

**Evidence:** `scripts/lib/git-exec-state.sh:1-167`; `ges-bats.log`

---

## Claim 33: "Each config file's entries, in their order, data-only keys left out, become an entry-order record. Values, URL-like key parts, W paths, link targets, any /-segment with an @ and missing remote paths become #hash."

**Location:** `scripts/lib/git-exec-state.sh:27-28`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the transforms in GES_PERL; does not establish that a token outside an @-segment of an existing made-local path is hashed (a residual the doc names).

`$seq{"$t\t$x"}{$n} = $f->[2] unless $f->[2] =~ /\A(?:$data) /` and the entry-order line (`:46`, `:55`); `hn($v)`, `nm($u)`, `hn($k)` (`:48-49`); `W` → `hn($f->[2])` (`:50`); link target (`:51`); `remote` missing (`:53`); `s{[^/\t]*\@[^/\t]*}{hn($&)}ge` (`:56`). E6 output: `F	entry-order	T/r/.git/config	#49c6...`, `W	remote	#116a...`, `F	remote	#3fe6...	missing`. The SECRET and repeated-entry tests pass (E1).

**Evidence:** `scripts/lib/git-exec-state.sh:30-56`; `probe-tags.log`, `ges-bats.log`

---

## Claim 34: "A worktree context P ... is in git's layout when, under P, it reached only P/commondir holding "../..", P/hooks missing and other missing hooks dirs, and at most one .git file (W/.git) names it: then its records under P or W go"

**Location:** `scripts/lib/git-exec-state.sh:24-26`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the drop test's conditions; does not establish any hidden record (both differences only prevent a drop).

```perl
# scripts/lib/git-exec-state.sh:39-43
    if ($f->[0] eq "F" && $f->[1] eq "dotgit") { push @d, $x; next } next unless $x eq $p || index($x, "$p/") == 0;
    ...
  next if $odd || !$c || !$h || @d > 1; my $w = "";
  if (@d) { next unless $d[0] =~ m{\A(/[A-Za-z0-9._/-]+)/\.git\z}; $w = $1 } $drop{$p} = $w; }
```

`@d` holds every `F dotgit` record tagged P, wherever it points. That includes a `.git` reached by a remote walked in P's context (`_snap_remote` → `_snap_dotgit "$c/.git"`, `devcontainer-config/cc-exit-scan.sh:413-414`), not only the `.git` naming P. The W path must also be plain bytes. The precise version: "at most one .git record in P's context, a plain path W/.git".

**Evidence:** `scripts/lib/git-exec-state.sh:37-45`; `devcontainer-config/cc-exit-scan.sh:409-418`

---

## Claim 35: "This container's own global config and attributes, which a loop can write (hardened git reads none of them)."

**Location:** `scripts/lib/git-exec-state.sh:61`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers `~/.gitconfig`, XDG config and XDG attributes; does not cover the system config (a stated residual).

`git_harden` exports `GIT_CONFIG_GLOBAL=/dev/null ... GIT_CONFIG_NOSYSTEM=1` (`scripts/lib/dev-cycle-read.sh:370`). The global-file cases (`+ core.pager #`, `+ alias.z #`, `$HOME/ga`, `.config/git/attributes`) are in the passing change test (E1).

**Evidence:** `scripts/lib/git-exec-state.sh:61-64`; `scripts/lib/dev-cycle-read.sh:362-370`; `ges-bats.log`

---

## Claim 36: "OPTION_AWK with one more word: an answer starting "seen" (the fyi answer) reads as keep, by the option rule's word test (so [1], 1 and keep do too); GES_SEEN_AWK is ANSWER_AWK on it. Empty when either is not in the shape this builds on."

**Location:** `scripts/lib/git-exec-state.sh:116-117`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers GES_SEEN_AWK; `GES_SEEN_OPT` itself is not emptied by the guard, but its only user (`ges_seen_files`) runs only after the `GES_SEEN_AWK` check (`:140`).

`if (tolower(substr(s, 1, 4)) == "seen") s = "keep" substr(s, 5); return option0(s)` (`:119`). Bats: `Seen, thanks` accepts and `seenx` declines (E1). The guard is E7.

**Evidence:** `scripts/lib/git-exec-state.sh:119-121`; `ges-bats.log`, `p4.nOgoY7/out`

---

## Claim 37: "ges_seen_files ID OPENED: 0 when every answers-file line for ID (answers_index's rows, those check_answer compares: a file changed on or after OPENED, or any when OPENED is empty) also reads seen, [1] or keep; else 1."

**Location:** `scripts/lib/git-exec-state.sh:122-123`
**Type:** Invariant
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** The function's own window rule matches its code. The claim that this window equals "those check_answer compares" fails when OPENED is not a real day (Claim 15). For a real or empty OPENED the two agree.

The function compares as stated: `[[ -n "$2" && "$d" < "$2" && "$c" < "$2" ]] && continue` (`:129`). The parenthetical's equivalence fails because `check_answer` empties an unreal `Opened:` (`scripts/lib/dev-cycle-read.sh:1437`), and its caller passes the raw value (`:151`). E4: with `Opened: 2026-12-32`, an objection that `check_answer` compares is skipped, and the baseline is written.

**Evidence:** `scripts/lib/git-exec-state.sh:125-133`, `:151`; `scripts/lib/dev-cycle-read.sh:1437`; `probe-opened.log`

---

## Claim 38: "ges_baseline ID DIR: write the baseline only when entry ID is ANSWERED on main's commit (check_answer refuses a malformed or duplicated entry), its answer starts seen, [1] or keep (Q-434 [2]) in the entry and in every answers-file line check_answer compares (an entry with no answer line declines), and its one hash line is the current hash."

**Location:** `scripts/lib/git-exec-state.sh:134-136`
**Type:** Invariant
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** The incorrect part is "in every answers-file line check_answer compares", for an unreal `Opened:` (same root as Claims 15 and 37). Verified parts: ANSWERED, the malformed/duplicate refusal, the entry's own answer, no answer line declines, and the single current hash (bats E1).

See Claim 37. `[[ "$w" == keep ]] && ges_seen_files "$1" "$o"` (`:153`), with `o` taken unvalidated from `sed -n 3p` (`:151`). E4 wrote a baseline while an answers-file line that `check_answer` compares said `no, find out who added this first`.

**Evidence:** `scripts/lib/git-exec-state.sh:139-163`; `probe-opened.log`

---

## Claim 39: "ges_run FUNCTION ARG: FUNCTION ARG TMPDIR in a subshell (the scan's names stay there), all temp dirs under it; both return 0, so non-zero is a death (set -u): NOT checked."

**Location:** `scripts/lib/git-exec-state.sh:164`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers `set -u` deaths and the subshell; `set -e` is suppressed inside the `( ... ) || rc=$?` list (bash rule), so a plain failing command does not kill it; does not cover a kill by signal beyond the rc it reports.

`( export TMPDIR="$d"; "$1" "$2" "$d" ) || rc=$?; rm -rf -- "$d"` and `[[ "$rc" -eq 0 ]] || echo "$w the check stopped before it finished (exit $rc)"` (`:166-167`). The renamed-declaration bats case passes (E1).

**Evidence:** `scripts/lib/git-exec-state.sh:164-167`; `ges-bats.log`

---

## Claim 40: Skill PATHS line and "the installer runs only after all eleven checks counted (the `cd`, the tip, PATHS' eight and the installer)"; paste `case "$n" in 11)`

**Location:** `skills/dev-cycle/SKILL.md:301`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the PATHS literal, the count 1+1+8+1 = 11 and the paste's `11)`; does not run the paste on a host.

PATHS lists eight paths (`scripts/build-loop.sh scripts/d6.sh scripts/dev-cycle.sh scripts/questions.sh scripts/lib/ skills/dev-cycle/ devcontainer-config/cc-exit-scan.sh devcontainer-config/cc-gitdir.sh`, `:301`). The paste has `case "$n" in 11) ./devcontainer-config/install.sh;; *) echo "release refused: $n of 11 checks passed"` (`:321`). E3 ok 30 and the step-0 sentence test pass.

**Evidence:** `skills/dev-cycle/SKILL.md:301`, `:321`, `:326-327`; `blo-bats.log`

---

## Claim 41: Section 7c skill lines — run `--git-exec-baseline` "(one answer line, exit 0)"; "a `refuse baseline:` or `declined:` line is one agent work item ..."; "NOT checked is an agent work item"

**Location:** `skills/dev-cycle/SKILL.md:446-448`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers agreement of the skill's outcome words with `dev-cycle.sh`'s header and the lib's echo lines (`baseline written:`, `changed again:`, `declined:`, `refuse baseline:`, `**Git exec state was NOT checked** —`, `changed:`, `no baseline:`); does not verify agent behaviour.

The lib emits exactly these prefixes: `echo "baseline written: $h"` (`scripts/lib/git-exec-state.sh:162`), `echo "changed again: ..."` (`:159`), `echo "declined: ..."` (`:153`), `ges_refuse() { echo "refuse baseline: $1"; }` (`:138`), `GES_NC='**Git exec state was NOT checked** —'` (`:10`).

**Evidence:** `skills/dev-cycle/SKILL.md:446-448`; `scripts/dev-cycle.sh:91-92`; `scripts/lib/git-exec-state.sh:10`, `:138-163`

---

## Claim 42: Commit 09aa2e88 — "Off, the launcher's records and walk are unchanged (all 217 launcher tests pass; a new test compares the two modes)." and "Size: 536 code lines against main"

**Location:** commit 09aa2e88 (message body)
**Type:** Behavioral / Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Records, test count, the mode test and 536 are verified. "walk ... unchanged" is the imprecise part (Claim 8b). The message's seen-only accept bullet is verified for the entry's own answer line (Claim 16).

Walk order: see Claim 8b (E5, `too large to hash` → `too large to read`). E8: `481 55 536` at 09aa2e88. 217/217 (E2).

**Evidence:** `git log -1 09aa2e88`; `probe-launcher.log`, `launcher-bats.log`

---

## Claim 43: Commit 7468d58b — "An answers-file line for the entry that does not read seen, [1] or keep now declines too"

**Location:** commit 7468d58b (message body)
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** True for lines in the `Opened:` window when `Opened:` is real or empty (bats, E1; E4 at 2026-12-01). It needs the qualifiers "in a file dated or changed on or after Opened:" and the unreal-`Opened:` exception (Claim 15).

E4: `Opened=2026-12-32 baseline: baseline written: ...` with an objecting answers-file line, versus `declined` at `Opened=2026-12-01`. Paraphrased — no quote available because the claim is a commit-message sentence, and the code evidence is quoted in Claim 15.

**Evidence:** `git log -1 7468d58b`; `scripts/lib/git-exec-state.sh:125-133`, `:151-153`; `probe-opened.log`

---

## Claim 44: Commit 7468d58b — "The container's global config and attributes are extra files passed to git_exec_snapshot after "tags" (_snap_extra), recorded in the main context; ges_global ... is gone ... Tag mode now needs exactly "tags"." / "The context resets after the embedded pass" / "GES_SEEN_OPT builds on OPTION_AWK's text with a load-time guard (an unbuilt reader refuses)" / "Size: 585 code lines"

**Location:** commit 7468d58b (message body)
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers these bullets; does not cover the "per-context walk cost" wording beyond Claim 7.

`[ "${3:-}" != tags ] || _snap_tagon=1` (`devcontainer-config/cc-exit-scan.sh:1001`); `_snap_tag=-` after the loop (`:1059`); no `ges_global` in the lib (paraphrased — no quote available because this is absence, from `rg ges_global scripts/lib/git-exec-state.sh`); guard (E7); `524 61 585` (E8); main-context extra files (E6).

**Evidence:** `devcontainer-config/cc-exit-scan.sh:974-985`, `:1001`, `:1059`; `scripts/lib/git-exec-state.sh:62`, `:121`, `:140`; `probe-tags.log`, `p4.nOgoY7/out`

---

## Claims Requiring Attention

### Incorrect
- **Claim 15** (`docs/working/research-2026-12-07-git-exec-state-c2.md:31`): ges_baseline does not read every answers-file line that check_answer compares. With an `Opened:` that is not a real day, check_answer compares all lines, but ges_seen_files windows on the raw string, so an objection is skipped and the baseline is written (E4). Fix: apply `realday` to `o` before passing it, or reuse check_answer's window.
- **Claim 37** (`scripts/lib/git-exec-state.sh:122-123`): the comment says ges_seen_files reads "those check_answer compares". That is untrue for an unreal `Opened:` (same root as Claim 15).
- **Claim 38** (`scripts/lib/git-exec-state.sh:134-136`): the ges_baseline comment says "in every answers-file line check_answer compares". Same root.

### Stale
- None.

### Mostly Accurate
- **Claim 6** (`devcontainer-config/cc-exit-scan.sh:189-190`): "every queue carries its entry's context". The insteadOf rule queue carries none; a hit takes its URL's context.
- **Claim 8b** (`devcontainer-config/cc-exit-scan.sh:191-192`): "Off, ... the walk [is] as before". The embedded pass now reads the `.git` target before recording it, in launcher mode too. Records are the same, but a failure's reason can change ("too large to hash" became "too large to read").
- **Claim 14** (`docs/working/research-2026-12-07-git-exec-state-c2.md:27`) and **Claim 34** (`scripts/lib/git-exec-state.sh:24-26`): "at most one .git (W/.git) names it". The code counts every dotgit record in P's context, including one reached by a remote walk, and needs a plain W path. It errs toward over-reporting.
- **Claim 17b** (`docs/working/research-2026-12-07-git-exec-state-c2.md:35`): "about 430". At HEAD it is about 446 (585 − 130 for the scan − 9 for the tag-mode test).
- **Claim 19** (`docs/working/research-2026-12-07-git-exec-state-c2.md:97`): "217 ... pass unchanged". All pass, but two of the 217 (install-staging tests in `test/cc-isolated-functions.bats:899-921`) were changed on this branch. No scan test changed.
- **Claim 42** (commit 09aa2e88): "records and walk are unchanged". The walk-order nuance is as in Claim 8b.
- **Claim 43** (commit 7468d58b): "an answers-file line ... now declines too". It needs the Opened-window qualifier and the unreal-Opened exception.

### Unverifiable
- None. The host steps (a cc-isolated launch on the host; stat in the released image) are outside this sandbox, and no claim here asserts that they passed.

## Goal-Alignment Note
- Success criterion (restated verbatim): a code-fact-check report saved to /workspace/.worktrees/wt-2026-12-07-git-exec-state-c2/docs/reviews/code-fact-check-report-2026-12-08-git-exec-state-c2-final-r2.md, structured per the code-fact-check skill, with `Commit: 014fab74` at the top.
- Answered: yes. All six focus areas were checked, with bats suites (git-exec-state, cc-isolated-functions + cc-host-tool-sources, build-loop-orchestrator) and four probes executed.
- Out of scope: the host-only checks (the cc-isolated launch, ownership and modes in the image); the timing figures in Residuals; test/scripts/dev-cycle.bats was not run whole (its one change is a heading list, and the digest path is exercised by git-exec-state.bats).
- Escalate: the unreal-`Opened:` gap (Claims 15/37/38). It is a code defect, not only a doc slip: the answers-file objection that Q-434 [2]'s fix was meant to honour can be skipped. It is an honest-slip case (a mistyped Opened: date), so it is in scope under S1.
- Decisions I made: I counted the "upper part" as the doc's unit B at HEAD; I verdicted "launcher walk unchanged" Mostly accurate rather than Incorrect, because records are identical and both orders fail closed; I folded the 09aa2e88 seen-only bullet into Claims 16 and 42 rather than adding a separate claim.
