# Watching

Watches the agents own and close: conditions and events being waited on, moved
out of `questions.md` (decision 040). Same entry grammar; a closed watch gets
Status ANSWERED and moves under `## Closed`.

| Route | Meaning |
|---|---|
| `deferred` | Waiting on an event that has not happened. |
| `trigger` | A condition being watched, not a question yet. |

Maintained by `~/.claude/scripts/questions.sh` (`check` · `index` · `migrate`); the index below is generated.

## Index

<!-- index:start -->
| ID | Needs | Question | Opened |
|---|---|---|---|
| [Q-067](#q-067--regenerate-skill-eval-reports) | deferred | Q-067: met — the A8 measurement it waited on ran and merged (eddcaf16, Q-320 [1]); the regeneration quest... | 2026-09-26 |
| [Q-098](#q-098--global-allowlist-after-sandbox) | deferred | Q-098: met — closed without the list: the auto-approve hook it was built for is gone (Q-475 [1], merged 0... | 2026-09-28 |
| [Q-167](#q-167--post-install-host-probes) | deferred | At the next release whose install re-blesses, ask the owner for the hint text that the fresh bless prints b... | 2026-10-15 |
| [Q-276](#q-276--q272-return-with-data) | deferred | Return the run-or-refuse question (Q-272: what the test-confinement script does when it has only its weak t... | 2026-11-11 |
| [Q-322](#q-322--quarterly-threat-model-walkthrough-due) | deferred | Q-322: met — the owner's T12 verdict came first (Q-327 [2], `docs/human-author/answers-11-20-26.txt` line... | 2026-11-19 |
| [Q-351](#q-351--threat-model-walkthrough-2027-q1-due) | deferred | Bring the next quarterly threat-model walkthrough back as a `you: walkthrough` entry when it falls due (Q-3... | 2026-11-20 |
| [Q-382](#q-382--self-merge-briefs-after-review-answer) | deferred | Q-382: met — `docs/working/questions-archive.md` on main (8532febe) holds the heading for Q-377, and the ... | 2026-11-25 |
| [Q-393](#q-393--gradle-fronting-host-probe) | deferred | Q-393: met — the five lines are on record in this entry, sent back 2026-12-15 (answers file under Q-458, ... | 2026-12-01 |
| [Q-496](#q-496--git-exec-state-release-checks) | deferred | Q-496: met — both checks passed on the image e14b31f8. Check 1: both files `root:root 555` (iteration 202... | 2026-12-22 |
| [Q-497](#q-497--loop-spend-revisit-2026-12-27) | deferred | Q-497: met — the owner answered before the cycle asked: `docs/human-author/direction-12-28-26.txt` (85512... | 2026-12-22 |
| [Q-511](#q-511--mod-check-at-launch-host-run) | deferred | Q-511: met — the owner's lines, sent back in session 2026-12-25 after the Q-528 install, show the pass: t... | 2026-12-23 |
| [Q-520](#q-520--subagent-refusal-after-release) | deferred | After the release that holds 30f1c08c is installed: are background agents' shell commands refused instead o... | 2026-12-23 |
| [Q-529](#q-529--guard-no-space-after-release) | deferred | Q-529: met — in the image 8e4c1ed1, with the session marked as having fetched a page, the guard asks abou... | 2026-12-24 |
| [Q-530](#q-530--dev-cycle-read-back-works) | deferred | Q-530: met — six summaries (in effect 2026-12-30 at 01:45, 02:10, 03:27, 04:21, 04:43 and 05:48 UTC) cut ... | 2026-12-24 |
| [Q-531](#q-531--review-briefs-recount) | deferred | A month after the release, do review agents still get pointed at the reviewed branch's own skill files? | 2026-12-24 |
| [Q-535](#q-535--scratch-pass-and-hook-removal-after-release) | deferred | Q-535: met — both halves, in the image 8e4c1ed1: (1) in a session marked as having fetched a page, the gu... | 2026-12-24 |
| [Q-540](#q-540--installed-review-rules-after-release) | deferred | A month after the release, do build loops judge their work by the installed review rules, not by their own ... | 2026-12-24 |
| [Q-546](#q-546--push-back-line-in-use) | deferred | A month after a release carries it, does any agent prompt use the new line that lets an agent say "this bri... | 2026-12-25 |
| [Q-549](#q-549--wrong-brief-stop-after-release) | deferred | After a release carries it, does a build ever stop because its brief is wrong, and does the cycle settle th... | 2026-12-25 |
| [Q-552](#q-552--options-table-warning-after-release) | deferred | Q-552: met — the eleven questions opened since the release (Q-553 to Q-563) all have their options table ... | 2026-12-25 |
| [Q-564](#q-564--memory-discard-in-running-container) | deferred | After the release that installs 9eefdc89, does a discard in the launcher's memory review really clear what ... | 2026-12-29 |
| [Q-574](#q-574--priority-list-after-release) | deferred | After the release that carries the priority levels (899f77da), has the cycle created the list the owner sor... | 2026-12-29 |
| [Q-161](#q-161--revive-hermeticity-layer2-after-q125) | trigger | When Q-125's sandbox merges (bwrap in the cc-isolated image), decision 017's T2 fires: revive hermeticity l... | 2026-10-14 |
| [Q-262](#q-262--merge-approval-revisit) | trigger | Q-262: met — merge entries exceeded 11 a week in 3 of the 4 weekly digests after 2026-11-06: 8 (2026-11-1... | 2026-11-06 |
| [Q-264](#q-264--gloss-rule-falsifier) | trigger | Q-264: met — counted on 2026-11-11 at five entries opened since the install (Q-269 to Q-273): the falsifi... | 2026-11-06 |
| [Q-275](#q-275--self-answer-plan-after-q272) | trigger | Q-275: met — the owner answered Q-272 on 2026-11-11 with [1] "to start" (run and warn). The exception is ... | 2026-11-11 |
| [Q-301](#q-301--test-confinement-fallback-reachable) | trigger | Bring the test-confinement script's run-or-refuse question (`scripts/confine-tests.sh`: run under `unshare`... | 2026-11-18 |
| [Q-313](#q-313--live-verify-merge-of-main-stop) | trigger | Reopen the dropped roadmap Idea "The live-verify hook reads a merge commit's staged diff against HEAD only"... | 2026-11-19 |
| [Q-331](#q-331--write-guard-claude-worktree-live-check) | trigger | Record the live check of the write-guard fix in 61122f34 (Q-326 [1]: `hooks/guard-trusted-writes.py` judges... | 2026-11-20 |
| [Q-334](#q-334--constraint-cited-routing-revisit) | trigger | Reopen "a judgment entry's 'Why it's yours' quotes the constraint it relies on" if a second case appears of... | 2026-11-20 |
| [Q-338](#q-338--parked-shell-removal-observable) | trigger | Q-338: met — all six build loops this session dispatched on 2026-11-26 were each refused one Bash call wi... | 2026-11-20 |
| [Q-346](#q-346--loop-idle-on-unanswered-tool-call) | trigger | Q-346: met — the last transcript lines of two review subagents are Bash `tool_use` calls with no result u... | 2026-11-20 |
| [Q-347](#q-347--second-toolchain-cache-loss) | trigger | Bring back a per-project cache volume (belegarth-herald's harness feedback F-013: toolchain caches wiped on... | 2026-11-20 |
| [Q-355](#q-355--decision-040-asks-per-day) | trigger | Q-355: met — its third condition: among the 32 merge entries opened from 2026-11-20 to 2026-11-25 (counte... | 2026-11-20 |
| [Q-381](#q-381--asks-load-after-rerun) | trigger | Q-381: met — `docs/working/weekly/2026-12-21.md` read at d738557c: 26 merge entries for 26 landings, and ... | 2026-11-25 |
| [Q-387](#q-387--live-verify-trailer-gap) | trigger | Reopen the roadmap Idea "live-verify-gate: commits it does not see" if a commit lands on main that changes ... | 2026-11-26 |
| [Q-413](#q-413--approval-carry-build-trigger) | trigger | Build the approval carry (unit B of `docs/working/research-2026-12-02-approval-carries-to-unchanged-tip.md`... | 2026-12-02 |
| [Q-446](#q-446--merge-approval-revisit-3) | trigger | Ask again whether a gate-only build-loop change may land with the release paste as your approval, if merge ... | 2026-12-09 |
| [Q-457](#q-457--linux-sandbox-new-repositories) | trigger | Has Claude Code shipped a Linux way for sandboxed sessions to create and commit in new or foreign git workt... | 2026-12-14 |
| [Q-476](#q-476--claude-code-version-moves-past-2-1-347) | trigger | Q-476: met — the container's Claude Code is 2.1.348 (`/usr/local/share/npm-global/lib/node_modules/@anthr... | 2026-12-14 |
| [Q-482](#q-482--by-choice-briefs-after-the-bound) | trigger | After the release that carries the "review by choice" bound (merged at aea56a73 on Q-477 [1]), does a cycle... | 2026-12-15 |
| [Q-489](#q-489--claude-code-version-moves-past-2-1-348) | trigger | Q-489: met — `claude --version` in the container printed `2.1.354 (Claude Code)` on 2026-12-21 (iteration... | 2026-12-15 |
| [Q-492](#q-492--claude-code-version-moves-past-2-1-354) | trigger | Has the container's Claude Code moved past the version the 2026-12-22 probe re-run measured (2.1.354 when i... | 2026-12-21 |
| [Q-494](#q-494--managed-mods-file-seen-working) | trigger | Q-494: met — both observations made in the image `09bb6e06`, Claude Code 2.1.357, on 2026-12-23: the sett... | 2026-12-21 |
| [Q-498](#q-498--asks-load-after-second-rerun) | trigger | Reopen the question of how many asks reach the owner if one of the four conditions below is met. It was ans... | 2026-12-22 |
| [Q-499](#q-499--merge-entries-nothing-forced) | trigger | Does the owner still get a merge entry for a branch that could have merged itself, with no reason that the ... | 2026-12-22 |
| [Q-509](#q-509--dispatch-before-check-ends-works) | trigger | Q-509: met — the answer is no by this watch's own number: of the 7 iterations counted (2026-12-24-0344, 2... | 2026-12-23 |
| [Q-519](#q-519--open-points-line-falsifier) | trigger | Q-519: met — read at the weekly digest of 2026-12-29: 14 answered merge entries carry the line (Q-522, Q-... | 2026-12-23 |
| [Q-536](#q-536--decision-block-after-trim) | trigger | Was it a mistake to shorten how the divergent-design workflow shows a decision (Q-532 [1], merged 470a7441)? | 2026-12-24 |
<!-- index:end -->

## Open

### Q-457 · linux-sandbox-new-repositories
**Needs:** trigger · **Opened:** 2026-12-14 · **Status:** OPEN

Has Claude Code shipped a Linux way for sandboxed sessions to create and commit in new or foreign git worktrees? That would remove decision-log row 88's reason for running cc-isolated without the Bash sandbox ("worktree usage is too important").

- **Read:** decision-log row 88 (`docs/decisions/log.md`) · `docs/working/triage-2026-12-14-duet-audits.md` (the native-features audit's item 4: per the audit, 2.1.323 made `git worktree add` and commits in foreign worktrees fail read-only in the sandbox, and 2.1.346's `sandbox.allowNewRepositories` is macOS-only).
- **Interim:** no sandbox, per row 88. The condition: a Claude Code changelog or docs line that gives Linux sandboxes the worktree write access, seen by the Duet drift-check routine (which posts to the owner) or by a session with egress. When it fires, this becomes a `you: judgment` entry on reopening row 88, not a change.

### Q-161 · revive-hermeticity-layer2-after-q125
**Needs:** trigger · **Opened:** 2026-10-14 · **Status:** OPEN

When Q-125's sandbox merges (bwrap in the cc-isolated image), decision 017's T2 fires: revive hermeticity layer 2 as an in-session gate, and re-run decision 014's layer-3 per-suite confinement RPI, reconsidering its pruned candidate 15. 014 T3 has already fired: the Q-126 host probe showed bwrap starting on WSL2 under Q-125's seccomp profile.

- **Read:** `docs/decisions/014-secure-tool-guidance-layers.md` and `docs/decisions/017-polyglot-test-hermeticity.md` (Revisit triggers) · Q-126 in the archive · Q-125
- **Interim:** nothing changes until Q-125 merges. The condition: `command -v bwrap` succeeds in a cc-isolated session on main's image.
- **2026-11-11:** Q-125 merged at 3cd6d9bb (Q-267 [1]). The image a session runs is still the old one, so the condition waits on the release (Q-273) and a new sandbox launch.
- **2026-11-12, later:** the owner chose to keep no sandbox (decision-log row 88). This watch is dormant unless `bwrap` returns to the image some other way.
- **2026-11-12:** the sandbox was rolled back (7caea26d, Q-277 [3]), and the revert took `bwrap` out of the image, so the condition cannot be met until the sandbox returns. The image sessions run (80b7dabe) has no `bwrap`.

### Q-301 · test-confinement-fallback-reachable
**Needs:** trigger · **Opened:** 2026-11-18 · **Status:** OPEN

Bring the test-confinement script's run-or-refuse question (`scripts/confine-tests.sh`: run under `unshare` after a warning, or refuse, when `bwrap` is unusable) back to the owner once an answer could change what the script does.

- **Read:** `docs/working/research-2026-11-18-rewrite-q278.md` (why it was withdrawn, and what the returning entry must hold) · Q-272 in `docs/working/questions-archive.md`, Q-278 and fyi Q-300 in `docs/working/questions.md` (or the archive once answered) · decision-log rows 87 and 88 (`docs/decisions/log.md`)
- **Condition** (any one, checked each iteration in the watches step):
  (a) a build loop's research doc, a review or a cycle record, added or changed since the last iteration, quotes a line the script printed in a run: `confine-tests: primitive available:` or `falling back to the unshare primitive` (`rg -l` over those files under `docs/`, excluding `docs/working/questions*.md`, `docs/working/watching.md` and `docs/working/research-2026-11-18-rewrite-q278.md`, which quote the strings to describe this watch);
  (b) `command -v bwrap` succeeds in a session;
  (c) a CI job, host step or hook starts calling `scripts/confine-tests.sh` (a new caller outside build-loop test steps and `test/scripts/confine-tests.bats`).
- **Interim:** the owner's Q-272 answer stands: when only `unshare` works, the script warns and runs. A loop that meets the fallback quotes its line in its research doc (that is condition (a)); it does not build a refusal and does not file the fallback as a new H2 finding. No line is added to `docs/constraints.md` while this is open.
- **When it fires:** file a `you: judgment` entry. Its first line names the test-confinement script and says it is not Claude Code's Bash sandbox; it uses that one name throughout. Its options are run and warn (with the `docs/constraints.md` line it needs, drafted), refuse (a loop then falls back to the unconfined run plus `scripts/hermeticity-lint`), and do not confine tests at all (retire the script and the briefs' probe step), each with the costs observed by then and any count's undercount stated. Host facts go in a separate `you: terminal` entry. Then close this watch.

### Q-167 · post-install-host-probes
**Needs:** deferred · **Opened:** 2026-10-15 · **Status:** OPEN

At the next release whose install re-blesses, ask the owner for the hint text that the fresh bless prints before any probe. Its four other checks passed on 2026-11-03 and 2026-11-07.

- **Moved here 2026-11-18** from `you: terminal`, on the owner's go-ahead in session: the hint shows only during an install that re-blesses, so there was nothing for the owner to run until then. Full record: `docs/working/history-terminal-entries-2026-11-18.md`.
- **Condition:** the cycle files an `image-lag` release entry (dev-cycle step 0.1). That entry then adds one line asking the owner to paste the bless output's `Verified live:` and `Next:` lines, and `cc-isolated --list`'s `Blessed config` line, before running any probe. Pass: `Verified live:  NO — a bless is a review, not a test.`, `Next: cc-isolated --probe-only <repo>` alone on its line, and `--list` showing `verified live: NO (run: cc-isolated --probe-only <repo>)`.
- **Interim:** the rebuild-hint commits keep `Live-verified: no`; that output rests on bats. The second half (a probe marks the bless verified) is live-verified on bless 3c5dd7853cf7a3f9.
- **Closes:** when those pasted lines are on record here.
- **2026-11-19, iteration 0056 UTC:** the owner reports the 0feaf080 install did re-bless, but its output was too large to find the lines in, and the Q-303 entry's ask was hard to spot. The `--list` line is asked for alone in Q-316 (one grep). The bless's own `Verified live:` and `Next:` lines are gone with that output; at the next re-bless, the image-lag entry's paste ends with `| tee "$TMPDIR/install.log"` and asks for `grep -E 'Verified live:|^Next:' "$TMPDIR/install.log"`, a two-line answer.
- **2026-11-20:** the owner pasted Q-316's `--list` output: `Blessed config c9e7e4e468927b93 — verified live: yes`. A probe had already run since the bless, so the pre-probe `verified live: NO (run: cc-isolated --probe-only <repo>)` hint was not seen. Q-317's install (main 61122f34) came back `done` with no install log. All three lines are still unobserved, so this stays open. At the next image-lag entry, ask for the `tee`/`grep` two lines **and** `cc-isolated --list 2>&1 | grep -i 'blessed config'`, all run right after the install and before any probe.
- **At the next release:** only when the install re-blesses (the release changes a file under `devcontainer-config/` or `hooks/`): right after the install and before any probe, send back three lines, the bless output's `Verified live:` and `Next:` lines and the `Blessed config` line of `cc-isolated --list`. To catch the first two, add ` 2>&1 | tee "$TMPDIR/install.log"` after the paste's closing quote, then run `grep -E 'Verified live:|^Next:' "$TMPDIR/install.log"` and `cc-isolated --list 2>&1 | grep -i 'blessed config'`. (Written 2026-11-25 from the merged skill unit's note, 8a9f9a84; the release open that day, Q-374, changes neither directory, so it carries no ask.)
- **2026-12-25 (iteration 2026-12-25-2146 UTC):** the release entry Q-528 closed without these three lines, so the ask stands for the next release that re-blesses.
- **2026-12-29 (iteration 2026-12-29-1948 UTC):** the image e14b31f8 is installed. It carries a change under `devcontainer-config/` (11420039), so the install may have re-blessed, but the open release entry was written before that change and asked for nothing. The three lines are not on record, so the ask stands for the next release that re-blesses.

### Q-331 · write-guard-claude-worktree-live-check
**Needs:** trigger · **Opened:** 2026-11-20 · **Status:** OPEN

Record the live check of the write-guard fix in 61122f34 (Q-326 [1]: `hooks/guard-trusted-writes.py` judges an edit inside a `.claude/` linked worktree by its path within that worktree). Its commit says `Live-verified: no`.

- **Read:** Q-317 (image-lag) in `docs/working/questions-archive.md`, the release that installed it, answered `done` with no `guard:` line · Q-326 in the same archive.
- **Condition:** the owner, or a session record, reports what happened in a web-tainted session (one that has run a web search) on the installed image: an ordinary file edit inside a `.claude/worktrees/` worktree, and an edit to that worktree's CLAUDE.md.
- **Pass:** the ordinary edit applies with no ask, and the CLAUDE.md edit still asks. Anything else becomes a fix.
- **Interim:** the fix rests on bats (`test/hooks/guard-trusted-writes.bats`). Worktrees under `.worktrees/` never asked, so the cycle's own work does not depend on it. Not routed to the owner as a terminal entry: the owner's normal math-research work produces the observation, so it needs no extra session.
- **Closes:** when that report is recorded here.

### Q-313 · live-verify-merge-of-main-stop
**Needs:** trigger · **Opened:** 2026-11-19 · **Status:** OPEN

Reopen the dropped roadmap Idea "The live-verify hook reads a merge commit's staged diff against HEAD only" if a build loop or session is ever stopped by `hooks/live-verify-gate.sh` (the hook that asks for a `Live-verified:` trailer on enforcement-file commits) while merging main into its branch.

- **Read:** `docs/working/research-2026-11-19-live-verify-merge-head-count.md` (the count, 4 of 108 merges in the case, none stopped; its Recommendation section holds the fix sketch and bypass list).
- **Condition:** a `blocked` or `stopped` marker, or a cycle record, names this hook during a merge of main.
- **Interim:** nothing is built; such merges carry `Live-verified: no — merge of main; main's commit carries its own trailer`, which the hook accepts.

### Q-334 · constraint-cited-routing-revisit
**Needs:** trigger · **Opened:** 2026-11-20 · **Status:** OPEN

Reopen "a judgment entry's 'Why it's yours' quotes the constraint it relies on" if a second case appears of an owner entry sent to the owner on a constraint that does not cover it.

- **Read:** `docs/working/research-2026-11-20-why-its-yours-constraint-research.md` (merged 6a07b026: in this repo 0 of 153 "Why it's yours" lines cite a constraint by number, and the two entries routed by one, Q-272 and Q-278 on H2, cover their case; the one reported miss is philosophy-research's F-007, Q-133 there, written before the gloss rule of decision-log row 84) · F-007 in `docs/working/feedback/philosophy-research.md`.
- **Condition** (either): a harness-feedback entry from any repo, after F-007, reports a judgment entry routed by a constraint that does not cover the case; or a session in philosophy-research runs the research doc's count there and finds a second such entry.
- **When it fires:** brief the doc's runner-up as a review brief: one clause added to the global instructions' "Gloss every reference" rule (`global-instructions/CLAUDE.md`), so an entry that relies on a constraint quotes its line. Then close this watch.
- **Interim:** no rule; entries follow the existing gloss rule. Held here, not as a decision-log row, because `docs/decisions/` is the owner's file and the cycle does not write it.

### Q-347 · second-toolchain-cache-loss
**Needs:** trigger · **Opened:** 2026-11-20 · **Status:** OPEN

Bring back a per-project cache volume (belegarth-herald's harness feedback F-013: toolchain caches wiped on every harness update) if a second project reports losing a toolchain cache to an update.

- **Read:** `docs/working/research-2026-11-20-harness-feedback-triage.md`, section "herald F-013" (status quo by divergent design; the project works around it) · F-013 in `docs/working/feedback/belegarth-herald.md`. Note for that project: the shared base image already ships the Android SDK to every project by design (decision log row 19).
- **Condition:** a harness-feedback entry from a second project, or a cycle record here, reports a cache or toolchain state lost on a harness update.
- **When it fires:** a review brief for the per-project cache volume (the herald divergent design's recommended option), with the enforcement-file trailer it needs.
- **Interim:** projects keep caches on the `~/.claude` volume themselves, as herald does.

### Q-351 · threat-model-walkthrough-2027-q1-due
**Needs:** deferred · **Opened:** 2026-11-20 · **Status:** OPEN

Bring the next quarterly threat-model walkthrough back as a `you: walkthrough` entry when it falls due (Q-340 [1]: one each quarter).

- **Read:** `docs/working/research-2026-11-20-threat-model-walkthrough-prep.md` (the first one's table, checks and script); `docs/working/research-2026-12-22-threat-model-checks-refresh.md` (replaces checks C2, C3 and C8, row R2, row R8's trigger and the "4-7 | R2" script line; the entry filed in February names it too, and its Time line says that a session runs C2 and C3 beforehand); Q-350 (the first walkthrough).
- **Condition:** the first cycle iteration on or after 2027-02-20.
- **When it fires:** refresh the table from the decision records and questions files since the last walkthrough (a research brief like the first), file the entry, and open the next quarter's watch. Then close this one.
- **Also revisit:** R12 (constraints-builder trusts the repo's git config), since the owner expects multi-author repos in 2027Q1 (Q-350 R12 [1]); see roadmap Next 4, multi-author repo setups.
- **Interim:** nothing is scheduled; Q-350 is the current walkthrough.

### Q-387 · live-verify-trailer-gap
**Needs:** trigger · **Opened:** 2026-11-26 · **Status:** OPEN

Reopen the roadmap Idea "live-verify-gate: commits it does not see" if a commit lands on main that changes a file `hooks/live-verify-gate.sh` gates (the hook that asks for a `Live-verified:` or `Host-tool-tested:` trailer on enforcement files and host tools) and carries no trailer of that file's kind.

- **Read:** Q-379 in `docs/working/questions-archive.md` (the owner's answer [1]: leave the hook as it is, say so, watch) · `docs/working/research-2026-11-26-live-verify-trailer-scan.md`, section "For the dev cycle" (how to read each line the script prints) · the header of `scripts/live-verify-trailer-scan.sh` (what it leaves out and what it over-reports).
- **When it is read:** at every step 3 (watched questions) that runs.
- **Check:** from a checkout of main, `bash scripts/live-verify-trailer-scan.sh CURSOR`, under `timeout`, CURSOR being the `next-cursor` of the latest dated line in this entry. Each reading adds one dated line here: the script's last line (`scanned CURSOR..TIP commits=N missing=M next-cursor=TIP`). An exit status other than 0, or no `scanned` last line, means the watch was not checked: no line is added, the cycle record says why, and the reading is tried again at the next step 3 that runs.
- **Met when:** a reading prints a `missing` or `missing-merge` line for a commit that, when read (`git show SHA`), changes more than comments or blank lines in the gated file it names. The script lists comment-only changes too, and the hook asks those for no trailer; such a line is noted in the dated line and does not meet the watch.
- **When it fires:** file one `you: judgment` entry that quotes the commit and puts the choice Q-379 put off back to the owner (check trailers where a build-loop branch lands, or make the hook follow the commit's directory; both are sketched in `docs/working/research-2026-11-25-live-verify-gate-outside-repo-test.md`, "The fix brief"). Then close this watch.
- **Interim:** the hook stays as it is. It does not see a commit made as `git -C DIR commit` or `cd DIR && git commit` from another directory, which is how every build loop and the dev cycle commit; such commits carry their trailer by the briefs' own rule.
- **For briefs:** a brief that changes `hooks/live-verify-gate.sh` beyond its comment lines lists `scripts/live-verify-trailer-scan.sh` and `test/scripts/live-verify-trailer-scan.bats` in its paths: the suite pins a digest of the hook's code, and the script reads the hook's two pattern lines.
- **2026-11-26 (iteration 2218 UTC), first reading:** `scanned 088bc6fa55eb9d291251d1d22045cddc60f8aaf0..f07263915e075d05f8f77d806c2ca45c1d065a20 commits=22 missing=0 next-cursor=f07263915e075d05f8f77d806c2ca45c1d065a20`. Before it, the build loop's own run from d5fa26c1 (2026-10-20, the day the last gated file was listed) to 088bc6fa listed nothing in 2083 commits.
- **2026-11-26 (iteration 2253 UTC):** `scanned f07263915e075d05f8f77d806c2ca45c1d065a20..c55b3a95c796913794e040a8f0761e0e9d4ed5a1 commits=5 missing=0 next-cursor=c55b3a95c796913794e040a8f0761e0e9d4ed5a1`. Not met.
- **2026-11-26 (iteration 2332 UTC):** `scanned c55b3a95c796913794e040a8f0761e0e9d4ed5a1..b375a6bfe9d3a1b5741514fbb814b081da2e6d03 commits=19 missing=0 next-cursor=b375a6bfe9d3a1b5741514fbb814b081da2e6d03`. Not met.
- **2026-12-01 (iteration 2026-12-01-1858 UTC):** `scanned b375a6bfe9d3a1b5741514fbb814b081da2e6d03..26824ebefe9a97d955463af51f3679e9bf19b188 commits=24 missing=0 next-cursor=26824ebefe9a97d955463af51f3679e9bf19b188`. Not met.
- **2026-12-01 (iteration 2026-12-02-0003 UTC):** `scanned 26824ebefe9a97d955463af51f3679e9bf19b188..c6afa8bad87383ef1da3f0df1827a012e3df5905 commits=11 missing=0 next-cursor=c6afa8bad87383ef1da3f0df1827a012e3df5905`. Not met.
- **2026-12-01 (iteration 2026-12-02-0149 UTC):** `scanned c6afa8bad87383ef1da3f0df1827a012e3df5905..1205b9fa13b6ae90430993fe69903f00ab0c4a38 commits=52 missing=0 next-cursor=1205b9fa13b6ae90430993fe69903f00ab0c4a38`. Not met (b0570f92 changed `devcontainer-config/egress/android.txt` and carries its trailers).
- **2026-12-01 (iteration 2026-12-02-0218 UTC):** `scanned 1205b9fa13b6ae90430993fe69903f00ab0c4a38..31ed877778600730e62eadd35550656a994dfcb4 commits=6 missing=0 next-cursor=31ed877778600730e62eadd35550656a994dfcb4`. Not met.
- **2026-12-01 (iteration 2026-12-02-0626 UTC):** `scanned 31ed877778600730e62eadd35550656a994dfcb4..70cf29cbe24ccb6570be4f25185442cdc03ee94e commits=67 missing=0 next-cursor=70cf29cbe24ccb6570be4f25185442cdc03ee94e`. Not met.
- **2026-12-02 (iteration 2026-12-02-0806 UTC):** `scanned 70cf29cbe24ccb6570be4f25185442cdc03ee94e..259d4d91688d2b41b35bce91964099595bb7803a commits=21 missing=0 next-cursor=259d4d91688d2b41b35bce91964099595bb7803a`. Not met.
- **2026-12-02 (iteration 2026-12-02-0944 UTC):** `scanned 259d4d91688d2b41b35bce91964099595bb7803a..747d6ddb62e9d6ed50c2df3e2f4d042e808fb159 commits=62 missing=0 next-cursor=747d6ddb62e9d6ed50c2df3e2f4d042e808fb159`. Not met (127bf0c1, 9e59f2cf and d5070e26, merged at ffb176ce, change `hooks/live-verify-gate.sh` in comment lines only and are not listed).
- **2026-12-02 (iteration 2026-12-02-1011 UTC):** `scanned 747d6ddb62e9d6ed50c2df3e2f4d042e808fb159..d1e69205ed2087e7bc30f2074c496989ead0f504 commits=14 missing=0 next-cursor=d1e69205ed2087e7bc30f2074c496989ead0f504`. Not met.
- **2026-12-02 (iteration 2026-12-02-2031 UTC):** `scanned d1e69205ed2087e7bc30f2074c496989ead0f504..5b4ee2b1a8f9fad234af1914b0f3fe8a48c5f130 commits=75 missing=0 next-cursor=5b4ee2b1a8f9fad234af1914b0f3fe8a48c5f130`. Not met.
- **2026-12-02 (iteration 2026-12-02-2202 UTC):** `scanned 5b4ee2b1a8f9fad234af1914b0f3fe8a48c5f130..4dabe662c119b45694cfd9d98c907152dafd4cf5 commits=19 missing=0 next-cursor=4dabe662c119b45694cfd9d98c907152dafd4cf5`. Not met.
- **2026-12-02 (iteration 2026-12-02-2253 UTC):** `scanned 4dabe662c119b45694cfd9d98c907152dafd4cf5..8727da336428d9896cf23ac310ff28aa2f8815e4 commits=35 missing=0`.
- **2026-12-02 (iteration 2026-12-03-0718 UTC):** `scanned 8727da336428d9896cf23ac310ff28aa2f8815e4..87a3ef892c52703ffc68050b8bede1c9de7c64ad commits=147 missing=0 next-cursor=87a3ef892c52703ffc68050b8bede1c9de7c64ad`. Not met.
- **2026-12-03 (iteration 2026-12-03-0804 UTC):** `scanned 87a3ef892c52703ffc68050b8bede1c9de7c64ad..8b6283a155a8315e28828056500527423063e18c commits=2 missing=0 next-cursor=8b6283a155a8315e28828056500527423063e18c`. Not met.
- **2026-12-03 (iteration 2026-12-03-2354 UTC):** `scanned 8b6283a155a8315e28828056500527423063e18c..3ae0a0524e5baed743a457d8f2c310daa40b47d2 commits=5 missing=0 next-cursor=3ae0a0524e5baed743a457d8f2c310daa40b47d2`. Not met.
- **2026-12-03 (iteration 2026-12-04-0047 UTC):** `scanned 3ae0a0524e5baed743a457d8f2c310daa40b47d2..74b6698ce979ca92a10f2f2d2be5136b167098d6 commits=27 missing=0 next-cursor=74b6698ce979ca92a10f2f2d2be5136b167098d6`. Not met.
- **2026-12-03 (iteration 2026-12-04-0055 UTC):** `scanned 74b6698ce979ca92a10f2f2d2be5136b167098d6..ab327abf892feb2d796eaf1e622ca72e4f897fa5 commits=11 missing=0 next-cursor=ab327abf892feb2d796eaf1e622ca72e4f897fa5`. Not met.
- **2026-12-03 (iteration 2026-12-04-0135 UTC):** `scanned ab327abf892feb2d796eaf1e622ca72e4f897fa5..58188bfc5981e72b16beb4956cfc15d76a4ab291 commits=6 missing=0 next-cursor=58188bfc5981e72b16beb4956cfc15d76a4ab291`. Not met.
- **2026-12-06 (iteration 2026-12-06-2013 UTC):** `scanned 58188bfc5981e72b16beb4956cfc15d76a4ab291..c72cfe66419040dd29dbb7bedcd43399f82a5de3 commits=53 missing=0 next-cursor=c72cfe66419040dd29dbb7bedcd43399f82a5de3`. Not met.
- **2026-12-06 (iteration 2026-12-07-0501 UTC):** `scanned c72cfe66419040dd29dbb7bedcd43399f82a5de3..dd039a42712e87c4950a5b31020042db6fcc17d5 commits=35 missing=0 next-cursor=dd039a42712e87c4950a5b31020042db6fcc17d5`. Not met (dc54a442 changed `hooks/log-usage.sh` and carries its trailer).
- **2026-12-09 (iteration 2026-12-09-0910 UTC):** `scanned dd039a42712e87c4950a5b31020042db6fcc17d5..f1def2670c419c447795bd9b743a1978ab0e1112 commits=87 missing=0 next-cursor=f1def2670c419c447795bd9b743a1978ab0e1112`. Not met.
- **2026-12-09 (iteration 2026-12-09-1920 UTC):** `scanned f1def2670c419c447795bd9b743a1978ab0e1112..e72e38b40c0aa2d8c830ee6eef4253832a7b69f3 commits=30 missing=0 next-cursor=e72e38b40c0aa2d8c830ee6eef4253832a7b69f3`. Not met.
- **2026-12-09 (iteration 2026-12-09-2122 UTC):** `scanned e72e38b40c0aa2d8c830ee6eef4253832a7b69f3..84bd18dbb2ed59dd437866670686c9deac13e259 commits=18 missing=0 next-cursor=84bd18dbb2ed59dd437866670686c9deac13e259`. Not met.
- **2026-12-09 (iteration 2026-12-09-2207 UTC):** `scanned 84bd18dbb2ed59dd437866670686c9deac13e259..26b532af8d2cf7f5a0f15e9b0f60e1b17feba7f9 commits=4 missing=0 next-cursor=26b532af8d2cf7f5a0f15e9b0f60e1b17feba7f9`. Not met.
- **2026-12-09 (iteration 2026-12-10-0135 UTC):** `scanned 26b532af8d2cf7f5a0f15e9b0f60e1b17feba7f9..e0153779016ae9b3bc1db795865b34c5f7681863 commits=10 missing=0 next-cursor=e0153779016ae9b3bc1db795865b34c5f7681863`. Not met.
- **2026-12-09 (iteration 2026-12-10-0236 UTC):** `scanned e0153779016ae9b3bc1db795865b34c5f7681863..530b3b34423fb210120e280205b3a04e256c53f6 commits=20 missing=0 next-cursor=530b3b34423fb210120e280205b3a04e256c53f6`. Not met.
- **2026-12-09 (iteration 2026-12-10-0415 UTC):** `scanned 530b3b34423fb210120e280205b3a04e256c53f6..1e385d914a3423a230230dfee7b155ba8d404267 commits=19 missing=0 next-cursor=1e385d914a3423a230230dfee7b155ba8d404267`. Not met.
- **2026-12-09 (iteration 2026-12-10-0543 UTC):** `scanned 1e385d914a3423a230230dfee7b155ba8d404267..cb4f25454af7c45f9721e3456b833f31822ce660 commits=15 missing=0 next-cursor=cb4f25454af7c45f9721e3456b833f31822ce660`. Not met.
- **2026-12-10 (iteration 2026-12-10-0820 UTC):** `scanned cb4f25454af7c45f9721e3456b833f31822ce660..86b61f6e2c7e6494c12a0b2a97330bb4fd447cce commits=32 missing=0 next-cursor=86b61f6e2c7e6494c12a0b2a97330bb4fd447cce`. Not met.
- **2026-12-10 (iteration 2026-12-10-2059 UTC):** `scanned 86b61f6e2c7e6494c12a0b2a97330bb4fd447cce..a405d0f7e4208447c0cae70ec41a1ddd95debfba commits=13 missing=0 next-cursor=a405d0f7e4208447c0cae70ec41a1ddd95debfba`. Not met.
- **2026-12-15 (iteration 2026-12-15-2156 UTC):** `scanned a405d0f7e4208447c0cae70ec41a1ddd95debfba..554c19a732bc1df40ca39f3ce338fd16f35bccb3 commits=295 missing=0 next-cursor=554c19a732bc1df40ca39f3ce338fd16f35bccb3`. Not met.
- **2026-12-21 (iteration 2026-12-22-0014 UTC):** `scanned 554c19a732bc1df40ca39f3ce338fd16f35bccb3..794e9ce9869581bdd595bb93b50a51c77e4f5029 commits=39 missing=0 next-cursor=794e9ce9869581bdd595bb93b50a51c77e4f5029`. Not met.
- **2026-12-21 (iteration 2026-12-22-0127 UTC):** `scanned 794e9ce9869581bdd595bb93b50a51c77e4f5029..d738557ca94fdf894f6ce2ec7ae9cebc5408b4d1 commits=17 missing=0 next-cursor=d738557ca94fdf894f6ce2ec7ae9cebc5408b4d1`. Not met.
- **2026-12-21 (iteration 2026-12-22-0208 UTC):** `scanned d738557ca94fdf894f6ce2ec7ae9cebc5408b4d1..7aae10f7809c19aa71d5beceed42e0e4f43fa7bb commits=13 missing=0 next-cursor=7aae10f7809c19aa71d5beceed42e0e4f43fa7bb`. Not met.
- **2026-12-21 (iteration 2026-12-22-0252 UTC):** `scanned 7aae10f7809c19aa71d5beceed42e0e4f43fa7bb..54f4eb4cb6615624271a10f1704ada1b7237c52d commits=17 missing=0 next-cursor=54f4eb4cb6615624271a10f1704ada1b7237c52d`. Not met (the auto-approve narrowing, 54f4eb4c, changed a gated hook and carries its trailers).
- **2026-12-21 (iteration 2026-12-22-0350 UTC):** `scanned 54f4eb4cb6615624271a10f1704ada1b7237c52d..b5cb1e90b8cfe2bb9b02810b939dc752ccfdb51c commits=13 missing=0 next-cursor=b5cb1e90b8cfe2bb9b02810b939dc752ccfdb51c`. Not met.
- **2026-12-22 (iteration 2026-12-22-2140 UTC):** `scanned b5cb1e90b8cfe2bb9b02810b939dc752ccfdb51c..6977b1a4240e7f8f5c3ae26ec76f22940eb644b9 commits=72 missing=0 next-cursor=6977b1a4240e7f8f5c3ae26ec76f22940eb644b9`. Not met (the five approved merges change gated files and carry their trailers).
- **2026-12-22 (iteration 2026-12-23-0141 UTC):** `scanned 6977b1a4240e7f8f5c3ae26ec76f22940eb644b9..4b76eb9d44353bbccb34fe451bb978d6ecf9d87e commits=24 missing=0 next-cursor=4b76eb9d44353bbccb34fe451bb978d6ecf9d87e`. Not met.
- **2026-12-22 (iteration 2026-12-23-0311 UTC):** `scanned 4b76eb9d44353bbccb34fe451bb978d6ecf9d87e..10a6c6163330d3223f7ba9260e5b0cf312b3cddc commits=28 missing=0 next-cursor=10a6c6163330d3223f7ba9260e5b0cf312b3cddc`. Not met.
- **2026-12-22 (iteration 2026-12-23-0359 UTC):** `scanned 10a6c6163330d3223f7ba9260e5b0cf312b3cddc..11493706cea2974b858d6a62ba035eb5451d6259 commits=6 missing=0 next-cursor=11493706cea2974b858d6a62ba035eb5451d6259`. Not met.
- **2026-12-22 (iteration 2026-12-23-0454 UTC):** `scanned 11493706cea2974b858d6a62ba035eb5451d6259..31cd488e45a94c00e23e434ed5ff99da648236cc commits=14 missing=0 next-cursor=31cd488e45a94c00e23e434ed5ff99da648236cc`. Not met.
- **2026-12-22 (iteration 2026-12-23-0709 UTC):** `scanned 31cd488e45a94c00e23e434ed5ff99da648236cc..952b14ac1036d993d2dbc0aa2b9929ce99f396fa commits=23 missing=0 next-cursor=952b14ac1036d993d2dbc0aa2b9929ce99f396fa`. Not met.
- **2026-12-23 (iteration 2026-12-23-0815 UTC):** `scanned 952b14ac1036d993d2dbc0aa2b9929ce99f396fa..06bbffe0d469af8e63a94a984974f57958374810 commits=18 missing=0 next-cursor=06bbffe0d469af8e63a94a984974f57958374810`. Not met.
- **2026-12-23 (iteration 2026-12-23-0846 UTC):** `scanned 06bbffe0d469af8e63a94a984974f57958374810..6abe58a33f370bbf9b3ffeeea6ec8d55fe5f2f3e commits=16 missing=0 next-cursor=6abe58a33f370bbf9b3ffeeea6ec8d55fe5f2f3e`. Not met.
- **2026-12-23 (iteration 2026-12-23-0938 UTC):** `scanned 6abe58a33f370bbf9b3ffeeea6ec8d55fe5f2f3e..bc794782bd4a0c5f42ed99a9799318cdca5399ce commits=21 missing=0 next-cursor=bc794782bd4a0c5f42ed99a9799318cdca5399ce`. Not met.
- **2026-12-23 (iteration 2026-12-23-1038 UTC):** `scanned bc794782bd4a0c5f42ed99a9799318cdca5399ce..199f0c7d94b0ade2c6d6347682ceb42df9635846 commits=12 missing=0 next-cursor=199f0c7d94b0ade2c6d6347682ceb42df9635846`. Not met.
- **2026-12-23 (iteration 2026-12-23-1655 UTC):** `scanned 199f0c7d94b0ade2c6d6347682ceb42df9635846..3355c928bb707d1ecf46313f11b3f0aad280698a commits=56 missing=0 next-cursor=3355c928bb707d1ecf46313f11b3f0aad280698a`. Not met.
- **2026-12-23 (iteration 2026-12-23-1752 UTC):** `scanned 3355c928bb707d1ecf46313f11b3f0aad280698a..0068f9772952f12d68e8ac4072bd06f7c61dfb36 commits=29 missing=0 next-cursor=0068f9772952f12d68e8ac4072bd06f7c61dfb36`. Not met.
- **2026-12-23 (iteration 2026-12-23-1807 UTC):** `scanned 0068f9772952f12d68e8ac4072bd06f7c61dfb36..7a67210ecbf06f6244b06ef2615c92dd3e815ccc commits=11 missing=0 next-cursor=7a67210ecbf06f6244b06ef2615c92dd3e815ccc`. Not met.
- **2026-12-23 (iteration 2026-12-23-1852 UTC):** `scanned 7a67210ecbf06f6244b06ef2615c92dd3e815ccc..89cc0beb1bcef8f37f95af6cee61fce0fdfb4778 commits=5 missing=0 next-cursor=89cc0beb1bcef8f37f95af6cee61fce0fdfb4778`. Not met.
- **2026-12-23 (iteration 2026-12-23-1947 UTC):** `scanned 89cc0beb1bcef8f37f95af6cee61fce0fdfb4778..df8001a801809b4e2ba72b7572f9351d9b5d2f85 commits=19 missing=0 next-cursor=df8001a801809b4e2ba72b7572f9351d9b5d2f85`. Not met.
- **2026-12-23 (iteration 2026-12-23-2023 UTC):** `scanned df8001a801809b4e2ba72b7572f9351d9b5d2f85..ca7e8e0d0129490d8f90ff2edcd2cc1e152e4fef commits=14 missing=0 next-cursor=ca7e8e0d0129490d8f90ff2edcd2cc1e152e4fef`. Not met.
- **2026-12-23 (iteration 2026-12-23-2055 UTC):** `scanned ca7e8e0d0129490d8f90ff2edcd2cc1e152e4fef..382179949c1a92a3faed1f92cc9646896fda99be commits=27 missing=0 next-cursor=382179949c1a92a3faed1f92cc9646896fda99be`. Not met.
- **2026-12-23 (iteration 2026-12-23-2234 UTC):** `scanned 382179949c1a92a3faed1f92cc9646896fda99be..d1d2ec8fbd216b7b87fa8f634d0a2e18f722f89f commits=24 missing=0 next-cursor=d1d2ec8fbd216b7b87fa8f634d0a2e18f722f89f`. Not met.
- **2026-12-23 (iteration 2026-12-23-2342 UTC):** `scanned d1d2ec8fbd216b7b87fa8f634d0a2e18f722f89f..dfc0c67765bdf2a5e1c615358ebfa0d7216a65d0 commits=10 missing=0 next-cursor=dfc0c67765bdf2a5e1c615358ebfa0d7216a65d0`. Not met.
- **2026-12-23 (iteration 2026-12-24-0040 UTC):** `scanned dfc0c67765bdf2a5e1c615358ebfa0d7216a65d0..d3a04bd7c48248e9e460d90a01dbfb84a82cf6ad commits=11 missing=0 next-cursor=d3a04bd7c48248e9e460d90a01dbfb84a82cf6ad`. Not met.
- **2026-12-23 (iteration 2026-12-24-0230 UTC):** `scanned d3a04bd7c48248e9e460d90a01dbfb84a82cf6ad..cde93201b41eacbdf102076fae28cb7cd05c0edd commits=65 missing=0 next-cursor=cde93201b41eacbdf102076fae28cb7cd05c0edd`. Not met.
- **2026-12-23 (iteration 2026-12-24-0244 UTC):** `scanned cde93201b41eacbdf102076fae28cb7cd05c0edd..1fba01f10628610f5b7087e1cb0a28bcf7575efd commits=6 missing=0 next-cursor=1fba01f10628610f5b7087e1cb0a28bcf7575efd`. Not met.
- **2026-12-23 (iteration 2026-12-24-0313 UTC):** `scanned 1fba01f10628610f5b7087e1cb0a28bcf7575efd..30f1c08c6243aaeacb5abdf473a5fca59422ba8b commits=33 missing=0 next-cursor=30f1c08c6243aaeacb5abdf473a5fca59422ba8b`. Not met.
- **2026-12-23 (iteration 2026-12-24-0344 UTC):** `scanned 30f1c08c6243aaeacb5abdf473a5fca59422ba8b..09bb6e068d22370a1af5e0b41277464e21595304 commits=2 missing=0 next-cursor=09bb6e068d22370a1af5e0b41277464e21595304`. Not met.
- **2026-12-24 (iteration 2026-12-24-0835 UTC):** `scanned 09bb6e068d22370a1af5e0b41277464e21595304..587faf6f50f3ca70ef0e73d9fd494aef9aaad3bd commits=42 missing=0 next-cursor=587faf6f50f3ca70ef0e73d9fd494aef9aaad3bd`. Not met.
- **2026-12-24 (iteration 2026-12-24-2144 UTC):** `scanned 587faf6f50f3ca70ef0e73d9fd494aef9aaad3bd..07173485b205ec262b612b75c147465c4ddac816 commits=64 missing=0 next-cursor=07173485b205ec262b612b75c147465c4ddac816`. It also printed the note that the hook's patterns differ between the cursor and the tip, expected once after 490642fb. Not met.
- **2026-12-24 (iteration 2026-12-24-2227 UTC):** `scanned 07173485b205ec262b612b75c147465c4ddac816..ac85a317ceff97bf82327c686e68f7f77857a628 commits=5 missing=0 next-cursor=ac85a317ceff97bf82327c686e68f7f77857a628`. Not met.
- **2026-12-24 (iteration 2026-12-24-2352 UTC):** `scanned ac85a317ceff97bf82327c686e68f7f77857a628..e526ac9254c4db53397380bb08f745e7abf35a5a commits=45 missing=0 next-cursor=e526ac9254c4db53397380bb08f745e7abf35a5a`. Not met.
- **2026-12-24 (iteration 2026-12-25-0322 UTC):** `scanned e526ac9254c4db53397380bb08f745e7abf35a5a..b9d51dc8fe2acb8c4a6bd89fe803e6991e1f77f4 commits=12 missing=0 next-cursor=b9d51dc8fe2acb8c4a6bd89fe803e6991e1f77f4`. Not met.
- **2026-12-24 (iteration 2026-12-25-0454 UTC):** `scanned b9d51dc8fe2acb8c4a6bd89fe803e6991e1f77f4..a9a6ebb9d95df1aaa9417d94bdb57f4312173d37 commits=20 missing=0 next-cursor=a9a6ebb9d95df1aaa9417d94bdb57f4312173d37`. Not met.
- **2026-12-25 (iteration 2026-12-25-0942 UTC):** `scanned a9a6ebb9d95df1aaa9417d94bdb57f4312173d37..b73ac8a74d0956fcf5833ee516cdf4c4c7cd8f4d commits=25 missing=0 next-cursor=b73ac8a74d0956fcf5833ee516cdf4c4c7cd8f4d`. Not met.
- **2026-12-25 (iteration 2026-12-25-2146 UTC):** `scanned b73ac8a74d0956fcf5833ee516cdf4c4c7cd8f4d..c86d14083254e2fbfa3d5be8ec571e77d5d664fa commits=12 missing=0 next-cursor=c86d14083254e2fbfa3d5be8ec571e77d5d664fa`. Not met.
- **2026-12-25 (iteration 2026-12-25-2244 UTC):** `scanned c86d14083254e2fbfa3d5be8ec571e77d5d664fa..c74949d94c933d09c9aa2474ae632939c35cda44 commits=17 missing=0 next-cursor=c74949d94c933d09c9aa2474ae632939c35cda44`. Not met.
- **2026-12-25 (iteration 2026-12-26-0146 UTC):** `scanned c74949d94c933d09c9aa2474ae632939c35cda44..c9669a5f7a34f3657e1352007b1633d4b7f9efd8 commits=18 missing=0 next-cursor=c9669a5f7a34f3657e1352007b1633d4b7f9efd8`. Not met.
- **2026-12-25 (iteration 2026-12-26-0231 UTC):** `scanned c9669a5f7a34f3657e1352007b1633d4b7f9efd8..091167bb9ada2a17da8bd17563f773c69bc0509d commits=22 missing=0 next-cursor=091167bb9ada2a17da8bd17563f773c69bc0509d`. Not met.
- **2026-12-25 (iteration 2026-12-26-0319 UTC):** `scanned 091167bb9ada2a17da8bd17563f773c69bc0509d..35ccbc5e637766ed23fc107a5e255245597f6ad9 commits=20 missing=0 next-cursor=35ccbc5e637766ed23fc107a5e255245597f6ad9`. Not met.
- **2026-12-25 (iteration 2026-12-26-0541 UTC):** `scanned 35ccbc5e637766ed23fc107a5e255245597f6ad9..b680c44de6a0519cac00057e0354dd9d6e9b2d11 commits=26 missing=0 next-cursor=b680c44de6a0519cac00057e0354dd9d6e9b2d11`. Not met.
- **2026-12-29 (iteration 2026-12-29-1948 UTC):** `scanned b680c44de6a0519cac00057e0354dd9d6e9b2d11..e14b31f89d6d2b4da56ea9ae1efcf8e0cf2a06b2 commits=59 missing=0 next-cursor=e14b31f89d6d2b4da56ea9ae1efcf8e0cf2a06b2`. Not met.
- **2026-12-29 (iteration 2026-12-29-2017 UTC):** `scanned e14b31f89d6d2b4da56ea9ae1efcf8e0cf2a06b2..d26de44a54a0066ecf2dd978f84ce7ae0d7cb046 commits=7 missing=0 next-cursor=d26de44a54a0066ecf2dd978f84ce7ae0d7cb046`. Not met.
- **2026-12-29 (iteration 2026-12-29-2126 UTC):** `scanned d26de44a54a0066ecf2dd978f84ce7ae0d7cb046..690938cee68e9488df7f8d6ef180e163279043eb commits=31 missing=0 next-cursor=690938cee68e9488df7f8d6ef180e163279043eb`. Not met.
- **2026-12-29 (iteration 2026-12-29-2250 UTC):** `scanned 690938cee68e9488df7f8d6ef180e163279043eb..a1b3ce012393e6ae852186b06e67874a271c9f91 commits=21 missing=0 next-cursor=a1b3ce012393e6ae852186b06e67874a271c9f91`. Not met.
- **2026-12-29 (iteration 2026-12-30-0011 UTC):** `scanned a1b3ce012393e6ae852186b06e67874a271c9f91..a62909828d1cf2f7d3de60ca9a3f4a773dd62879 commits=16 missing=0 next-cursor=a62909828d1cf2f7d3de60ca9a3f4a773dd62879`. Not met.
- **2026-12-29 (iteration 2026-12-30-0041 UTC):** `scanned a62909828d1cf2f7d3de60ca9a3f4a773dd62879..9085fabc4d6eb87b9687b2ddce7318a898edac74 commits=9 missing=0 next-cursor=9085fabc4d6eb87b9687b2ddce7318a898edac74`. Not met.
- **2026-12-29 (iteration 2026-12-30-0301 UTC):** `scanned 9085fabc4d6eb87b9687b2ddce7318a898edac74..67b5d795ff026688c3e2ca4293c06817b5f12191 commits=31 missing=0 next-cursor=67b5d795ff026688c3e2ca4293c06817b5f12191`. Not met.
- **2026-12-29 (iteration 2026-12-30-0359 UTC):** `scanned 67b5d795ff026688c3e2ca4293c06817b5f12191..27ca0bf5f7eed3a430f7933d2feb44226cff5537 commits=41 missing=0 next-cursor=27ca0bf5f7eed3a430f7933d2feb44226cff5537`. Not met.
- **2026-12-29 (iteration 2026-12-30-0553 UTC):** `scanned 27ca0bf5f7eed3a430f7933d2feb44226cff5537..74f722d0fbf3ff5442d497e9d7b5bc3c9194bc7d commits=58 missing=0 next-cursor=74f722d0fbf3ff5442d497e9d7b5bc3c9194bc7d`. Not met.
- **2026-12-29 (iteration 2026-12-30-0604 UTC):** `scanned 74f722d0fbf3ff5442d497e9d7b5bc3c9194bc7d..c6dbf7bdf60ed6f87b2f36e9133050fbed1aa921 commits=22 missing=0 next-cursor=c6dbf7bdf60ed6f87b2f36e9133050fbed1aa921`. Not met.
- **2026-12-29 (iteration 2026-12-30-0729 UTC):** `scanned c6dbf7bdf60ed6f87b2f36e9133050fbed1aa921..5754a007a640ca85238c5a830c1df899c070bac6 commits=31 missing=0 next-cursor=5754a007a640ca85238c5a830c1df899c070bac6`. Not met.
- **2026-12-30 (iteration 2026-12-30-0915 UTC):** `scanned 5754a007a640ca85238c5a830c1df899c070bac6..ce3802b05e217bbb0e108573385911739c13a460 commits=8 missing=0 next-cursor=ce3802b05e217bbb0e108573385911739c13a460`. Not met.

### Q-413 · approval-carry-build-trigger
**Needs:** trigger · **Opened:** 2026-12-02 · **Status:** OPEN

Build the approval carry (unit B of `docs/working/research-2026-12-02-approval-carries-to-unchanged-tip.md`, section 6) once two re-asks it would have carried turn up within 30 days of the failure-pattern union (unit A) merging, as the owner chose in Q-411 [1].

- **Read:** that research doc, sections 2, 3 and 6; Q-411 in `docs/working/questions-archive.md`.
- **Starts:** when the brief `docs/working/briefs/2026-12-02-gate-union-failure-patterns.md` reads `done` on main; the window is the 30 days after that merge's date. Before then, step 3 notes "not started".
- **When it is read:** at every step 3 that runs once the window has started and once `scripts/approval-reask-scan.sh` (brief `docs/working/briefs/2026-12-02-approval-reask-scan.md`) is on main: run it with `--since` the union's merge date, under `timeout`, from a checkout of main, and add one dated line with its count line. A run that exits non-zero adds no line; the record says why, and it is read again next time.
- **Met:** the count of `would-carry` re-asks dated inside the window reaches 2. Then file agent work: brief unit B as the research doc's section 6 plans it.
- **Closes unmet:** when the 30-day window ends under 2: close it here, and move the carry to Ideas as "parked (Q-411 [1])", what brings it back being a later scan's count.
- **2026-12-02 (iteration 2026-12-02-2351 UTC):** the scan script is on main (559e42c5); window not started (unit A waits on Q-414). Its baseline on this repo, `--since 2026-11-20`: `counts: code-changed=2 union-log=1 union-able=1 floor-path=1 would-carry=0 cannot-tell=0`.
- **2026-12-03 (iteration 2026-12-03-0014 UTC):** the window started: unit A merged at 36da6539 (committer date 2026-12-02) on Q-414 [1]; it ends 2027-01-01. It runs from the next image release (Q-392) for the gate's merge, but the count reads merge entries, so it starts now.
- **2026-12-03 (iteration 2026-12-03-0152 UTC):** the scan's fix (6d40d829) reads the failure-pattern list as unioned, so Q-361 moves from `union-able` to `union-log`; baseline now `counts: code-changed=2 union-log=2 union-able=0 floor-path=1 would-carry=0 cannot-tell=0`. The trigger counts only `would-carry`, so nothing else changes.
- **2026-12-02 (iteration 2026-12-03-0718 UTC):** `--since 2026-12-02`: `counts: code-changed=0 union-log=0 union-able=0 floor-path=0 would-carry=0 cannot-tell=0`. Not met.
- **2026-12-03 (iteration 2026-12-03-0804 UTC):** `--since 2026-12-02`: same counts, would-carry=0. Not met.
- **2026-12-03 (iteration 2026-12-03-2354 UTC):** `--since 2026-12-02`: `counts: code-changed=0 union-log=0 union-able=0 floor-path=0 would-carry=0 cannot-tell=0`. Not met.
- **2026-12-03 (iteration 2026-12-04-0047 UTC):** `--since 2026-12-02`: `counts: code-changed=0 union-log=0 union-able=0 floor-path=0 would-carry=0 cannot-tell=0`. Not met.
- **2026-12-03 (iteration 2026-12-04-0055 UTC):** `--since 2026-12-02`: `counts: code-changed=0 union-log=0 union-able=0 floor-path=0 would-carry=0 cannot-tell=0`. Not met.
- **2026-12-03 (iteration 2026-12-04-0135 UTC):** `--since 2026-12-02`: `counts: code-changed=0 union-log=0 union-able=0 floor-path=0 would-carry=0 cannot-tell=0`. Not met.
- **2026-12-06 (iteration 2026-12-06-2013 UTC):** `--since 2026-12-02`: `counts: code-changed=0 union-log=0 union-able=0 floor-path=0 would-carry=0 cannot-tell=0`. Not met.
- **2026-12-06 (iteration 2026-12-07-0501 UTC):** `--since 2026-12-02`: `counts: code-changed=0 union-log=0 union-able=0 floor-path=0 would-carry=0 cannot-tell=0`. Not met.
- **2026-12-07 (iteration 2026-12-08-0744 UTC):** `--since 2026-12-02`: `counts: code-changed=1 union-log=0 union-able=0 floor-path=0 would-carry=0 cannot-tell=0` (Q-425 to Q-430, the filter-driver branch, whose change against main differed). Not met.
- **2026-12-08 (iteration 2026-12-08-0825 UTC):** `--since 2026-12-02`: `counts: code-changed=1 union-log=0 union-able=0 floor-path=0 would-carry=0 cannot-tell=0`. Not met.
- **2026-12-09 (iteration 2026-12-09-0910 UTC):** `--since 2026-12-02`: `counts: code-changed=1 union-log=0 union-able=0 floor-path=0 would-carry=0 cannot-tell=0`. Not met.
- **Interim:** the carry is not built; an approved branch that comes back for a conflict gets a new merge entry, as today.
- **2026-12-09 (iteration 2026-12-09-1920 UTC):** `--since 2026-12-02`: `counts: code-changed=1 union-log=0 union-able=0 floor-path=0 would-carry=0 cannot-tell=0` (Q-430 re-asked Q-425 after the change against main differed). Not met.
- **2026-12-09 (iteration 2026-12-09-2122 UTC):** `--since 2026-12-02`: `counts: code-changed=1 union-log=0 union-able=0 floor-path=0 would-carry=0 cannot-tell=0` (Q-430 re-asked Q-425). Not met.
- **2026-12-09 (iteration 2026-12-09-2207 UTC):** `--since 2026-12-02`: `counts: code-changed=1 union-log=0 union-able=0 floor-path=0 would-carry=0 cannot-tell=0`. Not met.
- **2026-12-09 (iteration 2026-12-10-0135 UTC):** `--since 2026-12-02`: `counts: code-changed=1 union-log=0 union-able=0 floor-path=0 would-carry=0 cannot-tell=0`. Not met. (Behemoth Arsenal's harness feedback F-003, landed e0153779, reports the same friction in that repo; this watch counts this repo's re-asks only.)
- **2026-12-09 (iteration 2026-12-10-0236 UTC):** `--since 2026-12-02`: `counts: code-changed=1 union-log=0 union-able=0 floor-path=0 would-carry=0 cannot-tell=0`. Not met.
- **2026-12-09 (iteration 2026-12-10-0415 UTC):** `--since 2026-12-02`: `counts: code-changed=1 union-log=0 union-able=0 floor-path=0 would-carry=0 cannot-tell=0`. Not met (Q-450 merged on its first entry, no re-ask).
- **2026-12-09 (iteration 2026-12-10-0543 UTC):** `--since 2026-12-02`: `counts: code-changed=1 union-log=0 union-able=0 floor-path=0 would-carry=0 cannot-tell=0`. Not met.
- **2026-12-10 (iteration 2026-12-10-0820 UTC):** `--since 2026-12-02`: `counts: code-changed=1 union-log=0 union-able=0 floor-path=0 would-carry=0 cannot-tell=0`. Not met (Q-452 merged on its first entry, no re-ask).
- **2026-12-10 (iteration 2026-12-10-2059 UTC):** `--since 2026-12-02`: `counts: code-changed=1 union-log=0 union-able=0 floor-path=0 would-carry=0 cannot-tell=0`. Not met.
- **2026-12-15 (iteration 2026-12-15-0809 UTC):** scan not run in this session's cycles (the skill names no such command; steps 3 of 2026-12-15-0630 and 0743 read the count by hand as 0). Two approved merges were refused for a conflict with main on 2026-12-14 and sent back: Q-464 (the no-workflow baseline arm) and Q-468 (the remembered go-ahead probe). Neither has a second merge entry yet, so the count stays 0. Each will get one at its new tip; the baseline arm's loop reports the same patch id outside `docs/`, which would make its entry a re-ask the carry covers. Read again at the step 3 after those entries land.
- **2026-12-15 (iteration 2026-12-15-0817 UTC):** by hand, scan not run: Q-480 re-asks Q-468 (the remembered go-ahead probe) at a new tip after a merge of main; the branch's research doc is unchanged and its two conflicting reports moved byte-identical, so this is a re-ask the carry would have covered: 1 of 2, dated 2026-12-15, inside the window. Not met. The no-workflow baseline arm (Q-464) is next: its second merge entry follows Q-479's answer.
- **2026-12-21 (iteration 2026-12-22-0014 UTC):** `--since 2026-12-02`: `counts: code-changed=3 union-log=0 union-able=0 floor-path=0 would-carry=0 cannot-tell=0`. Not met. The scan reads Q-480 (which re-asks Q-468) as `code-changed`, so the hand count of 1 on 2026-12-15 does not stand: this watch counts only the scan's `would-carry`, which is 0 of 2.
- **2026-12-21 (iteration 2026-12-22-0127 UTC):** `--since 2026-12-02`: `counts: code-changed=3 union-log=0 union-able=0 floor-path=0 would-carry=0 cannot-tell=0`. Not met.
- **2026-12-21 (iteration 2026-12-22-0208 UTC):** `--since 2026-12-02`: `counts: code-changed=3 union-log=0 union-able=0 floor-path=0 would-carry=0 cannot-tell=0`. Not met.
- **2026-12-21 (iteration 2026-12-22-0252 UTC):** `--since 2026-12-02`: `counts: code-changed=3 union-log=0 union-able=0 floor-path=0 would-carry=0 cannot-tell=0`. Not met.
- **2026-12-21 (iteration 2026-12-22-0350 UTC):** `--since 2026-12-02`: `counts: code-changed=3 union-log=0 union-able=0 floor-path=0 would-carry=0 cannot-tell=0`. Not met.
- **2026-12-22 (iteration 2026-12-22-2140 UTC):** `--since 2026-12-02`: `counts: code-changed=3 union-log=0 union-able=0 floor-path=0 would-carry=0 cannot-tell=0`. Not met.
- **2026-12-22 (iteration 2026-12-23-0141 UTC):** `--since 2026-12-02`: `counts: code-changed=3 union-log=0 union-able=0 floor-path=0 would-carry=0 cannot-tell=0`. Not met.
- **2026-12-22 (iteration 2026-12-23-0311 UTC):** `--since 2026-12-02`: `counts: code-changed=3 union-log=0 union-able=0 floor-path=0 would-carry=0 cannot-tell=0`. Not met.
- **2026-12-22 (iteration 2026-12-23-0359 UTC):** same counts as the line above (`would-carry=0`). Not met.
- **2026-12-22 (iteration 2026-12-23-0454 UTC):** same counts as the line above (`would-carry=0`). Not met.
- **2026-12-22 (iteration 2026-12-23-0709 UTC):** same counts as the line above (`would-carry=0`). Not met.
- **2026-12-23 (iteration 2026-12-23-0815 UTC):** same counts as the line above (`would-carry=0`). Not met.
- **2026-12-23 (iteration 2026-12-23-0846 UTC):** same counts as the line above (`would-carry=0`). Not met.
- **2026-12-23 (iteration 2026-12-23-0938 UTC):** same counts as before (`would-carry=0`). Not met.
- **2026-12-23 (iteration 2026-12-23-1038 UTC):** same counts as before (`would-carry=0`). Not met.
- **2026-12-23 (iteration 2026-12-23-1655 UTC):** same counts as before (`would-carry=0`). Not met.
- **2026-12-23 (iteration 2026-12-23-1752 UTC):** `counts: code-changed=4 union-log=0 union-able=0 floor-path=0 would-carry=0 cannot-tell=0`. The new pair is Q-503 and Q-510: the re-ask came from renumbering a failure-pattern entry, which changes the diff, so a carry would not have saved it. Not met.
- **2026-12-23 (iteration 2026-12-23-2234 UTC):** `counts: code-changed=5 union-log=0 union-able=0 floor-path=0 would-carry=0 cannot-tell=0`. The new pair is Q-464 and Q-512: main moved between them, so the change against it differs, and a carry by exact change would not have saved the second question. Not met.
- **2026-12-23 (iteration 2026-12-23-2342 UTC):** `counts: code-changed=5 union-log=0 union-able=0 floor-path=0 would-carry=0 cannot-tell=0`. No new pair. Not met.
- **2026-12-23 (iteration 2026-12-24-0040 UTC):** `counts: code-changed=5 union-log=0 union-able=0 floor-path=0 would-carry=0 cannot-tell=0`. No new pair. Not met.
- **2026-12-23 (iteration 2026-12-24-0230 UTC):** `counts: code-changed=5 union-log=0 union-able=0 floor-path=0 would-carry=0 cannot-tell=0`. No new pair. Not met.
- **2026-12-23 (iteration 2026-12-24-0244 UTC):** `counts: code-changed=5 union-log=0 union-able=0 floor-path=0 would-carry=0 cannot-tell=0`. No new pair. Not met.
- **2026-12-23 (iteration 2026-12-24-0313 UTC):** `counts: code-changed=5 union-log=0 union-able=0 floor-path=0 would-carry=0 cannot-tell=0`. No new pair. Not met.
- **2026-12-23 (iteration 2026-12-24-0344 UTC):** `counts: code-changed=5 union-log=0 union-able=0 floor-path=0 would-carry=0 cannot-tell=0`. No new pair. Not met.
- **2026-12-24 (iteration 2026-12-24-2144 UTC):** `counts: code-changed=5 union-log=0 union-able=0 floor-path=0 would-carry=0 cannot-tell=0`. No new pair. Not met.
- **2026-12-24 (iteration 2026-12-24-2227 UTC):** `counts: code-changed=5 union-log=0 union-able=0 floor-path=0 would-carry=0 cannot-tell=0`. No new pair. Not met.
- **2026-12-24 (iteration 2026-12-24-2352 UTC):** `counts: code-changed=5 union-log=0 union-able=0 floor-path=0 would-carry=0 cannot-tell=0`. No new pair. Not met.
- **2026-12-24 (iteration 2026-12-25-0322 UTC):** `counts: code-changed=5 union-log=0 union-able=0 floor-path=0 would-carry=0 cannot-tell=0`. No new pair. Not met.
- **2026-12-24 (iteration 2026-12-25-0454 UTC):** `counts: code-changed=5 union-log=0 union-able=0 floor-path=0 would-carry=0 cannot-tell=1`. The new pair is Q-537 and Q-539, one tip asked twice because the cycle misnamed the first entry; a carry would not have helped. Not met.
- **2026-12-25 (iteration 2026-12-25-0942 UTC):** `counts: code-changed=5 union-log=0 union-able=0 floor-path=0 would-carry=0 cannot-tell=1`. No new pair. Not met.
- **2026-12-25 (iteration 2026-12-25-2146 UTC):** `counts: code-changed=5 union-log=0 union-able=0 floor-path=0 would-carry=0 cannot-tell=1`. No new pair. Not met.
- **2026-12-25 (iteration 2026-12-25-2244 UTC):** `counts: code-changed=5 union-log=0 union-able=0 floor-path=0 would-carry=0 cannot-tell=1`. No new pair. Not met.
- **2026-12-25 (iteration 2026-12-26-0146 UTC):** `counts: code-changed=5 union-log=0 union-able=0 floor-path=0 would-carry=0 cannot-tell=1`. No new pair. Not met.
- **2026-12-25 (iteration 2026-12-26-0231 UTC):** same counts as the line above (`would-carry=0`). Not met.
- **2026-12-25 (iteration 2026-12-26-0319 UTC):** same counts as the line above (`would-carry=0`). Not met.
- **2026-12-25 (iteration 2026-12-26-0541 UTC):** same counts as the line above (`would-carry=0`). Not met.
- **2026-12-29 (iteration 2026-12-29-1948 UTC):** same counts as the line above (`would-carry=0`). Not met. The window ends 2027-01-01.
- **2026-12-29 (iteration 2026-12-29-2017 UTC):** same counts as the line above (`would-carry=0`). Not met. The window ends 2027-01-01.
- **2026-12-29 (iteration 2026-12-29-2126 UTC):** `counts: code-changed=5 union-log=0 union-able=0 floor-path=0 would-carry=0 cannot-tell=1` (`--since 2026-12-02`). Not met. The window ends 2027-01-01.
- **2026-12-29 (iteration 2026-12-29-2250 UTC):** same counts as the line above (`would-carry=0`). Not met. The window ends 2027-01-01.
- **2026-12-29 (iteration 2026-12-30-0011 UTC):** same counts as the line above (`would-carry=0`). Not met. The window ends 2027-01-01.
- **2026-12-29 (iteration 2026-12-30-0041 UTC):** same counts as the line above (`would-carry=0`). Not met. The window ends 2027-01-01.
- **2026-12-29 (iteration 2026-12-30-0301 UTC):** `code-changed=5 union-log=0 union-able=0 floor-path=0 would-carry=0 cannot-tell=1`. Not met. The window ends 2027-01-01.
- **2026-12-29 (iteration 2026-12-30-0359 UTC):** `code-changed=5 union-log=0 union-able=0 floor-path=0 would-carry=0 cannot-tell=1`. Not met. The window ends 2027-01-01.
- **2026-12-29 (iteration 2026-12-30-0553 UTC):** `counts: code-changed=5 union-log=0 union-able=0 floor-path=0 would-carry=0 cannot-tell=1`. Not met. The window ends 2027-01-01.
- **2026-12-29 (iteration 2026-12-30-0604 UTC):** `counts: code-changed=5 union-log=0 union-able=0 floor-path=0 would-carry=0 cannot-tell=1`. Not met. The window ends 2027-01-01.
- **2026-12-29 (iteration 2026-12-30-0729 UTC):** `counts: code-changed=5 union-log=0 union-able=0 floor-path=0 would-carry=0 cannot-tell=1`. Not met. The window ends 2027-01-01.
- **2026-12-30 (iteration 2026-12-30-0915 UTC):** `counts: code-changed=5 union-log=0 union-able=0 floor-path=0 would-carry=0 cannot-tell=1`. Not met. The window ends 2027-01-01.

### Q-446 · merge-approval-revisit-3
**Needs:** trigger · **Opened:** 2026-12-09 · **Status:** OPEN

Ask again whether a gate-only build-loop change may land with the release paste as your approval, if merge entries keep passing 11 a week.

- **Why:** you answered Q-444 [2] (keep one merge entry per gate merge; `docs/human-author/answers-12-09-26.txt:3`), and that entry's "If you say no" line promised this watch: the same bar as the closed watch Q-262, over the next four weekly digests.
- **Read:** Q-444 in `docs/working/questions-archive.md`; `docs/working/research-2026-11-19-area-a-merge-friction.md`, sections 4 to 8 (the options and the drafted brief).
- **Condition:** merge entries opened exceed 11 a week in 3 of the 4 weekly digests (`docs/working/weekly/`) dated after 2026-12-09, counted from each digest's ask-counter paste (`questions.sh counts`); a window of more or fewer than 7 days is scaled to a week. Each step 3 that runs after a new weekly digest adds its count here.
- **When it fires:** file one `you: judgment` entry that reopens Q-444's question with the four counts, and close this watch.
- **Closes:** also when 2 of those 4 digests are at or under 11, so the bar can no longer be met; record the counts and file nothing.
- **Interim:** every gate change keeps its own `merge-gate-` entry and then waits for a release paste.
- **2026-12-21 (iteration 2026-12-22-0127 UTC), reading of `docs/working/weekly/2026-12-21.md`:** 26 merge entries opened from 2026-12-09 to 2026-12-20, 12 days, which is 15.2 a week (26 × 7 / 12): over 11. Digest 1 of 4; 1 over, 0 at or under. Not met.
- **2026-12-29 (iteration 2026-12-29-2017 UTC), reading of `docs/working/weekly/2026-12-29.md`:** 25 merge entries opened from 2026-12-21 to 2026-12-28, 8 days, which is 21.9 a week (25 × 7 / 8): over 11. Digest 2 of 4; 2 over, 0 at or under. Not met; one more digest over 11 meets it.

### Q-482 · by-choice-briefs-after-the-bound
**Needs:** trigger · **Opened:** 2026-12-15 · **Status:** OPEN

After the release that carries the "review by choice" bound (merged at aea56a73 on Q-477 [1]), does a cycle still write a brief as review by choice for a reason the bound says is not one?

- **Read:** `docs/working/research-2026-12-15-bound-review-by-choice.md` (section "For the dev cycle", the watch's full text, the brief's criterion 4) · `skills/dev-cycle/SKILL.md` step 8 (the bound) · roadmap Done "bound \"review by choice\" in the dev-cycle skill" once moved.
- **Window:** the first ten cycle record files (`docs/working/cycles/cycle-*.md`) dated after the release that carries aea56a73 is installed (until then the image's old sentence steers every cycle). Count with `rg -n '^(8\. briefs|10\. dispatch): .*review by choice' docs/working/cycles/` (widened 2026-12-23: since dba29313 a fix brief written after the health check gives its reason on the `10.` line), reading each line; a line from a record outside the window does not count (the nine from `cycle-2026-12-14.md` predate the bound). A brief marked without the form `(review by choice: REASON)` counts as one whose reason names no choice.
- **Fires on:** the first by-choice brief in the window whose reason is one the bound names as not a reason (quota, a later change to what is the owner's, the kind of path or how widely it runs, a path the floor or a never glob refuses), or that names no choice and no option ([2] drop or [3] changes needed). Then file agent work, its own review unit, to replace the allowed set with "the owner's word only" (the research doc's candidate 6).
- **Second look, no rule change by itself:** two by-choice briefs in the window whose merge entries the owner answered [1] with nothing changed.
- **Interim:** the bound stands as merged. Closes itself after the tenth record in the window with no firing, the close line giving the count and each reason.
- **2026-12-23 (iteration 2026-12-24-0344 UTC):** the release that carries aea56a73 is installed (image `09bb6e06`), so the window is the first ten record files dated after 2026-12-23. The three briefs written today are review because the gate refuses their paths, not by choice.
- **2026-12-29 (iteration 2026-12-29-1948 UTC):** two of the ten record files are in (2026-12-24 and 2026-12-25), and neither holds a by-choice brief. Not met.
- **2026-12-29 (iteration 2026-12-29-2017 UTC):** three of the ten record files are in (2026-12-24, 2026-12-25 and 2026-12-29), and none holds a by-choice brief. The brief written now is self-merge. Not met.
- **2026-12-29 (iteration 2026-12-30-0041 UTC):** the three briefs written now are review because the gate or the never line refuses their paths, not by choice. Not met.
- **2026-12-29 (iteration 2026-12-30-0301 UTC):** the brief written since the last line (2026-12-29-memory-review-hidden-text) is self-merge. Not met.
- **2026-12-30 (iteration 2026-12-30-0915 UTC):** one brief written since the last line (2026-12-29-dev-cycle-skill-references): review because it changes gate code, not by choice. Not met.

### Q-492 · claude-code-version-moves-past-2-1-354
**Needs:** trigger · **Opened:** 2026-12-21 · **Status:** OPEN

Has the container's Claude Code moved past the version the 2026-12-22 probe re-run measured (2.1.354 when its brief was written)?

- **Read:** `docs/working/briefs/2026-12-22-probe-rerun-2-1-354.md` and, once merged, its research doc (the version it measured, and how to re-run) · closed watch Q-489, which this succeeds.
- **Condition:** `claude --version` differs from the version in the first line of `runs/claude-version-reprobe/expected.tsv`. Then run `scripts/claude-version-reprobe.sh` from a session started, not resumed, on the new version, and act on its last line. File one item for each cause behind the `weaker:` lines, whatever the last line says. `match`: run it again with `--record`; if it ends in `(0 changed, 0 weaker)`, commit the new `expected.tsv`, done; if not, put the old file back with `git checkout` and treat it as `differs`. `differs`: record once the lines are understood. `could not run`: a line `shipped-auto: no results: the session ended in an error` (or any `auto` or `plan` session) can itself be a lost refusal: the call then goes to the classifier, which the session cannot reach. Otherwise fix what it names and run again. If the only `did not run` line is `scratch-folder`, the script was not started from a session on that version: run it again from a new one. If it stays, read the `scratch-folder:` line: it names an error in the guard, or else Claude Code no longer sets `AI_AGENT` or `CLAUDE_CODE_SESSION_ID` as it did, and `scratch()` in the script needs the new form.
- **Interim:** the results stored in `runs/claude-version-reprobe/expected.tsv` stand.
- **2026-12-21 (iteration 2026-12-22-0127 UTC):** the re-run merged at 0298a02f and measured 2.1.354, so its results are the ones that stand; the container still prints 2.1.354. Its research doc, "Re-running next time", gives the steps. Not met.
- **2026-12-21 (iteration 2026-12-22-0252 UTC):** when this fires, also re-run `trust-matrix.sh.txt` and `live-check.sh.txt` under `runs/auto-approve-narrowing-2026-12-22/`: the auto-approve hook now copies how Claude Code decides that a folder is trusted (54f4eb4c). The container still prints 2.1.354. Not met.
- **2026-12-22 (iteration 2026-12-22-2140 UTC):** the container now prints 2.1.356, so the version has moved. The changelog, as fetched today, gives 2.1.355 only "Bug fixes and reliability improvements" and does not list 2.1.356, so it shows no permission, hook, plugin or mod change, and by this watch's rule no re-run is filed. That wording cannot rule one out. The 2.1.354 results stand; read again when the changelog lists 2.1.356, or when the version next moves.
- **2026-12-22 (iteration 2026-12-23-0359 UTC):** the container now prints 2.1.357. The changelog on GitHub, read today, now lists 2.1.355, 2.1.356 and 2.1.357, each with the one line "Bug fixes and reliability improvements": no permission, hook, plugin or mod change is named, so by this watch's rule no re-run is filed. The 2.1.354 results stand; read again when the version next moves.
- **2026-12-23 (iteration 2026-12-24-0344 UTC):** the container still prints 2.1.357. Not met.
- **2026-12-24 (iteration 2026-12-24-0835 UTC):** the container now prints 2.1.358. Its changelog has not been read: a web fetch would mark this session, and skill edits by its builds would then wait on prompts. To read in a session that runs no builds.
- **2026-12-24 (iteration 2026-12-24-2227 UTC):** the container still prints 2.1.358. **Added to what a version change re-checks,** once Q-533 (scratch files pass the write guard) has merged: work out a running session's scratch folder as `_scratch_roots` in `hooks/guard-trusted-writes.py` does, and see that it exists. If it does not, the prompts on scratch files are back. Measured today for this session: they agree.
- **2026-12-24 (iteration 2026-12-24-2314 UTC):** the auto-approve hook is gone (07b3aea5), so its two trust probes, asked for in the 2026-12-22-0252 line, are no longer part of a re-run. The scratch-folder check of the line above applies from now on: Q-533 merged at 27d3f489.
- **2026-12-24 (iteration 2026-12-25-0142 UTC):** one more thing to repeat on a new version: whether a hook's ask still does nothing in `bypassPermissions` mode for files under `.claude/` (measured on 2.1.358). The command in section 3 of `docs/working/research-2026-12-24-guard-ask-by-mode.md`, run with `MODE=bypassPermissions`, shows it in one short session.
- **2026-12-25 (iteration 2026-12-25-2146 UTC):** the container still prints 2.1.358, and its changelog is still unread. This session's scratch folder is where the guard works it out to be. Not met.
- **2026-12-25 (iteration 2026-12-26-0146 UTC):** the container still prints 2.1.358, its changelog unread. A script that would replace reading it is being built (`docs/working/briefs/2026-12-25-claude-version-reprobe.md`). Not met.
- **2026-12-25 (iteration 2026-12-26-0402 UTC):** the script merged at 924118ce, so the **Condition:** line above is now its own (from `docs/working/research-2026-12-25-claude-version-reprobe.md`, "For the dev cycle"); it replaces reading the changelog and the two additions of 2026-12-24. Its build ran it on 2.1.358, the version the container prints: nothing differs from 2.1.354 in the 149 calls both measured. Not met.
- **2026-12-25 (iteration 2026-12-26-0541 UTC):** the container prints 2.1.358, the version in `expected.tsv`. Not met.
- **2026-12-29 (iteration 2026-12-29-1948 UTC):** the container prints 2.1.358, the version in `expected.tsv`. Not met.

### Q-498 · asks-load-after-second-rerun
**Needs:** trigger · **Opened:** 2026-12-22 · **Status:** OPEN

Reopen the question of how many asks reach the owner if one of the four conditions below is met. It was answered "no change" three times, last in `docs/working/research-2026-12-22-asks-rerun-2026-12.md` ("the doc").

- **Read:** the doc, sections 3, 7 and 8. The two before it: `docs/working/research-2026-11-20-reopen-040-asks-per-day.md` and `docs/working/research-2026-11-25-rerun-040-asks-research.md`.
- **When it is read:** condition 1 at every step 3 (watched questions) that runs. Conditions 2 to 4 at the first step 3 that finds on main a weekly digest `docs/working/weekly/DATE.md`, DATE later than 2026-12-21, that no dated line here names; oldest first when there are several. Each reading adds one dated line, met or not: the digest file, C, T, D1, D2, L, P, M, N, the entry IDs left out of N (none when the output has a `build go` row), and the IDs counted in condition 3. If a command fails, no line is added, the cycle record says why, and it is tried again at the next step 3.
- **D1, D2, C and T:** D1 and D2 are the two dates in the parentheses of the digest's first line. C is the commit that added the digest: `git log --first-parent --diff-filter=A --format=%H -1 main -- docs/working/weekly/DATE.md`. T is `git rev-parse main` at the reading. If `git show -s --format=%as T` is not later than D2, wait for the next step 3. If the first line holds no such pair, or D2 is fewer than 6 days after D1, the dated line names the digest and says `cannot tell`, and nothing is counted for it. A longer window is counted whole, against the same bars.
- **Condition 1, the owner's word:** the owner wrote, on or after the Opened date, that the asks, the merge entries or reading them are too many, too long or a burden. It counts only when the closing line quotes it with its file and line, from one of three places: an answer line, or the owner's note under it, in `docs/working/questions.md` or `docs/working/questions-archive.md` on main (dated by the first commit that added it to either file: the last line of `git log -S'PIECE' --format=%as main -- docs/working/questions.md docs/working/questions-archive.md`, PIECE being a part of the sentence with no apostrophe); a file under `docs/human-author/` in the main checkout, tracked or not, whose name holds a date on or after the Opened date (list them with `ls` there, not in a worktree); a cycle record that quotes the owner. An option number alone is not such a sentence, nor is a remark about one named entry that does not also speak of asks or merge entries in general.
- **Condition 2, the share of landings that needed the owner:** L is 20 or more and P divided by L is over 0.75. L counts the lines of `git log --first-parent --format='%as %s' T` dated D1 to D2 whose subject ends `(build-loop approved merge)` or `(build-loop self-merge)`; P counts those ending `(build-loop approved merge)`. The seven windows so far: 0.75 and 0.88 (16 landings each), 0.38, 0.56, 0.55, 0.63, 0.65.
- **Condition 3, entries left open while cycles ran:** two or more entries of `git show C:docs/working/questions.md` are `you: judgment`, OPEN, and opened before at least four cycle days: count the files `docs/working/cycles/cycle-DAY.md` with DAY later than the entry's Opened date and no later than D2. An answer that is not on main at C leaves the entry open. So far: none at any digest; the longest is three days.
- **Condition 4, decisions outnumber merges:** N is 12 or more and N is over M, both from `scripts/questions.sh counts --since D1 --until D2`, column `Opened`: N is `re-dispatch` plus `real choice`, M is `merge`. Entries filed because the owner chose to be asked before each build loop starts (2026-12-28, Q-493 [1]) are not in N: `counts` puts them in its `build go` row, so take nothing out of `real choice` by hand. If the output has no `build go` row, the script is older than that change: then leave out of N each judgment entry whose slug starts `approve-` or `reapprove-`, and name it. N against M so far: 3/14, 5/15, 6/8, 15/20, 10/36, 16/27, 13/26.
- **When it fires:** file one research item on the roadmap that reruns the doc's sections 3, 4 and 6 on that digest's window (for condition 1, the latest digest's window and the days after it up to the sentence's date, and the item quotes the sentence). The item carries this entry's Interim until it lands. The doc's tables take their columns from `counts` as it was before the `build go` row: give that row a column of its own, or the columns fall short of the total.
- **Interim:** while this watch is open it stands in for decision 040's revisit trigger "`you:` asks exceed ~5 per cycle for 3 cycles" (decision 040: the questions doc holds only what waits on the owner). Step 2 records that trigger as answered by the three research docs and this watch, even on days with more than five asks, and does not reopen the decision on it. Watch Q-446 (merge entries over 11 a week) is separate and stays.
- **Closes:** when it fires, or when decision 040's trigger is changed or retired. It has no end date, because it stands in for that trigger.
- **2026-12-29 (iteration 2026-12-29-2017 UTC), reading of `docs/working/weekly/2026-12-29.md`:** C is 6ca3f1db, T is d26de44a, D1 is 2026-12-21, D2 is 2026-12-28. Condition 1: no such sentence in the owner's files dated since 2026-12-22 or in the answer lines. Condition 2: L is 57 and P is 28, a share of 0.49. Condition 3: none counted, since no entry was open at C. Condition 4: N is 12 (5 `re-dispatch`, 7 `real choice`; nothing left out) and M is 25, so N is not over M. Not met.

### Q-499 · merge-entries-nothing-forced
**Needs:** trigger · **Opened:** 2026-12-22 · **Status:** OPEN

Does the owner still get a merge entry for a branch that could have merged itself, with no reason that the "review by choice" rule (step 8 of `skills/dev-cycle/SKILL.md`) accepts?

- **Read:** `docs/working/research-2026-12-22-asks-rerun-2026-12.md` ("the doc"), section 3.5 and appendix B.
- **When it is read:** at every step 3 (watched questions), for each merge entry (`merge-STEM-TIP`, not `merge-gate-`) opened on or after the Opened date, whose brief says `Policy: review`, that no dated line here names. A brief that says `Policy: self-merge` fell through at the gate, and is not read. Each entry gets one dated line: its ID and one of `forced` (with the path), `by choice` (with the reason), `left to Q-482`, `nothing forced` or `cannot tell`. A `cannot tell` is tried once more at the next step 3.
- **The check:** run the doc's appendix B on STEM and TIP. The entry is `forced` if a line says `refused:`, with a word other than `walk` or `case`, for a path that counts, or if a path matches a `Self-merge never:` glob of `docs/dev-cycle.md`. Two kinds of refused path count only when the brief's goal or criteria ask for that change: anything under `docs/reviews/`, and `docs/failure-patterns.md`. A self-merge loop avoids both: it names its records after the brief, leaves the shared override log alone, and writes a `Failure-pattern skip:` line instead of an entry (none of the 89 self-merges on main to 2026-12-22 changed either shared file). The entry is also `forced` if `scripts/build-loop.sh --settings` prints `policy review set`. It is `cannot tell` if that command fails or prints `policy review unset`, or if nothing forces the entry and the output of appendix B is empty or holds `check failed`, `refused: walk` or `refused: case`.
- **By choice:** if nothing forces it and the brief says `review by choice:`, the entry is `by choice` when the owner's answer to it can still change what the reason names. When the reason is one the rule excludes, it is `left to Q-482` while watch Q-482 is open, and `nothing forced` once Q-482 has closed.
- **Fires on:** the first `nothing forced`. Then move the roadmap Idea "Flag a review brief that nothing forces to review" to Now.
- **Before this watch:** nine such entries from 2026-12-09 to 12-15, two of them after the rule merged (Q-490, Q-491).
- **2026-12-22 (iteration 2026-12-23-0311 UTC):** Q-500: `forced` (`skills/code-review/SKILL.md`, a skill file, and `docs/decisions/log.md`, both asked for by its brief). Q-501 is a self-merge brief, so it is not read. Not met.
- **2026-12-23 (iteration 2026-12-24-0040 UTC):** three entries read, late: iterations since they were filed had not added their lines. Q-512 (the no-workflow baseline): `left to Q-482`; appendix B refuses only its own three review reports, which its brief does not ask for, and the brief's by-choice reason is model quota, which the rule excludes (the brief was written 2026-12-15, before any release carried the rule). Q-513 (the network proxy fix): `by choice`; nothing its brief asks for is refused, and the reason is whether the fix is worth its downside, which [2] or [3] can still change. Q-514 (the review-loop exit rule): `forced` (three `workflows/` files, on the never list, and two dot files). Not met.
- **2026-12-23 (iteration 2026-12-24-0344 UTC):** one entry read. Q-518 (the write guard refuses a background agent's shell command instead of asking): `by choice`; appendix B refuses only `docs/failure-patterns.md` and its own review reports, which its brief does not ask for, and the reason (whether the guard may ask less often, and in which form) is one that [2] or [3] could still change. Q-516 is a `merge-gate-` entry, so it is not read. Not met.
- **Closes unmet:** when ten cycle record files (`docs/working/cycles/cycle-*.md`) are dated after the Opened date, every entry opened so far is read, and none has fired it. A `Policy: review` brief written before the tenth record whose loop has not ended keeps it open until its entry is read or it is dropped. The closing line gives the count of each kind. If no entry was read as `forced`, `by choice` or `nothing forced`, it says `not shown`, which is no evidence that the rule works.
- **Interim:** the rule stands as merged; no script checks it.
- **2026-12-24 (iteration 2026-12-24-0835 UTC):** two entries read. Q-524 (the write guard and `>CLAUDE.md` with no space): `forced` (`docs/failure-patterns.md`, whose new entries its brief asks for). Q-527 (review agents follow the installed skill files): `forced` (`skills/code-review/SKILL.md` and `skills/draft-review/SKILL.md`, both asked for by its brief). Q-522, Q-523 and Q-526 are `merge-gate-` entries and Q-525 is not a merge entry, so they are not read. Not met.
- **2026-12-24 (iteration 2026-12-24-2144 UTC):** one entry read. Q-532 (the shorter decision template): `forced` (`workflows/divergent-design.md`, which its brief asks for). Q-528 is a release entry, so it is not read. Not met.
- **2026-12-24 (iteration 2026-12-24-2227 UTC):** one entry read. Q-533 (scratch files pass the write guard): `forced` (`hooks/guard-trusted-writes.py`, which its brief asks for). Not met.
- **2026-12-24 (iteration 2026-12-24-2352 UTC):** two entries read. Q-534 (the auto-approve hook's removal): `forced` (`hooks/wiring.json` and `docs/decisions/log.md`, both part of what its brief asks for). Q-537 (builds read the installed review rules): `forced` (`scripts/build-loop.sh` and `workflows/`, both asked for by its brief). Not met.
- **2026-12-24 (iteration 2026-12-25-0454 UTC):** one entry read. Q-541 (builds follow the installed workflow files): `forced` (`scripts/build-loop.sh` and nine skills, all asked for by its brief). Not met.
- **2026-12-24 (iteration 2026-12-25-0458 UTC):** one entry read. Q-542 (the write guard refuses by mode): `forced`, by one path: `docs/working/pre-mortem-2026-12-24-guard-refuse-by-mode.md`, which its brief asks for and a self-merge may not add. The hook itself is `free` in appendix B, so the brief's own reason, an enforcement hook, is one the rule does not accept. Not met, but only just. **Correction to the Q-533 line above:** it named `hooks/guard-trusted-writes.py` as the forcing path, and that file is `free`. The path was its pre-mortem, which its brief asked for, so `forced` stands.
- **2026-12-29 (iteration 2026-12-29-1948 UTC):** one entry read. Q-550 (the push steps in the workflows): `forced` (`workflows/`, on the never list, which its brief asks for). Q-547 and Q-551 are `merge-gate-` entries, so they are not read. Not met.
- **2026-12-29 (iteration 2026-12-30-0301 UTC):** one entry read. Q-561 (the smaller review for text-only changes): `forced` (`workflows/`, on the never list, which its brief asks for). Q-562 is a `merge-gate-` entry, so it is not read. Not met.

### Q-520 · subagent-refusal-after-release
**Needs:** deferred · **Opened:** 2026-12-23 · **Status:** OPEN

After the release that holds 30f1c08c is installed: are background agents' shell commands refused instead of left waiting, and does Claude Code still mark them as subagents?

- **Read:** `docs/working/research-2026-12-23-loops-stuck-on-approval.md`, "For the dev cycle", first item.
- **Condition:** the image's `commit=` line is 30f1c08c or later. The cycle checks this itself, in the sandbox: replay the recorded calls through the image's guard with `runs/guard-subagent-deny-2026-12-23/replay.py.txt` (its header has the usage), and look in new sessions' transcripts for the refusal's words, "you are a subagent, whose prompt can wait unseen".
- **Met:** the replay shows no Bash `ask`, and a new transcript holds the refusal, which shows that Claude Code still sends `agent_id`.
- **Wrong:** an agent stopped its work after a refusal it could have gone round, or a background shell command waited on the guard again. Then file agent work naming the command.
- **Interim:** nothing waits on it.
- **2026-12-23 (iteration 2026-12-24-0344 UTC), first half met:** the image is `09bb6e06`. The replay of session e5c010cc's 650 subagent calls through its guard gives 9 Bash refusals and no `ask`. The second half needs a new transcript that holds the refusal; no subagent transcript here is newer than the image yet. Not met.
- **2026-12-24 (iteration 2026-12-24-2144 UTC):** searched this repository's subagent transcripts changed since the image was built: none holds the refusal. Second half not met.
- **2026-12-25 (iteration 2026-12-25-2146 UTC):** the image is now 8e4c1ed1. No subagent transcript is newer than it, so there was nothing to search. Second half not met.
- **2026-12-25 (iteration 2026-12-25-2244 UTC):** searched the subagent transcripts newer than the image 8e4c1ed1 (today's build loops and their reviewers): none holds the refusal. Second half not met.
- **2026-12-25 (iteration 2026-12-26-0146 UTC):** searched the 22 subagent transcripts newer than the image 8e4c1ed1: none holds the refusal. Second half not met.
- **2026-12-25 (iteration 2026-12-26-0231 UTC):** searched the 50 subagent transcripts newer than the image 8e4c1ed1: none holds the refusal. Second half not met.
- **2026-12-25 (iteration 2026-12-26-0319 UTC):** searched the 77 subagent transcripts newer than the image 8e4c1ed1: none holds the refusal. Second half not met.
- **2026-12-25 (iteration 2026-12-26-0541 UTC):** searched the 84 subagent transcripts newer than the image 8e4c1ed1: none holds the refusal. Second half not met.
- **2026-12-29 (iteration 2026-12-29-1948 UTC):** the image is now e14b31f8. No subagent transcript is newer than it, so there was nothing to search. Second half not met.
- **2026-12-29 (iteration 2026-12-29-2126 UTC):** searched the 12 subagent transcripts newer than the image e14b31f8 (today's review build and its reviewers): none holds the refusal. Second half not met.
- **2026-12-29 (iteration 2026-12-29-2250 UTC):** searched the 16 subagent transcripts newer than the image e14b31f8 (the re-stamp build and its reviewers added): none holds the refusal. Second half not met.
- **2026-12-29 (iteration 2026-12-30-0011 UTC):** searched the 26 subagent transcripts newer than the image e14b31f8 (the build for the randomly failing test and its reviewers added): none holds the refusal. Second half not met.
- **2026-12-29 (iteration 2026-12-30-0041 UTC):** searched the 33 subagent transcripts newer than the image e14b31f8 (the running launcher build and its helpers added): none holds the refusal. Second half not met.
- **2026-12-29 (iteration 2026-12-30-0301 UTC):** searched the 81 subagent transcripts newer than the image e14b31f8: one holds the words, a review agent that read this file, and none holds the refusal. Second half not met.
- **2026-12-29 (iteration 2026-12-30-0359 UTC):** searched the 85 subagent transcripts newer than the image e14b31f8: one holds the words, the same review agent as in the line above, and none holds the refusal. Second half not met.
- **2026-12-29 (iteration 2026-12-30-0553 UTC):** searched the 120 subagent transcripts newer than the image e14b31f8: the words are in the same one review agent's as before, and none holds the refusal. Second half not met.

### Q-531 · review-briefs-recount
**Needs:** deferred · **Opened:** 2026-12-24 · **Status:** OPEN

A month after the release, do review agents still get pointed at the reviewed branch's own skill files?

- **Read:** `docs/working/research-2026-12-23-review-briefs-installed-skills.md`, "For the dev cycle" (the count's script and how to read it).
- **Condition:** 30 days after an image whose `commit=` line is 20fe7a97 or later is installed (release entry Q-528). Run the script in the container. Before the change: 1,586 installed, 126 worktree, 6 other.
- **Met:** no transcript that started after the release and had loaded `code-review` names a worktree's copy, unless its rubric has a `Skill file:` line.
- **Wrong:** one that does: agent work, naming the transcript.
- **Interim:** nothing waits on it.
- **2026-12-25 (iteration 2026-12-25-2146 UTC):** the image 8e4c1ed1 is installed since 2026-12-25, so the script is due on 2027-01-24.

### Q-540 · installed-review-rules-after-release
**Needs:** deferred · **Opened:** 2026-12-24 · **Status:** OPEN

A month after the release, do build loops judge their work by the installed review rules, not by their own branch's copy?

- **Read:** "For the dev cycle" in `docs/working/research-2026-12-24-loop-prompt-installed-rubric.md`, which holds the script and how to read its counts.
- **Condition:** 30 days after an image whose `commit=` line is 528c71bc or later first ran here (release entry Q-528). The cycle runs the script itself, in the container.
- **Met** when the script has been run and read. Before the change: rules file 76 from a checkout and 65 installed; drift check 60 and 11.
- **Interim:** nothing waits on it.
- **2026-12-24 (iteration 2026-12-25-0536 UTC):** one more script to run at the same time: the one in "For the dev cycle" of `docs/working/research-2026-12-24-loops-follow-installed-workflows.md`, which counts loops that read a workflow file from a checkout. It needs an image whose `commit=` line is cac6033e or later. Met only when both have been run and read.
- **2026-12-25 (iteration 2026-12-25-2146 UTC):** the image 8e4c1ed1, which holds both changes, first ran here on 2026-12-25, so both scripts are due on 2027-01-24.

### Q-536 · decision-block-after-trim
**Needs:** trigger · **Opened:** 2026-12-24 · **Status:** OPEN

Was it a mistake to shorten how the divergent-design workflow shows a decision (Q-532 [1], merged 470a7441)?

- **Read:** `docs/working/research-2026-12-23-dd-trim-display-template.md`, "For the dev cycle".
- **Condition,** any one, in a real run or a fixture run on the new text: a decision shown without its comparison or its `▶ recommend [ID]` line; a hypothesis for the recommended option only; a close choice the owner says the block did not help with; a clear decision that names a runner-up the owner finds pointless.
- **When it fires:** first try the build's own next step, a line in step 4 saying the block is always shown.
- **Closes unmet:** after ten real decisions made by that workflow in build loops' research docs dated after the release (Q-528), read by the cycle, with none of these.
- **Interim:** the short list stays.

### Q-546 · push-back-line-in-use
**Needs:** deferred · **Opened:** 2026-12-25 · **Status:** OPEN

A month after a release carries it, does any agent prompt use the new line that lets an agent say "this brief looks wrong", and is it used well?

- **Read:** `docs/working/research-2026-12-25-subagent-briefs-push-back.md`, "For the dev cycle" (what would show that the line is ignored or misused) and its list of the 16 files that hold a prompt template.
- **Condition:** 30 days after an image whose `commit=` line is befa95ff or later first ran here. The cycle then searches this container's session transcripts for "brief itself looks wrong" and "this brief looks wrong", leaving out this repo's own reviews and the build that wrote the line.
- **Met:** when the search has been run and read. No use: agent work to put the line in the templates, starting with `patterns/orchestrated-review.md`, or to remove it. One clear misuse: agent work on its wording.
- **Interim:** nothing waits on it.
- **2026-12-29 (iteration 2026-12-29-1948 UTC):** the image e14b31f8, the first at or past befa95ff, first ran here on 2026-12-29, so the search is due on 2027-01-28.

### Q-549 · wrong-brief-stop-after-release
**Needs:** deferred · **Opened:** 2026-12-25 · **Status:** OPEN

After a release carries it, does a build ever stop because its brief is wrong, and does the cycle settle that stop well?

- **Read:** `docs/working/research-2026-12-25-loop-wrong-brief-stop.md`, "For the dev cycle" (how to check, and what would show that it was a mistake) · Q-547 in `docs/working/questions-archive.md` (the owner's approval).
- **Condition:** an image whose `commit=` line is 0cba36d7 or later runs here (release entry Q-548). First, look for `brief looks wrong:` in the installed `scripts/build-loop.sh` and the installed dev-cycle skill. Then read each stop whose reason opens that way, as it comes.
- **Met:** three such stops read, each settled as the research doc says: the record names the claim, the check and the outcome, and no owner entry came of it unless an owner decision was in doubt.
- **Wrong:** any of that doc's signs of a mistake, such as loops stopping over work that was only hard, one brief stopped this way twice, or a rewritten brief that lost a sound criterion. Then file agent work naming the case.
- **Closes unmet:** at the first cycle from 2027-04-01 with no such stop: file agent work to move or remove the text if briefs were still found wrong at merge in that time.
- **Interim:** the running image has no such stop; a wrong brief comes to the owner as a stopped build.
- **2026-12-29 (iteration 2026-12-29-1948 UTC):** the image e14b31f8 is at or past 0cba36d7, and both installed files (`scripts/build-loop.sh`, the dev-cycle skill) hold `brief looks wrong:`. No build has run on it yet: 0 of 3 stops read.
- **2026-12-29 (iteration 2026-12-29-2250 UTC):** two builds have ended on the image e14b31f8 (the review of four merges, the re-stamp of the test reports), and neither stopped over its brief: 0 of 3 stops read. Not met.
- **2026-12-29 (iteration 2026-12-30-0011 UTC):** a third build has ended on the image e14b31f8 (the one for the randomly failing test), and it did not stop over its brief: 0 of 3 stops read. Not met.
- **2026-12-29 (iteration 2026-12-30-0359 UTC):** three more builds have ended on the image e14b31f8 since the line above (the questions script, the spend figures, the smaller text-only review), and the launcher build before them; none stopped over its brief: 0 of 3 stops read. Not met.
- **2026-12-29 (iteration 2026-12-30-0425 UTC):** the first such stop: `2026-12-29-skill-read-back-hook`, which said that the failure its brief rests on never happened. The cycle checked the claim on the session log and it holds. The owner's go (Q-567) had been given on that false fact, so an owner decision is in doubt and the stop went to them as Q-568. The stop cost 0.41M weighted tokens and no code. 1 of 3 stops read. Not met.
- **2026-12-29 (iteration 2026-12-30-0729 UTC):** two more builds have ended since the line above (the later-"no" rule and the priority levels), and neither stopped over its brief: 1 of 3 stops read. Not met.
- **2026-12-30 (iteration 2026-12-30-0915 UTC):** one more build has ended (the split of the dev-cycle skill), and it did not stop over its brief: 1 of 3 stops read. Not met.

### Q-564 · memory-discard-in-running-container
**Needs:** deferred · **Opened:** 2026-12-29 · **Status:** OPEN

After the release that installs 9eefdc89, does a discard in the launcher's memory review really clear what the running container sees?

- **Read:** `docs/working/research-2026-12-29-memory-review-large-diff.md`, "For the dev cycle". The security review of that build found that a discard moved the mounted folder away, so a running container kept the discarded memory; the fix empties the folder in place. It was tested with a process that held the folder, never in a container.
- **At the next release:** after the install, in a repository whose saved memory you do not mind testing on: start `cc-isolated`, type `! echo test > /claude-memory/zz-test.md` in the session, exit, and answer `d` (discard) when the launcher shows the change. Start `cc-isolated` again and type `! ls /claude-memory; echo test > /claude-memory/zz-two.md`, then exit. Say whether `zz-test.md` was gone from the list with your other memory files still there, and whether the launcher then showed `zz-two.md` as a change (answer `d` again).
- **Condition:** the image is built from a commit that holds 9eefdc89 and the owner's reply is on record. Met: the first file was gone, the others were there, and the second file was shown. Anything else: the fix does not hold in a container; file agent work that names what was seen.
- **Interim:** the merged fix stands; the image installed today still has the old discard.

### Q-574 · priority-list-after-release
**Needs:** deferred · **Opened:** 2026-12-29 · **Status:** OPEN

After the release that carries the priority levels (899f77da), has the cycle created the list the owner sorts, and begun to measure whether it asks less of them?

- **Read:** `docs/working/research-2026-12-29-priority-levels.md`, "The first list" and "For the dev cycle". Q-573 (the owner's approval of the merge) is in `docs/working/questions-archive.md`.
- **Condition:** the image's `commit=` line (`/opt/claude-workflows/.manifest`) is 899f77da or later on main. The first pass on that image then does two things. It creates `docs/working/priorities.md` from "The first list", brought up to date from the roadmap first (what has landed since 69abd2ee comes out, new items go under New). And it files the watch for the measure: over the ten builds that start after the list exists, the owner's messages and commits that sort or approve, per build marked `(level 1)` on a `10.` line, and the `taken back: STEM` marks on `7.` lines. It came out badly at 1 or more messages per build, or at 3 or more taken back.
- **Met:** the list is on main, `dev-cycle.sh --check-level all` reads it without a `skip`, and the measure's watch is filed.
- **Interim:** the installed gate does not know the file, so it is not created before the install (release entry Q-566). One item ready now, the script that refuses a merge after a go was taken back, is already a line in "The first list", so it waits for the owner's sort there. The skill split, also a line there, started on the owner's word (Q-575), so it is left out when the list is created; new work that cannot wait gets a go question as before.

## Closed

### Q-530 · dev-cycle-read-back-works
**Needs:** deferred · **Opened:** 2026-12-24 · **Status:** ANSWERED
Q-530: met — six summaries (in effect 2026-12-30 at 01:45, 02:10, 03:27, 04:21, 04:43 and 05:48 UTC) cut the skill to 60,000 characters, lines 687 to 1725 were read back whole at the next response each time, and an iteration followed each

Did the read-back rule work: after a summary cuts the dev-cycle skill, does the session read the missing part back?

- **Read:** `docs/working/research-2026-12-23-dev-cycle-skill-read-back.md`, its last section, and `docs/working/research-2026-12-22-dev-cycle-skill-split-design.md`, "For the dev cycle" item 3 and appendix B (the script).
- **Condition:** the image's `commit=` line is 6b161953 or later (release entry Q-528), and six summaries since then were each followed by an iteration on a cut copy. At each full cycle run appendix B's script as `python3 -I ctx2.py CHECKOUT DAY`, DAY being the day after the release.
- **Met:** all six read back whole within 5 minutes. Then unit 2 of the split design (two rarely used parts moved to separate files) goes to Next.
- **Wrong:** any other result: a roadmap item for a hook that puts the text back after a summary, and unit 2 is not built. "Cannot tell": repair the script or run it later.
- **Note too:** whether the first `/loop /dev-cycle` wakeup added a copy of the skill, and whether the cut is still at 60,000 characters.
- **Interim:** a cycle on a cut copy reads the rest by hand.
- **2026-12-25 (iteration 2026-12-25-2146 UTC):** the release is installed (image 8e4c1ed1, built 2026-12-25), so DAY is 2026-12-26: first reading at the first full cycle that day or later.
- **2026-12-29 (iteration 2026-12-29-1948 UTC):** not read: the script counts records dated 2026-12-26 or later, and this iteration writes the first. First reading at the next full cycle.
- **2026-12-29 (iteration 2026-12-29-2017 UTC):** first reading: `python3 -I ctx2.py /workspace 2026-12-26` prints `cannot tell: compactions, but no record of the skill text put back`. No summary counted yet, 0 of 6. If the next full cycle that follows a summary prints the same, the script needs repair. Not met.
- **2026-12-29 (iteration 2026-12-29-2126 UTC):** the script prints the same `cannot tell`. This session's text of the skill was whole, so no summary was there to count. 0 of 6. Not met.
- **2026-12-29 (iteration 2026-12-29-2250 UTC):** the script prints the same `cannot tell`.. This session's text of the skill was whole. 0 of 6. Not met.
- **2026-12-29 (iteration 2026-12-30-0011 UTC):** the script prints the same `cannot tell`. This session's text of the skill was whole. 0 of 6. Not met.
- **2026-12-29 (iteration 2026-12-30-0041 UTC):** the script prints the same `cannot tell`. This session's text of the skill was whole. 0 of 6. Not met.
- **2026-12-29 (iteration 2026-12-30-0301 UTC):** the script now gives figures. Two summaries cut the skill to 60,000 characters in this session (first use of the copy at 01:45 and 02:10 UTC), and each time the next step read lines 687 to 1725, the whole missing part, at once. 2 of 6. Not met.
- **2026-12-29 (iteration 2026-12-30-0359 UTC):** two more summaries. The one of 03:27 UTC cut the skill to 60,000 characters, and lines 687 to 1725, the whole missing part, were read at once. Before it, the session had gone on from another summary at about 03:19, with none of the skill in view, and read it only at 03:27: two landed passes, a build start and three approved merges came first, though the summary said to read it. The log has no summary mark for that one, so the script does not list it; the orchestrator saw it. All six can no longer be clean, so this is the watch's "Wrong" case.
- **How to time a summary:** by its `compact_boundary` line in the session log, or by the drop in the tokens a response reports. Never by the summary's own time stamp, which can be minutes earlier, nor by the order of messages in view: a summary can be written early, and the messages kept from before it took effect then stand below its text.
- **2026-12-29 (iteration 2026-12-30-0425 UTC), correction:** the line of iteration 2026-12-30-0359 is wrong, and this watch is open again. Only one summary fell in that time: written at 03:20:20, in effect at 03:27:10. The two landed passes, the build start and the three merges came before it took effect, with the skill whole in view (the conversation rose from 322,581 to 357,903 tokens and fell to 127,185 only at 03:27:16), and lines 687 to 1725 were read at 03:27:16. The build of the hook found this (`docs/working/research-2026-12-29-skill-read-back-hook.md` on its branch, f4e59464), and the cycle checked it on the log. A fourth summary, in effect at 04:21:03, was read back within seconds too. 4 of 6 clean; appendix B's script lists all four but counts an iteration after only three, since it knows the start of iteration 0421 only to the minute. Not met. Unit 2 of the split design waits on this watch again.
- **2026-12-29 (iteration 2026-12-30-0548 UTC):** two more summaries, in effect at 04:43:32 and 05:48:57, each read back whole (lines 687 to 1725) within seven seconds. That makes six of six by the log. The script counts an iteration started after five of them; the sixth waits for the next iteration, whose full cycle can then close this watch as met.
- **2026-12-29 (iteration 2026-12-30-0553 UTC):** this iteration is the one that follows the sixth summary (the script lists it with its reading, and counts its iteration only once this record has landed). All six clean: met. Unit 2 of the split design goes to Next. The cut is still at 60,000 characters, and a `/loop /dev-cycle` wakeup adds no copy of the skill.

### Q-552 · options-table-warning-after-release
**Needs:** deferred · **Opened:** 2026-12-25 · **Status:** ANSWERED
Q-552: met — the eleven questions opened since the release (Q-553 to Q-563) all have their options table in main's questions files, and `questions.sh check` flags none of them wrongly

After the release that installs the shorter global instructions and the options-table warning (Q-548), do questions for the owner still arrive with their options?

- **Read:** `docs/working/research-2026-12-25-owner-entry-table-check.md`, "For the dev cycle" · decision-log row 98, whose revisit trigger names "question entries arrive without their options table".
- **Condition:** the image holds c120f0c6 and ten `you: judgment` entries have been opened since, here or in the other repos whose files reach this one. For each: did it land with an options table? Two that landed without one although `check` ran: the warning fails, and row 98's trigger has fired. Two wrong or lasting flags on entries that need no table: the warning is noise, so narrow its pattern or drop it. Neither: close as met.
- **Interim:** the warning and the guide stand.
- **2026-12-29 (iteration 2026-12-29-1948 UTC):** the image e14b31f8 holds c120f0c6, so the count starts: 0 of 10 questions opened since.
- **2026-12-29 (iteration 2026-12-29-2017 UTC):** the first question since the release, Q-553 (start the review of four merges?), has an options table: 1 of 10, none without. Not met.
- **2026-12-29 (iteration 2026-12-29-2126 UTC):** Q-554 and Q-555 (whether to start two builds) have their options tables: 3 of 10, none without. Not met.
- **2026-12-29 (iteration 2026-12-29-2250 UTC):** Q-556 (whether to start the build for the randomly failing test) has its options table: 4 of 10, none without. Not met.
- **2026-12-29 (iteration 2026-12-30-0011 UTC):** Q-557 (whether to start the build for the launcher's memory review) has its options table: 5 of 10, none without. Not met.
- **2026-12-29 (iteration 2026-12-30-0041 UTC):** Q-558, Q-559 and Q-560 (whether to start three builds) have their options tables: 8 of 10, none without. Not met.
- **2026-12-29 (iteration 2026-12-30-0301 UTC):** Q-561, Q-562 and Q-563 have their options tables: 11 of 10, none without. Met.

### Q-519 · open-points-line-falsifier
**Needs:** trigger · **Opened:** 2026-12-23 · **Status:** ANSWERED
Q-519: met — read at the weekly digest of 2026-12-29: 14 answered merge entries carry the line (Q-522, Q-523, Q-524, Q-526, Q-527, Q-532, Q-533, Q-534, Q-537 with Q-539, Q-541, Q-542, Q-547, Q-550, Q-551). Not wrong: none said "none that the record shows", so the case it tests did not come up. Not useless: each names points of its own change. One point does repeat, "no review pass read the last fix", in 8 of the first 10, beside others each time, so the lines as a whole do not say the same thing. The owner has not said again that they cannot see what an entry asks. The line stays.

Does the `**Open points:**` line on merge entries tell the owner the truth, and is it of any use?

- **Read:** `docs/working/research-2026-12-22-single-live-option-entries.md`, "Falsifier"; the paragraph "Open points" in step 7 of `skills/dev-cycle/SKILL.md`.
- **Condition:** the first weekly digest (`docs/working/weekly/`) by which 10 or more merge entries carrying the line have been answered. The line appears only after the image release that holds a541fadf.
- **Wrong:** an entry whose line said "none that the record shows" was answered with something other than [1]; or, for such an entry, the paragraph's git command (with `MERGE^1` in place of `refs/heads/main`, MERGE being its merge commit) lists a commit with a `diff --git` line; or its rubric holds a red or amber row closed without a fix that changes how the merged result behaves. One case: the test for open points needs a new point. Two: remove the "none" form and keep only named points.
- **Ignored or useless:** the owner says again that they cannot see what an entry asks, or 8 of the first 10 lines say the same thing. Then remove the line, by one revert.
- **Not evidence:** an all-[1] record. 149 of 153 answers were [1] at 782b3b75, before the line existed.
- **Interim:** the line stands as merged; no script reads it.
- **2026-12-23 (iteration 2026-12-24-0344 UTC):** the image `09bb6e06` holds a541fadf, so merge entries carry the line from now on. None filed yet.
- **2026-12-24 (iteration 2026-12-24-0835 UTC):** five entries carry the line (Q-522, Q-523, Q-524, Q-526, Q-527); none is answered yet.
- **2026-12-24 (iteration 2026-12-24-2144 UTC):** the five entries of the line above are answered, each [1]; none said "none that the record shows". A sixth, Q-532, carries the line and is open. 5 of 10.
- **2026-12-24 (iteration 2026-12-24-2227 UTC):** a seventh entry, Q-533, carries the line and is open. Still 5 of 10 answered.
- **2026-12-24 (iteration 2026-12-24-2352 UTC):** Q-532, Q-533 and Q-534 are answered, each [1]: 8 of 10. A ninth, Q-537, carries the line and is open.
- **2026-12-24 (iteration 2026-12-25-0322 UTC):** Q-537 is answered [1]: 9 of 10.
- **2026-12-24 (iteration 2026-12-25-0325 UTC):** Q-539 asks Q-537's question again, because the cycle had filed it under the wrong name; it counts once with Q-537, so still 9 of 10.
- **2026-12-24 (iteration 2026-12-25-0454 UTC):** Q-539 is answered [1], counted with Q-537. A tenth, Q-541, carries the line and is open.
- **2026-12-24 (iteration 2026-12-25-0458 UTC):** Q-542 carries the line too and is open.
- **2026-12-24 (iteration 2026-12-25-0536 UTC):** Q-541 and Q-542 are answered, each [1]: with Q-537 and Q-539 as one, 11 answered entries carry the line, so the ten it waits for are in. The reading is made at the next weekly digest, as the condition says.
- **2026-12-25 (iteration 2026-12-26-0146 UTC):** Q-547 (merge the wrong-brief stop) carries the line and is answered [1]: 12 answered entries. The reading still waits for the next weekly digest.

### Q-496 · git-exec-state-release-checks
**Needs:** deferred · **Opened:** 2026-12-22 · **Status:** ANSWERED
Q-496: met — both checks passed on the image e14b31f8. Check 1: both files `root:root 555` (iteration 2026-12-29-1948). Check 2, the owner in session, 2026-12-29: "opening a fresh session and closing it with no messages in this repo produced no warnings".

Make the two checks owed once an image holds the git exec-state check (merged at 6977b1a4 on Q-487 [1]: the digest section that flags a new git hook or code-running git setting).

- **Read:** `docs/working/research-2026-12-07-git-exec-state-c2.md` and `docs/working/research-2026-12-15-git-exec-state-answer-filter.md`, each at "For the dev cycle".
- **Condition:** an image whose `commit=` is at or past 6977b1a4 is running (release entry Q-495).
- **Check 1, the cycle's own, in the released container:** `stat -c '%U:%G %a %n' /opt/claude-workflows/devcontainer-config/cc-exit-scan.sh /opt/claude-workflows/devcontainer-config/cc-gitdir.sh` prints two lines, each `root:root 555`. Anything else means the staged copy did not land as reviewed: file agent work.
- **Check 2, the owner's:** the ask below. It pays the `Host-tool-tested: no` trailers of that merge.
- **At the next release:** after the install, start `cc-isolated` on a repository with a linked worktree (this one has several), exit the session without doing anything, and say whether the exit printed a line starting `WARNING:` (none is expected).
- **Interim:** the running image has no such section; nothing reads the new scan yet.
- **Closes:** when both results are on record here.
- **2026-12-23 (iteration 2026-12-24-0344 UTC), check 1 passes:** in the image `09bb6e06` both files print `root:root 555`. Check 2, the owner's look at a session's exit, is not on record: the release entry (Q-495) closed with no lines sent back, so this stays open.
- **2026-12-25 (iteration 2026-12-25-2146 UTC):** check 1 passes again in the image 8e4c1ed1 (both files `root:root 555`). The release entry Q-528 closed with no word on the exit, so check 2 waits for the next release.
- **2026-12-29 (iteration 2026-12-29-1948 UTC):** check 1 passes again in the image e14b31f8 (both files `root:root 555`). The install came back with no word on the exit, so check 2 waits for the next release.

### Q-509 · dispatch-before-check-ends-works
**Needs:** trigger · **Opened:** 2026-12-23 · **Status:** ANSWERED
Q-509: met — the answer is no by this watch's own number: of the 7 iterations counted (2026-12-24-0344, 2106, 2227 and 2314; 2026-12-25-0335 and 2146; 2026-12-26-0146), 4 started a build before the check ended (by 3.5, 17.7, 12.6 and 6.8 minutes) and 3 started one 6 to 14 seconds after it (2227, 2314 and 0335, held back for the machine's load), so 8 of 10 is out of reach. The guard held: a median of 7.7 minutes to the first build, against 20.5 before. Agent item "reconsider starting builds before the health check ends" filed 2026-12-29.

Does the dev cycle now start builds before its health check ends?

- **Read:** `docs/working/research-2026-12-23-dispatch-before-health-ends.md` ("For the dev cycle") · `docs/working/research-2026-12-22-health-run-cost.md` (section 2, the numbers before) · the change merged at dba29313 on Q-508 [1].
- **Counts from:** the first release whose image carries dba29313. The cycle runs the image's skill, so earlier iterations do not count.
- **Sample:** the first ten iterations after that release that ran the check and dispatched a brief the check did not cause.
- **The number:** in at least eight of the ten, the first dispatch's `lock UTC` time comes before the check's `ended UTC` time (both on the record's `10.` line), by a median of 5 minutes or more. It was none of five on 2026-12-22. Fewer or less: it did not work, and the change is reconsidered as agent work.
- **The guard:** over the same ten, the median time from the iteration's start to its first dispatch is clearly below 20.5 minutes (the median of the last six iterations counted before the change), on days as busy. Record each check's length beside it.
- **Also look at:** red checks with no change to blame. Two in the ten (3 in 48 before) is a reason to see what else was running, not a verdict.
- **Interim:** until that release the cycle waits for the check, as before. A pass shows that the order works, not that 200 minutes were saved.
- **2026-12-23 (iteration 2026-12-24-0344 UTC):** the count starts: the image `09bb6e06` carries dba29313. Read the first of the ten from this iteration's `10.` line.
- **2026-12-25 (iteration 2026-12-25-2146 UTC), one of the ten:** first dispatch at 21:52:20 UTC, check ended at 22:04:54 UTC (16 minutes 39 seconds long, on a machine at a load average of about 87): 12.5 minutes before it ended, and about 6 minutes after the iteration began. This line reads only this iteration; earlier ones in the sample are still to be read from their records.
- **2026-12-25 (iteration 2026-12-26-0146 UTC), another of the ten:** first dispatch at 01:53:14 UTC, check ended at 02:00:02 UTC (about 12 minutes long, at a load average of 20 to 50): 6.8 minutes before it ended, and about 7 minutes after the iteration began. With 2026-12-25-2146 that is two read, both before the end; earlier ones in the sample are still to be read from their records.

### Q-497 · loop-spend-revisit-2026-12-27
**Needs:** deferred · **Opened:** 2026-12-22 · **Status:** ANSWERED
Q-497: met — the owner answered before the cycle asked: `docs/human-author/direction-12-28-26.txt` (8551227f, 2026-12-28) says "brief approval (Q-493 [1])", and 71d9cbf3 set one slot. Built on `feat/loop-spend-approval` (decision log row 99).

Ask the owner again how many build loops the cycle may start, and whether it asks first, once this week's extra quota is over.

- **Read:** Q-493 (the owner's answer of 2026-12-22: "[3] for now; this week is double usage with a free reset, we can revisit on 12/27") · `git show 6d147331` (the unmerged proposal of 2026-12-16: one loop at a time, and the owner's go before each).
- **Condition:** the first cycle iteration on or after 2026-12-27.
- **When it fires:** file one `you: judgment` entry with Q-493's three options (adopt the whole proposal; one loop at a time with no question; keep three loops), giving what the loops started from 2026-12-22 on cost, by each loop's reported tokens, and what they landed. Then close this watch.
- **Interim:** up to three loops at a time, with no question before each, as `docs/dev-cycle.md` says.

### Q-535 · scratch-pass-and-hook-removal-after-release
**Needs:** deferred · **Opened:** 2026-12-24 · **Status:** ANSWERED
Q-535: met — both halves, in the image 8e4c1ed1: (1) in a session marked as having fetched a page, the guard says nothing about an instruction file written in the session's own scratch folder; for the same name elsewhere it asks in `default` and `auto` mode and denies in `bypassPermissions`; (2) no auto-approve hook is left in the user settings file (0 entries), and `shfmt` is not in the image. Checked 2026-12-25 (iteration 2026-12-25-2146 UTC)

In a container started from the next release, do scratch files pass the write guard, and is the auto-approve hook really gone?

- **Read:** the last sections of `docs/working/research-2026-12-24-guard-pass-scratch-files.md` and `docs/working/research-2026-12-24-retire-auto-approve-hook.md`.
- **Condition:** the image's `commit=` line is 07b3aea5 or later (release entry Q-528). The cycle checks it itself, in the sandbox.
- **Met,** both: (1) fed a Write of `AGENTS.md` in a session's own scratch folder, with that session marked as web-tainted, the image's guard says nothing, and for the same name in another folder it asks; (2) `jq '[.hooks[][]?.hooks[]? | .command // "" | select(contains("auto-approve"))] | length'` on the user settings file prints 0, and `command -v shfmt` finds nothing. An entry that stayed: the guide's last bullet (`guides/bare-host-hook-wiring.md`) says why, and the owner deletes it by hand.
- **Interim:** nothing waits on it.
- **2026-12-24 (iteration 2026-12-25-0458 UTC):** the call this check feeds the guard has to name a permission mode, `"permission_mode":"default"`. Once Q-542 is merged and released, the guard refuses a call that names none, and that is not a fault. In that image, also expect "deny" with `bypassPermissions` and "ask" with `auto` for the file outside scratch.
- **2026-12-24 (iteration 2026-12-25-0536 UTC):** Q-542 merged at 84b5b1c1, so the line above applies to an image from 84b5b1c1 or later.

### Q-529 · guard-no-space-after-release
**Needs:** deferred · **Opened:** 2026-12-24 · **Status:** ANSWERED
Q-529: met — in the image 8e4c1ed1, with the session marked as having fetched a page, the guard asks about `echo x >FILE` with no space in the main conversation and refuses it for a subagent. 18 of the 23 spellings on the build's list are stopped the same way. The other five give no answer: four are forms the build measured and left open on purpose (the name after `:-`, inside an array, after `$1` or after a backtick), and the fifth, `notes_` before the name, writes a different file. Checked 2026-12-25 (iteration 2026-12-25-2146 UTC)

Does the write guard in the installed image ask about `echo x >CLAUDE.md` (no space after the `>`) in a session that has fetched a page?

- **Read:** `docs/working/research-2026-12-23-guard-redirect-no-space.md`, "For the dev cycle" item 3.
- **Condition:** the image's `commit=` line is 2f5d571a or later (release entry Q-528). The cycle checks it itself, in the sandbox: replay the spellings of `runs/guard-redirect-no-space-2026-12-23/spell.sh.txt` through the image's guard.
- **Met:** the guard asks in the main conversation and refuses for a subagent.
- **Interim:** nothing waits on it.

### Q-511 · mod-check-at-launch-host-run
**Needs:** deferred · **Opened:** 2026-12-23 · **Status:** ANSWERED
Q-511: met — the owner's lines, sent back in session 2026-12-25 after the Q-528 install, show the pass: the mod check at launch refused all four planted mods and the probe exited 0

Has the mod check at launch passed on the owner's machine? It merged at df82044d with `Live-verified: no`, because a build loop has no Docker.

- **Read:** `docs/working/research-2026-12-23-mod-check-at-launch.md` ("For the dev cycle", with the expected lines in full).
- **Condition:** an image and launcher at or past df82044d are installed (release entry Q-495).
- **At the next release:** after the three lines above, and before the launch asked for above, run `cc-isolated --probe-only ~/claude-workflows; echo "exit $?"` and send back its last five lines. Expected: a line ending `refused all four planted mods (N s)`, then `Boundary self-probe and mod check passed`, `Recorded config`, and `exit 0`. It recreates this repository's container, which ends any session running in it.
- **Also read then:** the seconds in the check's own line. Five or more refutes the design's guess that it adds under 5 seconds to a launch.
- **Interim:** nothing changes on the host until that release.
- **Closes:** when the owner's lines show the pass. A `PROBE FAIL (mods)` line is a finding: file agent work with the lines quoted. A pass does not show how the real `devcontainer exec` hands back a failing status.
- **2026-12-25, the owner's lines, quoted from the session:**

```
cc-mod-check: claude 2.1.358 refused all four planted mods (0 s)
Boundary self-probe and mod check passed (canary invisible · egress default-deny · workspace identity · volume not shared · image from central Dockerfile · config afac4810f0679a42 · firewall complete · mods refused).
Recorded config afac4810f0679a42 as verified live in /home/magfrump/.config/claude-devcontainer/verified-live.sha256.
exit 0
```

The check took 0 s, so the design's guess of under 5 seconds added to a launch holds in this run.

### Q-098 · global-allowlist-after-sandbox
**Needs:** deferred · **Opened:** 2026-09-28 · **Status:** ANSWERED
Q-098: met — closed without the list: the auto-approve hook it was built for is gone (Q-475 [1], merged 07b3aea5 on Q-534 [1]), as the 2026-12-23 line below said it would

Ship a global `permissions.allow` in `hooks/wiring.json` once cc-isolated has a Bash sandbox (Q-088). Branch `feat/wiring-allowlist-b` holds the 778-rule list, its tests and two review passes. It stays unmerged: without a sandbox, allowed tools leak through their own flags. The hook's shape check (decision log 64) cannot see that.

- **Read:** `docs/reviews/code-fact-check-report-wiring-pass1-5094b99.md` (on that branch) · `docs/reviews/code-fact-check-report-wiring-pass2-e511a14.md` (on that branch; the leak list's source) · decision log 64 · Q-088
- **Leak list, to use as the sandbox spike's test set.** Each item was approved with no prompt by the 778-rule list and the shape-checked hook, or was run in a scratch repo:
  - `git diff --no-index /dev/null ~/.claude/.c*` reads the credentials file;
  - `git log -1 --format=%B --output=/home/node/.claude/settings.json` writes the config volume (`guard-trusted-writes.py` does not catch `--output`);
  - `git status`, `git diff`, `git log -p` and `git show` run `core.fsmonitor`, `diff.external` and textconv drivers from repo config the agent can edit;
  - `man -l <file>` and `date -f <file>` read a file (both reproduced by the unit-A pass-2 fact-check).
  - Not on this list because the hook now refuses them whatever the rules say: bash builtins that evaluate their arguments (`read 'a[$(cmd)]'`, `test -v`, `printf -v`, `mapfile -C`, `hash -p`) and the shell constructs in decision log 64.
- **Trigger:** Q-125 lands (Q-124 answered [1], build the sandbox) and the sandbox denies reads of `~/.claude/.credentials.json` and writes to `~/.claude/settings*.json`. Then re-run the leak list inside it before merging any list.
- **Interim:** no global allow list. cc-isolated sessions prompt for commands not in their project's `.claude/settings.json`.
- **2026-11-11:** Q-125 landed at 3cd6d9bb (Q-267 [1]), with no live run on record. The second half of the trigger, the sandbox denying those reads and writes, is what the live check in Q-273 shows; the leak list waits for it.
- **2026-11-11, later:** the live check ran on the owner's host and failed (Q-273). The trigger's second half is not met: a sandboxed command still running when the credential is replaced by rename, as a token refresh does, read the new file (`X4-cred-across-rename FAIL`). Reads before a rename and writes to the user settings files were refused, by the verdict's count. No list ships until the roadmap item "a sandboxed command can read the credential after a token refresh" is closed and the check passes, whatever the owner answers to Q-277 (install with the gaps, or hold).
- **2026-11-12, later:** the owner chose to keep no sandbox (decision-log row 88: "worktree usage is too important"). This watch is dormant: nothing is expected to meet it unless a sandbox is proposed again.
- **2026-11-12:** Q-277 was answered [3] and main rolled the sandbox back (7caea26d), so no sandbox exists to meet the trigger. It now waits for the sandbox's return, which needs worktree creation under it as well as the two gaps closed (research brief `docs/working/briefs/2026-11-12-sandbox-return-research.md`).
- **2026-12-23 (iteration 2026-12-23-2234 UTC):** the research merged at 215145a9 (`docs/working/research-2026-12-23-auto-approve-widening.md`, section 3) found that Claude Code runs `git status`, `git diff`, `git log -p` and `git show` with no rule at all, so the third leak above is not one a list would add. Of the list's 778 rules, 8 give nearly all the gain, and only with the auto-approve hook. If Q-475 (whether to remove that hook) is answered [1], this watch closes.

### Q-494 · managed-mods-file-seen-working
**Needs:** trigger · **Opened:** 2026-12-21 · **Status:** ANSWERED
Q-494: met — both observations made in the image `09bb6e06`, Claude Code 2.1.357, on 2026-12-23: the settings file is `root:root 444` and `cc-mod-check.sh` printed "refused all four planted mods (3 s)" with exit 0; a logged-in session started with a planted mod logged "hooks module left out by cc-plugin-sec-default" for it, and the mod left no marker file. The sentence for the guide is in the brief `docs/working/briefs/2026-12-23-mod-check-gate-code.md`.

Has the root-owned settings file that refuses mods been seen working in a real image?

- **Read:** `docs/working/research-2026-12-22-mod-gap-design.md` ("The check, and the open question it settles"; "For the dev cycle") · Q-474 (the owner's host paste, which tested another form of the setting).
- **Condition** (reworded 2026-12-23, when the build unit merged at f54d2405; reasons in `docs/working/research-2026-12-22-cc-mod-check-build.md`, "For the dev cycle"): both observations, in an image built from a release that holds f54d2405. (1) Inside the container `/etc/claude-code/managed-settings.json` is there, owned by root with mode 0444, and `/opt/claude-workflows/scripts/cc-mod-check.sh` prints "refused all four planted mods" and exits 0. (2) A logged-in session in that image, started with a harmless planted mod and `--debug-file`, logs `hooks module left out by` for it. An agent inside the container can make both.
- **When it fires:** close this watch, and say in the guide that the check was seen to pass.
- **Interim:** mods still load in cc-isolated until the image is rebuilt from such a release (Q-495, the release entry).

### Q-346 · loop-idle-on-unanswered-tool-call
**Needs:** trigger · **Opened:** 2026-11-20 · **Status:** ANSWERED
Q-346: met — the last transcript lines of two review subagents are Bash `tool_use` calls with no result until they were stopped (04:21:30 to 04:49:31 UTC and 08:35:20 to 08:45:42 UTC on 2026-12-23), while their loops showed as running; the loops stopped as Q-502 and Q-505; the brief is `docs/working/briefs/2026-12-23-loops-stuck-on-approval.md`

Reopen philosophy-research's harness feedback F-020 (a background subagent blocks silently on a write that needs approval) if a build loop is seen idle on an unanswered tool call again.

- **Read:** `docs/working/research-2026-11-20-harness-feedback-triage.md`, section "philosophy F-020": its trigger (worktrees under `.claude/` plus web taint) is fixed by 61122f34 and b3e25cf1, both in the installed image; what remains is that the orchestrator cannot see a pending approval, with step 7's two-hour stall rule as the backstop.
- **Condition:** a cycle record, a loop's hand-back or a harness-feedback entry reports a subagent whose last transcript line is a `tool_use` with no result while the loop shows as running.
- **When it fires:** a brief for the transcript-tail check the triage names as the fix.
- **Interim:** the stall rule stops such a loop after two hours with no new tip.

### Q-381 · asks-load-after-rerun
**Needs:** trigger · **Opened:** 2026-11-25 · **Status:** ANSWERED
Q-381: met — `docs/working/weekly/2026-12-21.md` read at d738557c: 26 merge entries for 26 landings, and 6 blocking entries left open; the rerun is roadmap Now "Agent: rerun the asks research on 2026-12-09 to 2026-12-20"

Reopen the question of how many asks reach the owner if one of the four conditions below is met. It was answered "no change" twice: `docs/working/research-2026-11-20-reopen-040-asks-per-day.md`, then `docs/working/research-2026-11-25-rerun-040-asks-research.md` (below, "the second doc").

- **Read:** the second doc, section 3 (each number and its command) and section 7 (the decision).
- **When condition 1 is read:** at every step 3 (watched questions) that runs.
- **When conditions 2 to 4 are read:** at the first step 3 that runs and finds, on main, a weekly digest file `docs/working/weekly/DATE.md` with DATE later than 2026-11-20 that no dated line in this entry names. The files dated 2026-11-20 and earlier are never read. With more than one such file, each is read in that step, oldest DATE first. Each reading adds one dated line to this entry, met or not: the file, C, T, D1, D2, M, L, R, B and the entry IDs counted in B. If a command below fails, no line is added, the cycle record says why, and the reading is tried again at the next step 3 that runs.
- **C, T, D1 and D2:** C is the commit that added the digest file: `git log --first-parent --diff-filter=A --format=%H -1 main -- docs/working/weekly/DATE.md`. T is `git rev-parse main` at the reading. D1 and D2 are the two dates in the parentheses `(D1 to D2)` of the digest file's first line. In two cases the dated line says `cannot tell` and nothing is counted for that digest, then or later: that line holds no such pair; D2 is fewer than 6 days after D1. The cycle record says so in one clause, so a dropped week is visible. A longer window is counted whole, against the same bars. If T's author date (`git show -s --format=%as T`) is not later than D2, the window is not over: no line is added, and the reading is tried again at the next step 3 that runs.
- **Condition 1, the owner's word:** a sentence the owner wrote on or after this entry's Opened date says the asks, the merge entries or reading them are too many, too long or a burden. It counts only when quoted in the closing line with its file and line, from one of: an answer line, or the owner's note under it, in `docs/working/questions.md` or `docs/working/questions-archive.md` on main; a file under `docs/human-author/` in the main checkout, tracked or not, whose name holds a date on or after the Opened date (names there carry month, day and year, as in `answers-11-24-26.txt`); a cycle record under `docs/working/cycles/` that quotes the owner. A sentence in a questions file is dated by the author date of the commit that added its line to main. An option number alone is not such a sentence. Nor is a remark about one named entry (its length, its wording) that does not also speak of asks or merge entries in general.
- **Condition 2, merge entries per landing:** L is 20 or more and M divided by L is over 0.75. M is the number in the `merge` row, `Opened` column, of `scripts/questions.sh counts --since D1 --until D2`, run in the reading's checkout. L is the number of lines of `git log --first-parent --format='%as %s' T` whose first field is a date from D1 to D2, both included, as git prints it, and whose subject ends with `(build-loop approved merge)` or `(build-loop self-merge)`. A branch asked twice counts twice in M, and an entry still open counts in M. A merge made by hand under another subject is not in L. With L under 20 the condition is not met. By these commands the four digest windows from 2026-10-23 to 2026-11-19 give 14 for 16, 15 for 16, 8 for 24 and 20 for 32.
- **Condition 3, blocking entries left open:** B is 2 or more. B counts the entries of `docs/working/questions.md` at C (`git show C:docs/working/questions.md`; an entry runs from its `### Q-381 ·` heading to the next `### ` heading) that have both of these. First, a `**Needs:**` line that holds `you: judgment`, `**Status:** OPEN` and an `**Opened:**` date on or before the date five days before D2. Second, at least one line starting `- **Blocks:**` whose text after that label, lower-cased, starts with neither `nothing` nor `none`. An answer the owner gave that is not on main at C leaves the entry open, and it counts. So far: B is 0 at each of the four digests.
- **Condition 4, choices outnumber merges:** R is 8 or more and R is over M. R is the number in the `real choice` row, `Opened` column, of the same `counts` run that gave M. So far: 3 against 14, 2 against 15, 6 against 8, 12 against 20.
- **When it fires:** file one agent work item on the roadmap: rerun the second doc's sections 3, 4 and 6, with the same commands, on the window of the digest whose reading met the condition. For condition 1 the window is that of the latest weekly digest on main together with the days after it up to the sentence's date, and the item quotes the owner's sentence. The item carries this entry's Interim until the rerun lands.
- **Interim:** while this watch is open, its four conditions stand in for decision 040's revisit trigger "`you:` asks exceed ~5 per cycle for 3 cycles" (decision 040: the questions doc holds only what waits on the owner). The cycle's pass over revisit triggers (its step 2) records that trigger as answered by the two research docs and this watch, even on days with more than five asks, and does not reopen the decision on it. Watch Q-262 (merge entries per weekly digest) is separate and stays as it is.
- **2026-12-01 (iteration 2026-12-02-0003 UTC), reading of `docs/working/weekly/2026-12-01.md`:** C 639ad062c866792b5baae7d5ca6c79e24b43b3ab, T c6afa8bad87383ef1da3f0df1827a012e3df5905 (author date 2026-12-01, after D2), D1 2026-11-20, D2 2026-11-30. M 36, L 56 (36/56 = 0.64, not over 0.75): condition 2 not met. R 10, not over M: condition 4 not met. B 0 (Q-388 has a Blocks line but opened 2026-11-26, after 2026-11-25; Q-389 has none): condition 3 not met. Condition 1: no answers file under `docs/human-author/` dated on or after 2026-11-25, and no owner sentence on main since: not met. Not met.
- **2026-12-09 (iteration 2026-12-09-1920 UTC), reading of `docs/working/weekly/2026-12-09.md`:** C 92e1dc6c04258ae6a0fac288d65b595b5346af55, T e72e38b40c0aa2d8c830ee6eef4253832a7b69f3 (author date 2026-12-09, after D2), D1 2026-12-01, D2 2026-12-08. The digest itself could not print its ask counter (`counts` refused on Q-416, fixed at f32e3bff), so M and R come from `questions.sh counts --since 2026-12-01 --until 2026-12-08` run today. M 27, L 40 (27/40 = 0.675, not over 0.75): condition 2 not met. R 9, not over M: condition 4 not met. B 1 (Q-424): condition 3 not met. Condition 1: not met. Not met.
- **2026-12-21 (iteration 2026-12-22-0127 UTC), reading of `docs/working/weekly/2026-12-21.md`:** C 48f27327598f09fa5276597b81c8d05cb49e0fb0, T d738557ca94fdf894f6ce2ec7ae9cebc5408b4d1 (author date 2026-12-21, after D2), D1 2026-12-09, D2 2026-12-20. M 26, L 26 (26/26 = 1.00, over 0.75, and L is 20 or more): condition 2 met. R 5, under 8 and not over M: condition 4 not met. B 6 (Q-479, Q-486, Q-487, Q-488, Q-490, Q-491, all opened 2026-12-15, the last day that counts; Q-475's Blocks line starts "nothing"): condition 3 met. Condition 1: no owner sentence about the load of asks: not met. Met, on conditions 2 and 3.

### Q-489 · claude-code-version-moves-past-2-1-348
**Needs:** trigger · **Opened:** 2026-12-15 · **Status:** ANSWERED
Q-489: met — `claude --version` in the container printed `2.1.354 (Claude Code)` on 2026-12-21 (iteration 2026-12-22-0014 UTC; the installed package's metadata says the same). The re-run is roadmap In flight, brief `docs/working/briefs/2026-12-22-probe-rerun-2-1-354.md`, with the `$HOME` row this entry asked for. Successor watch: Q-492.

Has the container's Claude Code moved past 2.1.348? The probe re-run merged at ed166cb5 found every no-quota probe that held on 2.1.347 still holds on 2.1.348, and four roadmap items rest on those results (the mod gap, the auto-approve hook narrowing, the guard brief, the `ask` Idea).

- **Read:** `docs/working/research-2026-12-15-probe-rerun-2-1-348.md` (its re-run steps: the harness files, the `BASE=` line to edit, the version mask to widen) · closed watch Q-476 (the 2.1.347 watch this succeeds).
- **Condition:** a cycle record, a loop's research doc or an owner line names a Claude Code version in the container other than 2.1.348 (the container installs `latest`: owner, Q-455 [3]). When it fires, the re-run becomes one agent item, adding the row the 2.1.348 review asked for: whether Claude Code alone, with no hook, runs a `$HOME/...` write under a `Bash(cp:*)` allow rule while an `Edit(...)` deny covers the path.
- **Interim:** the results stand for 2.1.348.

### Q-393 · gradle-fronting-host-probe
**Needs:** deferred · **Opened:** 2026-12-01 · **Status:** ANSWERED
Q-393: met — the five lines are on record in this entry, sent back 2026-12-15 (answers file under Q-458, committed 343660d0) and the release they waited for is installed (image commit 554c19a7, main's tip, iteration 2026-12-15-2156 UTC). The name does not front (reversed by the correction of 2026-12-15 below: it does, to Gradle's own portal): registry.npmjs.org, repo.maven.apache.org and www.cloudflare.com each read fronted=[403 Forbidden] against a direct=[200]; the control plugins-artifacts.gradle.org read 200 both ways. Released: the RESIDUAL comment correction in `devcontainer-config/init-firewall.sh`, which roadmap Now "correct the records that still call the 2026-11-07 Android probe pending" carries (a review brief); no profile or guide change.

Learn whether the front end behind `plugins-artifacts.gradle.org` (a host the Android egress profile allows) routes by Host header to another site it serves, which a sandbox session cannot test.

- **Read:** the egress loop's research doc, `docs/working/research-2026-11-26-egress-android-review-fix-loop.md`, section "For the dev cycle", item 1 (merged with Q-388 at b0570f92); the profile's comment in `devcontainer-config/egress/android.txt`.
- **Asked for the next release (answered 2026-12-15, below):** on the host, outside any container, run `b=$(mktemp); probe() { r=$(curl -sS -m 10 -o "$b" -w '%{http_code}' "$@" 2>&1); t=$(grep -o -i -m1 '<title>[^<]*' "$b" | head -c 50); echo "$r $t"; }; for tgt in plugins-artifacts.gradle.org plugins.gradle.org registry.npmjs.org repo.maven.apache.org www.cloudflare.com; do printf '%-30s fronted=[%s] direct=[%s]\n' "$tgt" "$(probe -H "Host: $tgt" https://plugins-artifacts.gradle.org/)" "$(probe "https://$tgt/")"; done; rm -f "$b"` and send back its five lines.
- **2026-12-15, sent back before the release (`docs/human-author/answers-12-15-26.txt`, under Q-458):** plugins-artifacts.gradle.org fronted=[200] direct=[200] / plugins.gradle.org fronted=[200 Gradle - Plugins] direct=[200 Gradle - Plugins] / registry.npmjs.org fronted=[403 Forbidden] direct=[200] / repo.maven.apache.org fronted=[403 Forbidden] direct=[200 Index of /] / www.cloudflare.com fronted=[403 Forbidden] direct=[200 Cloudflare]. The ask above is answered; step 3 closes the watch by its own criterion.
- **Reading it:** the first line is the control (the name's own Host). On the other four, a `fronted=` that matches that line's `direct=` means the name fronts, and the profile and guide must say so; a refusal on all four means refused for these too. That the last three share a provider's edge with the name is the loop's belief, unverified in the sandbox; the `direct=` column makes the result readable either way.
- **Correction 2026-12-15 (iteration 2026-12-16-0008 UTC):** the close line above misread the result. By this entry's own reading rule ("a `fronted=` that matches that line's `direct=` means the name fronts"), `plugins.gradle.org` (fronted=[200 Gradle - Plugins], direct=[200 Gradle - Plugins]) shows the name does front, to Gradle's own plugin portal, a host already on the Android profile, so it adds no reach; the three outside Hosts were refused. Caught by the firewall-comment loop's review (`docs/working/research-2026-12-15-firewall-residual-gradle-front-end.md` on branch `docs/firewall-residual-gradle-front-end`, "For the dev cycle"). What this entry's Closes rule then asks (correct the profile's comment and `guides/cc-isolated-usage.md`, which lists the name under "Refuses (403) or ignores Host") is filed as roadmap Now agent work.
- **Closes:** when the five lines are on record here, sent back at a release. If the name fronts, file agent work to correct the profile's comment, `guides/cc-isolated-usage.md` and the RESIDUAL comment in `devcontainer-config/init-firewall.sh` (enforcement files: a review brief with a `Live-verified:` trailer). Either way, that RESIDUAL comment ("…front ends refused (403)", with no limit and no 2026-11-07 result) gets the same agent work, so it says what the probe showed. (Added 2026-12-01, iteration 2026-12-02-0626, from the decision-records loop's "For the dev cycle", `docs/working/research-2026-12-01-decision-records-match-what-runs.md` on its branch.)
- **Interim:** the profile says the 403s are a refusal for the Hosts tried and that the test does not rule out routing among the front end's own tenants.

### Q-476 · claude-code-version-moves-past-2-1-347
**Needs:** trigger · **Opened:** 2026-12-14 · **Status:** ANSWERED
Q-476: met — the container's Claude Code is 2.1.348 (`/usr/local/share/npm-global/lib/node_modules/@anthropic-ai/claude-code/package.json`, `"version": "2.1.348"`, installed 2026-12-15 12:44 -0800; the image is still bd89ce42, so an in-container update), read at iteration 2026-12-15-2044; the re-runs became one roadmap Now item that day.

Has the container's Claude Code moved past 2.1.347? Three probes merged on 2026-12-14 hold for that version only, and each is re-run before anything more is built on it.

- **Read:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md` (its harness, `runs/edit-deny-probe-2026-12-15/harness/`, is extended in place for the re-run; added 2026-12-15) · `docs/working/research-2026-12-15-permission-premises-retest.md` ("For the dev cycle": re-run `run-all.sh` and the corpus, adding the case no probe covered, an `Edit(...)` deny on a Bash write while a hook answers `ask`) · `docs/working/research-2026-12-15-which-code-review-runs.md` ("For the dev cycle": the `skilltool` probe, about $0.5 of quota) · `docs/working/research-2026-12-15-mod-gap-probe.md` (its findings name 2.1.347) · roadmap Idea "`guard-trusted-writes.py`'s `ask` can turn a Bash deny into a prompt", which the re-test answers for headless runs on this version only.
- **Interim:** the three results stand for 2.1.347. The condition: a cycle record, a loop's research doc or an owner line names a Claude Code version in the container other than 2.1.347 (the container installs `latest`: owner, Q-455 [3]). When it fires, the re-runs become one agent item: the permission probes cost no quota, and the item names the which-code-review probe's cost.

### Q-262 · merge-approval-revisit
**Needs:** trigger · **Opened:** 2026-11-06 · **Status:** ANSWERED
Q-262: met — merge entries exceeded 11 a week in 3 of the 4 weekly digests after 2026-11-06: 8 (2026-11-13 digest), 20 (2026-11-20), 37 over 11 days (2026-12-01) and 27 over 8 days (2026-12-09, whose counter could not print; counted 2026-12-09 with `questions.sh counts --since 2026-12-01 --until 2026-12-08` after f32e3bff). Released: Q-444, reopening Q-323's question

Should merge approval be reopened? The design record picked no change on 2026-11-06, and this watch holds its revisit triggers.

- **Read:** `docs/working/research-2026-11-06-merge-friction-design.md`, section 11.
- **Interim:** merge entries stay as they are. The conditions are that section's list: the owner names merge entries or approvals as a blocker; merge entries exceed 11 a week in 3 of the next 4 weekly digests, which reopens the record's candidate [5]; or the record's median-wait trigger.
- **2026-11-19, iteration 0331 UTC:** the record's section 11 lists five conditions; this watch held three. The other two: an approved merge is reverted (which goes first to the entry's wording, area B's B7, then here), and a T5 sample reply is recorded. The revert condition fired on 2026-11-12 (the sandbox merge 3cd6d9bb, reverted by 7caea26d), and area A's research (e9fb762c) reopened the question; it is asked in Q-323. The watch stays open for the remaining conditions.

### Q-338 · parked-shell-removal-observable
**Needs:** trigger · **Opened:** 2026-11-20 · **Status:** ANSWERED
Q-338: met — all six build loops this session dispatched on 2026-11-26 were each refused one Bash call with "Working directory ... no longer exists, so this command was not run", about two minutes after dispatch, naming the worktree of the iteration that dispatched them (transcripts of tasks a0354aaf077ec65de, a22f0c639ed037db5, a40e1dc6d46c458d8, a5de584564069436a, ad281bb420bfb25ae and a0c654fc8ced3c44d: one match each; the first two at 19:43:29 and 19:43:35 UTC name `wt-dev-cycle-2026-11-26-1931`, the last at 22:22:25 names `wt-dev-cycle-2026-11-26-2218`). Every one of those removals was made in the parked form, a bare `cd` into `.worktrees` and then the removal in a separate call. The loops that lived through later iterations' removals (five more for the first three) lost no further call, so the form holds except for the removal that follows a dispatch in the same iteration, where the dispatch-record land has just run from the worktree. Each loop re-issued its command and went on; none stopped. Released as agent work: the roadmap Now item "Agent: keep the orchestrator's shell out of the iteration's worktree", which tries a smaller change than option 2 first.

Replace R2 (worktrees removed in a separate call after a bare `cd` into `.worktrees`) with option 2 (each removal moved to the next iteration) if a build loop is still refused after a parked removal.

- **Read:** `docs/working/research-2026-11-20-loop-start-dir-research.md` (merged 319559d9: the mechanism, 31 of 69 loops refused, and the pairing method) · merge entry Q-337 and the brief `docs/working/briefs/2026-11-20-remove-worktrees-parked-shell.md`.
- **Condition:** a build loop's report, marker or transcript shows a Bash call refused with "no longer exists, so this command was not run" within minutes of an orchestrator worktree removal made after a bare `cd` into `.worktrees` (applied by hand since iteration 2026-11-20-2133). Each iteration that dispatched or collected loops checks the loops' hand-back reports for that line.
- **When it fires:** file a review brief for option 2, citing the refusal, and close this watch.
- **Closes:** also when ten parked removals in a row show no such refusal, recorded here with the iterations.
- **Interim:** R2 by hand (and in the skill once Q-337 merges and installs). Since 2133: the R2, self-improvement and `--cycle-diff` loops started from a parked shell; none of the two that handed back reports a refusal.

### Q-382 · self-merge-briefs-after-review-answer
**Needs:** deferred · **Opened:** 2026-11-25 · **Status:** ANSWERED
Q-382: met — `docs/working/questions-archive.md` on main (8532febe) holds the heading for Q-377, and the first line under it that starts with that ID reads, whole, "Q-377: [4]" (measure now). By this watch's own rule an answer of [4] files nothing: the owner took up the question of how much review a loop owes (and has since answered it in Q-384 [1], restore the full review), so candidate [7], the cycle writing self-merge briefs for hooks, host scripts and enforcement files, stays not chosen.

Weigh again whether the cycle writes self-merge briefs for hooks, host scripts and enforcement files, unless the owner's answer to Q-377 (the entry on build loops reviewing below the recorded policy) holds that question or puts it off. That is candidate [7] of `docs/working/research-2026-11-25-rerun-040-asks-research.md`, alone and with its candidate [13] (moving the cross-project board's library out of `scripts/lib/`).

- **Read:** that doc, sections 5 to 7.
- **When it is read:** at every step 3 (watched questions) that runs.
- **Met when:** `docs/working/questions-archive.md` on main holds a line starting `### Q-377 ·`. The closing line quotes, whole, the first line under that heading that starts `Q-377:`.
- **When met:** if the quoted line goes on, after `Q-377:` and one space, with `[1]`, `[4]` or `withdrawn`, file nothing: the owner has then chosen to hold or put off the question of how much review a loop owes, so candidate [7] stays not chosen, and the iteration's final message says so in one line. On any other quoted line (`[2]`, `[3]`, or words with no option number at that place) file one agent work item on the roadmap, research only: weigh candidate [7], alone and with [13], in the light of the quoted answer, and of Q-379 (the entry on the live-verify hook not seeing loop commits) if that is answered too, on the latest weekly digest's window.
- **Interim:** no rule changes. Where the cycle writes `Policy: review` for a brief the self-merge floor would let self-merge, that is its own caution, not a rule, and it writes its reason in the brief.

### Q-355 · decision-040-asks-per-day
**Needs:** trigger · **Opened:** 2026-11-20 · **Status:** ANSWERED
Q-355: met — its third condition: among the 32 merge entries opened from 2026-11-20 to 2026-11-25 (counted from the two questions files at main 657e0200), nine need the owner only for skill text, the failure-pattern library or paths the self-merge floor allows: Q-343, Q-352, Q-356, Q-369 and Q-370 (floor-allowed paths), Q-349, Q-359 and Q-361 (the failure-pattern library alone), and Q-380 (the dev-cycle skill, opened 2026-11-25). Reading only entries opened after this watch, it is six (Q-356, Q-359, Q-361, Q-369, Q-370, Q-380). Either way over 5 in a week. Released as agent work: the rerun this watch names, brief `docs/working/briefs/2026-11-25-rerun-040-asks-research.md`.

Reopen decision 040's asks-per-day question (Q-341 [1], answered "no change" by `docs/working/research-2026-11-20-reopen-040-asks-per-day.md`, merged c3698169) if the owner's load grows past this record's baseline.

- **Read:** that research doc (baseline: 64 asks in 2026-11-13 to 11-20, 8.0 a day; merge entries per landing 0.59; the owner's Q-323 [2] words "I like the separate merge entries, reading 1-2 things at a time rather than all in a lump"), decision 040's revisit triggers.
- **Condition** (any): merge entries per landing over 0.75 in a weekly digest's window with at least 20 landings; a judgment entry with a `Blocks:` line waiting over 48 hours, three times in one week; merge entries touching only skill text, only the failure-pattern library or only paths the self-merge floor allows exceeding 5 in a week; the owner names asks, or reading them, as a burden.
- **When it fires:** rerun the research doc's options (sections 4 and 6) on the new numbers, with `questions.sh counts` once it is on main (Q-354).
- **Interim:** decision 040's per-day trigger is answered by that record; the trigger pass cites it and this watch rather than reopening on every busy day.

### Q-322 · quarterly-threat-model-walkthrough-due
**Needs:** deferred · **Opened:** 2026-11-19 · **Status:** ANSWERED
Q-322: met — the owner's T12 verdict came first (Q-327 [2], `docs/human-author/answers-11-20-26.txt` line 246, 7df4654d): T12 is kept but "doesn't really address the chain of trust between the reports and the facts in the code"; the walk-through question is Q-340.

Bring the owner's quarterly threat-model walk-through of Q-103's accepted residual risks (area B's idea B8) back as a question when it first falls due, in 2027-01, unless trial T12's verdict covers it first.

- **Read:** `docs/working/research-2026-11-19-area-b-ask-habituation.md` §6 (set aside: about 20 owner minutes a quarter; T12, `docs/working/trials/2026-11-06-attention-and-trust.md`, tests a cheaper answer to the same need) · the idea-log line "Quarterly threat-model walk-through of Q-103's residuals".
- **Condition:** the first cycle iteration on or after 2027-01-01, or the owner's T12 verdict, whichever comes first.
- **Interim:** nothing is scheduled; T12 runs.

### Q-067 · regenerate-skill-eval-reports
**Needs:** deferred · **Opened:** 2026-09-26 · **Status:** ANSWERED
Q-067: met — the A8 measurement it waited on ran and merged (eddcaf16, Q-320 [1]); the regeneration question returns to the owner as Q-321.

When should the skill eval reports be regenerated, so that the 50 `@needs-reports` suites constrain the current SKILL.md files instead of being NOT RUN?

- **Why it's yours:** regenerating means one headless model run per fixture, about 180 fixtures across 23 skills. Memory [[run-a8-measurement-after-settling]] says no big compute before the A8 measurement.
- **Read:** `docs/working/audit-test-constraint-2026-09-26.md` batch G, and commit 48680e2 (stamps plus the per-skill gate).

| Option | What it means | Cost to you | If it's wrong |
|---|---|---|---|
| **[1] Fold into A8** | Regenerate as part of the A8 run once the code settles | None now | Skill-prompt regressions go uncaught until then, as they have all along |
| **[2] One skill now** | Regenerate one high-value skill (e.g. security-reviewer) to prove the loop end to end | About 12 model runs | A little quota spent before A8 |
| **[3] All now** | `bash test/skills/generate-reports.bash` for every skill | About 180 runs, which may skew A8's baseline | Quota spent, and A8 comparability muddied |

- **Interim:** [1]. The suites print NOT RUN, and health-check warns with the count, so no one mistakes them for a pass.
- **Deferred 2026-09-26 behind Q-071:** under the current stamp design, regenerated reports go stale at the next contract edit, so the suite design comes first.
- **2026-09-27:** Q-071 was answered [1] (narrow stamp, committed reports), so one regeneration now stays valid until the skill itself changes. This remains deferred behind A8 only ([[run-a8-measurement-after-settling]]).
- **If the answer differs:** nothing to redo; only when regeneration happens changes.

### Q-276 · q272-return-with-data
**Needs:** deferred · **Opened:** 2026-11-11 · **Status:** ANSWERED

Return the run-or-refuse question (Q-272: what the test-confinement script does when it has only its weak tool) to the owner with data, a few days after 2026-11-11, as the owner asked.

- **Read:** Q-272 in `docs/working/questions-archive.md` · the roadmap Now item "data for the run-or-refuse question's return" · decision-log row 87 (`docs/decisions/log.md`) · H2 in `docs/constraints.md`
- **Interim:** the owner's answer, [1] "to start": `scripts/confine-tests.sh` runs under `unshare` after a warning when `bwrap` is missing. No exception to H2 is written into `docs/constraints.md` while the answer is provisional. The event: 2026-11-16, or the data being ready, whichever comes first. Then file a new `you: judgment` entry with Q-272's three options and the two things the owner asked for: how often `bwrap` was absent where the script ran, and how much friction a refusal would cause (how many test runs it would have stopped). If there is no data by then, the entry says so and says why; it does not wait longer.
- **If the owner then refuses the exception:** the self-answering plan's exceptions rule (closed watch Q-275) has its first confirmed case.

Q-276: met — the data is ready: docs/working/research-2026-11-11-confine-tests-fallback-data.md, merged at b9c8966a (brief 2026-11-11-confine-tests-fallback-data). Filed for the owner as Q-278.

### Q-275 · self-answer-plan-after-q272
**Needs:** trigger · **Opened:** 2026-11-11 · **Status:** ANSWERED
Q-275: met — the owner answered Q-272 on 2026-11-11 with [1] "to start" (run and warn). The exception is granted for now, so the exceptions rule has no confirmed case and is dropped, as this watch's interim says; Q-274 was answered [1] the same day (build nothing). The owner asked for Q-272 back with data in a few days, which is watch Q-276; a refusal then would be the rule's first case.

When the owner answers Q-272 (run or refuse when the test-confinement script has only its weak tool), does the self-answering plan's exceptions rule have a case?

- **Read:** `docs/working/research-2026-11-11-self-answer-measure.md`, sections 9.2 and 9.6 · Q-274 (how far the plan goes) · Q-272
- **Interim:** nothing is built (Q-274's option [1]). The condition: Q-272 is answered. If the owner refuses the exception there, the rule "a brief may not scope out a hard constraint, and an entry does not ask about an exception its writer recommends against" has its first confirmed case, and one design unit can take it up, unless Q-274 says otherwise. If the owner grants it, drop the rule. This watch exists because the cycle's revisit step does not read working docs.

### Q-264 · gloss-rule-falsifier
**Needs:** trigger · **Opened:** 2026-11-06 · **Status:** ANSWERED
Q-264: met — counted on 2026-11-11 at five entries opened since the install (Q-269 to Q-273): the falsifier did not show. One of the five carries a numbered label without its doc (Q-269 names "the A8 token measurement" and says what it is, with no link); the one marker body filed whole (in Q-271) carries none; the owner has not named references as a problem since. Counted by the session that wrote all five, so decision-log row 84's trigger stays the standing check.

Did the rule to explain every internal reference work? Decision-log row 84 names what would show it did not.

- **Read:** `docs/decisions/log.md`, row 84.
- **Interim:** the rule stands. The condition, counted once 5 or more entries have opened after the first install from a commit holding 771c84e8, with entries' own text and marker bodies counted separately: half or more still carry a bare numbered label, or filed marker bodies mostly do, or the owner again names references as the problem. Then re-run divergent design.
- **2026-11-10:** that first install has happened. The image is at 536b7082, which holds 771c84e8 (`git merge-base --is-ancestor`), so the count starts with entries opened from today. So far: 4 (Q-269, Q-270, Q-271, Q-272); the count is made at 5.
