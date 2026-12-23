Commit: 0db1227d

# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-12-07-git-exec-state-c2 (claude-workflows)
**Scope:** branch feat/git-exec-state-c2, `git diff main...HEAD` (merge base e9e38cce, HEAD 0db1227d), minus docs/reviews/; plus the commit messages of 09aa2e88, 7468d58b and 721552cc
**Checked:** 2026-12-08
**Total claims checked:** 34
**Summary:** 28 verified, 5 mostly accurate, 0 stale, 1 incorrect, 0 unverifiable

Hallucination-pattern log read (`docs/reviews/hallucination-patterns.md`). The count family it logs (numbers quoted in docs) was checked against "217 tests", "62 added and 34 removed", "536 / 585 / 595" and "about 430 / about 450": every count matches. No claim below invents a symbol, flag or API, so the log is not updated.

Execution provenance. All runs are in this sandbox. Output is captured under `/tmp/claude-scratch-c2/2026-12-07-git-exec-state-c2/g2/`. Each probe ran under `timeout` in a fresh `mktemp -d` dir under that scratch dir, with a `git archive HEAD` copy of the files it needs. Every run finished, and none is left running.

- E1 `timeout 1500 bats test/scripts/git-exec-state.bats` · cwd worktree root · exit 0 · 2026-12-08T08:57:13Z · `E1-ges-bats.out` (11/11 ok)
- E2 `timeout 2400 bats test/cc-isolated-functions.bats test/cc-host-tool-sources.bats` · cwd worktree root · exit 0 · 2026-12-08T08:57:13Z · `E2-launcher-bats.out` (1..217, 217 ok, 0 not ok)
- E3 `timeout 900 bats -f 'GATE_CODE|nine|eleven|image-lag|paste' test/scripts/build-loop-orchestrator.bats` · cwd worktree root · exit 0 · ~2026-12-08T09:00Z · `E3-orch-bats.out` (7/7 ok, including the PATHS-line and slug-rule GATE_CODE tests)
- E4 mutation: in an archive copy (`mut.*`), the line `realday "$o" || o=""` in `ges_baseline` replaced by `:`, then `timeout 600 bats -f 'only an answer starting seen' test/scripts/git-exec-state.bats` · cwd the copy · exit 1 (the test fails at its line 138: `baseline written:` where `declined:` is expected) · `E4-mutation-realday.out`
- E5 probes `test/scripts/probe.bats` (P1-P3, outcome words for answers-file options) · cwd `probe.ux25ux` · exit 0 · `E5-probe-outcome-words.out`
- E6 probes `test/scripts/probe2.bats` (P4 hash line only in a fence, P5 hash line in prose) · cwd `probe.ux25ux` · exit 0 · `E6-probe-fence.out`
- E7 old scan (main's `cc-exit-scan.sh` + `cc-gitdir.sh`) vs HEAD's, launcher mode and tag mode, on one repo with an inside and an outside linked worktree, an embedded repo, one embedded inside a worktree, a bare local remote, path-valued remote names, an insteadOf rule with a relative base and an include (`mk.sh`) · cwd `oldnew.bbK51u` · all three snapshots exit 0 · `E7-oldnew.out`, `E7-old.out`, `E7-new.out`, `E7-tags.out`. Old and new are byte-identical (81 records each). Tag-mode output with its added fields stripped equals the new launcher-mode output. Contexts: 59 `-`, 12 `.../worktrees/in` and 3 `.../worktrees/lw`.

---

## Claim 1: "Tag mode (git_exec_snapshot's third argument "tags"; the dev-cycle digest's section 7c, scripts/lib/git-exec-state.sh, is its one user, and the launcher never sets it)"

**Location:** `devcontainer-config/cc-exit-scan.sh:180-182`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers every call site of `git_exec_snapshot` in the repo outside docs/; does not establish what callers outside this repo (none known) pass.
**Legibility-target:** for-orchestrator-synthesis

The only call that passes a third argument is the lib's `git_exec_snapshot "$ws" "$ws" tags config "$HOME/.gitconfig" ...` (`scripts/lib/git-exec-state.sh:63`). The launcher passes two: `git_before="$(git_exec_snapshot "$ws" "$lws" 2>"$snap_err")"` (`devcontainer-config/cc-isolated.sh:938`) and `after="$(git_exec_snapshot "$ws" "$lws" 2>"$errf")"` (`devcontainer-config/cc-exit-scan.sh:1341`). The remaining calls are tests: the launcher tests pass one or two arguments, and `test/scripts/git-exec-state.bats:146,150` exercise tag mode and the misspelt mode (paraphrased — no quote available because the claim covers the absence of any other caller, from `rg -n git_exec_snapshot --glob '!docs/**'`).

**Evidence:** `scripts/lib/git-exec-state.sh:63`, `devcontainer-config/cc-isolated.sh:938`, `devcontainer-config/cc-exit-scan.sh:1341`, `test/scripts/git-exec-state.bats:146-150`

---

## Claim 2: "every record ends with one more field, its context: "-", or the private git dir (%q) of the linked worktree (a dir directly under a worktrees/ dir) whose walk reached it. A C record also gets, before that, its entry's position in its file"

**Location:** `devcontainer-config/cc-exit-scan.sh:183-186`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the record shape emitted in tag mode (every record goes through `_snap_add`) and how the two context sources compute the tag; does not establish that the tag is right for every possible walk path (see Claim 3).
**Legibility-target:** for-orchestrator-synthesis

`_snap_add() { if [ -n "$_snap_tagon" ]; then _snap+="$1"$'\t'"$_snap_tag"$'\n'; else _snap+="$1"$'\n'; fi }` (`:196-198`). The C position is appended before `_snap_add`: `n=$((n + 1)); [ -z "$_snap_tagon" ] || rec+=$'\t'"$n"` (`:523`). The nested walk computes the tag as "directly under worktrees/": `f="${g#"$real"/}"; _snap_tag="$(printf '%q' "$real/${f%%/*}")"` (`:889`). The embedded pass uses `[ "${_snap_q##*/}" = worktrees ]` and `_snap_tag="$(printf '%q' "$g")"` (`:1053-1054`). E7: all 74 records with 4+ fields carry a context (59 `-`, 12 `worktrees/in`, 3 `worktrees/lw`), and stripping the fields gives the launcher output exactly.

**Evidence:** `devcontainer-config/cc-exit-scan.sh:196-198`, `:523`, `:889`, `:1053-1054`; `E7-oldnew.out`, `E7-tags.out`

---

## Claim 3: "What the main context reached is never walked again in a worktree's (_snap_once); a worktree's context covers the nested walk of its private dir and the embedded-repo pass for a .git naming it, with the remotes they queue; every URL, name and rewrite-hit queue carries its entry's context ...; a rewrite rule has none, and a URL it rewrites keeps its own. A resource only worktree contexts reach is walked once per context."

**Location:** `devcontainer-config/cc-exit-scan.sh:186-192`
**Type:** Behavioral / Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `_snap_once`'s keying, the three per-entry tag queues, the rule queue, and the resets after the embedded pass; does not establish every path a main-context walk can take after a worktree walk, beyond the tests' cases (an include-set absolute hooksPath and a bare remote inside a loop worktree).
**Legibility-target:** for-orchestrator-synthesis

