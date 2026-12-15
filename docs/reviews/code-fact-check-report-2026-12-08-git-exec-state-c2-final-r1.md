Commit: 014fab74

# Code Fact-Check Report

**Repository:** claude-workflows (worktree `/workspace/.worktrees/wt-2026-12-07-git-exec-state-c2`, branch `feat/git-exec-state-c2`)
**Scope:** the whole branch, `git diff main...HEAD` (merge base e9e38cce), review reports under `docs/reviews/` excluded: `devcontainer-config/cc-exit-scan.sh`, `devcontainer-config/install.sh`, `docs/working/research-2026-12-07-git-exec-state-c2.md` (Dispatch 2 sections 5-7, both pre-mortems, Residuals, For the dev cycle, section 2-3 claims touched by dispatch 2), `scripts/build-loop.sh` (header), `scripts/dev-cycle.sh`, `scripts/lib/dev-cycle-read.sh`, `scripts/lib/git-exec-state.sh`, `skills/dev-cycle/SKILL.md`, the tests, and the commit messages of 09aa2e88 and 7468d58b. Enclosing units read whole: every `_snap_*` unit the diff touches plus `_snap_host_config`, `_snap_entry_hooks`, `_snap_gitdir`, `git_exec_snapshot` (`cc-exit-scan.sh:163-1092`); `check_answer`, `answers_index`, `OPTION_AWK`, `ANSWER_AWK`, `ANSWERS_FILE_AWK` (`dev-cycle-read.sh:1140-1473`); all of `git-exec-state.sh`; `install_devcontainer`'s staging and `extract_commit`.
**Commit:** 014fab74
**Replication:** r1 of 3 (final confirming pass)
**Checked:** 2026-12-08 (executions 2026-12-08T08:36Z to 08:39Z UTC)
**Total claims checked:** 31
**Summary:** 25 verified, 4 mostly accurate, 0 stale, 2 incorrect, 0 unverifiable

Hallucination-pattern log (`docs/reviews/hallucination-patterns.md`) read: its entries are test-count, `GIT_CONFIG_COUNT` and misnamed-option patterns. The test-count pattern was checked against every count here ("217 tests", "585 lines", "536", "400", "62 added and 34 removed", "nine to eleven"); all match. No claim matches a logged pattern.

Execution outputs are in the scratch dir `/tmp/claude-scratch-c2/2026-12-07-git-exec-state-c2/f1/` (the brief allows only this report in the repo):
- E1 `bats-ges.txt`: `timeout 900 bats test/scripts/git-exec-state.bats`, cwd the worktree, exit 0, 2026-12-08T08:36:25Z, `1..11`, 11 ok, 0 skipped.
- E2 `bats-launcher.txt`: `timeout 1500 bats test/cc-isolated-functions.bats test/cc-host-tool-sources.bats`, cwd the worktree, exit 0, started 2026-12-08T08:36:52Z, ended 08:38:24Z, `1..217`, 217 ok, 0 skipped.
- E3 `probe1.sh` / `probe1.out`: a temp repo (a worktree inside the checkout and one outside, a relative hooksPath, a bare `./up.git` remote, a global insteadOf rule, a userinfo insteadOf, `remote.pushDefault ../pd.git`, `branch.main.pushRemote sub/pr.git`, an embedded repo, a `config.worktree` entry). `git_exec_snapshot` run untagged by main's scan (`git show main:...`), untagged by HEAD's, and tagged by HEAD's. Run: `timeout 120 bash probe1.sh <scratch> <worktree>`, cwd the scratch dir, exit 0, 2026-12-08T08:38:46Z. Main-vs-HEAD untagged: `diff` rc 0 (58 lines each); tagged with the two fields stripped and `sort -u`: `diff` rc 0.
- E4 `probe2.sh` / `probe2.out`: a temp repo with an ANSWERED `Q-001` entry answering `seen` and an answers file `docs/human-author/answers-1.txt` reading `Q-001: no, find out who added this first`, once with `Opened: 2026-12-01` and once with `Opened: 2026-13-45` (not a real day). Run: `timeout 300 bash probe2.sh <scratch> <worktree>`, exit 0, 2026-12-08T08:37Z.
- E5 `probe3.out`: sources both libs, renames `function option(` in `OPTION_AWK` (and rebuilds `ANSWER_AWK` on it), re-sources `git-exec-state.sh` and calls `ges_baseline`. Run: `timeout 30 bash -c '...'`, exit 0, 2026-12-08T08:37Z.

---

## Claim 1: "Tag mode (git_exec_snapshot's third argument "tags"; the dev-cycle digest's section 7c ... is its one user, and the launcher never sets it)"

**Location:** `devcontainer-config/cc-exit-scan.sh:180-182`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers every non-test caller of `git_exec_snapshot` in the repo; does not establish callers outside the repo (none expected for a host tool).

The flag is exactly the third argument: `[ "${3:-}" != tags ] || _snap_tagon=1` (`cc-exit-scan.sh:1001`). The launcher's two call sites pass two arguments: `git_before="$(git_exec_snapshot "$ws" "$lws" 2>"$snap_err")"` (`cc-isolated.sh:938`) and `after="$(git_exec_snapshot "$ws" "$lws" 2>"$errf")"` (`cc-exit-scan.sh:1339`). The one tag-mode caller is `git_exec_snapshot "$ws" "$ws" tags config "$HOME/.gitconfig" ...` (`git-exec-state.sh:62`).

**Evidence:** `devcontainer-config/cc-exit-scan.sh:1001`, `devcontainer-config/cc-exit-scan.sh:1339`, `devcontainer-config/cc-isolated.sh:938`, `scripts/lib/git-exec-state.sh:62`

---

## Claim 2: "Off, the records and the walk are as before."

