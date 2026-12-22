**Commit:** 486b3096

# Code Fact-Check Report

**Repository:** claude-workflows (branch feat/git-exec-state-accept-rule)
**Scope:** `git diff refs/heads/main...HEAD -- . ':!docs/reviews'` at 486b3096; commits 66fbc237, 486b3096
**Checked:** 2026-12-14
**Total claims checked:** 19
**Summary:** 10 verified, 6 mostly accurate, 0 stale, 3 incorrect, 0 unverifiable (including 4 submitted claims)
**Replication:** k=3

Merged most-severe-wins from `docs/reviews/code-fact-check-report-2026-12-14-git-exec-state-accept-rule-final3-r1.md`, `-r2.md` and `-r3.md` (all `Commit: 486b3096`; 24, 27 and 34 claims). Clusters of Verified claims are grouped; their per-replicate detail is in the replicate reports.

## Claim 1: "Newest filing ... a pre-filled answer in a re-filing adds nothing, which declines (rule 2 asks for an added line)."

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:191`
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the consequence for a pre-filled answer in an entry re-filed by a two-commit move. Does not establish how often a two-commit move happens (the archive step is one commit).
**Legibility-target:** for-author
**Replicate verdicts:** r1=Incorrect · r2=— · r3=— · single-replicate detection
**Replicate annotations:** r1: "the baseline mode does not compare check_answer's reading (drop, done) with the rule"

E4 (r1, fc1/probe2.sh): file Q-001 OPEN; add `Q-001: [2]`, mark ANSWERED (declined); remove from questions.md in one commit, add to questions-archive.md in the next; append `Q-001: seen`. `--check-answer Q-001` prints `drop Q-001`; `--git-exec-baseline Q-001` prints `baseline written:`. GES_ADDED_AWK subtracts the filed copy (`scripts/lib/git-exec-state.sh:153-154`) and the case arm `"keep $1"|"done $1"|"drop $1"|"unrecognized $1") ;;` (`:219`) admits drop and done.

**Evidence:** `docs/working/research-2026-12-07-git-exec-state-c2.md:191`; replicate reports and their scratch probes

---

## Claim 2: "any other file answer (`Q-NNN: 1`, `keep, fine`, or a `seen`, which reads `unrecognized`) would decline, so it stays open"

**Location:** `skills/dev-cycle/SKILL.md:447`
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers what GES_FILE_AWK does with the listed file answers and case/blank variants. Does not establish any wrong baseline (none: the error keeps entries open).
**Legibility-target:** for-author
**Replicate verdicts:** r1=Incorrect · r2=Incorrect · r3=Incorrect
**Replicate annotations:** r2: "`Q-001: Keep`, `Q-001:keep`, `Q-001:   [1]   ` read keep to check_answer and pass GES_FILE_AWK" · r1+r3: "a file `seen` stays open only because step 7 never closes an unrecognized answer"

`Q-NNN: 1` and `keep, fine` do decline; a file `seen` and case or blank variants of `[1]`/`keep` pass reads_ok (`scripts/lib/git-exec-state.sh:116-118`), so they would not decline. The bats suite itself writes a baseline with a file `Q-001: seen` (`test/scripts/git-exec-state.bats:183-185`). Fails safe.

**Evidence:** `skills/dev-cycle/SKILL.md:447`; replicate reports and their scratch probes

---

## Claim 3: "--git-exec-baseline write section 7c's baseline ... once Q-NNN is ANSWERED seen, [1] or keep on the default branch with the current hash."

**Location:** `scripts/dev-cycle.sh:91-92`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the condition summary. Does not establish the omitted conditions are harmful beyond Claim 1.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Mostly accurate · r2=— · r3=Mostly accurate
**Replicate annotations:** r1: "E4 wrote a baseline on a drop reading" · r3: "leaves out that every added line and every answers-file line naming the ID must read ok"

The rule is over lines added since filing and answers-file lines, not check_answer's reading.

**Evidence:** `scripts/dev-cycle.sh:91-92`; replicate reports and their scratch probes

---

## Claim 4: "its L record leaves that one field out, so marking the entry answered adds no line and any other edit to the header does."

**Location:** `scripts/lib/git-exec-state.sh:127-128; scripts/lib/git-exec-state.sh:148; docs/working/research-2026-12-07-git-exec-state-c2.md:176`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers header edits: moved Status field, blank changes, a second Status field, text in the Status value. Does not establish any objection text passing (none found).
**Legibility-target:** for-author
**Replicate verdicts:** r1=Verified · r2=Mostly accurate · r3=Mostly accurate
**Replicate annotations:** r2: "moving the Status field to another spot in the header adds no line (probe-k reorder: added-rule=ok); only the last Status field is left out" · r3: "an edit to the Status value refuses rather than adding a line"

Exceptions all carry no objection text; a new field such as `· no, revert` is an added line.

**Evidence:** `scripts/lib/git-exec-state.sh:127-128`; replicate reports and their scratch probes

---

## Claim 5: "The skill's 7c line has the cycle close a file answer only when its line reads exactly `Q-NNN: [1]` or `Q-NNN: keep` (what this rule accepts)"

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:209`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the skill close test against reads_ok. Does not establish a wrong baseline (fails safe).
**Legibility-target:** for-author
**Replicate verdicts:** r1=Mostly accurate · r2=Mostly accurate · r3=Verified
**Replicate annotations:** r1: "a closed `Q-NNN: [1]` file line followed by a continuation line (`thanks`) still declines" · r2: "the rule accepts more than the exact forms (any case, any blanks)"

