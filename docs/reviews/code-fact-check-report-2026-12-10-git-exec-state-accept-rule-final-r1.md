Commit: 01a51fe6

# Code Fact-Check Report

**Repository:** claude-workflows (worktree /workspace/.worktrees/wt-2026-12-09-git-exec-state-accept-rule)
**Scope:** `git diff refs/heads/main...HEAD -- . ':!docs/reviews'` at HEAD 01a51fe6 (commits c0072034, 3797b4fa, e898d91d), with the orchestrator's priority list: scripts/lib/git-exec-state.sh:107-245, scripts/lib/dev-cycle-read.sh's two new comments, skills/dev-cycle/SKILL.md:446-447 and :1268-1269, docs/working/research-2026-12-07-git-exec-state-c2.md section 8, docs/working/research-2026-12-09-git-exec-state-accept-rule.md, the commit messages of 3797b4fa and e898d91d
**Checked:** 2026-12-10
**Total claims checked:** 34
**Summary:** 23 verified, 4 mostly accurate, 1 stale, 6 incorrect, 0 unverifiable

Execution logs (scratch, not tracked): `/tmp/claude-1000/s/290376037073/scratchpad/2026-12-09-git-exec-state-accept-rule/final/fc1/logs/` (bats.txt, fpgrep.txt, size.txt, probe1.txt to probe5.txt). The probe scripts sit beside them as `fc1/probe1.txt` to `fc1/probe5.txt`, and each one ran with `timeout`. Every probe built its repository under `fc1/` (r2, r3, r4); none touched /workspace's git dir. awk is mawk (`/usr/bin/mawk`), git 2.39.5. The hallucination-pattern log (`docs/reviews/hallucination-patterns.md`, 11 entries) was read first. Two claims resemble its "miscounted totals in a commit message" entries (Claims 32 and 33), but none is a fabricated symbol, so nothing new is logged.

---

## Claim 1: "the six paths main had changed since the branch point took the branch's own diff"

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:169`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the six-path count and that c0072034 holds 82c52102's blobs for the paths main had not changed. It does not establish that the six merged paths applied "cleanly" (a merge property not recorded in history).
**Legibility-target:** for-orchestrator-synthesis

Command, run from the worktree at 2026-12-10T09:09:25Z with exit 0: `git diff --name-only $(git merge-base 82c52102 4d7dacc0) 4d7dacc0 -- <C2 paths>`. It printed six paths: scripts/build-loop.sh, scripts/lib/dev-cycle-read.sh, skills/dev-cycle/SKILL.md, test/cc-isolated-functions.bats, test/scripts/build-loop-orchestrator.bats and test/scripts/dev-cycle.bats. Exactly those six differ between 82c52102 and c0072034, and every other C2 path is blob-identical (output quoted from size.txt: `DIFF scripts/build-loop.sh` … `same scripts/lib/git-exec-state.sh`).

**Evidence:** `logs/size.txt`, `docs/working/research-2026-12-07-git-exec-state-c2.md:169`

---

## Claim 2: "`check_answer` finds the entry ANSWERED on main (unchanged; its conflict rows 17 to 19 go on to the reading below)"

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:175`
**Type:** Behavioral / Invariant
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the row-17 path through `ges_baseline`'s case on an entry whose Status is OPEN. It does not establish that an honest cycle would produce that state in practice: it needs an added ok line in an OPEN entry plus two answers files that both read ok but disagree.
**Legibility-target:** for-author

Rule 1 says the entry is ANSWERED. Row 17 of check_answer fires whatever the entry's state is. It is checked line by line over the file rows before any open/answered test:

```bash
# scripts/lib/dev-cycle-read.sh:1476-1477
    if [[ -z "$src" ]]; then fr="$res"; src="$p:$l"
    elif [[ "$res" != "$fr" ]]; then echo "skip $a: $src reads $fr but $p:$l reads $res"; return; fi
```

`ges_baseline` passes every row-17 output on to the reading:

```bash
# scripts/lib/git-exec-state.sh:212
    "skip $1: docs/human-author/answers-"*" reads "*" but docs/human-author/answers-"*" reads "*) ;;
```

None of the later steps checks the Status. `ges_entry` reads the entry in any state, and GES_ADDED_AWK only normalises an ANSWERED Status. Probe 4 set up a scratch repo whose entry was filed OPEN with the current hash. It added `Q-001: seen` and left the Status OPEN. It then added `answers-12-8-26.txt` = `Q-001: [1]` and `answers-12-9-26.txt` = `Q-001: seen`. Output, quoted from probe4.txt:

```
check-answer: skip Q-001: docs/human-author/answers-12-8-26.txt:1 reads keep but docs/human-author/answers-12-9-26.txt:1 reads unrecognized
baseline: baseline written: e54180e9…
1            (grep -c 'Status:** OPEN' docs/working/questions.md)
```

So the baseline is written for an entry still OPEN on main. Rows 18 and 19 do require an answered H (table rows at `dev-cycle-read.sh:1363-1364`); row 17 does not. Every line the rule reads still had to say seen, [1] or keep, so this is not an accept over an objection. The stated precondition is still false.

**Evidence:** `scripts/lib/dev-cycle-read.sh:1362, 1467-1478`, `scripts/lib/git-exec-state.sh:207-213`, `fc1/probe4.txt`, `logs/probe4.txt` (cwd fc1/r4, `timeout 400 bash probe4.txt`, exit 0, 2026-12-10T09:10:41Z)

---

## Claim 3: Rule 2, "every non-blank added line reads ok: after blanks, an optional `- ` and an optional `ID:` (any case), and without a trailing `(from docs/human-author/answers-...:N)` … what is left is `seen`, `[1]` or `keep` … Added means the multiset difference … The Needs line's `**Status:** ANSWERED` reads as `OPEN` on both sides … Fenced lines count"

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:176`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers ges_ok's grammar, the multiset difference, Status normalisation and the counting of fenced lines. It does not establish the reading of a `(from …)` path that contains `)`: `[^)]*` refuses it, which declines, so it fails closed. It also does not establish a filed Status other than exactly `OPEN` at the line end: a trailing blank makes the Needs line count as added, which also declines.
**Legibility-target:** for-orchestrator-synthesis

```awk
# scripts/lib/git-exec-state.sh:116-118
function ges_ok(l) { sub(/^[ \t]*(- )?/, "", l); if (toupper(substr(l, 1, length(id) + 1)) == id ":") l = substr(l, length(id) + 2)
  sub(/[ \t]*\(from docs\/human-author\/answers-[^)]*:[0123456789]+\)[ \t]*$/, "", l)
  gsub(/^[ \t]+|[ \t]+$/, "", l); l = tolower(l); return l == "seen" || l == "[1]" || l == "keep" }