`_snap_once` refuses a key that either `-` or the current context holds: `[ -z "${_snap_seen["-|$1"]:-}" ] && [ -z "${_snap_seen["$_snap_tag|$1"]:-}" ] || return 1` (`:203`). The queues carry tags: `_snap_urls+=("$1"); _snap_ubases+=("$2"); _snap_utags+=("$_snap_tag")` (`:447`), `_snap_names+=("$val"); _snap_ntags+=("$_snap_tag")` (`:540`, also `:832`) and `_snap_hit_g+=("${_snap_utags[ui]}")` (`:485`). `_snap_walk_hits` sets `_snap_tag="${_snap_hit_g[h]}"` (`:498`), so a rewritten URL keeps its URL's context. The rule queue stores no tag: `_snap_rbases+=("$1"); _snap_rpfx+=("$2")`, deduped in `_snap_rwseen` (`:455-457`). The names loop restores each entry's tag with `_snap_tag="${_snap_ntags[$i]}"` (`:1072`), and the embedded pass resets it with `_snap_tag=-` (`:1061`). E1 tests 2 and 3 pass, including the cases `in/h/pre-commit` (main's include-set absolute hooksPath into a loop worktree), `in/u.git/hooks`, and path-valued `remote.pushDefault`/`branch.*.pushRemote`.

**Evidence:** `devcontainer-config/cc-exit-scan.sh:203`, `:447`, `:455-457`, `:485`, `:494-501`, `:540`, `:832`, `:1061`, `:1072`; `E1-ges-bats.out`

---

## Claim 4: "Off, the records and the walk are as before."

**Location:** `devcontainer-config/cc-exit-scan.sh:192-193`
**Type:** Invariant
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** The records part is verified on E7's repo and by 217 launcher tests. The walk-order part is imprecise inside the embedded-repo loop. The verdict does not establish identity on repos unlike E7's.
**Legibility-target:** for-orchestrator-synthesis

Records: on E7's repo, main's scan and HEAD's scan give byte-identical output (`cmp old/new exit 0`, 81 records each), and E2 shows 217/217 launcher tests passing. With tag mode off, `_snap_tag` stays `-` everywhere: `_snap_nested` sets it only `if [ -n "${2:-}" ] && [ -n "$_snap_tagon" ]` (`:889`), and the embedded pass does the same (`:1054`). The order of calls inside the embedded loop did change. Main called `_snap_dotgit "$f"` first (main's line 1000). HEAD calls `_snap_dotgit_target` and `_snap_container_target` first, then `_snap_dotgit "$f" || { rc=1; break; }` (`:1049-1055`). Both orders produce the same records. They can fail with a different reason, though. For an oversized `.git` file, `_snap_first_line` now fails first ("too large to read", `:261`), where before `_snap_file`'s size check failed first. Both outcomes fail closed. A precise version: "Off, the records are as before; within the embedded pass, a `.git` entry's target is read before its record is taken."

**Evidence:** `devcontainer-config/cc-exit-scan.sh:889`, `:1047-1061`, `:257-267`; `git show main:devcontainer-config/cc-exit-scan.sh` line 1000; `E7-oldnew.out`; `E2-launcher-bats.out`

---

## Claim 5: "_snap_once <key>: 0, marking <key> as walked in this context, when neither the main context nor this one walked it yet; else 1."

**Location:** `devcontainer-config/cc-exit-scan.sh:200-205`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the function body; does not establish that every former seen-set use was converted (the rule set `_snap_rwseen` intentionally was not, Claim 3).
**Legibility-target:** for-orchestrator-synthesis

`[ -z "${_snap_seen["-|$1"]:-}" ] && [ -z "${_snap_seen["$_snap_tag|$1"]:-}" ] || return 1` then `_snap_seen["$_snap_tag|$1"]=1` (`:203-204`). Callers use it for keys h:, u:, t:, c:, n: and g: (`:365`, `:446`, `:499`, `:511`, `:884`, `:901`).

**Evidence:** `devcontainer-config/cc-exit-scan.sh:200-205`, `:365`, `:446`, `:499`, `:511`, `:884`, `:901`

---

## Claim 6: "With a second argument (a worktrees/ dir) in tag mode, each git dir is walked in the context of the linked worktree it sits in: <real>/<first part>."

**Location:** `devcontainer-config/cc-exit-scan.sh:878-879`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `_snap_nested`'s tag computation and its only tagged call; does not establish behaviour for a worktrees/ dir reached through a link (an untagged `_snap_nested "$c"` call, `:959`).
**Legibility-target:** for-orchestrator-synthesis

`local d="$1" real list f g _snap_tag="$_snap_tag"` (`:881`) scopes the change, and `if [ -n "${2:-}" ] && [ -n "$_snap_tagon" ]; then f="${g#"$real"/}"; _snap_tag="$(printf '%q' "$real/${f%%/*}")"; fi` (`:889`) sets it. The only tagged call is `_snap_nested "$real/worktrees" tag` (`:963`). E7's tagged output carries `.../.git/worktrees/in` and `.../.git/worktrees/lw`.

**Evidence:** `devcontainer-config/cc-exit-scan.sh:880-892`, `:963`; `E7-oldnew.out`

---

## Claim 7: "\"tags\" turns on tag mode ...; each kind and file after it is recorded in the main context like the checkout's own (a config walked with its includes, an attributes file), when it exists" — together with the misspelt-mode refusal (721552cc: "git_exec_snapshot refuses a third argument other than \"tags\"")

**Location:** `devcontainer-config/cc-exit-scan.sh:995-1003`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `_snap_extra`'s two kinds, the main context it runs in, the "when it exists" rule, and the refusal of a third argument other than `tags`; does not establish where relative values inside an extra config resolve for embedded repos (a recorded residual, Claim 17).
**Legibility-target:** for-orchestrator-synthesis

The mode check is `[ "${3:-}" != tags ] || _snap_tagon=1` followed by `[ "$#" -le 2 ] || [ -n "$_snap_tagon" ] || { _snap_fail 'unknown snapshot mode %s' "$3"; return 1; }` (`:1002-1003`). `_snap_extra "${@:4}"` runs after `_snap_host_config` and before the embedded pass (`:1039-1040`). At that point `_snap_tag` is still the function's initial `-`: `_snap_nested` and `_snap_walk_hits` only shadow it locally (`:881`, `:494`). `_snap_extra` records through `_snap_opt`, which acts only "for a path that exists" (`:314-317`). A config goes through `_snap_config "$2" "$_snap_ws"`, which follows include.path (`:533`). An odd count fails with `'an extra file kind without a file'` (`:985`). In E1, test 7 passes: `run git_exec_snapshot "$R" "$R" tag config ...` gives status 1 and `unknown snapshot mode tag`. Test 2 passes for the global cases `core.pager`, `alias.z` (through the global include), `$HOME/ga` and `.config/git/attributes`.

**Evidence:** `devcontainer-config/cc-exit-scan.sh:974-1003`, `:1036-1045`, `:314-317`; `test/scripts/git-exec-state.bats:150-151`; `E1-ges-bats.out`

---

## Claim 8: "scripts/lib/git-exec-state.sh sources the exit scan from ../../devcontainer-config/, as in the repo." (the staging lines in install_devcontainer)

**Location:** `devcontainer-config/install.sh:510-512`
**Type:** Behavioral / Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers where the two files land in the stage and that they come from the commit, not the working tree; does not establish ownership and modes in a built image (a host step the research doc lists).
**Legibility-target:** for-orchestrator-synthesis

