#!/usr/bin/env bats
# @category fast
# Enforces the *current* code-review rubric format contract against a golden fixture.
#
# Why this exists separately from code-review-format.bats: that suite validates whatever
# rubric happens to be newest in docs/reviews/, so it can only assert the subset of the
# format that the newest real artifact already satisfies. When the skill's format changes,
# the newest artifact predates the change and every test for the new structure would go
# red until someone happens to run a full review. The contract therefore had no way to be
# tested at the moment it was written — exactly when a regression is most likely.
#
# The fixture is the format spec in executable form. When
# skills/code-review/SKILL.md's rubric template changes, update
# test/skills/code-review/rubric-current-format.md in the same commit.

load helpers

FIXTURE="test/skills/code-review/rubric-current-format.md"

# Latent gap fixed 2026-08-21: tests called fail() but no helper existed, so a failing
# assertion died with status 127 instead of a readable message (still red, but opaque).
fail() { echo "$1" >&2; return 1; }

setup() {
  [ -f "$FIXTURE" ] || fail "Golden fixture missing at $FIXTURE"
  FIXTURE_CONTENT=$(tr -d '\r' < "$FIXTURE")
  load_code_review_skill .
}

# Extract one "## <heading>" section, excluding the next heading line.
section() {
  echo "$FIXTURE_CONTENT" | sed -n "/^## .*$1/,/^## /p" | sed '$d'
}

# --- Sections the older suite already covers, re-asserted on the fixture ---

@test "fixture's first line is the Commit: stamp the loop-pass default range reads" {
  echo "$FIXTURE_CONTENT" | head -1 | grep -qE '^Commit: [0-9a-f]{7,40}$' \
    || fail "fixture line 1 is not 'Commit: <sha>' (references/rubric.md)"
}

@test "fixture carries one Fact-check runs line, in the header block; rubric.md states the line's grammar once" {
  # Brief 2026-11-26-code-review-every-pass. This case holds where the line sits. Whether it is
  # in the grammar is the reader's call, not a second pattern here: test/scripts/build-loop-check.bats
  # runs scripts/lib/rubric-check.sh's parser over this fixture and over the accepted and refused forms.
  [ "$(echo "$FIXTURE_CONTENT" | grep -c '^Fact-check runs:')" -eq 1 ] \
    || fail "fixture does not have exactly one 'Fact-check runs:' line"
  echo "$FIXTURE_CONTENT" | sed -n '1,/^# Code Review Rubric/p' | grep -q '^Fact-check runs: ' \
    || fail "fixture's 'Fact-check runs:' line is not above the heading"
  local ref="$BATS_TEST_DIRNAME/../../skills/code-review/references/rubric.md"
  [ "$(grep -c 'Grammar, exact:' "$ref")" -eq 1 ] \
    || fail "references/rubric.md does not state the line's grammar exactly once"
  grep -qF '`Fact-check runs: N, N, ...`' "$ref" \
    || fail "references/rubric.md does not name the line as 'Fact-check runs: N, N, ...'"
}

@test "fixture has all nine rubric sections" {
  local h
  for h in 'Must Fix' 'Must Address' 'Consider' 'Considered Overrides' \
           'Confirmed Good' 'Unverified Findings' 'Skipped Core Critics' \
           'Composition check'; do
    echo "$FIXTURE_CONTENT" | grep -qiE "^## .*$h" || fail "missing section: $h"
  done
}

@test "the Fragment-Composition cross-check is a required Stage-3 pass with capped authority" {
  echo "$SKILL_CONTENT" | grep -qE '^#### Fragment-Composition cross-check \(required before producing deliverables\)' \
    || fail "no required Fragment-Composition cross-check in Stage 3"
  local flat
  flat=$(echo "$SKILL_CONTENT" | sed -n '/^#### Fragment-Composition cross-check/,/^#### Contrastive note/p' | tr '\n' ' ' | tr -s ' ')
  echo "$flat" | grep -qiE 'no single.{0,10}fragment states' \
    || fail "the forced composition question is missing"
  echo "$flat" | grep -qiE 'maximum of the fragment tiers.*inherit-only, never a lift' \
    || fail "composed rows do not inherit max fragment tier / are liftable"
  echo "$flat" | grep -qiE 'never counts as corroboration' \
    || fail "composition is not excluded from escalation corroboration"
  echo "$flat" | grep -qiE 'traceable to a fragment.s own quoted evidence' \
    || fail "the entailment discipline (false-composition guard) is missing"
}

@test "fixture status line carries a verdict and an emoji" {
  echo "$FIXTURE_CONTENT" | grep -qE '\*\*Status:.*(🔴|🟡|✅)'
  echo "$FIXTURE_CONTENT" | grep -qiE '(DOES NOT PASS|CONDITIONAL PASS|PASSES REVIEW)'
}

# --- Evidence-grounding section (added 5f17729) ---

@test "Unverified Findings section is present and auditable" {
  local s
  s=$(section 'Unverified Findings')
  # Either a table or the explicit empty-state sentinel; the heading is mandatory
  # either way so the check is auditable across runs.
  echo "$s" | grep -qE "(\|.*\||All findings' evidence resolved\.)"
}