```

The multiset difference and the Status normalisation are at `git-exec-state.sh:142-144` (`c[k]++` over the filed copy, `c[k]--` over the current one, ANSWERED→OPEN on both). Probe 1 ran ges_ok over 17 lines: `- Q-451: SEEN`, `  q-451:  [1]  ` and `Q-451: keep (from docs/human-author/answers-x:12)` read 1, while `seen, but revert it`, `No.`, `FROM` in capitals and a Unicode-hyphen ID read 0. The bats test "only lines added after filing…" passed. It declines all twelve A19 shapes plus a table row, the reorder and rewrite cases and the fenced case.

**Evidence:** `scripts/lib/git-exec-state.sh:115-148`, `test/scripts/git-exec-state.bats:124-160`, `logs/probe1.txt` (`timeout 30 bash probe1.txt`, cwd fc1, exit 0, 2026-12-10T09:08:21Z), `logs/bats.txt` (`timeout 900 bats test/scripts/git-exec-state.bats`, cwd worktree, exit 0, 12/12 ok, 2026-12-10T09:07:44Z)

---

## Claim 4: Rule 3, "Every answers-file line on main naming the ID (any case, each run of hyphens and non-ASCII bytes folded to one `-` …), and every line continuing one (up to a blank line or one starting with a question ID), reads ok. A bare `ID:` line reads nothing, so it declines."

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:177`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers GES_FILE_AWK under mawk with LC_ALL=C, including folding, continuation and fenced lines. It does not establish a word boundary: `FAQ-451` names Q-451 (probe 1), which only adds declines.
**Legibility-target:** for-orchestrator-synthesis

```awk
# scripts/lib/git-exec-state.sh:119, 154-156
function ges_ids(l) { l = toupper(l); gsub(/(-|[\200-\377])+/, "-", l); return l }
pend && (t ~ /^[ \t]*$/ || ges_ids(t) ~ /^Q-[0123456789]+/) { pend = 0 }
ges_names($0) { pend = 1 }
pend && !bad && !ges_ok($0) { bad = NR }
```

Probe 1 gave `ges_names` = 1 for U+2010, the soft hyphen (`\xc2\xad`), a mixed run `\xc2\xad-\xe2\x80\x94` and `Q--451`, and 0 for `Q-4512`. Bats test 7 passed: the bare `Q-001:` line, the continuation line, the fenced line and the soft hyphen each decline.

**Evidence:** `scripts/lib/git-exec-state.sh:149-157`, `test/scripts/git-exec-state.bats:161-189`, `logs/probe1.txt`, `logs/bats.txt`

---

## Claim 5: Rule 4, "The entry's unfenced hash lines (identical copies count once) carry the current hash"

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:178`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers H-record emission and the dedupe and compare in ges_baseline. It does not establish anything about hash lines outside the entry.
**Legibility-target:** for-orchestrator-synthesis

`!f && match($0, /Git exec state hash: [0-9a-f]+/) { … if (length(v) == 64) o[++n] = "H\t" v }` (`git-exec-state.sh:134`). Then `hs="$(sed -n 's/^H\t//p' <<<"$a" | sort -u)"` and the refusal `[[ "$hs" != *$'\n'* ]] || { ges_refuse "$1 carries more than one hash"; …` (`:232-234`), followed by `[[ "$h" == "$hs" ]]` (`:237`).

**Evidence:** `scripts/lib/git-exec-state.sh:134, 232-237`

---

## Claim 6: Design option A, "`git log -G` lists the non-merge commits whose diff adds or removes a `### ID` heading line (any filing adds one); the newest one that holds the entry while none of its parents does is the filing … A move in one commit (the archive step) is not a filing, because the parent holds the entry."

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:186, 191`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers -G's ERE match and the exclusion of merges under git 2.39, the parent test, and the one-commit archive move. It does not cover a filing made inside a merge's own conflict resolution (see Claim 25b). Nor does it cover a CRLF file whose heading is a bare `### Q-NNN\r`: `([[:blank:]]|$)` does not match before `\r`, so that filing is not a candidate.
**Legibility-target:** for-orchestrator-synthesis

`git log --no-textconv --no-ext-diff --format=%H -G"^### $GES_ID([[:blank:]]|\$)" "$MAIN_SHA" -- …` (`git-exec-state.sh:175`). In probe 2 an evil merge that added the heading was not listed by plain `-G` (`-G default lists: ` was empty) but was listed with `-m`, so merges are excluded by default. The bats test's last step (`git mv … questions-archive.md` in one commit, then `baseline written`) passed.

**Evidence:** `scripts/lib/git-exec-state.sh:174-183`, `test/scripts/git-exec-state.bats:156-159`, `logs/probe2.txt` (`timeout 60 bash probe2.txt`, cwd fc1, exit 0, 2026-12-10T09:08:44Z), `logs/bats.txt`

---

## Claim 7: "`LABEL_AWK` … is reverted … main's `ANSWER_AWK` stays as it was. `GES_SEEN_OPT`, `GES_SEEN_AWK` and `ges_objection` are gone"

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:197`
**Type:** Staleness
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the absence of the four symbols outside docs and that dev-cycle-read.sh's diff against main touches only comments and GATE_CODE. It does not establish anything about docs/ mentions.
**Legibility-target:** for-orchestrator-synthesis

`rg -n "LABEL_AWK|GES_SEEN|ges_objection" --glob '!docs/**' .` exited 1 with no matches (paraphrased — no quote available because the claim covers absence of code). The dev-cycle-read.sh hunks in `git diff refs/heads/main...HEAD` are the GATE_CODE line and two comment blocks, and none is in ANSWER_AWK's body (paraphrased — no quote available because the claim covers absence of a change).

**Evidence:** `scripts/lib/dev-cycle-read.sh:1059-1064, 1163-1164, 1370-1371`

---

## Claim 8: "Status line: normalised on both sides, so an entry filed already ANSWERED reports 'no line added' … An odd questions file at the filing commit (a fence never closed, a CR inside a line, the entry's heading quoted in a fence) refuses, as main's does … A CRLF file is read, its line-end CRs dropped"

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:198-199`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the outcome of each named odd case through ges_entry → ges_filed. It does not establish that the "quoted" test at the filing commit has the same scope as main's (see Claim 21b).
**Legibility-target:** for-orchestrator-synthesis

`{ sub(/\r$/, ""); f = fence($0) }` (`git-exec-state.sh:128`) drops a line-end CR before FENCE_AWK, which refuses one left inside the line (`if (index(l, "\r")) { refuse("cr"); …`, `dev-cycle-read.sh:306`). `ges_entry` refuses `odd`, `unbalanced`, `dup` and `quoted` (`git-exec-state.sh:165`). The bats test case "filed already answered … declined: no line added" and the case "quoted at the filing commit … (quoted)" both passed.

**Evidence:** `scripts/lib/git-exec-state.sh:128-135, 160-166`, `test/scripts/git-exec-state.bats:140-155`, `logs/bats.txt`

---

## Claim 9: Residuals, among them "A filed line removed from the entry adds nothing", "An ID that differs only in its digits' script … or with a leading zero, is not read in answers files (`check_answer` does not read them either)" and "An answers file's `seen` reads `unrecognized` to `--check-answer`, so the cycle leaves the entry open and no baseline follows"

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:203-209`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the code paths behind each residual. It does not establish the cycle's runtime behaviour beyond what skills/dev-cycle/SKILL.md:1010-1012 instructs.
**Legibility-target:** for-orchestrator-synthesis

Deletions add nothing because only current lines with `c[k] == 0` are tested (`git-exec-state.sh:144-146`). Full-width digits are non-ASCII bytes, which `ges_ids` folds to `-`, so `Q-[0-9]+` cannot match them, and `Q-0451` matches as itself, not `Q-451` (`:119-120`). ANSWERS_FILE_AWK's `match(t, /^Q-[0123456789]+:/)` does the same (`dev-cycle-read.sh`, ANSWERS_FILE_AWK). OPTION_AWK reads `seen` as `unrecognized` (`if (!match(s, /^(1|2|3|keep|drop|done)/)) return "unrecognized"`). The skill keeps an unrecognized file answer open (`An \`unrecognized\` answer (prose or a [4]) … stay open`, SKILL.md:1011-1012). An open entry with a file line prints `unrecognized ID from SRC`, which ges_baseline refuses (`"open $1"|*" $1 from "*) ges_refuse …`, `git-exec-state.sh:210`).