**Location:** `devcontainer-config/cc-exit-scan.sh:191-192`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the record set (E3, one repo exercising worktrees, remotes, insteadOf, name-paths, an embedded repo) and the seen-set semantics when `_snap_tag` stays `-`; does not establish the host's git and bash (the research doc's host check, not run), nor temp-file names (which do change: `${#_snap_seen[@]}` now also counts URL and rewrite keys, harmless since they are not records).

With tag mode off every context write is guarded: `if [ -n "${2:-}" ] && [ -n "$_snap_tagon" ]; then ... _snap_tag=...` (`:888`), `if [ -n "$_snap_tagon" ] && [ -n "$g" ] && ...` (`:1052`); the queues copy `_snap_tag`, which is then always `-`, so `_snap_once` checks `"-|$1"` twice and sets it, as the old per-kind seen-sets did (`:202-203`). `_snap_add` appends the bare record when `_snap_tagon` is empty (`:196`), and the C position is added only `[ -z "$_snap_tagon" ] || rec+=$'\t'"$n"` (`:522`). E3: main's scan and HEAD's scan, untagged, gave identical output (`diff` rc 0, 58 lines). E2: 217/217 launcher and host-tool tests pass.

**Evidence:** `devcontainer-config/cc-exit-scan.sh:196`, `:202-203`, `:522`, `:888`, `:1052`; `/tmp/claude-scratch-c2/2026-12-07-git-exec-state-c2/f1/probe1.out`, `/tmp/claude-scratch-c2/2026-12-07-git-exec-state-c2/f1/bats-launcher.txt`

---

## Claim 3: "every record ends with one more field, its context ... A C record also gets, before that, its entry's position in its file"

**Location:** `devcontainer-config/cc-exit-scan.sh:183-186`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers every record emitter (all go through `_snap_add`) and the C position counter; does not establish that the position survives a value holding a tab (tabs in key/value are replaced by `?` before the field is added, so the field count holds).

Every former `_snap+=` emitter now calls `_snap_add` (diff hunks at `:308`, `:344`, `:523`, `:1021-1031`); `_snap_add` adds `$'\t'"$_snap_tag"` in tag mode (`:196`). `_snap_config` counts `n=$((n + 1))` per entry of its file and appends it before `_snap_add` (`:522-523`). E3: stripping the last field (and for C the one before it) from the tagged output gives the untagged records exactly. Test 7 of E1 checks the same.

**Evidence:** `devcontainer-config/cc-exit-scan.sh:196`, `:516-523`; `test/scripts/git-exec-state.bats:140-148`; `/tmp/claude-scratch-c2/2026-12-07-git-exec-state-c2/f1/probe1.out`

---

## Claim 4: "What the main context reached is never walked again in a worktree's (_snap_once) ... A resource only worktree contexts reach is walked once per context."

**Location:** `devcontainer-config/cc-exit-scan.sh:186-191`, `:199-204`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers `_snap_once`'s rule and every seen-set the diff moved onto it (`h:`, `c:`, `n:`, `g:`, `u:`, `t:`); does not establish order effects (a resource a worktree walked first is walked again by main, which the research doc states) nor `_snap_rule`'s `r:` key, which stays global in `_snap_rwseen`.

```bash
# devcontainer-config/cc-exit-scan.sh:201-204
_snap_once() {
  [ -z "${_snap_seen["-|$1"]:-}" ] && [ -z "${_snap_seen["$_snap_tag|$1"]:-}" ] || return 1
  _snap_seen["$_snap_tag|$1"]=1
}
```

Main's mark blocks every context; a worktree's mark blocks only that context. Used by `_snap_hooks` (`:363`), `_snap_url` (`:445`), `_snap_walk_hits` (`:498`), `_snap_config` (`:510`), `_snap_nested` (`:883`), `_snap_gitdir` (`:900`).

**Evidence:** `devcontainer-config/cc-exit-scan.sh:201-204`, `:363`, `:445`, `:454-455`, `:498`, `:510`, `:883`, `:900`

---

## Claim 5: "a worktree's context covers the nested walk of its private dir and the embedded-repo pass for a .git naming it, with the remotes they queue"

**Location:** `devcontainer-config/cc-exit-scan.sh:187-190`, `:877-878`, `:1050-1052`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the two places a context is set (nested `worktrees/` walk, embedded pass) and the reset after the embedded pass; does not establish that a `.git` *link* (not only a file) naming a private dir is also tagged (it is: `_snap_dotgit_target` resolves links too).

Nested: `_snap_nested "$real/worktrees" tag` (`:962`), and per HEAD found `f="${g#"$real"/}"; _snap_tag="$(printf '%q' "$real/${f%%/*}")"` (`:888`), `_snap_tag` being local to `_snap_nested` (`:880`). Embedded: `_snap_tag=-; _snap_q="${g%/*}"` then `[ "${_snap_q##*/}" = worktrees ] ... _snap_tag="$(printf '%q' "$g")"` before `_snap_dotgit`, `_snap_host_config` and `_snap_entry_hooks` (`:1051-1057`), and `_snap_tag=-` after the loop (`:1059`). E3's tagged run shows records in `.../.git/worktrees/a` (inside, 11) and `.../worktrees/out` (outside, 3) contexts.

**Evidence:** `devcontainer-config/cc-exit-scan.sh:880-890`, `:962`, `:1050-1059`; `/tmp/claude-scratch-c2/2026-12-07-git-exec-state-c2/f1/probe1.out`

---

## Claim 6: "every queue carries its entry's context (a queue that does not would put a worktree's records in another context)"

**Location:** `devcontainer-config/cc-exit-scan.sh:189-190`
**Type:** Invariant
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the name, URL and hit queues; does not establish a context for the insteadOf rule queue, which the header itself lists among "the insteadOf pass's queues" (`:168-169`).

