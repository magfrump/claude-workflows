# Code Fact-Check Report

**Commit:** 0db1227d

**Repository:** claude-workflows (worktree `/workspace/.worktrees/wt-2026-12-07-git-exec-state-c2`, branch `feat/git-exec-state-c2`)
**Scope:** branch diff `git diff main...HEAD` (merge base e9e38cce), review reports under docs/reviews/ excluded; plus the commit messages of 09aa2e88, 7468d58b and 721552cc. Final confirming pass, replicate 3.
**Checked:** 2026-12-08
**Total claims checked:** 41
**Summary:** 33 verified, 7 mostly accurate, 1 stale, 0 incorrect, 0 unverifiable

Hallucination-pattern log read (`docs/reviews/hallucination-patterns.md`). No claim below matches a logged pattern. The nearest family is counts quoted in docs and commits ("All 85 tests", "mode1-equiv 33"), so every count here (217 tests, 400/536/585/595 lines, about 430/450, about 35 locals) was recomputed. One of them ("about 35") is off.

## Executions

Raw output for each run is in the scratch dir `/tmp/claude-scratch-c2/2026-12-07-git-exec-state-c2/g3/`. The brief allows only this one file in the repo. Probes ran in fresh `mktemp -d` dirs under that scratch dir and removed them. Nothing is still running (checked with `ps`).

- **E1** `timeout 1200 bats test/cc-isolated-functions.bats test/cc-host-tool-sources.bats` · cwd worktree root · exit 0 · 2026-12-08T08:58:14Z–08:59:49Z · `e1-launcher-bats.log` (217 ok, 0 not ok)
- **E2** `timeout 900 bats test/scripts/git-exec-state.bats` · cwd worktree root · exit 0 · 2026-12-08T08:58:14Z · `e2-ges-bats.log` (11/11 ok)
- **E3** `timeout 300 bash probe-accept.sh.txt <worktree>/scripts/dev-cycle.sh` (8 entry/answers-file combinations for `--git-exec-baseline`) · cwd scratch · exit 0 · 2026-12-08T08:59:32Z · `e3-accept.log`, script `probe-accept.sh.txt`
- **E4** a copy of `scripts/`, `devcontainer-config/` and `test/scripts/`, with line 155 of `scripts/lib/git-exec-state.sh` (`realday "$o" || o=""`) deleted, then `timeout 600 bats -f 'only an answer starting seen' test/scripts/git-exec-state.bats` · cwd the copy (`g3/norealday.pxtROq`, since removed) · exit 1 (the test fails, as claimed) · 2026-12-08T08:59:58Z · `e4-norealday.log`
- **E5** `timeout 300 bash probe-tags.sh.txt <worktree>/devcontainer-config/cc-exit-scan.sh`: tag-mode contexts with an extra global config and a remote in a worktree's config.worktree, then an empty third argument and a kind with no file · cwd scratch · exit 0 · 2026-12-08T09:00:20Z · `e5-tags.log`
- **E6** `timeout 900 bats -f "GATE_CODE|image-lag|Start and digest|eleven" test/scripts/build-loop-orchestrator.bats` · cwd worktree root · exit 0 · 2026-12-08T09:00:44Z · `e6-orch.log` (4/4 ok)
- **E7** `timeout 900 bats -f "says where the release paste runs|release paste installs from a checkout" test/scripts/build-loop-orchestrator.bats` · cwd worktree root · exit 0 · 2026-12-08T09:00:55Z · `e7-orch2.log` (2/2 ok)
- **E8** `timeout 300 bash probe-launcher.sh.txt <main's scan dir> <worktree>/devcontainer-config`: launcher-mode `git_exec_snapshot` from main's scan (main's devcontainer-config/ is identical to e9e38cce's) and from HEAD's, on one repo with worktrees inside and outside, an embedded repo, a bare local remote, an insteadOf rule, a path pushRemote, a relative hooksPath and a config.worktree remote · cwd scratch · exit 0 · 2026-12-08T09:02:10Z · `e8-launcher-cmp.log` ("records identical", 65 lines each)
- **E9** `timeout 60 bash -c 'source dev-cycle-read.sh; source git-exec-state.sh; …; OPTION_AWK reshaped; re-source; ges_baseline Q-1 /nonexistent'` · cwd scratch · exit 0 · 2026-12-08T09:02:59Z · `e9-guard.log`
- **E10** `timeout 600 bats -f 'prints all eight sections' test/scripts/dev-cycle.bats` · cwd worktree root · exit 0 · 2026-12-08T09:03:53Z · `e10-devcycle.log`
- **N1** (numstat, read-only) `git diff --numstat main...<c> -- . ':!docs'` for a0585514, 09aa2e88, 7468d58b, 721552cc and 0db1227d. Results: 400 (382+18), 536 (481+55), 585, 595 and 595 lines. Without `cc-exit-scan.sh` they are 440, 455, 463 and 463. The tag-mode `@test` is 9 lines at 09aa2e88 and 11 at HEAD. `git diff --numstat main...09aa2e88 -- devcontainer-config/cc-exit-scan.sh` gives `62 34`.

---

## Claim 1: "_snap_seen (walked dirs and the URL and rewrite keys, by context: _snap_once) … _snap_tagon and _snap_tag (tag mode and the current context), _snap_names/_snap_rnames/_snap_ntags … _snap_urls/_snap_ubases/_snap_utags … _snap_hit_t/_snap_hit_b/_snap_hit_g, _snap_rwseen (rule keys)"

**Location:** `devcontainer-config/cc-exit-scan.sh:163-171`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers which seen-set holds which key family and the existence of the named shared locals in `git_exec_snapshot`. It does not establish that this list names every local the helpers read.
**Legibility-target:** for-orchestrator-synthesis

URL and rewrite-target keys now go through `_snap_once`, which writes `_snap_seen["$_snap_tag|$1"]=1` (`:200-201`): `_snap_once "u:$_snap_k" || return 0` (`:446`) and `_snap_once "t:$_snap_k" || continue` (`:499`). Rule keys alone stay in `_snap_rwseen`: `_snap_rwseen["r:$_snap_k"]=1` (`:456`). The new arrays are declared at `:1009`: `local -a _snap_hit_t=() _snap_hit_b=() _snap_hit_g=() _snap_utags=() _snap_ntags=()`. The tag locals are declared at `:1001`: `local _snap_tagon="" _snap_tag=- _snap_q`.

**Evidence:** `devcontainer-config/cc-exit-scan.sh:163-171`, `:198-202`, `:443-448`, `:453-458`, `:491-501`, `:999-1011`

---

## Claim 2: "Tag mode (git_exec_snapshot's third argument "tags"; the dev-cycle digest's section 7c, scripts/lib/git-exec-state.sh, is its one user, and the launcher never sets it)"

**Location:** `devcontainer-config/cc-exit-scan.sh:180-182`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers every `git_exec_snapshot` call site in the repo outside docs/. It does not establish callers outside this repo.
**Legibility-target:** for-orchestrator-synthesis

Grep for `git_exec_snapshot` found one call with `tags`: `git_exec_snapshot "$ws" "$ws" tags config "$HOME/.gitconfig" …` (`scripts/lib/git-exec-state.sh:63`). The launcher calls are two-argument: `git_exec_snapshot "$ws" "$lws"` (`devcontainer-config/cc-isolated.sh:938`, `devcontainer-config/cc-exit-scan.sh:1341`). The other callers are tests (paraphrased — no quote available because the claim covers ~90 test call sites in `test/cc-isolated-functions.bats`, all with one or two arguments).