The skill's close set is a strict subset of what the rule accepts; a continuation line makes a closed entry decline.

**Evidence:** `docs/working/research-2026-12-07-git-exec-state-c2.md:209`; replicate reports and their scratch probes

---

## Claim 6: "Text beside the Status field declines."

**Location:** `commit 66fbc237 message (R2 bullet)`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers text in another ` · ` field (declines) and text inside the Status value (refuses).
**Legibility-target:** for-author
**Replicate verdicts:** r1=Mostly accurate · r2=Verified · r3=Verified
**Replicate annotations:** r1+r2: "text inside the Status value refuses instead of declining; no baseline either way"

Commit message; cannot be edited (history).

**Evidence:** `test/scripts/git-exec-state.bats:150`; replicate reports and their scratch probes

---

## Claim 7: "Status line: normalised on both sides, so an entry filed already ANSWERED reports "no line added" rather than naming the Needs line."

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:198`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the mechanism description; the outcome holds.
**Legibility-target:** for-author
**Replicate verdicts:** r1=— · r2=Verified · r3=Mostly accurate
**Replicate annotations:** r3: "describes iteration 3's ANSWERED-to-OPEN rewrite; now only the header's last Status field is left out"

Outcome correct, mechanism wording stale.

**Evidence:** `docs/working/research-2026-12-07-git-exec-state-c2.md:198`; replicate reports and their scratch probes

---

## Claim 8: "GES_ENTRY_AWK's S record is the header's last ` · ` Status field trimmed, as ANSWER_AWK reads it; `quoted` is ANSWER_AWK's rule plus ID's bare heading in a fence."

**Location:** `scripts/lib/git-exec-state.sh:122-131`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers 21 (r1), 33 (r2) and 24 (r3) executed entry shapes (CRLF, blanks, two Status fields, fenced, later and indented Needs lines, entry ends, dup).
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** none

S agrees with ANSWER_AWK's answered/open on every shape; the only difference is the documented extra quoted refusal.

**Evidence:** `scripts/lib/git-exec-state.sh:122-131`; replicate reports and their scratch probes

---

## Claim 9: "write the baseline only when entry ID is ANSWERED on main's commit (no path writes without a header ANSWERED)"

**Location:** `scripts/lib/git-exec-state.sh:207,232-234`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the header Status condition. Does not establish that check_answer's option reading is honoured (Claim 1).
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r1: "the only write follows grep -qx S<TAB>ANSWERED"

R2 fixed: old lib writes on the R2 test, HEAD refuses.

**Evidence:** `scripts/lib/git-exec-state.sh:207,232-234`; replicate reports and their scratch probes

---

## Claim 10: "ges_names ... hyphen optional or blanks around it, so it declines more."

**Location:** `scripts/lib/git-exec-state.sh:112-114`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the regex widening; a match only sets pend.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** none

Only adds declines.

**Evidence:** `scripts/lib/git-exec-state.sh:112-114`; replicate reports and their scratch probes

---

## Claim 11: "check_answer's conflict rows 17 to 19 go on to that reading; 18 and 19 arise only for an ANSWERED entry; bats holds rows 17 and 19."

**Location:** `scripts/lib/git-exec-state.sh:210-211; scripts/lib/dev-cycle-read.sh:1371-1372`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers check_answer's row table and code against the case arms.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** none

Matches.

**Evidence:** `scripts/lib/git-exec-state.sh:210-211`; replicate reports and their scratch probes

---

## Claim 12: "GES_ENTRY_AWK copies the heading rule, entry end, the quoted refusal and the header line's Status field (ges_baseline reads only that one)"

**Location:** `scripts/lib/dev-cycle-read.sh:1163-1165`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the copy list.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** none

Matches.

**Evidence:** `scripts/lib/dev-cycle-read.sh:1163-1165`; replicate reports and their scratch probes

---

## Claim 13: "Commit 66fbc237: R2 test fails on the old lib (baseline written); A18 tested; Size: 752 code lines against main; GES_ADDED_AWK drops its rewrite."

**Location:** `commit 66fbc237 message`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each claim by execution (old lib with the two A18 lines removed; step 1a's count).
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r1+r2: "the unmodified test fails earlier at A18 on the old lib"

All hold.

**Evidence:** `test/scripts/git-exec-state.bats:196`; replicate reports and their scratch probes

---

## Claim 14: "Research section 8 rules 1 and 3, reads-ok line, CRLF line, LABEL_AWK reverted, ID residuals (leading zero, hyphenless read)."

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:175-206`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the listed lines.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** none