The name queue: `_snap_names+=("$val"); _snap_ntags+=("$_snap_tag")` (`:539`, `:831`), restored by `_snap_tag="${_snap_ntags[$i]}"` (`:1070`). URLs: `_snap_utags+=("$_snap_tag")` (`:446`); hits: `_snap_hit_g+=("${_snap_utags[ui]}")` (`:484`), applied per hit `_snap_tag="${_snap_hit_g[h]}"` (`:497`). The rule queue has no tag: `_snap_rbases+=("$1"); _snap_rpfx+=("$2")` (`:456`), deduped globally in `_snap_rwseen` (`:454`). So a target reached through a rule from a worktree's `config.worktree` is walked in the *URL's* context (main, for main's URLs). That over-reports rather than hides, so the parenthetical's concern does not arise, but "every queue" should read "every URL and name queue; a rewrite target takes its URL's context".

**Evidence:** `devcontainer-config/cc-exit-scan.sh:168-169`, `:446`, `:454-456`, `:484`, `:497`, `:539`, `:831`, `:1070`

---

## Claim 7: "_snap_extra ... git_exec_snapshot's extra files" / "each kind and file after it is recorded in the main context like the checkout's own (a config walked with its includes, an attributes file), when it exists"

**Location:** `devcontainer-config/cc-exit-scan.sh:973-997`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the main context (the call sits before the embedded pass, at top level where `_snap_tag` is `-`), existence gating and include following; does not establish that extras are refused without "tags" (they are processed whenever given: `"${@:4}"` runs regardless of `$3`).

`_snap_extra "${@:4}"` runs in the top-level chain (`:1038`), where `_snap_tag` is still its initial `-` (`:1000`). `config) _snap_opt config "$2" || return 1; if [ -f "$2" ]; then _snap_config "$2" "$_snap_ws" ...` (`:977-978`) — `_snap_opt` records only an existing path (`:315`) and `_snap_config` follows `include.path` (`:528-532`). E1 test 2 detects `+ core.pager` in `~/.gitconfig`, `+ alias.z` in its include `g.inc`, and both attributes files.

**Evidence:** `devcontainer-config/cc-exit-scan.sh:313-316`, `:528-532`, `:973-985`, `:1000`, `:1038`; `test/scripts/git-exec-state.bats:75-77`; `/tmp/claude-scratch-c2/2026-12-07-git-exec-state-c2/f1/bats-ges.txt`

---

## Claim 8: "The _snap_* helpers below ... share its locals ... _snap_tagon and _snap_tag ... _snap_names/_snap_rnames/_snap_ntags ... _snap_urls/_snap_ubases/_snap_utags ... _snap_hit_t/_snap_hit_b/_snap_hit_g, _snap_rwseen (rule keys)"

**Location:** `devcontainer-config/cc-exit-scan.sh:163-171`
**Type:** Staleness
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers that each named local is declared in `git_exec_snapshot` and that `_snap_rwseen` now holds only rule keys; does not establish the list is exhaustive (`_snap_q`, `_snap_lws`, `_snap_bytes` are declared too and not all are listed; `_snap_bytes` is named elsewhere).

Declared: `local _snap_tagon="" _snap_tag=- _snap_q` (`:1000`), `local -A _snap_seen=() _snap_rnames=() _snap_rwseen=()` (`:1003`), `local -a _snap_hit_t=() _snap_hit_b=() _snap_hit_g=() _snap_utags=() _snap_ntags=()` (`:1005`). The only remaining `_snap_rwseen` use is `_snap_rwseen["r:$_snap_k"]` (`:454-455`).

**Evidence:** `devcontainer-config/cc-exit-scan.sh:163-171`, `:999-1007`, `:454-455`

---

## Claim 9: "scripts/lib/git-exec-state.sh sources the exit scan from ../../devcontainer-config/, as in the repo."

**Location:** `devcontainer-config/install.sh:510-512`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the stage layout and the lib's lookup path; does not establish the image build itself (needs a host release).

`extract_commit "$STAGED_COMMIT" "$stage/claude-home/devcontainer-config" devcontainer-config/cc-exit-scan.sh devcontainer-config/cc-gitdir.sh` (`install.sh:512`); `extract_commit` writes each to `<dir>/<basename>` (`install.sh:265-266`, `mv "$dir/.extract/$item" "$dir/$(basename "$item")"`). `scripts` is in `CLAUDE_HOME_SRC` (`install.sh:146`), so it lands at `claude-home/scripts`; the lib resolves `"$(dirname -- "${BASH_SOURCE[0]}")/../.."` physically and appends `devcontainer-config/cc-exit-scan.sh` (`git-exec-state.sh:12`). The staging tests in E2 (`cc-isolated-functions.bats:902`, `:921`) pass.

**Evidence:** `devcontainer-config/install.sh:146`, `:265-299`, `:510-512`; `scripts/lib/git-exec-state.sh:12`; `test/cc-isolated-functions.bats:902`, `:910`, `:921`; `/tmp/claude-scratch-c2/2026-12-07-git-exec-state-c2/f1/bats-launcher.txt`

---

## Claim 10: Research §5 table row A: "62 added and 34 removed lines in the scan at 09aa2e88; launcher output unchanged with the flag off (the 217 launcher tests, and the fact-check's run of the old and new scan on one repo), and tag mode only adds fields (a test compares the two modes)"

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:23`
**Type:** Configuration / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the line count at 09aa2e88, the 217 count (208 + 9 `@test`s), their passing at HEAD and the mode comparison; does not establish the run at 09aa2e88 itself (E2 ran at HEAD, whose scan has 7468d58b's further edits).

`git diff --numstat main...09aa2e88` gives `62 34 devcontainer-config/cc-exit-scan.sh` (paraphrased — no quote available because the figure is command output, not file text). `grep -c '^@test'`: 208 in `test/cc-isolated-functions.bats`, 9 in `test/cc-host-tool-sources.bats`; E2 printed `1..217`, 217 ok. E3 is an independent old/new run; E1 test 7 is the mode comparison.

**Evidence:** `docs/working/research-2026-12-07-git-exec-state-c2.md:23`; `test/scripts/git-exec-state.bats:140-148`; `/tmp/claude-scratch-c2/2026-12-07-git-exec-state-c2/f1/bats-launcher.txt`, `/tmp/claude-scratch-c2/2026-12-07-git-exec-state-c2/f1/probe1.out`

---

## Claim 11: Research §5: "for each worktree context P whose records under P are only P/commondir holding ../.., P/hooks missing and other missing hooks dirs, with at most one .git naming P, drop that context's records under P or under the .git's working tree ... A context's records outside P and its working tree stay"

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:27`; same rule in `scripts/lib/git-exec-state.sh:24-26`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers `GES_PERL`'s layout test and drop; does not establish that the `.git` naming P is a *file* (the lib comment says "at most one .git file (W/.git)", but any `F dotgit` record in P's context counts, a `.git` symlink resolving to P included), nor a non-plain P (never dropped by the `m{\A/[A-Za-z0-9._/-]+\z}` filter).