**Evidence:** `scripts/lib/git-exec-state.sh:119-120, 144-146, 210`, `scripts/lib/dev-cycle-read.sh:1173-1186, 1488`, `skills/dev-cycle/SKILL.md:1010-1013`

---

## Claim 10: "697 code lines against main at 3797b4fa (`git diff --numstat refs/heads/main -- . ':!docs'`), under the ~800 limit; 699 at 82c52102"

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:215`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers added plus deleted lines, the metric that reproduces both numbers: 697 at 3797b4fa against main 4d7dacc0, and 699 for 82c52102 against its own merge base e9e38cce (the same as c0072034 against 4d7dacc0). It does not establish which metric the ~800 limit names.
**Legibility-target:** for-orchestrator-synthesis

Quoted from size.txt: `git diff --numstat 4d7dacc0 3797b4fa -- . :!docs : add=636 add+del=697` and `mb..82c52102 add+del excl docs: 699`. refs/heads/main is still 4d7dacc0.

**Evidence:** `logs/size.txt` (bash loop over `git diff --numstat`, cwd worktree, exit 0, 2026-12-10T09:09:17Z and 09:09:25Z)

---

## Claim 11: "Failure-pattern grep: `rg -n '^- \*\*FP-' docs/failure-patterns.md | rg -i '…'` matched 33 lines; FP-033 (a substring denylist misses its subject) and FP-197 (an answers-file parser passed over lines it did not model)"

**Location:** `docs/working/research-2026-12-09-git-exec-state-accept-rule.md:7`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the count and that both FP entries exist with the cited subjects. It does not establish the "None needs a new entry" judgment.
**Legibility-target:** for-orchestrator-synthesis

The command piped to `wc -l` printed `33`. The two entries read `- **FP-033** 2026-07-21 symptom:substring-denylist-misses-pathlib-pickle-getattr` and `- **FP-197** 2026-11-26 symptom:answers-file-parser-passed-over-any-line…` (`docs/failure-patterns.md:175, 339`).

**Evidence:** `logs/fpgrep.txt` (cwd worktree, exit 0, 2026-12-10T09:09:00Z), `docs/failure-patterns.md:175, 339`

---

## Claim 12: "This dispatch changes neither `devcontainer-config/install.sh` nor `cc-exit-scan.sh` beyond the copy from 82c52102 (commit c0072034, both trailers)"

**Location:** `docs/working/research-2026-12-09-git-exec-state-accept-rule.md:15`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the content diff and the trailers' presence. It does not establish the truth of the trailers' own "no" reasons.
**Legibility-target:** for-orchestrator-synthesis

`git diff --stat c0072034 HEAD -- devcontainer-config/` printed nothing. c0072034's message carries `Live-verified: no — …` and `Host-tool-tested: no — …`.

**Evidence:** `devcontainer-config/install.sh`, `devcontainer-config/cc-exit-scan.sh`, commit c0072034

---

## Claim 13: Pre-mortem items 1-5, "(tested: the twelve in-entry A19 shapes, a table row, `seen, but revert it`)", "(tested)", "(tested with the Needs line's route word)", "(tested: a heading quoted in a fence at the filing commit); a re-filing with an answer already in it adds nothing and declines (tested)", and for answers files "fenced or not (tested); a fault in that read refuses, whatever its exit status"

**Location:** `docs/working/research-2026-12-09-git-exec-state-accept-rule.md:17-21`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the presence of each named test and that each passes. The table row is one of the twelve A19 shapes, not an extra one. "whatever its exit status" is not marked tested in the doc and is verified here by probe 5. This does not establish coverage of the row-17 OPEN path (Claim 2).
**Legibility-target:** for-orchestrator-synthesis

The bats loop holds all twelve A19 in-entry shapes listed in the predecessor rubric's A19 row (`docs/reviews/code-review-rubric-2026-12-09-feat-git-exec-state-c2.md:36`): `'1. **Answer:** [2]' '#### Answer: [2]' '**Reply:** [2]' 'No, revert this.'` … `'| Answer | [2] |' '- [ ] Answer: [2]' '**Answer** [2]' 'Answered on 12-9: [2]' '**Answers:** [2]' '**Owner answer:** [2]' '~~Answer: [2]~~' '- **Answering "x" (date):** [2]'` (`git-exec-state.bats:127-130`). The loop also holds `'seen, but revert it'`. The other tests named are `echo 'Hold on: [2]' >> …; git commit -q -am obj` (:146), `sed -i 's/fyi/judgment/'` (:149), the quoted-in-fence filing (:151-155), the pre-answered re-filing (:140-143) and the fenced answers-file line (:178). Probe 5 stubbed `ges_files` to exit 1, to `kill -9 $BASHPID` and to exit 0 with no output. All three refused: `refuse baseline: the owner's answers files could not be read: partial (exit 1)`, `… (exit 137)`, `… (exit 0)`.

