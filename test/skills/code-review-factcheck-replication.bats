#!/usr/bin/env bats
# @category fast
# Validates the k=3 fact-check replication contract in skills/code-review/SKILL.md
# (docs/thoughts/code-review-evaluation-state.md §1.1, decision log row 27):
#
#   A fact-check Incorrect verdict is one of the two verdict-driven blocking channels
#   (state doc §1.0: fact-check Incorrect or api-consistency Breaking) — the only one
#   reachable by documentation-class findings — and it is the least stable judgment in
#   the pipeline (Result 14a: the same defect rated Incorrect by one run and
#   Mostly Accurate by another, on identical input). Stage 1 therefore runs three
#   replicates on byte-identical prompts and merges most-severe-wins, logging
#   per-replicate verdicts so the disagreement rate is a tracked metric.
#
# Same enforcement rationale as code-review-assurance-contract.bats: an unenforced prose
# instruction does not execute. These tests assert the contract is stated.
#
# Usage: bats test/skills/code-review-factcheck-replication.bats

load ../hooks/hermetic-git

setup() {
  REPO_ROOT="$(cd "$BATS_TEST_DIRNAME/../.." && pwd)"
  SKILL="$REPO_ROOT/skills/code-review/SKILL.md"
  [ -f "$SKILL" ] || skip "code-review SKILL.md not found at $SKILL"
  SKILL_CONTENT=$(tr -d '\r' < "$SKILL")
}

fail() { echo "$1" >&2; return 1; }

# Emit the Stage 1 section (from its heading to the next ### heading).
stage1() {
  echo "$SKILL_CONTENT" | sed -n '/^### Stage 1: Code Fact-Check/,/^### Fact-Check Gate/p'
}

# Stage 1 with hard wraps collapsed, for assertions that span source lines.
stage1_flat() {
  stage1 | tr '\n' ' ' | tr -s ' '
}

@test "Stage 1 runs the fact-check as three replicates" {
  echo "$SKILL_CONTENT" | grep -qE '^### Stage 1: Code Fact-Check \(k=3 replicated\)' \
    || fail "Stage 1 heading does not declare k=3 replication"
  stage1 | grep -qiE 'Spawn \*\*three\*\* agents' \
    || fail "Stage 1 does not spawn three fact-check agents"
}

@test "replicate prompts are byte-identical except the output path" {
  stage1 | grep -qiE 'byte-identical' \
    || fail "Stage 1 does not require byte-identical replicate prompts"
  stage1 | grep -qiE 'only.*(difference|permitted).*|(difference|permitted).*only' \
    || fail "Stage 1 does not pin the output path as the only permitted prompt difference"
}

@test "replicates write per-replicate report paths and the merged report is canonical" {
  stage1 | grep -qF 'code-fact-check-report-r<N>-<key>.md' \
    || fail "no per-replicate report path in Stage 1"
  stage1 | grep -qF 'code-fact-check-report-<key>.md' \
    || fail "the canonical merged report path is not named"
  # The Output Locations tree must list the replicate files so they persist for audit.
  echo "$SKILL_CONTENT" | grep -qF 'code-fact-check-report-r1-<key>.md' \
    || fail "Output Locations does not list the replicate reports"
}

# Fixed names let parallel reviews of different branches overwrite one another's
# reports (brief 2026-12-15-fact-check-report-names); every fact-check report name
# carries the review's key, as the rubric's does (brief 2026-12-15-critic-report-names;
# the key rule itself is pinned in code-review-report-names.bats).
@test "no fact-check report is saved under a fixed, per-repo name" {
  local d hits
  # skills/code-fact-check/SKILL.md keeps its standalone name for now: editing it
  # stales every recorded code-fact-check eval report (see the research doc).
  for d in "$REPO_ROOT/workflows" "$REPO_ROOT/patterns"; do
    [ -d "$d" ] || fail "missing $d"
  done
  hits=$(grep -rnE 'code-fact-check-(report(-r[0-9N*]|-r<N>|-r\{[0-9,]*\})?|submitted-claims)\.md' \
    "$REPO_ROOT/skills/code-review" "$REPO_ROOT/workflows" "$REPO_ROOT/patterns" || true)
  [ -z "$hits" ] || fail "fixed fact-check report name: $hits"
  # The stale-replicate guard deletes what it names; a glob over the replicate
  # label (report-r*) would also match every other review's replicates.
  hits=$(grep -rnE -- 'report-r(\*|\[|\?)' "$REPO_ROOT/skills/code-review" || true)
  [ -z "$hits" ] || fail "open-ended replicate glob: $hits"
  echo "$SKILL_CONTENT" | grep -qF 'code-fact-check-submitted-claims-<key>.md' \
    || fail "the Stage 2.5 submitted-claims report is not named per review"
}

