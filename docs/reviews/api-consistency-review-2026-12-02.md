Commit: aa43fe31

# API Consistency Review — feat/runtime-log-trigger-route (loop pass 1)

**Scope:** `git diff de858aa0...HEAD` (reviewed HEAD aa43fe31): scripts/lib/runtime-log.sh (new), scripts/dev-cycle.sh (header and section 2), skills/dev-cycle/SKILL.md (step 2), test/scripts/dev-cycle-runtime-log.bats (new), docs/working/research-2026-12-02-runtime-log-trigger-route.md
**Date:** 2026-12-02
**Based on:** docs/reviews/code-fact-check-report.md (k=1); brief `de858aa0:docs/working/briefs/2026-12-02-runtime-log-trigger-route.md`

The "public surface" here is the digest's output contract (the lines the dev-cycle skill's step 2 reads and acts on), the dev-cycle.sh header that documents it, the two new test-only env variables, and the step 2 prose that tells the cycle what each output means.

## Baseline Conventions

- **Unread-input lines are bold and say NOT.** Every digest line meaning "this evidence was not read" has the shape `**<Thing> were NOT checked** — <reason>`: `**Decision log revisit triggers were NOT checked** —` (dev-cycle.sh:398), `**Watched questions were NOT checked** —` (:430), `**Now and Next items were NOT checked …** —` (:520), `**Out-of-loop landings were NOT checked** —` (:650, lib/landings.sh:59-61), `**Migrations were NOT checked** —` (:755). The one plain exception in section 2 is `Not read: $p is not a plain file or directory (section 8); its triggers are missing above.` (:408), which cross-references section 8.
- **Skill step 2 names each not-checked outcome and what to do with it** (SKILL.md:609 "reported as **NOT checked**: read it by hand, and do not take the missing triggers as none"; :646, :671 likewise for other sections).
- **Test-only env variables:** `DEV_CYCLE_` prefix, one comment of the form "`X` exists only so tests can …" (dev-cycle.sh:158 `DEV_CYCLE_TODAY`), not listed in the Usage header. Other image-path overrides live in other scripts' `CC_` namespace and override one path each (`CC_SNI_RUN_DIR`, `CC_DNSMASQ_CONF` in init-firewall.sh:624, :669); `CC_EGRESS_OWNER_CHECK=1` (init-firewall.sh:395-398) is the one owner-check override, an opt-in that forces the check under an override.
- **Headings:** `## N. <Section>` per section, `### <record path> (…)` per decision record. No digest output uses `####`.
- **Section 8** lists every input "skipped" as "a symlink, or a file or directory of the wrong kind", or prints `None: no input was skipped.`

## Name-Pattern Audit

