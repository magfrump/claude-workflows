# Code Fact-Check Report

**Repository:** claude-workflows (worktree `/workspace/.worktrees/wt-2026-12-07-git-exec-state-c2`, branch `feat/git-exec-state-c2`)
**Scope:** `git diff 88bd68ab..HEAD` (commits 438d1444 and 09aa2e88; review artifacts excluded): `devcontainer-config/cc-exit-scan.sh`, `docs/working/research-2026-12-07-git-exec-state-c2.md` (sections "Dispatch 2", 5-7, the new pre-mortem, Review), `scripts/dev-cycle.sh` (header), `scripts/lib/git-exec-state.sh`, `skills/dev-cycle/SKILL.md` (7c lines), `test/scripts/git-exec-state.bats`, and both commit messages. Enclosing code read: `cc-exit-scan.sh` 120-210, 340-670, 800-1068 (every `_snap_*` unit the diff touches, whole), `scripts/lib/dev-cycle-read.sh` (`OPTION_AWK`, `ANSWER_AWK`), `cc-isolated.sh` call sites of `git_exec_snapshot`
**Commit:** 09aa2e88
**Replication:** k=1 (loop pass, decision 031)
**Checked:** 2026-12-08 (executions 2026-12-08T08:11Z to 08:17Z UTC)
**Total claims checked:** 34 (29 numbered; claim 30 split into 30a-30e)
**Summary:** 25 verified, 5 mostly accurate, 4 stale, 0 incorrect, 0 unverifiable

Hallucination-pattern log (`docs/reviews/hallucination-patterns.md`) read: its entries are test-count and `GIT_CONFIG_COUNT` patterns. The test-count pattern was checked against claims 15 and 29 ("217 tests"); the count matches (208 + 9 `@test`s, all ran). No claim matches a logged pattern.

Execution outputs (scratch dir; the brief allows writing only this report in the repo) are in `/tmp/claude-scratch-c2/2026-12-07-git-exec-state-c2/fc/`:
- `bats-ges.txt` / `bats.ts`: `timeout 900 bats test/scripts/git-exec-state.bats`, cwd the worktree, exit 0, 2026-12-08T08:11:00Z, 11/11 ok.
- `bats-launcher.txt` / `bats-launcher.ts`: `timeout 1200 bats test/cc-isolated-functions.bats test/cc-host-tool-sources.bats`, cwd the worktree, exit 0, 2026-12-08T08:13:01Z, `1..217`, 217 ok.
- `probe.1gia/` (`probe.sh`, `tagged.txt`, `kept.txt`): a temp repo with a committed `./.githooks/` set as relative `core.hooksPath`, a bare `./up.git` remote, `remote.pushDefault ../pd.git`, `branch.main.pushRemote sub/pr.git`, a worktree inside (`.worktrees/w2`) and one outside (`w3`). The scan ran in tag mode, then `GES_PERL`. Run: `timeout 120 bash probe.sh <worktree>`, cwd the probe dir, exit 0, 08:14Z.
- `probe.1gia/probe2.sh` (`probe2.out`, `tagged2.txt`, `kept2.txt`): the same repo plus a symlink in `.git/worktrees/w3/` and a bare repo with a `pre-receive` hook planted at `.worktrees/pd.git`. Exit 0, 08:15Z.
- `probe3.out`, `new-launch.txt`, `old-launch.txt`: launcher mode (two arguments) of the HEAD scan and of the 88bd68ab scan on the same repo, with an insteadOf rule, an https remote and a repeated `core.sshCommand` added. Run: `timeout 120 bash probe3.sh`, exit 0, 2026-12-08T08:16:14Z, `cmp` says the outputs are identical (63 lines each).
- `seen-awk.txt`: `GES_SEEN_AWK` built from the real `OPTION_AWK`/`ANSWER_AWK` and run on nine answers plus an entry with no answer line. Exit 0, 08:12:37Z.

---

## Claim 1: "_snap_seen (walked dirs) ... and the insteadOf pass's queues (_snap_urls/_snap_ubases, _snap_rbases/_snap_rpfx, _snap_hit_t/_snap_hit_b, _snap_rwseen, _snap_k, ...)"

**Location:** `devcontainer-config/cc-exit-scan.sh:163-169`
**Type:** Staleness / Architectural
**Verdict:** Stale
**Confidence:** High
**Verification mode:** static
**Scope:** Covers whether the header's list of shared `git_exec_snapshot` locals matches the locals the helpers now read. It does not establish that any caller is missing a declaration: `ges_global` declares the two new queue arrays it needs.
**Legibility-target:** for-author

The diff adds five locals that the helpers share through dynamic scoping, and the header list does not name them. The new declarations:

```bash
# devcontainer-config/cc-exit-scan.sh:979,983
  local _snap_tagon="${3:+1}" _snap_tag=- _snap_q
  local -a _snap_hit_t=() _snap_hit_b=() _snap_hit_g=() _snap_utags=() _snap_ntags=()
```

The helpers read them, for example `_snap_add` at `:192` (`if [ -n "$_snap_tagon" ]; then _snap+="$1"$'\t'"$_snap_tag"...`) and `_snap_url` at `:442` (`_snap_utags+=("$_snap_tag")`). The list also calls `_snap_seen` "walked dirs", but it now holds the URL and rewrite keys too, which moved out of `_snap_rwseen` (`:441` `_snap_once "u:$_snap_k"`, `:494` `_snap_once "t:$_snap_k"`). Only `r:` keys stay in `_snap_rwseen` (`:450`). The tag-mode block at `:187-188` asks a reader to mirror a rename in `ges_global`, and this list is where they would find the names.

**Evidence:** `devcontainer-config/cc-exit-scan.sh:163-169`, `:190-200`, `:439-453`, `:488-497`, `:977-985`; `scripts/lib/git-exec-state.sh:22-34`

---

## Claim 2: "Tag mode (git_exec_snapshot's third argument; the dev-cycle digest's section 7c, scripts/lib/git-exec-state.sh, is its one user, and the launcher never sets it)"

**Location:** `devcontainer-config/cc-exit-scan.sh:178-179`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers every `git_exec_snapshot` call in `devcontainer-config/` and `scripts/`. It does not establish anything about callers outside this repo.
**Legibility-target:** for-orchestrator-synthesis

