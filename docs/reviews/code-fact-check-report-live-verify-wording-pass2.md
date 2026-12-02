# Code Fact-Check Report

**Commit:** e0b1a01a
**Replication:** k=1 (loop pass, decision 031)
**Repository:** claude-workflows (worktree .worktrees/wt-2026-12-02-live-verify-hook-wording-fixes)
**Scope:** `git diff bc2daee9..e0b1a01a` on docs/live-verify-hook-wording-fixes: every changed sentence in `hooks/live-verify-gate.sh`, `guides/cc-isolated-usage.md`, `guides/devcontainer-setup.md`, `docs/working/research-2026-12-02-live-verify-hook-wording-fixes.md`, the rubric's statements of what was fixed, and the commit message of e0b1a01a. The pass-1 review records are records, not claims.
**Checked:** 2026-12-02
**Total claims checked:** 14 (11 claims, three of them split into a/b atoms)
**Summary:** 11 verified, 3 mostly accurate, 0 stale, 0 incorrect, 0 unverifiable

Hallucination pattern log (`docs/reviews/hallucination-patterns.md`) read first; no claim here matches a logged pattern.

Execution provenance shared by the executed claims below (the brief allows edits to this report only, so captured output sits in the session scratch dir rather than `docs/reviews/execution-logs/`):

- **Hook probe.** cwd `/tmp/claude-1000/-workspace/a09c982f-3022-41ad-874c-c25ea52da76f/scratchpad/2026-12-02-live-verify-hook-wording-fixes/fc2/repo1`, a repository built as `make_repo` in `test/hooks/live-verify-gate.bats:38-47` does (git config isolated with `GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1`), then `echo widened >> devcontainer-config/egress/base.txt` left **unstaged**. Each command was fed as `jq -n -c --arg c "$c" '{"tool_name":"Bash","tool_input":{"command":$c}}' | timeout 20 bash hooks/live-verify-gate.sh` (hook at e0b1a01a). Timestamp 2026-12-02T10:06:34Z; probe script exit 0; per-command exit codes captured in `/tmp/claude-1000/-workspace/a09c982f-3022-41ad-874c-c25ea52da76f/scratchpad/2026-12-02-live-verify-hook-wording-fixes/fc2/hook-probe-output.txt`. Final `git status --porcelain` there shows ` M devcontainer-config/egress/base.txt` (still unstaged, so every exit 2 below came from the `-a` widening, never the index).
- **Digest test.** `timeout 300 bats -f 'digest|hook.s code' test/scripts/live-verify-trailer-scan.bats`, cwd the worktree, exit 0, 2026-12-02T10:07:15Z, output `/tmp/claude-1000/-workspace/a09c982f-3022-41ad-874c-c25ea52da76f/scratchpad/2026-12-02-live-verify-hook-wording-fixes/fc2/bats-digest-output.txt` (`ok 1 the hook's code is the code the scan was written against`).

Probe results (from `hook-probe-output.txt`):

| Command | Exit |
|---|---|
| `git commit -m x` (control: nothing staged) | 0 |
| `git commit -a -m x` / `git commit --all -m x` / `git commit -am x` | 2 / 2 / 2 |
| `git commit -ma x` / `git commit -va -m x` / `git commit -m x -a` | 2 / 2 / 2 |
| `git commit<TAB>-a<TAB>-m x` / `git commit -am x;` / `git commit -a -m"x"` | 2 / 2 / 2 |
| `git commit -m 'note -a here'` / `ls -la && git commit -m x` | 2 / 2 |
| `git commit -am"msg"` / `git commit -a;` / `git commit --all&&true` | 0 / 0 / 0 |
| `git commit "-a" -m x` | 0 |

---

## Claim 1: "`test/scripts/live-verify-trailer-scan.bats` lines 295-296: digest of the hook with comment and blank lines dropped and the `enforcement=` / `host_tools=` values blanked."

**Location:** `docs/working/research-2026-12-02-live-verify-hook-wording-fixes.md:11`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the line range and the digest's three transformations; does not establish anything about the test's other lines.
**Legibility-target:** for-orchestrator-synthesis