| New name | Category | Closest existing | Precedent path | Verdict |
|---|---|---|---|---|
| `DEV_CYCLE_RUNTIME_ROOT` | env var (test-only) | `DEV_CYCLE_TODAY`, `DEV_CYCLE_SCRUBBED`; `CC_VERIFY_ROOT` | `scripts/dev-cycle.sh:158`, `scripts/lib/dev-cycle-read.sh:41`, `devcontainer-config/cc-verify.sh:27` | Consistent: digest prefix, "exists only so tests can" comment; `_ROOT` matches `CC_VERIFY_ROOT` |
| `DEV_CYCLE_RUNTIME_UID` | env var (test-only) | `CC_EGRESS_OWNER_CHECK` | `devcontainer-config/init-firewall.sh:395-398` | Consistent enough: a different shape (sets the owner rather than opting in to the check), but the check stays on by default, which is the safer direction; its lib comment is wrong (A4) |
| `**Runtime evidence was NOT read** —` | digest status line | `**Decision log revisit triggers were NOT checked** —`, `**Out-of-loop landings were NOT checked** —` | `scripts/dev-cycle.sh:398,650` | Consistent (bold, NOT, em dash, reason); skill step 2 does not name it (A3) |
| `Not readable: <path> is <why>.` | digest status line | `**… were NOT checked** —`; `Not read: $p is …` | `scripts/dev-cycle.sh:398,408,430,650,755` | Inconsistent: a third phrase, plain, and less prominent than the partial-failure line beside it (A2) |
| `**N FAIL line(s) in no known shape were not classified**` | digest status line | `**… were NOT checked** —` | `scripts/dev-cycle.sh:398` | Consistent in form; its instruction disagrees with step 2 (A1) |
| `#### Runtime evidence: …` | heading | `### <record> (last committed …)`, `## 2. Revisit triggers` | `scripts/dev-cycle.sh:294,331` | New level (A7) |
| `FAIL lines: N of M lines. unpinned (…): …; pinned (…): …; no-pin (…): …; address-unknown: N.` | digest count line | `N merge(s) on …; N commit(s) …` | `scripts/dev-cycle.sh:290` | Consistent: a plain count sentence; the class labels are glossed inline |
| `unpinned` / `pinned` / `no-pin` / `address-unknown` | enum (class labels) | _(no existing classification of runtime evidence)_ | none — searched `scripts/dev-cycle.sh`, `scripts/lib/*.sh` | New category: lower-case hyphenated words, glossed in the count line and in step 2 (except `address-unknown`, glossed in neither; see A3) |
| `- <class> <name> <ip>: N` | digest list item | `- log row N (date): > text`, `- not checked ID: …` | `scripts/dev-cycle.sh:366,770` | Consistent: `- ` items with a colon before the value |
| `rt_read`, `rt_section`, `RT_LOG`, `RT_PINS`, `RT_WHY`, `RT_TEXT` | lib functions/globals | `landings_section`, `gate_git`, `LANDING_CODE`, `GATE_TMP` | `scripts/lib/landings.sh:12-57` | Consistent: `<topic>_section` entry point and upper-case module globals; the `rt_`/`RT_` prefix is shorter than `landings_` but self-consistent |
| `test/scripts/dev-cycle-runtime-log.bats` | test file | `dev-cycle.bats`, `dev-cycle-landings.bats` | `test/scripts/dev-cycle*.bats` | Consistent |

## Findings

#### A1. Step 2 and the digest give opposite instructions for unclassified FAIL lines

**Severity:** Inconsistent
**Location:** `skills/dev-cycle/SKILL.md:623-624`; `scripts/lib/runtime-log.sh:90`
**Move:** 3 (consumer contract), 7 (asymmetry)
**Confidence:** High
**Legibility-target:** the cycle agent deciding decision 039's trigger when the digest prints an unclassified count

Evidence:
> `no-pin` and unclassified lines are the cycle's to weigh. (SKILL.md:623-624)

> `if (bad) printf "**%d FAIL line(s) in no known shape were not classified**: decide \"cannot tell\" for what they may hide.\n", bad` (runtime-log.sh:90)

The digest tells the cycle to decide "cannot tell"; the skill, which is the document that defines what the cycle does with digest output, says the cycle weighs them. An agent reading both gets two rules for the same line, and the skill's wording permits "not fired" where the digest forbids it. Every other digest status line and its step-2 counterpart agree (e.g. log rows: digest "Read docs/decisions/log.md by hand", skill "read it by hand, and do not take the missing triggers as none").

**Recommendation:** Pick one. The digest's rule fits H2 (unmodelled input refuses); change step 2 to "unclassified lines mean \"cannot tell\" for what they may hide; `no-pin` is the cycle's to weigh."

#### A2. The whole-evidence-unread outcome is a plain "Not readable:" line, while the partial outcome beside it is bold

**Severity:** Inconsistent
**Location:** `scripts/lib/runtime-log.sh:52`; `skills/dev-cycle/SKILL.md:624`; `scripts/dev-cycle.sh:97` (header)
**Move:** 2 (naming), 7 (asymmetry)
**Confidence:** High

Precedent: `**<Thing> were NOT checked** — <reason>` used in `scripts/dev-cycle.sh:398,430,520,650,755` and `scripts/lib/landings.sh:59,61`; the same branch's own lib-missing line at `scripts/dev-cycle.sh:337`