@test "the merge aggregator is most-severe-wins, not majority" {
  stage1 | grep -qiE 'most.severe' \
    || fail "no most-severe-wins rule in the merge step"
  stage1_flat | grep -qiE 'majority vote is explicitly the wrong aggregator' \
    || fail "the merge step does not reject majority vote as the aggregator"
}

@test "the severity order is stated and runs Incorrect-high first, Verified last" {
  # The order is load-bearing: it defines what 'most severe' means mechanically.
  stage1_flat | grep -qE 'Incorrect \(high confidence\)`? > `?Incorrect \(medium confidence\)`? > `?Incorrect \(low confidence\)`? > `?Stale`? > `?Mostly Accurate`? > `?Unverifiable`? > `?Verified' \
    || fail "the verdict severity order is missing or misordered"
}

@test "every merged claim records per-replicate verdicts" {
  stage1 | grep -qiE 'Replicate verdicts:' \
    || fail "merged claims do not carry a per-replicate verdict line"
}

@test "the merged report ends with a Verdict stability section reporting the agreement rate" {
  stage1 | grep -qiE '## Verdict stability' \
    || fail "no Verdict stability section required in the merged report"
  stage1 | grep -qiE 'agreement rate' \
    || fail "the disagreement/agreement rate is not a required output"
}

@test "the k-reduction falsifier is stated (>=90% agreement on >=20 claims -> k=2)" {
  stage1 | grep -qiE '90%.*20|≥90%.*≥20' \
    || fail "§1.1's falsifier (agreement >=90% on a >=20-claim sample drops k to 2) is not carried"
}

@test "fewer than two substantive replicates blocks the merge" {
  stage1_flat | grep -qiE 'at least \*{0,2}two\*{0,2} substantive' \
    || fail "the checkpoint does not require at least two substantive reports"
}

@test "the Confirmed-Good cross-check scans the per-replicate reports too" {
  # Decision 25 marked this the out-of-scope gap; k=3 closes it only if the cross-check
  # reads observations a losing replicate recorded. Scoped to the cross-check section:
  # a global grep also matches the stale-replicate guard and Stage-3 audit prose, so
  # deleting the cross-check amendment would still pass (2026-07-31 review, C3).
  local section
  section=$(echo "$SKILL_CONTENT" | sed -n '/^#### Confirmed-Good cross-check/,/^#### Soundness-contradiction cross-check/p')
  [ -n "$section" ] || fail "Confirmed-Good cross-check section not found"
  echo "$section" | tr '\n' ' ' | tr -s ' ' | grep -qiE 'per-replicate report.*matched by .?Commit:' \
    || fail "the Confirmed-Good cross-check does not scan Commit-matched per-replicate reports"
}

@test "the merged-report header mandates the Commit and Replication fields" {
  # Cross-artifact contract (2026-07-31 review, A9): the merge spec must mandate
  # these literal field names on the MERGED report. The gate half of this case
  # (the self-improvement loop's Gate 1h, which sed-parsed them) went with the
  # loop's retirement (Q-423 [2]); the fields stay a reviewer-facing contract.
  stage1_flat | grep -qE '\*\*Commit:\*\* <reviewed HEAD short SHA>' \
    || fail "merge spec does not mandate the merged-report **Commit:** field"
  stage1_flat | grep -qE '\*\*Replication:\*\* k=3' \
    || fail "merge spec does not mandate the **Replication:** field"
  stage1_flat | grep -qE 'k=2 \(one replicate failed\)' \
    || fail "the degraded-path vocabulary is not stated"
}

