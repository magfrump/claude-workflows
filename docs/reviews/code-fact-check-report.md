# Code Fact-Check Report

**Commit:** bb7bf9da
**Replication:** k=3
**Repository:** /workspace/.worktrees/wt-2026-12-03-gate-pin-filter-drivers (branch fix/gate-pin-filter-drivers)
**Scope:** `git diff d76eb925..bb7bf9da` for scripts/build-loop.sh, test/scripts/build-loop-{check,merge,free,dispatch}.bats, docs/working/research-2026-12-03-gate-pin-filter-drivers.md, and the commit messages of 80cadb08, 270999db and bb7bf9da (pass 3, final confirming pass)
**Checked:** 2026-12-03
**Total claims checked:** 11 merged clusters (from r1 26, r2 39, r3 48 replicate claims)
**Summary:** 3 verified (grouped clusters), 5 mostly accurate, 1 stale, 1 incorrect (branch text), 1 incorrect (immutable commit 80cadb08), 0 unverifiable as clusters (one Unverifiable replicate claim, annotated under Claim 9)

Merged most-severe-wins from `code-fact-check-report-r1.md`, `-r2.md`, `-r3.md` (each `Commit: bb7bf9da`). Clusters 1-8 carry every non-Verified replicate claim; 9-11 group the Verified claims by subject, with per-claim evidence in the replicate reports.

## Claim 1: --free-worktrees kept line: "(or a variable that points git elsewhere set)"

**Location:** `scripts/build-loop.sh:714-717`
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers --free-worktrees startup; does not establish anything about other modes.
**Replicate verdicts:** r1=Incorrect · r2=Incorrect · r3=Incorrect
**Replicate annotations:** r1+r2+r3: "caller_gate (:1131) refuses the variable at startup with a 'refuse state' line, exit 2, before free_one runs; fix: drop the parenthetical"

**Evidence:** r1 logs/probe-free-gitdir.txt; existing free test asserting the refuse-state line

---

## Claim 2: Research doc reproduction "fails 6 of 7"

**Location:** `docs/working/research-2026-12-03-gate-pin-filter-drivers.md:5`
**Type:** Behavioral
**Verdict:** Stale
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers the stated bats command at d76eb925, 270999db and HEAD.
**Replicate verdicts:** r1=Stale · r2=Stale · r3=Mostly Accurate
**Replicate annotations:** r1+r2+r3: "with bb7bf9da's GIT_DIR case the command selects 9 cases; main fails 8 of 9; the GIT_DIR case also fails at 270999db"

**Evidence:** r1 logs/bats-main.txt; r3 bats logs

---

## Claim 3: --merge usage header places the raw-read note on "git status fails or warns"

**Location:** `scripts/build-loop.sh:614-618`
**Type:** Reference
**Verdict:** Mostly Accurate
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers which refusal carries FGIT_NOTE in land.
**Replicate verdicts:** r1=Mostly Accurate · r2=Mostly Accurate · r3=—
**Replicate annotations:** r1+r2: "the note is appended to the 'tracked edits the land can neither carry nor restore' refusal (edits, :2031)"

**Evidence:** `scripts/build-loop.sh:2031`

---

## Claim 4: stray_vars comment "checkout_gate and caller_gate refuse them"

**Location:** `scripts/build-loop.sh:1020-1023`
**Type:** Reference
**Verdict:** Mostly Accurate
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers stray_vars callers.
**Replicate verdicts:** r1=Mostly Accurate · r2=Mostly Accurate · r3=Mostly Accurate
**Replicate annotations:** r1+r2+r3: "fgit now refuses them too"

**Evidence:** `rg -n stray_vars scripts/build-loop.sh`

---

## Claim 5: "--merge, --land-cycle, --start and --prompt did not refuse these before"

