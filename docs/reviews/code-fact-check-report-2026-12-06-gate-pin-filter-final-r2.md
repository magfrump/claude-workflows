Commit: ce44ea99

# Code Fact-Check Report

**Repository:** claude-workflows, worktree `/workspace/.worktrees/wt-2026-12-03-gate-pin-filter-drivers`
**Scope:** branch `fix/gate-pin-filter-drivers` at ce44ea99, `git diff refs/heads/main...HEAD`: `scripts/build-loop.sh`, `test/scripts/build-loop-{check,dispatch,free,merge}.bats`, `docs/working/research-2026-12-03-gate-pin-filter-drivers.md`, the brief's Status line, and the bodies of 80cadb08, 270999db, bb7bf9da, dad5f52e. Pass 4 (final confirming pass, k=3), replicate r2.
**Checked:** 2026-12-06 (executions ran 2026-12-07T04:45Z-04:50Z UTC)
**Total claims checked:** 27
**Summary:** 20 verified, 6 mostly accurate, 0 stale, 1 incorrect, 0 unverifiable

Hallucination log `docs/reviews/hallucination-patterns.md` read first. Claim 1 (a case count in prose) is the shape of the logged count-drift patterns ("All 85 tests ... but the suites hold 97", "mode1-equiv 33 ... holds 25"); here the count is current. No other claim resembles a logged pattern.

Execution provenance. Every run was in the scratch dir `S=/tmp/claude-1000/s/476936678491/scratchpad/2026-12-03-gate-pin-filter-drivers/fc-r2`, never in the worktree. Tools: git 2.39.5 and the system bats. No git-lfs (sed stands in for it), no network. Each probe ran in the foreground under `timeout`, and none is still running (checked with `ps`).

- **E1 (branch cases):** cwd is the worktree, `TMPDIR=$S timeout 500 bats -f 'gate-pin-filter-drivers' test/scripts/build-loop-{check,merge,free,dispatch}.bats`. Started 2026-12-07T04:46:18Z, exit 0, 10 of 10 ok. Output: `$S/logs/bats-branch.txt`.
- **E2 (main):** cwd `$S/main.*`, a `git archive d76eb925 scripts test` copy with d2050b20's four bats files copied in. Same command, started 2026-12-07T04:46:49Z, exit 1: 9 of 10 not ok, only case 7 (lfs fast-forward) ok. Output: `$S/logs/bats-main-d76eb925.txt`.
- **E3 (pre-merge branch):** cwd `$S/pre.*`, a `git archive d2050b20 scripts test` copy. Same command, started 2026-12-07T04:46:57Z, exit 0, 10 ok. Output: `$S/logs/bats-pre-d2050b20.txt`.
- **E4:** cwd is the worktree, `bats -f 'ordinary git setup' test/scripts/build-loop-merge.bats`. Started 2026-12-07T04:50:00Z, exit 0, 1 ok. Output: `$S/logs/bats-ordinary.txt`.
- **P1/P2 (git filter semantics):** `bash $S/probe1.sh`, `bash $S/probe2.sh` in fresh mktemp dirs. P2 started 2026-12-07T04:45:45Z, exit 0. Output: `$S/logs/probe2.txt`. P1 is superseded: it reused one mtime, so later steps did not re-hash (`$S/logs/probe1.txt`).
- **P3 (fgit extracted):** `stray_vars` and `fgit` copied by awk from HEAD's `scripts/build-loop.sh` into `$S/fgit-extract.txt`, then sourced by `$S/probe3.sh`. Started 2026-12-07T04:47:31Z, exit 0. Output: `$S/logs/probe3.txt`.
- **P4 (restore then fast-forward):** `$S/probe4.sh`, started 2026-12-07T04:47:38Z, exit 0. Output: `$S/logs/probe4.txt`.
- **P5 (caller `GIT_CONFIG_PARAMETERS`, end to end):** a copy of HEAD's check.bats with probe cases appended, in a `git archive ce44ea99` copy. Started 2026-12-07T04:49:13Z, exit 0. Output: `$S/logs/probe5-param.txt`.
- **P6 (caller pair against the four pins):** `$S/probe6.sh`, started 2026-12-07T04:49:32Z, exit 0, output `$S/logs/probe6.txt`. Then case G, started 2026-12-07T04:49:50Z, output `$S/logs/probe6g.txt`.
- **P7 (racily clean):** `$S/probe7.sh`, started 2026-12-07T04:50:18Z, exit 0. Output: `$S/logs/probe7.txt`.

---

## Claim 1: "fails 9 of the 10 cases it now selects, all but the lfs fast-forward case, which passes on both; on this branch all pass. The first seven are the original reproduction (6 of 7 fail at main); the GIT_CONFIG case (review pass 1) and the two GIT_DIR cases (review passes 2 and 3) were added with their fixes."

**Location:** `docs/working/research-2026-12-03-gate-pin-filter-drivers.md:5`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the reproduction command against d76eb925's scripts with the branch's test files (d2050b20, the pre-merge tip), and at HEAD; does not establish that each main failure is for the reason the case's name gives beyond the failure lines quoted.