The stage commands are `mkdir "$stage/claude-home/devcontainer-config" || exit 1` and `extract_commit "$STAGED_COMMIT" "$stage/claude-home/devcontainer-config" devcontainer-config/cc-exit-scan.sh devcontainer-config/cc-gitdir.sh` (`:511-512`). `extract_commit` reads from the commit through `git archive` and moves each file by basename: `mv "$dir/.extract/$item" "$dir/$(basename "$item")"` (`:268-297`). The lib resolves the scan at `$(cd -P -- "$(dirname -- "${BASH_SOURCE[0]}")/../.." ...)/devcontainer-config/cc-exit-scan.sh` (`scripts/lib/git-exec-state.sh:12`). E2 passes the staging assertions at `test/cc-isolated-functions.bats:902` and `:921`: the stub content lands there, and an uncommitted edit is not staged.

**Evidence:** `devcontainer-config/install.sh:268-297`, `:507-512`; `scripts/lib/git-exec-state.sh:12`; `test/cc-isolated-functions.bats:902`, `:921`; `E2-launcher-bats.out`

---

## Claim 9: Research §5 option A: "62 added and 34 removed lines in the scan at 09aa2e88; launcher output unchanged with the flag off (the 217 launcher tests, and the fact-check's run of the old and new scan on one repo), and tag mode only adds fields (a test compares the two modes)"

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:23`
**Type:** Configuration / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the line count, the 217-test count and its pass, an independent old-vs-new run, and the mode-comparison test; does not establish the walk-order nuance (Claim 4).
**Legibility-target:** for-orchestrator-synthesis

`git diff --numstat e9e38cce 09aa2e88 -- devcontainer-config/cc-exit-scan.sh` gives `62	34`. E2 has 1..217 with 217 ok, from 208 tests in `cc-isolated-functions.bats` and 9 in `cc-host-tool-sources.bats`. E7 repeats the old-vs-new run: byte-identical. The comparison test is `test/scripts/git-exec-state.bats:141-152` ("tag mode only adds fields"), which passes in E1.

**Evidence:** `docs/working/research-2026-12-07-git-exec-state-c2.md:23`; `test/scripts/git-exec-state.bats:141-152`; `E2-launcher-bats.out`, `E7-oldnew.out`

---

## Claim 10: Research §5: "the wrapper's job shrinks to: for each worktree context P whose records under P are only P/commondir holding ../.., P/hooks missing and other missing hooks dirs, with at most one .git naming P, drop that context's records under P or under the .git's working tree; hash; and turn each config file's entries, in order and without the data-only keys, into one entry-order record"

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:27`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers GES_PERL's drop condition, drop extent and entry-order record. It does not establish that "a .git naming P" is checked by content. A `dotgit` record counts if it is in P's context, which the scan only assigns to a `.git` whose target is P. It also does not establish the drop of a context whose P is not plain bytes (never dropped, by design).
**Legibility-target:** for-orchestrator-synthesis

GES_PERL (`scripts/lib/git-exec-state.sh:38-44`) collects each `dotgit` F record of context P into `@d` (`push @d, $x`). It skips records not under P (`next unless $x eq $p || index($x, "$p/") == 0`). It sets `$c` only for `commondir-file` `"$p/commondir"` matching `/\Afile [0-7]+ \Q$std\E\z/` with `$std = h16("../..\n")`, and `$h` for `hooksdir` `"$p/hooks"` `missing`. It allows other missing hooksdirs and marks anything else `$odd`. Then `next if $odd || !$c || !$h || @d > 1` and `$drop{$p} = $w`. The drop is `next if exists $drop{$t} && ($x eq $t || index($x, "$t/") == 0 || ($drop{$t} ne "" && ($x eq "$drop{$t}/.git" || index($x, "$drop{$t}/") == 0)))` (`:46`). Entry order is `$seq{"$t\t$x"}{$n} = $f->[2] unless $f->[2] =~ /\A(?:$data) /` (`:47`). The record is built at `:56` as `"F\tentry-order\t$cf\t" . hn(join("\n", ...sort { $a <=> $b }...))`. In E1, tests 3 and 5 pass (loop worktrees dropped; a repeated entry gives `~ entry-order`).

**Evidence:** `scripts/lib/git-exec-state.sh:31-57`; `test/scripts/git-exec-state.bats:86-97`, `:109-114`; `E1-ges-bats.out`

---

## Claim 11: Research §6: "Every answers-file line for the ID that check_answer compares (its window, with an Opened: that is no real day blanked as it does) must read the same way"

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:31`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the window predicate and the realday blanking in `ges_baseline`/`ges_seen_files` against `check_answer`'s; does not establish which outcome word a conflicting option line produces (Claim 12).
**Legibility-target:** for-orchestrator-synthesis

`check_answer` blanks the date with `realday "$opened" || opened=""` (`scripts/lib/dev-cycle-read.sh:1437`). Its window skips a row when `[[ -n "$opened" && "$d" < "$opened" ]]` and `[[ "$c" < "$opened" ]] && continue` (`:1456-1459`). `ges_baseline` does `realday "$o" || o=""` (`scripts/lib/git-exec-state.sh:155`). `ges_seen_files` skips with `[[ -n "$2" && "$d" < "$2" && "$c" < "$2" ]] && continue` (`:131`), the same predicate. `o` is line 3 of `GES_SEEN_AWK`'s output (`sed -n 3p`, `:153`), which is ANSWER_AWK's `print opened` (`dev-cycle-read.sh:1228`). E4: removing the realday line makes the unreal-`Opened:` case write a baseline (`baseline written: 2943…`) instead of declining, so the line is load-bearing and pinned by the test.

**Evidence:** `scripts/lib/dev-cycle-read.sh:1228`, `:1437`, `:1453-1459`; `scripts/lib/git-exec-state.sh:127-135`, `:149-156`; `E4-mutation-realday.out`

---

## Claim 12: Research §6: "Anything else, drop, [3], prose and an ANSWERED entry with no answer line included, prints declined: ...; revert or explain the change, a word of its own"

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:31`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** True for every answer in the entry and for prose (unrecognized) answers-file lines. Not true for an answers-file line that reads as an option disagreeing with the entry's reading. This does not affect whether a baseline is written: none is.
**Legibility-target:** for-orchestrator-synthesis

The listed entry answers decline (E1 test 6). An answers-file line holding an option is different: `check_answer` skips first, and `ges_baseline` maps any skip to `refuse baseline:`, as in `*) out="${out#"skip $1: "}"; ges_refuse ...` (`scripts/lib/git-exec-state.sh:147`). The skip comes from `check_answer`'s `if [[ -n "$src" && "$hit" != open && "$hit" != "$fr" && "$fr" != unrecognized ]]; then echo "skip $a: its entry in $where reads $hit but $src reads $fr"` (`dev-cycle-read.sh:1470`). E5 shows three cases. Entry `seen` with answers file `Q-001: [2]` gives `refuse baseline: its entry ... reads unrecognized but ...:1 reads drop`. Entry `[1]` with file `[2]` gives `refuse baseline: ... reads keep but ...:1 reads drop`. Entry `seen` with file `Q-001: [1]` also refuses, though both read as keep under the seen rule. A precise version: "an entry answer other than seen, [1] or keep, or a prose answers-file line, prints declined; an answers-file option that disagrees with the entry's reading is check_answer's conflict and prints refuse baseline." The security review of pass 1 noted the `[2]` refusal (`docs/reviews/security-review-2026-12-08-git-exec-state-c2-d2p1.md:54`).