@test "Unverified Findings table records why each finding is unverified" {
  local s
  s=$(section 'Unverified Findings')
  echo "$s" | grep -qiE '\|.*Why unverified.*\|'
}

# --- Critic-native severity preservation (candidate 7 enabler) ---

@test "Must Fix table has a Severity column" {
  section 'Must Fix' | grep -qE '^\|[^|]*#[^|]*\|.*\|[[:space:]]*Severity[[:space:]]*\|'
}

@test "Must Fix table has a Source column" {
  # Executable-defect, Soundness and Composition cross-check rows, and refuted
  # endorsements, can land in Must Fix carrying a Source: value (rubric.md,
  # SKILL.md Stage 2.5); the column must exist to hold it, as in Must Address.
  section 'Must Fix' | grep -qE '^\|[^|]*#[^|]*\|.*\|[[:space:]]*Source[[:space:]]*\|'
}

@test "Must Address table has a Severity column" {
  section 'Must Address' | grep -qE '^\|[^|]*#[^|]*\|.*\|[[:space:]]*Severity[[:space:]]*\|'
}

@test "Consider table has a Severity column" {
  section 'Consider' | grep -qE '^\|[^|]*#[^|]*\|.*\|[[:space:]]*Severity[[:space:]]*\|'
}

# --- Row-level cell shapes: asserted on the golden AND the rubric template ---
#
# The golden is hand-written, so a row-shape test that reads only the golden
# constrains nothing the skill ships: rubric.md's example rows could say
# `[anything]` for Evidence or `[status]` for Status and every golden-only test
# stayed green (the header-sync tests below compare headers, not cells). Each
# test here therefore runs against both sources via for_each_source.

# Run the named check once per source, with CONTENT/SRC set; red if either fails.
# The check runs under `||`, which suspends errexit inside it, so every check
# function must `return 1` explicitly on failure rather than rely on fail().
for_each_source() {
  local check="$1" src
  for src in golden template; do
    if [ "$src" = golden ]; then
      CONTENT="$FIXTURE_CONTENT"
    else
      [ -f "$RUBRIC_MD" ] || fail "rubric template missing at $RUBRIC_MD (run from repo root)"
      CONTENT=$(skill_template | tr -d '\r')
      [ -n "$CONTENT" ] || fail "could not extract the rubric template from $RUBRIC_MD"
    fi
    SRC="$src" "$check" || return 1
  done
}

# Section extraction over whichever source for_each_source selected.
src_section() {
  echo "$CONTENT" | sed -n "/^## .*$1/,/^## /p" | sed '$d'
}

check_native_severity() {
  local body
  body=$(echo "$CONTENT" | grep -E '^\| (R|A|C)[0-9]+ \|')
  [ -n "$body" ] || { fail "$SRC has no finding rows"; return 1; }
  echo "$body" | grep -qiE '\|[[:space:]]*(Critical|High|Medium|Low|Informational|Breaking|Inconsistent|Structural|Coupling|Minor|Incorrect|Stale)[[:space:]]*\|' \
    || { fail "$SRC: no row carries a recognizable critic-native severity"; return 1; }
}

@test "severity values are critic-native levels, not rubric tier emoji" {
  # The whole point of the column is that it survives the lossy tier mapping.
  # A row whose Severity cell is a tier emoji has flattened the signal away.
  for_each_source check_native_severity
}

# --- Confirmed Good carries evidence (thoughts doc §1.3) ---
#
# Confirmed Good is the highest-assurance row the rubric emits, and on the MD1 diff two of
# three model tiers filed the branch's actual blocking defect under it — one of them with
# the disconfirming observation sitting in that same run's own fact-check report. The
# Evidence column is what makes the row checkable at all.

@test "Confirmed Good table has an Evidence column" {
  section 'Confirmed Good' | grep -qE '^\|[[:space:]]*Item[[:space:]]*\|.*\|[[:space:]]*Evidence[[:space:]]*\|'
}

check_confirmed_good_evidence() {
  local row n=0
  while IFS= read -r row; do
    n=$((n + 1))
    # Either a grounded `path:line` citation or the enumeration that establishes a
    # universally quantified claim. An instance-shaped citation for an "all/none"
    # claim is the exact move that produced the observed miss.
    echo "$row" | grep -qE '(`[^`]+:[0-9]+`|[Ee]numeration|rg -n)' \
      || { fail "$SRC: Confirmed Good row lacks evidence: $row"; return 1; }
  done < <(src_section 'Confirmed Good' | grep -E '^\|.*✅ Confirmed')
  [ "$n" -gt 0 ] || { fail "$SRC has no Confirmed Good rows"; return 1; }
}

@test "every Confirmed Good row cites evidence" {
  for_each_source check_confirmed_good_evidence
}

@test "the rubric template requires Evidence on every Confirmed Good row" {
  # The prose rule the example row illustrates; without it the Evidence cell is
  # optional to a model filling in the template.
  [ -f "$RUBRIC_MD" ] || fail "rubric template missing at $RUBRIC_MD"
  CONTENT=$(skill_template)
  src_section 'Confirmed Good' | tr '\n' ' ' | grep -qE 'Every row carries `Evidence`' \
    || fail "rubric template no longer requires Evidence on every Confirmed Good row"
}