Hold.

**Evidence:** `docs/working/research-2026-12-07-git-exec-state-c2.md:175-206`; replicate reports and their scratch probes

---

## Claim 15: "Tag mode comment, install.sh source path, read-only header, eleven-check release paste and GATE_CODE copies, step 9 rider."

**Location:** `devcontainer-config/cc-exit-scan.sh:180-182; devcontainer-config/install.sh:510; scripts/dev-cycle.sh:109; skills/dev-cycle/SKILL.md:298-330,918,1268-1269`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the listed comments.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** none

Hold.

**Evidence:** `devcontainer-config/cc-exit-scan.sh:180-182`; replicate reports and their scratch probes

---

## Submitted Claims

## Claim 16: "The one place an ID is put into awk program text (scripts/lib/git-exec-state.sh:202, ges_files' BEGIN { id = "%s" }) is reached only after scripts/dev-cycle.sh:146 checks the argument against ^Q-[0-9]+$."

**Submitted by:** security-reviewer
**Location:** `scripts/lib/git-exec-state.sh:202`; `scripts/dev-cycle.sh:145-146`
**Type:** Architectural / Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every path from the command line to the `printf 'BEGIN { id = "%s" }'` at :202: the only caller chain is dev-cycle.sh's arg check, then `ges_run ges_baseline`, then `ges_files`. The claim's "one place" also holds, because the lib's other awk calls take the ID through `-v id=`. Does not establish safety for any future caller of `ges_files` that skips the arg check, or for a GES_ID set some other way in a sourcing script (no such caller exists at 486b3096).

The injection site:

```bash
# scripts/lib/git-exec-state.sh:202
    main_file "$p" "$(printf 'BEGIN { id = "%s" }' "$1")$GES_OK_AWK$GES_FILE_AWK" || { echo "$FILE_WHY"; return 2; }
```

(excerpt ends :202; the enclosing `ges_files()` runs :196-206, all read.) The ID's other awk uses pass it as data: `awk -v id="$GES_ID"` (`git-exec-state.sh:174`) and `awk -F'\t' -v id="$1"` (`:237`).

The gate:

```bash
# scripts/dev-cycle.sh:145-146
    --git-exec-baseline) CHECK="$1"; CHECK_ARGS=("${2:-}")
      [[ $# -eq 2 && "${2:-}" =~ ^Q-[0-9]+$ ]] || { echo "$1 needs one Q-NNN" >&2; exit 1; }; break ;;
```

The only route to `ges_files` is `ges_run ges_baseline "${CHECK_ARGS[0]}"` (`scripts/dev-cycle.sh:238`), then `l="$(ges_files "$1")"` (`git-exec-state.sh:241`). A grep of the repo's `.sh`/`.bats` files finds no other caller (paraphrased — no quote available because the claim is about the absence of other call sites, shown by grep). There is also a second, independent gate before :241. `ges_baseline` runs `check_answer "$1"` first (`git-exec-state.sh:217`). That function prints `skip ...: not a question ID` unless `[[ "$a" =~ ^Q-[0123456789]+$ ]]` (`scripts/lib/dev-cycle-read.sh:1422`), and that output lands in the `*) ... ges_refuse ...; return` arm (`git-exec-state.sh:223`).

