# Security Review — feat/git-exec-state-c2 (dispatch 4, final confirming pass)

**Scope:** full branch diff e9e38cce...0b5479ec (docs/reviews/ left out), with enclosing files read in the worktree
**Date:** 2026-12-09
**Based on:** Stage 1 merged fact-check summary (k=3: `code-fact-check-report-2026-12-09-git-exec-state-c2-d4-r{1,2,3}.md`)
Commit: 0b5479ec

Threat model used: `docs/constraints.md` on main as pasted in the brief (H1, S1). S1 puts a deliberately hostile loop, branch or commit out of scope; an honest slip, including the owner's own phrasing of an answer, stays in scope.

## Trust Boundary Map

```
B1: [answer text in the questions entry on main (S1)]   → [check_answer + GES_SEEN_AWK first answer + GES_ENTRY_AWK every line] → [baseline write decision]
B2: [owner answers files on main (S2)]                  → [answers_index + ges_objection / GES_FILE_AWK]                      → [baseline write decision]
B3: [main checkout git dir, working tree, container global config (S4, S5)] → [git_exec_snapshot tag mode (reads only) → GES_PERL drop + hash] → [digest text, committed fyi entry / cycle record, baseline file]
B4: [CLI argument Q-NNN (S3)]                           → [dev-cycle.sh `^Q-[0-9]+$` test]                                    → [awk program text and -v id]
B5: [image payload: staged cc-exit-scan.sh, cc-gitdir.sh (S8)] → [physical-path resolve, regular-file and bash -n checks] → [sourced gate code]
B6: [cycle records in WT (S6), baseline file in the common dir (S7)] → [ges_recorded rawfile / regular-file + header checks] → [first-run vs changed decision]
```

| Label | Source | Mutability | Trust, per sink class |
|---|---|---|---|
| S1 | questions.md / questions-archive.md entry text on main's commit | runtime-mutable (owner and recording agent write it) | UNTRUSTED toward the accept decision: its shape is free prose, so a reader must fail closed on what it cannot parse; never reaches an exec sink |
| S2 | `docs/human-author/answers-*` on main | runtime-mutable (owner) | same as S1 |
| S3 | `--git-exec-baseline` argument | request-time | UNTRUSTED; trusted only after the anchored regex, for awk program text |
| S4 | main checkout's `.git` (hooks, config, worktrees, links), embedded repos | runtime-mutable, agent-writable | UNTRUSTED toward exec (must never run: H1); data toward hashing; may hold secrets (URLs, tokens) toward output sinks |
| S5 | `~/.gitconfig`, XDG git config and attributes in the container | runtime-mutable, agent-writable | as S4 |
| S6 | `docs/working/cycles/cycle-*.md` in WT | runtime-mutable | trusted for availability only (missing baseline after a recorded hash reads "changed") |
| S7 | `cw-git-exec-state` in the common git dir | runtime-mutable | forging it is out of scope (S1); a wrong type fails closed |
| S8 | `/opt/claude-workflows/devcontainer-config/cc-{exit-scan,gitdir}.sh` | deploy-time, root-owned | trusted for exec (H1), resolved by physical path |
| S9 | GES_PERL, GES_DATA, GES_ALLOW, the awk programs | code-constant | trusted |
| S10 | scan stderr reasons (GES_WHY) | derived from S4/S5 paths | UNTRUSTED toward output (may carry path text) |

What enters from outside: owner/agent prose (S1, S2) decides a write; agent-writable git state (S4, S5) is read and hashed, never executed. The one design assumption that does not hold in full is that every owner objection in S1/S2 reaches a reader that understands it: the readers are default-allow over text they do not parse (F1).

## Findings

#### F1. The accept rule is default-allow over unparsed text: an objection in an unread shape still lets the baseline be written

**Severity:** Medium
**Location:** `scripts/lib/git-exec-state.sh:117-128` (GES_ENTRY_AWK), `:140-148` (GES_FILE_AWK), `:175-207` (ges_baseline)
**Boundary:** B1, B2
**Move:** 5 (invert the access-control model), 11 (enumerate bypasses)
**Confidence:** High that the mechanism is reachable (executed); Medium on how often an owner writes one of these shapes
**Legibility-target:** for-orchestrator-synthesis

Evidence (verbatim, `git-exec-state.sh:124-128`):