@test "a contested confirmation lands in Must Address, not Confirmed Good" {
  # The fixed behaviour on a Confirmed-Good/fact-check contradiction: the row is
  # neither dropped silently nor promoted past amber.
  section 'Must Address' | grep -qE '^\| A[0-9]+ \|.*Confirmed-Good cross-check' \
    || fail "golden does not demonstrate the contested-confirmation row"
  section 'Must Address' | grep -E 'Confirmed-Good cross-check' | grep -qE '\|[[:space:]]*Contested[[:space:]]*\|' \
    || fail "contested row does not carry the Contested severity"
}

# --- Status columns (the calibration instrument added 5f17729) ---

check_status_values() {
  local row n=0
  while IFS= read -r row; do
    n=$((n + 1))
    echo "$row" | grep -qE '(🔴|🟡|🟢)[[:space:]]*(Unresolved|Open|Fixed|Won.t-Fix|Deferred)' \
      || { fail "$SRC: finding row lacks a Status value: $row"; return 1; }
  done < <(echo "$CONTENT" | grep -E '^\| (R|A|C)[0-9]+ \|')
  [ "$n" -gt 0 ] || { fail "$SRC has no finding rows"; return 1; }
}

@test "every finding row carries a Status value" {
  for_each_source check_status_values
}

check_consider_status() {
  src_section 'Consider' | grep -E '^\| C[0-9]+ \|' \
    | grep -qE '🟢[[:space:]]*(Open|Fixed|Won.t-Fix|Deferred)' \
    || { fail "$SRC: no Consider row uses the green status vocabulary"; return 1; }
}

@test "Consider rows use the green status vocabulary" {
  # 🟢 is ~70% of pipeline output and was the tier with no disposition recorded,
  # which is why advisory-band precision could not be estimated after the fact.
  for_each_source check_consider_status
}

# --- Location / evidence citation ---

check_must_fix_location() {
  src_section 'Must Fix' | grep -E '^\| R[0-9]+ \|' | grep -qE '`[^`]+:[0-9]+`' \
    || { fail "$SRC: no Must Fix row cites a path:line location"; return 1; }
}

@test "Must Fix rows cite a location" {
  for_each_source check_must_fix_location
}

# --- Golden ↔ SKILL.md template sync ---
#
# The skill says "changes to the template must be mirrored in the golden in the same
# commit". This repo's own standing evidence (the override log that went unwritten for
# nine runs because only prose asked for it) is that an unenforced instruction does not
# execute. These two tests are the enforcement: they extract the structure of the rubric
# template embedded in skills/code-review/SKILL.md and require the golden to match it, so
# the mirroring either happens or the suite goes red.

# The golden fixture is compared against the rubric template, which moved out of
# SKILL.md into the skill's references/ dir 2026-09-11 (prompt audit F8). Named
# RUBRIC_MD, not SKILL_MD, so it is not mistaken for the $SKILL set in setup().
RUBRIC_MD="skills/code-review/references/rubric.md"

# Emit the fenced markdown rubric template from the skill.
skill_template() {
  awk '/\*\*Use this exact format/ { f = 1 }
       f && /^```markdown/         { c = 1; next }
       c && /^```$/                { exit }
       c' "$RUBRIC_MD"
}

# Emit each table header row (a "|" line immediately followed by a "|---" separator).
table_headers() {
  awk '/^\|/ { prev = $0; getline nxt
              if (nxt ~ /^\|[- |]+\|$/) print prev
              # re-examine the line we consumed, it may itself start a table
              if (nxt ~ /^\|/) { prev = nxt } }'
}

@test "golden's table headers match the skill's rubric template" {
  [ -f "$RUBRIC_MD" ] || skip "not running from repo root"
  local from_skill from_golden
  from_skill=$(skill_template | table_headers)
  from_golden=$(echo "$FIXTURE_CONTENT" | table_headers)
  [ -n "$from_skill" ] || fail "could not extract the rubric template from $RUBRIC_MD"
  if [ "$from_skill" != "$from_golden" ]; then
    printf 'template headers:\n%s\n\ngolden headers:\n%s\n' "$from_skill" "$from_golden" >&2
    fail "golden is out of sync with the rubric template in $RUBRIC_MD"
  fi
}

@test "golden's section headings match the skill's rubric template" {
  [ -f "$RUBRIC_MD" ] || skip "not running from repo root"
  local from_skill from_golden
  from_skill=$(skill_template | grep -E '^## ')
  from_golden=$(echo "$FIXTURE_CONTENT" | grep -E '^## ')
  [ "$from_skill" = "$from_golden" ] \
    || fail "section headings differ:\n$(diff <(echo "$from_skill") <(echo "$from_golden") || true)"
}

# --- Guard against draft-review vocabulary leakage ---

@test "fixture does not contain draft-review verdict vocabulary" {
  ! echo "$FIXTURE_CONTENT" | grep -qiE '(PASSES VERIFICATION|Draft Verification Rubric)'
}