The digest is computed on 295 and pinned on 296:

```bash
# test/scripts/live-verify-trailer-scan.bats:295-296
now="$(grep -vE '^[[:space:]]*(#|$)' "$REPO_ROOT/hooks/live-verify-gate.sh" | sed -E "s/^(enforcement|host_tools)='[^']*'\$/\\1=''/" | git hash-object --stdin)"
[ "$now" = 77c07e9eabdc0e010ebea89b7886bddd9b08fe61 ] || { echo "the hook's code changed: its digest is now $now"; return 1; }
```

This fixes pass 1's Mostly accurate item (rubric A3).

**Evidence:** `test/scripts/live-verify-trailer-scan.bats:295-296`

---

## Claim 2: "A7 ...: now "more are in section 5 and the bypass-family table ("Bypass families a plan must cover") of" that doc. The table's bold lead-in is quoted ... review pass 1 found an `-a` spelling the table does not list (A8 below), so the doc's list is not complete."

**Location:** `docs/working/research-2026-12-02-live-verify-hook-wording-fixes.md:17`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that the header carries the quoted wording, that the table is introduced by a bold lead-in (not a heading), and that neither section 5 nor the table lists `-am"msg"` / `-a;`; does not establish completeness of either list for any other spelling.
**Legibility-target:** for-orchestrator-synthesis

The header now reads `# ...; more are in` / `# section 5 and the bypass-family table ("Bypass families a plan must cover") of` (`hooks/live-verify-gate.sh:73-74`). In the 2026-11-25 doc the table opens with a bold paragraph, not a heading: `**Bypass families a plan must cover.** "Probed" means I ran it ...` (`docs/working/research-2026-11-25-live-verify-gate-outside-repo-test.md:180`). Section 5's only `-a` row is `git commit -am x` (unstaged) → `exit 2` ("seen, as intended", same doc `:100`), and the table's family D names `an edit followed by commit -a` (same command, a different cause; `:187`). Neither lists the attached-message or `;` spelling (paraphrased — no quote available because the claim covers absence of a row; grep of `:86-211` for `-am"`, `-a;`, `--all&&` returns nothing).

**Evidence:** `hooks/live-verify-gate.sh:72-75`, `docs/working/research-2026-11-25-live-verify-gate-outside-repo-test.md:86-103`, `:180-211`

---

## Claim 3: "A8 ...: The code keys on the command text with `(^|[[:space:]])(-a|--all|-[a-zA-Z]*a[a-zA-Z]*)([[:space:]]|$)`, so the option must be followed by a blank or the end of the command. Review pass 1's security critic ran the hook and found `git commit -am"msg"`, `git commit -a;` and `--all&&` let through with a gated change unstaged, so the header's "Unchecked even in the right worktree" list now names that case. Fixing the pattern is a code change and out of this brief's scope."

**Location:** `docs/working/research-2026-12-02-live-verify-hook-wording-fixes.md:18`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the quoted regex, its trailing-delimiter requirement, the three let-through spellings (re-run here), the security report's attribution, and the brief's scope line; does not establish the leading-delimiter or quoting behaviour (see Claim 8b), which this sentence does not state.
**Legibility-target:** for-orchestrator-synthesis

The regex is quoted exactly:

```bash
# hooks/live-verify-gate.sh:106-109
if printf '%s' "$cmd" | grep -Eq -- '(^|[[:space:]])(-a|--all|-[a-zA-Z]*a[a-zA-Z]*)([[:space:]]|$)'; then
  commit_all=1
  files="$files"$'\n'"$(git diff --name-only --no-renames 2>/dev/null)"
fi
```

The re-run gives exit 0 for `git commit -am"msg"`, `git commit -a;` and `git commit --all&&true` with the gated change unstaged (probe table above). The security report lists the same three: `| 1 | -a/--all parenthetical overclaims; -am"msg", -a;, --all&& unseen | Medium |` (`docs/reviews/security-review-2026-12-02-live-verify-wording-pass1.md:115`). The brief puts code out of scope: "Comment and prose lines only: no behaviour change." (`docs/working/briefs/2026-12-02-live-verify-hook-wording-fixes.md:10`).