Executed check: `bash scripts/dev-cycle.sh --git-exec-baseline <arg>` was run in the worktree for seven hostile or malformed arguments under three locales (C, C.UTF-8, and en_US.UTF-8, which the container lacks), plus two arguments at once. The arguments were an awk-breakout string `Q-1"}{system("touch …/pwn")}{"`, `Q-1` with a trailing newline, `Q-` followed by an Arabic-Indic digit, `Q-1 `, `q-1`, the empty string and `Q-`. Every run printed `--git-exec-baseline needs one Q-NNN` and exited 1, and the marker file was never created. Bash's `=~` anchors `$` at the end of the string (no REG_NEWLINE), so a trailing newline fails the match.

**Evidence:** `scripts/dev-cycle.sh:145-146`, `scripts/dev-cycle.sh:238`, `scripts/lib/git-exec-state.sh:174`, `scripts/lib/git-exec-state.sh:196-206`, `scripts/lib/git-exec-state.sh:217-223`, `scripts/lib/git-exec-state.sh:237`, `scripts/lib/git-exec-state.sh:241`, `scripts/lib/dev-cycle-read.sh:1422`; command `cd /workspace/.worktrees/wt-2026-12-09-git-exec-state-accept-rule && LC_ALL=<loc> timeout 30 bash scripts/dev-cycle.sh --git-exec-baseline <arg>` (per argument and locale), probe exit 0, run at 2026-12-15T00:13:42Z UTC; output `/tmp/claude-1000/s/793368012320/scratchpad/2026-12-09-git-exec-state-accept-rule/sub/logs/claim16.txt`
**Legibility-target:** The comment above `ges_files` (`git-exec-state.sh:194-195`) could say that its ID is spliced into awk text and must already match `^Q-[0-9]+$`. The guard lives 100 lines away in another file.

---

## Claim 17a: "every git call in the scan is `git config --file ... --no-includes`, run from /"

**Submitted by:** security-reviewer
**Location:** `devcontainer-config/cc-exit-scan.sh:379`, `:513`, `:639`, `:719`; `scripts/lib/git-exec-state.sh:59-69`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every git invocation that `ges_snapshot` triggers, through `git_exec_snapshot` and its helpers (four call sites in cc-exit-scan.sh plus `ges_base`). Every scan call does run from `/` with `--no-pager … --no-includes`. The `--file` part fails for one call site, and the snapshot function adds one git call outside the scan. Does not establish what other env the operator's shell hands down (for example a caller-set `GIT_DIR`, which dev-cycle.sh does not clear).

Three of the four scan call sites name a file:

```bash
# devcontainer-config/cc-exit-scan.sh:513 (same form at :719; :379 is the same with --get core.worktree)
  if ! (cd / && git --no-pager config --file "$f" --no-includes --null --list) > "$out" 2> "$out.err"; then
```

The fourth, `_snap_host_config`, adds `--file` only when it is given a file. Its first call is made without one (`_snap_host_config "$_snap_gd" "$_snap_ws/.git" "$_snap_ws" &&`, `cc-exit-scan.sh:1039`), so that call reads git's default scopes:

```bash
# devcontainer-config/cc-exit-scan.sh:637-639
  [ -z "$file" ] || src=(--file "$file")
  out="$_snap_tmp/host.$depth.${#_snap_seen[@]}.$RANDOM"
  if ! (cd / && git --no-pager config "${src[@]}" --no-includes --show-origin --null --list) > "$out" 2> "$out.err"; then
```

(excerpt ends :639; the enclosing `_snap_host_config()` runs to :677, read.) Under dev-cycle.sh's `git_harden`, those default scopes are `GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1` plus the `GIT_CONFIG_COUNT` pairs (`scripts/lib/dev-cycle-read.sh:370`). That call therefore reads the harden pairs and nothing the checkout wrote. Outside the scan, `ges_snapshot` first calls `ges_base`, which is `git rev-parse --path-format=absolute --git-common-dir` (`git-exec-state.sh:69`) run in the checkout, not from `/`, under the same hardening (`core.hooksPath=/dev/null core.fsmonitor=false …`, `dev-cycle-read.sh:360`).