```perl
# scripts/lib/git-exec-state.sh:37-43
for my $p (grep { $_ ne "-" && m{\A/[A-Za-z0-9._/-]+\z} } keys %by) { my ($c, $h, $odd, @d) = (0, 0, 0);
  for my $f (@{$by{$p}}) { my $x = at($f);
    if ($f->[0] eq "F" && $f->[1] eq "dotgit") { push @d, $x; next } next unless $x eq $p || index($x, "$p/") == 0;
    if (... "commondir-file" && $x eq "$p/commondir" && $f->[3] =~ /\Afile [0-7]+ \Q$std\E\z/) { $c = 1 }
    elsif ($f->[0] eq "F" && $f->[1] eq "hooksdir" && $f->[3] eq "missing") { $h = 1 if $x eq "$p/hooks" } else { $odd = 1 } }
  next if $odd || !$c || !$h || @d > 1; ...
```
(excerpt condensed at `:40`; the unit continues to `:43` and the drop at `:44-45` — read.) `$std = h16("../..\n")` (`:33`). The drop: `next if exists $drop{$t} && ($x eq $t || index($x, "$t/") == 0 || ($drop{$t} ne "" && (... "$drop{$t}/.git" || index($x, "$drop{$t}/") == 0)))` (`:45`). E1 tests 2-3 (keep on hooks dir, `config.worktree`, link, second `.git`; drop for standard worktrees) pass.

**Evidence:** `scripts/lib/git-exec-state.sh:24-45`; `test/scripts/git-exec-state.bats:68-86`, `:88-99`; `/tmp/claude-scratch-c2/2026-12-07-git-exec-state-c2/f1/bats-ges.txt`

---

## Claim 12: Research §5: "turn each config file's entries, in order and without the data-only keys, into one entry-order record (closes A13)"; lib: "Each config file's entries, in their order, data-only keys left out, become an entry-order record."

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:27`; `scripts/lib/git-exec-state.sh:27`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers kept contexts' C records; does not establish one record per file when the same file is walked in two kept contexts with different contents (impossible: same file, same entries; the output key has no context, so they dedupe).

`$seq{"$t\t$x"}{$n} = $f->[2] unless $f->[2] =~ /\A(?:$data) /` (`:46`) after the drop line, then `$out{"F\tentry-order\t$cf\t" . hn(join("\n", map { $q->{$_} } sort { $a <=> $b } keys %$q))}` (`:55`). E1 test 5 (a repeated `core.sshCommand`) reports `~ entry-order`.

**Evidence:** `scripts/lib/git-exec-state.sh:46`, `:55`; `test/scripts/git-exec-state.bats:101-106`

---

## Claim 13: Research §6: "Every answers-file line for the ID that check_answer compares must read the same way ... Anything else ... prints declined"

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:31`
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers the set of answers-file lines `ges_seen_files` checks against the set `check_answer` compares; does not establish any other divergence (with a real-day `Opened:` the two sets match).

`check_answer` drops a non-real-day date before windowing: `realday "$opened" || opened=""` (`dev-cycle-read.sh:1437`), so with an invalid `Opened:` it compares every line. `ges_baseline` passes the raw third line of `GES_SEEN_AWK`'s output: `o="$(sed -n 3p <<<"$t")"` (`git-exec-state.sh:151`) to `ges_seen_files "$1" "$o"` (`:153`), which skips `[[ -n "$2" && "$d" < "$2" && "$c" < "$2" ]] && continue` (`:129`). E4: with `Opened: 2026-12-01` an answers-file objection gives `declined: ...`; with `Opened: 2026-13-45` the same objection (compared by `check_answer`, which printed `unrecognized Q-001`) is skipped and the mode prints `baseline written: d020b13c...`. The fix is to pass the date only when `realday` takes it.

**Evidence:** `scripts/lib/dev-cycle-read.sh:1436-1437`, `:1453-1461`; `scripts/lib/git-exec-state.sh:122-133`, `:147-153`; `/tmp/claude-scratch-c2/2026-12-07-git-exec-state-c2/f1/probe2.out`

---

## Claim 14: Research §7: "The unit entered the loop at 400 code lines (dispatch 1, a0585514) ... 536 against main at 09aa2e88, 585 after review pass 1's fixes ... the upper part alone is about 430"

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:35`
**Type:** Configuration
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the added+removed line sums of `git diff --numstat main...<c> -- . ':!docs'`; does not establish which measure the review-fix loop uses beyond that one.

Sums (paraphrased — no quote available because these are command outputs): a0585514 382+18 = 400; 09aa2e88 481+55 = 536; 7468d58b and HEAD 524+61 = 585. "Upper part" (everything but the scan and its tag-mode test): 536 − 96 − 9 = 431 at 09aa2e88, but 585 − 130 − 9 = 446 at HEAD; the sentence sits beside the 585 figure, so "about 430" is the 09aa2e88 figure. The conclusion (neither part under the entry cap) holds either way.

**Evidence:** `docs/working/research-2026-12-07-git-exec-state-c2.md:35`; `test/scripts/git-exec-state.bats:140-148`

---

## Claim 15: Research §2: "Every C record's value becomes # and 16 hex of its sha256; a key's subsection prints only when it is plain ... W records' third field ... and symlink targets are hashed too ... any /-segment holding an @, spaces included, in any field of any record ... is hashed, as is the whole path of a remote that does not exist ... a NOT checked reason has such parts replaced by (hidden). The config file's own content hash is dropped from its F record"

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:70`; lib comment `scripts/lib/git-exec-state.sh:27-28`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers each hashing rule in `GES_PERL` and `ges_snapshot`'s reason filter; does not establish secrecy of a token in an existing made-local path without `@` (a stated residual).