**Evidence:** `scripts/lib/git-exec-state.sh:141-157`; `scripts/lib/dev-cycle-read.sh:1462-1470`; `E5-probe-outcome-words.out`

---

## Claim 13: Research §7: "536 against main at 09aa2e88, 585 after review pass 1's fixes, 595 after the final pass's ... the upper part alone was about 430 at 09aa2e88 and is about 450 now"; "entered the loop at 400 code lines (dispatch 1, a0585514)"

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:35`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the counts under the reading "inserted + deleted lines outside docs/ against the merge base", with unit A defined as the scan plus its tag-mode test; does not establish that this is the review-fix loop's official counting rule.
**Legibility-target:** for-orchestrator-synthesis

`git diff --numstat e9e38cce <c> -- . ':!docs'` summed gives 400 at a0585514, 536 at 09aa2e88, 585 at 7468d58b and 595 at 721552cc and HEAD. Upper part at 09aa2e88: 536 − 96 (scan 62+34) − 9 (the tag test then) = 431. Now: 595 − 132 (scan 93+39) − 11 (the tag test) = 452. Both match "about 430" and "about 450" (paraphrased — no quote available because the counts are computed from git numstat output, shown inline).

**Evidence:** `docs/working/research-2026-12-07-git-exec-state-c2.md:35`; `test/scripts/git-exec-state.bats:141-152`

---

## Claim 14: Research §3 Global config: "the lib passes ~/.gitconfig, the XDG config and attributes to git_exec_snapshot as extra files after tags, which records them in the main context ... A death in the scan still reads as NOT checked through ges_run (tested with a renamed declaration). Every temp dir lands under ges_run's, so a death leaves none."

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:76`
**Type:** Behavioral / Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the three files passed, the death path in digest mode, and temp-dir placement through TMPDIR. It does not establish behaviour when `HOME` is unset: under `set -u` that is a death, which reads as NOT checked.
**Legibility-target:** for-orchestrator-synthesis

The lib passes `config "$HOME/.gitconfig" config "${XDG_CONFIG_HOME:-$HOME/.config}/git/config" attributes "${XDG_CONFIG_HOME:-$HOME/.config}/git/attributes"` (`scripts/lib/git-exec-state.sh:63-64`). `ges_run` runs `d="$(mktemp -d)" ...; ( export TMPDIR="$d"; "$1" "$2" "$d" ) || rc=$?; rm -rf -- "$d"` and prints `"$w the check stopped before it finished (exit $rc)"` on a non-zero rc (`:168-170`). The scan's temp dir is `_snap_tmp="$(mktemp -d)"` (`cc-exit-scan.sh:1034`), so it sits under TMPDIR. E1 test 9 passes. It renames `local _snap_bytes=0` and asserts `NOT checked** — the check stopped before it finished`.

**Evidence:** `scripts/lib/git-exec-state.sh:59-68`, `:168-170`; `devcontainer-config/cc-exit-scan.sh:1034`; `test/scripts/git-exec-state.bats:194-196`; `E1-ges-bats.out`

---

## Claim 15: Pre-mortem (tag mode) items 1, 3, 6, 7: launcher unchanged with the flag off; "main wins in _snap_once, and a main walk after a worktree's walks it again; the remote queues carry the context of the URL that queued them"; "the lib no longer reads the scan's private names"; "a reshaped OPTION_AWK empties GES_SEEN_AWK and the mode refuses"

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:97-103`
**Type:** Behavioral / Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the four items as stated. It does not repeat Claim 4's walk-order nuance, which item 1 does not claim. It does not execute the reshaped-OPTION_AWK refusal: that part was read only (the guard and the refuse line).
**Legibility-target:** for-orchestrator-synthesis

Item 1: E2 and E7 (records identical). Item 3: `_snap_once` (`cc-exit-scan.sh:203`) checks `-|key` first. A main-context call checks `-|key` twice, so a key a worktree context set does not stop it. Item 6: the lib calls only `git_exec_snapshot`, `scan_diff` and `scan_vis`: `declare -F git_exec_snapshot scan_diff scan_vis` (`scripts/lib/git-exec-state.sh:19`). `rg _snap scripts/lib/git-exec-state.sh` finds no other scan name used as code (paraphrased — no quote available because the claim is an absence). Item 7: `[[ "$ANSWER_AWK" == "$OPTION_AWK"?* && "$GES_SEEN_OPT" == *"function option0("* ]] || GES_SEEN_AWK=""` (`:122`) and `[[ -n "$GES_SEEN_AWK" ]] || { ges_refuse "the answer reader could not be built from ANSWER_AWK"; return; }` (`:142`). `dev-cycle-read.sh:1166-1167` names the consumer.

**Evidence:** `docs/working/research-2026-12-07-git-exec-state-c2.md:97-103`; `devcontainer-config/cc-exit-scan.sh:203`; `scripts/lib/git-exec-state.sh:19`, `:120-122`, `:142`; `E2-launcher-bats.out`, `E7-oldnew.out`

---

## Claim 16: Pre-mortem (image) items 1 and 4: missing files print "NOT checked — devcontainer-config/cc-exit-scan.sh is missing beside scripts/"; "install_claude_home (the bare-host copy) still installs the seven CLAUDE_HOME_SRC entries"

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:107`, `:110`
**Type:** Error-handling / Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the reason text's prefix and the CLAUDE_HOME_SRC list. It does not establish the full reason, which continues ", not a regular file, or does not parse", so the quote is a prefix. It does not cover image-build behaviour.
**Legibility-target:** for-orchestrator-synthesis

`GES_WHY="devcontainer-config/${f##*/} is missing beside scripts/, not a regular file, or does not parse"` (`scripts/lib/git-exec-state.sh:16`). E1 test 9 asserts `NOT checked** — devcontainer-config/cc-exit-scan.sh is missing beside scripts/` on a scripts copy with no scan beside it. `CLAUDE_HOME_SRC=(global-instructions/CLAUDE.md skills workflows guides patterns hooks scripts)` (`devcontainer-config/install.sh:146`) has seven entries, and the staging is in `install_devcontainer` only (`:510-512`).

**Evidence:** `scripts/lib/git-exec-state.sh:13-20`; `devcontainer-config/install.sh:146`, `:510-512`; `test/scripts/git-exec-state.bats:191-193`; `E1-ges-bats.out`

---

