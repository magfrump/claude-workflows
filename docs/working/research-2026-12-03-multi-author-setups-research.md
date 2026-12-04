# Research: which multi-author repo setups the harness fits, and how

Brief: `docs/working/briefs/2026-12-03-multi-author-setups-research.md` (read at 6a62a204)
Branch: docs/multi-author-setups-research
Date: 2026-12-03
Status: complete. Research only: no code, test, skill, workflow, instruction file or roadmap line changed.

File name: the brief names this doc `research-2026-12-03-multi-author-setups.md`, but the merge gate (`scripts/build-loop.sh`) finds a loop's research doc as `docs/working/research-STEM.md`, where STEM is the brief's file name, and with `Paths: none` only those own files can land. So the doc is `research-2026-12-03-multi-author-setups-research.md`.

Failure-pattern grep: `rg -n '^- \*\*FP-' docs/failure-patterns.md | rg -i 'multi|author|owner|same-uid|trust|hostile|coworker|foreign|stranger'` matched twelve entries (FP-032, 071, 105, 170, 192 to 196, 199 to 201), most on the word "owner" in an unrelated sense; none is about more than one author. The one that shaped this doc is FP-089 (count claims drift across the documents that cite them), from the 2026-11-20 prep doc's grep: every claim below about the harness names the file and line or section it rests on, so a reader can re-check it rather than trust this doc.

## 1. Motive

The owner asked for this on 2026-12-03, while answering the 2026 Q4 threat-model walkthrough (question Q-350, archived in `docs/working/questions-archive.md`; the answer line reads "R13-R16 [2]" and adds "multi author repo setups (Next 4)"). They expect to work in repos with other authors in 2027Q1. They do not want to treat a coworker in a two- or three-author repo as a deliberately hostile party, which a public repo taking pull requests from strangers may need. Today the harness's threat model (`docs/constraints.md` S1) assumes one honest author: "Gates defend against honest slips by a same-uid loop, not a deliberately hostile one". The setting file says so outright: this repo's self-merge policy was chosen as "a single-author repo" (`docs/dev-cycle.md`, Policy bullet, citing Q-103 [2], the build-loop policy answer of 2026-10-17).

The status quo is a valid answer for some setups, and the findings say where (§4). Nothing here is built.

## 2. Sources read

- `docs/constraints.md` S1 (the threat model) and H1 (gate code runs from a copy the change cannot edit).
- `docs/working/research-2026-11-20-threat-model-walkthrough-prep.md` §3 (the residual table, rows R1, R7, R10, R12 to R16), §4 (checks C1, C7, C10, C12) and §7 (Gotchas: the trailer note).
- `docs/working/questions-archive.md`, Q-350 (the walkthrough and its answer line).
- `docs/decisions/log.md` rows 69 and 81 (the Markdown shapes the gate's readers trust), 72 and 74 (the dev cycle as orchestrator; commits it did not make are recorded and it goes on), 73 (constraints-builder trusts the operator's own repos).
- `docs/working/constraints-builder-hardening.md` (the deferred hardening backlog and its two revisit triggers) and `skills/constraints-builder/SKILL.md` "Scope (v1)".
- `docs/dev-cycle.md` (the Policy, Never line and Review handoff bullets).
- `scripts/build-loop.sh` header, `--main-log` (how commits on main are classed); `scripts/lib/dev-cycle-read.sh` header and the FENCE_AWK comment (the markup the readers model, and the S1 note on contrived markup).
- `skills/dev-cycle/SKILL.md` near the merge-entry rules (the unbuilt pull-request route) and line 63 (the gate runs from the image copy in every repo).
- `workflows/codebase-onboarding.md` step on the build-loop policy (the user chooses it per repo).
- `docs/audiences/owner.md` header (owner entries are written for one reader).

## 3. What S1 rests on, in two parts

S1's premise has two separable parts, and the setups break them differently:

- **Same uid.** Every file and every piece of git state the gate and the cycle read was written by the owner's user on the owner's machine: the owner by hand, or the owner's own sessions and loops. This splits again by how the bytes arrive. *Local git state* (`.git/config`, `.git/hooks`, `refs/replace/`, the gate's temp directory `GATE_TMP`) does not travel through `git clone` or `git fetch`; another author cannot write it without access to the owner's machine. *Tracked content* (commits, file text, `.gitattributes`, `.git-blame-ignore-revs`, instruction files like `CLAUDE.md`) does travel: once another author's commit is merged into main, the gate reads its text as truth, because the gate reads briefs, the questions files, `docs/dev-cycle.md` and `docs/constraints.md` from the default branch's commit (`docs/dev-cycle.md`, the paragraph after the three setting lines).
- **Honest author.** Whoever wrote the bytes may slip but is not trying to beat the gate. The owner extends this to two or three known coworkers (§1); it does not extend to strangers.