**Location:** research doc :43; commit bb7bf9da body
**Type:** Behavioral
**Verdict:** Mostly Accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers which modes refuse stray variables at main and at HEAD.
**Replicate verdicts:** r1=— · r2=Mostly Accurate · r3=Mostly Accurate
**Replicate annotations:** r2: "self-merge --merge already refused via checkout_gate; should say --merge --approved" · r3: "they refuse now only where they reach fgit: --merge/--land-cycle only with the default branch checked out in a worktree; --start/--prompt only on wt_base's default path, with the generic text; with --dir, a reused worktree or no such checkout, no fgit runs (route: security)"

**Evidence:** r2, r3 probes

---

## Claim 6: wt_base modes named as --start and --prompt only

**Location:** research doc site table and false-refusal residual
**Type:** Reference
**Verdict:** Mostly Accurate
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers wt_base callers.
**Replicate verdicts:** r1=Mostly Accurate · r2=— · r3=—
**Replicate annotations:** r1: "--worktree-base (:3152) also reaches wt_base"

**Evidence:** `scripts/build-loop.sh:3152`

---

## Claim 7: 270999db correction paragraph lacks the attributes qualifier

**Location:** commit 270999db body
**Type:** Behavioral
**Verdict:** Mostly Accurate
**Confidence:** Medium
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Commit text only.
**Replicate verdicts:** r1=— · r2=— · r3=Mostly Accurate
**Replicate annotations:** r3: "the comment and research doc now carry it; nothing to fix"

**Evidence:** `git show -s 270999db`

---

## Claim 8: Commit 80cadb08 "(git-lfs) content their own git would"

**Location:** commit 80cadb08 body
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** Medium
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Same as pass 2 (rubric A7).
**Replicate verdicts:** r1=Mostly Accurate · r2=Mostly Accurate · r3=Incorrect
**Replicate annotations:** r1+r2+r3: "already corrected in 270999db; history cannot change"

**Evidence:** rubric A7

---

## Claim 9: Git mechanics in fgit's and state_gate's comments

**Location:** `scripts/build-loop.sh` fgit and state_gate comments
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** git 2.39.5: empty commands mean no filter; required=false needed; -c splits at "="; GIT_CONFIG blinds only git config; pairs reach submodule status and worktree remove's check; absolute GIT_DIR followed by the name read but dropped by the submodule's status; racily-clean raw read; "a filter runs in three calls alone" (every work-tree git call enumerated); global config and core.attributesFile cases probed.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "Unverifiable: whether a real git-lfs smudge under git_harden's env (no global config, GIT_ALLOW_PROTOCOL=none) writes the owner's content; no git-lfs here" · r2: "out of scope: a caller's own git -c filter.X.* overrides fgit's pins (caller pairs trusted by design)"

**Evidence:** r1 logs/probe.txt; r2, r3 probe outputs

---

## Claim 10: Tests and reproduction

**Location:** bats cases; research doc :5
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** 9/9 filter cases pass at HEAD; four bats files 157/157; GIT_DIR case fails at 270999db; GIT_CONFIG case fails without env -u.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** none

**Evidence:** replicate bats logs

---

## Claim 11: bb7bf9da fixes (stray_vars refusal, free_one shape, headers, research additions)

**Location:** `scripts/build-loop.sh` fgit, free_one, usage header; research doc
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** The refusal breaks no caller (GIT_DIR only inside GATE_ENV, never exported); cost 0.024-0.025 s per 100k entries.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** none

**Evidence:** replicate reports

---

## Submitted Claims

## Claim 12: "At bb7bf9da, every git call in build-loop.sh and lib/dev-cycle-read.sh that reads a work tree's tracked content with filter conversion (status in checkout_gate, land's W, wt_base; worktree remove's clean check) goes through fgit; the remaining work-tree calls are the three by-design writes or are --cached/--no-filters/ls-files --others/check-ignore."

