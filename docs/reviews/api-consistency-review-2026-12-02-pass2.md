Commit: a8978063

# API Consistency Review — feat/runtime-log-trigger-route (loop pass 2)

**Scope:** `git diff aa43fe31..a8978063` excluding docs/reviews (the round-1 fix commit 17b960b7): scripts/lib/runtime-log.sh, scripts/dev-cycle.sh (header and section 2), skills/dev-cycle/SKILL.md step 2, test/scripts/dev-cycle-runtime-log.bats, docs/working/research-2026-12-02-runtime-log-trigger-route.md
**Date:** 2026-12-02
**Based on:** docs/reviews/code-fact-check-report.md (pass 2, k=1); pass 1 review docs/reviews/api-consistency-review-2026-12-02.md (A1-A7)

The public surface is unchanged in kind from pass 1: the digest's output lines that step 2 of the dev-cycle skill reads and acts on, the dev-cycle.sh header that documents them, the step 2 prose, and the test-only env variables. `bats test/scripts/dev-cycle-runtime-log.bats` at a8978063: 12 ok (output in the reviewer's scratch dir, `bats.txt`).

## Pass 1 findings: status

| # | Pass 1 finding | Status at a8978063 |
|---|---|---|
| A1 | Step 2 "weigh" vs digest "cannot tell" for unclassified lines | Fixed. SKILL.md:625-626 "Unclassified `FAIL` lines (bold) mean \"cannot tell\" for what they may hide." matches runtime-log.sh:94. |
| A2 | Plain "Not readable:" refusal line | Fixed in output: `rt_refused` (runtime-log.sh:105-107) prints `**Runtime evidence was NOT read** — $1 is $RT_WHY. …`, the same marker as the lib-missing line (dev-cycle.sh:300), and every bats expectation moved. One stale name remains (B4). |
| A3 | Step 2 omits lib-missing, three refusal reasons, `address-unknown` | Partly fixed: lib-missing and `address-unknown` are now named; the cause list still omits two of the lib's reasons (B4), and the new `address-unknown` gloss is wrong (B1). |
| A4 | Lib header said UID alone is announced | Fixed (runtime-log.sh:18 "when the root is set the section says so in bold"). |
| A5 | dev-cycle.sh header incomplete; lib-missing reason omitted the symlink case | Partly fixed: the reason now says "is missing beside this script, a symlink, or does not parse" (dev-cycle.sh:300), and the header delegates to the lib ("the lib's header says more"). The header line the branch unwrapped is still 124 columns (B3). |
| A6, A7 | Informational | Not addressed; none required. |

## Baseline Conventions

As in pass 1, plus the conventions the new lines meet:
- **Unread-input lines:** `**<Thing> were NOT checked** — <reason>` (dev-cycle.sh section headers for log rows, watches, Now/Next, landings, migrations) and this branch's `**Runtime evidence was NOT read** — …`. Each carries its verdict instruction in the line itself ("read it by hand", "decide \"cannot tell\"").
- **Overflow lines:** a Unicode ellipsis, `… N more` (dev-cycle.sh:290, :645, :681; lib/landings.sh:89, :100).
- **Header comment block:** wrapped at about 80 columns (dev-cycle.sh:85-104 at the base, de858aa0, all ≤ 85 columns).
- **Step 2 names each digest outcome and the verdict it maps to** (SKILL.md:609-611 for log rows; 621-631 for runtime evidence).

## Name-Pattern Audit

New or changed public names and output strings in this range:

