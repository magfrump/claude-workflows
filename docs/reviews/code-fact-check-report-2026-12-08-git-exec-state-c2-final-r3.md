# Code Fact-Check Report

**Commit:** 014fab74

**Repository:** claude-workflows (worktree `/workspace/.worktrees/wt-2026-12-07-git-exec-state-c2`, branch `feat/git-exec-state-c2`)
**Scope:** whole branch, `git diff main...HEAD` (merge base e9e38cce), review artifacts under docs/reviews/ excluded: `devcontainer-config/cc-exit-scan.sh`, `devcontainer-config/install.sh`, `docs/working/research-2026-12-07-git-exec-state-c2.md` (Dispatch 2 sections 5-7, Pre-mortems, Residuals, For the dev cycle, Plan), `scripts/build-loop.sh`, `scripts/dev-cycle.sh`, `scripts/lib/dev-cycle-read.sh`, `scripts/lib/git-exec-state.sh`, `skills/dev-cycle/SKILL.md`, the tests, and the commit messages of 09aa2e88 and 7468d58b. Enclosing units read whole: `cc-exit-scan.sh` 160-1092 (every `_snap_*` unit the diff touches, `_snap_file`, `_snap_first_line`, `git_exec_snapshot`), `dev-cycle-read.sh` 1140-1520 (`OPTION_AWK`, `ANSWER_AWK`, `ANSWERS_FILE_AWK`, `answers_index`, `check_answer`), `realday`, `git_harden`, `install.sh` `extract_commit` and `install_devcontainer` staging, `cc-isolated.sh` `enforcement_files`, Dockerfile's `/opt/claude-workflows` RUN.
**Replication:** replicate 3 of 3 (final confirming pass)
**Checked:** 2026-12-08 (executions 2026-12-08T08:34Z to 08:40Z UTC)
**Total claims checked:** 36 (32 numbered; claim 15 split into 15a-15b, claim 34 split into 34a-34c)
**Summary:** 28 verified, 5 mostly accurate, 1 stale, 2 incorrect, 0 unverifiable

Hallucination-pattern log (`docs/reviews/hallucination-patterns.md`) read. Its test-count pattern was checked against the "217 tests" claims (11, 33): the count matches (208 `@test`s in `test/cc-isolated-functions.bats` + 9 in `test/cc-host-tool-sources.bats`, all 217 ran and passed). No claim matches a logged pattern; no fabrication found (both Incorrect verdicts are behavioural edge mismatches, not invented symbols), so the log is not updated.

Execution logs (scratch, the brief forbids repo writes other than this report): `/tmp/claude-scratch-c2/2026-12-07-git-exec-state-c2/f3/`:
- E1 `bats-launcher.out`: `bats test/cc-isolated-functions.bats test/cc-host-tool-sources.bats`, cwd the worktree, started 2026-12-08T08:34:43Z, exit 0, 217/217 ok.
- E2 `bats-ges.out`: `bats test/scripts/git-exec-state.bats`, cwd the worktree, started 08:34:46Z, exit 0, 11/11 ok.
- E3 `probe1.KuDQ/{old,new,tag}.out`: main's (e9e38cce) and HEAD's scan run on one scratch repo (two in-checkout worktrees, one outside, an embedded repo, a bare remote, a path pushDefault, an insteadOf rule with a relative base, a hooksPath, an include, a bare repo inside a worktree with a relative remote); cwd the probe dir, 08:37:31Z, every step exit 0. Output: `LAUNCHER_IDENTICAL` (old.out = new.out, 85 records) and `TAG_STRIPPED_EQUALS` (tag mode, context and C position stripped, = launcher mode).
- E4 `probe2.2x6u/p.out`: `bash p.sh <dev-cycle.sh>` (an entry answered `seen` plus an answers-file prose objection, once with a real `Opened:` date and once with `Opened: 2026-13-45`), 08:37:44Z, exit 0.
- E5 `bats-orch.out`: `bats -f "...GATE_CODE|release paste|merge-gate..." test/scripts/build-loop-orchestrator.bats`, 08:39Z, exit 0, 4/4 ok.

No probe process remains (checked with `ps` before writing).

---

## Claim 1: "_snap_seen (walked dirs and the URL and rewrite keys, by context: _snap_once) ... _snap_tagon and _snap_tag ... _snap_ntags ... _snap_utags ... _snap_hit_g, _snap_rwseen (rule keys)"

**Location:** `devcontainer-config/cc-exit-scan.sh:163-171`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers which keys live in `_snap_seen` vs `_snap_rwseen` and that the listed new names are `git_exec_snapshot` locals; does not establish that no other unlisted local (such as `_snap_q`, used only inside `git_exec_snapshot`) is read by a helper.
**Legibility-target:** for-orchestrator-synthesis

`_snap_url` and `_snap_walk_hits` now key through `_snap_once` (`_snap_once "u:$_snap_k"`, `:445`; `_snap_once "t:$_snap_k"`, `:498`), the walks too (`"h:`, `"c:`, `"n:`, `"g:` at `:363`, `:510`, `:883`, `:900`), while `_snap_rule` alone still uses `_snap_rwseen["r:$_snap_k"]` (`:454-455`). The locals are declared at `:1000` (`local _snap_tagon="" _snap_tag=- _snap_q`) and `:1005` (`local -a _snap_hit_t=() _snap_hit_b=() _snap_hit_g=() _snap_utags=() _snap_ntags=()`).

**Evidence:** `devcontainer-config/cc-exit-scan.sh:163-171`, `:445`, `:454-455`, `:498`, `:1000-1005`

---

## Claim 2: "Tag mode (git_exec_snapshot's third argument "tags"; the dev-cycle digest's section 7c, scripts/lib/git-exec-state.sh, is its one user, and the launcher never sets it)"

**Location:** `devcontainer-config/cc-exit-scan.sh:180-182`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers every non-test call of `git_exec_snapshot` in the repo and the exact-word gate; does not establish callers outside this repo.
**Legibility-target:** for-orchestrator-synthesis