**Evidence:** `scripts/lib/git-exec-state.sh:63`, `devcontainer-config/cc-isolated.sh:938`, `devcontainer-config/cc-exit-scan.sh:1341`, `test/scripts/git-exec-state.bats:146-150`

---

## Claim 3: "every record ends with one more field, its context: "-", or the private git dir (%q) of the linked worktree (a dir directly under a worktrees/ dir) whose walk reached it. A C record also gets, before that, its entry's position in its file"

**Location:** `devcontainer-config/cc-exit-scan.sh:183-186`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the record shape in tag mode and the two places that set a worktree context (the nested walk and the embedded pass). It does not establish behaviour for worktree dir names that need `%q` escaping (none were probed).
**Legibility-target:** for-orchestrator-synthesis

`_snap_add` appends the context only in tag mode: `if [ -n "$_snap_tagon" ]; then _snap+="$1"$'\t'"$_snap_tag"$'\n'; else _snap+="$1"$'\n'; fi` (`:196`). The C position comes from `n=$((n + 1)); [ -z "$_snap_tagon" ] || rec+=$'\t'"$n"` (`:525`), which is appended before `_snap_add`. Contexts: `_snap_tag="$(printf '%q' "$real/${f%%/*}")"` in `_snap_nested` (`:889`), and in the embedded pass `[ "${_snap_q##*/}" = worktrees ]` → `_snap_tag="$(printf '%q' "$g")"` (`:1054`). E5 showed the worktree's `config.worktree` C record with context `…/repo/.git/worktrees/in`, and the global config's records with `-`.

**Evidence:** `devcontainer-config/cc-exit-scan.sh:195-197`, `:519-527`, `:880-892`, `:1048-1061`; `e5-tags.log`

---

## Claim 4: "What the main context reached is never walked again in a worktree's (_snap_once); a worktree's context covers the nested walk of its private dir and the embedded-repo pass for a .git naming it, with the remotes they queue; every URL, name and rewrite-hit queue carries its entry's context …; a rewrite rule has none, and a URL it rewrites keeps its own."

**Location:** `devcontainer-config/cc-exit-scan.sh:186-191`
**Type:** Behavioral / Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `_snap_once`'s main-wins rule, the three tagged queues (`_snap_utags`, `_snap_ntags`, `_snap_hit_g`) and the untagged rule queue. It does not establish that no other queue or cache (for example `_snap_rnames`, `_snap_rhc`) should carry a context.
**Legibility-target:** for-orchestrator-synthesis

`_snap_once` refuses when the main key or this context's key is set: `[ -z "${_snap_seen["-|$1"]:-}" ] && [ -z "${_snap_seen["$_snap_tag|$1"]:-}" ] || return 1` (`:200`). Every push to the queues carries the context: `_snap_urls+=("$1"); _snap_ubases+=("$2"); _snap_utags+=("$_snap_tag")` (`:447`); `_snap_names+=("$val"); _snap_ntags+=("$_snap_tag")` (`:540`, and `:832`); `_snap_hit_g+=("${_snap_utags[ui]}")` (`:485`). Rules have no tag: `_snap_rbases+=("$1"); _snap_rpfx+=("$2")` (`:457`). A hit is walked in its URL's context: `_snap_tag="${_snap_hit_g[h]}"` (`:498`). A name is resolved in its own context: `_snap_tag="${_snap_ntags[$i]}"` (`:1072`). Grep found no other `_snap_urls+=`, `_snap_names+=` or `_snap_hit_t+=` sites. In E5, the remote `./wr.git` from the worktree's config.worktree (its F remote, W remote and walked bare repo) carried the worktree's context.

**Evidence:** `devcontainer-config/cc-exit-scan.sh:198-202`, `:443-458`, `:476-501`, `:536-541`, `:826-834`, `:1064-1090`; `e5-tags.log`

---

## Claim 5: "A resource only worktree contexts reach is walked once per context. Off, the records and the walk are as before."