**Submitted by:** security-reviewer
**Location:** `scripts/build-loop.sh:1718`, `scripts/build-loop.sh:2114`, `scripts/build-loop.sh:2298`, `scripts/build-loop.sh:2338`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** security-reviewer (its "What Looks Good" coverage of the four pinned sites)
**Scope:** Covers every non-comment git invocation in `scripts/build-loop.sh`, `scripts/lib/dev-cycle-read.sh` and the two other libs build-loop.sh sources (`rubric-check.sh`, `migrations.sh`), classified by whether it reads tracked work-tree content through conversion, plus an executed check that the non-fgit read-only forms run no filter on stat-dirty filtered files; does not establish behaviour of scripts build-loop.sh does not source or exec (e.g. `board-answer.sh`, `landings.sh`), nor that the three unpinned writes are safe (they run filters by design), nor anything about a caller's own `-c filter.*` pairs.

The four sites are fgit calls:

```bash
# scripts/build-loop.sh:1718
  fgit . status --porcelain=v1 -z --untracked-files=no --ignore-submodules=none > "$GATE_TMP/status" 2>"$GATE_TMP/err" && [[ ! -s "$GATE_TMP/err" ]] \
# scripts/build-loop.sh:2114
    fgit "$w" -C "$w" status --porcelain=v1 -z --untracked-files=no > "$GATE_TMP/wstatus" 2>"$GATE_TMP/err" && [[ ! -s "$GATE_TMP/err" ]] \
# scripts/build-loop.sh:2298
    out="$(fgit "$MAINWT" -C "$MAINWT" status --porcelain --untracked-files=normal -- "$WT_BASE_NAME" 2>/dev/null)" || rc=128
# scripts/build-loop.sh:2338
  if fgit "$p" -c status.showUntrackedFiles=normal worktree remove -- "$p" 2>"$GATE_TMP/err"; then echo "freed $b $p"; return 0; fi
```

The enclosing units were read whole: `checkout_gate` (`:1710-1721`), `wt_base`'s status/check-ignore branch (`:2290-2305`), `free_one` through its last line (`:2318-2345`), and fgit (`:1057-1086`).

The unpinned work-tree calls are exactly the three writes, `git -C "$w" checkout-index -f -q -- "$p"` (`:2139`), `git -C "$w" ... merge --ff-only -q "$NEW"` (`:2149`) and `git worktree add -q --lock --reason "$reason" "$DIR" "$br"` (`:2263`), plus non-converting forms: `git -C "$MAINWT" check-ignore` (`:2299`, `:2381`), `git diff-index --cached` (`:2771`, `:3044`), `gate_git hash-object --no-filters` (`:1586`, `:2029`, `:2044`, `:2055`, `:2136`), `git -C "$d" ls-files -z --stage` (`:1071`), and in dev-cycle-read.sh `git ls-files -z --others` (`:867`) and plain `git ls-files -z` (`:923`). Every other `git diff`/`diff-tree`/`merge-tree` in build-loop.sh compares blobs, trees or commits through `gate_git` in the object-only gate repository (e.g. `gate_git diff --numstat ... "$1" "$2"` on blob ids, `:1496`; `gate_git diff --name-only -z --no-renames "$3" "$4"` on commits, `:2964`) (paraphrased — no quote available because the claim covers the absence of further converting calls; it rests on a grep of every `git`/`gate_git`/`ugit`/`fgit` invocation, including `nul_list ... git` forms, across both files). No `git status`, `diff` against the work tree, `add`, `stash`, `update-index`, `diff-files`, `reset`, `checkout` or `restore` call exists in either file outside the ones listed (paraphrased — no quote available because the claim covers absence of code: no matching grep results).

On the critic's gap: build-loop.sh sources only `lib/dev-cycle-read.sh`, `lib/rubric-check.sh` and (under `--migrated`) `lib/migrations.sh` (`source "$READ_LIB"` `:815`, `source "$RUBRIC_LIB"` `:820`, `source "$SCRIPT_DIR/lib/migrations.sh"` `:2822`); none of the three sources another file, and `board-answer.sh` is not referenced (paraphrased — no quote available because the claim covers absence: no grep hits). `rubric-check.sh` has no git invocation; `migrations.sh`'s one, `git init -q .` (`:91`), runs in a fresh `mktemp -d`. The one script build-loop.sh execs, `bash "$SCRIPT_DIR/questions.sh" archive` (`:2053`), runs in `$GATE_TMP/qa`, which is not a repository.