**Evidence:** `hooks/live-verify-gate.sh:104-109`, `docs/reviews/security-review-2026-12-02-live-verify-wording-pass1.md:60-76,115`, `docs/working/briefs/2026-12-02-live-verify-hook-wording-fixes.md:10,37`, `.../fc2/hook-probe-output.txt`

---

## Claim 4: "Iteration 1 of 3 (loop pass, full branch at bc2daee9): one fact-check run (23 claims: 19 Verified, 4 Mostly accurate) and the security critic; performance and API-consistency skipped ... Security found one Medium ... Fixed by qualifying the wording in all four places and naming the case in the header's miss list; the fact-check's two Mostly accurate items (the `-am` cluster, the digest line number) fixed with it."

**Location:** `docs/working/research-2026-12-02-live-verify-hook-wording-fixes.md:38`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the counts, the skipped critics, the single Medium, the four edited places and that both Mostly accurate items (rubric A2, A3) are addressed in e0b1a01a; "two items" counts findings, not the four Mostly accurate claim atoms (three of which are the one `-am` item). Does not establish that the qualified wording is itself exact (see Claims 6b-8b).
**Legibility-target:** for-orchestrator-synthesis

Pass-1 header: `**Total claims checked:** 23` and `**Summary:** 19 verified, 4 mostly accurate, 0 stale, 0 incorrect, 0 unverifiable` (`docs/reviews/code-fact-check-report-live-verify-wording-pass1.md:8-9`). Rubric: `performance-reviewer: copy-only diff` and `api-consistency-reviewer: no public surface touched` (rubric `:28-29`), A2 is `fact-check claims 14b, 15b, 16b`, A3 the digest line. The four places changed in e0b1a01a: hook `:53-56`, `guides/cc-isolated-usage.md:976-977`, `guides/devcontainer-setup.md:267-268`, research doc `:18` (paraphrased — no quote available because the claim is about which files the diff touches; `git diff --name-only bc2daee9..e0b1a01a` lists exactly those three non-review files plus the review records).

**Evidence:** `docs/reviews/code-fact-check-report-live-verify-wording-pass1.md:8-9`, `docs/reviews/code-review-rubric-2026-12-02-live-verify-hook-wording-fixes.md:15-29`, `docs/reviews/security-review-2026-12-02-live-verify-wording-pass1.md:115`

---

## Claim 5: "the hook's `-a` detection (`hooks/live-verify-gate.sh`, the `commit_all=1` branch) needs the option to be followed by a blank or the end of the command, so `git commit -am"msg"` and `git commit -a;` commit unstaged gated changes with no refusal ... The header now names it as unchecked. Widening the pattern changes an enforcement hook and needs the pre-mortem the repo rules ask for; the owner's standing answer Q-379 [1] (leave the hook's gaps, write the trailer on every gated commit, rely on the after-the-fact scan) may already cover it."

**Location:** `docs/working/research-2026-12-02-live-verify-hook-wording-fixes.md:43`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers the mechanism and the two let-through spellings (executed), the header naming them, and that Q-379 [1] is "leave it, say so, watch"; does not establish that Q-379's own text says "write the trailer on every gated commit" (that is the hook header's pre-existing gloss of the answer, `:76-77`), nor that the RPI enforcement-file rule names the hook itself: it defines enforcement files as the hook's gated set, so the pre-mortem reaches a hook change through RPI's security-boundary trigger and the 2026-11-25 doc's "Bypass families a plan must cover" table rather than through that rule's letter.
**Legibility-target:** for-orchestrator-synthesis