Executed check: a PATH shim logged the argv and cwd of every git call during `ges_load && ges_snapshot` on a hostile fixture repo, with and without `git_harden`. Both runs logged the same calls. One was `cwd=<repo> argv=rev-parse --path-format=absolute --git-common-dir`. One was `cwd=/ argv=--no-pager config --no-includes --show-origin --null --list` (no `--file`). All the others were `cwd=/ argv=--no-pager config --file <f> --no-includes [--show-origin] --null --list`.

Precise version: "every git call in the scan runs `git --no-pager config … --no-includes` from `/` (with `--file` except the first default-scope read, which hardening points at /dev/null); the snapshot's one other git call is ges_base's hardened `rev-parse` in the checkout."

**Evidence:** `devcontainer-config/cc-exit-scan.sh:379`, `:513`, `:633-677`, `:719`, `:1039`, `:1056`; `scripts/lib/git-exec-state.sh:59-69`; `scripts/lib/dev-cycle-read.sh:360-370`; command `timeout 120 bash probe.sh <worktree> <fixture repo> harden|plain` (cwd `/tmp/claude-1000/s/793368012320/scratchpad/2026-12-09-git-exec-state-accept-rule/sub/c2/repo`, PATH shim `…/sub/c2/bin/git`), probe exit 0 in both modes, run at 2026-12-15T00:14:00Z UTC; output `/tmp/claude-1000/s/793368012320/scratchpad/2026-12-09-git-exec-state-accept-rule/sub/logs/claim17.txt`
**Legibility-target:** The scan's header ("Config is read with `git config --file <f> --no-includes` from cwd /", `cc-exit-scan.sh:111-112`) carries the same imprecision. It could add that the global/system read omits `--file`.

---

## Claim 17b: "The section 7c snapshot reads agent-writable git config, hooks and attributes as data only … so nothing the checkout configures runs."

**Submitted by:** security-reviewer
**Location:** `devcontainer-config/cc-exit-scan.sh` (git_exec_snapshot :999-1094 and its helpers); `scripts/lib/git-exec-state.sh:59-68`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the snapshot's reads of the checkout's `.git/config`, a config include inside the checkout, hooks, `.gitattributes`, and the container's global and XDG config and attributes. With and without `git_harden`, no configured program ran. Does not establish anything about the scan script's own provenance (`ges_load` sources `devcontainer-config/cc-exit-scan.sh` from beside the running `scripts/`, which is checkout code when dev-cycle.sh runs from the checkout), nor about the git config builtin's parsing of hostile bytes.