**Location:** `devcontainer-config/cc-exit-scan.sh:191-193`
**Type:** Behavioral / Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers successful launcher-mode snapshots (identical records to the merge base's scan on the E8 repo, the 217 launcher and host-tool tests). It does not establish which reason a failing snapshot prints: the embedded pass now runs `_snap_dotgit_target`/`_snap_container_target` before `_snap_dotgit`, so when both would fail, the reason printed can differ from main's. Temp file names (`h.${#_snap_seen[@]}`) also differ, because URL keys now count in `_snap_seen`.
**Legibility-target:** for-orchestrator-synthesis

With tags off, `_snap_tag` stays `-`. It is set only under `[ -n "$_snap_tagon" ]` (`:889`, `:1054`), and the queues store the `-` they were pushed with, so every `_snap_once` key is `-|<key>`, one per resource, as the old seen-sets were. The reorder: `g="$(_snap_dotgit_target "$f")"` (`:1049`) now runs before `_snap_dotgit "$f" || { rc=1; break; }` (`:1055`). The target is computed in a `$(...)` subshell, so it adds no records. E8: main's scan and HEAD's, both without `tags`, gave "records identical" (65 lines each). E1: 217/217 ok. E2 test 7, "tag mode only adds fields: untagged, its records are the launcher's": ok.

**Evidence:** `devcontainer-config/cc-exit-scan.sh:1041-1061`; `e8-launcher-cmp.log`, `e1-launcher-bats.log`, `e2-ges-bats.log`

---

## Claim 6: "_snap_once <key>: 0, marking <key> as walked in this context, when neither the main context nor this one walked it yet; else 1."

**Location:** `devcontainer-config/cc-exit-scan.sh:198-202`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the function body. It does not establish that every walk entry point calls it (see Claim 4 for the callers read).
**Legibility-target:** for-orchestrator-synthesis

`[ -z "${_snap_seen["-|$1"]:-}" ] && [ -z "${_snap_seen["$_snap_tag|$1"]:-}" ] || return 1` then `_snap_seen["$_snap_tag|$1"]=1` (`:200-201`). The function returns the status of the assignment (0).

**Evidence:** `devcontainer-config/cc-exit-scan.sh:198-202`

---

## Claim 7: "_snap_url …: Walked now (_snap_remote) and queued for the insteadOf rules (_snap_match), once each." / "_snap_walk_hits: walk each rewritten URL _snap_match found, like any remote, once"

**Location:** `devcontainer-config/cc-exit-scan.sh:442-443`, `:491-492`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the dedupe rule of the two functions. It does not establish how much extra cost tag mode adds (the research doc's N+1 residual covers that).
**Legibility-target:** for-author

Both now dedupe through `_snap_once` (`_snap_once "u:$_snap_k" || return 0`, `:446`; `_snap_once "t:$_snap_k" || continue`, `:499`). In tag mode that means once per context. A URL that a worktree context queues first is queued and walked again when the main context reaches it, and is then matched against every rule twice. The file header states the per-context rule (`:191-192`). These two function comments still say "once each" and "once". Precise version: "once per context (once in launcher mode)".

**Evidence:** `devcontainer-config/cc-exit-scan.sh:442-448`, `:491-501`, `:198-202`

---

## Claim 8: "With a second argument (a worktrees/ dir) in tag mode, each git dir is walked in the context of the linked worktree it sits in: <real>/<first part>."

**Location:** `devcontainer-config/cc-exit-scan.sh:878-879`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `_snap_nested`'s tag assignment and its local scoping. It does not establish behaviour for a `worktrees/` dir reached through a link (the link loop walks those; not probed).
**Legibility-target:** for-orchestrator-synthesis

`local d="$1" … _snap_tag="$_snap_tag"` (`:881`) scopes the change to this call. `if [ -n "${2:-}" ] && [ -n "$_snap_tagon" ]; then f="${g#"$real"/}"; _snap_tag="$(printf '%q' "$real/${f%%/*}")"; fi` (`:889`). The caller passes `tag` only for worktrees: `_snap_nested "$real/worktrees" tag` (`:963`). In E5, records under `.git/worktrees/in` carried that context.

**Evidence:** `devcontainer-config/cc-exit-scan.sh:875-892`, `:960-964`; `e5-tags.log`

---

## Claim 9: "_snap_extra … git_exec_snapshot's extra files" / ""tags" turns on tag mode …; each kind and file after it is recorded in the main context like the checkout's own (a config walked with its includes, an attributes file), when it exists"

**Location:** `devcontainer-config/cc-exit-scan.sh:974-986`, `:995-998`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers context `-`, existence-gating (`_snap_opt`) and include-following through `_snap_config`. It does not establish relative-path resolution for embedded repos (the research doc's acknowledged residual; see Claim 22).
**Legibility-target:** for-orchestrator-synthesis

`_snap_extra "${@:4}"` runs after `_snap_host_config` and before the embedded pass (`:1040`). At that point `_snap_tag` is the function's initial `-`, because `_snap_nested` and `_snap_walk_hits` localise their changes. `config) _snap_opt config "$2" || return 1; if [ -f "$2" ]; then _snap_config "$2" "$_snap_ws" || return 1; fi ;;` (`:979-980`). `_snap_config` follows `include.path` (`:544-548`). In E5 the global `.gitconfig`'s F record, its C records and the remote it names (`./gr.git`, resolved against the main checkout) all carried context `-`. A kind with no file is refused ("an extra file kind without a file", rc=1).

**Evidence:** `devcontainer-config/cc-exit-scan.sh:974-986`, `:1035-1041`, `:505-560`; `e5-tags.log`

---

## Claim 10: git_exec_snapshot refuses a third argument other than "tags" (C11; test: "a misspelt mode is refused, never read as launcher mode")

**Location:** `devcontainer-config/cc-exit-scan.sh:1002-1003`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers any third argument that is not exactly `tags`, including an empty string. It does not establish anything about the arguments after `tags` (`_snap_extra` validates those).
**Legibility-target:** for-orchestrator-synthesis

`[ "${3:-}" != tags ] || _snap_tagon=1` then `[ "$#" -le 2 ] || [ -n "$_snap_tagon" ] || { _snap_fail 'unknown snapshot mode %s' "$3"; return 1; }` (`:1002-1003`). E2 test 7 (`tag config …` → status 1, "unknown snapshot mode tag") passed. E5: an empty third argument printed "unknown snapshot mode " with rc=1.

**Evidence:** `devcontainer-config/cc-exit-scan.sh:999-1003`, `test/scripts/git-exec-state.bats:150-151`; `e2-ges-bats.log`, `e5-tags.log`

---

## Claim 11: "scripts/lib/git-exec-state.sh sources the exit scan from ../../devcontainer-config/, as in the repo." (install.sh staging; research §1 J "three lines in install_devcontainer")

**Location:** `devcontainer-config/install.sh:510-512`
**Type:** Behavioral / Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the container staging path and its two staging tests. It does not establish the in-image owner and mode, which needs the released image (the research doc's `stat` paste).
**Legibility-target:** for-orchestrator-synthesis

`mkdir "$stage/claude-home/devcontainer-config" || exit 1` and `extract_commit "$STAGED_COMMIT" "$stage/claude-home/devcontainer-config" devcontainer-config/cc-exit-scan.sh devcontainer-config/cc-gitdir.sh` (`:511-512`). `extract_commit` writes `<dir>/<basename>` from the commit (`:265-296`). The lib resolves `GES_SCAN="$(cd -P -- "$(dirname -- "${BASH_SOURCE[0]}")/../.." …)/devcontainer-config/cc-exit-scan.sh"` (`scripts/lib/git-exec-state.sh:12`). The Dockerfile copies `COPY claude-home/ /opt/claude-workflows/` (`devcontainer-config/Dockerfile:508`) and applies `chown -R root:root /opt/claude-workflows` (`:525`). E1 includes the two staging tests changed on this branch (`test/cc-isolated-functions.bats:902`, `:921`), and all passed.

**Evidence:** `devcontainer-config/install.sh:265-300`, `:507-513`, `devcontainer-config/Dockerfile:508-528`; `e1-launcher-bats.log`

---

## Claim 12: "62 added and 34 removed lines in the scan at 09aa2e88; launcher output unchanged with the flag off (the 217 launcher tests, and the fact-check's run of the old and new scan on one repo), and tag mode only adds fields (a test compares the two modes)"

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:23`
**Type:** Configuration / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the line counts at 09aa2e88 and the test results at HEAD. It does not establish that the 217 tests passed at 09aa2e88 itself (they were run at HEAD only).
**Legibility-target:** for-orchestrator-synthesis

N1: `62	34	devcontainer-config/cc-exit-scan.sh`. 217 = 208 `@test` in `test/cc-isolated-functions.bats` + 9 in `test/cc-host-tool-sources.bats`, all ok in E1. E8 independently reproduced identical old and new records. E2 test 7 compares the two modes.

**Evidence:** `docs/working/research-2026-12-07-git-exec-state-c2.md:23`; `e1-launcher-bats.log`, `e8-launcher-cmp.log`, `e2-ges-bats.log`

---

## Claim 13: "for each worktree context P whose records under P are only P/commondir holding ../.., P/hooks missing and other missing hooks dirs, with at most one .git naming P, drop that context's records under P or under the .git's working tree; hash; and turn each config file's entries, in order and without the data-only keys, into one entry-order record"

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:27` (same rule in `scripts/lib/git-exec-state.sh:24-29`)
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers GES_PERL's layout test, drop range and entry-order record. It does not cover one nuance: `@d` counts every `dotgit` record in P's context, not only a `.git` naming P. A context with a dotgit from another source would need a file under P (which already disqualifies it), so the only effect is over-reporting.
**Legibility-target:** for-orchestrator-synthesis

`if ($f->[0] eq "F" && $f->[1] eq "dotgit") { push @d, $x; next }`, then for records under P: commondir `=~ /\Afile [0-7]+ \Q$std\E\z/` → `$c = 1`; `hooksdir` missing → `$h = 1 if $x eq "$p/hooks"`; anything else → `$odd = 1`. Then `next if $odd || !$c || !$h || @d > 1` (`scripts/lib/git-exec-state.sh:38-43`). Records go when `$x eq $t || index($x, "$t/") == 0 || … index($x, "$drop{$t}/") == 0` (`:46`). Entry order: `$seq{"$t\t$x"}{$n} = $f->[2] unless $f->[2] =~ /\A(?:$data) /` (`:47`), then one `F\tentry-order\t$cf\t<hash>` per key (`:56`). E2 tests 2 (the hook, the link and the second `.git` in a worktree's private dir all count as changes), 3 (new and removed loop worktrees are not changes) and 5 (a repeated entry → `~ entry-order`) passed.

**Evidence:** `scripts/lib/git-exec-state.sh:24-57`; `e2-ges-bats.log`

---

## Claim 14: "Every answers-file line for the ID that check_answer compares (its window, with an Opened: that is no real day blanked as it does) must read the same way … Anything else, drop, [3], prose and an ANSWERED entry with no answer line included, prints declined: ...; revert or explain the change"

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:31`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the outcome word for each combination of entry answer and answers-file line probed in E3. Necessity holds: no combination outside seen/[1]/keep writes a baseline. It does not establish that "anything else" always prints `declined:`.
**Legibility-target:** for-author

The prose, [2], [3] and missing-answer cases decline as stated (E2 test 6, E3). But `check_answer` runs first (`case "$out" in … *) … ges_refuse …`, `scripts/lib/git-exec-state.sh:143-148`), and its conflict row fires when an answers-file line holds an *option* that differs from the entry's reading: `if [[ -n "$src" && "$hit" != open && "$hit" != "$fr" && "$fr" != unrecognized ]]; then echo "skip $a: its entry in $where reads $hit but $src reads $fr"` (`scripts/lib/dev-cycle-read.sh:1470`). So:

- An answers-file `Q-001: [2]` prints `refuse baseline: …`, not `declined:`.
- An entry `- **Answer:** seen` with an answers-file `Q-001: [1]` (or `keep`) also refuses (E3: "refuse baseline: its entry in docs/working/questions.md reads unrecognized but docs/human-author/answers-x.txt:1 reads keep"), even though both lines "read seen, [1] or keep".

Precise version: "an answers-file option that differs from the entry's option-rule reading (including [1] or keep against an entry `seen`) is check_answer's conflict and prints `refuse baseline:`". The skill files both words as one agent work item, so no state is accepted wrongly. The gap is that an owner who answers `seen` in the entry and `[1]` in an answers file gets a refusal.

**Evidence:** `scripts/lib/git-exec-state.sh:140-156`, `scripts/lib/dev-cycle-read.sh:1450-1476`; `e3-accept.log`

---

## Claim 15: "(its window, with an Opened: that is no real day blanked as it does)"

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:31`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the realday blanking and the window comparison in `ges_seen_files` against `check_answer`'s. It does not establish the order of the questions files when the entry's Opened: is read (check_answer refuses an entry in both files).
**Legibility-target:** for-orchestrator-synthesis

`realday "$o" || o=""  # check_answer's date rule` (`scripts/lib/git-exec-state.sh:155`), as `realday "$opened" || opened=""` (`scripts/lib/dev-cycle-read.sh:1437`). The window skip is `[[ -n "$2" && "$d" < "$2" && "$c" < "$2" ]] && continue` (`git-exec-state.sh:131`), the same rows check_answer passes over: `if [[ -n "$opened" && "$d" < "$opened" ]]; then … [[ "$c" < "$opened" ]] && continue` (`dev-cycle-read.sh:1460-1463`). E4: with line 155 deleted, test 6 fails at the `Opened:** 2026-13-45` case ("baseline written: …" where `declined:` was expected).

**Evidence:** `scripts/lib/git-exec-state.sh:123-135`, `:150-156`, `scripts/lib/dev-cycle-read.sh:1440-1470`; `e4-norealday.log`

---

## Claim 16: "The unit entered the loop at 400 code lines (dispatch 1, a0585514) … 536 against main at 09aa2e88, 585 after review pass 1's fixes, 595 after the final pass's … the upper part alone was about 430 at 09aa2e88 and is about 450 now"

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:35`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the counts under the measure the commits use (`--numstat` added + deleted, docs/ excluded; unit A = the scan plus its tag-mode test). It does not establish pr-prep step 1a's exact command.
**Legibility-target:** for-orchestrator-synthesis

N1: a0585514 400, 09aa2e88 536, 7468d58b 585, 721552cc 595. Without the scan: 440 at 09aa2e88 and 463 at HEAD. Minus the tag-mode test (9 and 11 lines) that gives 431 ≈ 430 and 452 ≈ 450.

**Evidence:** `docs/working/research-2026-12-07-git-exec-state-c2.md:35`; N1

---

## Claim 17: "this replaced ges_global, which re-declared about 35 of the scan's private locals"

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:76`
**Type:** Configuration
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers `ges_global` at 09aa2e88 (it is gone at HEAD). It does not establish anything about the current lib.
**Legibility-target:** for-author

At 09aa2e88, `ges_global` declares 12 scan scalars (`_snap _snap_ws _snap_gd _snap_common _snap_tmp _snap_linkdir _snap_bytes _snap_rwn _snap_rwt _snap_k`, `_snap_tagon _snap_tag`), 5 associative arrays (`local -A _snap_seen=() _snap_rnames=() _snap_rwseen=() _snap_rhc=() _snap_lgc=()`) and 13 indexed arrays (`local -a _snap_names=() … _snap_utags=() _snap_ntags=()`) (`git show 09aa2e88:scripts/lib/git-exec-state.sh`, lines 23-26). That is 30, not about 35. Precise version: "about 30".

**Evidence:** `09aa2e88:scripts/lib/git-exec-state.sh:21-33`

---

## Claim 18: "the lib passes ~/.gitconfig, the XDG config and attributes to git_exec_snapshot as extra files after tags, which records them in the main context … A death in the scan still reads as NOT checked through ges_run (tested with a renamed declaration). Every temp dir lands under ges_run's, so a death leaves none."

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:76`
**Type:** Behavioral / Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the extra-file arguments, death handling and the temp-dir root. It does not establish cleanup after a SIGKILL of the parent.
**Legibility-target:** for-orchestrator-synthesis

`git_exec_snapshot "$ws" "$ws" tags config "$HOME/.gitconfig" config "${XDG_CONFIG_HOME:-$HOME/.config}/git/config" attributes "${XDG_CONFIG_HOME:-$HOME/.config}/git/attributes"` (`scripts/lib/git-exec-state.sh:63-64`). `ges_run`: `d="$(mktemp -d)" …; ( export TMPDIR="$d"; "$1" "$2" "$d" ) || rc=$?; rm -rf -- "$d"` (`:169`). The scan's `_snap_tmp="$(mktemp -d)"` therefore lands under `d`. E2 test 9 (`sed -i 's/local _snap_bytes=0/local _snap_nb=0/'` → "the check stopped before it finished") passed. E2 test 2 (global `core.pager`, an include in `g.inc`, `~/ga` and `.config/git/attributes` all count as changes) passed.

**Evidence:** `scripts/lib/git-exec-state.sh:58-68`, `:167-170`; `e2-ges-bats.log`

---

## Claim 19: Pre-mortem (scan) 1, 6 and 7 — "tag mode is off unless the third argument is given; with it off _snap_tag stays -, … Tested: the 217 launcher and host-tool tests pass unchanged"; "the lib no longer reads the scan's private names"; "a reshaped OPTION_AWK empties GES_SEEN_AWK and the mode refuses ("the answer reader could not be built")"

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:97`, `:102`, `:103`
**Type:** Behavioral / Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers launcher-mode identity, the lib not referencing `_snap_*` names, and the guard for a renamed `function option(`. It does not establish that the guard catches an `OPTION_AWK` change that keeps that literal but changes what it means.
**Legibility-target:** for-orchestrator-synthesis

E1 217/217 and E8 identical records. Grep for `_snap` in `scripts/lib/git-exec-state.sh` finds only `git_exec_snapshot` and `ges_snapshot`. The guard: `[[ "$ANSWER_AWK" == "$OPTION_AWK"?* && "$GES_SEEN_OPT" == *"function option0("* ]] || GES_SEEN_AWK=""` (`scripts/lib/git-exec-state.sh:122`) and `[[ -n "$GES_SEEN_AWK" ]] || { ges_refuse "the answer reader could not be built from ANSWER_AWK"; return; }` (`:142`). E9: normal 2554 chars; after renaming `function option(` it is 0 chars and the output is "refuse baseline: the answer reader could not be built from ANSWER_AWK".

**Evidence:** `scripts/lib/git-exec-state.sh:117-122`, `:142`; `e1-launcher-bats.log`, `e8-launcher-cmp.log`, `e9-guard.log`

---

## Claim 20: Pre-mortem (image) 1-4 — missing files print "NOT checked — devcontainer-config/cc-exit-scan.sh is missing beside scripts/"; physical path; GATE_CODE names both files and a scan change needs Host-tool-tested:; "install_claude_home … still installs the seven CLAUDE_HOME_SRC entries"

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:107-110`
**Type:** Behavioral / Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the lib's refusal text, the link test, GATE_CODE, the live-verify hook's host-tool pattern and CLAUDE_HOME_SRC's count. It does not establish image rebuild behaviour (that needs a host bless).
**Legibility-target:** for-orchestrator-synthesis

`GES_WHY="devcontainer-config/${f##*/} is missing beside scripts/, not a regular file, or does not parse"` (`scripts/lib/git-exec-state.sh:16`). E2 test 9 checks both the missing scan and a decoy beside a link, and passed. `GATE_CODE='…|^devcontainer-config/cc-(exit-scan|gitdir)\.sh$'` (`scripts/lib/dev-cycle-read.sh:1064`). The hook's host-tool pattern: `host_tools='^devcontainer-config/(cc-exit-scan\.sh|cc-gitdir\.sh|cc-push\.sh|cc-verify\.sh)'` (`hooks/live-verify-gate.sh:124`). `CLAUDE_HOME_SRC=(global-instructions/CLAUDE.md skills workflows guides patterns hooks scripts)` has seven entries (`devcontainer-config/install.sh:146`).

**Evidence:** `scripts/lib/git-exec-state.sh:11-20`, `scripts/lib/dev-cycle-read.sh:1064`, `hooks/live-verify-gate.sh:124`, `devcontainer-config/install.sh:146`; `e2-ges-bats.log`

---

## Claim 21: Residual — "An embedded repo's hooks under a relative core.hooksPath (or a relative core.attributesFile) in the container's global config are not recorded: the digest's hardened git reads no global file in each embedded repo, and the extra files resolve relative values against the main checkout only; setting such a value is itself a recorded change"

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:117`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers why the gap exists (hardening and base) and that the setting is recorded. It does not establish how often such a config occurs.
**Legibility-target:** for-orchestrator-synthesis

`git_harden` exports `GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1` (`scripts/lib/dev-cycle-read.sh:371`), so `_snap_host_config`'s `git config … --list` for each embedded repo reads no global file (`devcontainer-config/cc-exit-scan.sh:641`). Extra configs are walked with base `"$_snap_ws"` (`:980`), and `core.hookspath` resolves `_snap_path "$val" "$base"` (`:531`). The global file's own C records are in the main context (Claim 9), so setting the value is a change.

**Evidence:** `scripts/lib/dev-cycle-read.sh:360-372`, `devcontainer-config/cc-exit-scan.sh:528-532`, `:633-645`, `:979-980`

---

## Claim 22: Residuals — S1 items: "a .git file in the checkout naming an outside linked worktree's private dir is dropped as that worktree's, and config values are compared with line breaks and tabs folded to ?"; "A token in the path of a repo that exists at a made-local URL path is not hashed (only @ segments are)"; cost "at most N+1 walks … 1 GiB hash cap"

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:117`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the code paths each residual names. It does not establish run-time cost on a real checkout.
**Legibility-target:** for-orchestrator-synthesis

- The embedded pass tags any `.git` whose target's parent is `worktrees` (`:1054`). An outside worktree has no other in-checkout `.git`, so `@d == 1` and W becomes the planted dir (`git-exec-state.sh:43-44`).
- Folding happens at `t="${val//$'\n'/?}"` and `${t//$'\t'/?}` (`cc-exit-scan.sh:522-524`).
- Only missing remotes are hashed whole: `$f->[2] = hn($f->[2]) if $f->[1] eq "remote" && $f->[3] eq "missing"` (`git-exec-state.sh:54`).
- The cap is `GIT_EXIT_SCAN_MAX_TOTAL_BYTES=$((1024 * 1024 * 1024))` (`cc-exit-scan.sh:235`), charged per hash (`:244-245`).

**Evidence:** `devcontainer-config/cc-exit-scan.sh:235-247`, `:519-525`, `:1048-1056`, `scripts/lib/git-exec-state.sh:38-55`

---

## Claim 23: "The scan's header now names the second consumer and the coupling (dispatch 2)."

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:122`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the comment text of `cc-exit-scan.sh` at HEAD. It does not establish what the decision-log row (not yet written) will say.
**Legibility-target:** for-author

The second consumer is named, but only in the record-format comment block above `_snap_add`: "the dev-cycle digest's section 7c, scripts/lib/git-exec-state.sh, is its one user" (`devcontainer-config/cc-exit-scan.sh:180-182`). The file's own header (`:1-6`) is unchanged on this branch. It still says the file is "sourced by cc-isolated.sh from the directory it is installed in", and that "the bless hashes it into host-tools.sha256, not the boundary manifest". The staged copy under `claude-home/devcontainer-config/` is now in the boundary manifest (research §1 J), and the header says nothing about the GATE_CODE coupling. Precise version: "the scan's tag-mode comment names the second consumer"; or update `:1-6`.

**Evidence:** `devcontainer-config/cc-exit-scan.sh:1-6`, `:180-182`

---

## Claim 24: "file the you: fyi entry and, once answered, run the baseline mode with its ID (the skill's step 0.4 lines)"

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:121`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers where the 7c lines sit in the skill. It does not establish their content (Claim 39).
**Legibility-target:** for-orchestrator-synthesis

The 7c lines (`skills/dev-cycle/SKILL.md:446-448`) are inside item `4. **The digest**: \`dev-cycle.sh\` through d6 from WT.` (`:440`) of `### 0. Start and digest` (`:277`), so they are step 0.4.

**Evidence:** `skills/dev-cycle/SKILL.md:277`, `:440-448`

---

## Claim 25: build-loop.sh header — "the lib's GATE_CODE: scripts/build-loop.sh, d6.sh, dev-cycle.sh, questions.sh, anything under scripts/lib/ or skills/dev-cycle/, and devcontainer-config/cc-exit-scan.sh and cc-gitdir.sh"

**Location:** `scripts/build-loop.sh:553-557`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers this copy against GATE_CODE. It does not establish any test pinning this prose (none does; the tests pin the skill's copies).
**Legibility-target:** for-orchestrator-synthesis

`GATE_CODE='^scripts/(build-loop|d6|dev-cycle|questions)\.sh$|^scripts/lib/|^skills/dev-cycle/|^devcontainer-config/cc-(exit-scan|gitdir)\.sh$'` (`scripts/lib/dev-cycle-read.sh:1064`). The prose lists the same eight alternatives.

**Evidence:** `scripts/build-loop.sh:553-557`, `scripts/lib/dev-cycle-read.sh:1064`

---

## Claim 26: "--git-exec-baseline write section 7c's baseline (lib/git-exec-state.sh; its only write) once Q-NNN is ANSWERED seen, [1] or keep on the default branch with the current hash. One line, exit 0: "baseline written: HASH", "changed again: ...", "declined: ..." or "refuse baseline: WHY"."

**Location:** `scripts/dev-cycle.sh:91-92`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the outcome set, exit 0 and the accept condition for the E3 combinations. It does not establish line count under a death mid-output (`ges_run` prints its own line, and `ges_baseline` prints only at its exits).
**Legibility-target:** for-author

The four outcomes and exit 0 hold. `ges_run ges_baseline "${CHECK_ARGS[0]}"; exit` (`scripts/dev-cycle.sh:238`), and `ges_run` ends with `[[ "$rc" -eq 0 ]] || echo …` (`scripts/lib/git-exec-state.sh:170`). E3 exited 0 for all eight cases. But "once Q-NNN is ANSWERED seen, [1] or keep" reads as sufficient, and it is not. The answers files must also agree, and an entry `seen` with an answers-file `Q-001: [1]` or `keep` prints "refuse baseline: its entry … reads unrecognized but … reads keep" (E3; see Claim 14). Precise version: add "and every answers-file line for it compared by check_answer reads the same way (an option there against an entry `seen` refuses)".

**Evidence:** `scripts/dev-cycle.sh:91-92`, `:236-239`, `scripts/lib/git-exec-state.sh:140-166`; `e3-accept.log`

---

## Claim 27: "Read-only but for --git-exec-baseline: writes nothing to the repo (one temp file and temp directories, removed on exit or after section 7c)" / "Exit: 0 … --git-exec-baseline's refusals too; 1 bad usage (for --git-exec-baseline, an argument that is not one Q-NNN)"

**Location:** `scripts/dev-cycle.sh:109-111`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers ges_run's temp root, the baseline mode's single write, and the argument check. It does not establish the digest's other sections' temp usage, which is unchanged by this branch.
**Legibility-target:** for-orchestrator-synthesis

The argument check is `[[ $# -eq 2 && "${2:-}" =~ ^Q-[0-9]+$ ]] || { echo "$1 needs one Q-NNN" >&2; exit 1; }` (`scripts/dev-cycle.sh:146-147`). The only write is `mv -f -- "$t" "$b"` to `<common dir>/cw-git-exec-state` (`scripts/lib/git-exec-state.sh:163-164`). E2 test 8 checks that a baseline write changes no other file under `.git` or `$HOME`, and passed. E3's refusals exited 0.

**Evidence:** `scripts/dev-cycle.sh:105-112`, `:145-148`, `scripts/lib/git-exec-state.sh:69`, `:160-170`; `e2-ges-bats.log`, `e3-accept.log`

---

## Claim 28: "devcontainer-config/cc-exit-scan.sh and cc-gitdir.sh because the digest's section 7c sources them (lib/git-exec-state.sh)" / "lib/git-exec-state.sh's GES_SEEN_OPT builds on its text (renaming "function option(") to read "seen" as keep too."

**Location:** `scripts/lib/dev-cycle-read.sh:1059-1060`, `:1166-1167`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers both consumer notes. It does not establish anything beyond these two comments.
**Legibility-target:** for-orchestrator-synthesis

`ges_load` checks both files, then `source "$GES_SCAN"` (`scripts/lib/git-exec-state.sh:15-19`), and the scan sources `cc-gitdir.sh` (`devcontainer-config/cc-exit-scan.sh:12`). `GES_SEEN_OPT='function option(span, s) { … return option0(s) }'"${OPTION_AWK/function option(/function option0(}"` (`git-exec-state.sh:120-121`).

**Evidence:** `scripts/lib/git-exec-state.sh:13-20`, `:117-122`, `devcontainer-config/cc-exit-scan.sh:11-12`

---

## Claim 29a: "Caller: dev-cycle.sh after git_harden; uses check_answer, OPTION_AWK, ANSWER_AWK, answers_index, main_entry, FENCE_AWK, rawfile and MAIN_SHA (dev-cycle-read.sh)."

**Location:** `scripts/lib/git-exec-state.sh:8-9`
**Type:** Architectural / Staleness
**Verdict:** Stale
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the list of reader-lib names the file uses. It does not establish the caller order (verified: `git_harden` runs at `scripts/dev-cycle.sh:157`, before `ges_ok`).
**Legibility-target:** for-author

Since 721552cc the lib also calls `realday` (`realday "$o" || o=""`, `scripts/lib/git-exec-state.sh:155`), which is defined in the reader lib (`realday() { … }`, `scripts/lib/dev-cycle-read.sh:251`). It also reads `ANS_ROWS` (`for row in "${ANS_ROWS[@]}"`, `git-exec-state.sh:129`). Neither is in the list. Precise version: add `realday` and `ANS_ROWS`.

**Evidence:** `scripts/lib/git-exec-state.sh:8-9`, `:127-133`, `:155`, `scripts/lib/dev-cycle-read.sh:251`

---

## Claim 29b: "The reads run nothing (H1); a failed read, or a death in the scan, is "NOT checked — WHY" (H2)."

**Location:** `scripts/lib/git-exec-state.sh:7`
**Type:** Error-handling / Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the hook, fsmonitor and filter plants, an unparseable config, an unreadable dir, a missing scan, a renamed local and a failed comparison. It does not establish that every git config key that can run a command is planted in the test.
**Legibility-target:** for-orchestrator-synthesis

The section prints `"$GES_NC $GES_WHY"` on a failed load or snapshot (`:83`), and `ges_run` turns a non-zero subshell into `"$w the check stopped before it finished (exit $rc)"` (`:170`). E2 tests 9, 10 and 11 passed.

**Evidence:** `scripts/lib/git-exec-state.sh:80-86`, `:167-170`; `e2-ges-bats.log`

---

## Claim 30: GES_PERL comment — "Values, URL-like key parts, W paths, link targets, any /-segment with an @ and missing remote paths become #hash." and "The scan's scan_std_worktrees has its own, looser layout test (the exit warning's); the two are not shared."

**Location:** `scripts/lib/git-exec-state.sh:27-29`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each hashed field and the absence of shared code. It does not establish secrecy for tokens in existing made-local paths (an acknowledged residual).
**Legibility-target:** for-orchestrator-synthesis

The hashing rules:

- Keys: `$k = "$s." . nm($u) . ".$v2"` or `$k = hn($k)`.
- Values: `$f->[2] = "$k " . hn($v)` (`:49-50`).
- W paths: `$f->[2] = hn($f->[2])` (`:51`).
- Link targets: `link -> (.*) (file [0-9a-f]{16}|dir|other|dangling)`, which matches `_snap_file`'s `attrs+=" file $h"` (no mode) for links (`cc-exit-scan.sh:285`).
- Missing remotes: `:54`.
- `@` segments: `s{[^/\t]*\@[^/\t]*}{hn($&)}ge` (`:57`).

E2 test 4 (no `SECRET` in the output or the baseline) passed. GES_PERL does not call `scan_std_worktrees` (paraphrased — no quote available because the claim is about the absence of a call: no `scan_std_worktrees` in `scripts/lib/git-exec-state.sh`).

**Evidence:** `scripts/lib/git-exec-state.sh:24-57`, `devcontainer-config/cc-exit-scan.sh:279-296`; `e2-ges-bats.log`

---

## Claim 31: "This container's own global config and attributes, which a loop can write (hardened git reads none of them)."

**Location:** `scripts/lib/git-exec-state.sh:62`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the three files passed and the hardening that hides them from git. It does not establish that `~/.config/git/ignore` or other XDG files are out of scope (they run nothing).
**Legibility-target:** for-orchestrator-synthesis

The three files are passed at `:63-64` (Claim 18). Hardening sets `GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1` and `core.attributesFile=/dev/null` (`scripts/lib/dev-cycle-read.sh:360`, `:371`).

**Evidence:** `scripts/lib/git-exec-state.sh:62-64`, `scripts/lib/dev-cycle-read.sh:360-372`

---

## Claim 32: "an answer starting "seen" (the fyi answer) reads as keep, by the option rule's word test (so [1], 1 and keep do too); GES_SEEN_AWK is ANSWER_AWK on it. Empty when either is not in the shape this builds on."

**Location:** `scripts/lib/git-exec-state.sh:117-118`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `seen`, `Seen, thanks`, `seenx`, `[1]` and `keep`, and the shape guard. It does not establish handling of a leading `**` (stripped by `sub(/^[ \t*]+/, "", s)`, not probed).
**Legibility-target:** for-orchestrator-synthesis

`if (tolower(substr(s, 1, 4)) == "seen") s = "keep" substr(s, 5); return option0(s)` (`:120`). `seenx` becomes `keepx`, which the word test rejects (`dev-cycle-read.sh:1175-1178`). E2 test 6 (`seenx` declines; `Seen, thanks`, `[1]` and `keep` write) passed. For the guard, see E9.

**Evidence:** `scripts/lib/git-exec-state.sh:117-122`, `scripts/lib/dev-cycle-read.sh:1169-1184`; `e2-ges-bats.log`, `e9-guard.log`

---

## Claim 33: "ges_seen_files ID OPENED: 0 when every answers-file line for ID (answers_index's rows, those check_answer compares: a file changed on or after OPENED, or any when OPENED is empty; the caller blanks an OPENED realday rejects, as check_answer does) also reads seen, [1] or keep; else 1."

**Location:** `scripts/lib/git-exec-state.sh:123-125`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the window and the per-line reading. It does not establish the bare `Q-NNN:` line case (it reads `option("")`, unrecognized, and declines; E3 confirms the decline).
**Legibility-target:** for-orchestrator-synthesis

Window: see Claim 15. Per line: `NR == n { sub(/\r$/, ""); s = $0; sub(/^- /, "", s); print option(substr(s, length(id) + 2)) }` then `[[ "$x" == keep ]] || return 1` (`:132-133`). The caller blanks the date (`:155`). E3: entry `seen` with a bare `Q-001:` line → `declined:`.

**Evidence:** `scripts/lib/git-exec-state.sh:123-135`; `e3-accept.log`, `e4-norealday.log`

---

## Claim 34: "ges_baseline ID DIR: write the baseline only when entry ID is ANSWERED on main's commit …, its answer starts seen, [1] or keep (Q-434 [2]) in the entry and in every answers-file line check_answer compares (an entry with no answer line declines), and its one hash line is the current hash. One line, exit 0: written, changed again, declined (another answer), or refuse (a fault or an entry not ready)."

**Location:** `scripts/lib/git-exec-state.sh:136-139`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the "only when" (necessary) conditions and the outcome labels for the E3 combinations. It does not establish sufficiency.
**Legibility-target:** for-author

The necessary conditions hold. No case outside seen/[1]/keep wrote (E3, E2 test 6). The labels do not match two paths. An answers-file `[2]` against an entry `seen` or `[1]` is "another answer" but prints `refuse baseline: its entry … reads … but … reads drop`, not `declined`. An entry `seen` with an answers-file `[1]`/`keep` satisfies every stated condition but refuses. Both come from check_answer's conflict row (`scripts/lib/dev-cycle-read.sh:1470`), which `ges_baseline` passes on through `*) out="${out#"skip $1: "}"; ges_refuse …` (`:147`). Precise version: "refuse (a fault, an entry not ready, or an answers-file option that conflicts with the entry's reading)".

**Evidence:** `scripts/lib/git-exec-state.sh:136-166`, `scripts/lib/dev-cycle-read.sh:1470`; `e3-accept.log`

---

## Claim 35: "ges_run FUNCTION ARG: FUNCTION ARG TMPDIR in a subshell (the scan's names stay there), all temp dirs under it; both return 0, so non-zero is a death (set -u): NOT checked."

**Location:** `scripts/lib/git-exec-state.sh:167`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `ges_section` and `ges_baseline` exit paths and the death test. It does not establish behaviour when the subshell is killed by a signal (`rc` > 128; still printed as NOT checked).
**Legibility-target:** for-orchestrator-synthesis

Every `ges_section` exit is `return 0` or a final `echo` (`:83-106`). Every `ges_baseline` exit is `return` after an `echo` (exit 0) (`:142-166`). E2 test 9 (renamed local → "the check stopped before it finished") passed.

**Evidence:** `scripts/lib/git-exec-state.sh:80-106`, `:140-170`; `e2-ges-bats.log`

---

## Claim 36: skill 7c — "file one you: fyi entry quoting the records, with the hash line on its own line outside any fence (the baseline mode reads no fenced line)"

**Location:** `skills/dev-cycle/SKILL.md:447`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the parenthetical: GES_ENTRY_AWK skips fenced lines. It does not establish that a hash line sharing a line with other text is refused: the reader matches anywhere on the line, so "on its own line" is stricter than the code needs.
**Legibility-target:** for-orchestrator-synthesis

The awk runs as `awk -v id="$1" "$FENCE_AWK$GES_ENTRY_AWK"` (`scripts/lib/git-exec-state.sh:151`). GES_ENTRY_AWK starts with `fence($0) { next }` (`:113`), and `fence()` returns 1 for fenced content: `if (infence) { … return 1 }` (`scripts/lib/dev-cycle-read.sh:311-315`). The match is `match($0, /Git exec state hash: [0-9a-f]+/)` with `length(v) == 64` (`git-exec-state.sh:115`).

**Evidence:** `scripts/lib/git-exec-state.sh:108-116`, `:150-152`, `scripts/lib/dev-cycle-read.sh:288-320`

---

## Claim 37: skill 7c — "a refuse baseline: or declined: line is one agent work item unless one names that entry"; "(one answer line, exit 0)"; "Copy section 7c's Git exec state hash: line, or its NOT checked line, into the record below Main at:"

**Location:** `skills/dev-cycle/SKILL.md:446-448`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the script facts these instructions rely on (one line, exit 0, `ges_recorded` reading the copied hash line). It does not establish an agent's adherence to them.
**Legibility-target:** for-orchestrator-synthesis

E3: one line and exit 0 for each case. `ges_recorded` reads the copied line: `grep -qE "$GES_HASHLINE [0-9a-f]{64}([^0-9a-f]|\$)" -- "$f"` over `docs/working/cycles/cycle-*.md` (`scripts/lib/git-exec-state.sh:108`). E2 test 8 (a recorded hash and no baseline → "changed: the baseline … missing") passed. E10: the digest prints `## 7c. Git exec state`.

**Evidence:** `scripts/lib/git-exec-state.sh:106-107`; `e3-accept.log`, `e2-ges-bats.log`, `e10-devcycle.log`

---

## Claim 38: skill step 0.1 PATHS line, "all eleven checks counted (the cd, the tip, PATHS' eight and the installer)", and the merge-entry GATE_CODE copy

**Location:** `skills/dev-cycle/SKILL.md:301`, `:321`, `:326-327`, `:918`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the two pinned copies and the count, under the tests that pin them. It does not establish the paste's behaviour on the host.
**Legibility-target:** for-orchestrator-synthesis

PATHS has eight entries, `… skills/dev-cycle/ devcontainer-config/cc-exit-scan.sh devcontainer-config/cc-gitdir.sh` (`:301`). 1 + 1 + 8 + 1 = 11, which matches `case "$n" in 11)` (`:321`). E6 (both GATE_CODE-copy tests) and E7 (the two paste and shape tests, including "Keep its shape: the installer runs only after all eleven checks counted") passed.

**Evidence:** `skills/dev-cycle/SKILL.md:306-326`, `:916-919`, `test/scripts/build-loop-orchestrator.bats:611-617`, `:752-757`; `e6-orch.log`, `e7-orch2.log`

---

## Claim 39: Commit 09aa2e88 message — "cc-exit-scan.sh gets an opt-in tag mode (third argument of git_exec_snapshot) … Seen-sets are keyed by context with the main context winning. Off, the launcher's records and walk are unchanged (all 217 launcher tests pass; a new test compares the two modes). GES_PERL drops … adds one entry-order record per config file (closes A13) … --git-exec-baseline accepts only an answer starting seen, [1] or keep … Size: 536"

**Location:** commit `09aa2e88`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers the message against the commit's diff and HEAD's tests. It does not establish that the 217 tests passed at 09aa2e88 itself: they were run at HEAD, and the scan changed again in 7468d58b and 721552cc.
**Legibility-target:** for-orchestrator-synthesis

At 09aa2e88 the switch was `local _snap_tagon="${3:+1}"` (`09aa2e88:devcontainer-config/cc-exit-scan.sh:979`), any non-empty third argument, which matches "opt-in … third argument". 536 is N1. For the per-config entry-order record: the hash keys `$out` by content, so one file reached in two kept contexts with the same entries gives one record (paraphrased — no quote available because this follows from the `%out` hash keying at `scripts/lib/git-exec-state.sh:55-56` rather than one line).

**Evidence:** `09aa2e88:devcontainer-config/cc-exit-scan.sh:979`, `scripts/lib/git-exec-state.sh:55-57`; N1, `e1-launcher-bats.log`, `e8-launcher-cmp.log`

---

## Claim 40: Commit 7468d58b message — "An answers-file line for the entry that does not read seen, [1] or keep now declines too: OPTION_AWK read seen and prose alike, so a prose objection there never conflicted (security 1). Tested." (and: "Tag mode now needs exactly "tags""; "The context resets after the embedded pass"; "Size: 585")

**Location:** commit `7468d58b`
**Type:** Reference / Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the decline rule for answers-file lines, the tag-mode switch at that commit, the context reset and the size. It does not establish the review findings the message cites.
**Legibility-target:** for-author

The prose case the fix targets now declines (E2 test 6; E3 entry `seen` + bare `Q-001:` → `declined:`). Other parts check out:

- The switch is `[ "${3:-}" != tags ] || _snap_tagon=1` (`7468d58b:devcontainer-config/cc-exit-scan.sh:1001`). Only "tags" enables tag mode; a misspelt word silently ran launcher mode until 721552cc.
- The reset is `_snap_tag=-` after the loop (HEAD `:1061`).
- 585 is N1.

But "a line that does not read seen, [1] or keep now declines" is broader than the code. An answers-file option that differs from the entry's reading (`[2]`, or `[1]`/`keep` against an entry `seen`) is check_answer's conflict and prints `refuse baseline:` (E3; Claim 14). Precise version: "an answers-file prose line now declines too".

**Evidence:** `7468d58b:devcontainer-config/cc-exit-scan.sh:1001`, `scripts/lib/git-exec-state.sh:143-156`, `scripts/lib/dev-cycle-read.sh:1470`; `e3-accept.log`, `e2-ges-bats.log`

---

## Claim 41: Commit 721552cc message — "ges_baseline blanks an Opened: that realday rejects before windowing the answers files, as check_answer does … Tested; the case fails without the line." / "git_exec_snapshot refuses a third argument other than "tags" (api 3). Tested." / "The skill's 7c entry puts the hash line on its own line outside any fence" / "Size: 595"

**Location:** commit `721552cc`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the four code and doc fixes and the size. It does not establish the `Host-tool-tested: no` trailer's stated host check (that needs a host).
**Legibility-target:** for-orchestrator-synthesis

E4: with `realday "$o" || o=""` deleted, test 6 fails at the `2026-13-45` case ("baseline written: 44b5…" where `declined:` was expected), so "the case fails without the line" holds. The refusal of a third argument is Claim 10 (E2 test 7, E5). The skill text is Claim 36. 595 is N1.

**Evidence:** `scripts/lib/git-exec-state.sh:155`, `devcontainer-config/cc-exit-scan.sh:1002-1003`, `skills/dev-cycle/SKILL.md:447`; `e4-norealday.log`, `e2-ges-bats.log`, `e5-tags.log`; N1

---

## Claims Requiring Attention

### Incorrect
- None.

### Stale
- **Claim 29a** (`scripts/lib/git-exec-state.sh:8-9`): the list of reader-lib names the file uses leaves out `realday` (used since 721552cc, `:155`) and `ANS_ROWS` (`:129`). Add them.

### Mostly Accurate
- **Claim 7** (`devcontainer-config/cc-exit-scan.sh:442-443`, `:491-492`): `_snap_url` and `_snap_walk_hits` say "once"; in tag mode it is once per context.
- **Claim 14** (`docs/working/research-2026-12-07-git-exec-state-c2.md:31`): "anything else prints declined" does not hold when an answers-file option conflicts with the entry. `[2]` prints `refuse baseline:`, and an entry `seen` with an answers-file `[1]`/`keep` also refuses (E3).
- **Claim 17** (`docs/working/research-2026-12-07-git-exec-state-c2.md:76`): `ges_global` re-declared 30 scan locals, not "about 35".
- **Claim 23** (`docs/working/research-2026-12-07-git-exec-state-c2.md:122`): "the scan's header now names the second consumer and the coupling". The consumer is named only in the tag-mode comment (`cc-exit-scan.sh:180-182`). The file header (`:1-6`) still names only cc-isolated.sh and "host-tools.sha256, not the boundary manifest".
- **Claim 26** (`scripts/dev-cycle.sh:91-92`): "once Q-NNN is ANSWERED seen, [1] or keep" reads as sufficient, but an entry `seen` with an answers-file `[1]`/`keep` refuses.
- **Claim 34** (`scripts/lib/git-exec-state.sh:136-139`): the outcome labels miss the conflict path. An answers-file `[2]` is "another answer" but prints `refuse`, and seen + `[1]` refuses.
- **Claim 40** (commit 7468d58b): "an answers-file line that does not read seen, [1] or keep now declines" holds for prose lines only. Option conflicts refuse.

### Unverifiable
- None.

## Goal-Alignment Note
- Success criterion (restated verbatim): a code-fact-check report saved to /workspace/.worktrees/wt-2026-12-07-git-exec-state-c2/docs/reviews/code-fact-check-report-2026-12-08-git-exec-state-c2-final3-r3.md, structured per the code-fact-check skill, with `Commit: 0db1227d` at the top.
- Answered: yes. All six focus areas were checked, with ten executions: the 217 launcher and host-tool tests, the 11 git-exec-state tests, an 8-case accept probe, the realday-removed mutation, a tag-context probe, an old-vs-new launcher record comparison, the GATE_CODE and paste tests, the reader-guard probe and the section-heading test.
- Out of scope: review artifacts under docs/reviews/ and the dispatch-1 history sections of the research doc. The host `Host-tool-tested:` check and the in-image `stat` check were also left out, because they need the host or a released image.
- Escalate: one behaviour not in either rubric. An owner who answers `seen` in the entry and `Q-NNN: [1]` (or `keep`) in an answers file gets `refuse baseline:` (check_answer's conflict row, `scripts/lib/dev-cycle-read.sh:1470`), and an answers-file `[2]` refuses rather than declines. Both fail closed, and the skill files both words as one work item. The docs that promise seen/[1]/keep acceptance, or "declined" for every other answer (Claims 14, 26, 34, 40), overstate it. This reads as amber at most, more likely a doc fix.
- Decisions I made: execution logs stay in the scratch dir, because the brief allows only this report in the repo. `**Commit:** 0db1227d` sits directly under the title, so it is "at the top" while the first heading stays `# Code Fact-Check Report`. Commit messages are verdicted against the commit's own diff where that differs from HEAD. The 217-test run is at HEAD only.