| New name | Category | Closest existing | Precedent path | Verdict |
|---|---|---|---|---|
| `**Runtime evidence was NOT read** — <path> is <why>. Decide this trigger "cannot tell": …` | digest status line | `**Runtime evidence was NOT read** — lib/runtime-log.sh is missing …`, `**Decision log revisit triggers were NOT checked** —` | `scripts/dev-cycle.sh:300`, section-2/3/6 NOT-checked lines | Consistent: closes pass 1 A2 |
| `**N line(s) in none of the proxy's ALLOW, REJECT, FAIL or listening shapes** (Python warnings, or a changed format): the first ones, cut at 200 bytes:` | digest status line | `**N FAIL line(s) in no known shape were not classified**: decide "cannot tell" …` | `scripts/lib/runtime-log.sh:94` | Mostly consistent (bold count); carries no verdict instruction, unlike its sibling (B2) |
| `  > <log line>` | quoted digest item | `> <trigger line>` (each record's trigger text) | `scripts/dev-cycle.sh:341` | Consistent: markdown quote, indented under its count |
| `address-unknown (the proxy logged no address)` | class label gloss | the other three inline glosses | `scripts/lib/runtime-log.sh:92` | Consistent in form; closes pass 1 A3's gloss gap; step 2's reading of it is wrong (B1) |
| `... N more name and address pairs not listed (unpinned are listed first).` | overflow line | `… N more` | `scripts/dev-cycle.sh:290,645,681`, `scripts/lib/landings.sh:89,100` | Inconsistent: ASCII `...` (B5) |
| `missing (or a directory above it is unreadable)` | refusal reason | `missing`, `not a regular file`, `reached through a symlink (…)` | `scripts/lib/runtime-log.sh:32-40` | Consistent: same `is <reason>` frame |
| `rt_open`, `rt_refused`, `RT_FD` | lib functions/globals | `rt_section`, `RT_WHY`; `landings_section`, `LANDING_CODE` | `scripts/lib/runtime-log.sh`, `scripts/lib/landings.sh` | Consistent with the lib's own `rt_`/`RT_` prefix; `rt_read`/`RT_TEXT` removed, no callers outside the lib (`rg -n 'rt_\|RT_' scripts/dev-cycle.sh` finds only `:343`) |

No env variable was added or renamed in this range.

## Findings

#### B1. Step 2 says `address-unknown` is "not the trigger's first sentence"; an address-unknown FAIL can be exactly that

**Severity:** Inconsistent
**Location:** `skills/dev-cycle/SKILL.md:623-625`; `scripts/lib/runtime-log.sh:83-88,92,97`
**Move:** 3 (consumer contract), 7 (asymmetry)
**Confidence:** Medium-High
**Legibility-target:** the cycle agent deciding decision 039's trigger when the digest prints a non-zero `address-unknown`

Evidence:
> `` `no-pin` (a zone name, or a name never pinned) and `address-unknown` are not the trigger's first sentence, so weigh them as evidence only. `` (SKILL.md:623-625)

> `Revisit if /run/cc-sni-proxy/proxy.log on an image built with this change shows FAIL sni=<exact name> for an address that is NOT among that name's host-record lines` (docs/decisions/039-pin-resolver-to-phase-a.md, Revisit triggers)

> `if (ip == "unknown") c = "address-unknown"` / `else if (!(name in named)) c = "no-pin"` (runtime-log.sh:85-86)

> `rank["unpinned"] = 1; rank["address-unknown"] = 2; rank["no-pin"] = 3; rank["pinned"] = 4` (runtime-log.sh:97)

`address-unknown` is decided before the pin lookup, so it holds FAILs for pinned exact names whose address the proxy could not read (`original_dst` returned `"unknown"`, cc-sni-proxy.py:164). Such a line is the trigger's first sentence with the address missing: whether it fired cannot be told from it. `no-pin` is genuinely outside the first sentence (the name has no host-record line); `address-unknown` is not, and the lib itself ranks it second, next to `unpinned`. Grouping the two under "weigh them as evidence only" lets the cycle read a non-zero `address-unknown` as "not fired", the same gap pass 1 A1 closed for unclassified lines, which are in the same state (the address cannot be compared).

**Recommendation:** Split the clause: "`no-pin` (a zone name, or a name never pinned) is not the trigger's first sentence: weigh it as evidence only. `address-unknown` above zero means \"cannot tell\" for those names, as unclassified lines do." Optionally make the count gloss say so too ("the proxy logged no address: cannot tell").

#### B2. The new other-shapes line is the only bold line in the section with no verdict instruction in it

**Severity:** Minor
**Location:** `scripts/lib/runtime-log.sh:95`; `skills/dev-cycle/SKILL.md:626-628`
**Move:** 7 (asymmetry), 3 (documentation agreement)
**Confidence:** High
**Legibility-target:** the cycle agent reading the digest without step 2 open

Evidence:
> `if (other) printf "**%d line(s) in none of the proxy'"'"'s ALLOW, REJECT, FAIL or listening shapes** (Python warnings, or a changed format): the first ones, cut at 200 bytes:\n", other` (runtime-log.sh:95)

> `Lines in none of the proxy's shapes (bold) are usually asyncio warnings: read the first five, quoted there, and decide "cannot tell" only if one could be a connection failure in a changed format.` (SKILL.md:626-628)

Its two siblings say what to decide in the line itself (`…were not classified**: decide "cannot tell" for what they may hide.`; `…NOT read** — … Decide this trigger "cannot tell"`), the convention pass 1 noted as letting the digest be read without the skill. This one names a cause but not the rule, and its cause wording ("Python warnings") differs from step 2's ("asyncio warnings"). The rule exists only in the skill. Low impact: the line is bold and the skill does define it.

**Recommendation:** Append the skill's rule to the line, e.g. `…cut at 200 bytes; "cannot tell" only if one could be a connection failure in a changed format:`, and use one cause word in both places.

#### B3. The dev-cycle.sh header line the branch unwrapped is still 124 columns

**Severity:** Minor
**Location:** `scripts/dev-cycle.sh:97`
**Move:** 3 (documentation; carried from pass 1 A5)
**Confidence:** High
**Legibility-target:** a reader of the header block

Evidence:
> `# Section 6b lists each first-parent commit in the window that changes skills/, workflows/, scripts/ or hooks/ and is not a` (124 columns; the base de858aa0 wrapped this text at 75 and 74 columns)

The round-1 rewrite re-wrapped the runtime-evidence sentence but left the following line joined. Cosmetic only; it is the one line in the block over 100 columns that the branch created.

**Recommendation:** Re-wrap to `# Section 6b lists each first-parent commit in the` / `# window that changes skills/, workflows/, scripts/ or hooks/ and is not a`.

#### B4. Two leftovers of the "Not readable" rename: a bats test name and step 2's cause list

**Severity:** Minor
**Location:** `test/scripts/dev-cycle-runtime-log.bats:67`; `skills/dev-cycle/SKILL.md:628-630`
**Move:** 3 (documentation drift; fact-check Claim 30 "Stale" agrees on the test name)
**Confidence:** High
**Legibility-target:** the cycle agent mapping each refusal reason to a verdict; a maintainer reading test names

Evidence:
> `@test "a readable empty log reads zero; a missing log or pins file reads not readable, never zero" {` (bats:67; its assertions now expect `**Runtime evidence was NOT read** —`)

> `**Runtime evidence was NOT read** (a missing file, a symlink, a file that is not regular or not root's, or the lib missing) means "cannot tell"` (SKILL.md:628-630)

> `RT_WHY="cannot be opened"` … `RT_WHY="its owner cannot be read"` (runtime-log.sh:37,39)

The output phrase "Not readable" is gone from the lib, the header and step 2, but the test name keeps it. Step 2's parenthesis still reads as a closed list and omits two of the lib's six reasons; since every refusal line carries the same bold marker, the verdict is unambiguous anyway, which is why this is Minor.

**Recommendation:** Rename the test ("…a missing log or pins file is reported NOT read, never zero"); in step 2 write "(any reason: a missing file, a symlink, …)" or add the two reasons.

#### B5. The overflow line uses ASCII `...` where the digest uses `… N more`

**Severity:** Minor
**Location:** `scripts/lib/runtime-log.sh:100`
**Move:** 2 (naming against the grain)
**Confidence:** High
**Legibility-target:** an agent or grep scanning the digest for truncation markers

Precedent: `… N more` (Unicode ellipsis) used in `scripts/dev-cycle.sh:290,645,681` and `scripts/lib/landings.sh:89,100`

Evidence:
> `if (nk > 30) printf "... %d more name and address pairs not listed (unpinned are listed first).\n", nk - 30` (runtime-log.sh:100)

> `[[ "$n_merges" -gt 30 ]] && echo "… $((n_merges - 30)) more"` (dev-cycle.sh:290)

Every other cut list in the digest marks the cut with `… N more`; this one uses three dots, so a search for the digest's truncation marker misses it. The line existed before round 1, but round 1 rewrote it (adding the "unpinned are listed first" clause), so it is in this range.

**Recommendation:** `printf "… %d more name and address pairs not listed (unpinned are listed first).\n"` (awk passes the UTF-8 bytes through under `LC_ALL=C`), and update the bats expectation at :126 (`"... 2 more name and address pairs not listed"`).

## Escalations in this domain

- **E1 (inherited `RT_LOG`, dev-cycle.sh:343 with :295-300).** From the contract side: the guard `${RT_LOG-}` reads a generic, unprefixed name, so when the lib is not sourced, the caller's environment becomes an input to section 2. With the lib present this is harmless (the source overwrites it). The test-only variables follow the `DEV_CYCLE_` prefix; this one is not meant to be an input at all. Testing `declare -F rt_section` (or clearing `RT_LOG` before the source) removes the name from the contract. Severity in my scale: Minor; it is the correctness critic's to classify.
- **E2 (pins lines not matching `^host-record=` skipped silently).** Contract view: the log side now counts unrecognised lines aloud (B2's line), the pins side does not, an asymmetry in the "a changed format never reads as zero" claim at runtime-log.sh:12-15. The bats writer-grep (`echo "host-record=$name,$ip"`) does hold the format in-repo, so I would rate it Informational here; architecture's call.

## What Looks Good

- A1, A2 and A4 are fixed as claimed; every refusal and the lib-missing case now share one bold marker, and step 2, the lib header and the dev-cycle.sh header all name it the same way.
- The class glosses are now complete in the count line (`address-unknown (the proxy logged no address)`), and the bats expectation moved with it.
- The lib-missing line moved to the top of section 2 and is printed once, with the symlink case named, matching the "say so once" convention of the NOT-checked lines.
- The other-shapes line quotes its first five lines under a bold count rather than dropping them, which keeps H2's "name what went unenforced" visible in the output.
- The internal rename (`rt_read`/`RT_TEXT` → `rt_open`/`RT_FD`, new `rt_refused`) stays inside the lib's prefix and has no callers outside it.
- No env variable or flag changed; the section stays additive for records whose trigger does not name the log.

## Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---------|----------|----------|------------|
| B1 | Step 2 treats `address-unknown` as outside the trigger; it can be the trigger with the address missing | Inconsistent | `skills/dev-cycle/SKILL.md:623-625` | Medium-High |
| B2 | Other-shapes line carries no verdict instruction; "Python" vs "asyncio" | Minor | `scripts/lib/runtime-log.sh:95` | High |
| B3 | Header line still 124 columns | Minor | `scripts/dev-cycle.sh:97` | High |
| B4 | Stale "not readable" test name; step 2 cause list still partial | Minor | `test/scripts/dev-cycle-runtime-log.bats:67`, `skills/dev-cycle/SKILL.md:628-630` | High |
| B5 | ASCII `...` overflow marker vs digest's `… N more` | Minor | `scripts/lib/runtime-log.sh:100` | High |

## Overall Assessment

Round 1 fixed the two contract problems pass 1 cared most about: the digest and step 2 now agree on unclassified lines, and every "evidence was not read" outcome prints the digest's bold `**… NOT …** —` marker. The one new contract issue is in the new step 2 text: it groups `address-unknown` with `no-pin` as "not the trigger's first sentence", although an address-unknown FAIL for a pinned name is the trigger with its address missing, the same "cannot tell" state the skill now applies to unclassified lines (B1). It is a one-sentence fix in the skill. B2-B5 are small wording and formatting fixes that can ride along. Consumer impact is limited to the cycle agent's verdict on decision 039's trigger, and B1 is the only finding that could change that verdict.

## Goal-Alignment Note

- **Success criterion (verbatim):** "a review saved to docs/reviews/api-consistency-review-2026-12-02-pass2.md in /workspace/.worktrees/wt-2026-12-02-runtime-log-trigger-route (first line `Commit: a8978063`), structured per the api-consistency-reviewer skill, every finding with Severity, Location, verbatim Evidence, Confidence and Legibility-target, ending with a Goal-Alignment Note"
- **Answered:** Yes. The file is at that path, its first line is `Commit: a8978063`, and it has the skill's sections (header, Baseline Conventions, Name-Pattern Audit, Findings, What Looks Good, Summary Table, Overall Assessment) plus the pass-1 status table the task asked for (A1-A5 checked: A1, A2, A4 fixed; A3, A5 partly). Each finding B1-B5 carries Severity, Location, verbatim Evidence, Confidence and Legibility-target; the one naming finding (B5) carries a `Precedent:` line. The scope covered digest output strings, header/usage text, skill step 2 and env variables (none changed). Nothing was committed; the one process started (bats, under `timeout`) exited before this report.