Executed: on a repository whose `*.dat` files carry a clean+process filter and were made stat-dirty, `ls-files --stage`, `ls-files`, `ls-files --others`, `check-ignore`, `diff-index --cached`, `hash-object --no-filters`, `rev-parse` and `worktree list` together logged no filter invocation ("0 lines"); `fgit ... worktree remove` logged 0 invocations where the same plain `worktree remove` logged 3.

**Evidence:** `scripts/build-loop.sh:1057-1086`, `scripts/build-loop.sh:1710-1721`, `scripts/build-loop.sh:2106-2151`, `scripts/build-loop.sh:2263`, `scripts/build-loop.sh:2290-2305`, `scripts/build-loop.sh:2318-2345`, `scripts/build-loop.sh:2381`, `scripts/build-loop.sh:2771`, `scripts/build-loop.sh:3044`, `scripts/lib/dev-cycle-read.sh:867`, `scripts/lib/dev-cycle-read.sh:923`, `scripts/lib/migrations.sh:91`, /tmp/claude-1000/s/002656775965/scratchpad/2026-12-03-gate-pin-filter-drivers/review3/fc-sub/probe-out.txt

---

## Claim 13a: "With none of the five stray variables set and GIT_CONFIG unset for the read, fgit's name read for DIR and git's submodule status child for DIR/PATH consult the same repository config"

**Submitted by:** security-reviewer
**Location:** `scripts/build-loop.sh:1057-1086`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** security-reviewer
**Scope:** Covers the config fgit reads at `DIR/PATH` versus the config git 2.39's status child for `DIR/PATH` uses, for a filter in the submodule's own config, one reached by `includeIf "gitdir:..."`, and with the submodule's `core.worktree` pointing outside its path; does not establish other git versions, `includeIf "onbranch:"`/`hasconfig:` conditions, or which nested submodules each side recurses into (Claim 13b).

fgit reads names with the same discovery the child gets, from `DIR/PATH` itself, with `GIT_CONFIG` removed only from that read:

```bash
# scripts/build-loop.sh:1065
    rc=0; env -u GIT_CONFIG git -C "$d" config -z --name-only --get-regexp '^filter\.' > "$GATE_TMP/fk" 2>/dev/null || rc=$?
```