@test "the section-extraction end anchors exist (no silent extract-to-EOF)" {
  # Tech-debt D1 (2026-07-31): if the end heading is renamed, sed extracts to EOF
  # and every scoped assertion can false-green against unrelated text.
  echo "$SKILL_CONTENT" | grep -qE '^### Fact-Check Gate' \
    || fail "stage1() end anchor '### Fact-Check Gate' missing - extraction unbounded"
}

@test "replication is loop-aware: k=1 on loop passes per decision 031, k=3 standalone and on the final pass" {
  # Decision 031 (config C2) overrules the blanket k=3 mandate: k=1 per pass inside
  # the review-fix loop. Decision log 63 narrows that k=1 to --loop-pass passes
  # (asserted below). The loop's exit rule is the workflow's, linked, not restated
  # (test/skills/review-fix-discipline.bats pins that).
  stage1_flat | grep -qiE 'loop-aware \(decision 031' \
    || fail "Stage 1 does not declare loop-aware replication per decision 031"
  stage1_flat | grep -qE 'k=1 \(loop pass, decision 031\)' \
    || fail "the k=1 loop-pass Replication header vocabulary is not stated"
  stage1_flat | grep -qF 'workflows/review-fix-loop.md#exit-conditions-iterations-13' \
    || fail "Stage 1 does not point to the review-fix loop's exit conditions"
  # Decision log 63 (Q-087 [2]): every run without --loop-pass takes k=3 -- the
  # standalone review and also the loop's final confirming pass, since loop passes
  # see only the delta.
  stage1_flat | grep -qiE 'k=3 protocol below applies to every run without .--loop-pass.' \
    || fail "k=3 is not scoped to every run without --loop-pass (decision log 63)"
  stage1_flat | grep -qiE 'standalone single-pass reviews and a loop.s final confirming pass' \
    || fail "k=3 does not name both standalone reviews and the loop's final confirming pass"
  echo "$SKILL_CONTENT" | sed -n '/^## Important Reminders/,$p' | tr '\n' ' ' | tr -s ' ' \
    | grep -qiE 'loop-aware \(decision 031\)' \
    || fail "Important Reminders does not carry the loop-aware replication rule"
}

@test "a rich shared brief is required and shared verbatim across replicates" {
  # MD1-R1 replication (experiment-md1-r1-replication-2026-07-30.md): lean generic
  # replicate prompts collapsed the fact-check channel (0/9 cross-file hits vs 3/3
  # under rich briefs). The brief must exist, be identical across replicates, and
  # direct verification against the code that exercises each claim.
  stage1_flat | grep -qiE 'one rich shared brief' \
    || fail "no rich-shared-brief requirement in Stage 1"
  stage1_flat | grep -qiE 'claims that particularly need checking' \
    || fail "the claims-needing-checking list is not required"
  stage1_flat | grep -qiE 'code that actually exercises it' \
    || fail "the verify-against-exercising-code directive is missing"
  stage1_flat | grep -qiE 'never brief quality' \
    || fail "the uniformity-vs-quality clarification is missing"
}

@test "annotations merge by union and survive a lost verdict contest" {
  stage1 | grep -qiE 'Replicate annotations:' \
    || fail "merged claims do not carry a Replicate annotations field"
  stage1_flat | grep -qiE 'annotations merge by union' \
    || fail "the merge step does not declare annotation union"
  stage1_flat | grep -qiE 'never dropped because its replicate lost the verdict contest' \
    || fail "the merge step does not protect losing replicates' annotations"
}