## Claim 17: Residuals (new, final security pass finding 2): "An embedded repo's hooks under a relative core.hooksPath (or a relative core.attributesFile) in the container's global config are not recorded: the digest's hardened git reads no global file in each embedded repo, and the extra files resolve relative values against the main checkout only; setting such a value is itself a recorded change"

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:117`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the three mechanisms named: no global file in `_snap_host_config`, base `_snap_ws` for extra configs, and a C record for the setting. It does not execute an embedded-repo case: a prior pass's probe did, and this pass read the code only.
**Legibility-target:** for-orchestrator-synthesis

`git_harden` exports `GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1` (`scripts/lib/dev-cycle-read.sh:370`). In each embedded repo, `_snap_host_config` therefore reads only what `git --no-pager config ... --list` sees from `/`, which is no global file (`cc-exit-scan.sh:639`). `_snap_extra` passes `_snap_config "$2" "$_snap_ws"` (`:979`). In `_snap_config`, `core.hookspath` resolves through `_snap_hooks "$(_snap_path "$val" "$base")"` (`:528`) and `core.attributesfile` through `_snap_file attributes "$(_snap_path "$val" "$base")"` (`:536`), against the main checkout only. The value itself is a C record (`:522-524`), in the main context.

**Evidence:** `scripts/lib/dev-cycle-read.sh:362-370`; `devcontainer-config/cc-exit-scan.sh:505-536`, `:639`, `:974-986`

---

## Claim 18: Residuals: S1 items ("a .git file in the checkout naming an outside linked worktree's private dir is dropped as that worktree's, and config values are compared with line breaks and tabs folded to ?") and "A token in the path of a repo that exists at a made-local URL path is not hashed (only @ segments are)"

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:117`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the code paths that produce each stated behaviour; does not execute the outside-worktree case.
**Legibility-target:** for-orchestrator-synthesis

The embedded pass tags any `.git` whose physical target's parent is named `worktrees`, wherever it is: `if [ -n "$_snap_tagon" ] && [ -n "$g" ] && [ "${_snap_q##*/}" = worktrees ]; then _snap_tag="$(printf '%q' "$g")"; fi` (`cc-exit-scan.sh:1054`). GES_PERL does not require P under the common dir. Values are folded by `t="${val//$'\n'/?}"` and `${t//$'\t'/?}` (`:521-522`). A remote path is hashed only when missing: `$f->[2] = hn($f->[2]) if $f->[1] eq "remote" && $f->[3] eq "missing"` (`scripts/lib/git-exec-state.sh:54`). Otherwise only `@` segments are hashed: `s{[^/\t]*\@[^/\t]*}{hn($&)}ge` (`:57`).

**Evidence:** `devcontainer-config/cc-exit-scan.sh:521-522`, `:1053-1054`; `scripts/lib/git-exec-state.sh:38`, `:54`, `:57`

---

## Claim 19: Residuals: "GES_PERL's layout test and scan_std_worktrees' differ (the scan tags any dir under a worktrees/ dir); nothing pins them together"

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:117`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that the two tests are separate code with different rules; does not rank which is stricter (see Claim 24).
**Legibility-target:** for-orchestrator-synthesis

`scan_std_worktrees` requires `P = <common>/worktrees/<n>` with `[[ "$n" =~ ^[A-Za-z0-9._-]+$ ]]`. It also checks the back-pointer `P/gitdir` and the `.git` file's exact bytes on disk (`cc-exit-scan.sh:1246-1310`). GES_PERL checks only records within a context (`scripts/lib/git-exec-state.sh:38-44`). No test or shared constant ties them together (paraphrased — no quote available because the claim covers the absence of a pin).

**Evidence:** `devcontainer-config/cc-exit-scan.sh:1208-1330`; `scripts/lib/git-exec-state.sh:38-44`

---

## Claim 20: build-loop.sh header: GATE_CODE covers "scripts/build-loop.sh, d6.sh, dev-cycle.sh, questions.sh, anything under scripts/lib/ or skills/dev-cycle/, and devcontainer-config/cc-exit-scan.sh and cc-gitdir.sh"

**Location:** `scripts/build-loop.sh:553-557`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers agreement with the lib's GATE_CODE; does not establish a test pinning this header copy (none does; the lib comment says it "repeats it").
**Legibility-target:** for-orchestrator-synthesis

The header matches the lib's `GATE_CODE='^scripts/(build-loop|d6|dev-cycle|questions)\.sh$|^scripts/lib/|^skills/dev-cycle/|^devcontainer-config/cc-(exit-scan|gitdir)\.sh$'` (`scripts/lib/dev-cycle-read.sh:1064`).

**Evidence:** `scripts/build-loop.sh:553-557`; `scripts/lib/dev-cycle-read.sh:1064`

---

## Claim 21: dev-cycle.sh header: "--git-exec-baseline write section 7c's baseline (...; its only write) once Q-NNN is ANSWERED seen, [1] or keep on the default branch with the current hash. One line, exit 0: "baseline written: HASH", "changed again: ...", "declined: ..." or "refuse baseline: WHY"."; exit 1 for "an argument that is not one Q-NNN"; "Read-only but for --git-exec-baseline ... temp directories, removed on exit or after section 7c"

**Location:** `scripts/dev-cycle.sh:91-92`, `:109`, `:111`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the four outcome prefixes, exit 0 on every path (death included), the usage exit, and temp cleanup. It does not establish that "ANSWERED seen, [1] or keep" is sufficient: entry `seen` with answers file `[1]` refuses (Claim 12). The header's wording is a necessary condition, so it stands.
**Legibility-target:** for-orchestrator-synthesis

The parser is `[[ $# -eq 2 && "${2:-}" =~ ^Q-[0-9]+$ ]] || { echo "$1 needs one Q-NNN" >&2; exit 1; }`, and the mode runs `ges_ok || { echo "refuse baseline: ..."; exit 0; }` then `ges_run ges_baseline "${CHECK_ARGS[0]}"; exit` (diff of `scripts/dev-cycle.sh`, `:146-147`, `:236-239`). `ges_run` always returns 0 and maps a death to `refuse baseline: the state was NOT checked:` (`scripts/lib/git-exec-state.sh:168-170`). The lib prints only `baseline written:` (`:165`), `changed again:` (`:162`), `declined:` (`:156`) and `ges_refuse() { echo "refuse baseline: $1"; }` (`:140`). E1 tests 6 and 8 pass. Test 8 checks that the mode "writes only its own file".

**Evidence:** `scripts/dev-cycle.sh:91-92`, `:109-111`, `:146-147`, `:236-239`; `scripts/lib/git-exec-state.sh:140-170`; `E1-ges-bats.out`

---

## Claim 22: GATE_CODE comment and its pinned copies: "devcontainer-config/cc-exit-scan.sh and cc-gitdir.sh because the digest's section 7c sources them"; SKILL.md step 0.1 PATHS line, the release paste's "11" and "all eleven checks counted (the cd, the tip, PATHS' eight and the installer)", and the merge-entry slug rule's GATE_CODE copy

**Location:** `scripts/lib/dev-cycle-read.sh:1059-1064`; `skills/dev-cycle/SKILL.md:300-301`, `:326`, `:918`
**Type:** Configuration / Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the regex, the copies and the check count. It does not establish the release paste's run on the host.
**Legibility-target:** for-orchestrator-synthesis

Section 7c sources both files. `ges_load` sources the scan (`scripts/lib/git-exec-state.sh:19`), and the scan sources `cc-gitdir.sh` itself: `source "$(dirname -- "$(readlink -f -- "${BASH_SOURCE[0]}")")/cc-gitdir.sh"` (`cc-exit-scan.sh:12`). The PATHS line lists 8 paths, which with the `cd`, the tip and the installer makes 11 checks, matching `case "$n" in 11)`. In E3, the tests "step 0.1's image-lag paths are GATE_CODE's" and "merge-entry slug rule quotes the lib's GATE_CODE" pass, along with the paste shape tests.

**Evidence:** `scripts/lib/dev-cycle-read.sh:1059-1064`; `skills/dev-cycle/SKILL.md:300-301`, `:316-326`, `:918`; `devcontainer-config/cc-exit-scan.sh:12`; `test/scripts/build-loop-orchestrator.bats:611-617`, `:867-869`; `E3-orch-bats.out`

---

## Claim 23: GES_PERL comment: "A worktree context P (its private git dir, plain bytes) is in git's layout when, under P, it reached only P/commondir holding "../..", P/hooks missing and other missing hooks dirs, and at most one .git file (W/.git) names it: then its records under P or W go (a loop worktree's own files)."

**Location:** `scripts/lib/git-exec-state.sh:24-26`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the condition and extent in code (Claim 10). It does not establish a check of the `.git` file's bytes: "names it" means "a dotgit record in P's context", and the scan assigns that context only to a `.git` whose target is P. A W that is not plain bytes keeps its W records and drops only P's (`next unless $d[0] =~ ...`).
**Legibility-target:** for-orchestrator-synthesis

The code is quoted in Claim 10: `next if $odd || !$c || !$h || @d > 1` and `if (@d) { next unless $d[0] =~ m{\A(/[A-Za-z0-9._/-]+)/\.git\z}; $w = $1 } $drop{$p} = $w;` (`:43-44`). The context filter is `grep { $_ ne "-" && m{\A/[A-Za-z0-9._/-]+\z} } keys %by` (`:38`). In E1, test 3 passes (two loop worktrees added and two removed give `unchanged`). In test 2, the cases `x/.git  file` (a second `.git` naming `in`), `worktrees/in/lnk` and `worktrees/in/hooks/x` all show as changes.

**Evidence:** `scripts/lib/git-exec-state.sh:24-26`, `:38-46`; `test/scripts/git-exec-state.bats:68`, `:77-78`, `:86-97`; `E1-ges-bats.out`

---

## Claim 24: "The scan's scan_std_worktrees has its own, looser layout test (the exit warning's); the two are not shared."

**Location:** `scripts/lib/git-exec-state.sh:27`
**Type:** Architectural
**Verdict:** Incorrect
**Confidence:** Medium
**Verification mode:** static
**Scope:** "Not shared" is verified (Claim 19). "Looser" is refuted on every layout dimension compared. The verdict does not establish whether some axis was intended on which the exit test is looser. The one candidate is that it only sees records that differ between the two snapshots, which is a diff property, not a layout one.
**Legibility-target:** for-author

`scan_std_worktrees` accepts an added worktree only if every one of these holds:
- P is `<common>/worktrees/<n>` with `[[ "$n" =~ ^[A-Za-z0-9._-]+$ ]]`, and n is not `.` or `..` (`devcontainer-config/cc-exit-scan.sh:1246-1250`).
- On disk, `P/commondir` holds `../..` (`_snap_file_is "$p/commondir" "$std"`, `:1282`).
- P has no `hooks`, `config` or `config.worktree`: `for k in hooks config config.worktree; do [ ! -e "$p/$k" ] ...` (`:1283`).
- P holds no symlink (`find -P "$p" -type l`, `:1284`).
- `P/gitdir` is a regular file of at most 4097 bytes naming `<ws>/<rel>/.git` inside the checkout (`:1287-1299`).
- The `.git` file holds exactly `gitdir: P\n` or its container form, then and now (`:1301-1310`).
- No difference other than `dotgit`, `commondir-file` and `hooksdir` records exists (`*) return 1`, `:1236`).

GES_PERL checks none of the on-disk facts. It needs no `.git` record at all (`@d` may be empty, `:43`). It accepts P under any `worktrees/` dir, not only the common dir's (`:38`, and the scan's tag rule at `cc-exit-scan.sh:1054`). By these checks the exit warning's test is the stricter one. A reader who takes "looser" at its word would think GES_PERL drops less than the exit warning does, and would misjudge which test to tighten. A precise version: "...has its own, stricter layout test (on-disk checks of the back-pointer and the `.git` bytes; the exit warning's)".