Mechanism and spellings: see Claim 3 and the probe table (both exit 0, file still unstaged). Header: `# not its own word (\`git commit -am"msg"\`, \`git commit -a;\`); more are in` (`hooks/live-verify-gate.sh:73`). Q-379: `**[1] Leave it, say so, watch**` and "Recorded 2026-11-25 ...: leave the hook as it is, say which commits it sees, and watch" (`docs/working/questions-archive.md:10882,10889`); the watch runs the trailer scan per the hook header (`hooks/live-verify-gate.sh:78-80`). RPI: "If the plan changes an enforcement file (in claude-workflows, a path matching the `enforcement` or `host_tools` pattern in `hooks/live-verify-gate.sh` ...), the pre-mortem is required" (`workflows/research-plan-implement.md:235`) and the high-stakes trigger names "security/auth boundary" (`:233`). The sentence hedges ("may already cover it"), so the paraphrase of Q-379 does not mislead.

**Evidence:** `hooks/live-verify-gate.sh:72-80,106-109`, `docs/working/questions-archive.md:10864-10889`, `workflows/research-plan-implement.md:233-235`, `docs/decisions/log.md:84`, `.../fc2/hook-probe-output.txt`

---

## Claim 6a: "(plus ... that worktree's unstaged changes to tracked files)"

**Location:** `guides/cc-isolated-usage.md:976-977`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers what is added (`git diff --name-only`, index-vs-worktree for tracked files); does not establish the condition (Claim 6b).
**Legibility-target:** for-orchestrator-synthesis