@test "pr-prep step 3a makes the loop's first pass a /code-review --loop-pass run and quotes decision-log row 63 for the run counts" {
  # Brief 2026-11-26-code-review-every-pass: step 3a named a bare /code-review, and
  # nine of ten build loops then reviewed each pass with one hand-briefed reviewer.
  local prep="$REPO_ROOT/workflows/pr-prep.md" a
  a="$(grep -E '^- \*\*Code review\*\*' "$prep")" || fail "pr-prep step 3a has no Code review bullet"
  [ "$(printf '%s\n' "$a" | wc -l)" -eq 1 ] || fail "pr-prep has more than one Code review bullet"
  printf '%s\n' "$a" | grep -qF '(`/code-review --loop-pass`)' \
    || fail "step 3a does not run the first pass as /code-review --loop-pass"
  printf '%s\n' "$a" | grep -qF 'never one hand-briefed reviewer in its place' \
    || fail "step 3a does not rule out one hand-briefed reviewer"
  # The quote is row 63's own words, held to the log.
  local q='`--loop-pass` passes stay k=1. The final pass is the one run without `--loop-pass`; the flag alone sets k'
  printf '%s\n' "$a" | grep -qF "$q" || fail "step 3a does not quote decision-log row 63"
  grep -E '^\| 63 \|' "$REPO_ROOT/docs/decisions/log.md" | grep -qF "$q" \
    || fail "the words step 3a quotes are not in decision-log row 63"
}

@test "replicate escalations aggregate into an Escalations section" {
  stage1 | grep -qiE '## Escalations' \
    || fail "no Escalations section required in the merged report"
  stage1_flat | grep -qiE 'routing contract' \
    || fail "the Escalations section is not declared a routing contract"
}

@test "unrouted escalations are force-surfaced by the dead-letter rule" {
  stage1_flat | grep -qiE 'Dead-letter rule' \
    || fail "no dead-letter rule for unrouted escalations"
  stage1_flat | grep -qiE 'Unrouted-Escalation' \
    || fail "unrouted escalations do not land as tagged Must Address rows"
  stage1_flat | grep -qiE '(🟡|Must Address).*terminal|terminal.*(🟡|Must Address)' \
    || fail "the dead-letter lift is not declared terminal at Must Address"
}

# The bash block in SKILL.md's "Text-only scope" section, without its list indent.
text_only_block() {
  echo "$SKILL_CONTENT" | awk '/^#### Text-only scope$/ { on = 1; next } on && /^#/ { exit }
    on && /^ *```bash$/ { inb = 1; next } inb && /^ *```$/ { exit } inb' | sed 's/^   //'
}