**Evidence:** `test/scripts/git-exec-state.bats:124-189`, `logs/bats.txt`, `fc1/probe5.txt`, `logs/probe5.txt` (cwd fc1/r4, `timeout 300 bash probe5.txt`, exit 0, 2026-12-10T09:10:56Z)

---

## Claim 14: "`--git-exec-baseline` write section 7c's baseline (lib/git-exec-state.sh; its only write) once Q-NNN is ANSWERED seen, [1] or keep on the default branch with the current hash"

**Location:** `scripts/dev-cycle.sh:91`
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the "ANSWERED" precondition. It does not establish anything wrong with "its only write" or the output lines at :92, which match ges_baseline's four outcomes.
**Legibility-target:** for-author

This has the same root cause as Claim 2. Probe 4 wrote the baseline while the entry's line read `**Status:** OPEN`, because check_answer's row 17 (two answers files, `keep` and `unrecognized`) goes on to the reading: `baseline: baseline written: e54180e9…`. The help text should say "ANSWERED, or read differently by two answers files".

**Evidence:** `scripts/dev-cycle.sh:91-92`, `scripts/lib/git-exec-state.sh:207-213`, `logs/probe4.txt`

---

## Claim 15: "lib/git-exec-state.sh's GES_ENTRY_AWK copies the heading rule, entry end and the 'quoted' refusal, and its GES_ADDED_AWK the Status field: change them with these."

**Location:** `scripts/lib/dev-cycle-read.sh:1163-1164`
**Type:** Architectural
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the heading rule (identical), entry end (identical), the Status field (GES_ADDED_AWK keys on `**Status:** ANSWERED` at the end of the Needs line) and the "quoted" refusal, which differs. It does not establish whether the difference matters on main, where check_answer's broader refusal runs first.
**Legibility-target:** for-author

ANSWER_AWK refuses any fenced line `/^### Q-[0123456789]+ /`, for any ID and with a trailing space required (`dev-cycle-read.sh:1195`, `infence && /^### Q-[0123456789]+ / { if (!qline) qline = NR; …`). GES_ENTRY_AWK refuses only this ID's heading, and also a bare `### Q-001`: `f && substr($0, 1, 4) == "### " && ((h = substr($0, 5)) == id || index(h, id " ") == 1 || index(h, id "\t") == 1) { quoted = 1 }` (`git-exec-state.sh:129`). Probe 3 shows both directions. A fenced `### Q-002 · y` gives `GES: E  ANSWER: quoted 7`, and a fenced bare `### Q-001` gives `GES: quoted  ANSWER: open`. A precise version would say "a narrowed copy of the 'quoted' refusal (ID's heading only)".

**Evidence:** `scripts/lib/dev-cycle-read.sh:1187-1226`, `scripts/lib/git-exec-state.sh:127-135`, `fc1/probe3.txt`, `logs/probe3.txt` (cwd fc1/r3, `timeout 120 bash probe3.txt`, exit 0, 2026-12-10T09:10:16Z)

---

## Claim 16: "lib/git-exec-state.sh's ges_baseline matches rows 17 to 19 by their wording (a reworded row refuses there; git-exec-state.bats holds rows 17 and 19)."

**Location:** `scripts/lib/dev-cycle-read.sh:1370-1371`
**Type:** Architectural / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the wording match for rows 17, 18 and 19 and the refusal by the `*)` fallback. Row 19 is held only implicitly: the test asserts the downstream decline, not check_answer's line. Row 18 has no test here.
**Legibility-target:** for-orchestrator-synthesis

The patterns `"skip $1: its entry in docs/working/questions"*" reads "*" but docs/human-author/answers-"*` and `"skip $1: docs/human-author/answers-"*" reads "*" but docs/human-author/answers-"*" reads "*` fall through to `*) … ges_refuse` (`git-exec-state.sh:211-213`). Row 17 is asserted outright (`[[ "$output" == "skip Q-001: docs/human-author/answers-"*" reads "*" but docs/human-author/answers-"* ]]`, bats:183). Row 19 is what `obj 'Q-001: [2]' 1` (bats:167) passes through: probe 3 printed `skip Q-001: its entry in docs/working/questions.md reads unrecognized but docs/human-author/answers-12-9-26.txt:1 reads drop` for that set-up, and the test's expected `declined:` is reachable only past the case.

**Evidence:** `scripts/lib/git-exec-state.sh:207-213`, `test/scripts/git-exec-state.bats:167, 181-184`, `logs/probe3.txt`

---

## Claim 17: "0 when a plain cycle record (rawfile: the reader lib) holds a hash line."

**Location:** `scripts/lib/git-exec-state.sh:107`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers ges_recorded. It does not establish rawfile's behaviour when ROOT_REAL is unset (rawfile then fails, so the function returns 1).
**Legibility-target:** for-orchestrator-synthesis

`ges_recorded() { local f; for f in docs/working/cycles/cycle-*.md; do rawfile "$f" && grep -qE "$GES_HASHLINE [0-9a-f]{64}([^0-9a-f]|\$)" -- "$f" && return 0; done; return 1; }` (`:108`). rawfile requires `realpath -e` to equal `$ROOT_REAL/$1` (`dev-cycle-read.sh:162`).

**Evidence:** `scripts/lib/git-exec-state.sh:107-108`, `scripts/lib/dev-cycle-read.sh:162`

---

## Claim 18: "a line reads ok (ges_ok) when, after blanks, an optional '- ' and an optional 'ID:' (any case), and without a trailing '(from docs/human-author/answers-...:N)' (how the cycle closes an entry an answers file answered; that file line is read too), all that is left is seen, [1] or keep (any case); anything else, 'seen, but revert it' or a bare 'No.' included, does not."