**Evidence:** `scripts/lib/git-exec-state.sh:27`, `:38-44`; `devcontainer-config/cc-exit-scan.sh:1188-1330`

---

## Claim 25: GES_PERL comment: "Each config file's entries, in their order, data-only keys left out, become an entry-order record. Values, URL-like key parts, W paths, link targets, any /-segment with an @ and missing remote paths become #hash."

**Location:** `scripts/lib/git-exec-state.sh:28-29`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each listed field's transformation. It does not establish what happens to a file whose entries are all data-only keys: it gets no entry-order record, which the comment does not claim either way.
**Legibility-target:** for-orchestrator-synthesis

Values: `$f->[2] = "$k " . hn($v)` (`:50`). Key parts: `$k = "$s." . nm($u) . ".$v2"` with `nm` hashing anything not `[A-Za-z0-9._/-]+`, or `$k = hn($k)` for an unusual shape (`:49`). W paths: `$f->[2] = hn($f->[2])` (`:51`). Link targets: `s/\Alink -> (.*) (...)\z/"link -> " . hn($1) . " $2"/se` (`:52`). `@` segments: `s{[^/\t]*\@[^/\t]*}{hn($&)}ge` over the whole output line (`:57`). Missing remotes: `:54`. In E1, test 4 passes (no `SECRET` in the output or in `.git/cw-git-exec-state`), and so does test 5 (entry-order).

**Evidence:** `scripts/lib/git-exec-state.sh:28-57`; `test/scripts/git-exec-state.bats:99-109`; `E1-ges-bats.out`

---

## Claim 26: ges_snapshot: "This container's own global config and attributes, which a loop can write (hardened git reads none of them)."

**Location:** `scripts/lib/git-exec-state.sh:62`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the three paths passed and git_harden's global/system suppression. It does not establish coverage of `GIT_CONFIG_GLOBAL` or `GIT_CONFIG_*` set in the environment, a recorded residual.
**Legibility-target:** for-orchestrator-synthesis

The call is quoted in Claim 14 (`:63-64`). `git_harden` sets `GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1 GIT_ATTR_NOSYSTEM=1` (`dev-cycle-read.sh:370`). E1 test 2 shows the global cases (`core.pager`, `alias.z`, `$HOME/ga`, `.config/git/attributes`) as changes, and test 9 shows a broken global include as NOT checked.

**Evidence:** `scripts/lib/git-exec-state.sh:59-68`; `scripts/lib/dev-cycle-read.sh:370`; `E1-ges-bats.out`

---

## Claim 27: Lib header: "a failed read, or a death in the scan, is "NOT checked — WHY" (H2)"; ges_run "both return 0, so non-zero is a death (set -u): NOT checked."

**Location:** `scripts/lib/git-exec-state.sh:7`, `:167`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers digest-mode reasons for a failed read and for a death. It does not cover the comparison failure, which has its own test (E1 test 11, passing).
**Legibility-target:** for-orchestrator-synthesis

`if ! { ges_load && ges_snapshot "$s"; }; then echo "$GES_NC $GES_WHY"; return 0; fi` (`:83`). Every other failure in `ges_section` echoes `$GES_NC ...` and returns 0 (`:84-105`). `ges_run` reports a non-zero subshell exit (`:168-170`). In E1, test 9 passes for an unparseable config, an unreadable dir, an unsearchable dir, a missing scan and a renamed local. Test 11 passes for a failed comparison.

