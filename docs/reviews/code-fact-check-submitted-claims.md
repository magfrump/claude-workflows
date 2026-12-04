Commit: bb7bf9da

# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-12-03-gate-pin-filter-drivers (branch fix/gate-pin-filter-drivers)
**Scope:** Stage 2.5 submitted claims only (three critic endorsements), verdicted against an archive of bb7bf9da (`git archive bb7bf9da scripts test`), not the live worktree. No harvesting from the diff.
**Checked:** 2026-12-03
**Total claims checked:** 3 (5 atoms after splits: 12, 13a, 13b, 14a, 14b)
**Summary:** 3 verified, 1 mostly accurate, 0 stale, 1 incorrect, 0 unverifiable

Execution provenance (applies to every `executed` claim below). Probes ran in fresh temp dirs under the scratch dir, under `timeout 120`, with `git version 2.39.5`, after loading only `git_harden` (`scripts/lib/dev-cycle-read.sh:360-375`) and `stray_vars`/`fgit` (`scripts/build-loop.sh:1024`, `:1056-1086`) from the archive and calling `git_harden`. Filters are shims: `clean.sh` appends one log line per process and passes content through; `proc.py` speaks git's long-running filter protocol v2 (the git-lfs `filter.<name>.process` shape) and logs its start and each request.
- `timeout 120 bash probe.sh` · cwd `/tmp/claude-1000/s/002656775965/scratchpad/2026-12-03-gate-pin-filter-drivers/review3/fc-sub` · exit 0 · 2026-12-04T02:12:12Z · output `.../fc-sub/probe-out.txt`
- `timeout 120 bash probe2.sh .../fc-sub/run.2nURL5` · same cwd · exit 0 · 2026-12-04T02:12:33Z · output `.../fc-sub/probe2-out.txt`
- `timeout 120 bash .../fc-sub/probe3.sh .../fc-sub/run.2nURL5` · cwd `.../fc-sub/run.2nURL5` · exit 0 · 2026-12-04T02:12:45Z · output `.../fc-sub/probe3-out.txt`

(`...` = `/tmp/claude-1000/s/002656775965/scratchpad/2026-12-03-gate-pin-filter-drivers/review3`.) No probe process outlived its script.

No `docs/reviews/hallucination-patterns.md` entry applies to these claims; none of the verdicts below is a fabricated symbol.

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

## Goal-Alignment Note

The goal is a clean final confirming review of fix/gate-pin-filter-drivers. Claim 12 (every converting work-tree read is pinned; the rest are writes or non-converting) and Claim 13a hold under execution, so the security-reviewer's coverage endorsement stands. Claim 13b's residue is new: a submodule whose `core.worktree` points outside its path can carry an unpinned nested filter into the gate's status; it is an exotic layout, and whether it is in scope under S1 (honest slips) or merits a residual line is a call for the critic and rubric, not this report. Claim 14b is a wording error in a performance endorsement and changes no gate verdict.