**Location:** `scripts/lib/git-exec-state.sh:109-112`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers ges_ok and the cycle's close-line shape. Blanks between `- ` and the ID are not stripped (that case declines, failing closed). It does not establish that `from` is matched case-sensitively (probe 1: `FROM` reads 0), which the comment does not claim either way.
**Legibility-target:** for-orchestrator-synthesis

The code is quoted under Claim 3. The cycle's close is built as `r="$1: [$n] (from ${raw#"$r from "})"` (`scripts/build-loop.sh:3062`), and the skill writes it as `Q-NNN: [N] (from PATH:LINE)` (SKILL.md:1010). The file line is read by ges_files (Claim 26). Probe 1 rows: `1 … Q-451: keep (from docs/human-author/answers-x:12)`, `0 … seen, but revert it`, `0 … No.`

**Evidence:** `scripts/lib/git-exec-state.sh:115-118`, `scripts/build-loop.sh:3048-3062`, `skills/dev-cycle/SKILL.md:1008-1011`, `logs/probe1.txt`

---

## Claim 19: "ges_names: the line names ID, in any case, each run of hyphens and non-ASCII bytes (a Unicode hyphen, a soft hyphen) read as one '-'."

**Location:** `scripts/lib/git-exec-state.sh:112-113`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers mawk under LC_ALL=C (every caller sets it: `main_file`'s `env LC_ALL=C awk`, `dev-cycle-read.sh:613`). It does not establish behaviour under a UTF-8 locale awk, and the comment does not imply a word boundary (`FAQ-451` names Q-451).
**Legibility-target:** for-orchestrator-synthesis

`gsub(/(-|[\200-\377])+/, "-", l)` (`:119`). Probe 1: `Q\xe2\x80\x90451`, `Q\xc2\xad451`, `Q\xc2\xad-\xe2\x80\x94451` and `Q--451` all give names=1, and `Q-4512` gives 0.

**Evidence:** `scripts/lib/git-exec-state.sh:119-120`, `logs/probe1.txt`

---

## Claim 20: GES_ENTRY_AWK output contract, "'L<TAB>NR<TAB>LINE' per line, fenced ones too, and 'H<TAB>HASH' per unfenced hash line, after an 'E' line; else 'odd ...', 'unbalanced N' (the whole file is refused, entry or not) … or 'dup' (two entries); nothing when FILE holds no entry ID."

**Location:** `scripts/lib/git-exec-state.sh:122-125`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the END block's priority order and the L/H emission. "the whole file is refused" holds through every caller: ges_entry returns 1, and in ges_filed one odd questions file at any candidate commit refuses the whole baseline. It does not establish that HASH appears only once per line (only the first match is taken).
**Legibility-target:** for-orchestrator-synthesis

```awk
# scripts/lib/git-exec-state.sh:133-135
{ o[++n] = "L\t" NR "\t" $0 }
!f && match($0, /Git exec state hash: [0-9a-f]+/) { v = substr($0, RSTART + 21, RLENGTH - 21); if (length(v) == 64) o[++n] = "H\t" v }
END { if (odd) print "odd " odd " " oddwhy; else if (infence) print "unbalanced " fline; else if (quoted) print "quoted"; else if (heads > 1) print "dup"; else if (heads) { print "E"; for (i = 1; i <= n; i++) print o[i] } }'
```

Probe 3 printed `E` for a file holding the entry. The bats "unbalanced" answers-file case and the quoted case passed.

**Evidence:** `scripts/lib/git-exec-state.sh:127-135, 160-166`, `logs/probe3.txt`, `logs/bats.txt`

---

## Claim 21a: "Entry ID's body (after FENCE_AWK; the heading rule and entry end copied from ANSWER_AWK …)"

**Location:** `scripts/lib/git-exec-state.sh:122`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the heading predicate and the `#`/`##`/other-`###` entry end. It does not cover the "quoted" part (21b).
**Legibility-target:** for-orchestrator-synthesis

ANSWER_AWK: `return h == id || index(h, id " ") == 1 || index(h, id "\t") == 1` and `/^(#|##|###) / { inside = 0; next }` (`dev-cycle-read.sh:1189-1199`). GES: the same predicate at `git-exec-state.sh:130`, and `!f && /^(#|##) / { inside = 0; next }` (`:131`), where any other `### ` heading sets `inside` to 0 at :130.

**Evidence:** `scripts/lib/dev-cycle-read.sh:1187-1200`, `scripts/lib/git-exec-state.sh:128-132`

---

## Claim 21b: "…its 'quoted' refusal too … 'quoted' (ID's heading inside a fence)"

**Location:** `scripts/lib/git-exec-state.sh:122-124`
**Type:** Architectural
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the difference between the copy and the original. The parenthetical "(ID's heading inside a fence)" states the copy's real scope correctly. Only the word "copied" overstates it. This does not establish any accept or refuse difference on main, where check_answer runs ANSWER_AWK's broader refusal first.
**Legibility-target:** for-author

The evidence is as under Claim 15 (probe 3): fenced `### Q-002 · y` gives `GES: E  ANSWER: quoted 7`, and fenced bare `### Q-001` gives `GES: quoted  ANSWER: open`. A precise version would read "a narrowed copy of its 'quoted' refusal (this ID's heading only, a bare heading included)".

**Evidence:** `scripts/lib/git-exec-state.sh:129`, `scripts/lib/dev-cycle-read.sh:1195`, `logs/probe3.txt`

---

## Claim 22: "Over the filed entry's L records, then the current one's: 'ok' when a non-blank line was added (beyond the filed copies of it) and every such line reads ok; the first that does not, as its line number; nothing when none was added. A Needs line's Status ANSWERED reads as OPEN on both sides, so marking the entry answered adds no line."

**Location:** `scripts/lib/git-exec-state.sh:136-138`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers GES_ADDED_AWK with the filed file first (the caller passes `"$2/filed" "$2/cur"`, `:225`). The OPEN normalisation assumes the filed Needs line ends `**Status:** OPEN`, and any other filed wording counts the Needs line as added, which declines. It does not establish anything about blank-only differences beyond skipping them.
**Legibility-target:** for-orchestrator-synthesis

```awk
# scripts/lib/git-exec-state.sh:141-148
$1 != "L" { next }
{ t = $0; sub(/^[^\t]*\t[^\t]*\t/, "", t); k = t; if (k ~ /^\*\*Needs:\*\* .*\*\*Status:\*\* ANSWERED[ \t]*$/) sub(/ANSWERED[ \t]*$/, "OPEN", k) }
FNR == NR { c[k]++; next }
c[k] > 0 { c[k]--; next }
t ~ /^[ \t]*$/ { next }
!ges_ok(t) { print $2; bad = 1; exit }
{ ok = 1 }
END { if (!bad && ok) print "ok" }'
```

The bats decline lines name `questions.md:8`, `:7` and `:4`, which are the current file's line numbers. Every test passed.

**Evidence:** `scripts/lib/git-exec-state.sh:140-148, 224-228`, `logs/bats.txt`

---

## Claim 23: "One answers file: the first line that names ID (ges_names), or continues one (the next lines up to a blank one or one starting with a question ID), and does not read ok, as its line number; fenced lines too. Nothing when there is none."

**Location:** `scripts/lib/git-exec-state.sh:149-150`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers GES_FILE_AWK. The comment leaves out its refusal outputs (`odd …`, `unbalanced N`, which main_file turns into FILE_WHY and ges_files into exit 2), and those paths do refuse. It does not establish reads of files that isanswers excludes.
**Legibility-target:** for-orchestrator-synthesis

The code is quoted under Claim 4, and the END block is `END { if (odd) print "odd " odd " " oddwhy; else if (infence) print "unbalanced " fline; else if (bad) print bad }` (`:157`). Bats test 7 passed: continuation `:2`, fenced `:2`, and "another question's answer below it ends the continuation".

**Evidence:** `scripts/lib/git-exec-state.sh:152-157`, `scripts/lib/dev-cycle-read.sh:602-618`, `logs/bats.txt`

---

## Claim 24: "ges_entry COMMIT FILE: entry GES_ID's records … into GES_OUT (none for an absent file); 1 with GES_WHY when it cannot be read." / "ges_at COMMIT: entry GES_ID's records in either questions file at COMMIT into GES_OUT, empty when neither holds it."

**Location:** `scripts/lib/git-exec-state.sh:158-159, 167`
**Type:** Behavioral / Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the regular-blob gate, the read failure (pipefail is set by dev-cycle.sh's `set -euo pipefail` and inherited by ges_run's subshell) and the refusal of odd output. In ges_at, an odd questions.md refuses even when the entry sits in the archive.
**Legibility-target:** for-orchestrator-synthesis

`[[ -n "$m" ]] || return 0` for an absent file, `[[ "$m" == 100644\ blob\ * || "$m" == 100755\ blob\ * ]] || { GES_WHY="$2 is not a regular file …"; return 1; }`, and the odd/unbalanced/dup/quoted refusal (`:161-165`). ges_at: `ges_entry "$1" "$f" || return 1; [[ -z "$GES_OUT" ]] || return 0; done;` (`:168-169`).

**Evidence:** `scripts/lib/git-exec-state.sh:160-169`, `scripts/dev-cycle.sh:115`

---

## Claim 25a: "ges_filed: the entry as filed … as the newest commit reachable from main that holds it while none of its parents does holds it. Candidates: git log -G, the non-merge commits whose diff adds or removes a '### ID' heading line (a filing adds one; merges are not listed …). 1 with GES_WHY when no commit files it or a read fails. So an entry re-filed, or moved in two commits, counts from its newest filing."

**Location:** `scripts/lib/git-exec-state.sh:170-173`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the candidate list, the parent test, the newest-first order (git log's default order) and both failure exits. It does not cover the evil-merge or CRLF-bare-heading filings (25b and Claim 6).
**Legibility-target:** for-orchestrator-synthesis

The command is quoted under Claim 6. The loop is `for p in $ps ""; do [[ -n "$p" ]] || { GES_OUT="$f"; return 0; }; ges_at "$p" || return 1; [[ -z "$GES_OUT" ]] || break; done` (`:180`), and the fall-through is `GES_WHY="no commit on the default branch files $GES_ID"; return 1` (`:182`). Probe 2 shows plain `-G` lists no merge. The bats re-filing and one-commit archive cases passed.

**Evidence:** `scripts/lib/git-exec-state.sh:174-183`, `logs/probe2.txt`, `logs/bats.txt`

---

## Claim 25b: "(… merges are not listed, and add no line of their own)"

**Location:** `scripts/lib/git-exec-state.sh:172`
**Type:** Invariant
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Holds for any merge whose result takes each line from a parent. It does not hold for a conflict resolution that writes the heading itself. This does not establish how often the cycle's merges resolve conflicts in the questions files.
**Legibility-target:** for-author

Probe 2 merged two branches that conflicted in questions.md and resolved the conflict by writing a new entry `### Q-001 · x`. That merge does add a line of its own: `git log -m -G…` lists `evil merge`, while the default `-G` lists nothing. `ges_filed` then printed `ges_filed rc=1 WHY=no commit on the default branch files Q-001`. That outcome is a refusal, so it fails closed. If an earlier non-merge filing of the same ID exists, ges_filed would instead count from that older filing (paraphrased — no quote available because this follows from the loop at :177-181 skipping a merge it never lists; not run). A precise version would read "merges are not listed; a merge adds no line of its own unless its conflict resolution writes one, which then refuses".

**Evidence:** `scripts/lib/git-exec-state.sh:175-182`, `fc1/probe2.txt`, `logs/probe2.txt` (cwd fc1, `timeout 60 bash probe2.txt`, exit 0, 2026-12-10T09:08:44Z)

---

## Claim 26: "ges_files ID: the first answers-file line on main GES_FILE_AWK flags, as 'PATH:LINE', or 'none' (exit 0); any other exit is a fault (2 printing why; a death in the subshell too). Every answers file, no Opened: window: a line can only decline."

**Location:** `scripts/lib/git-exec-state.sh:184-185`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers ges_files' outputs and ges_baseline's handling of exit 1, exit 137 and empty output at exit 0, all of which refuse. It does not establish an ordering of answers files beyond ls-tree's.
**Legibility-target:** for-orchestrator-synthesis

The caller's guard is `l="$(ges_files "$1")" && rc=0 || rc=$?` followed by `[[ "$rc" -eq 0 && -n "$l" ]] || { ges_refuse …` (`:229-230`). Every answers-NAME file of mode 100644 is read with no date filter: `isanswers "$p" "${e%% *}" || continue` (`:191`). Probe 5 printed `exit1: refuse … (exit 1)`, `kill9: refuse … (exit 137)` and `empty0: refuse … (exit 0)`. With the real ges_files on a clean `[1]` file, the output was `real: baseline written: …`.

**Evidence:** `scripts/lib/git-exec-state.sh:186-196, 229-231`, `logs/probe5.txt`

---

## Claim 27a: "ges_baseline ID DIR: write the baseline only when entry ID is ANSWERED on main's commit"

**Location:** `scripts/lib/git-exec-state.sh:197`
**Type:** Invariant
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the row-17 path for an OPEN entry. It does not establish any accept over an objecting line: every line the rule reads must still say seen, [1] or keep.
**Legibility-target:** for-author

This has the same evidence as Claim 2. The row-17 case at `:212` admits an OPEN entry, and probe 4 wrote the baseline with `**Status:** OPEN` on main. Either the comment should name the row-17 path, or `ges_baseline` should check that the entry is ANSWERED itself.

**Evidence:** `scripts/lib/git-exec-state.sh:207-213`, `logs/probe4.txt`

---

## Claim 27b: "(check_answer refuses a malformed or duplicated entry, or an unreadable answers file in its window) … so does every answers-file line naming ID (GES_FILE_AWK), and its hash lines (identical copies count once) carry the current hash. check_answer's conflict rows (17 to 19: two sources reading different options) go on to that reading. One line, exit 0: written, changed again, declined (revert or explain), or refuse (a fault, or an entry not ready)."

**Location:** `scripts/lib/git-exec-state.sh:197-202`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the remaining conditions and the one-line, exit-0 contract, whose every branch is an `echo` followed by `return`. ges_run adds a second line only on a death. This does not cover the ANSWERED precondition (27a).
**Legibility-target:** for-orchestrator-synthesis

The case arms are quoted under Claims 2 and 16. The hash checks are at `:232-237`. The write is `{ echo "$GES_HDR"; cat -- "$2/now"; } > "$t" && mv -f -- "$t" "$b"` (`:239`). The bats tests for refuse, changed again and written passed.

**Evidence:** `scripts/lib/git-exec-state.sh:203-241`, `logs/bats.txt`

---

## Claim 28: "ges_run FUNCTION ARG: … both return 0, so non-zero is a death (set -u): NOT checked."

**Location:** `scripts/lib/git-exec-state.sh:242`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers every return path of ges_section and ges_baseline, each of which is an `echo` and then `return`. It does not establish what a death prints before it.
**Legibility-target:** for-orchestrator-synthesis

`( export TMPDIR="$d"; "$1" "$2" "$d" ) || rc=$?; rm -rf -- "$d"` and `[[ "$rc" -eq 0 ]] || echo "$w the check stopped before it finished (exit $rc)"` (`:244-245`). The returns in ges_section are all `return 0`, and each one in ges_baseline follows an `echo` (paraphrased — no quote available because the claim covers every return path across two functions at :81-106 and :205-241).

**Evidence:** `scripts/lib/git-exec-state.sh:81-106, 205-245`

---

## Claim 29: "file one `you: fyi` entry … with the hash line on its own line outside any fence (the baseline mode reads no fenced hash line) … The baseline mode accepts only when every non-blank line added to the entry since the commit that filed it reads `seen`, `[1]` or `keep` (optionally after `- ` and `Q-NNN:`, or before the `(from PATH:LINE)` of a file answer's close), and so does every answers-file line naming the ID or continuing one … (an answers file's `seen` stays open, as any unrecognized file answer does)"

**Location:** `skills/dev-cycle/SKILL.md:447`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the fenced-hash rule, the accept grammar and why an answers file's `seen` stays open. `(from PATH:LINE)` stands for the gate's `docs/human-author/answers-…` paths only. The sentence leaves out the at-least-one-added-line condition, but it states a necessary condition, not a sufficient one. This does not cover the line-446 trigger "is ANSWERED on main" (see Claim 27a for the code's actual gate).
**Legibility-target:** for-orchestrator-synthesis

The fenced-hash rule is `!f && match($0, /Git exec state hash: …/)` (`git-exec-state.sh:134`). The grammar is quoted under Claim 3. An answers-file `seen` reads `unrecognized` (OPTION_AWK). `--file-answered` accepts only `"$i: [N] (from PATH:LINE)" (N 1, 2 or 3)` (`scripts/build-loop.sh:3120`). The skill keeps unrecognized file answers open (SKILL.md:1011-1012), and an open entry is refused at `git-exec-state.sh:210`. The bats tests passed.

**Evidence:** `skills/dev-cycle/SKILL.md:446-447, 1008-1013`, `scripts/build-loop.sh:3048-3062, 3120`, `scripts/lib/git-exec-state.sh:134, 210`, `logs/bats.txt`

---

## Claim 30: "So a day's file holds iterations past UTC midnight (before it, east of UTC), because the file takes the local date and the branch name UTC"

**Location:** `skills/dev-cycle/SKILL.md:1268-1269`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers consistency with the skill's own naming rules and dev-cycle.sh's TODAY. It does not establish that the cycle actually names branches in UTC at runtime (an agent instruction, not code).
**Legibility-target:** for-orchestrator-synthesis

The record is "dated as the digest dates (`date +%F`, local time; the branch name's DATE-HHMM is UTC)" (SKILL.md:1262-1263), and the branch is named "(UTC time; a name taken: the next minute)" (:417). dev-cycle.sh has `TODAY="${DEV_CYCLE_TODAY:-$(date +%F)}"` (`scripts/dev-cycle.sh:165`). West of UTC, a local day runs past UTC midnight. East of UTC, it starts before UTC midnight. Both directions are now stated, which resolves pass 1's A9 "west only".

**Evidence:** `skills/dev-cycle/SKILL.md:417, 1262-1269`, `scripts/dev-cycle.sh:165`

---

## Claim 31: Commit 3797b4fa, "The filing commit is the newest commit on the default branch that holds the entry while none of its parents does (git log -S on the heading)."

**Location:** commit 3797b4fa (message body)
**Type:** Reference
**Verdict:** Stale
**Confidence:** High
**Verification mode:** static
**Scope:** The claim was true of 3797b4fa's own code. This verdict does not judge the commit, whose message cannot be edited; it records that HEAD differs.
**Legibility-target:** for-author

At 3797b4fa: `-S"### $GES_ID"` (`git show 3797b4fa:scripts/lib/git-exec-state.sh`, line 170). At HEAD: `-G"^### $GES_ID([[:blank:]]|\$)"` (`scripts/lib/git-exec-state.sh:175`). e898d91d's message records the change ("Filing commits: git log -G on the heading line, not -S").

**Evidence:** `scripts/lib/git-exec-state.sh:175`, commit 3797b4fa, commit e898d91d

---

## Claim 32: Commit 3797b4fa, "Tests: every A19 example, 'seen, but revert it', an earlier-commit objection, a rewritten filed line, archive moves."

**Location:** commit 3797b4fa (message body)
**Type:** Reference
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** static
**Scope:** Covers "every A19 example". The other four items are present at 3797b4fa. This is pass 1's A6, acknowledged in e898d91d's Notes as uneditable history; it is listed here for completeness, not as a new finding.
**Legibility-target:** for-author

The 3797b4fa loop is `'1. **Answer:** [2]' '#### Answer: [2]' '**Reply:** [2]' 'No, revert this.' $'Q\xe2\x80\x91001: [2]' 'seen, but revert it' 'Q-001: seen, but revert it' … '| Answer | [2] |'` (`git show 3797b4fa:test/scripts/git-exec-state.bats`, lines 127-128). That covers 5 of the 12 in-entry A19 shapes, and e898d91d added the other seven. This resembles the logged "count claimed in commit message" patterns but is not a fabrication.

**Evidence:** commit 3797b4fa `test/scripts/git-exec-state.bats:127-128`, commit e898d91d diff

---

## Claim 33: Commit 3797b4fa, "Size: 694 code lines against main"

**Location:** commit 3797b4fa (message body)
**Type:** Configuration
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the number under the doc's own metric (`git diff --numstat` added plus deleted, excluding docs, against 4d7dacc0). This is pass 1's A9, already corrected in the research doc (Claim 10); the message itself cannot be edited.
**Legibility-target:** for-author

The size.txt line is `git diff --numstat 4d7dacc0 3797b4fa -- . :!docs : add=636 add+del=697`. No metric over that diff gives 694: added lines are 636, added plus deleted are 697, and net is 575.

**Evidence:** `logs/size.txt`

---

## Claim 34: Commit e898d91d, "Size: 723 code lines against main"; "Tests: the seven untested A19 shapes, a soft hyphen, a file answer's close, check_answer's row 17, a quoted heading at the filing commit"; "A1: ges_files prints 'none' when no line objects; any other result or exit status, a death in its subshell included, refuses."; "A7: the entry reader refuses the entry's heading quoted in a fence (ANSWER_AWK's 'quoted')"

**Location:** commit e898d91d (message body)
**Type:** Reference / Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the size (723, add+del), each named test in e898d91d's bats diff, and A1 under the three probe-5 faults. A7's "(ANSWER_AWK's 'quoted')" carries the same narrowing as Claim 21b; the scope is named there, not re-verdicted. "Any other result … refuses" was run for an empty result. A non-empty, non-`none` result at exit 0 declines instead of refusing, but ges_files cannot print one.
**Legibility-target:** for-orchestrator-synthesis

The size.txt line is `git diff --numstat 4d7dacc0 e898d91d -- . :!docs : add=662 add+del=723`. e898d91d's test diff adds `'- [ ] Answer: [2]' '**Answer** [2]' 'Answered on 12-9: [2]' '**Answers:** [2]' '**Owner answer:** [2]' '~~Answer: [2]~~' '- **Answering "x" (date):** [2]'` (seven shapes). It also adds `obj $'Q\xc2\xad001: [2]' 1`, the close `ans 'Q-001: [1] (from docs/human-author/answers-12-9-26.txt:1)'`, the row-17 `--check-answer` assertion and the quoted-at-filing case. Probe 5 confirms A1.

**Evidence:** `logs/size.txt`, `logs/probe5.txt`, commit e898d91d `test/scripts/git-exec-state.bats`

---

## Claims Requiring Attention

### Incorrect
- **Claim 2** (`docs/working/research-2026-12-07-git-exec-state-c2.md:175`): rule 1 says the entry is ANSWERED, but check_answer's row 17 (two answers files disagreeing) fires for an OPEN entry too, and ges_baseline wrote the baseline with Status OPEN (probe 4). Either check the Status in ges_baseline or state the row-17 path.
- **Claim 14** (`scripts/dev-cycle.sh:91`): "once Q-NNN is ANSWERED" has the same row-17 gap.
- **Claim 27a** (`scripts/lib/git-exec-state.sh:197`): "only when entry ID is ANSWERED on main's commit" has the same row-17 gap.
- **Claim 32** (commit 3797b4fa): "every A19 example". That commit tested 5 of 12. Known as A6 and fixed in tests by e898d91d; the history cannot be edited.
- **Claim 33** (commit 3797b4fa): "Size: 694" should be 697. Known as A9 and corrected in the research doc; the history cannot be edited.

### Stale
- **Claim 31** (commit 3797b4fa): "git log -S on the heading". HEAD uses `-G` (e898d91d).

### Mostly Accurate
- **Claim 15** (`scripts/lib/dev-cycle-read.sh:1163-1164`): GES_ENTRY_AWK's "quoted" is a narrowed copy (this ID only, a bare heading included), not a copy of ANSWER_AWK's any-ID refusal.
- **Claim 21b** (`scripts/lib/git-exec-state.sh:122`): the same "copied … quoted refusal too" narrowing as Claim 15.
- **Claim 25b** (`scripts/lib/git-exec-state.sh:172`): "merges … add no line of their own" fails for a conflict resolution that writes the heading. That filing is never a candidate, so ges_filed refuses, or counts from an older filing if one exists.

### Unverifiable
- None.

## Goal-Alignment Note
- Success criterion (restated verbatim): a code-fact-check report saved at the output path below (first line "Commit: 01a51fe6"), structured per the skill, every claim tagged with Legibility-target, ending with the Goal-Alignment Note.
- Answered: yes. All five priority groups were checked, 13 claims by execution (bats 12/12, five probes, the grep and size recounts).
- Out of scope: cc-exit-scan.sh, GES_PERL and the ges_section comments (lines 1-106), which were carried over unchanged from 82c52102 and lie outside the priority range. Also code quality, per the skill's non-goals.
- Escalate: the row-17 OPEN-entry path (Claims 2, 14, 27a). It is a doc-versus-code mismatch on a stated precondition of the accept rule, not an accept over an objection; the orchestrator decides between a code check and a wording fix.
- Decisions I made: verdicted the two known 3797b4fa message errors (A6, A9) as Incorrect for completeness while marking them known and uneditable; counted "size" as added plus deleted, the only metric that reproduces both 697 and 723.