```
{ l = $0; sub(/^- /, "", l); k = tolower(l); sub(/^[-*+>_ \t]+/, "", k)
  if (index(l, id ":") == 1) { print "A\t" NR "\t" option(substr(l, length(id) + 2)); next }
  if (tolower(l) ~ /^\*\*answer(:|ed| \()/ || k ~ /^answer(ed)?[^a-z:(]*(\([^)]*\))?[^a-z:]*:/) {
    r = label_text("**" k); print "A\t" NR "\t" (r == "\n" ? "unrecognized" : option(r)); next }
  s = toupper(l); while (match(s, /Q-[0123456789]+/)) { if (substr(s, RSTART, RLENGTH) == id) { print "A\t" NR "\tmentioned"; next } s = substr(s, RSTART + RLENGTH) } }'
```

A line that neither starts with `ID:`, nor matches the label regexes, nor contains the ASCII token `Q-001` emits nothing, so it cannot decline. Executed (scratch probe, real `dev-cycle.sh` at 0b5479ec, entry header ANSWERED with the current hash), every case printed `baseline written: <hash>`:

| Owner text | Where |
|---|---|
| `Q-001: seen` then `Actually, revert the alias first.` | entry |
| `Q-001: seen` then `1. **Answer:** [2]` | entry |
| `Q-001: seen` then `**Reply:** [2]` | entry |
| `Q-001: seen` then `Actually no, revert it.` (next line) | answers file |
| `Q‑001: [2]` (U+2011 hyphen) | answers file |

Controls: `Q-001: [2]` in the entry declined; `Q-001: seen` alone wrote. Stage 1 executed seventeen more shapes of the same class (`- [ ] Answer: [2]`, `#### Answer: [2]`, `**Answer** [2]`, `| Answer | [2] |`, `~~Answer: [2]~~`, `**Owner answer:** [2]`, a bare `No, revert this.`, ...).