`sub nm { $_[0] =~ m{\A[A-Za-z0-9._/-]+\z} ? $_[0] : hn($_[0]) }` (`:32`); `$f->[2] = "$k " . hn($v)` (`:49`); W: `$f->[2] = hn($f->[2])` (`:50`); link targets `s/\Alink -> (.*) (file ...|dir|other|dangling)\z/"link -> " . hn($1) . " $2"/se` (`:51`); config/include hash drop (`:52`); missing remote `hn($f->[2]) if $f->[1] eq "remote" && $f->[3] eq "missing"` (`:53`); every output line `s{[^/\t]*\@[^/\t]*}{hn($&)}ge` (`:56`); reasons `sed -E 's#[^/]*@[^/]*#(hidden)#g'` (`:64`). E1 test 4 passes (no `SECRET` in output or baseline).

**Evidence:** `scripts/lib/git-exec-state.sh:30-56`, `:64`; `test/scripts/git-exec-state.bats:107-117`

---

## Claim 16: Research §3: "the lib passes ~/.gitconfig, the XDG config and attributes to git_exec_snapshot as extra files after tags ... A death in the scan still reads as NOT checked through ges_run (tested with a renamed declaration). Every temp dir lands under ges_run's, so a death leaves none."

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:76`
**Type:** Behavioral / Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the three extra files, the death path through `ges_run` in the digest, and temp placement via `TMPDIR`; does not establish the wording of a death in baseline mode beyond `ges_run`'s `refuse baseline: the state was NOT checked:` prefix (read, not executed).

`git_exec_snapshot "$ws" "$ws" tags config "$HOME/.gitconfig" config "${XDG_CONFIG_HOME:-$HOME/.config}/git/config" attributes "${XDG_CONFIG_HOME:-$HOME/.config}/git/attributes"` (`git-exec-state.sh:62-63`). `ges_run`: `d="$(mktemp -d)" ...; ( export TMPDIR="$d"; "$1" "$2" "$d" ) || rc=$?; rm -rf -- "$d"` then `[[ "$rc" -eq 0 ]] || echo "$w the check stopped before it finished (exit $rc)"` (`:165-167`); the scan's `_snap_tmp="$(mktemp -d)"` (`cc-exit-scan.sh:1032`) honours `TMPDIR`. E1 test 9's renamed-local case prints `NOT checked** — the check stopped before it finished`.

**Evidence:** `scripts/lib/git-exec-state.sh:58-67`, `:164-167`; `devcontainer-config/cc-exit-scan.sh:1032`; `test/scripts/git-exec-state.bats:191-193`

---

## Claim 17: Research §3: "a worktree's context is in git's layout only when its private dir holds nothing but commondir (../..) and missing hooks dirs and at most one .git names it"

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:75`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the wording against `GES_PERL`'s test; does not establish anything beyond Claim 11.

A linked worktree's private dir always holds `HEAD`, `gitdir`, `index`, `logs/` and more, which the scan never records; the test is on what the scan *reached* (the lib's own comment says "under P, it reached only P/commondir ..." at `git-exec-state.sh:25`). The precise version: "whose recorded files under its private dir are only commondir (`../..`) and missing hooks dirs".

**Evidence:** `scripts/lib/git-exec-state.sh:25`, `:37-43`; `docs/working/research-2026-12-07-git-exec-state-c2.md:75`

---

## Claim 18: Tag pre-mortem 1-4: "with it off _snap_tag stays -, so _snap_once keys every resource once ... Tested: the 217 launcher and host-tool tests pass unchanged"; "anything else there (a hooks dir, config.worktree, a link, a second .git naming it) keeps them all. Tested"; "main wins in _snap_once ... the remote queues carry the context of the URL that queued them. Tested with main's absolute hooksPath ... and a bare remote"; "the entry-order record ... Tested."

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:97-100`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers each named test's existence and pass; does not establish the host run.

Test cases: `worktrees/in/hooks/x`, `a.b` in `.git/worktrees/lw/config.worktree`, `worktrees/in/lnk`, `x/.git  file` (`git-exec-state.bats:68-86`), `in/h/pre-commit` (absolute hooksPath via include) and `in/u.git/hooks` (bare remote) (`:80-81`), entry order (`:101-106`). E1 11/11, E2 217/217.

**Evidence:** `test/scripts/git-exec-state.bats:68-86`, `:101-106`; `/tmp/claude-scratch-c2/2026-12-07-git-exec-state-c2/f1/bats-ges.txt`, `/tmp/claude-scratch-c2/2026-12-07-git-exec-state-c2/f1/bats-launcher.txt`

---

## Claim 19: Tag pre-mortem 6-7: "the lib no longer reads the scan's private names"; "a reshaped OPTION_AWK empties GES_SEEN_AWK and the mode refuses ('the answer reader could not be built'), and that file's comment names this consumer"

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:102-103`
**Type:** Error-handling / Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers a renamed `function option(` and the guard; does not establish a reshape that keeps that text but changes `option`'s contract (the guard checks text only).