**Evidence:** `scripts/lib/git-exec-state.sh:7`, `:80-106`, `:167-170`; `test/scripts/git-exec-state.bats:176-197`, `:211-219`; `E1-ges-bats.out`

---

## Claim 28: "OPTION_AWK with one more word: an answer starting "seen" (the fyi answer) reads as keep, by the option rule's word test (so [1], 1 and keep do too); GES_SEEN_AWK is ANSWER_AWK on it. Empty when either is not in the shape this builds on."

**Location:** `scripts/lib/git-exec-state.sh:117-118`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `seen` mapping, the word test (`seenx` declines) and the guard's two conditions. The reshaped-text refusal is read only, not run in this pass.
**Legibility-target:** for-orchestrator-synthesis

`if (tolower(substr(s, 1, 4)) == "seen") s = "keep" substr(s, 5); return option0(s)` (`:120`), with `option0` being OPTION_AWK renamed by `${OPTION_AWK/function option(/function option0(}` (`:121`). The guard is at `:122`. OPTION_AWK's word test rejects `keepx`: `if (!(r == "" || r ~ /^[.,;:!)*]/ || ...)) return "unrecognized"` (`dev-cycle-read.sh:1177-1179`). In E1, test 6 passes: `seenx`, `[2]`, `drop`, `[3]` and prose decline, while `[1]`, `Seen, thanks` and `keep` write the baseline.

**Evidence:** `scripts/lib/git-exec-state.sh:117-122`; `scripts/lib/dev-cycle-read.sh:1169-1184`; `test/scripts/git-exec-state.bats:115-127`; `E1-ges-bats.out`

---

## Claim 29: "ges_seen_files ID OPENED: 0 when every answers-file line for ID (answers_index's rows, those check_answer compares: a file changed on or after OPENED, or any when OPENED is empty; the caller blanks an OPENED realday rejects, as check_answer does) also reads seen, [1] or keep; else 1."

**Location:** `scripts/lib/git-exec-state.sh:123-125`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the row filter, the window, the realday caller rule (Claim 11) and the per-line read. It does not cover the 1 returned on a read fault, which the caller reports as `declined:` (Claim 30). A bare `Q-NNN:` line with its answer on the next line reads unrecognized here, so it declines.
**Legibility-target:** for-orchestrator-synthesis

The loop is `for row in "${ANS_ROWS[@]}"` with `[[ "$id" == "$1" ]] || continue` and `[[ -n "$2" && "$d" < "$2" && "$c" < "$2" ]] && continue` (`:129-131`). Then `x="$(git cat-file blob "$MAIN_SHA:$p" | ... awk ... "$GES_SEEN_OPT"'NR == n { ... print option(substr(s, length(id) + 2)) }')" || return 1` and `[[ "$x" == keep ]] || return 1` (`:132-133`). E1 test 6's answers-file cases pass, and E4 confirms the window rule.

**Evidence:** `scripts/lib/git-exec-state.sh:123-135`, `:155`; `E1-ges-bats.out`, `E4-mutation-realday.out`

---

## Claim 30: "ges_baseline ID DIR: write the baseline only when entry ID is ANSWERED ..., its answer starts seen, [1] or keep (Q-434 [2]) in the entry and in every answers-file line check_answer compares (an entry with no answer line declines), and its one hash line is the current hash. One line, exit 0: written, changed again, declined (another answer), or refuse (a fault or an entry not ready)."

**Location:** `scripts/lib/git-exec-state.sh:136-139`
**Type:** Behavioral / Error-handling
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** The "only when" conditions are verified as necessary conditions. The mapping of outcomes to their causes is imprecise in two directions: an answers-file option conflict gives refuse, and a read fault inside `ges_seen_files` gives declined. It does not establish how often either case occurs.
**Legibility-target:** for-orchestrator-synthesis

The necessary conditions hold. ANSWERED and validity come from `check_answer`, mapped at `:145-148`. The answer must read keep: `[[ "$w" == keep ]] && ges_seen_files "$1" "$o"` (`:156`). There must be one hash equal to the current one (`:157-162`). Two outcome mappings depart from the parenthetical:
- An answers-file option that disagrees with the entry is another answer, but prints `refuse baseline:` (E5 P1, P3; Claim 12).
- A fault inside `ges_seen_files` prints `declined: ... does not start seen, [1] or keep`, though it is a fault. Either an `answers_index` failure (`answers_index || return 1`, `:128`) or a failed `git cat-file | awk` (`|| return 1`, `:132`) does this, because `ges_baseline` folds `ges_seen_files`' return 1 into the declined branch (`:156`).

Both directions fail safe: no baseline is written. The second is unlikely, because `check_answer` has just read the same objects. A precise version: "declined (the entry's answer, or a prose answers-file line, is not seen/[1]/keep, or the answers files could not be re-read); refuse (a fault, an entry not ready, or an answers-file option that conflicts with the entry)".

**Evidence:** `scripts/lib/git-exec-state.sh:127-165`; `scripts/lib/dev-cycle-read.sh:1470`; `E5-probe-outcome-words.out`

---

## Claim 31: SKILL.md 7c lines: run `--git-exec-baseline Q-NNN` "(one answer line, exit 0)"; "file one you: fyi entry quoting the records, with the hash line on its own line outside any fence (the baseline mode reads no fenced line) ... (the owner accepts with seen); a refuse baseline: or declined: line is one agent work item ..."; the section list "7c git exec state"

**Location:** `skills/dev-cycle/SKILL.md:445-448`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the code facts in the lines: a fenced hash line is not read, `seen` accepts, and the outcome words exist. Writing the line on its own line is sufficient but not necessary: a hash line inside prose is read too (P5). The verdict does not cover agent behaviour.
**Legibility-target:** for-orchestrator-synthesis

`GES_ENTRY_AWK` has `fence($0) { next }` before `match($0, /Git exec state hash: [0-9a-f]+/)` (`scripts/lib/git-exec-state.sh:113-116`). E6 P4, with the hash line only inside a ``` fence, gives `refuse baseline: Q-001 carries no "Git exec state hash:" line`. E6 P5, with the hash line mid-sentence, gives `baseline written: ...`. E1 test 6 shows that `Seen, thanks` accepts. The outcome words are as in Claim 21. `dev-cycle.bats` lists the heading `## 7c. Git exec state` (`test/scripts/dev-cycle.bats:45`), and E1 test 1 reads section 7c from the digest.

**Evidence:** `skills/dev-cycle/SKILL.md:445-448`; `scripts/lib/git-exec-state.sh:110-116`; `E6-probe-fence.out`, `E1-ges-bats.out`

---

## Claim 32: Commit 09aa2e88 message: tag mode ("Seen-sets are keyed by context with the main context winning. Off, the launcher's records and walk are unchanged (all 217 launcher tests pass; a new test compares the two modes)"); GES_PERL drop and entry-order; "--git-exec-baseline accepts only an answer starting seen, [1] or keep; anything else prints "declined: ..." (closes A4, A12)"; "Size: 536 code lines against main"

**Location:** commit 09aa2e88 (message)
**Type:** Behavioral / Configuration
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the message against the code at HEAD, which keeps 09aa2e88's mechanisms, and against `git diff --numstat` at 09aa2e88. It does not re-run the launcher tests at 09aa2e88 itself. The imprecise parts are "anything else prints declined" (Claims 12 and 30) and "walk unchanged" (Claim 4).
**Legibility-target:** for-orchestrator-synthesis