The gate is exact: `[ "${3:-}" != tags ] || _snap_tagon=1` (`:1001`; at 09aa2e88 it was `${3:+1}`, so 7468d58b's "Tag mode now needs exactly "tags"" holds). The launcher calls pass two arguments: `git_before="$(git_exec_snapshot "$ws" "$lws" 2>"$snap_err")"` (`cc-isolated.sh:938`) and `after="$(git_exec_snapshot "$ws" "$lws" 2>"$errf")"` (`cc-exit-scan.sh:1339`). The only `tags` caller is `git_exec_snapshot "$ws" "$ws" tags config "$HOME/.gitconfig" ...` (`scripts/lib/git-exec-state.sh:62`), plus the bats mode-comparison test (paraphrased — no quote available because the claim covers absence of other callers: `rg git_exec_snapshot` outside docs/ found only these and two-argument test calls).

**Evidence:** `devcontainer-config/cc-exit-scan.sh:1001`, `:1339`, `devcontainer-config/cc-isolated.sh:938`, `scripts/lib/git-exec-state.sh:62`, `test/scripts/git-exec-state.bats:143`

---

## Claim 3: "every record ends with one more field, its context: "-", or the private git dir (%q) of the linked worktree ... A C record also gets, before that, its entry's position in its file"

**Location:** `devcontainer-config/cc-exit-scan.sh:183-186`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers that every record goes through `_snap_add` and C records carry a 1-based position per `git config --file --list` entry; does not establish the position is stable across a git version that changes `--list` order.
**Legibility-target:** for-orchestrator-synthesis

The only append to `_snap` is `_snap_add`: `if [ -n "$_snap_tagon" ]; then _snap+="$1"$'\t'"$_snap_tag"$'\n'; else _snap+="$1"$'\n'; fi` (`:196`; `rg '_snap\+='` finds no other). C position: `n=$((n + 1)); [ -z "$_snap_tagon" ] || rec+=$'\t'"$n"` (`:522`). E3's tagged output had 91 records with tags `-` or the `%q` private dirs of `in`, `in2` and `lw`; stripping the last field (and the C position) reproduced launcher mode exactly.

**Evidence:** `devcontainer-config/cc-exit-scan.sh:195-197`, `:520-523`; E3 `probe1.KuDQ/tag.out`

---

## Claim 4: "What the main context reached is never walked again in a worktree's (_snap_once)" (and research §5: "one a worktree walked first is walked again by main")

**Location:** `devcontainer-config/cc-exit-scan.sh:186-187`, `docs/working/research-2026-12-07-git-exec-state-c2.md:364`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers `_snap_once`'s two lookups for every walk key; does not establish that the URL-rule dedupe (`_snap_rwseen["r:"]`, context-free) follows the same rule (it does not need to: rules emit no records by themselves).
**Legibility-target:** for-orchestrator-synthesis

```bash
# devcontainer-config/cc-exit-scan.sh:201-204
_snap_once() {
  [ -z "${_snap_seen["-|$1"]:-}" ] && [ -z "${_snap_seen["$_snap_tag|$1"]:-}" ] || return 1
  _snap_seen["$_snap_tag|$1"]=1
}
```

A key main marked (`-|k`) refuses every context; a key only a worktree marked (`P|k`) passes when `_snap_tag` is `-`, so main re-walks it.

**Evidence:** `devcontainer-config/cc-exit-scan.sh:199-204`

---

## Claim 5: "a worktree's context covers the nested walk of its private dir and the embedded-repo pass for a .git naming it, with the remotes they queue"

**Location:** `devcontainer-config/cc-exit-scan.sh:187-189`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `_snap_nested`'s per-HEAD tag for a `worktrees/` dir and the embedded pass's tag for a `.git` whose target's parent is named `worktrees`; does not establish behaviour for a `worktrees/` dir reached through a link (walked by `_snap_nested "$c"` with no tag argument, so it keeps the caller's context).
**Legibility-target:** for-orchestrator-synthesis

Nested walk: `if [ -n "${2:-}" ] && [ -n "$_snap_tagon" ]; then f="${g#"$real"/}"; _snap_tag="$(printf '%q' "$real/${f%%/*}")"; fi` (`:888`), called as `_snap_nested "$real/worktrees" tag` (`:962`), with `_snap_tag` local to `_snap_nested` (`:880`). Embedded pass: `_snap_tag=-; _snap_q="${g%/*}"` then `if [ -n "$_snap_tagon" ] && [ -n "$g" ] && [ "${_snap_q##*/}" = worktrees ]; then _snap_tag="$(printf '%q' "$g")"; fi` (`:1051-1052`), before `_snap_dotgit`, `_snap_host_config` and `_snap_entry_hooks` (`:1053-1057`). Both tags are physical paths (`pwd -P` in `_snap_dotgit_target`, `:857`, and `real` at `:882`), so they agree. E2's bats case "in/u.git/hooks" (a bare repo at a relative remote inside a loop worktree) and E3's tag counts confirm.

**Evidence:** `devcontainer-config/cc-exit-scan.sh:879-891`, `:1045-1059`; E2, E3

---

## Claim 6: "every queue carries its entry's context (a queue that does not would put a worktree's records in another context)"

**Location:** `devcontainer-config/cc-exit-scan.sh:189-190`
**Type:** Invariant
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the URL, name and rewrite-hit queues; does not establish context for the insteadOf rule queue, which carries none.
**Legibility-target:** for-author