E2 has 9 `not ok` and one `ok`, `ok 7 --merge into W in a git-lfs-shaped repository`. E1 and E3 have 10 of 10 ok. The failures at main are the intended ones. The check case prints `refuse ...: ... git status failed or warned in the checkout`, because the planted process filter ran. The merge case prints `merged ...`, because main merged. The free case's marker is listed after `# the gate ran a filter`. Both GIT_DIR cases print `ok`/`merged` where a refusal is expected (`$S/logs/bats-main-d76eb925.txt` lines 22, 53, 70, 85-86, 137). 10 = 7 + 1 + 2, which matches the four `@test` names that carry `gate-pin-filter-drivers` in check.bats, the three in merge.bats, one in free.bats and two in dispatch.bats.

**Evidence:** `docs/working/research-2026-12-03-gate-pin-filter-drivers.md:5`, `test/scripts/build-loop-check.bats:988-1043`, `test/scripts/build-loop-merge.bats:74-107`, `$S/logs/bats-branch.txt`, `$S/logs/bats-main-d76eb925.txt`, `$S/logs/bats-pre-d2050b20.txt`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 2: Site table: seven calls at main (lines 1642, 2038, 2063, 2073, 2261, 2222, 2187), their kinds and their at-main confirmations

**Location:** `docs/working/research-2026-12-03-gate-pin-filter-drivers.md:11-19`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each cited line of `git show d76eb925:scripts/build-loop.sh` and the bats cases cited as confirmation; does not re-run the "scratch probe" cited for the restore row (P4 covers the same behaviour at HEAD).

Every cited line at d76eb925 holds the named call: `1642: git status --porcelain=v1 -z --untracked-files=no --ignore-submodules=none`, `2038: git -C "$w" status`, `2063: git -C "$w" checkout-index -f -q`, `2073: ... merge --ff-only`, `2187: git worktree add -q --lock`, `2222: out="$(git -C "$MAINWT" status ...`, `2261: if git -c status.showUntrackedFiles=normal worktree remove`. The "confirmed at main" outcomes match E2 (Claim 1). The "ordinary git setup" case's clean marker, cited for the fast-forward row, still appears on the branch, where the W status is pinned, so it comes from the fast-forward (E4 ok; `test/scripts/build-loop-merge.bats:71` `[ -e "$BATS_TEST_TMPDIR/clean-ran" ]`).