Size 536 matches (Claim 13). The tag-mode, drop and entry-order bullets match the code (Claims 2, 3, 10). "anything else prints declined" fails for an answers-file option that disagrees with the entry: such answers print `refuse baseline:` (E5). At 09aa2e88 this was true of every answers-file answer, because answers files were consulted only through `check_answer`, and `ges_seen_files` was added in 7468d58b (paraphrased — no quote available because the claim is about the code's history between commits, from `git show 7468d58b:scripts/lib/git-exec-state.sh`). "walk unchanged" carries Claim 4's nuance.

**Evidence:** `git log -1 09aa2e88`; `scripts/lib/git-exec-state.sh:145-156`; `E5-probe-outcome-words.out`, `E7-oldnew.out`

---

## Claim 33: Commit 7468d58b message: "An answers-file line for the entry that does not read seen, [1] or keep now declines too ... Tested"; "The container's global config and attributes are extra files passed to git_exec_snapshot after "tags" (_snap_extra), recorded in the main context; ges_global ... is gone"; "Tag mode now needs exactly "tags""; "GES_SEEN_OPT builds on OPTION_AWK's text with a load-time guard"; "The context resets after the embedded pass"; "Size: 585"

**Location:** commit 7468d58b (message)
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** The extra files, `ges_global`'s removal, the exact `tags` rule (introduced here; a misspelt mode was refused only from 721552cc), the guard, the context reset and the size are verified. The declines bullet holds only for answers-file lines that read as prose.
**Legibility-target:** for-orchestrator-synthesis

At 7468d58b, `[ "${3:-}" != tags ] || _snap_tagon=1` replaced 09aa2e88's broader test (`git show 7468d58b:devcontainer-config/cc-exit-scan.sh:1001`). `_snap_tag=-` follows the embedded loop (`cc-exit-scan.sh:1061`). `rg ges_global scripts/` finds nothing (paraphrased — no quote available because the claim is an absence). Size 585 (Claim 13). An answers-file `Q-001: [2]` or `[3]` does not decline: `check_answer`'s conflict row fires first, and the output is `refuse baseline: ... reads drop` (E5 P1, P3). An answers-file `[1]` against an entry `seen` also refuses (E5 P2). Prose lines decline as stated (E1 test 6).

**Evidence:** `git log -1 7468d58b`; `devcontainer-config/cc-exit-scan.sh:1002`, `:1061`; `scripts/lib/git-exec-state.sh:145-156`; `E5-probe-outcome-words.out`, `E1-ges-bats.out`

---

## Claim 34: Commit 721552cc message: "ges_blanks an Opened: that realday rejects before windowing the answers files, as check_answer does ... Tested; the case fails without the line"; "git_exec_snapshot refuses a third argument other than "tags" ... Tested"; "The skill's 7c entry puts the hash line on its own line outside any fence"; "Scan header: which queues carry a context"; "GES_PERL names the scan's other layout test"; "Size: 595"

**Location:** commit 721552cc (message)
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Every bullet matches the code at 721552cc (= HEAD for code). The verdict covers that the comment names the other test, not its accuracy: its adjective "looser" is Incorrect, see Claim 24.
**Legibility-target:** for-orchestrator-synthesis

E4 shows that removing `realday "$o" || o=""` (`scripts/lib/git-exec-state.sh:155`) fails the test. The misspelt-mode refusal is at `cc-exit-scan.sh:1003`, and E1 test 7 passes. The skill line is at `SKILL.md:447`. The header names the queues at `cc-exit-scan.sh:189-191`, and the GES_PERL comment at `scripts/lib/git-exec-state.sh:27`. Size 595 (Claim 13).

**Evidence:** `git log -1 721552cc`; `scripts/lib/git-exec-state.sh:27`, `:155`; `devcontainer-config/cc-exit-scan.sh:189-191`, `:1003`; `E1-ges-bats.out`, `E4-mutation-realday.out`

---

## Claims Requiring Attention

### Incorrect
- **Claim 24** (`scripts/lib/git-exec-state.sh:27`): "scan_std_worktrees has its own, looser layout test". It is the stricter of the two. It checks the name, the back-pointer, the `.git` bytes, and on disk the absence of hooks, config, config.worktree and links. GES_PERL checks records only and needs no `.git` record. Fix: "stricter", or say how the two differ.

### Mostly Accurate
- **Claim 4** (`devcontainer-config/cc-exit-scan.sh:192-193`): "Off, ... the walk [is] as before". The records are identical (E7, 217 tests), but the embedded loop now reads a `.git`'s target before recording it, so the first failure reason can differ.
- **Claim 12** (`docs/working/research-2026-12-07-git-exec-state-c2.md:31`): "Anything else ... prints declined". An answers-file option that disagrees with the entry prints `refuse baseline:`, through check_answer's conflict row (E5).
- **Claim 30** (`scripts/lib/git-exec-state.sh:136-139`): the outcome mapping. An answers-file option conflict gives refuse, not declined, and a read fault in `ges_seen_files` gives declined, not refuse.
- **Claim 32** (commit 09aa2e88): "anything else prints declined" (as Claim 12), and "walk unchanged" (as Claim 4).
- **Claim 33** (commit 7468d58b): "An answers-file line ... that does not read seen, [1] or keep now declines too". True for prose lines only. `[2]` and `[3]` refuse, and `[1]` against an entry `seen` also refuses.

### Unverifiable
- None.

## Goal-Alignment Note
- Success criterion (restated verbatim): a code-fact-check report saved to /workspace/.worktrees/wt-2026-12-07-git-exec-state-c2/docs/reviews/code-fact-check-report-2026-12-08-git-exec-state-c2-final3-r2.md, structured per the code-fact-check skill, with `Commit: 0db1227d` at the top.
- Answered: yes. All six focus areas were checked. Three bats suites ran (git-exec-state, cc-isolated-functions with cc-host-tool-sources, and the GATE_CODE subset of build-loop-orchestrator). Also run: one mutation, two probe files, and an old-vs-new scan comparison.
- Fixes from the prior passes hold. A9 (realday blanking) is pinned: the test fails without the line. A11 (hash line outside a fence): a fenced-only hash line refuses. C11 (misspelt mode) is refused and tested. A1-A6 from pass 1 hold: answers-file prose declines, `_snap_extra` is in the main context, the GES_SEEN_OPT guard is present, and `ges_global` is gone.
- Out of scope: the host-only checks (the cc-isolated launch, and owner and mode in the image), the timing figures in Residuals, and dev-cycle.bats as a whole.
- Escalate: nothing blocking. Claim 24 is a one-word comment fix. Claims 12, 30 and 33 are one imprecision: the refuse/declined split for answers-file options. It fails safe (no baseline is written, and both outcomes are agent work items under the skill's 7c line). The security review of pass 1 noted the `[2]` refusal but recorded no disposition.
- Decisions I made: I counted "code lines" as inserted plus deleted lines outside docs/ against the merge base, which reproduces every quoted number. I verdicted the walk-order change Mostly accurate, not Incorrect, because the records are identical and both orders fail closed. I kept the answers-file outcome-word issue as Mostly accurate, not Incorrect, because the stated conclusion (no baseline) holds and only the outcome word differs.