and refuses before reading if a stray variable is set (`k="$(stray_vars)"; [[ -z "$k" ]] || { FGIT_WHY=...; return 125; }`, `:1062`). The final call passes the pins as `GIT_CONFIG_KEY_n` env pairs (`env "${pin[@]}" "GIT_CONFIG_COUNT=$c" git "$@"`, `:1085`), which a submodule child inherits (paraphrased — no quote available because the inheritance is git's `prepare_submodule_repo_env`, which keeps `GIT_CONFIG_COUNT`/parameters and sets `GIT_DIR=.git` in the submodule's directory; confirmed behaviourally below rather than from git's source). Both sides therefore resolve `DIR/PATH/.git` to the same git directory and its config file; `core.worktree` changes the child's work tree, not which config it reads.

Executed (git 2.39.5): a filter defined only in the submodule's config ran twice under plain `git status` of the superproject and 0 times under `fgit . status` (superproject had no `filter.*` names); the same held with the filter defined via `includeIf "gitdir:<submodule gitdir>"` (2 vs 0) and with the submodule's `core.worktree` pointed at a checkout outside `sup/sub` (2 vs 0, the submodule's toplevel reading as the outside path).

**Evidence:** `scripts/build-loop.sh:1024`, `scripts/build-loop.sh:1057-1086`, /tmp/claude-1000/s/002656775965/scratchpad/2026-12-03-gate-pin-filter-drivers/review3/fc-sub/probe-out.txt

---

## Claim 13b: "so a submodule filter is pinned inside the status"

**Submitted by:** security-reviewer
**Location:** `scripts/build-loop.sh:1066-1078`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** security-reviewer
**Scope:** Covers submodules at any depth that are populated under their recorded path, and a first-level submodule whose `core.worktree` points elsewhere; does not hold for a nested submodule populated only under a relocated `core.worktree` (shown unpinned), and does not establish the behaviour of a name written after fgit's read (the S1-accepted window).

The conclusion holds for the critic's direct case but needs a qualifier at the gap the critic named. fgit decides which nested submodules to read by testing for `.git` under `DIR/PATH`, not under the submodule's actual work tree:

```bash
# scripts/build-loop.sh:1071-1078
    git -C "$d" ls-files -z --stage > "$GATE_TMP/fs" 2>/dev/null || { FGIT_WHY="the submodules in $d could not be listed"; return 125; }
    rc=0; LC_ALL=C grep -z '^160000 ' "$GATE_TMP/fs" > "$GATE_TMP/fg" || rc=$?
    [[ "$rc" -le 1 ]] || { FGIT_WHY="the submodules in $d could not be listed"; return 125; }
    while IFS= read -r -d '' k; do
      p="${k#*$'\t'}"
      [[ "$k" != 160000\ * || ! ( -e "$d/$p/.git" || -L "$d/$p/.git" ) ]] || todo+=("$d/$p")
    done < "$GATE_TMP/fg"
```

(excerpt ends :1078; enclosing fgit() continues to :1086 — read.) git's status child for a submodule whose `core.worktree` points outside its path recurses into nested submodules populated in that outside work tree.

Executed: with `sup/sub`'s `core.worktree` set to an outside checkout holding a populated nested submodule `nest` (no `nest/.git` under `sup/sub`), and `nest`'s config defining a distinct driver `nn` that no config fgit reads names, plain status ran `nn`'s clean twice and **`fgit . status` also ran it twice** (rc 0). Control: the same nested submodule populated under `sup/sub/nest` with `core.worktree` unset ran 2 times plain and 0 times under fgit. (An earlier run of the gap case read 0 under fgit only because the nested driver shared the name `sl` with one still in the submodule's config; probe2 uses a distinct name.)

Precise version: "a filter in any submodule populated under its recorded path, at any depth, is pinned inside the status; a nested submodule reached only through a submodule's `core.worktree` pointing elsewhere is not enumerated, so its filters run." Such a layout is an unusual configuration, not one git sets up itself; whether it matters under S1 is for the critic and rubric.

**Evidence:** `scripts/build-loop.sh:1057-1086`, /tmp/claude-1000/s/002656775965/scratchpad/2026-12-03-gate-pin-filter-drivers/review3/fc-sub/probe2-out.txt, /tmp/claude-1000/s/002656775965/scratchpad/2026-12-03-gate-pin-filter-drivers/review3/fc-sub/probe3-out.txt

---

## Claim 14a: "Pinning the clean filter off in the four read-only calls skips [the clean filter's work] for each stat-dirty file during the gate's reads."

**Submitted by:** performance-reviewer
**Location:** `scripts/build-loop.sh:1079-1085`
**Type:** Performance
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** performance-reviewer
**Scope:** Covers that no clean filter (one-shot or long-running process) runs for stat-dirty filtered files in fgit's status and worktree-remove calls, measured with shim filters, not a real git-lfs install (none in the sandbox); does not establish wall-clock savings, nor that the reads stay clean afterwards (a stat-dirty filtered file whose raw bytes differ from its blob then reads as modified, which FGIT_NOTE words).

fgit pins every enumerated driver's clean, smudge and process empty and required false:

```bash
# scripts/build-loop.sh:1079-1085
  for k in "${!seen[@]}"; do
    for v in clean= smudge= process= required=false; do
      pin+=("GIT_CONFIG_KEY_$c=filter.${k#x}.${v%%=*}" "GIT_CONFIG_VALUE_$c=${v#*=}"); c=$((c + 1))
    done
  done
  [[ ${#pin[@]} -eq 0 ]] || FGIT_NOTE="; the gate reads tracked files without the repository's filter drivers, so a filtered file whose timestamps changed, or that was just written, can read as modified until git status there refreshes the index"
  env "${pin[@]}" "GIT_CONFIG_COUNT=$c" git "$@"
```

Executed, 3 stat-dirty (touched, same size) `*.dat` files: clean-only driver, plain status 3 clean processes, fgit status 0; clean+process driver, plain status 1 process start + 3 clean requests, fgit status 0; worktree remove, plain 3, fgit 0. The proxy is a shim filter that records invocations, as the brief allows.

**Evidence:** `scripts/build-loop.sh:1057-1086`, /tmp/claude-1000/s/002656775965/scratchpad/2026-12-03-gate-pin-filter-drivers/review3/fc-sub/probe-out.txt

---

## Claim 14b: "[what is skipped is] a git-lfs clean process for each stat-dirty file"

**Submitted by:** performance-reviewer
**Location:** `scripts/build-loop.sh:1079-1085`
**Type:** Performance
**Verdict:** Incorrect
**Confidence:** Medium
**Verification mode:** executed
**Legibility-target:** performance-reviewer
**Scope:** Covers git's choice between a driver's `process` and `clean` (git 2.39.5, shim filters) and the resulting cost shape; does not establish what a given git-lfs version writes into config (no git-lfs in the sandbox; that `git lfs install` writes `filter.lfs.process = git-lfs filter-process` is from git-lfs's documented behaviour since 2.0, not run here), nor real lfs timings.

The cost model is wrong for a driver with a `process` command, which is the shape `git lfs install` configures. With both `clean` and `process` set, git started **one** long-running filter process per git call and sent it one clean request per stat-dirty file; the `clean` command never ran (probe log: `process-start pid=…;request command=clean pathname=f1.dat;request command=clean pathname=f2.dat;request command=clean pathname=f3.dat;`). A process per file is what a clean-only driver costs (3 separate `clean` pids in the same probe). So for git-lfs the pin saves one filter-process start per fgit call plus one per-file clean request (lfs's hashing of that file), not a process spawn per file. The conclusion that the pin removes per-file lfs work holds (14a); the stated mechanism does not, and a reader sizing the saving by process spawns would overcount it.

**Evidence:** `scripts/build-loop.sh:1079-1085`, /tmp/claude-1000/s/002656775965/scratchpad/2026-12-03-gate-pin-filter-drivers/review3/fc-sub/probe-out.txt

---

## Claims Requiring Attention

### Incorrect
- **Claim 14b** (`scripts/build-loop.sh:1079-1085`): git-lfs is a `process` driver; git runs one filter-process per git call with a clean request per stat-dirty file, not a clean process per file. Restate the saving as "one lfs filter-process and its per-file clean requests per read".

### Mostly Accurate
- **Claim 13b** (`scripts/build-loop.sh:1071-1078`): pinned for submodules populated under their recorded path at any depth; a nested submodule populated only under a submodule's relocated `core.worktree` is not enumerated and its filter ran inside `fgit . status` (2 of 2 invocations).

## Escalations

- research doc :43 / fgit call sites, r3: "--start/--prompt with --dir and --merge without a default-branch checkout run no fgit" → security-reviewer (routed in the pass-3 shared block).

## Verdict stability

11 clusters; all reporting replicates agreed on 6 (1, 3, 4, 9, 10, 11). Disagreements: Claim 2 (Stale, Stale, Mostly Accurate), Claim 5 (—, Mostly Accurate, Mostly Accurate: single-replicate gaps count as disagreement), Claim 6 (r1 only), Claim 7 (r3 only), Claim 8 (Mostly Accurate, Mostly Accurate, Incorrect). Agreement 6/11 = 55%.