`rg _snap scripts/lib/git-exec-state.sh` finds only comments and the public `git_exec_snapshot` (paraphrased — no quote available because the claim is an absence). Guard: `[[ "$ANSWER_AWK" == "$OPTION_AWK"?* && "$GES_SEEN_OPT" == *"function option0("* ]] || GES_SEEN_AWK=""` (`git-exec-state.sh:121`); `[[ -n "$GES_SEEN_AWK" ]] || { ges_refuse "the answer reader could not be built from ANSWER_AWK"; return; }` (`:140`). E5: normal length 2554, renamed 0, output `refuse baseline: the answer reader could not be built from ANSWER_AWK`. The consumer is named at `dev-cycle-read.sh:1166-1167`.

**Evidence:** `scripts/lib/git-exec-state.sh:116-121`, `:140`; `scripts/lib/dev-cycle-read.sh:1166-1167`; `/tmp/claude-scratch-c2/2026-12-07-git-exec-state-c2/f1/probe3.out`

---

## Claim 20: Image pre-mortem 1-2, 4: "section 7c prints 'NOT checked — devcontainer-config/cc-exit-scan.sh is missing beside scripts/' (tested ...)"; "the RUN's chown -R root:root /opt/claude-workflows and 0555 cover it"; "install_claude_home (the bare-host copy) still installs the seven CLAUDE_HOME_SRC entries"

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:107-110`
**Type:** Behavioral / Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the message, the Dockerfile RUN and `CLAUDE_HOME_SRC`'s length; does not establish the built image's modes (the For-the-dev-cycle host step).

`GES_WHY="devcontainer-config/${f##*/} is missing beside scripts/, not a regular file, or does not parse"` (`git-exec-state.sh:16`), tested at `git-exec-state.bats:186-188`. Dockerfile: `chown -R root:root /opt/claude-workflows && find /opt/claude-workflows -type d -exec chmod 0555 {} + && ... -name '*.sh' ... -exec chmod 0555` (`Dockerfile:525-528`). `CLAUDE_HOME_SRC=(global-instructions/CLAUDE.md skills workflows guides patterns hooks scripts)` — seven (`install.sh:146`); the staging sits in `install_devcontainer` only (`install.sh:510-512`).

**Evidence:** `scripts/lib/git-exec-state.sh:13-20`; `devcontainer-config/Dockerfile:508`, `:525-528`; `devcontainer-config/install.sh:146`, `:510-512`, `:819`

---

## Claim 21: Residuals: "a removed branch.* entry counts as data"; "An answer seen in an answers file with no answer line in the entry declines"; "A token in the path of a repo that exists at a made-local URL path is not hashed (only @ segments are)"; "The drop matches working-tree paths as recorded, unnormalised"

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:117`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers these four residual statements against the code; does not establish the timing figures (4-14 s, 42 s cold) or the "85% of the walk is external/" figure, which were not re-measured.

`ges_split`: a baseline line goes to `bd` when `($1 == "C" && $3 ~ /^branch\./ && !($0 in c))` (`git-exec-state.sh:75`). No answer line: `ANSWER_AWK` prints `unrecognized` for an answered entry with `!done` (`dev-cycle-read.sh:1228`), so `w` is not `keep` and `ges_baseline` declines (`git-exec-state.sh:153`). An existing remote path is hashed only by the `@` rule (`:53`, `:56`). The drop uses `index($x, "$t/") == 0` on the recorded path (`:45`).

**Evidence:** `scripts/lib/git-exec-state.sh:45`, `:53`, `:56`, `:70-76`, `:153`; `scripts/lib/dev-cycle-read.sh:1228`

---