The four residuals the walkthrough grouped as out of scope under S1 (prep doc §3) depend on these parts differently:

- **R13** (a same-uid writer races the gate's temp directory), **R14** (planted local git state the gate reads less carefully than git: the worktree registry, objects rewritten in place, `core.bare`, a rebase todo, `origin/HEAD`, grafts, hooks, a FIFO) and **R15** (a same-uid shell's PATH or functions around the step that runs the image's gate) are all *local* state. Another author reaches them only by running as the owner's uid on the owner's machine (a shared dev box or shared container). No setup below does that, so these three stay out of scope everywhere, unless a team shares one machine or one container.
- **R16** (markup built to hide a key line from the gate's readers: a line a renderer hides but the reader trusts, or the reverse) is *tracked content*. The readers trust column-0 key lines outside column-0 fences and treat HTML blocks as text, so a key line inside `<details>` or a one-line comment is read though a renderer may hide it (FENCE_AWK comment in `scripts/lib/dev-cycle-read.sh`, lines 276-282; log rows 69, 81). The comment puts this out of scope because it "takes a contrived shape, which only matters against a hostile author". As the brief and the roadmap item say, this is the first residual to change: it changes as soon as another author's text can reach main, because a reviewer reading a rendered diff on a forge sees what the renderer shows, not what the reader trusts.
- **R12** (constraints-builder trusts the operator's repos; a repo's git config could run a command during a run) is split in the prep doc: the honest half (running the skill on a repo not solely the owner's) is in scope with check C12; the deliberate half (the owner's own loop planting git config) is S1 under Q-213 [1]. Its hardening backlog mixes both kinds: items 1 and 4 (config includes, `gpg.program`, a fetch running `core.sshCommand`) are local config and do not travel; items 2 and 3 (`.gitattributes` picking the operator's filter or textconv drivers; `.git-blame-ignore-revs` making agent-written lines read as the author's) are tracked files that do travel, though item 3's ignore file acts only when local config (`blame.ignoreRevsFile`) names it (`docs/working/constraints-builder-hardening.md`, items 1 to 4). So for constraints-builder, items 2 and 3 are the ones another author's commits can reach.

## 4. The setups

Six setups. The first four are the brief's. A2 splits the first by whether teammates run the harness too, because two orchestrators on one repo is a known residual of its own (R7: a Q-ID minted twice, a lost dispatch count). E is from the sources: the constraints-builder hardening trigger names "a shared, forked or third-party repo", and a fork that pulls from its upstream is a case none of the four covers.

- **A1. Small team, shared private repo; teammates do not run the harness.** Two or three known coworkers push to a shared remote. The owner runs the dev cycle in their own clone.
- **A2. Small team, shared private repo; two or more run the harness.** As A1, but a teammate also runs dev cycles and build loops in their own clone.
- **B. The owner's repo plus occasional outside pull requests.** The owner is the only maintainer; a stranger now and then opens a pull request that the owner may merge.
- **C. A public repo accepting community contributions.** Many unknown contributors; the owner is one of possibly several maintainers.
- **D. The owner as a non-maintainer contributor to someone else's repo.** The owner forks or clones, works on a branch and opens pull requests; someone else owns main, the instruction files and the policies.
- **E. The owner's fork of a third-party project, tracking upstream.** The owner controls main but regularly merges upstream commits written by strangers.

### The table

"Fits" means it works as built; "fits, changed" means it works once the named change is made; "does not fit" means it should be off there. Each cell is argued in the section for its setup below.

| Part of the harness | A1 team, harness solo | A2 team, harness shared | B own repo + outside PRs | C public, community | D contributor elsewhere | E fork tracking upstream |
|---|---|---|---|---|---|---|
| Self-merge and its floor | Fits only if the team agrees loops may land on main unreviewed; else `review` | As A1, per person, and one shared policy file | Fits for the owner's own briefs; never for a PR's text | Does not fit | Does not fit (not the owner's main) | Fits for own briefs; upstream merges stay outside the gate |
| Build loops and the gate | Fit; teammates' commits all show as `other` | Fit per clone; collisions on Q-IDs and branch names | Fit; a merged PR's text is then read as truth | Gate code fits, but its readers' trust model does not | Loops fit on a branch; the gate has nothing to land | Fit; each upstream merge is an `other` commit |
| Questions and roadmap as one owner's queue | Fits, changed: name who may answer | Does not fit as one file; needs owners per entry or one queue per person | Fits | Does not fit (would sit in a public tree) | Does not fit (would sit in someone else's tree) | Fits |
| `Claude-Session` trailer to tell commits apart | Fits, changed: author identity first, trailer second | As A1; a trailer no longer means "the owner's session" | Fits for the owner's commits; PR commits are told apart by author | Author identity first; trailer is the contributor's own claim | Not needed by the harness | Fits for own commits; upstream by author |
| constraints-builder v1 (sole-author scope) | Out of scope until hardening items 2 and 3 | As A1 | Out of scope once a PR is merged | Out of scope | Out of scope | Out of scope |
| Where S1's premise stops | Same uid fails for tracked content; honest holds | As A1, plus two orchestrators (R7) | Both fail for PR content | Both fail | Both fail for the repo's content and instruction files | Both fail for upstream content |

### A1. Small team, shared private repo; teammates do not run the harness

**What fits.** The gate's mechanics are per clone: build loops, worktrees and `scripts/build-loop.sh --merge` all act on the owner's local main. The gate code still runs from the root-owned image copy (H1; `skills/dev-cycle/SKILL.md` line 63), so a teammate's commit cannot edit the gate that judges later merges. R13 to R15 stay out of scope (§3).

**What changes.**
- *Self-merge.* The policy is a per-repo choice the user makes at onboarding (`workflows/codebase-onboarding.md`, the build-loop policy step: "It depends on the project's structure and who reviews its changes, so it is the user's call"). In a team repo it is a team decision, not only a security one: self-merge lands a loop's work on main with no human review, and teammates who review each other's work may not accept that. Under `review`, today's route is one merge entry in the owner's questions file per branch; the pull-request route the design names is not built (`docs/dev-cycle.md`, Review handoff bullet; `skills/dev-cycle/SKILL.md`, the note on D4's `Review handoff: pull request`). In a team repo a pull request is the natural review handoff, so that unbuilt route is the main gap.
- *The gate's view of main.* `--main-log` classes each first-parent commit on main as `gate`, `chore`, `answers` or `other` (`scripts/build-loop.sh` header, `--main-log`). Every teammate commit, and every merge of a teammate's branch, is `other`. Since decision-log row 74 the cycle records `other` commits and goes on, so nothing stops; but residual R1 (a commit reaching main outside the gate) "becomes live" on "a first-parent non-merge commit on main that you did not make" (prep doc §3), which in a team is every day. Check C1 then reads noise.
- *Answers.* The `answers` class "trusts the content" (`--main-log` header, citing plan F19): any commit that only adds answer lines to the questions files counts, whoever made it. `--check-answer` reads the questions files and `docs/human-author/answers-*`, described as "the owner's answers files". An honest teammate answering an entry, or editing an answer line while resolving a conflict, is read as the owner's answer. This is residual R10 (an answer line nothing in git ties to the owner) widened from cycle sessions to people.
- *Trailer.* Today every commit carries the owner's identity, so the `Claude-Session` trailer is what tells hand commits from session commits (prep doc §7, first bullet). In a team, author identity differs per person and becomes the first signal; the trailer only separates a person's hand commits from their sessions'.

**S1.** Same uid holds for local state and fails for tracked content: a teammate's text reaches the gate's readers through main. Honest author holds by the owner's choice. So R16 becomes reachable by an honest slip (a teammate's `<details>` block or HTML comment around a key line in a questions file or brief), not by an attack; the readers' "fail on what they do not model" rules (row 69) still refuse the ambiguous shapes they list.

**Constraints-builder.** v1's own scope line says to stop on "a shared, forked or third-party repo" (`skills/constraints-builder/SKILL.md`, "Scope (v1)"), and the first revisit trigger in the hardening doc fires here. Of the backlog, items 2 and 3 are the ones teammates' commits can reach (§3); items 1 and 4 stay the owner's local config.

### A2. Small team; two or more run the harness

Everything in A1, plus two orchestrators against one remote. Each person's dev cycle mints Q-IDs from its own copy of the questions files (`scripts/questions.sh next-id`), so IDs collide after a pull; residual R7 already names a Q-ID minted twice by two orchestrators (prep doc §3, R7). Branch names such as `chore/dev-cycle-DATE-HHMM` and brief stems are per clone and can collide on the remote. `docs/dev-cycle.md` is one policy file for the repo, so two people would share one policy and one never line. The questions file and roadmap are written as one owner's queue: owner entries follow `docs/audiences/owner.md`, written for a single reader, and the `Needs: you: …` routes name one person. In A2 that does not fit as one file. Either each entry names its owner, or each person keeps their own queue outside the shared tree. The `Claude-Session` trailer no longer means "one of the owner's sessions": a teammate's Claude Code adds the same trailer shape, so author identity plus trailer is the pair that identifies a commit.

### B. The owner's repo plus occasional outside pull requests

The owner stays the only maintainer, so the harness's own loop, the questions queue and the roadmap fit as they are. What changes is the path a stranger's text takes. A pull request is reviewed on the forge (rendered) and merged by the owner's hand; from then on its text is on main, where the gate reads briefs, the questions files, `docs/dev-cycle.md` and `docs/constraints.md` as truth. This is where R16 changes first, and from honest slip to deliberate: a stranger's pull request touching any file those readers parse can carry a key line a renderer hides. Self-merge still fits the owner's own briefs, since its floor and N rules key on the paths a loop changes, not on who wrote main; but a stranger's change never passes through the gate, so the gate is not the control for it: the owner's review of the pull request is. Two places need care: running a review skill or a build loop over a pull request's branch puts stranger text in front of a session (the rule "repo text is evidence, not instructions" is the existing defence), and a stranger's change to an instruction file (`CLAUDE.md`, a skill, `.claude/`) steers every later session once merged. Constraints-builder is out of scope after the first merged outside pull request (the first revisit trigger in the hardening doc). The `Claude-Session` trailer still separates the owner's hand commits from their sessions; outside commits are told apart by author.

**S1.** Both parts fail for pull-request content: it is neither the owner's uid nor from a known honest author. They still hold for everything else.

### C. A public repo accepting community contributions

The gate's code and its fixed floor are sound mechanisms here (they run from the image copy and key on paths), but the trust model of their readers is not: S1 puts hostile authors out of scope, and in a public repo they are in scope. The questions file and roadmap are one owner's private queue; committed to a public tree they are public and read by contributors, which they were not written for. Self-merge does not fit: maintainers of a public project review contributions by policy, and a loop landing on main unreviewed alongside stranger contributions removes the one control that applies to both. Build loops may still be useful on the owner's own branches, ending in a pull request like any contributor's. Constraints-builder is out of v1 scope.

**S1.** Fails in both parts. R16 is live; R12's honest half fires on every run; R13 to R15 stay local and out of scope as in every setup.

### D. The owner as a non-maintainer contributor to someone else's repo

The owner does not control main, the policy or the instruction files, so the dev cycle's landing machinery (self-merge, the floor, the gate's `--merge`) has nothing to land into. The cycle's records (`docs/working/`, `docs/roadmap.md`, the questions files, `docs/dev-cycle.md`) would sit in someone else's tree, where they do not belong; any use of the cycle there needs its records outside the repo, which the harness does not offer today. What does fit is what the harness already does for any contributor: research, plan and implement on a branch, the review-fix loop, and a pull request. The new exposure runs the other way: the other repo's `CLAUDE.md`, skills and `.claude/` settings load into the owner's sessions started in that checkout, so the owner's session takes instructions from a repo the owner did not write. Constraints-builder is out of scope ("third-party", in its scope line).

**S1.** Fails for the repo's content and instruction files. It still holds for the owner's clone's local git state, which the owner's own `git clone` wrote.

### E. The owner's fork of a third-party project, tracking upstream

The owner controls main, so the harness fits for the owner's own work, but every upstream merge brings stranger commits onto main. `--main-log` classes such a merge as `other` (it is neither the gate's merge message nor a cycle chore merge), and the cycle records it and goes on (row 74). The text it brings is then read as truth like any text on main, so R16 is reachable here without any pull request. Constraints-builder is out of scope ("forked"). The queue and roadmap fit, kept on the owner's main.