The URL, name and hit queues carry it: `_snap_utags+=("$_snap_tag")` (`:446`), `_snap_ntags+=("$_snap_tag")` (`:539`, `:831`), `_snap_hit_g+=("${_snap_utags[ui]}")` (`:484`), restored at `:497` and `:1070`. The rule queue does not: `_snap_rbases+=("$1"); _snap_rpfx+=("$2")` (`:456`), deduped context-free by `_snap_rwseen["r:$_snap_k"]` (`:454`); a hit takes the URL's context, never the rule's. That is consistent with the rationale (rules add no records of their own; a rule's base is walked by `_snap_remote "$t" "$base"` at `:553` in the current context), but "every queue" overstates it. Precise version: "every URL, name and rewrite-hit queue carries its entry's context; a rewrite is walked in the context of the URL it rewrites".

**Evidence:** `devcontainer-config/cc-exit-scan.sh:446`, `:452-457`, `:484`, `:492-501`, `:539`, `:831`, `:1070`

---

## Claim 7: "A resource only worktree contexts reach is walked once per context. Off, the records and the walk are as before."

**Location:** `devcontainer-config/cc-exit-scan.sh:190-192`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers record identity in launcher mode (E3 on a 85-record repo, and E1's 217 tests) and the once-per-context walk; does not establish an identical failure reason in every failure case: the embedded pass now resolves `_snap_dotgit_target` before `_snap_dotgit` (`:1047-1053`, old order reversed), so a `.git` entry that fails both reads can report the other reason first (exit status is the same).
**Legibility-target:** for-orchestrator-synthesis

With tag mode off, `_snap_tag` is only ever `-` (`:1000`; `:888` and `:1052` are gated on `_snap_tagon`; the queues store `-`), so `_snap_once` keys reduce to `-|k`, one per resource, as the old seen-sets. E3: `cmp old.out new.out` printed `LAUNCHER_IDENTICAL` (main's e9e38cce scan vs HEAD's). E1: all 217 launcher and host-tool tests pass.

**Evidence:** `devcontainer-config/cc-exit-scan.sh:1000-1001`, `:1044-1060`; E1 `bats-launcher.out`, E3 `probe1.KuDQ/old.out`, `new.out`

---

## Claim 8: "The context resets after the embedded pass" (7468d58b; scan code)

**Location:** `devcontainer-config/cc-exit-scan.sh:1059`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the reset on the success path; does not establish a reset when the pass breaks with rc=1 (then the queue loop does not run and the function returns 1, so no record follows).
**Legibility-target:** for-orchestrator-synthesis

`done < "$list"` then `_snap_tag=-` inside `if [ "$rc" -eq 0 ]` (`:1058-1060`); the queue loop then sets `_snap_tag` per name from `_snap_ntags` (`:1070`) and per hit inside `_snap_walk_hits`'s local (`:493`, `:497`).

**Evidence:** `devcontainer-config/cc-exit-scan.sh:1044-1088`

---

## Claim 9: ""tags" turns on tag mode ...; each kind and file after it is recorded in the main context like the checkout's own (a config walked with its includes, an attributes file), when it exists"

**Location:** `devcontainer-config/cc-exit-scan.sh:994-997`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `_snap_extra`'s two kinds, its call position, and that `_snap_tag` is `-` there; does not establish that extras are honoured with tag mode off (the code walks them whenever a fourth argument is given, but no caller does that).
**Legibility-target:** for-orchestrator-synthesis

`_snap_extra "${@:4}"` runs after `_snap_host_config` and before the embedded pass (`:1037-1038`), when every earlier helper has restored its local `_snap_tag`, so the tag is the initial `-`. `config) _snap_opt config "$2" || return 1; if [ -f "$2" ]; then _snap_config "$2" "$_snap_ws" || return 1; fi ;;` and `attributes) _snap_opt attributes "$2"` (`:977-979`); `_snap_opt` records only an existing path (`:313-316`), and `_snap_config` follows includes (`:528-532`). E2's cases `+ core.pager #` (`~/.gitconfig`), `+ alias.z #` (its include), `$HOME/ga` (its `core.attributesFile`) and `.config/git/attributes` all register as changes.

**Evidence:** `devcontainer-config/cc-exit-scan.sh:973-985`, `:1033-1043`; E2 `bats-ges.out` test 2

---

## Claim 10: "scripts/lib/git-exec-state.sh sources the exit scan from ../../devcontainer-config/, as in the repo." (and research §1 J: "three lines in install_devcontainer ... COPY claude-home/ puts them at /opt/claude-workflows/devcontainer-config/ ... root-owned by the existing RUN ... the boundary manifest hashes")

**Location:** `devcontainer-config/install.sh:510-512`, `docs/working/research-2026-12-07-git-exec-state-c2.md:399-401`
**Type:** Behavioral / Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers staging into `claude-home/devcontainer-config/<basename>`, the Dockerfile's COPY and ownership/mode RUN, and the manifest walk; does not establish the host-side image build (needs the host).
**Legibility-target:** for-orchestrator-synthesis

`extract_commit` moves each item to its basename: `mv "$dir/.extract/$item" "$dir/$(basename "$item")"` (`install.sh:296`), so the two files land at `claude-home/devcontainer-config/cc-exit-scan.sh` and `cc-gitdir.sh`; three lines were added (`:510-512`). Dockerfile: `COPY claude-home/ /opt/claude-workflows/` (`:508`), `chown -R root:root /opt/claude-workflows` and `-name '*.sh' ... -exec chmod 0555` (`:525-528`). Manifest: `if [ -d claude-home ]; then find claude-home \( -type f -o -type l \) | LC_ALL=C sort; fi` (`cc-isolated.sh:162`). E1's staging tests assert the exact staged bytes (`test/cc-isolated-functions.bats:902`, `:919`) and pass.

**Evidence:** `devcontainer-config/install.sh:268-298`, `:507-512`, `devcontainer-config/Dockerfile:508`, `:525-528`, `devcontainer-config/cc-isolated.sh:141-163`; E1

---

## Claim 11: "62 added and 34 removed lines in the scan at 09aa2e88; launcher output unchanged with the flag off (the 217 launcher tests, and the fact-check's run of the old and new scan on one repo), and tag mode only adds fields (a test compares the two modes)"

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:364`
**Type:** Configuration / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the line count at 09aa2e88, the 217 count and pass at HEAD, and old-vs-new identity on E3's repo; does not establish identity on the host's git and bash (the research doc's own host step).
**Legibility-target:** for-orchestrator-synthesis

`git diff --numstat e9e38cce 09aa2e88 -- devcontainer-config/cc-exit-scan.sh` printed `62	34`. 217 = 208 `@test`s in `test/cc-isolated-functions.bats` + 9 in `test/cc-host-tool-sources.bats`; E1 ran all 217, ok. E3 repeated the old/new comparison (`LAUNCHER_IDENTICAL`) and the mode comparison (`TAG_STRIPPED_EQUALS`); E2 test 6 ("tag mode only adds fields") passes.

**Evidence:** `devcontainer-config/cc-exit-scan.sh` (numstat); E1, E2, E3

---

## Claim 12: "for each worktree context P whose records under P are only P/commondir holding ../.., P/hooks missing and other missing hooks dirs, with at most one .git naming P, drop that context's records under P or under the .git's working tree; hash; and turn each config file's entries, in order and without the data-only keys, into one entry-order record ... A context's records outside P and its working tree stay"

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:368`; same rule in `scripts/lib/git-exec-state.sh:24-28` (the `GES_PERL` comment)
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the drop test and drop extent in `GES_PERL`, the entry-order record and the hashing list; does not establish that a `dotgit` record in context P always names P (any `dotgit` record in P's context counts toward "at most one", so a second one only keeps records: over-report).
**Legibility-target:** for-orchestrator-synthesis

```perl
# scripts/lib/git-exec-state.sh:37-43 (GES_PERL)
for my $p (grep { $_ ne "-" && m{\A/[A-Za-z0-9._/-]+\z} } keys %by) { my ($c, $h, $odd, @d) = (0, 0, 0);
  for my $f (@{$by{$p}}) { my $x = at($f);
    if ($f->[0] eq "F" && $f->[1] eq "dotgit") { push @d, $x; next } next unless $x eq $p || index($x, "$p/") == 0;
    if ($f->[0] eq "F" && $f->[1] eq "commondir-file" && $x eq "$p/commondir" && $f->[3] =~ /\Afile [0-7]+ \Q$std\E\z/) { $c = 1 }
    elsif ($f->[0] eq "F" && $f->[1] eq "hooksdir" && $f->[3] eq "missing") { $h = 1 if $x eq "$p/hooks" } else { $odd = 1 } }
  next if $odd || !$c || !$h || @d > 1; my $w = "";
  if (@d) { next unless $d[0] =~ m{\A(/[A-Za-z0-9._/-]+)/\.git\z}; $w = $1 } $drop{$p} = $w; }
```

The drop (`:45`) is limited to records of context `$t` under `$t`, `W/.git` or `W/`. Entry order: `$seq{"$t\t$x"}{$n} = $f->[2] unless $f->[2] =~ /\A(?:$data) /` (`:46`), emitted as `F entry-order <file> #hash` (`:55`). `_snap_file`'s attrs formats (`file MODE HASH`, `link -> T (file H|dir|other|dangling)`, `missing`; `cc-exit-scan.sh:277-311`) match the regexes. E2 tests 1-5 (loop worktrees not listed; each non-layout plant listed; repeated entry is a change; no SECRET in output or baseline) pass.

**Evidence:** `scripts/lib/git-exec-state.sh:24-56`, `devcontainer-config/cc-exit-scan.sh:273-311`; E2

---

## Claim 13: "Every answers-file line for the ID that check_answer compares must read the same way ... Anything else, drop, [3], prose and an ANSWERED entry with no answer line included, prints declined: ..."

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:372`
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the "every answers-file line check_answer compares" part; the entry-side rule (drop, [3], prose, no answer line decline) is Verified by E2 test 5, and is not what this verdict concerns.
**Legibility-target:** for-author

Same mismatch as Claim 29 (which carries the code quote): for an entry whose `Opened:` is not a real day, `check_answer` compares every answers-file line, but `ges_seen_files` filters with the raw string and skips older files. E4: entry answered `seen` with `Opened: 2026-13-45` plus `Q-001: no, find out who added this first` in an answers file printed `baseline written: c158c178...` (with `Opened: 2026-12-01` the same files printed `declined: ...`).

**Evidence:** `scripts/lib/git-exec-state.sh:122-133`, `scripts/lib/dev-cycle-read.sh:1424-1427`, `:1442-1455`; E4 `probe2.2x6u/p.out`

---

## Claim 14: "The unit entered the loop at 400 code lines (dispatch 1, a0585514) ... 536 against main at 09aa2e88, 585 after review pass 1's fixes."

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:376`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the counts by the measure that reproduces them (added + removed lines of `git diff main...C` outside docs/); does not establish that this is pr-prep step 1a's exact command.
**Legibility-target:** for-orchestrator-synthesis

`git diff --numstat e9e38cce <C> -- . ':!docs'` summed added + removed: a0585514 `add 382 del 18 sum 400`, 09aa2e88 `add 481 del 55 sum 536`, 7468d58b and 014fab74 `add 524 del 61 sum 585`. The 7468d58b commit's `Size: 585` agrees.

**Evidence:** `docs/working/research-2026-12-07-git-exec-state-c2.md:376`; command output in this session (numstat sums)

---

## Claim 15a: "the upper part alone is about 430, so the split does not bring either part under the entry cap"

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:376`
**Type:** Configuration
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers the upper unit's size by the same measure as Claim 14; does not establish which test lines the author assigned to unit A.
**Legibility-target:** for-author

At HEAD the scan's change is `91	39` (130 lines) and the tag-mode test about 9, so the upper part is about 585 − 130 − 9 ≈ 446; at 09aa2e88 it was 536 − 96 − 9 ≈ 431. The figure matches 09aa2e88 and was not updated with 585. The conclusion (both parts over the ~400 entry cap) holds. Precise version: "about 445".

**Evidence:** `git diff --numstat e9e38cce 014fab74 -- devcontainer-config/cc-exit-scan.sh` (`91 39`); Claim 14's sums

---

## Claim 15b: "this replaced ges_global, which re-declared about 35 of the scan's private locals"

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:417`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the count of `_snap_*` names in `ges_global`'s `local` lines at 09aa2e88; does not establish which names the author counted.
**Legibility-target:** for-orchestrator-synthesis

At 09aa2e88, `ges_global`'s `local` lines declare 29 distinct `_snap_*` names (31 distinct `_snap_*` names appear in the whole function), e.g. `local _snap="" _snap_ws="$1" _snap_gd="" _snap_common="" _snap_tmp _snap_linkdir="" _snap_bytes=0 ...`. "About 30" is the precise figure. HEAD's lib names none (`rg '_snap_' scripts/lib/git-exec-state.sh` finds nothing), so the "no longer reads the scan's private names" part holds.

**Evidence:** `git show 09aa2e88:scripts/lib/git-exec-state.sh` (`ges_global`), `scripts/lib/git-exec-state.sh`

---

## Claim 16: "(2) GES_PERL rewritten around the tags and the entry-order record; ges_global in tag mode"

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:427`
**Type:** Staleness
**Verdict:** Stale
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the existence of `ges_global`; does not concern the rest of the plan line.
**Legibility-target:** for-author

`ges_global` no longer exists (removed in 7468d58b; `rg ges_global` finds it only in this plan line and review reports). The global files are now `_snap_extra` arguments: `git_exec_snapshot "$ws" "$ws" tags config "$HOME/.gitconfig" ...` (`scripts/lib/git-exec-state.sh:62`). The same doc's section 3 already says it was replaced; the Plan line should say "the global files as extra arguments after tags (`_snap_extra`)".

**Evidence:** `docs/working/research-2026-12-07-git-exec-state-c2.md:417`, `:427`, `scripts/lib/git-exec-state.sh:60-64`

---

## Claim 17: Pre-mortem, the scan's tag mode, items 1-7 (launcher unchanged and 217 tests; dropped only in git's layout, the four plants tested; main wins and the queues carry the URL's context; order; forged context; a renamed local prints NOT checked and the lib reads no private name; an unbuilt answer reader refuses)

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:438-444`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each item's code and named test; does not establish item 5's claim that a non-plain context is never dropped beyond the `m{\A/[A-Za-z0-9._/-]+\z}` filter read in Claim 12, and does not cover the rule-queue nuance of Claim 6.
**Legibility-target:** for-orchestrator-synthesis

Item 2's four plants are E2 test 2's cases `worktrees/in/hooks/x`, `worktrees/lw/config.worktree` (`+ a.b #`), `worktrees/in/lnk` and `x/.git  file`. Item 3's are `in/h/pre-commit` (main's absolute hooksPath through an include) and `in/u.git/hooks`. Item 4 is E2 test 5. Item 6: E2 test 9 renames `local _snap_bytes=0` and expects `NOT checked** — the check stopped before it finished`; it passes. Item 7: Claim 28. Item 1: Claims 7 and 11.

**Evidence:** `test/scripts/git-exec-state.bats:46-87`, `:117-147`, `:172-194`; E1, E2

---

## Claim 18: Pre-mortem, the image change, items 1-5 (missing files print NOT checked; physical path; GATE_CODE names both, a merge-gate- entry and image-lag diff, manifest re-bless, Host-tool-tested trailer; the bare-host install untouched; a scan death prints NOT checked)

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:448-452`
**Type:** Behavioral / Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the lib's load checks, GATE_CODE, the manifest walk, the live-verify gate's host-tool pattern and `install_claude_home`'s list; does not establish the host-side rebuild.
**Legibility-target:** for-orchestrator-synthesis

Item 1: `GES_WHY="devcontainer-config/${f##*/} is missing beside scripts/, not a regular file, or does not parse"` (`git-exec-state.sh:16`); E2 test 9's partial image case passes. Item 2: `GES_SCAN="$(cd -P -- "$(dirname -- "${BASH_SOURCE[0]}")/../.." 2>/dev/null && pwd -P)"` (`:12`), tested (decoy never runs). Item 3: `GATE_CODE='...|^devcontainer-config/cc-(exit-scan|gitdir)\.sh$'` (`dev-cycle-read.sh:1064`); `host_tools='^devcontainer-config/(cc-exit-scan\.sh|cc-gitdir\.sh|cc-push\.sh|cc-verify\.sh)'` (`hooks/live-verify-gate.sh:124`). Item 4: `CLAUDE_HOME_SRC=(global-instructions/CLAUDE.md skills workflows guides patterns hooks scripts)` (`install.sh:146`), seven entries; the staging is inside `install_devcontainer` only.

**Evidence:** `scripts/lib/git-exec-state.sh:11-20`, `scripts/lib/dev-cycle-read.sh:1064`, `hooks/live-verify-gate.sh:124`, `devcontainer-config/install.sh:146`, `:507-512`; E2

---

## Claim 19: "The snapshot runs something: it reads config with git config --file --no-includes from / and files with find, stat and sha256sum; tested with a planted hook, fsmonitor and filter"

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:453`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers that the snapshot's git calls are config reads from `/` and that the planted hook, fsmonitor and filter do not run (E2 test 10); does not establish anything about `git rev-parse` in `ges_base`, which runs in the checkout under `git_harden`.
**Legibility-target:** for-orchestrator-synthesis

The conclusion holds (E2 test 10 passes: no marker, while the unhardened `git status` control writes it). The mechanism list is short by one form: `_snap_host_config` reads without `--file`, `(cd / && git --no-pager config "${src[@]}" --no-includes --show-origin --null --list)` (`cc-exit-scan.sh:638`, `src` empty at depth 0), which under the digest's `git_harden` (`GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1`, `dev-cycle-read.sh:370`) reads no file; `_snap_worktree_of` uses `--get core.worktree` (`:378`); files are also read by `readlink`, `cat` and `read`. Precise version: "reads config only with `git config ... --no-includes` from `/`, and files with find, stat, readlink, cat and sha256sum".

**Evidence:** `devcontainer-config/cc-exit-scan.sh:378`, `:512`, `:638`, `scripts/lib/dev-cycle-read.sh:362-371`; E2 test 10

---

## Claim 20: Residuals: "value hashes are 64 unsalted bits"; "a removed branch.* entry counts as data"; "The drop matches working-tree paths as recorded, unnormalised (W/../x counts as under W)"; "An answer seen in an answers file with no answer line in the entry declines"; "a resource only worktree contexts reach is walked once per context (at most N+1 walks ...)"

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:458`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the five listed residuals against code; does not establish the timing figures (4 to 14 s, 42 s cold), which are environment measurements not re-run here.
**Legibility-target:** for-orchestrator-synthesis

`sub h16 { substr(sha256_hex($_[0]), 0, 16) }` (`git-exec-state.sh:31`): 16 hex = 64 bits, no salt. `ges_split`: `($1 == "C" && $3 ~ /^branch\./ && !($0 in c))` goes to `bd` (`:75`). Drop: `index($x, "$drop{$t}/") == 0` (`:45`), no normalisation. No entry answer line: `ANSWER_AWK` prints `unrecognized` for an answered entry with no answer (`dev-cycle-read.sh:1229`: `done ? result : "unrecognized"`), so `w` is not `keep` and `ges_baseline` prints `declined:` (`git-exec-state.sh:153`). Once per context: Claim 4's `_snap_once`.

**Evidence:** `scripts/lib/git-exec-state.sh:31`, `:45`, `:69-76`, `:147-153`, `scripts/lib/dev-cycle-read.sh:1225-1230`

---

## Claim 21: "For the dev cycle": the 7c lines are "the skill's step 0.4 lines"; "Expected: two lines, root:root 555"; "a writable one is not detected by the digest (it checks type and syntax, not owner or mode)"; "The scan's header now names the second consumer"

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:462-474`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the step reference, the Dockerfile mode, `ges_load`'s checks and the header text; does not establish the host-run results.
**Legibility-target:** for-orchestrator-synthesis

The 7c lines sit under `### 0. Start and digest`, item `4. **The digest**` (`skills/dev-cycle/SKILL.md:277`, `:440`). Mode: `-name '*.sh' ... -exec chmod 0555` with `chown -R root:root` (`Dockerfile:525-528`). `ges_load` checks `[[ -f "$f" && ! -L "$f" ]] && bash -n -- "$f"` (`git-exec-state.sh:16`), no owner or mode. Header: "the dev-cycle digest's section 7c, scripts/lib/git-exec-state.sh, is its one user" (`cc-exit-scan.sh:180-181`).

**Evidence:** `skills/dev-cycle/SKILL.md:277`, `:440-448`, `devcontainer-config/Dockerfile:525-528`, `scripts/lib/git-exec-state.sh:13-20`, `devcontainer-config/cc-exit-scan.sh:180-182`

---

## Claim 22: build-loop.sh header: GATE_CODE covers "scripts/build-loop.sh, d6.sh, dev-cycle.sh, questions.sh, anything under scripts/lib/ or skills/dev-cycle/, and devcontainer-config/cc-exit-scan.sh and cc-gitdir.sh"

**Location:** `scripts/build-loop.sh:553-557`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the header's restatement of GATE_CODE; does not establish `--approved`'s use of it beyond the test in Claim 31.
**Legibility-target:** for-orchestrator-synthesis

`GATE_CODE='^scripts/(build-loop|d6|dev-cycle|questions)\.sh$|^scripts/lib/|^skills/dev-cycle/|^devcontainer-config/cc-(exit-scan|gitdir)\.sh$'` (`scripts/lib/dev-cycle-read.sh:1064`) matches the header's list term by term.

**Evidence:** `scripts/build-loop.sh:553-557`, `scripts/lib/dev-cycle-read.sh:1064`

---

## Claim 23: "--git-exec-baseline write section 7c's baseline ... once Q-NNN is ANSWERED seen, [1] or keep on the default branch with the current hash. One line, exit 0: "baseline written: HASH", "changed again: ...", "declined: ..." or "refuse baseline: WHY"." and "1 bad usage (for --git-exec-baseline, an argument that is not one Q-NNN)"

**Location:** `scripts/dev-cycle.sh:91-92`, `:108-111`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the four outcome words, exit 0 on every outcome including a missing lib and a death, and exit 1 on bad usage or no default branch; does not establish the answers-file part of the accept rule (Claim 29), which the header does not mention.
**Legibility-target:** for-orchestrator-synthesis

Argument check: `[[ $# -eq 2 && "${2:-}" =~ ^Q-[0-9]+$ ]] || { echo "$1 needs one Q-NNN" >&2; exit 1; }` (`dev-cycle.sh:146`). Missing lib: `ges_ok || { echo "refuse baseline: ..."; exit 0; }` then `ges_run ges_baseline "${CHECK_ARGS[0]}"; exit` (`:237-238`); `ges_run` always returns 0 and prints `refuse baseline: the state was NOT checked: the check stopped ...` on a death (`git-exec-state.sh:165-167`). Each `ges_baseline` exit path prints one line (`:140-163`). E2 tests 1, 5, 8 and E4 show `baseline written:`, `declined:`, `refuse baseline:` and `changed again:` with exit 0.

**Evidence:** `scripts/dev-cycle.sh:91-92`, `:142-147`, `:226-239`, `scripts/lib/git-exec-state.sh:138-167`; E2, E4

---

## Claim 24: dev-cycle-read.sh: GATE_CODE includes the two files "because the digest's section 7c sources them"; "lib/git-exec-state.sh's GES_SEEN_OPT builds on its text (renaming "function option(") to read "seen" as keep too"

**Location:** `scripts/lib/dev-cycle-read.sh:1059-1060`, `:1166-1167`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the two cross-file references; does not establish other consumers of `OPTION_AWK`'s text.
**Legibility-target:** for-orchestrator-synthesis

`source "$GES_SCAN"` (`git-exec-state.sh:19`) after `bash -n` on both files (`:15-17`); `"${OPTION_AWK/function option(/function option0(}"` (`git-exec-state.sh:120`).

**Evidence:** `scripts/lib/dev-cycle-read.sh:1059-1064`, `:1163-1168`, `scripts/lib/git-exec-state.sh:14-20`, `:119-121`

---

## Claim 25: lib header: "cc-exit-scan.sh's git_exec_snapshot of the main checkout in tag mode ... and this container's global config, standard worktrees dropped by the scan's tags, values and path parts with an @ hashed ..., against a baseline in the common git dir that only ges_baseline writes. The reads run nothing (H1); a failed read, or a death in the scan, is "NOT checked — WHY" (H2)."

**Location:** `scripts/lib/git-exec-state.sh:3-9`
**Type:** Behavioral / Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the snapshot call, the baseline path and its single writer, and the NOT checked paths; does not establish the answers-file edge (Claim 29).
**Legibility-target:** for-orchestrator-synthesis

Main checkout: `c="$(ges_base)" && c="${c%/*}"` and `[[ "${c##*/}" == .git ]] && ws="${c%/.git}"` (`:59-60`). Baseline path: `printf '%s/cw-git-exec-state' "$c"` from `--git-common-dir` (`:68`); the only write is `mv -f -- "$t" "$b"` in `ges_baseline` (`:161`). E2 tests 9-11 (NOT checked on read failures, death, comparison failure; no plant runs) pass.

**Evidence:** `scripts/lib/git-exec-state.sh:1-9`, `:57-68`, `:156-162`; E2

---

## Claim 26: "This container's own global config and attributes, which a loop can write (hardened git reads none of them)."

**Location:** `scripts/lib/git-exec-state.sh:61-63`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `~/.gitconfig`, `$XDG_CONFIG_HOME/git/config` and `.../git/attributes` (with `$HOME/.config` when XDG is unset or empty); does not cover the system config or `GIT_CONFIG_*` (named residuals).
**Legibility-target:** for-orchestrator-synthesis

`git_exec_snapshot "$ws" "$ws" tags config "$HOME/.gitconfig" config "${XDG_CONFIG_HOME:-$HOME/.config}/git/config" attributes "${XDG_CONFIG_HOME:-$HOME/.config}/git/attributes"` (`:62-63`); `git_harden` exports `GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1` (`dev-cycle-read.sh:370`). E2 test 2's global cases register; E2 test 9 shows a broken global include prints `NOT checked — could not read config $HOME/g.inc`.

**Evidence:** `scripts/lib/git-exec-state.sh:57-67`, `scripts/lib/dev-cycle-read.sh:370`; E2

---

## Claim 27: "ges_run FUNCTION ARG: FUNCTION ARG TMPDIR in a subshell (the scan's names stay there), all temp dirs under it; both return 0, so non-zero is a death (set -u): NOT checked."

**Location:** `scripts/lib/git-exec-state.sh:164-167`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers deaths in the subshell and the cleanup of `ges_run`'s dir; does not establish that `ges_baseline`'s `mktemp -- "$b.XXXXXX"` (a file in the common dir, removed on a failed write) is under it, which the comment does not claim for files.
**Legibility-target:** for-orchestrator-synthesis

`d="$(mktemp -d)" ...; ( export TMPDIR="$d"; "$1" "$2" "$d" ) || rc=$?; rm -rf -- "$d"` then `[[ "$rc" -eq 0 ]] || echo "$w the check stopped before it finished (exit $rc)"` (`:166-167`). `ges_section` and `ges_baseline` end every path in `return 0`/`return` after an `echo` (read whole, `:79-105`, `:138-163`). The scan's own `mktemp -d` (`cc-exit-scan.sh:1032`) honours `TMPDIR`. E2 test 9 (renamed declaration → "the check stopped before it finished") passes.

**Evidence:** `scripts/lib/git-exec-state.sh:79-105`, `:138-167`, `devcontainer-config/cc-exit-scan.sh:1032`; E2 test 9

---

## Claim 28: "OPTION_AWK with one more word: an answer starting "seen" ... reads as keep, by the option rule's word test ... Empty when either is not in the shape this builds on." and `ges_baseline`'s guard "the answer reader could not be built from ANSWER_AWK"

**Location:** `scripts/lib/git-exec-state.sh:116-121`, `:140`
**Type:** Behavioral / Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the `seen` → `keep` rewrite, the word test (`seenx` declines), and the emptiness guard; does not establish behaviour if `OPTION_AWK` gains a second `function option(` (the substitution replaces only the first).
**Legibility-target:** for-orchestrator-synthesis

`if (tolower(substr(s, 1, 4)) == "seen") s = "keep" substr(s, 5); return option0(s)` (`:119`), so `seenx` becomes `keepx` and `option0`'s word test returns `unrecognized`. Guard: `[[ "$ANSWER_AWK" == "$OPTION_AWK"?* && "$GES_SEEN_OPT" == *"function option0("* ]] || GES_SEEN_AWK=""` (`:121`) and `[[ -n "$GES_SEEN_AWK" ]] || { ges_refuse "the answer reader could not be built from ANSWER_AWK"; return; }` (`:140`). E2 test 5 (`seenx` declines; `[1]`, `Seen, thanks`, `keep` write) passes.

**Evidence:** `scripts/lib/git-exec-state.sh:116-121`, `:138-140`, `scripts/lib/dev-cycle-read.sh:1169-1184`; E2 test 5

---

## Claim 29: "ges_seen_files ID OPENED: 0 when every answers-file line for ID (answers_index's rows, those check_answer compares: a file changed on or after OPENED, or any when OPENED is empty) also reads seen, [1] or keep; else 1." (and `ges_baseline`'s comment: "in every answers-file line check_answer compares")

**Location:** `scripts/lib/git-exec-state.sh:122-123`, `:134-136`
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the equivalence "these are the rows check_answer compares" for an entry whose `Opened:` is present but not a real day; for a real `Opened:` date or none, the filter matches `check_answer`'s (E2 test 5, E4 first run).
**Legibility-target:** for-author

`ges_baseline` passes the raw third line of the `ANSWER_AWK` output: `o="$(sed -n 3p <<<"$t")"` (`:151`), and `ges_seen_files` filters on it: `[[ -n "$2" && "$d" < "$2" && "$c" < "$2" ]] && continue` (`:129`; excerpt ends :129, enclosing `ges_seen_files` continues to :133 — read). `check_answer` first applies the date rule: `realday "$opened" || opened=""  # the lib's one date rule: 2026-00-12 is no date` (`dev-cycle-read.sh:1427`), and with an empty `opened` it compares every row (`[[ -n "$opened" && "$d" < "$opened" ]]`, `:1446`). So for `Opened: 2026-13-45`, `check_answer` compares a file dated 2026-12-08 while `ges_seen_files` skips it (`"2026-12-08" < "2026-13-45"`). E4: an entry `seen` plus an answers file `Q-001: no, find out who added this first` gives `declined:` with `Opened: 2026-12-01` and `baseline written: c158c178...` with `Opened: 2026-13-45` (`--check-answer` read `unrecognized Q-001` both times, since a prose file line never conflicts there, which is why `ges_seen_files` is the only guard). The baseline is accepted against an owner objection when the `Opened:` date is malformed. Fix: pass `check_answer`'s effective date (apply `realday` to `o`, or empty it), or have `ges_seen_files` compare every row when the date is not a real day.

**Evidence:** `scripts/lib/git-exec-state.sh:122-136`, `:147-153`, `scripts/lib/dev-cycle-read.sh:251`, `:1424-1455`; E4 `probe2.2x6u/p.out`

---

## Claim 30: "ges_baseline ID DIR: write the baseline only when entry ID is ANSWERED on main's commit (check_answer refuses a malformed or duplicated entry), its answer starts seen, [1] or keep ... and its one hash line is the current hash. One line, exit 0: written, changed again, declined (another answer), or refuse (a fault or an entry not ready)."

**Location:** `scripts/lib/git-exec-state.sh:134-137`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the entry-side rule, the hash-line checks, the one-line outcomes and the refusal on `check_answer`'s skip lines; the answers-file part of the same sentence is Claim 29's verdict.
**Legibility-target:** for-orchestrator-synthesis

`case "$out" in "keep $1"|"done $1"|"drop $1"|"unrecognized $1") ;; "open $1"|*" $1 from "*) ges_refuse "... not marked ANSWERED ..."` and the skip text `ges_refuse "${out//$'\n'/ }"` (`:142-145`); `[[ "$w" == keep ]] && ges_seen_files "$1" "$o" || { echo "declined: ..."; return; }` (`:153`); one hash line (`:154-156`); `[[ "$h" == "$hs" ]] || { echo "changed again: ..."` (`:159`). E2 tests 5 and 8 pass.

**Evidence:** `scripts/lib/git-exec-state.sh:134-163`; E2 tests 5, 8

---

## Claim 31: SKILL.md step 0.1's PATHS line is GATE_CODE's, and the release paste counts "all eleven checks ... (the cd, the tip, PATHS' eight and the installer)"

**Location:** `skills/dev-cycle/SKILL.md:301`, `:321`, `:326-327`, `:918`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the PATHS literal, the count 11 = 1 + 1 + 8 + 1, the paste's `case "$n" in 11)`, and the merge-entry slug rule's GATE_CODE copy; does not establish the paste on a host.
**Legibility-target:** for-orchestrator-synthesis

PATHS has eight words (six old plus `devcontainer-config/cc-exit-scan.sh devcontainer-config/cc-gitdir.sh`). The test derives the count: `L="$P devcontainer-config/install.sh"; n=$(( $(wc -w <<<"$L") + 2 ))` (`test/scripts/build-loop-orchestrator.bats:667`). E5's four tests (PATHS = GATE_CODE, the paste, its prose, the slug rule) pass.

**Evidence:** `skills/dev-cycle/SKILL.md:301`, `:321`, `:326-327`, `:918`, `test/scripts/build-loop-orchestrator.bats:611-616`, `:667-668`; E5 `bats-orch.out`

---

## Claim 32: SKILL.md 7c lines: "on "changed" or "no baseline", if the newest entry carrying its Git exec state hash: line is ANSWERED on main, run dev-cycle.sh --git-exec-baseline Q-NNN ... Otherwise, or on "changed again", file one you: fyi entry ... a refuse baseline: or declined: line is one agent work item unless one names that entry ... NOT checked is an agent work item."

**Location:** `skills/dev-cycle/SKILL.md:446-448`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that every outcome word the code prints (`changed:`, `no baseline:`, `unchanged:`, NOT checked, and the four baseline-mode lines) has a skill reading; does not establish the cycle agent's behaviour.
**Legibility-target:** for-orchestrator-synthesis

Section words: `changed: the baseline ... is missing` (`git-exec-state.sh:85`), `no baseline: the first run` (`:88`), `unchanged:` (`:96`), `changed: what git reads ...` (`:99`), `$GES_NC` (`:10`). Baseline words: Claim 23. The skill's line 448 copies the hash line or the NOT checked line, matching `echo "$GES_HASHLINE $h"` (`:104`).

**Evidence:** `skills/dev-cycle/SKILL.md:443-448`, `scripts/lib/git-exec-state.sh:79-105`

---

## Claim 33: 09aa2e88 commit message: "Off, the launcher's records and walk are unchanged (all 217 launcher tests pass; a new test compares the two modes)"; "GES_PERL drops a worktree context's records ... only when the private dir is in git's layout, and adds one entry-order record per config file"; "--git-exec-baseline accepts only an answer starting seen, [1] or keep; anything else prints "declined: ..."; "Size: 536"

**Location:** commit `09aa2e88` message
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the message against HEAD's code and the 09aa2e88 tree for the accept rule; does not re-run the 217 tests on 09aa2e88 itself (run on HEAD, whose scan differs by 7468d58b's changes).
**Legibility-target:** for-orchestrator-synthesis

The scan, GES_PERL and size parts hold (Claims 7, 11, 12, 14). "Anything else prints declined" was short at 09aa2e88: answers-file lines were not checked by `seen` reading then, which 7468d58b's message names ("OPTION_AWK read seen and prose alike, so a prose objection there never conflicted (security 1)") and fixes; at HEAD the malformed-`Opened:` edge (Claim 29) still lets a prose objection in an answers file through. Precise version: "an entry answer other than seen, [1] or keep prints declined".

**Evidence:** `git log -1 09aa2e88`, `git log -1 7468d58b`; Claims 7, 11, 12, 14, 29

---

## Claim 34a: 7468d58b: "An answers-file line for the entry that does not read seen, [1] or keep now declines too ... Tested."

**Location:** commit `7468d58b` message, bullet 1
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers answers-file lines that `check_answer` compares, for an entry with a malformed `Opened:` date; for a real date or none, the bullet holds (E2 test 5).
**Legibility-target:** for-author

Same mechanism as Claim 29: with `Opened: 2026-13-45` a prose objection in an answers file does not decline (E4 printed `baseline written:`). The test covers only a real `Opened:` date (`printf ... **Opened:** 2026-12-01 ...`, `test/scripts/git-exec-state.bats:120`).

**Evidence:** `scripts/lib/git-exec-state.sh:129`, `:151`, `scripts/lib/dev-cycle-read.sh:1427`; E4

---

## Claim 34b: 7468d58b: "The container's global config and attributes are extra files passed to git_exec_snapshot after "tags" (_snap_extra), recorded in the main context; ges_global ... is gone ... Tag mode now needs exactly "tags"."; "GES_SEEN_OPT builds on OPTION_AWK's text with a load-time guard"; "The context resets after the embedded pass; the scan header lists the new shared locals and the per-context walk cost"

**Location:** commit `7468d58b` message, bullets 2-4
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers each bullet against HEAD; does not establish the review findings they cite.
**Legibility-target:** for-orchestrator-synthesis

See Claims 1, 2 (exact `tags`; 09aa2e88 had `local _snap_tagon="${3:+1}"`), 8, 9, 28. The header's cost line: "A resource only worktree contexts reach is walked once per context." (`cc-exit-scan.sh:190-191`).

**Evidence:** `devcontainer-config/cc-exit-scan.sh:163-192`, `:1001`, `:1059`, `scripts/lib/git-exec-state.sh:116-121`; `git show 09aa2e88:devcontainer-config/cc-exit-scan.sh` line 979

---

## Claim 34c: 7468d58b: "A declined or refused line is one work item unless one names the entry, and an explanation is a new fyi entry carrying the hash line"; "An entry-order change prints a one-line legend; a link planted in a worktree's private dir is tested"; "Size: 585"

**Location:** commit `7468d58b` message, bullets 5-6 and Size
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the skill line, the legend line, the test case and the size; does not establish rendering of the legend.
**Legibility-target:** for-orchestrator-synthesis

Skill: "a `refuse baseline:` or `declined:` line is one agent work item unless one names that entry (for `declined:`: revert the change, or file the explanation as a new `you: fyi` entry carrying the hash line)" (`SKILL.md:447`). Legend: `[[ "$out" != *" entry-order "* ]] || echo "(entry-order: ...)"` (`git-exec-state.sh:101`). Test: `'worktrees/in/lnk|ln -s x .git/worktrees/in/lnk'` (`git-exec-state.bats:79`), passing in E2. Size: Claim 14.

**Evidence:** `skills/dev-cycle/SKILL.md:447`, `scripts/lib/git-exec-state.sh:101`, `test/scripts/git-exec-state.bats:79`; E2

---

## Claims Requiring Attention

### Incorrect
- **Claim 29** (`scripts/lib/git-exec-state.sh:122-123`, `:129`, `:151`): `ges_seen_files` filters answers-file rows on the raw `Opened:` text, while `check_answer` empties a date that is not a real day (`realday`, `dev-cycle-read.sh:1427`) and then compares every row. With `Opened: 2026-13-45`, an entry answered `seen` and an answers-file prose objection writes the baseline (E4). Apply `realday` to `o` before the call (or compare all rows when it fails).
- **Claim 13** (`docs/working/research-2026-12-07-git-exec-state-c2.md:372`) and **Claim 34a** (commit 7468d58b, bullet 1): both say every answers-file line `check_answer` compares must read seen/[1]/keep; false for the same malformed-date case. Falls away with the Claim 29 fix.

### Stale
- **Claim 16** (`docs/working/research-2026-12-07-git-exec-state-c2.md:427`): the Plan still says "`ges_global` in tag mode"; `ges_global` was removed in 7468d58b (global files are now `_snap_extra` arguments).

### Mostly Accurate
- **Claim 6** (`devcontainer-config/cc-exit-scan.sh:189-190`): "every queue carries its entry's context": the insteadOf rule queue (`_snap_rbases`/`_snap_rpfx`, `:456`) carries none. Hits take the URL's context. Say "every URL, name and rewrite-hit queue".
- **Claim 15a** (`docs/working/research-2026-12-07-git-exec-state-c2.md:376`): "the upper part alone is about 430" is the 09aa2e88 figure; at 585 it is about 445. The conclusion holds.
- **Claim 15b** (`docs/working/research-2026-12-07-git-exec-state-c2.md:417`): "about 35" private locals; `ges_global` declared 29 (31 named).
- **Claim 19** (`docs/working/research-2026-12-07-git-exec-state-c2.md:453`): "reads config with git config --file --no-includes": `_snap_host_config`'s top-level read has no `--file` (reads no file under `git_harden`); files are also read with readlink and cat. The conclusion (nothing runs) holds by E2 test 10.
- **Claim 33** (commit 09aa2e88): "anything else prints declined" was short for answers-file lines at that commit (fixed in 7468d58b), and still is for Claim 29's edge.

### Unverifiable
- None. (The research doc's timing figures, 4 to 14 s and 42 s, were not checked; they are named in Claim 20's Scope.)

---

## Goal-Alignment Note
- Success criterion (restated verbatim): a code-fact-check report saved to /workspace/.worktrees/wt-2026-12-07-git-exec-state-c2/docs/reviews/code-fact-check-report-2026-12-08-git-exec-state-c2-final-r3.md, structured per the code-fact-check skill, with `Commit: 014fab74` at the top.
- Answered: yes. All six focus areas were checked; five executions (the 217 launcher and host-tool tests, the 11 git-exec-state tests, an old-vs-new and tag-vs-launcher scan comparison, a malformed-`Opened:` accept probe, and the four GATE_CODE/paste orchestrator tests).
- Out of scope: review artifacts under docs/reviews/, dispatch-1 history sections of the research doc, the host-side `Host-tool-tested:` check and the in-image `stat` check (need the host or the released image).
- Escalate: Claim 29 (a baseline accepted against an answers-file objection when the entry's `Opened:` date is malformed) is the one behavioural mismatch; it needs an honest slip in a hand-written date plus an objection in an answers file, so it reads as amber, not red.
- Decisions I made: execution logs stay in the scratch dir (the brief allows only this report in the repo). `**Commit:** 014fab74` is placed directly under the title so it is both "at the top" and the skill's first heading stays `# Code Fact-Check Report`. Commit messages are verdicted against HEAD's behaviour, with the at-commit state noted where it differs.