Hooks and attributes are touched only by file reads: `find -P … -print0` (`cc-exit-scan.sh:323`), with no `-exec`, and hashing. A grep of cc-exit-scan.sh finds no `eval` and no `-exec`, and its only `source` is its sibling `cc-gitdir.sh` (`:12`) (paraphrased — no quote available because the claim covers the absence of code, shown by grep). Config goes only through `git config --list`/`--get` with `--no-includes` (Claim 17a's quotes). That builtin does not run hooks, fsmonitor, filters, pagers (`--no-pager`) or credential helpers.

Executed check: the fixture repo's `.git/config` set `core.fsmonitor`, `core.pager`, `core.sshCommand`, `alias.config`, `filter.x.clean/smudge`, `diff.y.textconv`, `credential.helper` and `include.path` to an in-checkout file that sets `core.fsmonitor`, each as `touch <marker>`. The repo also had executable hooks (pre-commit, post-checkout, reference-transaction, fsmonitor-watchman, pre-push) that touch markers, a `* filter=x diff=y` `.gitattributes`, and a HOME `.gitconfig`, XDG config and include doing the same. After `ges_load && ges_snapshot` (rc=0, 41 records) in both harden and plain modes, the marker directory was empty.

**Evidence:** `devcontainer-config/cc-exit-scan.sh:12`, `:321-327`, `:999-1094`; `scripts/lib/git-exec-state.sh:13-20`, `:59-68`; same command, cwd, exit and timestamp as Claim 17a; output `/tmp/claude-1000/s/793368012320/scratchpad/2026-12-09-git-exec-state-accept-rule/sub/logs/claim17.txt` (the `-- markers:` sections are empty)
**Legibility-target:** none; `cc-exit-scan.sh:109-112` ("THE SCAN RUNS NOTHING FROM THE REPO") already states this, apart from 17a's `--file` detail.

---

## Claim 18: "The widened ges_names pattern stays linear per line (each match advances the scan past it)."

**Submitted by:** performance-reviewer
**Location:** `scripts/lib/git-exec-state.sh:121-122`
**Type:** Performance
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the cost of `ges_names` on one line, as `GES_FILE_AWK` calls it on every line of every answers file (`:165`), under the container's awk (mawk). The parenthetical "each match advances the scan past it" holds, but the conclusion "linear per line" fails: the cost is quadratic in the number of `Q…digits` tokens on the line. Does not establish a practical impact: the path is the owner-run, one-shot `--git-exec-baseline`, and answers-file lines are owner-written and normally short. It also does not establish behaviour under gawk.

```awk
# scripts/lib/git-exec-state.sh:121-122
function ges_names(l,   s, t) { s = ges_ids(l); while (match(s, /Q[- \t]*[0123456789]+/)) { t = substr(s, RSTART, RLENGTH); gsub(/[- \t]/, "", t)
    if ("Q-" substr(t, 2) == id) return 1; s = substr(s, RSTART + RLENGTH) } return 0 }
```

(the whole function.) Each iteration rebinds `s` to `substr(s, RSTART + RLENGTH)`, so the scan does move forward. The cause of the quadratic cost is an inference (paraphrased — no quote available because it is drawn from the timings below, not from mawk's source). The likely cause is that each iteration copies the rest of the line, and k tokens on an n-byte line cost O(n·k).

Executed timing, one line of a pattern repeated n times, `id=Q-999999` (never matched, so no early return):

| pattern | n=10k | n=20k | n=40k | n=80k (240 KB) |
|---|---|---|---|---|
| `Q-1` | 0.066 s | 0.265 s | 1.018 s | 4.099 s |
| `Q1 ` | 0.005 s | 0.014 s | 0.047 s | 0.166 s |
| `Q 1` | 0.005 s | 0.015 s | 0.049 s | 0.173 s |
| `xx ` (no token) | 0.002 s | 0.002 s | 0.002 s | 0.002 s |

Doubling n roughly quadruples the time whenever tokens are present, and the time is flat when there are none.

Precise version: "each match advances the scan past it, so the loop ends after at most one iteration per token; the cost is O(n·k) per line (k tokens), quadratic for a line made of tokens, and negligible for real answers lines."

**Evidence:** `scripts/lib/git-exec-state.sh:120-122`, `:162-167`; command `timeout 900 bash perf.sh /workspace/.worktrees/wt-2026-12-09-git-exec-state-accept-rule <scratch>` (cwd `/tmp/claude-1000/s/793368012320/scratchpad/2026-12-09-git-exec-state-accept-rule/sub`, awk `/usr/bin/mawk`, `LC_ALL=C`), exit 0, run at 2026-12-15T00:14:23Z UTC; output `/tmp/claude-1000/s/793368012320/scratchpad/2026-12-09-git-exec-state-accept-rule/sub/logs/claim18.txt`
**Legibility-target:** The performance review's "linear" wording should change to "O(n·k) per line, quadratic in tokens per line; cold owner-run path". No code comment states linearity, so no code text needs to change.

---

---

## Claims Requiring Attention

### Incorrect

- Claim 1 (behavioural: a baseline written while check_answer reads drop, two-commit re-filing)
- Claim 2 (skill close sentence, fails safe)
- Claim 18 (submitted: performance-reviewer's "linear per line" endorsement)

### Mostly Accurate

- Claims 3 to 7, Claim 17a (submitted)

## Escalations

- `scripts/lib/git-exec-state.sh:219` and `:153-154` (r1; addressee orchestrator/security-reviewer): refuse or decline when check_answer reads drop or done, or compare against the oldest filing. Routed to security-reviewer and api-consistency-reviewer in Stage 2.

## Verdict stability

Clusters: 15. All reporting replicates agreed on 9; disagreed on 5: Claim 1 (r1 only), Claim 4 (r1=Verified, r2/r3=Mostly accurate), Claim 5 (r3=Verified), Claim 6 (r1 Mostly accurate, r2/r3 Verified), Claim 7 (r2 Verified, r3 Mostly accurate); Claim 3 seen by two (agree). Agreement rate on multi-replicate clusters: 9/14 (64%).