The launcher calls pass two arguments: `cc-isolated.sh:938` `git_before="$(git_exec_snapshot "$ws" "$lws" 2>"$snap_err")"` and `cc-exit-scan.sh:1315` `after="$(git_exec_snapshot "$ws" "$lws" 2>"$errf")"`. The only three-argument call is the lib's: `scripts/lib/git-exec-state.sh:75` `git_exec_snapshot "$ws" "$ws" tags`. `ges_global` sets `_snap_tagon=1` itself (`:24`) but does not call `git_exec_snapshot`. The test at `test/scripts/git-exec-state.bats:132-140` also uses the third argument; that is test code, not a user.

**Evidence:** `devcontainer-config/cc-isolated.sh:938`, `devcontainer-config/cc-exit-scan.sh:1315`, `scripts/lib/git-exec-state.sh:24,75`

---

## Claim 3: "every record ends with one more field, its context: "-", or the private git dir (%q) of the linked worktree ... A C record also gets, before that, its entry's position in its file"

**Location:** `devcontainer-config/cc-exit-scan.sh:180-183`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the record shapes in tag mode: every record passes through `_snap_add`, and C records carry their position. It does not establish the shape of `ges_global`'s records beyond their always-"-" context.
**Legibility-target:** for-orchestrator-synthesis

Every `_snap+=` in the scan now goes through `_snap_add` (grep: no other `_snap+=`). For C records the position is appended before the tag: `:517-519` `rec="C"$'\t'...; n=$((n + 1)); [ -z "$_snap_tagon" ] || rec+=$'\t'"$n"; _snap_add "$rec"`. In the probe, C records end in a position and a tag (`C	.../.git/config	remote.pushdefault ../pd.git	8	-`) and worktree records end in the private dir (`F	commondir-file	.../.git/worktrees/w2/commondir	file 644 340ddcb67a6204f7	.../.git/worktrees/w2`). `GES_PERL` dies on any other shape (`die "an unknown record\n" unless ... @f == 5 ...`), and it did not die.

**Evidence:** `devcontainer-config/cc-exit-scan.sh:190-193`, `:499-552`; `/tmp/claude-scratch-c2/2026-12-07-git-exec-state-c2/fc/probe.1gia/tagged.txt`, `/tmp/claude-scratch-c2/2026-12-07-git-exec-state-c2/fc/probe.1gia/tagged2.txt`

---

## Claim 4: "What the main context reached is never walked again in a worktree's (_snap_once)"

**Location:** `devcontainer-config/cc-exit-scan.sh:183-184`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the walk guards: `h:`, `c:`, `n:`, `g:`, `u:` and `t:` keys go through `_snap_once`, which refuses a key marked in context "-". It does not cover the entry record a walk emits before its guard. `_snap_hooks` writes its `hooksdir` F record and `_snap_remote` its `remote` F record before `_snap_once` is checked, so a worktree context repeats those single records for resources main already reached (they are identical once the tag is stripped, and dedupe). `r:` rule keys stay context-free in `_snap_rwseen`.
**Legibility-target:** for-orchestrator-synthesis

```bash
# devcontainer-config/cc-exit-scan.sh:197-200
_snap_once() {
  [ -z "${_snap_seen["-|$1"]:-}" ] && [ -z "${_snap_seen["$_snap_tag|$1"]:-}" ] || return 1
  _snap_seen["$_snap_tag|$1"]=1
}
```

Callers: `_snap_hooks :359`, `_snap_url :441`, `_snap_walk_hits :494`, `_snap_config :506`, `_snap_nested :879`, `_snap_gitdir :896`. In `_snap_hooks` the guard comes after `_snap_file hooksdir "$d"` (`:355-359`), so the entry record is emitted again under the worktree tag. That is what the Scope field's residue describes.

**Evidence:** `devcontainer-config/cc-exit-scan.sh:197-200`, `:353-365`, `:392-415`, `:439-453`, `:488-497`, `:500-507`, `:875-896`

---

## Claim 5: "a worktree's context covers the nested walk of its private dir and the embedded-repo pass for a .git naming it, with the remotes they queue"

**Location:** `devcontainer-config/cc-exit-scan.sh:184-186`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers where `_snap_tag` is set (nested walk, embedded loop, the names queue and the rewrite hits) and that the probe's worktree records carry the worktree tag. It does not establish behaviour for worktrees of other repositories whose private dirs sit outside the checkout.
**Legibility-target:** for-orchestrator-synthesis

The tag is set in four places and nowhere else (grep of `_snap_tag=`):
- `_snap_nested`, as a local: `:884` `if [ -n "${2:-}" ] && [ -n "$_snap_tagon" ]; then f="${g#"$real"/}"; _snap_tag="$(printf '%q' "$real/${f%%/*}")"; fi`, called with `tag` only for `$real/worktrees` (`:958`).
- The embedded loop: `:1028-1029` `_snap_tag=-; _snap_q="${g%/*}"; if [ -n "$_snap_tagon" ] && [ -n "$g" ] && [ "${_snap_q##*/}" = worktrees ]; then _snap_tag="$(printf '%q' "$g")"; fi`, set before `_snap_dotgit`, `_snap_host_config` and `_snap_entry_hooks` (`:1030-1034`).
- The names queue: `:1046` `_snap_tag="${_snap_ntags[$i]}"`.
- The rewrite hits, as a local: `:493` `_snap_tag="${_snap_hit_g[h]}"`.

Queued names and URLs record the tag current when they were queued (`:442`, `:535`, `:827`), and a rewrite hit takes the URL's tag (`:480`). In the probe, the remotes queued from w2's embedded pass (`W	remote	../pd.git`, `F	remote	.../.worktrees/w2/sub/pr.git	missing`) carry w2's tag.

**Evidence:** `devcontainer-config/cc-exit-scan.sh:439-497`, `:532-536`, `:813-837`, `:875-887`, `:1021-1064`; `/tmp/claude-scratch-c2/2026-12-07-git-exec-state-c2/fc/probe.1gia/tagged.txt`

---