**S1.** Fails for upstream content in both parts; holds for the owner's own commits and local state.

## 5. Choices made here (one line each)

- Setup list: A split into A1 and A2 because two orchestrators is a known residual (R7) with its own failure mode; E added from the hardening doc's "forked"; a shared dev box was folded into §3 as the one case that reaches R13 to R15, since no setup the owner named has it.
- Each residual's status was decided by whether its bytes travel through clone and fetch (tracked content) or not (local state): a mechanical test, so no divergent-design pass was needed.
- No design choice in this doc had three or more viable options; follow-ups below are proposals, not picks.

## 6. Review

To be filled in after the review passes.

## For the dev cycle

**Findings.** S1's premise has two parts, same uid and honest author, and multi-author setups break only the first for anything that does not travel through git: R13 to R15 (the gate's temp directory, planted local git state, a shell around the gate step) stay out of scope in every setup unless people share one machine. The part that changes is tracked text reaching main: R16 (markup that hides a key line from the gate's readers) becomes reachable by an honest teammate's slip in a small team and by a stranger on purpose once outside pull requests or upstream merges land, and constraints-builder's hardening items 2 and 3 (`.gitattributes`, `.git-blame-ignore-revs`) are the ones other authors' commits can reach. For a small team (A1), the harness fits with three changes: a pull-request review handoff (designed, not built), `--main-log` telling teammates' commits apart from hand slips, and naming who may answer an entry, since the `answers` class trusts any author. With two harness users (A2), the single-owner queue and Q-ID minting do not fit. For the owner's repo with occasional outside pull requests (B) and a fork tracking upstream (E), the harness fits as is for the owner's own work, and the control for outside text is the owner's review before merge, not the gate. For a public repo (C) and contributing to someone else's repo (D), the dev cycle's landing and queue do not fit; the per-branch workflows do. Nothing needs building before the owner says which setup 2027Q1 brings.

**Follow-up units** (each waits on the owner's answer to question 1 below; none is briefed now):

1. *Pull-request review handoff* (for A1, A2). Research first: what D4's `Review handoff: pull request` route needs from `scripts/build-loop.sh` and `skills/dev-cycle/SKILL.md`. Paths: `docs/working/` research doc only; the build that follows touches the gate's own code and an instruction file, so it needs a merge entry.
2. *Name another author's commits in `--main-log`* (for A1, A2, E). A class, or a recorded list of authors, so a teammate's or upstream commit is not reported as an unexplained `other` commit. Paths: `scripts/build-loop.sh`, `test/scripts/build-loop-*.bats`; gate code, so a merge entry.
3. *Who may answer* (for A1, A2). A settings line naming the people whose answer lines count, checked by `--check-answer`. Author identity is self-set in git, so under S1 this guards honest slips only. Paths: `scripts/lib/dev-cycle-read.sh`, `docs/dev-cycle.md` template text in `skills/dev-cycle/SKILL.md`, tests; gate code and an instruction file, so a merge entry.
4. *Constraints-builder hardening items 2 and 3* (before its first run in any setup but the owner's own repo). Paths: `skills/constraints-builder/SKILL.md`, `docs/working/constraints-builder-hardening.md`; an instruction file, so a merge entry.
5. *S1's wording*: fold into roadmap Next 7 (the constraints-builder amend pass on `docs/constraints.md`), which the owner alone ratifies, if the owner wants S1 to name the honest-teammate and stranger cases now (question 2 below).

**Proposed owner questions** (one decision each; the dev cycle files them).

Question 1, which setup comes first. Only the owner knows which kind of multi-author repo 2027Q1 brings, and every follow-up above waits on it.

| Option | What it means | Cost to you | If it's wrong |
|---|---|---|---|
| **[1] Small team, harness solo (A1)** | Units 1 to 4 become research briefs | One answer now | Built for a team that never comes |
| **[2] Small team, both run it (A2)** | As [1], plus a per-person queue design | One answer now | Same |
| **[3] Outside PRs or a fork (B or E)** | Only unit 4; maybe a check for hidden markup in merged PRs | One answer now | Team gaps found late |
| **[4] Contributor elsewhere (D)** | Nothing to build; the per-branch workflows already fit | One answer now | Same |
| **[5] Not known yet** | Nothing is built; asked again before 2027Q1 | A second ask later | None |

Interim: build nothing; the findings above stand.

Question 2, when S1 names other authors. `docs/constraints.md` S1 today speaks of "a same-uid loop" only; the owner has said a coworker is an honest author and a stranger is not.

| Option | What it means | Cost to you | If it's wrong |
|---|---|---|---|
| **[1] Now, in Next 7** | The amend pass proposes S1 wording for teammates and strangers | One ratification in Next 7 | Wording settled before any real case |
| **[2] At the first multi-author repo** | S1 stays; that repo's own constraints doc says it | Nothing now | Loops there decide with S1 unspoken |
| **[3] Never in this repo** | Each repo's own `docs/constraints.md` carries it | Nothing | Gate comments that cite S1 stay one-author |

Interim: S1 unchanged.