## Claim 22: For the dev cycle: "The first digest after it prints 'no baseline' with a hash line ... (the skill's step 0.4 lines)"; "a writable one is not detected by the digest (it checks type and syntax, not owner or mode)"

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:121`, `:131`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the first-run output and `ges_load`'s checks; does not establish the host-side steps.

`ges_section` with no baseline prints `no baseline: the first run in this repository...` and then `echo; echo "$GES_HASHLINE $h"` (`git-exec-state.sh:87-91`); E1 test 1 checks both. `ges_load` checks `[[ -f "$f" && ! -L "$f" ]] && bash -n -- "$f"` only (`:16`). Step 0.4 is "**The digest**" (`SKILL.md:440`), whose paragraph holds the 7c lines (`:445-448`).

**Evidence:** `scripts/lib/git-exec-state.sh:13-20`, `:80-91`; `skills/dev-cycle/SKILL.md:440-448`; `test/scripts/git-exec-state.bats:52-60`

---

## Claim 23: build-loop.sh header: "merge-gate-STEM-SHA12 when a changed path ... is the gate's own code (the lib's GATE_CODE: ... anything under scripts/lib/ or skills/dev-cycle/, and devcontainer-config/cc-exit-scan.sh and cc-gitdir.sh)"

**Location:** `scripts/build-loop.sh:553-557`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the header's list against `GATE_CODE`; does not establish other copies outside those grepped (`rg` found the lib, the skill's two copies, the test literal and this header; older ones are only in `docs/reviews/`).

`GATE_CODE='^scripts/(build-loop|d6|dev-cycle|questions)\.sh$|^scripts/lib/|^skills/dev-cycle/|^devcontainer-config/cc-(exit-scan|gitdir)\.sh$'` (`dev-cycle-read.sh:1064`).

**Evidence:** `scripts/build-loop.sh:553-557`; `scripts/lib/dev-cycle-read.sh:1064`

---

## Claim 24: dev-cycle.sh header: "--git-exec-baseline write section 7c's baseline ... once Q-NNN is ANSWERED seen, [1] or keep on the default branch with the current hash. One line, exit 0: 'baseline written: HASH', 'changed again: ...', 'declined: ...' or 'refuse baseline: WHY'"; "1 bad usage (for --git-exec-baseline, an argument that is not one Q-NNN)"; "need a default branch found by name"

**Location:** `scripts/dev-cycle.sh:91-94`, `:110-113`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the parser, the default-branch gate and the four outcome prefixes; does not establish the answers-file edge in Claim 13 (the header does not mention answers files).

`--git-exec-baseline) CHECK="$1"; CHECK_ARGS=("${2:-}"); [[ $# -eq 2 && "${2:-}" =~ ^Q-[0-9]+$ ]] || { echo "$1 needs one Q-NNN" >&2; exit 1; }` (`dev-cycle.sh:142-143` region, diff lines 551-552); `|| "$CHECK" == --git-exec-baseline ]] && ! main_by_name; then ... exit 1` (diff line 567); `ges_run ges_baseline "${CHECK_ARGS[0]}"; exit`, `ges_run` ending in a test-or-echo (status 0). Outcomes: `baseline written:` (`git-exec-state.sh:162`), `changed again:` (`:159`), `declined:` (`:153`), `ges_refuse` (`:138`). E1 tests 6 and 8, E4.

**Evidence:** `scripts/dev-cycle.sh:91-94`, `:110-113`, `:229-239`; `scripts/lib/git-exec-state.sh:134-167`; `/tmp/claude-scratch-c2/2026-12-07-git-exec-state-c2/f1/bats-ges.txt`, `/tmp/claude-scratch-c2/2026-12-07-git-exec-state-c2/f1/probe2.out`

---

## Claim 25: dev-cycle-read.sh: "devcontainer-config/cc-exit-scan.sh and cc-gitdir.sh because the digest's section 7c sources them"; "lib/git-exec-state.sh's GES_SEEN_OPT builds on its text (renaming 'function option(') to read 'seen' as keep too"

**Location:** `scripts/lib/dev-cycle-read.sh:1058-1060`, `:1166-1167`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the sourcing and the rename; nothing beyond.

`source "$GES_SCAN"` (`git-exec-state.sh:19`), with `cc-gitdir.sh` sourced by the scan; `'"${OPTION_AWK/function option(/function option0(}"` (`git-exec-state.sh:120`).

**Evidence:** `scripts/lib/dev-cycle-read.sh:1058-1064`, `:1166-1167`; `scripts/lib/git-exec-state.sh:13-20`, `:119-121`

---

## Claim 26: git-exec-state.sh header: "a failed read, or a death in the scan, is 'NOT checked — WHY' (H2)"; ges_run: "both return 0, so non-zero is a death (set -u): NOT checked"

**Location:** `scripts/lib/git-exec-state.sh:7`, `:164`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the digest path (E1 test 9) and that `ges_section`/`ges_baseline` end every path with `return 0`/`return`; does not establish that `set -u` is the only cause of non-zero (in baseline mode `ges_run` is not called in an `||` context, so `set -e` from `dev-cycle.sh` is live in the subshell and a failing unguarded command such as `e="$(main_entry "$f")"` at `:148` would also end it — still reported as NOT checked, so the outcome holds).

`ges_section` prints `$GES_NC $GES_WHY` on a failed read (`:82`); `ges_run`'s non-zero branch prints `$w the check stopped before it finished` (`:167`).

**Evidence:** `scripts/lib/git-exec-state.sh:80-104`, `:139-163`, `:164-167`; `scripts/dev-cycle.sh:235-239`, `:810-811`; `test/scripts/git-exec-state.bats:191-193`

---

## Claim 27: git-exec-state.sh: "ges_seen_files ID OPENED: 0 when every answers-file line for ID (answers_index's rows, those check_answer compares: a file changed on or after OPENED, or any when OPENED is empty) also reads seen, [1] or keep" and "ges_baseline ... its answer starts seen, [1] or keep (Q-434 [2]) in the entry and in every answers-file line check_answer compares"

**Location:** `scripts/lib/git-exec-state.sh:122-123`, `:134-136`
**Type:** Behavioral / Invariant
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers the set of lines compared when `Opened:` is not a real day; does not establish any divergence when it is (E1 test 6 and E4's first case match), nor the per-line reading, which mirrors `ANSWERS_FILE_AWK` (`option(substr(s, length(id) + 2))` on a `- `-stripped, CR-stripped line).

`ges_seen_files`'s own window rule matches `check_answer`'s (`[[ "$c" < "$opened" ]] && continue` at `dev-cycle-read.sh:1459` vs `git-exec-state.sh:129`) only when both get the same OPENED. They do not: `check_answer` empties a non-real day (`realday "$opened" || opened=""`, `dev-cycle-read.sh:1437`), `ges_baseline` passes the raw `o="$(sed -n 3p <<<"$t")"` (`git-exec-state.sh:151`). E4 (`Opened: 2026-13-45`): `--check-answer` prints `unrecognized Q-001` (it compared the objection), `--git-exec-baseline` prints `baseline written: ...` (the objection was skipped). Same root as Claim 13. Narrow trigger (an owner-written `Opened:` that is date-shaped but not a real day), but it is the one route by which an objection reaches neither "declined" nor a refusal.

**Evidence:** `scripts/lib/git-exec-state.sh:122-133`, `:134-163`; `scripts/lib/dev-cycle-read.sh:1436-1437`, `:1453-1461`; `/tmp/claude-scratch-c2/2026-12-07-git-exec-state-c2/f1/probe2.out`

---

## Claim 28: SKILL.md step 0.1 PATHS line, the release paste's `11` / "all eleven checks counted (the cd, the tip, PATHS' eight and the installer)", and the merge-entry GATE_CODE copy

**Location:** `skills/dev-cycle/SKILL.md:301`, `:311`, `:326-327`, `:918`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the count arithmetic and the copies' equality with `GATE_CODE`; does not establish the paste on a host.

PATHS has eight entries ending `devcontainer-config/cc-exit-scan.sh devcontainer-config/cc-gitdir.sh` (`:301`); 1 (cd) + 1 (tip) + 8 + 1 (installer) = 11, matching `case "$n" in 11) ./devcontainer-config/install.sh;; *) echo "release refused: $n of 11 checks passed"` (`:311`). The regex at `:918` equals `dev-cycle-read.sh:1064`. Pinned by `build-loop-orchestrator.bats:613-614` and `:757`.

**Evidence:** `skills/dev-cycle/SKILL.md:301`, `:311`, `:326-327`, `:918`; `scripts/lib/dev-cycle-read.sh:1064`; `test/scripts/build-loop-orchestrator.bats:613-618`, `:757`

---

## Claim 29: SKILL.md 7c lines: "run dev-cycle.sh --git-exec-baseline Q-NNN ... (one answer line, exit 0) ... a refuse baseline: or declined: line is one agent work item unless one names that entry"

**Location:** `skills/dev-cycle/SKILL.md:445-448`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers agreement with the mode's outcome words and exit; the work-item routing is process text, not code.

Outcome words as in Claim 24; `declined:`'s text "revert or explain the change" (`git-exec-state.sh:153`) matches the skill's "revert the change, or file the explanation".

**Evidence:** `skills/dev-cycle/SKILL.md:445-448`; `scripts/lib/git-exec-state.sh:138`, `:153`

---

## Claim 30: Commit 09aa2e88: "Off, the launcher's records and walk are unchanged (all 217 launcher tests pass; a new test compares the two modes) ... Size: 536 code lines against main"

**Location:** commit `09aa2e88` message
**Type:** Reference / Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the counts and their passing at HEAD (a superset of 09aa2e88's scan change); does not establish a run at 09aa2e88 itself or the host (`Host-tool-tested: no`, as the trailer says).

Count 208 + 9 = 217 at 09aa2e88 (`git show 09aa2e88:test/cc-isolated-functions.bats | grep -c '^@test'` = 208); size 536 per Claim 14. Other bullets (GES_PERL drop, entry order, declined) as Claims 11, 12, 24.

**Evidence:** `test/cc-isolated-functions.bats`, `test/cc-host-tool-sources.bats`; `/tmp/claude-scratch-c2/2026-12-07-git-exec-state-c2/f1/bats-launcher.txt`

---

## Claim 31: Commit 7468d58b: "An answers-file line for the entry that does not read seen, [1] or keep now declines too ... Tested"; "Tag mode now needs exactly 'tags'"; "The context resets after the embedded pass"; "An entry-order change prints a one-line legend"; "Size: 585"

**Location:** commit `7468d58b` message
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers each bullet; the first holds except when the entry's `Opened:` is not a real day (Claims 13, 27).

`[ "${3:-}" != tags ] || _snap_tagon=1` (`cc-exit-scan.sh:1001`); `_snap_tag=-` after the loop (`:1059`); `echo "(entry-order: a config file's entries changed order or count, which can change the value git uses.)"` (`git-exec-state.sh:101`); 585 per Claim 14; the answers-file decline is tested (`git-exec-state.bats:131-136`) and holds for a real-day `Opened:`, but E4 shows an objection skipped when `Opened:` is `2026-13-45`.

**Evidence:** `devcontainer-config/cc-exit-scan.sh:1001`, `:1059`; `scripts/lib/git-exec-state.sh:101`, `:151-153`; `test/scripts/git-exec-state.bats:131-136`; `/tmp/claude-scratch-c2/2026-12-07-git-exec-state-c2/f1/probe2.out`

---

## Claims Requiring Attention

### Incorrect
- **Claim 13** (`docs/working/research-2026-12-07-git-exec-state-c2.md:31`): "every answers-file line ... that check_answer compares must read the same way" fails when `Opened:` is not a real day: `check_answer` then compares every line, `ges_seen_files` windows on the raw date and skips older ones (E4: an objection is skipped and the baseline written). Fix: pass OPENED only when `realday` takes it.
- **Claim 27** (`scripts/lib/git-exec-state.sh:122-123`, `:134-136`): the same mismatch in the lib's comments; the code path is `o="$(sed -n 3p <<<"$t")"` (`:151`) into `ges_seen_files` (`:129`).

### Stale
- none

### Mostly Accurate
- **Claim 6** (`devcontainer-config/cc-exit-scan.sh:189-190`): "every queue carries its entry's context" — the insteadOf rule queue does not; a rewrite target takes its URL's context.
- **Claim 14** (`docs/working/research-2026-12-07-git-exec-state-c2.md:35`): "upper part about 430" is the 09aa2e88 figure; at HEAD it is about 446.
- **Claim 17** (`docs/working/research-2026-12-07-git-exec-state-c2.md:75`): "its private dir holds nothing but commondir ..." should say what the scan *recorded* under it (HEAD, gitdir, index are always there).
- (Claim 31, commit 7468d58b: the answers-file bullet carries Claim 13's edge.)

### Unverifiable
- none (the host-side check and the digest timings were out of reach and are named in scopes, not verdicted)

## Goal-Alignment Note
- Success criterion (restated verbatim): a code-fact-check report saved to /workspace/.worktrees/wt-2026-12-07-git-exec-state-c2/docs/reviews/code-fact-check-report-2026-12-08-git-exec-state-c2-final-r1.md, structured per the code-fact-check skill, with `Commit: 014fab74` at the top.
- Answered: yes. All six focus areas were checked; the scan's launcher-mode invariant, the tag output, the accept rule and the reader guard were executed (E1-E5).
- Out of scope: review artifacts under `docs/reviews/`, dispatch-1 history sections, the host `Host-tool-tested:` check, the digest timing figures.
- Escalate: Claims 13/27 — a real, narrow acceptance-rule gap (an answers-file objection is not compared when the entry's `Opened:` is date-shaped but not a real day). It is a one-line fix and should be weighed by the rubric.
- Decisions I made: execution logs stay in the scratch dir (repo writes limited to this report). Counted "code lines" as added+removed outside `docs/`, which reproduces every figure the branch states. The summary counts Claim 31 once, under Mostly accurate.