## Claim 6: "Off, the records and the walk are as before." (with the brief's details: `_snap_tag` always "-", u:/t: keys moved to `_snap_seen`, the dotgit target computed before `_snap_dotgit`)

**Location:** `devcontainer-config/cc-exit-scan.sh:186`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers launcher-mode output on the probe repo (HEAD scan vs the 88bd68ab scan, byte-identical) and the 217 launcher and host-tool tests. Statically it also covers that every `_snap_tag` assignment is "-" when tag mode is off, and that the reordered embedded loop changes no record (records print only when rc=0, sorted). It does not establish identical temp-file names: `${#_snap_seen[@]}` now counts u:/t: keys too, which changes the names but not their uniqueness or any output.
**Legibility-target:** for-orchestrator-synthesis

With tag mode off, the embedded loop sets `_snap_tag=-` (`:1028`), the nested-walk assignment is guarded by `_snap_tagon` (`:884`), and the queue tags (`:1046`, `:493`) can only copy values pushed while the tag was "-". So every `_snap_once` key is `-|<key>`, one per resource, the same as the old seen-sets. The u:/t: prefixes cannot collide with the h:/c:/n:/g: keys. The reorder moves `_snap_dotgit_target`/`_snap_container_target` before `_snap_dotgit "$f"` (`:1024-1030`). Either failure breaks with rc=1, and so would `_snap_dotgit`'s own call to `_snap_dotgit_target` in the old order, so no output differs. Executed: `cmp new-launch.txt old-launch.txt` reports identical output (63 lines). The 217 tests in `cc-isolated-functions.bats` and `cc-host-tool-sources.bats` pass.

**Evidence:** `devcontainer-config/cc-exit-scan.sh:977-1068`; `/tmp/claude-scratch-c2/2026-12-07-git-exec-state-c2/fc/probe3.out`, `/tmp/claude-scratch-c2/2026-12-07-git-exec-state-c2/fc/new-launch.txt`, `/tmp/claude-scratch-c2/2026-12-07-git-exec-state-c2/fc/old-launch.txt`, `/tmp/claude-scratch-c2/2026-12-07-git-exec-state-c2/fc/bats-launcher.txt`

---

## Claim 7: "That lib's ges_global also calls _snap_config and _snap_opt itself, declaring the locals they read"

**Location:** `devcontainer-config/cc-exit-scan.sh:187-188`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the locals that `_snap_config` and its callees (`_snap_url`, `_snap_rule`, `_snap_hooks`, `_snap_remote`, `_snap_file`) read. `ges_global` declares the new `_snap_tagon`, `_snap_tag`, `_snap_utags` and `_snap_ntags`, but not `_snap_hit_g` or `_snap_q`, which only `git_exec_snapshot`'s own loop reads. It does not establish that a remote walked from a global config reaches no helper outside that set.
**Legibility-target:** for-orchestrator-synthesis

`scripts/lib/git-exec-state.sh:24` declares `local _snap_tagon=1 _snap_tag=-`, and `:26` adds `_snap_utags=() _snap_ntags=()`. `ges_global` calls only `_snap_opt` and `_snap_config` (`:28-32`), which never touch `_snap_hit_g` (written only in `_snap_match`, `:480`).

**Evidence:** `scripts/lib/git-exec-state.sh:21-34`; `devcontainer-config/cc-exit-scan.sh:470-484`, `:499-552`

---

## Claim 8: "_snap_once <key>: 0, marking <key> as walked in this context, when neither the main context nor this one walked it yet; else 1."

**Location:** `devcontainer-config/cc-exit-scan.sh:195-196`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the function body. Callers are covered in claim 4.
**Legibility-target:** for-orchestrator-synthesis

The body is quoted in claim 4 (`:197-200`): it returns 1 when `-|key` or `<tag>|key` is set, else it sets `<tag>|key` and returns 0.

**Evidence:** `devcontainer-config/cc-exit-scan.sh:195-200`

---

## Claim 9: "each git dir is walked in the context of the linked worktree it sits in: <real>/<first part>" and (brief claim 3) the nested walk and the embedded loop give the same tag string for the same worktree

**Location:** `devcontainer-config/cc-exit-scan.sh:873-874` (with `:884`, `:1027-1029`)
**Type:** Behavioral / Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the case where the worktree's `.git` file names the private dir that `_snap_nested` lists: both sides resolve it with `pwd -P` and `%q` it, and the strings match in the probe. It does not cover a `.git` naming a private dir under a `worktrees/` dir that no nested walk lists, such as another repository's worktree. That gets an embedded-loop tag with no matching nested-walk records, which only affects whether its records drop.
**Legibility-target:** for-orchestrator-synthesis

Nested walk: `real="$(cd "$d" 2>/dev/null && pwd -P)"` (`:878`), then the tag is `printf '%q' "$real/${f%%/*}"`, where `f` is the git dir relative to `real` (`:884`). Embedded loop: `g` comes from `_snap_dotgit_target`, which ends in `(cd "$g" 2>/dev/null && pwd -P)` (`:853`), and the tag is `printf '%q' "$g"` (`:1029`). In the probe, w2's `commondir-file` record (nested walk) and its `dotgit` record (embedded loop) both carry `.../repo/.git/worktrees/w2`.

**Evidence:** `devcontainer-config/cc-exit-scan.sh:839-854`, `:875-887`, `:1021-1036`; `/tmp/claude-scratch-c2/2026-12-07-git-exec-state-c2/fc/probe.1gia/tagged.txt`

---

## Claim 10: "about 60 changed lines in the scan; launcher output and walk unchanged with the flag off (tested by comparing the two modes)"

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:23`
**Type:** Configuration / Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the line count and the meaning of the parenthetical test. It does not re-establish the "unchanged" conclusion, which claim 6 verifies by other means.
**Legibility-target:** for-author

`git diff --numstat main...HEAD -- devcontainer-config/cc-exit-scan.sh` gives `62	34`: 62 added lines, 96 changed. "About 60" fits the additions only. The cited test (`test/scripts/git-exec-state.bats:132-140`) compares tag mode stripped of its two fields with launcher mode, both from the HEAD scan:

```bash
# test/scripts/git-exec-state.bats:136-138
    plain="$(git_exec_snapshot "$R" "$R")"; tagged="$(git_exec_snapshot "$R" "$R" tags)"
    ...
    run diff <(printf '%s\n' "$plain") <(printf '%s\n' "$tagged" | awk -F'\t' -v OFS='\t' '{ NF--; if ($1 == "C") NF--; print }' | LC_ALL=C sort -u)