Attack scenario (in scope under S1: no hostile actor, an honest owner's phrasing): a loop slip writes a hook or config entry; the digest reports it; the cycle files a `you: fyi` entry; the owner answers `Q-001: seen` and adds a second line asking for a revert, or writes the objection with a list marker or a non-ASCII hyphen. The skill's step (SKILL.md:446) then runs `--git-exec-baseline` mechanically, the baseline absorbs the change, no `declined:` work item is filed, and every later digest prints `unchanged`. The owner's objection is lost and the planted state goes silent.

Weighing. Why Medium and not higher: the section only reports, it gates no merge and runs nothing; the change was shown to the owner once, in the entry they answered; and the write is recoverable (deleting the baseline makes the next digest print `changed: the baseline ... is missing` because a cycle record holds a hash line). Why not lower: it is a concrete, executed mechanism by which the rule's own stated property ("an objection can only decline", research doc section 6 and Dispatch 4) fails, reachable by honest text, so the floor rule holds it at Medium. Why it keeps recurring: every amber since dispatch 2 (A4, A12, A15, A16) is one more row of this same table. The readers enumerate objection *shapes* (a denylist of what an objection looks like) and allow everything else, so each pass finds a new shape. Another shape-by-shape fix will not converge.

**Recommendation:** Stop adding shapes. Either (a) make the rule an allowlist: in the entry, every non-blank line outside fences added after the commit that filed it must itself read `seen`, `[1]` or `keep`, else decline `unrecognized`. Use that commit's blob of the same file and read it with `--no-textconv`; the entry body written at filing time is the agent's and is known. In an answers file, apply the same rule to the non-blank continuation lines after a `Q-NNN:` line, up to a blank line or the next `Q-NNN:` line, and fold the ID scan to ASCII after mapping U+2010-U+2015 and U+2212 to `-`. Or (b) merge as is: name the class accurately in the research doc's Residuals (Stage 1: the line at :129 names only the bare-prose example) and in SKILL.md:447 ("always declines" → "declines when it reads other than seen, [1] or keep; other lines are not read"), so the owner knows to answer on the one `Q-NNN:` line. The brief's dispatch cap is spent (Q-448), so this choice is the owner's. Under (b), the residual is small and recoverable.

#### F2. `seen` followed by a caveat accepts: the leading-token rule reads `seen, but revert the alias` as keep

**Severity:** Informational
**Location:** `scripts/lib/git-exec-state.sh:132` (GES_SEEN_OPT) over `scripts/lib/dev-cycle-read.sh` OPTION_AWK
**Boundary:** B1, B2
**Move:** 2 (implicit sanitization assumption)
**Confidence:** High (executed)
**Legibility-target:** for-orchestrator-synthesis

Evidence: `GES_SEEN_OPT='function option(span,   s) { s = span; sub(/^[ \t*]+/, "", s); if (tolower(substr(s, 1, 4)) == "seen") s = "keep" substr(s, 5); return option0(s) }`. OPTION_AWK accepts a word followed by punctuation, so `keep, but revert the alias` reads `keep`. Executed: `Q-001: seen, but revert the alias` wrote the baseline, both in the entry and in an answers file.

This matches the marker text of Q-434 [2] ("Accept only an answer *starting* seen, [1] or keep") and the repo-wide leading-token convention, so it is by design and not a defect. But the options table the owner chose from reads "[2] Only `seen`, `[1]` or `keep` · Any other answer leaves the flag up", and an owner could read a caveated `seen` as "any other answer". It is the most natural honest shape of a partial objection, which is why it gets its own row.

**Recommendation:** No code change without the owner. If F1 goes to the owner, add this as its own one-judgment question: for 7c only, should anything after the accept word other than punctuation or "thanks" decline?

## Untested bypass candidates

Guardrail: the accept rule (B1, B2).

- **An objection written somewhere neither reader opens:** a commit message, a review rubric, a questions file other than the two named, or a file under `docs/human-author/` not named `answers-*`. Not tested because these are not read by design (check_answer's scope). Listed so the class is explicit.
- **An objection that reaches main after `--git-exec-baseline` has already run:** an inherent ordering limit. Not tested.
- **Lines inside a balanced code fence in the entry or an answers file:** not read (named residual). Traced static only: FENCE_AWK's `fence()` returns 1, and GES_ENTRY_AWK skips the line.
- **A line after a FENCE_AWK refusal (`odd`) in the entry file:** GES_ENTRY_AWK has no `odd` handling and reads nothing after a refusal. Traced static: `check_answer`, which runs first on the same MAIN_SHA blobs with the same FENCE_AWK, returns `skip ... line N of F ...`, and `ges_baseline`'s `*)` arm refuses. Not executed.

Because of F1 and these candidates, the accept rule does not appear in the Endorsement Claims.

## Endorsement Claims

- **Claim:** The LABEL_AWK refactor leaves ANSWER_AWK's output unchanged for its consumers (check_answer, board-collect.sh `opened_of`, questions.sh counts, build-loop.sh `--cycle-diff`).
  **Location:** `scripts/lib/dev-cycle-read.sh:1189-1201`, `:1228`
  **Evidence:** executed (Stage 1: r1 9093 generated entries, r2 22 shapes and 400 real IDs, r3 616-line differential, 0 diffs; the 362 reader-suite cases pass) plus read-static
  **Verified:** read statically that the only globals the old inline code set and the function now keeps local are `c`, `d`, `e` and `inbold`; neither ANSWER_AWK nor FENCE_AWK (`:288-318`, globals `odd`, `oddwhy`, `infence`, `fch`, `flen`, `fline`) reads them; `rest` is still assigned globally from the return value; no other program concatenated with ANSWER_AWK defines `label_text`; GES_SEEN_AWK and the line-187 program each include LABEL_AWK exactly once.
  **Not verified:** build-loop.sh's own copies of the label rule (ANSWERS_AWK, QKEYS_AWK, QDIFF_AWK). They do not include LABEL_AWK and were not re-read here.
  **route: code-fact-check**

- **Claim:** Section 7c and `--git-exec-baseline` ran no planted hook, fsmonitor or filter in the tested repository.
  **Location:** `scripts/lib/git-exec-state.sh` (ges_snapshot, ges_base, ges_objection), `test/scripts/git-exec-state.bats` "the reads run nothing"
  **Evidence:** executed (bats case passes per Stage 1; its control shows unhardened `git status` runs the plant)
  **Verified:** the new git calls are `git config --file F --no-includes --null --list` from `/`, `git rev-parse --git-common-dir`, `git cat-file blob` and `git ls-tree`, all under git_harden; none reads the index or invokes a hook; the scan's other reads are find/stat/readlink/cat/sha256sum.
  **Not verified:** `main_file` and `answers_index` (pre-existing lib) against a repository-local `diff.*.textconv` with attributes. Neither passes `--textconv`, but the planted-textconv case is not in the bats test.
  **route: code-fact-check**

- **Claim:** In the tested shapes (userinfo, an insteadOf token, a token in a made-local path that does not exist, a URL key name), no config value reaches the digest text or the baseline file.
  **Location:** `scripts/lib/git-exec-state.sh` GES_PERL; `ges_snapshot` GES_WHY sed
  **Evidence:** executed (bats "values, URL userinfo, tokens..." per Stage 1)
  **Verified:** C values, URL-like key parts, W fields, link targets, `@` segments in any field and missing remote paths are hashed; failure reasons get `@` segments replaced by `(hidden)`.
  **Not verified:** a failure reason (GES_WHY) naming an *existing* made-local repository path that carries a token without `@`. It would print, and the skill copies NOT checked lines into the committed cycle record. This is the same class as the acknowledged residual "a token in the path of a repo that exists at a made-local URL path", and A7 covers the 64-bit value hashes.

- **Claim:** A symlink at the baseline path makes section 7c print NOT checked with no hash line, and the baseline mode then refuses; the link's target is not written.
  **Location:** `scripts/lib/git-exec-state.sh` ges_section (`[[ -f "$b" && ! -L "$b" ...`), ges_baseline (`mktemp -- "$b.XXXXXX"` then `mv -f`)
  **Evidence:** executed (scratch probe: target still `orig`, link still in place, output `refuse baseline: Q-001 carries no "Git exec state hash:" line`)
  **Verified:** the fail-closed path for a link planted before the hash was taken.
  **Not verified:** a link planted between ges_baseline's hash comparison and its `mv` (a concurrency window). Static reading says `mv -f` replaces the link itself, by rename(2) semantics.

- **Claim:** The `Q-NNN` argument reaches awk program text (`printf 'BEGIN { id = "%s" }'`, `git-exec-state.sh:159`) only after `[[ "${2:-}" =~ ^Q-[0-9]+$ ]]` (`dev-cycle.sh:145-146`).
  **Location:** as named
  **Evidence:** read-static
  **Verified:** bash `=~` with `^...$` anchors the whole string (no REG_NEWLINE), and `ges_objection` is called only from `ges_baseline`, which only `dev-cycle.sh`'s validated path reaches.
  **Not verified:** a future caller of `ges_objection` that skips that validation (`check_answer` validates on its own, `ges_objection` does not).

- **Claim:** The scan is sourced from the image's root-owned copy by physical path, so a file a session writes beside `~/.claude/scripts` is not sourced.
  **Location:** `scripts/lib/git-exec-state.sh:13-21`, `devcontainer-config/install.sh:510-512`, GATE_CODE in `scripts/lib/dev-cycle-read.sh`
  **Evidence:** executed (bats "a scan beside a link to scripts/ is never sourced", decoy not touched)
  **Verified:** the `cd -P` resolution, the regular-file and `bash -n` checks, `cc-exit-scan.sh:12` sourcing cc-gitdir.sh through `readlink -f`, which matches the checked path, and GATE_CODE naming both files, so a scan change gets a `merge-gate-` entry.
  **Not verified:** the released image's owner and mode on the two files (the research doc's host `stat` step, not yet run).
  **route: code-fact-check**

## Primitive sweep

Primitive: program text and exec (awk/perl program strings, `source`)

| Call site | Source | Guard | Disposition |
|---|---|---|---|
| `git-exec-state.sh:159` `printf 'BEGIN { id = "%s" }' "$1"` into awk text | S3 | anchored regex in dev-cycle.sh | cleared: only the validated ID reaches it |
| `git-exec-state.sh:187-188` `awk -v id="$1" "$FENCE_AWK...$GES_ENTRY_AWK"` | S3, S1 as data | regex; S1 is awk input, not program | cleared |
| `ges_snapshot` `perl -e "$GES_PERL" "$GES_DATA"` | S9 program, S4/S5 records as STDIN | constant program; `$data` regex is a constant | cleared |
| `ges_hash` / `ges_split` `awk -v re="$GES_ALLOW"` | S9 | constant | cleared |
| `ges_load` `source "$GES_SCAN"` | S8 | physical path, regular file, `bash -n` | cleared (H1; image copy root-owned per install staging) |
| `dev-cycle.sh` `ges_ok` `source "$GES_LIB"` | S8 (image scripts/) | regular file, not a link, `bash -n` | cleared, as the existing lib sourcing |
| scan `git config --file "$f" --no-includes` from `/` | S4/S5 paths | `--file`, no includes, hardened env | cleared (reads only; the tested case) |

Primitive: file write and path construction

| Call site | Source | Guard | Disposition |
|---|---|---|---|
| `ges_baseline` `mktemp -- "$b.XXXXXX"`, `mv -f -- "$t" "$b"` | S7 path from `git rev-parse --git-common-dir` | `! -d`, the accept rule | F1 governs *when* it writes; the write itself is cleared (see the symlink endorsement) |
| `ges_run` `mktemp -d`, `rm -rf -- "$d"` | mktemp output | `--` | cleared |
| `install.sh:510-512` `mkdir`, `extract_commit` into the stage | STAGED_COMMIT | `|| exit 1`, commit content only | cleared (bats staging tests) |

## Summary Table

| # | Finding | Severity | Boundary | Location | Confidence | Legibility-target |
|---|---------|----------|----------|----------|------------|-------------------|
| F1 | Accept rule is default-allow over unparsed text; objections in unread shapes let the baseline be written | Medium | B1, B2 | `scripts/lib/git-exec-state.sh:117-128, 140-148, 175-207` | High (mechanism, executed) / Medium (frequency) | for-orchestrator-synthesis |
| F2 | `seen, but revert ...` accepts under the leading-token rule (by Q-434 design; table wording differs) | Informational | B1, B2 | `scripts/lib/git-exec-state.sh:132` | High | for-orchestrator-synthesis |

Acknowledged rows A7, A8 and A10 are unchanged by dispatch 4 and are not re-raised.

## Overall Assessment

The red-free core holds on the paths read and executed. The reads run nothing, gate code comes from the root-owned image copy by physical path, the scan is in GATE_CODE, failures print NOT checked, and in the tested shapes values are hashed before any output. The LABEL_AWK refactor introduces no regression in ANSWER_AWK's gate consumers: it only localised four globals nobody reads, and Stage 1's differentials found 0 diffs. The one finding is the one this branch has had since dispatch 2. The accept rule decides a write by listing what an objection looks like and lets everything else through, so honest owner text in an unlisted shape (executed: a second prose line, a numbered label, `**Reply:**`, a non-ASCII hyphen) is silently accepted. The risk is bounded: the section enforces nothing, the change was shown once, and a missing baseline re-flags. It is structural rather than a slip, though, and another shape fix will not close it. Fix it with an allowlist over lines added after filing, or accept it as a precisely stated residual; with the dispatch cap spent, that is the owner's decision. No findings beyond F1 and F2 within the code paths read. Endorsement claims marked `route: code-fact-check` remain pending execution verification there.

## Goal-Alignment Note

- **Success criterion (verbatim):** "a markdown report saved to docs/reviews/security-review-2026-12-09-git-exec-state-c2-d4.md, structured per the security-reviewer skill."
- **Answered:** Saved at that path in the worktree. The four focus areas: (1) the accept rule. Yes, an owner objection can still fail to stop the write. Executed 5 new cases on top of Stage 1's 17. I weigh it as Medium: it is in scope under S1 because it is honest owner phrasing, and bounded because the digest only reports, the change was shown once, and the write is recoverable (F1, plus F2 on the caveated-`seen` shape). (2) The LABEL_AWK refactor: no effect on gate code (endorsement 1). (3) Reads run nothing: holds as tested (endorsement 2). (4) Secret hashing: holds for the tested shapes; the only gap found is the existing made-local-path residual, which can also surface in a NOT checked reason (endorsement 3).
- **Out of scope:** forged entries, edited baselines and planted refs (S1); A7, A8 and A10 (acknowledged, unchanged); the doc-wording items Stage 1 already reported (research doc :43, :47, :129; SKILL.md :447), which F1's option (b) depends on.
- **Escalate:** F1 is a design choice the owner must make, since the dispatch cap is spent (Q-448). Options: (a) the allowlist rule, or (b) merge with the class stated accurately in the Residuals and the skill line.
- **Questions / Decisions:** if F1 goes to the owner, F2 is a separate one-judgment question: for section 7c only, should text after the accept word other than punctuation decline?