Evidence:
> `echo "Not readable: $p is $RT_WHY. Decide this trigger \"cannot tell\": an unread file is not zero FAIL lines."` (runtime-log.sh:52)

> `echo; echo "**Runtime evidence was NOT read** — lib/runtime-log.sh is missing beside this script or does not parse: decide \"cannot tell\"."` (dev-cycle.sh:337)

> `**Not readable** (a missing file, a symlink, a file that is not regular or not root's) means "cannot tell"` (SKILL.md:624-625)

The same failure (the evidence was not read) prints in two styles depending on which layer failed: bold `**Runtime evidence was NOT read** —` when the lib is missing, plain `Not readable:` when a file is refused. The plain line is less prominent than the bold unclassified line, although it is the more serious outcome (no counts at all, against some counts). The skill renders it as bold `**Not readable**`, so an agent scanning the digest for bold markers, as it does for every other unread section, finds none. "Not readable" is also a third phrase beside "NOT checked" and section 2's "Not read:".

**Recommendation:** Print `**Runtime evidence was NOT read** — $p is $RT_WHY: decide "cannot tell"; an unread file is not zero FAIL lines.` for both causes, update the bats expectations (`Not readable: … is missing.` etc.), and make step 2 and the dev-cycle.sh header say **Runtime evidence was NOT read**. If "Not readable" is kept, at least bold it so it matches the skill.

#### A3. Step 2 omits the lib-missing outcome, three of the refusal reasons, and `address-unknown`

**Severity:** Minor
**Location:** `skills/dev-cycle/SKILL.md:618-626`
**Move:** 3 (consumer contract: documentation drift)
**Confidence:** High
**Legibility-target:** the cycle agent mapping each Runtime-evidence output line to a verdict

Evidence:
> `**Not readable** (a missing file, a symlink, a file that is not regular or not root's) means "cannot tell", never zero FAIL lines.` (SKILL.md:624-625)

> `RT_WHY="cannot be opened"` … `RT_WHY="its owner cannot be read"` … `RT_WHY="read failed"` (runtime-log.sh:33,35,37)

Step 2 lists four refusal causes; the lib has seven (`missing`, `reached through a symlink`, `not a regular file`, `cannot be opened`, `its owner cannot be read`, `owned by uid …`, `read failed`). Because the parenthesis reads as a definition, an agent may not map "cannot be opened" to the same verdict. Step 2 also never mentions the `**Runtime evidence was NOT read**` line (dev-cycle.sh:337), although the same paragraph's sibling text names each section's NOT-checked line, and `address-unknown` gets no gloss in step 2 or the count line (the other three classes get one in both).

**Recommendation:** Replace the parenthesis with "(any reason the digest names)", add "or **Runtime evidence was NOT read**", and add one clause for `address-unknown` (e.g. "the proxy could not read the original destination: cannot tell for that line").

#### A4. The lib header says the section announces either variable in bold; DEV_CYCLE_RUNTIME_UID alone prints nothing

**Severity:** Minor
**Location:** `scripts/lib/runtime-log.sh:13-15` against `:46-49`
**Move:** 3 (documentation drift), 8 (nullability: when the line is present)
**Confidence:** High (also in the fact-check report, "Mostly accurate")
**Legibility-target:** a maintainer or reviewer relying on the bold line as the slip detector for the override

Evidence:
> `# DEV_CYCLE_RUNTIME_ROOT exists only so tests can put both paths under a temp` / `# dir, and DEV_CYCLE_RUNTIME_UID (honoured only with it) the owner they need;` / `# when either is set the section says so in bold. Read-only.`

> `if [[ -n "${DEV_CYCLE_RUNTIME_ROOT-}" ]]; then` … `echo "**Test override**: …"`

The behaviour is the safe one (UID alone is inert, so it needs no announcement), and the research doc states it correctly ("whenever the root is set"). The comment is the outlier and states a guarantee the code does not give.

**Recommendation:** "when DEV_CYCLE_RUNTIME_ROOT is set the section says so in bold (DEV_CYCLE_RUNTIME_UID alone does nothing)."

#### A5. The dev-cycle.sh header and the lib-missing reason are incomplete

