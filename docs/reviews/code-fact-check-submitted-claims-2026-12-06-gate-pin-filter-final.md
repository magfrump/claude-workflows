Commit: ce44ea99

# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-12-03-gate-pin-filter-drivers (branch fix/gate-pin-filter-drivers)
**Scope:** Stage 2.5 submitted claims only (two security-reviewer endorsements, numbered 13 and 14 after Stage 1's harvested claims), verdicted against an archive of ce44ea99 (`git archive ce44ea99`), not the live worktree. No harvesting from the diff.
**Checked:** 2026-12-06
**Total claims checked:** 2
**Summary:** 2 verified, 0 mostly accurate, 0 stale, 0 incorrect, 0 unverifiable

Execution provenance (applies to both `executed` claims below). `...` = `/tmp/claude-1000/s/476936678491/scratchpad/2026-12-03-gate-pin-filter-drivers/sub`. The branch tree is `.../src` (`git archive ce44ea99`); contrast trees are `.../src-pre` (`git archive dad5f52e^`) and `.../src-main` (`git archive refs/heads/main`, 22e0d3bb). Every run used `git version 2.39.5`, ran in a fresh `git init -b main` repository under `.../r13.mfB6/r` or `.../r14.GSN0/r`, and ran in the foreground under `timeout 60`. No probe process outlived its command (checked with `ps` before writing this report).

- Claim 13: `PATH=.../bin:$PATH timeout 60 bash .../src/scripts/build-loop.sh --worktree-base` · cwd `.../r13.mfB6/r` · exit 2 · 2026-12-07T04:59:17Z · output `.../logs/claim13.log`. Contrast at dad5f52e^: same command with `.../src-pre` · exit 2 · 2026-12-07T04:59:24Z · output `.../logs/claim13-pre.log`. Shim `.../bin/git` exits 3 when an argument equals `^filter\.` and execs the real git otherwise.
- Claim 14: `timeout 60 bash .../src/scripts/build-loop.sh --worktree-base`, then main's tree, then `timeout 60 git status --porcelain` · cwd `.../r14.GSN0/r` · exits 0, 0, 0 · 2026-12-07T04:59:37Z to 04:59:38Z · output `.../logs/claim14.log`.

No `docs/reviews/hallucination-patterns.md` entry applies; neither claim names a symbol that might not exist.

---

## Submitted Claims

## Claim 13: "dad5f52e's wt_base change propagates fgit's FGIT_WHY to the refusal line when fgit's filter-name read fails."

**Submitted by:** security-reviewer
**Location:** `scripts/build-loop.sh:2300-2306`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** security-reviewer (its "What Looks Good" endorsement of wt_base's refusal text after dad5f52e)
**Scope:** Covers the `--worktree-base` refusal line when fgit's `git config --get-regexp '^filter\.'` read exits above 1 in the main worktree, at ce44ea99 versus dad5f52e^; does not establish the wording for fgit's other two FGIT_WHY causes (stray variable, submodule listing; by the same branch, not run here), FGIT_NOTE's arrival on the not-ignored refusal, or the `--start`/`--prompt` path that reaches wt_base from `:2260`.

The read failure sets FGIT_WHY and returns 125 before the status call:

```bash
# scripts/build-loop.sh:1066-1067
    rc=0; env -u GIT_CONFIG git -C "$d" config -z --name-only --get-regexp '^filter\.' > "$GATE_TMP/fk" 2>/dev/null || rc=$?
    [[ "$rc" -le 1 ]] || { FGIT_WHY="the filter drivers configured in $d could not be read (git config exit $rc)"; return 125; }
```
(excerpt ends :1067; enclosing fgit() continues to :1087 — read)

wt_base now calls fgit in the current shell with output to a file, so the variable survives, and the first refusal branch takes it:

```bash
# scripts/build-loop.sh:2300-2306
    fgit "$MAINWT" -C "$MAINWT" status --porcelain --untracked-files=normal -- "$WT_BASE_NAME" > "$GATE_TMP/wb" 2>/dev/null || rc=128
    out="$(cat "$GATE_TMP/wb")"
    [[ "$rc" -ne 0 ]] || GIT_LITERAL_PATHSPECS=0 git -C "$MAINWT" check-ignore -q -- "$WT_BASE_NAME/wt-x" 2>/dev/null || rc=$?
    if [[ "$rc" -gt 1 && -n "$FGIT_WHY" ]]; then WT_BASE_WHY="$FGIT_WHY"
    elif [[ "$rc" -gt 1 ]]; then WT_BASE_WHY="git could not say whether it ignores $b (git status or check-ignore failed)"
    elif [[ "$rc" -eq 1 || -n "$out" ]]; then WT_BASE_WHY="git does not ignore everything in $b in the main worktree (its .gitignore, or a negation in another one); make it ignore the directory's contents, as a .gitignore of * does${out:+$FGIT_NOTE}"
    else WT_BASE="$b"; return 0; fi
```
(excerpt ends :2306; enclosing wt_base() continues to :2309 — read)

The mode prints it: `wt_base || { echo "refuse worktree-base: $WT_BASE_WHY"; exit 2; }` (`scripts/build-loop.sh:3156`). dad5f52e replaced `out="$(fgit "$MAINWT" ... 2>/dev/null)" || rc=128`, where fgit ran in a subshell and FGIT_WHY was lost (quoted from `git show dad5f52e -- scripts/build-loop.sh`).

Executed: with the shim, ce44ea99 printed `refuse worktree-base: the filter drivers configured in .../r13.mfB6/r could not be read (git config exit 3)` and exited 2, matching the critic's evidence. The same run against dad5f52e^ printed the generic `refuse worktree-base: git could not say whether it ignores .../r13.mfB6/r/.worktrees (git status or check-ignore failed)` and exited 2. Without the shim, ce44ea99 printed `ok .../r13.mfB6/r/.worktrees` and exited 0. The specific line therefore comes from dad5f52e's change.

**Evidence:** `scripts/build-loop.sh:1066-1067`, `scripts/build-loop.sh:2300-2306`, `scripts/build-loop.sh:3156`, `.../logs/claim13.log`, `.../logs/claim13-pre.log`

---

## Claim 14: "With a filter planted on a stale tracked file in `.worktrees`, `--worktree-base` at ce44ea99 runs no clean filter while the owner's plain `git status` does."

**Submitted by:** security-reviewer
**Location:** `scripts/build-loop.sh:2300`, `scripts/build-loop.sh:1058-1087`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** security-reviewer (its endorsement that wt_base's status read is pinned, H1)
**Scope:** Covers a one-shot `filter.probe.clean` in the repository's `.git/config`, selected by a committed `.gitattributes`, on a stat-dirty tracked `.worktrees/stale.txt` whose content matches its blob, with git 2.39.5; does not establish a `process` (long-running) driver, a filter selected inside a submodule, a filter added after fgit's name read (the window S1 accepts), or the result when the raw bytes differ from the blob (then status lists the file and wt_base refuses with FGIT_NOTE instead of printing ok).

fgit turns each configured driver name into empty `clean`, `smudge` and `process` pins and `required=false`, then runs the call with those pairs:

```bash
# scripts/build-loop.sh:1079-1086
  for k in "${!seen[@]}"; do
    for v in clean= smudge= process= required=false; do
      pin+=("GIT_CONFIG_KEY_$c=filter.${k#x}.${v%%=*}" "GIT_CONFIG_VALUE_$c=${v#*=}"); c=$((c + 1))
    done
  done
  [[ ${#pin[@]} -eq 0 ]] || FGIT_NOTE="; the gate reads tracked files without the repository's filter drivers, so a filtered file whose timestamps changed, or that was just written, can read as modified until git status there refreshes the index"
  env "${pin[@]}" "GIT_CONFIG_COUNT=$c" git "$@"
}
```

wt_base's only content-reading call goes through fgit (`scripts/build-loop.sh:2300`, quoted under Claim 13). Its other git call, `check-ignore -q` at `:2302`, matches paths against ignore rules without reading file content (paraphrased — no quote available because this is git's documented check-ignore behaviour, not code in this repo; the executed result below confirms it here).

Executed (`.../logs/claim14.log`): the clean shim appends a line to a marker file each time it runs. After the commit, `touch -d '2001-01-01'` made the tracked file stat-dirty. Then:
- ce44ea99 `--worktree-base`: printed `ok .../r14.GSN0/r/.worktrees`, exit 0, marker absent, so no clean filter ran.
- main's (22e0d3bb) `--worktree-base`, with no re-touch in between: marker `clean ran 3843721 .worktrees/stale.txt`. This shows the file was still stat-dirty after the ce44ea99 run, so the absent marker is not explained by a clean index.
- After re-touching, the owner's plain `git status --porcelain`: marker `clean ran 3843733 .worktrees/stale.txt`.

**Evidence:** `scripts/build-loop.sh:1058-1087`, `scripts/build-loop.sh:2300-2302`, `.../logs/claim14.log`

---

## Claims Requiring Attention

None. Both submitted claims are Verified. The Scope residues are listed under each claim.

## Goal-Alignment Note

The goal is to confirm that fix/gate-pin-filter-drivers is clean before it merges. Both security-reviewer endorsements hold under execution at ce44ea99. dad5f52e's fix is what produces the specific fgit refusal in `--worktree-base` (the parent commit printed the generic line). wt_base's status read runs no repository filter on a stale tracked file, while the owner's own `git status` and main's gate do. Neither verdict adds a fix round. Two residues are left unexercised: a `process` driver, and a filter selected in a submodule under `.worktrees`. Pass 3's submitted-claims report (`docs/reviews/code-fact-check-submitted-claims-2026-12-03-gate-pin-filter-pass3.md`, Claims 12-14) already exercised both at the fgit level.