@test "text-only scope: its command prints text-only for .md files and tests alone, full for anything else, and nothing when git fails" {
  local blk="$BATS_TEST_TMPDIR/block.sh" r="$BATS_TEST_TMPDIR/r" spec want f
  text_only_block > "$blk"
  [ -s "$blk" ] || fail "no bash block under '#### Text-only scope'"
  # See test/hooks/hermetic-git.bash: the caller's git settings must not reach the fixture.
  pin_hermetic_git
  git init -q -b main "$r" && cd "$r" || fail "no fixture repo"
  git commit -q --allow-empty -m base
  # want|files, space-separated
  for spec in \
    'text-only|skills/a/SKILL.md' \
    'text-only|docs/a.md test/scripts/a.bats' \
    'text-only|a.md docs/reviews/execution-logs/run.md' \
    'full|a.md docs/reviews/execution-logs/run.log' \
    'text-only|README.md src/a.test.ts tests/test_a.py' \
    'full|a.md scripts/a.sh' \
    'full|a.md hooks/wiring.json' \
    'full|a.md test/lib/helper.bash' \
    'full|a.md test/fixtures/case.md' \
    'full|a.md tests/b.md' \
    'full|a.md testdata/b.md' \
    'full|a.md requirements.txt' \
    'full|a.md amd' \
    'full|a.md deploy_test.sh' \
    'full|a.md app.test.json' \
    'full|a.md __tests__/b.md' \
    'full|a.md __fixtures__/b.md' \
    'full|test/a.bats'; do
    want="${spec%%|*}"
    git checkout -q -B unit main
    for f in ${spec#*|}; do mkdir -p "$(dirname "$f")"; echo x > "$f"; done
    git add -A && git commit -q -m unit
    run bash "$blk"
    [ "$output" = "$want" ] || fail "$spec: printed '$output'"
  done
  # A script renamed to .md still counts as a script, and so does the reverse.
  git checkout -q main && mkdir -p s && printf 'a\nb\nc\n' > s/x.sh && git add -A && git commit -q -m script
  git checkout -q -B unit && git mv s/x.sh s/x.md && git commit -q -m rename
  run bash "$blk"
  [ "$output" = full ] || fail "a rename from .sh: printed '$output'"
  git checkout -q main && printf 'a\nb\nc\n' > s/y.md && git add -A && git commit -q -m text
  git checkout -q -B unit && git mv s/y.md s/y.sh && echo x > a.md && git add -A && git commit -q -m rename
  run bash "$blk"
  [ "$output" = full ] || fail "a rename to .sh: printed '$output'"
  # A test that is deleted, a symlink, an executable and a run from a subdirectory with diff.relative set.
  git checkout -q main && mkdir -p test && echo x > test/z.bats && git add -A && git commit -q -m test
  git checkout -q -B unit && git rm -q test/z.bats && echo x > a.md && git add -A && git commit -q -m deleted
  run bash "$blk"
  [ "$output" = full ] || fail "a deleted test: printed '$output'"
  git checkout -q -B unit main && ln -s s/x.sh link.md && git add -A && git commit -q -m link
  run bash "$blk"
  [ "$output" = full ] || fail "a symlink named .md: printed '$output'"
  git checkout -q -B unit main && echo x > a.md && ln -s s/x.sh l.bats && git add -A && git commit -q -m link
  run bash "$blk"
  [ "$output" = full ] || fail "a symlink named like a test: printed '$output'"
  for f in sub.md sub.bats; do
    git checkout -q -B unit main && echo x > a.md && git add -A
    git update-index --add --cacheinfo "160000,$(git rev-parse HEAD),$f" && git commit -q -m sub
    run bash "$blk"
    [ "$output" = full ] || fail "a submodule named $f: printed '$output'"
  done
  git checkout -q -B unit main && echo x > run.md && chmod +x run.md && git add -A && git commit -q -m exec
  run bash "$blk"
  [ "$output" = full ] || fail "an executable .md: printed '$output'"
  git checkout -q -B unit main && mkdir -p docs && echo x > docs/a.md && echo x > run.sh && git add -A && git commit -q -m sub
  git config diff.relative true
  cd docs && run bash "$blk"
  [ "$output" = full ] || fail "from a subdirectory with diff.relative: printed '$output'"
  cd ..
  git branch -q -D main
  # stdout alone: git's own error goes to stderr.
  want="$(bash "$blk" 2>/dev/null)" && fail "a failed git diff exited 0"
  [ -z "$want" ] || fail "a failed git diff: printed '$want'"
}

@test "text-only scope: one fact-check run, security and API consistency always, no performance critic, and the loop's pass count in the workflow (decision log 100)" {
  local s w p f
  s="$(echo "$SKILL_CONTENT" | awk '/^#### Text-only scope$/ { on = 1; next } on && /^#### / { exit } on' | tr '\n' ' ' | tr -s ' ')"
  for p in 'a doubt about either means the full review' \
    'judge the whole branch, as above, even when a pass would review less' \
    'Stage 1 runs **one** fact-check agent' \
    '`**Replication:** k=1 (text-only scope, decision log 100)`' \
    'Stage 2 runs the security and API-consistency critics, both always' \
    'with the reason `text-only scope` and the command'"'"'s output as its signal, and Step 5 selects no critic, `architecture-review` included' \
    '`docs/dev-cycle.md` and `docs/constraints.md`' \
    'frontmatter that grants tools or runs hooks' \
    'a changed command block that decides a gate or a merge and that no test runs' \
    'a test loosened while the text it pinned stays; a changed test helper or `setup`' \
    'How a wrong instruction is rated is in' \
    'reviews the full branch, never short-circuits, and runs Stage 2.5' \
    'Raw output that an agent saves for the branch to commit goes in a `.md` file, in a code block' \
    'a pass that finds a `Loop closed at` line starts a new loop' \
    '`text-only at <sha>`' \
    '(../../workflows/review-fix-loop.md#text-only-branches)' \
    '`--all-critics` turns this section off'; do
    echo "$s" | grep -qF -- "$p" || fail "SKILL.md's Text-only scope lacks: $p"
  done
  p="$(echo "$SKILL_CONTENT" | awk '/^### Stage 1.5: / { on = 1; next } on && /^###/ { exit } on' | tr '\n' ' ')"
  [[ "$p" == *'**Skip neither the security nor the API-consistency critic** on a change that passes the command of the [text-only scope](#text-only-scope) but gets the full review because of its condition 2.'* ]] \
    || fail "Stage 1.5 does not keep the two critics on a change that fails only condition 2 of the text-only scope"
  stage1_flat | grep -qF 'but one on a [text-only scope](#text-only-scope), which is k=1 too' \
    || fail "Stage 1 does not except a text-only scope from k=3"
  w="$(awk '/^### Text-only branches$/ { on = 1; next } on && /^##/ { exit } on' "$REPO_ROOT/workflows/review-fix-loop.md" | tr '\n' ' ')"
  for p in '(../skills/code-review/SKILL.md#text-only-scope)' \
    'run it without `--loop-pass`, and with `--no-gate`' \
    'It makes one fact-check run.' \
    'The last pass is the second. It is the third only when the second raised a Must Fix finding, left one open (one the owner waived does not count as either), or raised three or more Must Fix and Must Address findings in the text the branch delivers.' \
    'The first pass is the last when it raised no Must Fix finding and its fixes, if any, touch only' \
    'with the last fix committed, judge both conditions of the text-only scope again on the tip' \
    'take `text-only at` off that line, remove any `Loop closed at` line this pass wrote, and go on' \
    'After a third pass that takes a cap decision first.' \
    'The cap is two passes, or three once a third is due.' \
    'In that case, first remove the `Loop closed at` line the clean pass wrote' \
    'On a send-back leave that line' \
    'under the full rules, with the same counter'; do
    echo "$w" | grep -qF -- "$p" || fail "review-fix-loop.md's Text-only branches lacks: $p"
  done
  p="$(tr '\n' ' ' < "$REPO_ROOT/skills/code-review/references/rubric.md" | tr -s ' ')"
  [[ "$p" == *'On a text-only scope, and only there, an instruction that an agent follows'* ]] \
    || fail "rubric.md rates instructions as behavior in every review: the first-red short-circuit would skip critics"
  [[ "$p" == *'a high-confidence Incorrect about what it has the agent do, or about a command it quotes, is 🔴'* ]] \
    || fail "rubric.md does not rate a wrong instruction as behavior"
  [[ "$p" == *'**Scope:** [branch/range][, text-only at <sha>] |'* ]] || fail "the rubric template does not show text-only"
  p="$(echo "$SKILL_CONTENT" | tr '\n' ' ' | tr -s ' ')"
  for f in 'On a `--loop-pass` (but not on a [text-only scope](#text-only-scope)), skip it too' \
    'was passed, and never on a [text-only scope](#text-only-scope)'; do
    [[ "$p" == *"$f"* ]] || fail "SKILL.md lacks the text-only exception: $f"
  done
  grep -qF 'says `text-only at`' "$REPO_ROOT/skills/dev-cycle/SKILL.md" || fail "the merge entry does not say text-only"
  grep -qF 'item 1 and the short-circuit paragraph below the list do not apply' "$REPO_ROOT/workflows/pr-prep.md" \
    || fail "pr-prep step 3d sends a text-only branch's passes to --loop-pass"
  for p in workflows/pr-prep.md guides/pr-prep-quick-ref.md; do
    grep -qF 'review-fix-loop.md#text-only-branches)' "$REPO_ROOT/$p" || fail "$p does not link the text-only rule"
  done
}