**Severity:** Minor
**Location:** `scripts/dev-cycle.sh:94-97` (header), `:336-337`
**Move:** 3 (documentation drift)
**Confidence:** High (header gap also in the fact-check report)
**Legibility-target:** a reader of the header who wants every line section 2 can print

Evidence:
> `# (decision 039) is followed by "Runtime evidence": that log's FAIL lines by name` / `# and address, each unpinned, pinned, no-pin or address-unknown against` / `# /etc/dnsmasq.d/cc-allowlist.conf, or "Not readable" with the reason (lib/runtime-log.sh).`

> `if [[ ! -f "$rl" || -L "$rl" ]] || ! bash -n -- "$rl" 2>/dev/null; then` / `… "**Runtime evidence was NOT read** — lib/runtime-log.sh is missing beside this script or does not parse: …"`

The header documents neither the bold unclassified-count line nor the lib-missing NOT-read line, and the lib-missing reason omits the symlink case it also refuses (a symlinked lib prints "missing … or does not parse"). The header line is also not re-wrapped (`… (lib/runtime-log.sh). Section 6b lists each …` runs to ~140 columns against the block's ~80).

**Recommendation:** Add "plus a bold count of FAIL lines in no known shape; **Runtime evidence was NOT read** if the lib is missing" to the header and re-wrap; say "is missing beside this script, is a symlink, or does not parse".

#### A6. Section 8 can say "no input was skipped" when both runtime files were refused for section-8 reasons

**Severity:** Informational
**Location:** `scripts/dev-cycle.sh:791-797`; `scripts/lib/runtime-log.sh:50-54`
**Move:** 3 (consumer contract)
**Confidence:** Medium
**Legibility-target:** an agent or owner reading section 8 as the single list of what the digest did not read

Evidence:
> `echo "None: no input was skipped."` (dev-cycle.sh:793)

> `echo "Each is a symlink, or a file or directory of the wrong kind, so it was not read; nothing below a listed directory was read or probed:"` (dev-cycle.sh:795)

Section 8's reasons (symlink, wrong kind) are the runtime lib's reasons, but refused runtime files never enter `SKIPPED`, so section 8 prints "None". Section 2 does carry the refusal, so nothing is lost for a top-down reader; the gap is only for a reader of section 8 alone, which section 2's own `Not read: … (section 8)` convention treats as a real reader.

**Recommendation:** Either leave it (section 8 is about repo inputs) and say so in its intro ("repo inputs"), or add the refused runtime path to `SKIPPED`. The first is one word and is enough.

#### A7. `####` is a new heading level in the digest

**Severity:** Informational (floor reached after the no-precedent downgrade)
**Location:** `scripts/lib/runtime-log.sh:45`
**Move:** 2 (naming)
**Confidence:** Medium
**Legibility-target:** a parser or agent locating the evidence block under its record

No existing precedent in `echo`/`printf` output of `scripts/dev-cycle.sh` and `scripts/lib/*.sh` (searched `rg '"####' scripts`)

Evidence:
> `echo "#### Runtime evidence: \`$RT_LOG\` against \`$RT_PINS\`"`

Nesting it under the record's `###` heading is the natural choice and the bats `sec()` extracts by `## 2`/`## 3`, so nothing breaks. It sets a convention (sub-blocks under a record are `####`) that future per-record evidence should follow.

**Recommendation:** None required; keep it and reuse the level for any later per-record evidence.

## Escalations in this domain

- **Escalation 2 (literal copy of RT_LOG at dev-cycle.sh:334).** From the contract side: the trigger match is the public hook a decision record uses to opt in, and it is pinned nowhere. The bats pins `RT_LOG=…` in the lib with `grep -qx` but not the dev-cycle.sh literal, so a change to one leaves the section silently absent (no "NOT read" line; the record prints with no evidence). Smallest fix: source the lib unconditionally before the loop (it is a guarded file) and grep for `"$RT_LOG"`, or add a bats line that checks the two strings are equal. Severity in my scale: Minor; Confidence: High.
- **Escalation 1 (case-sensitive names).** Not mine to classify, but it touches the output contract: `no-pin`'s gloss, "the name has no host-record line", is false when the pin is upper-case and the proxy's SNI is lower-case, so the label states something the classification did not check. If the correctness critic confirms, the fix (lower-case pin names in the BEGIN block) also restores the gloss.
- **Escalation 3** is outside this domain.

## What Looks Good

- The env variables follow the digest's one test-only precedent exactly (prefix, "exists only so tests can" comment), and the bold `**Test override**` line goes beyond it: `DEV_CYCLE_TODAY` is silent, this one is announced.
- The owner check stays on under the override unless a uid is named, the safer direction than `CC_EGRESS_OWNER_CHECK`'s opt-in.
- The count line glosses each class inline, so the digest is readable without the skill (bar `address-unknown`).
- The section is additive: records whose trigger does not name the log print exactly as before, tested.
- The lib-missing line uses the established `**… NOT …** —` shape and tells the cycle the verdict.
- Placement as `scripts/lib/runtime-log.sh` with a `<topic>_section` entry point matches `lib/landings.sh`.

## Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---------|----------|----------|------------|
| A1 | Step 2 "weigh" vs digest "cannot tell" for unclassified lines | Inconsistent | `skills/dev-cycle/SKILL.md:623-624`, `scripts/lib/runtime-log.sh:90` | High |
| A2 | "Not readable:" plain and a third phrase; the skill shows it bold | Inconsistent | `scripts/lib/runtime-log.sh:52` | High |
| A3 | Step 2 omits lib-missing line, 3 refusal reasons, `address-unknown` | Minor | `skills/dev-cycle/SKILL.md:618-626` | High |
| A4 | Lib header says UID alone is announced; it is not | Minor | `scripts/lib/runtime-log.sh:13-15` | High |
| A5 | dev-cycle.sh header and lib-missing reason incomplete | Minor | `scripts/dev-cycle.sh:94-97,337` | High |
| A6 | Section 8 says "None" when runtime files were refused | Informational | `scripts/dev-cycle.sh:791-797` | Medium |
| A7 | `####` is a new heading level | Informational | `scripts/lib/runtime-log.sh:45` | Medium |

## Overall Assessment

The new surface mostly follows the digest's conventions: the env variables, lib layout, list items, count sentence and lib-missing line all match their neighbours, and nothing existing changes for records that do not name the log. The two real problems are in the contract between the digest and the skill that reads it: step 2 tells the cycle to weigh unclassified lines where the digest says "cannot tell" (A1), and the refusal line breaks the bold `**… NOT …** —` marker every other unread-evidence line uses, while the skill describes it as bold (A2). Both are fixable in place with a few lines of text plus bats expectation updates; A3-A5 are documentation completeness fixes that can ride along. Consumer impact is limited to the cycle agent's verdict on one trigger, but these are exactly the lines that decide between "not fired" and "cannot tell".

## Goal-Alignment Note

- **Success criterion (verbatim):** "a review saved to docs/reviews/api-consistency-review-2026-12-02.md in /workspace/.worktrees/wt-2026-12-02-runtime-log-trigger-route (first line `Commit: aa43fe31`), structured per the api-consistency-reviewer skill, every finding with Severity, Location, verbatim Evidence, Confidence and Legibility-target, ending with a Goal-Alignment Note"
- **Answered:** Yes. The file is at that path with `Commit: aa43fe31` as its first line and the skill's sections (header, Baseline Conventions, Name-Pattern Audit, Findings, What Looks Good, Summary Table, Overall Assessment). Each finding A1-A7 carries Severity, Location, verbatim Evidence, Confidence and Legibility-target. The two naming findings (A2, A7) carry a `Precedent:` or `No existing precedent in` line, and A7 is downgraded. The comparisons the brief asked for are covered: the "**… were NOT checked** —" phrasing (A2), DEV_CYCLE_TODAY (audit, What Looks Good), heading levels (A7) and section 8 (A6). Escalations 1 and 2 get an answer from the contract side. Nothing was committed, and no process was left running.