```

That shows tagging only adds fields. It does not show that flag-off output is unchanged from before. The evidence for that is the 217 unchanged launcher tests, which pre-mortem item 1 cites, and claim 6's old-vs-new run. A more precise version would say "62 added lines; unchanged with the flag off (the launcher tests), and tag mode only adds fields (a test compares the two modes)".

**Evidence:** `docs/working/research-2026-12-07-git-exec-state-c2.md:23`; `test/scripts/git-exec-state.bats:132-140`; `/tmp/claude-scratch-c2/2026-12-07-git-exec-state-c2/fc/probe3.out`

---

## Claim 11: "for each worktree context P whose records under P are only `P/commondir` holding `../..`, `P/hooks` missing and other missing hooks dirs, with at most one `.git` naming P, drop that context's records under P or under the `.git`'s working tree"

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:27`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** The verdict and its two imprecisions are the same as claim 22 (the lib's comment for the same rule). See claim 22 for the evidence. Not established: the same as claim 22.
**Legibility-target:** for-author

The rule is right, and so is the outcome on a standard worktree (claim 22). There are two imprecisions. (a) "Under the working tree" is a string-prefix test: a record path like `.../.worktrees/w2/../pd.git`, which is physically outside W, is dropped. (b) "At most one `.git` naming P" is checked as at most one `dotgit` record in P's context, whatever it names. See claim 22.

**Evidence:** `docs/working/research-2026-12-07-git-exec-state-c2.md:27`; `scripts/lib/git-exec-state.sh:51-59` (the GES_PERL body)

---

## Claim 12: "`ges_baseline` keeps `check_answer` for the entry's validity ... reads the answer line with `ANSWER_AWK` whose option function also maps a leading `seen` to keep ... Anything else, `drop`, `[3]`, prose and an ANSWERED entry with no answer line included, prints `declined: ...; revert or explain the change`"

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:31`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the accept/decline split for the answers tested (seen, "Seen, thanks", `**seen**`, seenx, [1], keep, drop, [3], prose, no answer line). Bare `1` and `1.` are accepted too, as option [1] under the shared `OPTION_AWK` rule ("[1], 1 or keep"). It does not establish behaviour when the entry appears in both questions files with different answers (the first file's answer wins, `:146`).
**Legibility-target:** for-orchestrator-synthesis

`scripts/lib/git-exec-state.sh:138` passes `keep/done/drop/unrecognized` through to the answer read, and `:148` declines unless `w == keep`. `seen-awk.txt`: `seen => keep`, `Seen, thanks => keep`, `seenx => unrecognized`, `drop => drop`, `[3] => done`, `no, find out => unrecognized`, `no-answer-line => unrecognized`. bats test 6 ("only an answer starting seen, [1] or keep accepts the state") passes.

**Evidence:** `scripts/lib/git-exec-state.sh:127-158`; `scripts/lib/dev-cycle-read.sh:1168-1225`; `/tmp/claude-scratch-c2/2026-12-07-git-exec-state-c2/fc/seen-awk.txt`, `/tmp/claude-scratch-c2/2026-12-07-git-exec-state-c2/fc/bats-ges.txt`

---

## Claim 13: "The unit entered the loop at 399 code lines (dispatch 1) ... 536 against main ... the upper part alone stays near 420, so the split does not bring either part under the entry cap"

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:35`
**Type:** Configuration
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the three counts under pr-prep step 1a's command (`git diff --numstat "$BASE"...HEAD -- ':(top)' ':(top,exclude)docs/' ':(top,exclude)runs/' ':(top,exclude,glob)test/skills/*/output/**'`, base `main`, merge base e9e38cce). It does not establish which commit the loop's entry count was taken at.
**Legibility-target:** for-author

536 at HEAD is exact. At a0585514, the commit pass 1 reviewed, the command gives 400, not 399 (a7bc088a gives 468). Unit B is everything except `cc-exit-scan.sh` and the 9-line tag-mode test. The repo minus the scan is 440 lines, so unit B is about 431, not "near 420". The conclusion holds: both counts are over the ~400 entry cap.

**Evidence:** `docs/working/research-2026-12-07-git-exec-state-c2.md:35`; `workflows/pr-prep.md` (step 1a command); `test/scripts/git-exec-state.bats:132-140`

---

## Claim 14: "Hooks or remotes main's own config reaches inside a loop worktree are in main's context and stay (tested: an absolute hooksPath through an include, a bare remote)"

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:75`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the two bats cases named. It does not cover a non-bare repo remote inside a worktree, which would also add a second `dotgit` record to the worktree's context and keep it (an over-report).
**Legibility-target:** for-orchestrator-synthesis

The cases are `'in/h/pre-commit|... git config include.path hp.cfg && git config --file .git/hp.cfg core.hooksPath "$PWD/.worktrees/in/h" ...'` and `'in/u.git/hooks|git init -q --bare .worktrees/in/u.git && git remote add u ./.worktrees/in/u.git'` in test 2, which passes. Statically: main's `_snap_once` keys (`-|h:...`) keep the hook files in context "-", so the drop at `GES_PERL`'s `next if exists $drop{$t}` (only the worktree's tag) does not touch them.

**Evidence:** `test/scripts/git-exec-state.bats:69-72`; `scripts/lib/git-exec-state.sh:58-59`; `/tmp/claude-scratch-c2/2026-12-07-git-exec-state-c2/fc/bats-ges.txt`

---

## Claim 15: "Tested: the 217 launcher and host-tool tests pass unchanged, and tag-mode records with the two fields stripped equal launcher-mode records."

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:97`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the 217 tests (`cc-isolated-functions.bats` 208 + `cc-host-tool-sources.bats` 9) and bats test 7's fixture. In general, stripped tag-mode output can be a superset of launcher output: a resource a worktree context walks first is walked again by main. That only adds duplicates when the re-walk is context-independent, which holds for the fixture. The claim does not establish equality for every repo layout.
**Legibility-target:** for-orchestrator-synthesis

`bats-launcher.txt`: `1..217`, 217 `ok`, exit 0. `bats-ges.txt`: `ok 7 tag mode only adds fields: untagged, its records are the launcher's`.

**Evidence:** `/tmp/claude-scratch-c2/2026-12-07-git-exec-state-c2/fc/bats-launcher.txt`, `/tmp/claude-scratch-c2/2026-12-07-git-exec-state-c2/fc/bats-ges.txt`; `test/scripts/git-exec-state.bats:132-140`

---

## Claim 16: "anything else there (a hooks dir, config.worktree, a link, a second `.git` naming it) keeps them all. Tested."

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:98`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers all four plant kinds. The behaviour holds for each (link by this report's probe, the rest by bats test 2). It does not establish that the suite tests the link case.
**Legibility-target:** for-author

Test 2 covers a hooks dir (`'+ hook .../.git/worktrees/in/hooks/x|mkdir .git/worktrees/in/hooks && ...'`), config.worktree (`'+ a.b #|git config --file .git/worktrees/lw/config.worktree a.b c'`) and a second `.git` (`'x/.git  file|mkdir x && cp .worktrees/in/.git x/.git'`). No bats case plants a link in a private dir (grep of `ln -s` in the file finds only `.git/hooks/pre-push` and `.githooks`). This report's probe2 did: a symlink at `.git/worktrees/w3/lnk` kept w3's records (`kept2.txt` holds `F	commondir-file	.../worktrees/w3/commondir` and `F	link	.../worktrees/w3/lnk	link -> #...`). So "Tested" is true for three of the four.

**Evidence:** `test/scripts/git-exec-state.bats:47-82`; `/tmp/claude-scratch-c2/2026-12-07-git-exec-state-c2/fc/probe.1gia/kept2.txt`

---

## Claim 17: "main wins in `_snap_once`, and a main walk after a worktree's walks it again; the remote queues carry the context of the URL that queued them"

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:99`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers `_snap_once` and the tag carriage in `_snap_url`/`_snap_match`/`_snap_walk_hits` and the names queue. It does not cover `r:` rules, which stay context-free in `_snap_rwseen` and emit no records themselves.
**Legibility-target:** for-orchestrator-synthesis

`_snap_once` checks only `-|key` and its own context (`:198`), so a worktree's earlier mark does not block main. The tags are carried as `_snap_utags+=("$_snap_tag")` (`:442`), `_snap_hit_g+=("${_snap_utags[ui]}")` (`:480`) and `_snap_tag="${_snap_hit_g[h]}"` (`:493`).

**Evidence:** `devcontainer-config/cc-exit-scan.sh:197-200`, `:439-497`, `:1041-1064`

---

## Claim 18: "a non-plain path context is never dropped"

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:101`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers `GES_PERL`'s candidate filter. It does not establish anything about a plain-byte path that a session chose.
**Legibility-target:** for-orchestrator-synthesis

`scripts/lib/git-exec-state.sh:51` `for my $p (grep { $_ ne "-" && m{\A/[A-Za-z0-9._/-]+\z} } keys %by)`: only plain contexts become drop candidates, and `%drop` is filled only inside that loop (`:57`).

**Evidence:** `scripts/lib/git-exec-state.sh:51-57`

---

## Claim 19: "## Remaining Must Address — A4/A12, the baseline's answer rule (section 4's question). A13, entry order and count not compared (residuals), needs a host-tool edit."

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:148-154`
**Type:** Staleness
**Verdict:** Stale
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the A4/A12 and A13 bullets (and "The last fix batch is unreviewed", which this pass now reviews). It does not assess A5 or A7.
**Legibility-target:** for-author

These bullets are dispatch 1's escalation state and still read as open items. Dispatch 2 closes them, as the same doc says: `:27` "...into one `entry-order` record (closes A13)", and `:31` "...a word of its own (closes A4 and A12)". The code does it: `scripts/lib/git-exec-state.sh:69` emits `F	entry-order` per config file, and `:148` declines non-seen answers. Section 4, which the A4/A12 bullet points to, is now "Decided by the owner, Q-434 [2]". `:15` says the dispatch-1 text that the redesign replaces "is cut", but this list was not cut or marked historical.

**Evidence:** `docs/working/research-2026-12-07-git-exec-state-c2.md:15,27,31,148-154`; `scripts/lib/git-exec-state.sh:69,148`

---

## Claim 20: "--git-exec-baseline write section 7c's baseline ... once Q-NNN is ANSWERED seen, [1] or keep on the default branch with the current hash. One line, exit 0: "baseline written: HASH", "changed again: ...", "declined: ..." or "refuse baseline: WHY"."

**Location:** `scripts/dev-cycle.sh:91-92`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the four output prefixes and the accept rule (bare `1` is accepted as option [1], as in claim 12). It does not cover exit status 1 for bad usage, which the header lists separately at `:111`.
**Legibility-target:** for-orchestrator-synthesis

`ges_baseline` prints exactly these prefixes (`scripts/lib/git-exec-state.sh:134`, `:148`, `:154`, `:157`), and `ges_run` prefixes a death with `refuse baseline: the state was NOT checked:` (`:160`). `dev-cycle.sh:238` `ges_run ges_baseline "${CHECK_ARGS[0]}"; exit`. bats tests 6 and 8 pass.

**Evidence:** `scripts/dev-cycle.sh:91-92,236-238`; `scripts/lib/git-exec-state.sh:134-162`; `/tmp/claude-scratch-c2/2026-12-07-git-exec-state-c2/fc/bats-ges.txt`

---

## Claim 21: "git_exec_snapshot of the main checkout in tag mode ... standard worktrees dropped by the scan's tags ... uses check_answer, ANSWER_AWK, main_entry, FENCE_AWK, rawfile and MAIN_SHA (dev-cycle-read.sh)"

**Location:** `scripts/lib/git-exec-state.sh:4-9`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the tag-mode call and that the six names exist in `dev-cycle-read.sh`, which `dev-cycle.sh` sources (`:126`) before the lib (`:235`). It does not re-check the H1/H2 claims carried over from dispatch 1.
**Legibility-target:** for-orchestrator-synthesis

The call is `:75` `git_exec_snapshot "$ws" "$ws" tags`. The names are defined in `dev-cycle-read.sh`: `rawfile` (`:162`), `FENCE_AWK` (`:288`), `MAIN_SHA` (`:376`), `main_entry` (`:393`), `ANSWER_AWK` (`:1185`), `check_answer` (`:1406`). The order matters for `ANSWER_AWK`: `GES_SEEN_AWK` expands it when the lib is sourced (`:130`). Sourcing the lib without it under `set -u` fails with `ANSWER_AWK: unbound variable`, which the probe hit. dev-cycle.sh's order avoids that.

**Evidence:** `scripts/lib/git-exec-state.sh:4-9,75,130`; `scripts/dev-cycle.sh:126,235`; `scripts/lib/dev-cycle-read.sh:162,288,376,393,1185,1406`

---

## Claim 22: "A worktree context P ... is in git's layout when, under P, it reached only P/commondir holding "../..", P/hooks missing and other missing hooks dirs, and at most one .git file (W/.git) names it: then its records under P or W go (a loop worktree's own files)."

**Location:** `scripts/lib/git-exec-state.sh:38-40`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the drop rule (`:51-59`) and what a standard worktree context emits. The probe's inside and outside worktrees, with relative hooksPath and path-named remotes, drop completely, and no worktree path reaches `kept.txt`. It does not establish that every dropped record is "a loop worktree's own file" (imprecision (a) below), and it does not establish behaviour for worktrees with initialised submodules (`P/modules/...` makes P odd, so they over-report).
**Legibility-target:** for-author

The tested outcome matches. probe.sh's worktree contexts emitted only `P/commondir` (`file 644 340ddcb67a6204f7`, the hash of `../..\n`), `P/hooks missing` and `P/./.githooks/ missing` under P, plus records under W, and `kept.txt` holds none of them. probe2 shows the keep rules work: a link under P kept w3's records. There are two imprecisions:

(a) "Under W" is a string-prefix test, `index($x, "$drop{$t}/") == 0` (`:59`), on the path as recorded. The scan records a relative remote as `$base/$p` without normalising (`cc-exit-scan.sh:404`), so `remote.pushDefault ../pd.git` in w2's context gives `F	remote	.../.worktrees/w2/../pd.git	dir 755`. That path is physically `.worktrees/pd.git`, outside W, yet it is dropped. In probe2, a planted bare repo there kept its `hooks/pre-receive`, `hooksdir` and `config` records, which are recorded under the real path, so the plant still shows. Only the `remote` F record is lost.

(b) "At most one .git file names it" is checked as `if ($f->[0] eq "F" && $f->[1] eq "dotgit") { push @d, $x; next }` (`:53`), which counts every `dotgit` record in P's context, whatever it names, and takes W from the first (`:57`). A non-bare repo remote walked in P's context adds a second one and keeps the worktree (an over-report, never a hide).

**Evidence:** `scripts/lib/git-exec-state.sh:38-40,49-59`; `devcontainer-config/cc-exit-scan.sh:392-415`; `/tmp/claude-scratch-c2/2026-12-07-git-exec-state-c2/fc/probe.1gia/tagged.txt`, `/tmp/claude-scratch-c2/2026-12-07-git-exec-state-c2/fc/probe.1gia/kept.txt`, `/tmp/claude-scratch-c2/2026-12-07-git-exec-state-c2/fc/probe.1gia/tagged2.txt`, `/tmp/claude-scratch-c2/2026-12-07-git-exec-state-c2/fc/probe.1gia/kept2.txt`

---

## Claim 23: "Each config file's entries, in their order, data-only keys left out, become an entry-order record."

**Location:** `scripts/lib/git-exec-state.sh:41`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers kept (not dropped) contexts. The record is keyed per (context, file) and deduped once the tag is stripped, and a repeated `git config --add` changes it (test 5). It does not establish that two contexts reading the same file always produce the same sequence (they do when it is read once per context, as here).
**Legibility-target:** for-orchestrator-synthesis

`:60` `if ($f->[0] eq "C") { my $n = pop @$f; $seq{"$t\t$x"}{$n} = $f->[2] unless $f->[2] =~ /\A(?:$data) /;`. Then `:69` `$out{"F\tentry-order\t$cf\t" . hn(join("\n", map { $q->{$_} } sort { $a <=> $b } keys %$q))} = 1`. The position `n` counts entries of one `git config --file ... --no-includes --list` read in file order (`cc-exit-scan.sh:508-519`). The probe emits one entry-order record each for `.git/config` and `up.git/config`, and bats test 5 ("a repeated entry ... is a change") passes. Dropped contexts never reach `%seq`, because the `next` at `:59` comes first.

**Evidence:** `scripts/lib/git-exec-state.sh:58-69`; `devcontainer-config/cc-exit-scan.sh:500-519`; `/tmp/claude-scratch-c2/2026-12-07-git-exec-state-c2/fc/probe.1gia/kept.txt`, `/tmp/claude-scratch-c2/2026-12-07-git-exec-state-c2/fc/bats-ges.txt`

---

## Claim 24: "Values, URL-like key parts, W paths, link targets, any /-segment with an @ and missing remote paths become #hash."

**Location:** `scripts/lib/git-exec-state.sh:41-42`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers each listed transform in the GES_PERL body (bats test 4 exercises the userinfo, the spaces-in-userinfo and the missing-remote-token cases). It does not establish that a token in an existing made-local path without an `@` is hashed; the research residuals say it is not.
**Legibility-target:** for-orchestrator-synthesis

The transforms in the GES_PERL body:
- C values: `:63` `$f->[2] = "$k " . hn($v);`
- URL-like key parts: `:62` `nm($u)`, or `hn($k)`
- W paths: `:64` `elsif ($f->[0] eq "W") { $f->[2] = hn($f->[2]) }`
- Link targets: `:65` `s/\Alink -> (.*) (...)\z/"link -> " . hn($1) . " $2"/se`
- Missing remotes: `:67` `$f->[2] = hn($f->[2]) if $f->[1] eq "remote" && $f->[3] eq "missing";`
- `@` segments: `:70` `s{[^/\t]*\@[^/\t]*}{hn($&)}ge`

**Evidence:** `scripts/lib/git-exec-state.sh:58-70`; `test/scripts/git-exec-state.bats:99-109`

---

## Claim 25: "ANSWER_AWK with one more word: an answer starting "seen" (the fyi answer) reads as keep, by the option rule's word test." (and `GES_SEEN_AWK` built by `${ANSWER_AWK/function option(/function option0(}`)

**Location:** `scripts/lib/git-exec-state.sh:127-130`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the substitution (one occurrence in, one renamed out, the new `option` wrapping `option0`) and the awk program's validity on ten inputs. It does not establish behaviour if `OPTION_AWK` ever gains a second `function option(` text.
**Legibility-target:** for-orchestrator-synthesis

`seen-awk.txt` gives `occurrences in ANSWER_AWK: 1`, `in GES_SEEN_AWK: option(=1 option0(=1`, and the program ran (exit 0), mapping `seen`, `Seen, thanks` and `**seen**` to keep and `seenx` to unrecognized. That is the word test: `"keep" substr(s, 5)` makes `seenx` into `keepx`, which `OPTION_AWK`'s follow-character test rejects (`dev-cycle-read.sh:1175-1178`). Bash `${var/pat/rep}` replaces only the first match, and the pattern has no extglob operator.

**Evidence:** `scripts/lib/git-exec-state.sh:127-130`; `scripts/lib/dev-cycle-read.sh:1168-1185`; `/tmp/claude-scratch-c2/2026-12-07-git-exec-state-c2/fc/seen-awk.txt`

---

## Claim 26: "ges_baseline ID DIR: write the baseline only when entry ID is ANSWERED on main's commit ..., its answer starts seen, [1] or keep (Q-434 [2]), and its one hash line is the current hash. One line, exit 0: written, changed again, declined (another answer), or refuse (a fault or an entry not ready)."

**Location:** `scripts/lib/git-exec-state.sh:131-133`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the function body `:135-158` and bats tests 6 and 8. Bare `1` is accepted as option [1] (claim 12). It does not establish the check order beyond what the code shows: a declined answer is reported before hash-line faults.
**Legibility-target:** for-orchestrator-synthesis

The body is read whole (`:135-158`). Each path prints one line and returns: refusals at `:139-140,145,150-153,155-156`, declined at `:148`, changed again at `:154`, written at `:157`. Tests 6 and 8 pass.

**Evidence:** `scripts/lib/git-exec-state.sh:131-158`; `/tmp/claude-scratch-c2/2026-12-07-git-exec-state-c2/fc/bats-ges.txt`

---

## Claim 27: "if the newest entry carrying its `Git exec state hash:` line is ANSWERED on main, run `dev-cycle.sh --git-exec-baseline Q-NNN` ... (one answer line, exit 0). ... (the owner accepts with `seen`); a `refuse baseline:` line is an agent work item, and `declined:` one to revert or explain the change in a new entry."

**Location:** `skills/dev-cycle/SKILL.md:446-447`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the code facts in the lines: the outputs are one line, exit 0, `seen` accepts, and `declined:`/`refuse baseline:` exist. The rest is instruction to the loop, not a checkable claim about code.
**Legibility-target:** for-orchestrator-synthesis

The supporting code is in claims 20 and 26: `declined: $1's answer does not start seen...` at `scripts/lib/git-exec-state.sh:148`, and `refuse baseline: ` at `:134`.

**Evidence:** `skills/dev-cycle/SKILL.md:446-447`; `scripts/lib/git-exec-state.sh:134-158`

---

## Claim 28: "@test "tag mode only adds fields: untagged, its records are the launcher's""

**Location:** `test/scripts/git-exec-state.bats:132`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the fixture (a remote, a relative hooksPath, two linked worktrees). The general caveat is in claim 15.
**Legibility-target:** for-orchestrator-synthesis

The test passes (`ok 7`), and it asserts that some records carry the worktree tag (`*"	$R/.git/worktrees/in"*`), so the check is not vacuous.

**Evidence:** `test/scripts/git-exec-state.bats:132-140`; `/tmp/claude-scratch-c2/2026-12-07-git-exec-state-c2/fc/bats-ges.txt`

---

## Claim 29: Commit 09aa2e88: "Off, the launcher's records and walk are unchanged (all 217 launcher tests pass; a new test compares the two modes)" ... "Size: 536 code lines against main"

**Location:** `09aa2e88` (commit message)
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the count of 217, the pass result and 536. Claim 10 notes that the two-mode test supports "tag mode only adds fields" rather than "unchanged". It does not cover the commit's `Host-tool-tested: no` (no host run, as the commit says).
**Legibility-target:** for-orchestrator-synthesis

217 tests ran and passed (`bats-launcher.txt`), and 536 is reproduced (claim 13). The other bullets are covered by claims 12, 22 and 23.

**Evidence:** `/tmp/claude-scratch-c2/2026-12-07-git-exec-state-c2/fc/bats-launcher.txt`; `scripts/lib/git-exec-state.sh:38-70`

---

## Claim 30a: Commit 438d1444: "A14: the record @ rule now takes the whole /-segment, spaces included"

**Location:** `438d1444` (commit message)
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers HEAD's record rule. It does not cover the reasons rule (`sed -E 's#[^/]*@[^/]*#(hidden)#g'` at `:76`, which is also whole-segment).
**Legibility-target:** for-orchestrator-synthesis

HEAD: `scripts/lib/git-exec-state.sh:70` `s{[^/\t]*\@[^/\t]*}{hn($&)}ge`, which has no space in the excluded class. Test 4 uses `'https://u:SECRET1 x@h/r'` and passes.

**Evidence:** `scripts/lib/git-exec-state.sh:70,76`; `test/scripts/git-exec-state.bats:99-109`

---

## Claim 30b: Commit 438d1444: "A15: hooks are dropped by relative core.hooksPath only when no config sets an absolute one (fail closed)"

**Location:** `438d1444` (commit message)
**Type:** Staleness
**Verdict:** Stale
**Confidence:** High
**Verification mode:** static
**Scope:** Covers whether HEAD has a hooksPath-based drop. It does not judge the commit as history.
**Legibility-target:** for-author

09aa2e88 removed the `@hp`/`@rel` hooksPath rule (the deleted line `my @hp = grep { ... core\.hookspath ... }` in the diff). At HEAD, hooks under a worktree are dropped by context and path (`:59`), whatever any config's hooksPath is. The include case the commit cites stays visible because main's walk tags it "-" (claim 14), not because of an absolute-hooksPath check.

**Evidence:** `scripts/lib/git-exec-state.sh:49-59`; `/tmp/claude-scratch-c2/2026-12-07-git-exec-state-c2/p1.diff:499-518`

---

## Claim 30c: Commit 438d1444: "A16: the path of a missing remote is hashed whole (a token outside userinfo)"

**Location:** `438d1444` (commit message)
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers HEAD. It does not cover an existing remote path, which is not hashed (a documented residual).
**Legibility-target:** for-orchestrator-synthesis

HEAD: `scripts/lib/git-exec-state.sh:67` `$f->[2] = hn($f->[2]) if $f->[1] eq "remote" && $f->[3] eq "missing";`. Test 4's `remote.b.url https://g/SECRET4/r` passes.

**Evidence:** `scripts/lib/git-exec-state.sh:67`; `test/scripts/git-exec-state.bats:99-109`

---

## Claim 30d: Commit 438d1444: "C18: remotes named by path in branch.*.remote or remote.pushDefault are dropped per worktree, like remote.*.url"

**Location:** `438d1444` (commit message)
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the behaviour at HEAD, now done by the names queue's tags (`_snap_ntags`) rather than 438d1444's `@rr` re-derivation. It does not establish the mechanism the commit introduced, which is gone.
**Legibility-target:** for-orchestrator-synthesis

The probe sets `remote.pushDefault ../pd.git` and `branch.main.pushRemote sub/pr.git`. w2's context records `F	remote	.../.worktrees/w2/sub/pr.git	missing` and `.../w2/../pd.git`, and neither appears in `kept.txt`. Test 3 (with the same two keys) passes.

**Evidence:** `devcontainer-config/cc-exit-scan.sh:532-536,1043-1048`; `/tmp/claude-scratch-c2/2026-12-07-git-exec-state-c2/fc/probe.1gia/tagged.txt`, `/tmp/claude-scratch-c2/2026-12-07-git-exec-state-c2/fc/probe.1gia/kept.txt`

---

## Claim 30e: Commit 438d1444: "the research doc's residuals (A13: entry order and count are not compared, which needs a host-tool edit)"

**Location:** `438d1444` (commit message)
**Type:** Staleness
**Verdict:** Stale
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the residual's current truth.
**Legibility-target:** for-author

At HEAD, entry order and count are compared (claim 23), and the residuals paragraph no longer lists it. Only the research doc's "Remaining Must Address" still does (claim 19).

**Evidence:** `scripts/lib/git-exec-state.sh:60,69`; `docs/working/research-2026-12-07-git-exec-state-c2.md:116,151`

---

## Claims Requiring Attention

### Incorrect
(none)

### Stale
- **Claim 1** (`devcontainer-config/cc-exit-scan.sh:163-169`): the shared-locals list misses `_snap_tagon`, `_snap_tag`, `_snap_utags`, `_snap_ntags` and `_snap_hit_g`, and `_snap_seen` now also holds the u:/t: keys (`_snap_rwseen` keeps only r:). Add them, since the tag-mode note relies on this list for `ges_global`'s mirror.
- **Claim 19** (`docs/working/research-2026-12-07-git-exec-state-c2.md:148-154`): "Remaining Must Address" still lists A4/A12 and A13 as open, though sections 5 and 6 close them. Mark the list as dispatch 1's, or update it.
- **Claim 30b** (commit 438d1444, A15): the hooksPath-based drop no longer exists. Worktree hooks are dropped by context tag.
- **Claim 30e** (commit 438d1444): "entry order and count are not compared" is no longer true at HEAD.

### Mostly Accurate
- **Claim 10** (`docs/working/research-2026-12-07-git-exec-state-c2.md:23`): 62 added and 34 removed scan lines. The two-mode test shows tag mode only adds fields. "Unchanged off" rests on the launcher tests (and this report's old-vs-new run).
- **Claim 11** (`docs/working/research-2026-12-07-git-exec-state-c2.md:27`): same two imprecisions as claim 22.
- **Claim 13** (`docs/working/research-2026-12-07-git-exec-state-c2.md:35`): the entry count was 400 (not 399) at a0585514, and unit B is about 431 (not near 420). 536 is exact, and the conclusion holds.
- **Claim 16** (`docs/working/research-2026-12-07-git-exec-state-c2.md:98`): the link-in-private-dir case is not in the bats suite. The behaviour holds (this report's probe).
- **Claim 22** (`scripts/lib/git-exec-state.sh:38-40`): "under W" is a lexical prefix, so a recorded `W/../x` remote path, which is physically outside W, is dropped (the plant's own hooks and config records stay). "At most one .git naming it" is counted as at most one `dotgit` record of any target in P's context (an over-report, never a hide).

### Unverifiable
(none)

## Goal-Alignment Note
- Success criterion (restated verbatim): a code-fact-check report saved to /workspace/.worktrees/wt-2026-12-07-git-exec-state-c2/docs/reviews/code-fact-check-report-2026-12-08-git-exec-state-c2-d2p1.md, structured per the code-fact-check skill, with `**Replication:** k=1 (loop pass, decision 031)` and `**Commit:** 09aa2e88` in its header.
- Answered: yes. All nine focus areas were checked, five by execution (bats suites, tag-mode probes, an old-vs-new launcher comparison, the GES_SEEN_AWK build).
- Out of scope: the review artifacts under docs/reviews/ (excluded by the brief), dispatch-1 sections of the research doc that were not touched by this diff, and the host-side `Host-tool-tested:` check (needs the host).
- Escalate: nothing
- Decisions I made: execution logs stay in the scratch dir (the brief forbids repo writes other than this report). Bare `1` being accepted as option [1] is treated as within "starts [1]" under the shared OPTION_AWK grammar, not as a mismatch. 438d1444's claims are verdicted against HEAD's behaviour, and a claim whose mechanism was replaced but whose behaviour holds (C18) is Verified with that noted in Scope.