`files="$files"$'\n'"$(git diff --name-only --no-renames 2>/dev/null)"` (`hooks/live-verify-gate.sh:108`); `git diff` with no revision lists tracked files differing between index and worktree, so untracked files are not included (paraphrased — no quote available because this is git's documented behaviour, not repo code).

**Evidence:** `hooks/live-verify-gate.sh:104-109`

---

## Claim 6b: "when `-a`, `--all` or a cluster such as `-am` stands as its own word in the command"

**Location:** `guides/cc-isolated-usage.md:976-977`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the condition for blank-delimited spellings, clusters (`-am`, `-ma`, `-va`) and the `-am"msg"` / `-a;` / `--all&&` misses; the residue is the reading of "word": a shell word that is quoted (`git commit "-a"`) is its own word to the shell and to a reader, yet is not seen.
**Legibility-target:** for-author

Mechanism and conclusion are right for every unquoted form probed: blank-delimited `-a`, `--all`, `-am`, `-ma`, `-va`, tab-separated and trailing `-a` all exit 2, and the attached forms exit 0 (probe table). The regex's delimiters are `(^|[[:space:]])` before and `([[:space:]]|$)` after (`hooks/live-verify-gate.sh:106`), so "word" means a blank-separated run of the command text, not a shell word: `git commit "-a" -m x` exits 0 with the gated change unstaged, although the shell passes git a bare `-a`. Precise version: "stands as its own blank-separated, unquoted word". Low practical stakes (nobody quotes `-a`); the over-match direction (`ls -la && git commit`, `-m 'note -a here'` both exit 2) is the safe one and "in the command" already allows it.

**Evidence:** `hooks/live-verify-gate.sh:106-109`, `.../fc2/hook-probe-output.txt`

---

## Claim 7a: "(plus ... that worktree's unstaged changes to tracked files)"

**Location:** `guides/devcontainer-setup.md:267-268`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** As Claim 6a (same sentence, same code).
**Legibility-target:** for-orchestrator-synthesis

Same code: `files="$files"$'\n'"$(git diff --name-only --no-renames 2>/dev/null)"` (`hooks/live-verify-gate.sh:108`).

**Evidence:** `hooks/live-verify-gate.sh:104-109`

---

## Claim 7b: "when `-a`, `--all` or a cluster such as `-am` stands as its own word in the command"

**Location:** `guides/devcontainer-setup.md:267-268`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** As Claim 6b: right for unquoted blank-delimited spellings and for the attached-form misses; does not cover a quoted `"-a"`, which is a shell word but not seen.
**Legibility-target:** for-author

Identical wording and identical evidence to Claim 6b: the regex `(^|[[:space:]])(-a|--all|-[a-zA-Z]*a[a-zA-Z]*)([[:space:]]|$)` (`hooks/live-verify-gate.sh:106`) and `git commit "-a" -m x` → exit 0 in the probe. Precise version: "blank-separated, unquoted word".

**Evidence:** `hooks/live-verify-gate.sh:106-109`, `.../fc2/hook-probe-output.txt`

---

## Claim 8a: "It lists the commit's files from the index of the worktree it runs in (plus that worktree's unstaged changes to tracked files ...)"

**Location:** `hooks/live-verify-gate.sh:53-56`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the two `git diff` sources and that both run in the hook's cwd; does not establish the condition (Claim 8b).
**Legibility-target:** for-orchestrator-synthesis

```bash
# hooks/live-verify-gate.sh:104-109
files="$(git diff --cached --name-only --no-renames 2>/dev/null)" || exit 0
commit_all=0
if printf '%s' "$cmd" | grep -Eq -- '(^|[[:space:]])(-a|--all|-[a-zA-Z]*a[a-zA-Z]*)([[:space:]]|$)'; then
  commit_all=1
  files="$files"$'\n'"$(git diff --name-only --no-renames 2>/dev/null)"
fi
```

`files` flows to `boundary_touched` / `host_touched` (`:123-124`), and `commit_all` to the second diff in `comment_only_diff` (`:143-145`); neither `git` call takes a `-C`, so both read the hook's cwd.

**Evidence:** `hooks/live-verify-gate.sh:104-126,135-145`

---

## Claim 8b: "when `-a`, `--all` or a cluster such as `-am` stands as its own word anywhere in the command"

**Location:** `hooks/live-verify-gate.sh:54-56`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers start/blank before and blank/end after, clusters with `a` anywhere (`-am`, `-ma`, `-va`), "anywhere" (inside a quoted message or another command of the chain), and the attached-form misses; the residue is quoting: `git commit "-a"` is its own shell word and is not seen. Does not establish behaviour for `-a` attached to other punctuation than `"`, `;`, `&`.
**Legibility-target:** for-author

The answer to the brief's question 1: "stands as its own word" matches the regex's delimiters when "word" means blank-separated text: `(^|[[:space:]])` before, `([[:space:]]|$)` after (`hooks/live-verify-gate.sh:106`). Clusters with `a` in any position match (`-[a-zA-Z]*a[a-zA-Z]*`): `-ma` and `-va` exit 2 in the probe, so "such as `-am`" is a fair example rather than a limit. "anywhere in the command" is exact: `git commit -m 'note -a here'` and `ls -la && git commit -m x` both exit 2 (over-match, the safe direction). The one reading it gets wrong is a quoted option: `git commit "-a" -m x` exits 0 with the gated change unstaged, because `"` precedes `-a`, though bash hands git a plain `-a`. The header's miss list (`:72-73`, "when `-a` is not its own word") then also implies the quoted form is seen. Precise version: "stands as its own blank-separated, unquoted word"; optionally add `git commit "-a"` to the miss list. Low stakes, wording only.

**Evidence:** `hooks/live-verify-gate.sh:53-56,72-73,106-109`, `.../fc2/hook-probe-output.txt`

---

## Claim 9: "Unchecked even in the right worktree, among others (probed, not tested): ... unstaged changes when `-a` is not its own word (`git commit -am"msg"`, `git commit -a;`)"

**Location:** `hooks/live-verify-gate.sh:67-73`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers both named spellings committing an unstaged gated change with exit 0, and "probed, not tested" for them; does not establish the list's completeness (it says "among others"; `--all&&` and quoted `"-a"` are further unlisted instances).
**Legibility-target:** for-orchestrator-synthesis

Probe: `git commit -am"msg"` → exit 0 and `git commit -a;` → exit 0, with `git status --porcelain` still ` M devcontainer-config/egress/base.txt`; the control `git commit -am x` → exit 2 shows the gate fires once the cluster is blank-delimited. No case in `test/hooks/live-verify-gate.bats` spells either form (paraphrased — no quote available because the claim covers absence; grep for `-am"`, `-a;` in that file returns nothing), so "probed, not tested" holds.

**Evidence:** `hooks/live-verify-gate.sh:106-109`, `test/hooks/live-verify-gate.bats`, `.../fc2/hook-probe-output.txt`

---

## Claim 10: "more are in section 5 and the bypass-family table ("Bypass families a plan must cover") of docs/working/research-2026-11-25-live-verify-gate-outside-repo-test.md"

**Location:** `hooks/live-verify-gate.sh:73-75`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that the file, section 5 and the quoted table lead-in exist and hold further misses; does not establish that they list every miss (the wording no longer claims so).
**Legibility-target:** for-orchestrator-synthesis

`## 5. Other forms the hook does not see (probed, not tested here)` (`docs/working/research-2026-11-25-live-verify-gate-outside-repo-test.md:86`) and `**Bypass families a plan must cover.**` (`:180`). Section 5 lists forms the header does not, e.g. `git --no-pager commit -m x` and `/usr/bin/git commit -m x` (`:97-98`), so "more are in" is true; "more", not "the full list", matches Claim 2.

**Evidence:** `docs/working/research-2026-11-25-live-verify-gate-outside-repo-test.md:86-103,180-211`

---

## Claim 11: Commit message of e0b1a01a: "Security critic found the new -a/--all parenthetical overclaimed: the pattern needs the option as its own word, so -am"msg" and -a; are not seen. Wording qualified in the header and both guides; header miss list names the case. Comment and prose only. Size: 0 code lines (comments and docs only)"

**Location:** commit `e0b1a01a`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the finding's attribution, the files reworded, and "0 code lines" (no non-comment hook line changed; digest test passes); does not establish that the message lists every file (it omits the research doc and review records, which it does not claim to exhaust). "Own word" carries the same quoting residue as Claim 8b, not repeated here.
**Legibility-target:** for-orchestrator-synthesis

`git diff bc2daee9..e0b1a01a -- hooks/`, filtered to +/- lines that are not blank or `#`, prints nothing (paraphrased — no quote available because the claim covers absence of matching lines). The digest recomputed at e0b1a01a is `77c07e9eabdc0e010ebea89b7886bddd9b08fe61`, equal to the pinned value at `test/scripts/live-verify-trailer-scan.bats:296`, and the digest test passes (exit 0, `bats-digest-output.txt`). Other changed files are Markdown. Attribution: security report `:115` (see Claim 3).

**Evidence:** `test/scripts/live-verify-trailer-scan.bats:295-296`, `docs/reviews/security-review-2026-12-02-live-verify-wording-pass1.md:115`, `.../fc2/bats-digest-output.txt`

---

## Claims Requiring Attention

### Incorrect
None.

### Stale
None.

### Mostly Accurate
- **Claim 6b** (`guides/cc-isolated-usage.md:976-977`): "its own word" — a quoted `"-a"` is a shell word but not seen; say "blank-separated, unquoted word".
- **Claim 7b** (`guides/devcontainer-setup.md:267-268`): same wording, same fix.
- **Claim 8b** (`hooks/live-verify-gate.sh:54-56`): same; optionally add `git commit "-a"` beside `-am"msg"` in the miss list at `:72-73`.

### Unverifiable
None.

## Goal-Alignment Note
- Success criterion (restated verbatim): a fact-check report saved to /workspace/.worktrees/wt-2026-12-02-live-verify-hook-wording-fixes/docs/reviews/code-fact-check-report-live-verify-wording-pass2.md, structured per the code-fact-check skill, with every changed sentence in scope verdicted.
- Answered: yes — all changed sentences in bc2daee9..e0b1a01a (hook, both guides, research doc, commit message, rubric's fixed-status lines) verdicted; the six flagged checks covered, claims 1-2 executed against the hook.
- Out of scope: pass-1 review records (records, not claims); unchanged lines from 97935398..bc2daee9 (pass 1 covered them).
- Escalate: three Mostly accurate atoms share one root (quoted `"-a"` not seen though "its own word"); low stakes, one wording tweak in three places, or accept as is.
- Decisions I made: read "its own word" as a shell word for a reader, so the quoted case counts against it; split each `-a` sentence into what-is-added (Verified) and when (Mostly accurate). Captured output kept in the scratch dir, not `docs/reviews/execution-logs/`, because the brief allows edits only to this report.