**Evidence:** `$S/bl-main.txt` (d76eb925's script), `test/scripts/build-loop-merge.bats:57-72`, `$S/logs/bats-ordinary.txt`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 3: "-c splits at the first =, so a driver named a=b would pin the wrong key (tested)"

**Location:** `docs/working/research-2026-12-03-gate-pin-filter-drivers.md:38` (also `scripts/build-loop.sh:1050-1051`)
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `git -c` against an env pair for a driver name holding "="; does not establish behaviour for names holding a newline or NUL (git config rejects those in subsection names anyway).

P2: `git -c 'filter.a=b.clean=' config --show-scope --get-regexp '^filter\.a'` prints `command	filter.a b.clean=`, so the key is `filter.a` with value `b.clean=`. The real driver's mark appears (`P3a ... marks: eq`). The env pair `GIT_CONFIG_KEY_0=filter.a=b.clean` pins it (`P3b ... marks:` empty).

**Evidence:** `$S/logs/probe2.txt`, `$S/logs/probe1.txt` (the `--show-scope` line)
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 4: Name source: "git config ... run with GIT_CONFIG unset (git config alone reads that legacy variable's one file in place of the repository's ...), at the call's own directory (includes and config.worktree counted ...), plus each populated submodule below it"

**Location:** `docs/working/research-2026-12-03-gate-pin-filter-drivers.md:39`; `scripts/build-loop.sh:1042-1046`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers GIT_CONFIG, include.path and depth-2 nested submodules; does not establish config.worktree (not probed; static: `git -C "$d" config` reads it as any config read does) or a submodule relocated by core.worktree (a stated residual, `:50`).

P1/P2: `GIT_CONFIG=empty.cfg git config -z --name-only --get-regexp '^filter\.'` prints nothing (rc 1). Under `env -u GIT_CONFIG` the same read lists `filter.p.smudge filter.p.clean filter.a=b.clean`. A `git status` with GIT_CONFIG set still runs the repository's filter (`P4 ... marks: clean`). An `include.path` file's `filter.inc.clean` is listed. P3: the extracted fgit pins a filter defined only in a submodule's submodule (`fgit status depth 2: rc=0 ... marks:` empty, while the unpinned status gives `marks: deep`). The code reads `env -u GIT_CONFIG git -C "$d" config -z --name-only --get-regexp '^filter\.'` (`scripts/build-loop.sh:1066`) and queues `todo+=("$d/$p")` for each `160000` entry with a `.git` (`:1077`).

**Evidence:** `scripts/build-loop.sh:1058-1087`, `$S/logs/probe1.txt`, `$S/logs/probe2.txt`, `$S/logs/probe3.txt`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 5: "Values: clean, smudge, process empty (git treats an empty command as no filter) and required=false, without which filter.lfs.required=true makes status exit 128"

**Location:** `docs/working/research-2026-12-03-gate-pin-filter-drivers.md:40`; `scripts/build-loop.sh:1041-1042`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers clean, process and required on git 2.39.5; does not establish other git versions.

P2: with the four pins, a configured clean filter does not run (`P1b ... marks:` empty), and neither does a configured process filter (`P1d`). Unpinned, the process filter runs (`P1c ... marks: process`). With `required=true` and only clean/smudge/process pinned, status fails: `fatal: a.txt: clean filter 'p' failed`, `rc=128` (`P2a`). With `required=false` added, `rc=0` (`P2b`). P6 adds a detail: the empty `process` pin also disables a `clean` set elsewhere. With the four pins, a caller's `GIT_CONFIG_PARAMETERS` clean leaves no mark (`D ... :` empty). With the clean pin alone it does (`B ...: param`).

**Evidence:** `$S/logs/probe2.txt`, `$S/logs/probe6.txt`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 6: "In wt_base fgit writes to a file, not $(...), so its reason (FGIT_WHY) and the false-refusal note survive into the refusal"

**Location:** `docs/working/research-2026-12-03-gate-pin-filter-drivers.md:42`; `scripts/build-loop.sh:2299-2305`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers FGIT_WHY through the redirect form and its routing to WT_BASE_WHY; the FGIT_NOTE half rests on the same bash semantics, but no `--start` refusal carrying the note was run.

P3: `fgit r -C r status > file` with GIT_WORK_TREE set leaves `rc=125 WHY=[GIT_WORK_TREE is set]`. The same call inside `o="$(fgit ...)"` leaves `WHY=[]`. The code routes it: `fgit "$MAINWT" ... > "$GATE_TMP/wb" 2>/dev/null || rc=128` then `if [[ "$rc" -gt 1 && -n "$FGIT_WHY" ]]; then WT_BASE_WHY="$FGIT_WHY"` (`scripts/build-loop.sh:2300-2303`). Dispatch appends `; give --dir` (`:2260`). E1 case 10 asserts exactly `refuse $B: GIT_DIR is set in the caller's environment, so git can read another repository, work tree, index or object store; give --dir`.

**Evidence:** `scripts/build-loop.sh:2281-2310`, `scripts/build-loop.sh:2260`, `test/scripts/build-loop-dispatch.bats:58-62`, `$S/logs/probe3.txt`, `$S/logs/bats-branch.txt`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 7: "Now --merge --approved and --land-cycle refuse them when the default branch is checked out in a worktree (W), and --start and --prompt on the default worktree base; with --dir, a reused worktree or no such checkout no fgit call runs ... The orchestrator's --state refuses them each iteration."

**Location:** `docs/working/research-2026-12-03-gate-pin-filter-drivers.md:43`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `--merge --approved` and `--start` (E1 cases 6 and 10) and, from static reading, `--land-cycle` (`land cycle`, `:3070`) and `--prompt` (same dispatch path); does not establish a `--dir` equal to the default path, which still runs wt_base (`:2260` compares DIR, not whether --dir was given).

`land` runs `fgit "$w" ...` only inside `if [[ -n "$w" ]]` (`scripts/build-loop.sh:2105-2116`). dispatch runs `wt_base` only when `[[ "$DIR" == "$MAINWT/$WT_BASE_NAME/wt-$stem" ]]` (`:2260`), never on the reused-worktree branch (`:2245-2255`). caller_gate covers `state`, `free-worktrees`, `worktree-base` and `health-prep` (`:1132`). E1 case 6 passes: it asserts `"refuse $B: "*"GIT_DIR is set in the caller's environment..."` and main unmoved.

**Evidence:** `scripts/build-loop.sh:1132`, `:2105-2116`, `:2245-2266`, `:3070`, `:3138`, `test/scripts/build-loop-merge.bats:89-94`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 8: Residuals: global lfs config read by no gate call; enumeration window; relocated submodule; failing smudge

**Location:** `docs/working/research-2026-12-03-gate-pin-filter-drivers.md:47-51`
**Type:** Configuration / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers git_harden's exports and fgit's read-then-call order; does not re-run the cost figure in `:49` (0.03 s per 100k entries, from an earlier performance pass) or the relocated-submodule probe.

git_harden exports `GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1` and `GIT_ATTR_NOSYSTEM=1`, and HARDEN holds `core.attributesFile=/dev/null` (`scripts/lib/dev-cycle-read.sh:360,370`). merge_ident is the one call that restores the caller's global config, and it runs only `git -c user.useConfigOnly=true var "GIT_${w}_IDENT"` (`scripts/build-loop.sh:1952`), which reads no work tree. fgit reads names first (`:1066`) and calls git last (`:1086`). A submodule is queued only when `-e "$d/$p/.git"` (`:1077`).

**Evidence:** `scripts/lib/dev-cycle-read.sh:329-371`, `scripts/build-loop.sh:1058-1087`, `:1949-1956`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 9: "False refusal: ... a filtered file whose stat changed (or is racily clean ...) ... can read as modified ... the checkout, merge and free refusals now end with the way forward: the owner's own git status there refreshes the index. In wt_base ... the refusal still names .gitignore, and the note follows it."

**Location:** `docs/working/research-2026-12-03-gate-pin-filter-drivers.md:54`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the stat-changed and racily-clean cases under the pin, and the note's placement in all four refusals; the residue is that an owner status in the same second as the write does not cure a racily-clean entry.

P7, an lfs-shaped file (raw bytes `content`, blob `pointer`). Just after commit, the pinned status shows `[ M a.bin ]`. After one owner `git status` in the same second it still shows `[ M a.bin ]`. After an owner status 2 s later it shows `[]`. With timestamps changed, the pinned status shows `[ M a.bin ]`, and after one owner status `[]`. So "the owner's own git status refreshes the index" holds once the owner's status runs at least a second after the write, which is the usual case after reading a refusal. The note is appended in checkout_gate (`:1721 ...(git status)$FGIT_NOTE"`), edits (`:2032 ...:$bad$FGIT_NOTE"`), free_one (`:2345 why="$(head -n 1 "$GATE_TMP/err")$FGIT_NOTE"`) and wt_base (`:2305 ...as a .gitignore of * does${out:+$FGIT_NOTE}"`). E1 cases 1 and 5 assert it for --check and --merge. Precise version: "...refreshes the index (a status run a second or more after the file was written)".

**Evidence:** `$S/logs/probe7.txt`, `scripts/build-loop.sh:1721`, `:2032`, `:2305`, `:2345`, `test/scripts/build-loop-check.bats:999`, `test/scripts/build-loop-merge.bats:85`
**Legibility-target:** for-author

---

## Claim 10: "Other config families: none found that the gate's work-tree calls would run once hooks, fsmonitor and filters are pinned. diff.*.textconv/diff.external are kept off by --no-textconv --no-ext-diff in gate_repo's diffs; merge drivers do not run in a fast-forward; no transport ...; log.showSignature and commit.gpgSign pinned."

**Location:** `docs/working/research-2026-12-03-gate-pin-filter-drivers.md:55`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the gate's own diff/diff-tree calls and HARDEN's keys; does not establish a full audit of every git config key that can run a command.

`gate_git diff --numstat ... --no-ext-diff --no-textconv` (`:1497`), `gate_git diff -U0 ... --no-ext-diff --no-textconv` (`:1506`) and `gate_git diff-tree -p ... --no-ext-diff --no-textconv` (`:2568`) carry the flags. The other gate_git diffs are `--raw` or `--name-only` (`:1892`, `:2555`, `:2968`), which run no textconv. HARDEN includes `log.showSignature=false commit.gpgSign=false`, and git_harden exports `GIT_ALLOW_PROTOCOL=none` (`scripts/lib/dev-cycle-read.sh:360,370`).

**Evidence:** `scripts/build-loop.sh:1497`, `:1506`, `:1892`, `:2555-2568`, `:2968`, `scripts/lib/dev-cycle-read.sh:360-371`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 11: "Failure-pattern grep: FP-030, FP-051, FP-052, FP-055, FP-084, FP-113, FP-127, FP-162, FP-174, FP-178, FP-185, FP-188, FP-207" and FP-188/FP-113 as the bearing ones

**Location:** `docs/working/research-2026-12-03-gate-pin-filter-drivers.md:59-63`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the stated grep run on HEAD's `docs/failure-patterns.md`; does not judge whether the other eleven hits bear on the change.

The doc's own `grep -inE 'filter|lfs|git-status|gitattributes|repo-local|hooksPath|fsmonitor|build-loop.sh|overbroad-guard' docs/failure-patterns.md` returns exactly those thirteen IDs, plus the table row `| 8 | \`overbroad-gua...` (line 68), which carries no FP number. `FP-188 ... symptom:hardened-git-log-in-a-checkout-still-honours-repo-local-i18n-logOutputEncoding...` and `FP-113 ... symptom:every-existing-clone-fails-the-new-pre-run-gate cause:overbroad-guard` match the descriptions given (`docs/failure-patterns.md:255,330`).

**Evidence:** `docs/failure-patterns.md:68`, `:255`, `:330`. The grep ran inline at 2026-12-07T04:48Z (command above, cwd the worktree, exit 0); it was not captured to a file.
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 12: --check usage: refusal when "the filter drivers it pins off or the submodules it reads them from [are] unreadable"; "git status runs with no filter driver, so a filtered file it must hash again ... reads as modified unless its raw bytes match, and the line then says so"

**Location:** `scripts/build-loop.sh:406-414`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the self-merge checkout refusal's new outcomes; does not establish fgit's stray-variable refusal here (checkout_gate refuses those first, `:1714-1715`, and the header already lists them at `:402-404`).

E1 case 4 asserts `coref "the filter drivers configured in . could not be read (git config exit 3)"` and `coref "the submodules in . could not be listed"`. E1 case 1 asserts `coref "$STAT$FNOTE"` after `touch -d '2001-01-01' a.bin`. checkout_gate passes `${FGIT_WHY:-git status failed or warned in the checkout}` and appends `$FGIT_NOTE` only to the "differ" refusal (`:1720-1721`).

**Evidence:** `scripts/build-loop.sh:1711-1722`, `test/scripts/build-loop-check.bats:988-1043`, `$S/logs/bats-branch.txt`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 13: --merge into W usage: "...the archive rule (git status reads W with no filter driver: a filtered file it must hash again reads as such an edit unless its raw bytes match, and the line then says so), or git status fails or warns there, or the filter drivers it pins off or the submodules it reads them from are unreadable, or GIT_DIR, GIT_WORK_TREE, GIT_INDEX_FILE, GIT_OBJECT_DIRECTORY or GIT_COMMON_DIR is set"

**Location:** `scripts/build-loop.sh:611-620`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers which refusals land prints and which carry the note; the residue is the parenthetical's placement, not its truth.

Every listed outcome is reachable. E1 case 5 asserts `...has tracked edits the land can neither carry nor restore: shared.txt$FNOTE`, and E1 case 6 asserts the GIT_DIR refusal on `--approved`. A self-merge --merge refuses a stray variable earlier, through checkout_gate, which the header covers with "--check's own refusals ... print as they are". The text is imprecise in one place. The parenthetical directly follows the questions.md clause, but that refusal (`:2033 MERGE_WHY="$in has an edited questions file ...:$lose"`) never carries the note and is judged by `hash-object --no-filters`, not by status. The note rides only on the tracked-edits refusal (`:2032 ...:$bad$FGIT_NOTE"`). Precise version: move the parenthetical to follow "has any other tracked edit at a path the merge changes", or say "reads as a tracked edit (that refusal then says so)".

**Evidence:** `scripts/build-loop.sh:2019-2034`, `:2115-2117`, `test/scripts/build-loop-merge.bats:74-94`, `$S/logs/bats-branch.txt`
**Legibility-target:** for-author

---

## Claim 14: --free-worktrees kept line: "... DIR missing or a symbolic link, the filter drivers it pins off or the submodules it reads them from unreadable, or git refused (a change or an untracked file, say)"

**Location:** `scripts/build-loop.sh:713-719`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the reachable kept outcomes of free_one's remove; does not establish that the raw-read note appended to "git refused (...)" is documented in this header (it is not mentioned, an omission and not a false claim).

free_one prints `kept $b $p: $pre$why$post`, with `why="$FGIT_WHY"` and no "git refused (" prefix when fgit's read failed (`:2344-2348`). The stray-variable outcome is no longer listed. That matches reachability: `--free-worktrees` runs `caller_gate || exit 2` at startup (`:1132`), so fgit's stray check cannot fire there.

**Evidence:** `scripts/build-loop.sh:1132`, `:2314-2348`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 15: "A filter runs in three calls alone, the ones that write a checkout for the owner or a loop: land's checkout-index and merge --ff-only in W, and the worktree add of --start and --prompt."

**Location:** `scripts/build-loop.sh:989-991`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers every git call in build-loop.sh and its sourced libs, for filters defined in repository config (and, per Claim 5, a caller's clean/smudge pair). It does not cover a caller's own `GIT_CONFIG_PARAMETERS` naming a non-empty `filter.X.process`. P6 case G shows such a pair overrides fgit's empty process pin and runs. Caller pairs are trusted by design (callervar, `:1020`).

The enumeration covered every work-tree-touching git call (paraphrased — no quote available because the claim is about absence across ~120 call sites; the full `rg` listing was read). The pinned reads are status at `:1719`, `:2115` and `:2300`, and worktree remove at `:2342`. The unpinned writes are checkout-index at `:2140`, the ff merge at `:2150` and worktree add at `:2264`. Every other call touching the work tree runs no filter. `hash-object` always carries `--no-filters` (`:1587`, `:2030`, `:2045`, `:2056`, `:2137`). `diff-index` always carries `--cached`, which compares index to tree (`:2775`, `:3048`). `check-ignore` reads no content (`:2302`, `:2385`). `ls-files -z --stage`/`--others` read no content (`:1072`, `dev-cycle-read.sh:867,923`). `worktree lock/unlock/list`, `rev-parse`, `symbolic-ref`, `update-ref` and `merge-base` read no file content. gate_git runs in gate_repo, a config-less bare-style GIT_DIR (`:1419-1431`). questions.sh, run by recoverable on copies in GATE_TMP, calls only `git rev-parse` (`scripts/questions.sh:96,100`). There is no stash, reset, checkout, add, diff-files or `cat-file --filters` call.

**Evidence:** `scripts/build-loop.sh:1072`, `:1419-1460`, `:1719`, `:2030-2056`, `:2115`, `:2137-2150`, `:2264`, `:2300-2302`, `:2342`, `:2385`, `:2775`, `:3048`; `scripts/questions.sh:96-100`; `$S/logs/probe6g.txt`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 16: "A filter in global or system config, or chosen by core.attributesFile, no gate call reads (git_harden) ... The ff writes again (or deletes) every path the restore wrote, so a pin on the restore would not keep the filter off those paths."

**Location:** `scripts/build-loop.sh:995-999` (also research doc `:30`)
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers modified, mode-only and deleted restore paths; does not establish a filter-process failure between the two calls (a stated residual, research `:51`).

Restore paths are only paths in CHANGED, the `diff-tree MAIN_SHA tree` set (`:1892`, `:1919`): edits adds `RESTORE+=("${x:3}")` only under `elif [[ -n "${CHANGED[${x:3}]-}" ]]` (`:2024-2025`). P4: checkout-index of three edited paths smudges 3. The following `merge --ff-only` smudges 2, the content-changed path and the mode-only path (`a.t mode: 755`), and deletes the third (`c.t exists: n`). The global/system half is Claim 8.

**Evidence:** `scripts/build-loop.sh:1892-1919`, `:2019-2034`, `:2139-2151`, `$S/logs/probe4.txt`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 17: "checkout_gate, caller_gate and fgit refuse them."

**Location:** `scripts/build-loop.sh:1023-1024`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the three stray_vars callers; does not establish that every mode reaches one of them (Claim 7 lists those that do).

`x="$(stray_vars)"` in checkout_gate (`:1714`), `for v in $(stray_vars)` in caller_gate (`:1032`), and `k="$(stray_vars)"` in fgit (`:1063`). These are the only callers (`rg stray_vars`). P3 confirms fgit's refusal with GIT_INDEX_FILE set: `rc=125`, and the shim logged 0 git calls.

**Evidence:** `scripts/build-loop.sh:1025`, `:1030-1035`, `:1063`, `:1714`, `$S/logs/probe3.txt`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 18: "Pinned: clean, smudge and process empty, which git treats as no filter, and required false, so a git-lfs repository (filter.lfs.required=true) is read, not refused."

**Location:** `scripts/build-loop.sh:1041-1042`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** As Claim 5; additionally E1 cases 1, 7, 8, 9 run with `filter.lfs.required true` and pass; does not establish behaviour with a real git-lfs binary.

The loop emits `for v in clean= smudge= process= required=false` per seen name (`:1081-1083`). See Claim 5 for the P2 results.

**Evidence:** `scripts/build-loop.sh:1080-1084`, `$S/logs/probe2.txt`, `$S/logs/bats-branch.txt`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 19: "They ride git_harden's GIT_CONFIG_KEY_n pairs, after its own: a -c pair would split a driver name holding '='."

**Location:** `scripts/build-loop.sh:1050-1051`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the index order relative to HARDEN's pairs and the "=" split (Claim 3); does not establish order against the caller's `GIT_CONFIG_PARAMETERS`, which git applies after all env pairs (P6 case B; neutralised for clean/smudge by the empty process pin, not for a caller process pair, case G).

`local d="$1" c="${GIT_CONFIG_COUNT:-0}"` (`:1059`), after git_harden exported `GIT_CONFIG_COUNT="$c"` past HARDEN's pairs (`dev-cycle-read.sh:369-370`). Then `pin+=("GIT_CONFIG_KEY_$c=..." ...); c=$((c + 1))` and `env "${pin[@]}" "GIT_CONFIG_COUNT=$c" git "$@"` (`:1082`, `:1086`).

**Evidence:** `scripts/build-loop.sh:1059`, `:1080-1086`, `scripts/lib/dev-cycle-read.sh:362-371`, `$S/logs/probe6.txt`, `$S/logs/probe6g.txt`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 20: "A read that fails, or a stray_vars variable set (the reads would follow it, a submodule's status would not), sets FGIT_WHY and returns 125 without running git (H2)."

**Location:** `scripts/build-loop.sh:1051-1053`
**Type:** Error-handling
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers both refusal paths and whether the target call runs; the residue is the wording "without running git".

P3, stray variable: `rc=125 WHY=[GIT_INDEX_FILE is set ...]`, and the shim logged 0 git calls. P3, read failure (shim exits 128 on `ls-files`): `rc=125 WHY=[the submodules in r could not be listed]`. The shim log shows `-C r config -z --name-only --get-regexp ^filter\.` and `-C r ls-files -z --stage` ran, and the target status did not. So on a read failure fgit has already run git (its own reads). It does not run the requested call. Precise version: "...returns 125 without running the call (H2)". All three callers test `FGIT_WHY`, not 125 (`:1720`, `:2116`, `:2303`, `:2345`), so a target git that itself exits 125 is not misread.

**Evidence:** `scripts/build-loop.sh:1062-1075`, `$S/logs/probe3.txt`
**Legibility-target:** for-author

---

## Claim 21: "FGIT_NOTE, set when any driver was pinned, is the way forward for a status refusal ... It is a fragment starting '; ', for the end of a refusal." (with brief item 4: where it is appended)

**Location:** `scripts/build-loop.sh:1053-1056`, `:1085`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers when the note is set and the four sites that append it; "pinned" means any filter name configured in DIR or a populated submodule, whether or not an attribute selects it, so the note can follow a refusal unrelated to filters.

`[[ ${#pin[@]} -eq 0 ]] || FGIT_NOTE="; the gate reads tracked files ..."` (`:1085`). P3: a repository with no filter config gives `NOTE set=n`, and the depth-2 filter gives `NOTE set=y`. The note is appended in checkout_gate only to the non-empty-status refusal (`:1721`), in edits only to the tracked-edits refusal (`:2032`), in wt_base only when `out` is non-empty (`${out:+$FGIT_NOTE}`, `:2305`), and in free_one to git's first error line, never to FGIT_WHY (`:2345`). edits runs only after land's fgit (`:2115-2117`), so its FGIT_NOTE is never stale.

**Evidence:** `scripts/build-loop.sh:1085`, `:1721`, `:2032`, `:2117`, `:2305`, `:2345`, `$S/logs/probe3.txt`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 22: checkout_gate comment: "a change git status shows ..., read by fgit with no filter driver ... checkout conversions (autocrlf; filters, read raw) ... are allowed"

**Location:** `scripts/build-loop.sh:1704-1706`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the status call and an lfs-shaped checkout refreshed by the owner's git; "allowed" for a filter holds only once the index is fresh (Claim 9).

`fgit . status --porcelain=v1 -z --untracked-files=no --ignore-submodules=none` (`:1719`). E1 case 1 passes --check on a checkout whose raw content differs from main's blob, after `git update-index -q --refresh`.

**Evidence:** `scripts/build-loop.sh:1711-1722`, `test/scripts/build-loop-check.bats:988-1002`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 23: free_one: "remove's clean check is a git status in the worktree, run with these pairs" and "A failed fgit read ran no git: its reason prints on its own, not as git's."

**Location:** `scripts/build-loop.sh:2341`, `:2343`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the remove's child status under the pins (verified) and the second comment's "ran no git" (imprecise, as Claim 20); does not establish a remove refused for a reason other than dirtiness.

First half verified. E1 case 8 passes on the branch: `fr; said "freed feat/x $W"`, then `! ls "$BATS_TEST_TMPDIR"/*-ran`. It fails at main with `clean-ran` listed (E2 lines 82-86), so the child status inherits the env pairs. Second half: on a failed read fgit has run `git config` and `git ls-files` (P3), so "ran no git" means "did not run the remove". The output half holds: `if [[ -n "$FGIT_WHY" ]]; then why="$FGIT_WHY"; pre=""; post=""` (`:2345`). Precise version: "A failed fgit read ran no remove".

**Evidence:** `scripts/build-loop.sh:2339-2348`, `test/scripts/build-loop-free.bats:55-63`, `$S/logs/bats-branch.txt`, `$S/logs/bats-main-d76eb925.txt`, `$S/logs/probe3.txt`
**Legibility-target:** for-author

---

## Claim 24: Bats case names against their assertions (ten cases), and the lfs_filter comment

**Location:** `test/scripts/build-loop-check.bats:969-1043`, `test/scripts/build-loop-merge.bats:74-107`, `test/scripts/build-loop-free.bats:55-63`, `test/scripts/build-loop-dispatch.bats:46-62`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each name's stated behaviour against its assertions; the one imprecision is inherited naming.

Nine names match their assertions. Examples: case 2 sets filters named `plant`, `a=b.c` (in an include) and `sub` (a submodule's, chosen by its `.gitattributes`), selected through `info/attributes`, and asserts the owner's status marks all three and `cook` marks none. Case 6 asserts the GIT_DIR refusal and `main` unmoved. Case 9 asserts no `clean-ran`, `smudge-ran`, and `$W/a.bin` = content. The lfs_filter comment ("its process key left out, which fgit pins all the same") is true: fgit pins `process=` for every seen name (`build-loop.sh:1081`). Case 1's name, "an honest setup passes every gated mode", overstates. `honest()` runs only `--state` and `--check` (`test/scripts/build-loop-check.bats:982-986`), so "whose filter the gate does not run" is asserted for those two modes. That prefix predates the branch: the sibling `"...every gated mode: merge.conflictStyle and a diff setting"` case shares it.

**Evidence:** `test/scripts/build-loop-check.bats:969-1043`, `:982-986`, `$S/logs/bats-branch.txt`
**Legibility-target:** for-author

---

## Claim 25: Commit 80cadb08's body: "The gate's git status calls (checkout_gate, land's W check, wt_base) and worktree remove's clean check ran any filter driver ...; fgit runs those calls with clean/smudge/process empty and required=false ... (includes and submodules counted), as GIT_CONFIG_KEY_n pairs after HARDEN's. The three writes (restore, fast-forward, worktree add) stay unpinned so the owner's and loops' checkouts get the content their own git would (git-lfs)."

**Location:** commit 80cadb08 (body)
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** static
**Scope:** The verdict rests on the last sentence's conclusion alone; the call list, values and pair placement are Verified (Claims 2, 5, 19).

Plain `git lfs install` writes `filter.lfs.*` to global config, and git_harden drops global config (`GIT_CONFIG_GLOBAL=/dev/null`, `dev-cycle-read.sh:370`). So for the default git-lfs setup, the gate's unpinned fast-forward and worktree add write pointer files where the owner's own git writes content. The claim holds only for `git lfs install --local` with repository attributes. This is open rubric item A7. 270999db's body corrects it ("only for a filter in the repository's own config"), and the code comment (`build-loop.sh:992-997`) and the research doc (`:47`) are scoped. This replicate re-verdicts it Incorrect, the same as pass 3 r3.

**Evidence:** `git log -1 80cadb08`, `git log -1 270999db`, `scripts/lib/dev-cycle-read.sh:370`, `scripts/build-loop.sh:992-997`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 26: Commit bb7bf9da's body: "--merge, --land-cycle, --start and --prompt did not refuse it", plus the listed fixes

**Location:** commit bb7bf9da (body)
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the body's claims about behaviour before the commit and the fixes it lists; does not re-verdict its changes to the review artifacts.

A self-merge --merge already refused a stray variable before bb7bf9da, through checkout_gate (`:1714-1715`, which predates the branch). So "--merge ... did not refuse it" holds only for `--merge --approved`. dad5f52e's body says so: "bb7bf9da's body overstated it: self-merge --merge already refused these". The listed fixes are present at HEAD: fgit's stray check (`:1063`), free_one's own-line FGIT_WHY (`:2345`), the usage-header lines (Claims 12-14) and the wt_base whole-index residual (research `:49`).

**Evidence:** `git log -1 bb7bf9da`, `git log -1 dad5f52e`, `scripts/build-loop.sh:1063`, `:1714-1715`, `:2345`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 27: Commits 270999db and dad5f52e bodies (GIT_CONFIG fix with a bats case; grep -z; "fgit's stray-variable refusal reuses its siblings' wording"; wt_base from a file "with a --start GIT_DIR bats case"; header names the stray refusal under --merge into W, not --free-worktrees; "hangs the raw-read note on the tracked-edits refusal that carries it"; "covered by the full suites (280 ok)")

**Location:** commits 270999db, dad5f52e (bodies)
**Type:** Behavioral / Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers each listed change at HEAD; the residue is the "hangs the raw-read note" wording (Claim 13). The "280 ok" full-suite count was not re-run (it is a historical run at dad5f52e).

Present at HEAD: `env -u GIT_CONFIG` (`:1066`) with E1 case 3; `LC_ALL=C grep -z '^160000 '` (`:1073`); fgit's text `is set in the caller's environment, so git can read another repository, work tree, index or object store` (`:1063`), which uses caller_gate's clause `set in the caller's environment, so git can read another repository, work tree, index or object store` (`:1033`); the wt_base file redirect (`:2300`) with dispatch case 10; the stray refusal listed at `:618-620` and absent from `:713-719`. The note sits after the questions.md clause, whose refusal does not carry it (Claim 13), so "on the tracked-edits refusal" is only approximately where it hangs.

**Evidence:** `git log -1 270999db`, `git log -1 dad5f52e`, `scripts/build-loop.sh:611-620`, `:713-719`, `:1033`, `:1063-1073`, `:2300`
**Legibility-target:** for-author

---

## Claims Requiring Attention

### Incorrect
- **Claim 25** (commit 80cadb08 body): "content their own git would (git-lfs)" is false for plain (global) `git lfs install`. This is open item A7, corrected in 270999db's body; it cannot be fixed without rewriting history.

### Stale
- None.

### Mostly Accurate
- **Claim 9** (`docs/working/research-2026-12-03-gate-pin-filter-drivers.md:54`): an owner status in the same second as the write leaves a racily-clean entry raw-modified (P7). The cure is a status at least a second later.
- **Claim 13** (`scripts/build-loop.sh:614-616`): the raw-read parenthetical follows the questions.md clause, whose refusal never carries the note. Attach it to the tracked-edit clause.
- **Claim 20** (`scripts/build-loop.sh:1052-1053`): "without running git" should read "without running the call". fgit's own config/ls-files reads have run.
- **Claim 23** (`scripts/build-loop.sh:2343`): "ran no git" should read "ran no remove", for the same reason.
- **Claim 24** (`test/scripts/build-loop-check.bats:988`): "passes every gated mode" covers only `--state` and `--check`. The prefix is inherited.
- **Claims 26, 27** (commit bodies of bb7bf9da, dad5f52e): bb7bf9da's over-broad "did not refuse" is already corrected by dad5f52e. dad5f52e's "hangs the note on the tracked-edits refusal" is approximate (Claim 13).

### Unverifiable
- None. The research doc's cost figure (`:49`) and dad5f52e's "280 ok" were not re-run and are excluded from verdicts (see the Scope lines of Claims 8 and 27).

---

## Goal-Alignment Note

**Success criterion (verbatim):** "a code-fact-check report saved at the path below with first line `Commit: ce44ea99`, every claim tagged with a Legibility-target and a Scope: line, ending with a Goal-Alignment Note; your final message carries the summary (Incorrect/Stale/Mostly Accurate claims with file:line and evidence, plus escalations). Do not commit."

**Answered:** All ten brief items were checked.
- Item 1 (the "three calls alone" claim): Verified by a full enumeration of build-loop.sh's git calls and those of its sourced libs. No other call runs a filter.
- Item 2: Verified. P4 shows the fast-forward rewrites modified and mode-only restored paths and deletes removed ones.
- Item 3 (fgit's header): Verified by executed probes, with one wording item (Claim 20).
- Item 4 (FGIT_NOTE): Verified at all four sites.
- Item 5 (wt_base): Verified, executed.
- Item 6 (free_one): first half Verified, second half has a wording item.
- Item 7 (stray_vars comment): Verified.
- Item 8 (usage header): every new refusal line is reachable as stated. --free-worktrees correctly omits the stray-variable outcome, because caller_gate refuses first. --merge's raw-read parenthetical is placed loosely.
- Item 9 (research doc): the counts reproduce exactly (9 of 10 fail at main, 10 of 10 pass on the branch and pre-merge). The residuals and FP grep check out. The one imprecision is in the racily-clean cure.
- Item 10 (commit bodies): A7 is re-verdicted Incorrect, consistent with the rubric. The rest are Mostly accurate or better.

**Out of scope:** design choice (pin reads, leave writes); hostile-author filters (S1). A caller's own `GIT_CONFIG_PARAMETERS` naming a non-empty `filter.X.process` overrides fgit's pins (P6 case G). Caller pairs are trusted by design (callervar). Note that a caller's clean or smudge pair does NOT override the pins, because the empty process pin disables them (P5 end to end, P6 case D). This refines pass 3 r2's broader "a caller -c filter.* overrides fgit's pins".

**Escalate:** none blocking. No Incorrect or Stale verdict falls on code or on a file the branch can still edit. The six Mostly-accurate items are one-phrase wording fixes in comments, the usage header, a test name (inherited) or immutable commit bodies.

**Questions/Decisions:** none.
