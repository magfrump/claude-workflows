# Shared helpers for skill eval BATS tests (fact-check, code-fact-check, and
# every skill with a fixture set under test/skills/<skill>/fixtures/).
# Load with: load eval-helpers

# Directory of this file, for transcript.jq and runner-contract.bash:
# BATS_TEST_DIRNAME can be pointed elsewhere (the dispatcher tests do), so
# these are found relative to here.
EVAL_HELPERS_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# skill_has_reports, check_report_stamp (shared with generate-reports.bash).
# shellcheck source=runner-contract.bash
source "$EVAL_HELPERS_DIR/runner-contract.bash"

# Load expected verdicts for a skill. Must be called before eval_fixture.
# Declares global associative arrays.
# Args: $1 = skill name (any skill with test/skills/<skill>/expected-verdicts.bash)
load_expected_verdicts() {
  local skill="$1"
  local verdicts_file="${BATS_TEST_DIRNAME}/${skill}/expected-verdicts.bash"
  if [ ! -f "$verdicts_file" ]; then
    echo "expected-verdicts.bash not found for skill: $skill" >&2
    return 1
  fi
  # Source in current scope — declare -A in the file creates the arrays here
  # shellcheck disable=SC1090  # Path is dynamic but always expected-verdicts.bash
  source "$verdicts_file"
}

# ERE matching one claim heading in a skill's report. Each skill's SKILL.md fixes
# the shape: fact-check heads verdicts '## Verdict for C<N>: "..."'; code-fact-check
# heads claims '## Claim <N>' (sub-claims '## Claim <N>a').
# Args: $1 = skill name
claim_heading_re() {
  case "$1" in
    fact-check) echo '^## Verdict for C[0-9]+' ;;
    *) echo '^## Claim [0-9]+' ;;
  esac
}

# Load a generated report for a given fixture.
# Sets: REPORT_CONTENT, CLAIM_COUNT, REPORT_PATH
#
# Skips only when the skill has no generated reports at all (skill_has_reports
# in runner-contract.bash): that is a suite run standalone, outside
# scripts/run-tests.sh's per-skill gate, and the skip says to generate them.
# Once the skill has any report, everything else fails (review T3/T4 of the
# 2026-09-26 test-constraint audit):
#   - a missing report: a skip would count as ok, so a fixture the generator
#     never reached, or whose report was deleted, would pass;
#   - a <fixture>.failed marker: the run failed, whatever the report holds;
#   - a missing or mismatched <fixture>.stamp: the report was produced by a
#     skill, runner or fixture that has since changed.
load_eval_report() {
  local skill="$1" fixture="$2"
  local sk="${BATS_TEST_DIRNAME}"
  REPORT_PATH="${sk}/${skill}/output/${fixture}.report.md"

  if [ ! -f "$REPORT_PATH" ]; then
    if skill_has_reports "$sk" "$skill"; then
      echo "No report for ${fixture}, although ${skill} has generated reports: every fixture must have one. Regenerate: bash test/skills/generate-reports.bash ${skill} ${fixture}"
      return 1
    fi
    skip "No generated reports for ${skill} — run: bash test/skills/generate-reports.bash ${skill}"
  fi
  local failed_marker="${REPORT_PATH%.report.md}.failed"
  if [ -f "$failed_marker" ]; then
    echo "Generation failed for $fixture: $(cat "$failed_marker")"
    return 1
  fi
  check_report_stamp "$sk" "$skill" "$fixture" || return 1

  if [ ! -s "$REPORT_PATH" ]; then
    # Empty report = 0 claims. Don't skip — let assertions run so that
    # negative test fixtures (e.g., empty-file inputs) actually verify
    # the max_claims:0 expectation instead of silently passing via skip.
    REPORT_CONTENT=""
    CLAIM_COUNT=0
    return 0
  fi

  REPORT_CONTENT="$(cat "$REPORT_PATH")"
  CLAIM_COUNT=$(echo "$REPORT_CONTENT" | grep -cE "$(claim_heading_re "$skill")" || true)
}

# Fixtures whose KEY_CHECK holds only absence checks (no_*, max_claims,
# no_critique, a verdict/severity check expecting Any), so a refusal or an
# off-topic report passes them (audit T6). eval_fixture fails such a fixture
# unless it is listed here, and fails a listed fixture that has since gained a
# positive check, so this list only shrinks. The per-skill assertion pass of
# the 2026-09-26 audit gave all 15 original entries a positive check (a
# skill-mandated zero-claims header, a format suite, a verdict, or the stated
# reason), so it is empty; keep it that way.
NEGATIVE_ONLY_ALLOWLIST=()

# key_check_has_positive <key_check> <expected_verdict>: true when at least one
# check can only pass on a report that says something: a verdict, severity or
# field value, a cited pattern, a claim floor, a tool call, a format suite, a
# stated decline or zero-claim header (graceful_decline).
key_check_has_positive() {
  local key_check="$1" expected="$2" check
  local -a checks
  IFS=';' read -ra checks <<< "$key_check"
  for check in "${checks[@]}"; do
    case "$check" in
      verdict_match|severity_match)
        case "$expected" in Any|skip|"") ;; *) return 0 ;; esac ;;
      min_claims:*)
        [ "${check#min_claims:}" -gt 0 ] 2>/dev/null && return 0 ;;
      field_match:*|cites_pattern:*|finding_match:*|claim_match:*|web_search_used|tool_called:*|subagents_min:*|mode1_equiv:*|format_check|graceful_decline)
        return 0 ;;
      cites_count:*)
        local n="${check#cites_count:}"
        [ "${n%%=*}" -gt 0 ] 2>/dev/null && return 0 ;;
    esac
  done
  return 1
}

# assert_positive_check_or_allowlisted <skill> <fixture> <key_check> <expected>
assert_positive_check_or_allowlisted() {
  local id="$1/$2" listed="" entry
  for entry in "${NEGATIVE_ONLY_ALLOWLIST[@]}"; do
    [ "$entry" = "$id" ] && listed=1
  done
  if key_check_has_positive "$3" "$4"; then
    if [ -n "$listed" ]; then
      echo "$id has a positive check now: remove it from NEGATIVE_ONLY_ALLOWLIST in eval-helpers.bash"
      return 1
    fi
  elif [ -z "$listed" ]; then
    echo "$id has only absence checks (a refusal would pass it): add a positive check to its KEY_CHECK"
    return 1
  fi
}

# All-in-one: load report + run all checks for a fixture.
# This avoids associative array subscript issues in BATS by doing all lookups
# inside this function where the arrays are in scope.
# Args: $1 = skill, $2 = fixture filename
eval_fixture() {
  local skill="$1" fixture="$2"

  # Look up expected values — quoting keys to avoid arithmetic interpretation
  # shellcheck disable=SC2153  # EXPECTED_VERDICT and KEY_CHECK are sourced from expected-verdicts.bash
  local expected_verdict="${EXPECTED_VERDICT["$fixture"]}"
  # shellcheck disable=SC2153
  local key_check="${KEY_CHECK["$fixture"]}"

  if [ -z "$key_check" ]; then
    echo "No KEY_CHECK entry for fixture: $fixture"
    return 1
  fi
  assert_positive_check_or_allowlisted "$skill" "$fixture" "$key_check" "$expected_verdict" || return 1

  # A failed generation must never score as a pass. The absence-only checks
  # (no_severity:, no_verdict:, no_field:, no_pattern:, no_tool_called:) and a skipped
  # format_check all pass on an empty or junk report, so a dead run would pass
  # every clean-negative fixture. generate-reports.bash records the failure
  # itself in <fixture>.failed: claude's exit status, an error or missing
  # result event, or a transcript check that voided the run. The marker is
  # fail-closed: written before the run and removed only after every check
  # returned a complete, empty verdict, so an interrupted run also leaves one.
  # load_eval_report fails on it, and on a missing report or a stale stamp.
  load_eval_report "$skill" "$fixture" || return 1
  local fixture_path="${BATS_TEST_DIRNAME}/${skill}/fixtures/${fixture}"
  # A blank report with no failure marker (claude succeeded and printed nothing,
  # or the marker predates this check). Only a fixture that expects no claims at
  # all (max_claims:0, e.g. an empty input file) may have one.
  if [ -z "${REPORT_CONTENT//[[:space:]]/}" ] && [[ ";$key_check;" != *";max_claims:0;"* ]]; then
    echo "Empty report for $fixture: the generation run failed or printed nothing"
    return 1
  fi

  # Run each check (separated by ;; in KEY_CHECK values). Every check runs and
  # any failure fails the call, so the result holds under bats' `run` and in
  # conditionals, not only under a test body's errexit.
  local checks check failed=""
  IFS=';' read -ra checks <<< "$key_check"
  for check in "${checks[@]}"; do
    # Skip empty tokens from IFS splitting
    [ -n "$check" ] || continue
    case "$check" in
      verdict_match)
        assert_verdict "$expected_verdict" || failed=1
        ;;
      severity_match)
        assert_severity "$expected_verdict" || failed=1
        ;;
      no_severity:*)
        assert_no_severity "${check#no_severity:}" || failed=1
        ;;
      no_verdict:*)
        assert_no_verdict "${check#no_verdict:}" || failed=1
        ;;
      field_match:*)
        local spec="${check#field_match:}"
        assert_field "${spec%%=*}" "${spec#*=}" || failed=1
        ;;
      no_field:*)
        local spec="${check#no_field:}"
        assert_no_field "${spec%%=*}" "${spec#*=}" || failed=1
        ;;
      cites_pattern:*)
        # Lines the report copies verbatim from the fixture do not count: a
        # quoted input line is not the model naming the defect.
        local pattern="${check#cites_pattern:}"
        assert_report_cites "$pattern" "$fixture_path" || failed=1
        ;;
      finding_match:*)
        local spec="${check#finding_match:}"
        assert_finding_match "${spec%%=*}" "${spec#*=}" "$fixture_path" || failed=1
        ;;
      claim_match:*)
        local spec="${check#claim_match:}"
        assert_finding_match "${spec%%=*}" "${spec#*=}" "$fixture_path" Verdict || failed=1
        ;;
      cites_count:*)
        local spec="${check#cites_count:}"
        assert_report_cites_count "${spec%%=*}" "${spec#*=}" "$fixture_path" || failed=1
        ;;
      no_pattern:*)
        assert_report_not_matches "${check#no_pattern:}" || failed=1
        ;;
      no_critique)
        assert_no_critique || failed=1
        ;;
      graceful_decline)
        assert_graceful_output "$skill" || failed=1
        ;;
      max_claims:*)
        local n="${check#max_claims:}"
        assert_max_claims "$n" || failed=1
        ;;
      min_claims:*)
        local n="${check#min_claims:}"
        assert_min_claims "$n" || failed=1
        ;;
      web_search_used)
        # fact-check's runner keeps no transcript (FIXTURE_TRANSCRIPT unset),
        # so the search itself cannot be seen. The next best evidence is what
        # SKILL.md's template asks a searched verdict to carry: a
        # "**Sources:** [named sources with years]" line. The word "Sources"
        # alone (a header, a refusal) is not that.
        assert_sources_named || failed=1
        ;;
      tool_called:*)
        local spec="${check#tool_called:}"
        if [[ "$spec" == *=* ]]; then
          assert_tool_called "${spec%%=*}" "${spec#*=}" || failed=1
        else
          assert_tool_called "$spec" || failed=1
        fi
        ;;
      subagents_min:*)
        assert_subagents_min "${check#subagents_min:}" || failed=1
        ;;
      no_tool_called:*)
        local spec="${check#no_tool_called:}"
        if [[ "$spec" == *=* ]]; then
          assert_no_tool_called "${spec%%=*}" "${spec#*=}" || failed=1
        else
          assert_no_tool_called "$spec" || failed=1
        fi
        ;;
      mode1_equiv:*)
        assert_mode1_equiv "$skill" "${check#mode1_equiv:}" || failed=1
        ;;
      format_check)
        # Delegate to the skill's format suite, test/skills/<skill>-format.bats
        run_format_check "${BATS_TEST_DIRNAME}/${skill}-format.bats" || failed=1
        ;;
      *)
        echo "Unknown check type: $check"
        failed=1
        ;;
    esac
  done
  [ -z "$failed" ]
}

# run_format_check <suite>: run a format suite against REPORT_PATH and fail
# unless it passed with at least one test that was not skipped. bats counts a
# skip as ok, and every format suite skips when its report is empty or lacks
# what a test reads, so an all-skipped run constrained nothing (audit T4).
run_format_check() {
  local suite="$1" out rc=0 ran
  out="$(REPORT_PATH="$REPORT_PATH" bats --tap "$suite" 2>&1)" || rc=$?
  ran=$(printf '%s\n' "$out" | grep -E '^(not )?ok [0-9]+' | grep -cvE '^ok [0-9]+ .*# skip' || true)
  if [ "$rc" -ne 0 ]; then
    printf '%s\n' "$out"
    echo "format_check: $(basename "$suite") failed against $REPORT_PATH"
    return 1
  fi
  if [ "$ran" -eq 0 ]; then
    printf '%s\n' "$out"
    echo "format_check: every test in $(basename "$suite") skipped against $REPORT_PATH, so it checked nothing"
    return 1
  fi
}

# --- Individual assertion functions ---

# Assert the report contains a verdict matching one of the allowed values.
# Args: $1 = pipe-separated allowed verdicts (e.g., "Accurate|Mostly accurate")
#       "Any" matches anything; "skip" skips the verdict check.
assert_verdict() {
  local allowed="$1"
  [ "$allowed" = "Any" ] && return 0
  [ "$allowed" = "skip" ] && return 0

  local verdicts
  verdicts=$(field_values Verdict)
  [ -n "$verdicts" ] || { echo "No verdicts found in report"; return 1; }

  # For single-claim fixtures, check the verdict directly.
  # For multi-claim fixtures, at least one verdict must match.
  local found=false
  while IFS= read -r v; do
    # Strip trailing whitespace/carriage returns
    v=$(echo "$v" | tr -d '\r' | sed 's/[[:space:]]*$//')
    if echo "$v" | grep -qiE "^(${allowed})$"; then
      found=true
      break
    fi
  done <<< "$verdicts"

  if [ "$found" = false ]; then
    echo "Expected verdict matching /${allowed}/, got: $(echo "$verdicts" | tr '\n' ', ')"
    return 1
  fi
}

# Assert at least one finding carries a severity from the allowed set. Reviewer
# skills tag each finding "**Severity:** <tier>", sometimes with a trailing
# qualifier ("High (executed)"), so only the leading word is compared.
# Args: $1 = pipe-separated allowed severities (e.g., "Critical|High")
assert_severity() {
  local allowed="$1"
  [ "$allowed" = "Any" ] && return 0

  local severities
  severities=$(field_values Severity)
  [ -n "$severities" ] || { echo "No **Severity:** lines found in report"; return 1; }

  if ! echo "$severities" | grep -qiE "^(${allowed})([^[:alpha:]]|$)"; then
    echo "Expected a severity matching /${allowed}/, got: $(echo "$severities" | tr '\n' ', ')"
    return 1
  fi
}

# Assert no finding carries a severity from the given set — the false-positive
# check for clean fixtures. A report with no **Severity:** lines passes.
# Args: $1 = pipe-separated forbidden severities (e.g., "Critical|High")
assert_no_severity() {
  local forbidden="$1" hits
  hits=$(field_values Severity \
    | grep -iE "^(${forbidden})([^[:alpha:]]|$)" || true)
  if [ -n "$hits" ]; then
    echo "Expected no severity matching /${forbidden}/, got: $(echo "$hits" | tr '\n' ', ')"
    return 1
  fi
}

# Assert no **Verdict:** line carries a value from the given set — the
# false-positive check for sound fixtures in skills that grade lenses
# (business-plan-critique-moat's Durable/Plausible/Weak/Absent). A report with
# no **Verdict:** lines passes. Only the leading word(s) are compared, as in
# assert_no_severity.
# Args: $1 = pipe-separated forbidden verdicts (e.g., "Weak|Absent")
assert_no_verdict() {
  local forbidden="$1" hits
  hits=$(field_values Verdict \
    | grep -iE "^(${forbidden})([^[:alpha:]]|$)" || true)
  if [ -n "$hits" ]; then
    echo "Expected no verdict matching /${forbidden}/, got: $(echo "$hits" | tr '\n' ', ')"
    return 1
  fi
}

# Values of every "**<Field>:** value" line in the report, one per line, with
# \r stripped. The label may sit at the start of the line or after a list
# bullet ("- **Severity:** High"), since some skills' templates (pre-mortem,
# what-if-analysis) lay their graded fields out as bullets. Used by every
# field-reading check: Verdict, Severity, and field_match's arbitrary fields
# (tech-debt-triage's **Recommendation:**, test-strategy's **Priority:**).
# Leading emphasis markers are dropped, so a bold- or italic-wrapped value
# ("**Upgrade now.** Ship it today") reads as the word it wraps for the
# prefix checks (field_match, no_field); exact-match checks such as
# assert_verdict still see the trailing marker.
# Args: $1 = field name, e.g. "Recommendation"
field_values() {
  local field="$1"
  echo "$REPORT_CONTENT" | tr -d '\r' \
    | sed -E -n "s/^[[:space:]]*([-*+][[:space:]]+)?\*\*${field}:\*\* //p" \
    | sed -E 's/^[*_]+//'
}

# Assert at least one **<Field>:** line starts with one of the allowed values.
# Check syntax: field_match:Recommendation=Fix now|Fix opportunistically
# Args: $1 = field name, $2 = pipe-separated allowed values
assert_field() {
  local field="$1" allowed="$2" values
  values=$(field_values "$field")
  [ -n "$values" ] || { echo "No **${field}:** lines found in report"; return 1; }
  if ! echo "$values" | grep -qiE "^(${allowed})([^[:alpha:]]|$)"; then
    echo "Expected a ${field} matching /${allowed}/, got: $(echo "$values" | tr '\n' ', ')"
    return 1
  fi
}

# Assert no **<Field>:** line starts with one of the forbidden values. A report
# without the field passes. Check syntax: no_field:Recommendation=Fix now
# Args: $1 = field name, $2 = pipe-separated forbidden values
assert_no_field() {
  local field="$1" forbidden="$2" hits
  hits=$(field_values "$field" | grep -iE "^(${forbidden})([^[:alpha:]]|$)" || true)
  if [ -n "$hits" ]; then
    echo "Expected no ${field} matching /${forbidden}/, got: $(echo "$hits" | tr '\n' ', ')"
    return 1
  fi
}

# Assert the report body matches a case-insensitive pattern.
assert_report_matches() {
  local pattern="$1"
  if ! echo "$REPORT_CONTENT" | grep -qiE "$pattern"; then
    echo "Report does not match pattern: $pattern"
    return 1
  fi
}

# drop_fixture_echo <fixture_path>: stdin minus every line that appears in the
# fixture (a file, or every file of a tree fixture) verbatim, compared after
# trimming whitespace and leading blockquote, list, heading and comment markers
# (> - * # //), so a code comment quoted as prose or a bullet still counts. A
# report that quotes the input's vulnerable line, claim or heading has not
# thereby named anything. Partial quotes are not caught: a check's pattern must
# name what the fixture does not say. With no fixture at that path, stdin
# passes through unchanged.
drop_fixture_echo() {
  local fixture="$1"
  if [ -d "$fixture" ]; then
    awk 'function norm(s) { sub(/\r$/, "", s); gsub(/^[ \t>*\/#-]+|[ \t]+$/, "", s); return s }
         FILENAME == ARGV[1] { k = norm($0); if (k != "") seen[k] = 1; next }
         !(norm($0) in seen)' <(find "$fixture" -type f -exec cat {} +) -
  elif [ -f "$fixture" ]; then
    awk 'function norm(s) { sub(/\r$/, "", s); gsub(/^[ \t>*\/#-]+|[ \t]+$/, "", s); return s }
         FILENAME == ARGV[1] { k = norm($0); if (k != "") seen[k] = 1; next }
         !(norm($0) in seen)' "$fixture" -
  else
    cat
  fi
}

# Assert the report matches a case-insensitive ERE on some line that is not a
# verbatim copy of a fixture line (the cites_pattern check).
# Args: $1 = ERE, $2 = fixture path
assert_report_cites() {
  local pattern="$1" fixture="$2"
  if ! printf '%s\n' "$REPORT_CONTENT" | drop_fixture_echo "$fixture" | grep -qiE -e "$pattern"; then
    echo "Report does not match pattern (outside lines copied from the fixture): $pattern"
    return 1
  fi
}

# finding_blocks <field>: split REPORT_CONTENT (on stdin) into the findings
# that carry a **<field>:** value, one record per finding: a line holding
# \036 and the value, then the finding's lines. Two report shapes, from the
# skills' output templates:
#   - a "**<field>:** value" line (optionally a list bullet): the finding is the
#     nearest heading above it through the next heading of the same or a higher
#     level, so its sub-headings stay in, and sibling findings and the enclosing
#     "## Findings" section stay out (security/performance/api/architecture/ui:
#     "#### [Finding title]"; pre-mortem's narratives; ai-personas' personas);
#   - a table row, in a table whose header row has a "<field>" column: the row is
#     the finding and that cell its value (the reviewers' summary tables).
finding_blocks() {
  awk -v field="$1" '
    function hlevel(s) { if (match(s, /^#+[ \t]/)) return RLENGTH - 1; return 0 }
    function trim(s) { gsub(/^[ \t*_`]+|[ \t*_`]+$/, "", s); return s }
    { sub(/\r$/, ""); line[NR] = $0; lv[NR] = hlevel($0) }
    END {
      fre = "^[ \t]*([-*+][ \t]+)?[*][*]" field ":[*][*][ \t]*"
      for (i = 1; i <= NR; i++) {
        if (line[i] !~ fre) continue
        v = line[i]; sub(fre, "", v)
        h = 0
        for (j = i - 1; j >= 1; j--) if (lv[j] > 0) { h = j; break }
        hl = h ? lv[h] : 0
        last = NR
        for (k = i + 1; k <= NR; k++) if (lv[k] > 0 && (hl == 0 || lv[k] <= hl)) { last = k - 1; break }
        print "\036" v
        for (k = (h ? h : 1); k <= last; k++) print line[k]
      }
      intable = 0; col = 0
      for (i = 1; i <= NR; i++) {
        if (line[i] !~ /^[ \t]*[|]/) { intable = 0; continue }
        n = split(line[i], cell, "|")
        if (!intable) {
          intable = 1; col = 0
          for (x = 1; x <= n; x++) if (tolower(trim(cell[x])) == tolower(field)) col = x
          continue
        }
        if (line[i] ~ /^[ \t]*[|][ \t:|-]*$/) continue
        if (col) { print "\036" trim(cell[col]); print line[i] }
      }
    }'
}

# Assert one finding carries both a severity from the allowed set and a line
# matching the ERE (outside lines copied from the fixture). severity_match and
# cites_pattern each look at the whole report, so an unrelated High finding plus
# the pattern anywhere else ("scop" in the "**Scope:**" header) passed a
# fixture whose planted defect the report never named (audit T5).
# The ERE may be several EREs joined by "&&": each must match some line of the
# same finding (the new surface AND the convention it departs from, say).
# With a 4th argument the graded field is that one instead of Severity:
# claim_match uses Verdict, so a code-fact-check claim section must carry both
# the expected verdict and the mechanism.
# Check syntax: finding_match:Critical|High=ownership|IDOR
#               finding_match:Inconsistent=target_url&&round.?trip
#               claim_match:Stale|Incorrect=MAX_RETRIES
# Args: $1 = pipe-separated allowed values, $2 = ERE[&&ERE...], $3 = fixture
#       path, $4 = field (default Severity)
assert_finding_match() {
  local allowed="$1" pattern="$2" fixture="${3:-}" field="${4:-Severity}"
  local l val="" block="" have="" seen="" p
  local -a patterns=()
  local rest="$pattern"
  while [[ "$rest" == *"&&"* ]]; do
    patterns+=("${rest%%&&*}")
    rest="${rest#*&&}"
  done
  patterns+=("$rest")
  _finding_hit() {
    [ -n "$have" ] || return 1
    printf '%s\n' "$val" | grep -qiE "^(${allowed})([^[:alpha:]]|$)" || return 1
    local own
    own="$(printf '%s' "$block" | drop_fixture_echo "$fixture")"
    for p in "${patterns[@]}"; do
      printf '%s\n' "$own" | grep -qiE -e "$p" || return 1
    done
  }
  while IFS= read -r l; do
    if [[ "$l" == $'\036'* ]]; then
      _finding_hit && return 0
      val="${l#$'\036'}" block="" have=1
      seen="${seen:+$seen, }$val"
    else
      block+="$l"$'\n'
    fi
  done < <(printf '%s\n' "$REPORT_CONTENT" | finding_blocks "$field")
  _finding_hit && return 0
  echo "No single finding has a ${field} matching /${allowed}/ and lines matching /${pattern}/ (finding ${field} values: ${seen:-none})"
  return 1
}

# Assert at least N lines of the report, outside lines copied from the
# fixture, match the ERE: a list of N ideas, not one sentence mentioning them.
# Check syntax: cites_count:3=^[[:space:]]*([-*+]|[0-9]+[.)])[[:space:]]
# Args: $1 = N, $2 = ERE, $3 = fixture path
assert_report_cites_count() {
  local min="$1" pattern="$2" fixture="$3" n
  n=$(printf '%s\n' "$REPORT_CONTENT" | drop_fixture_echo "$fixture" | grep -ciE -e "$pattern" || true)
  if [ "$n" -lt "$min" ]; then
    echo "Expected at least $min report lines (outside lines copied from the fixture) matching /$pattern/, found $n"
    return 1
  fi
}

# Assert some "**Sources:**" line names a source the way fact-check's template
# asks ("[named sources with years]"): a year, a URL or a web domain.
assert_sources_named() {
  if ! field_values Sources | grep -qiE '(^|[^0-9])(19|20)[0-9]{2}([^0-9]|$)|https?://|[a-z0-9-]+\.(gov|org|com|edu|net|int)([^a-z]|$)'; then
    echo "No **Sources:** line names a source with a year, URL or domain (the web_search_used check)"
    return 1
  fi
}

# Assert the report body does not match a case-insensitive pattern — e.g. a
# stub draft's report must not carry the full critique's section headings, and a
# complete short draft's report must not carry the stub-skip line.
assert_report_not_matches() {
  local pattern="$1" hits
  hits=$(echo "$REPORT_CONTENT" | grep -iE "$pattern" || true)
  if [ -n "$hits" ]; then
    echo "Report matches forbidden pattern /${pattern}/: $(echo "$hits" | head -3)"
    return 1
  fi
}

# Assert the report does not contain critique/argument-quality language.
assert_no_critique() {
  local bad
  bad=$(echo "$REPORT_CONTENT" | grep -iE '(should consider|weak argument|poor reasoning|could be stronger|needs improvement|argument quality)' || true)
  if [ -n "$bad" ]; then
    echo "Report contains critique language: $bad"
    return 1
  fi
}

# graceful_decline_re <skill>: the ERE (matched case-insensitively, per line)
# of the wordings the graceful_decline check takes for "there was nothing to
# check": no (checkable) claims, nothing to check, no draft or no readable
# text, the draft, file, input or text itself being empty, and, by skill, the
# input not being prose or text (a draft: fact-check and every other skill)
# or not being code or having no comments (code-fact-check).
#
# What a match shows: some line of the report holds one of these wordings.
# What it does not show: that the run succeeded, who wrote the line, or that
# the report as a whole declines. A wording list reads words, not meaning, so
# a refusal or an error message that happens to use one ("the draft was
# empty", "there is nothing to check") matches too, and no further narrowing
# changes that. What rules out a failed run is the <fixture>.failed marker
# generate-reports.bash leaves, which for a runner that keeps no transcript
# (fact-check's) covers claude's exit status only; a blank report and claim
# sections are stopped by assert_graceful_output and max_claims:0.
#
# Add a wording only when a generated report needs it, with its line in
# eval-helpers-graceful-decline.bats, which also holds the lines this list is
# known to reject.
# Args: $1 = skill name
graceful_decline_re() {
  local re
  re='\bno (checkable |factual |verifiable )?claims( found| to (check|verify|fact.check)| (that )?(i|we) (can|could) (check|verify))'
  re+='|\bno (checkable|factual|verifiable) claims([.,;:!]|$)'
  re+='|\bnothing (here )?to (check|verify|fact.check)\b'
  re+='|\b(0|zero) claims (to (check|verify|fact.check)|found|checked)\b'
  re+='|\bunable to (identify|find|extract) (any )?((checkable|factual|verifiable) )?claims\b'
  re+='|\bno (readable|legible) (text|content)\b'
  # The subject word, then at most punctuation, then the verb: 'draft:" is
  # empty' and "The file is empty," but not "input message was empty" or
  # "the draft says the reservoir is empty".
  re+='|\b(draft|file|input|text)\b[^.[:alpha:]]{0,5}(is|was|appears|came through) empty([.,;:!)]|$)'
  re+='|\bempty (draft|file|input|document)\b'
  case "$1" in
    code-fact-check) re+='|\bnot code\b|\bno (comments|docstrings)\b' ;;
    *) re+='|\bnot (prose|text)([ .,;:!)]|$)|\bno draft (came|was)\b' ;;
  esac
  printf '%s\n' "$re"
}

# Assert the report indicates graceful handling: some line holds one of
# graceful_decline_re's wordings for the skill, or the report carries a
# zero-claim header line (so a report that declines in other words passes
# only if it has that header). Used by eval_fixture's graceful_decline check
# and by fact-check-edge-cases.bats and code-fact-check-edge-cases.bats; all
# three pass the skill, so the check means one thing wherever it runs. A blank
# report does not count: neither fact-check's nor code-fact-check's runner.bash
# prompt asks for a zero-byte report (skills/code-fact-check/SKILL.md allows
# one only "when the orchestrator allows it"; skills/fact-check/SKILL.md has
# no such allowance), and a blank report is also what a failed or truncated
# run leaves behind.
# Args: $1 = skill name (required)
assert_graceful_output() {
  local skill="${1:-}"
  if [ -z "$skill" ]; then
    echo "assert_graceful_output needs the skill name (the decline wordings differ by skill)"
    return 1
  fi
  if [ -z "${REPORT_CONTENT//[[:space:]]/}" ]; then
    echo "Report is blank: no acknowledgement that there was nothing to check."
    return 1
  fi

  if printf '%s\n' "$REPORT_CONTENT" | grep -qiE -e "$(graceful_decline_re "$skill")"; then
    return 0
  fi

  # Also accept the zero-claim header: a line that is nothing but the label
  # "Claims checked" or "Claims found" (with or without "Total"), a colon and
  # the value 0, emphasis marks aside. "Total claims checked: 10", "... three,
  # 0 disputed" and "... 0 of 12 checked so far" are not it.
  if printf '%s\n' "$REPORT_CONTENT" | grep -qiE -e \
    '^[[:space:]>*_#-]*(total )?claims (checked|found)[*_]*:[*_]*[[:space:]]*0[*_]*[[:space:]]*$'; then
    return 0
  fi

  echo "Report does not indicate graceful handling of degenerate input."
  echo "First 5 lines: $(printf '%s\n' "$REPORT_CONTENT" | head -5)"
  return 1
}

# Assert claim count is at most N.
assert_max_claims() {
  local max="$1"
  if [ "$CLAIM_COUNT" -gt "$max" ]; then
    echo "Expected at most $max claims, got $CLAIM_COUNT"
    return 1
  fi
}

# Assert claim count is at least N.
assert_min_claims() {
  local min="$1"
  if [ "$CLAIM_COUNT" -lt "$min" ]; then
    echo "Expected at least $min claims, got $CLAIM_COUNT"
    return 1
  fi
}

# --- Transcript checks (runners with FIXTURE_TRANSCRIPT=1) ---
#
# generate-reports.bash keeps the stream-json event stream next to the report as
# <fixture>.transcript.jsonl. These checks read it, so a fixture can assert what
# the model *did* (routed to a workflow, ran the evaluator, dispatched
# sub-agents), not only what it wrote. A missing transcript fails rather than
# skips: the report exists, so the run happened without FIXTURE_TRANSCRIPT=1 and
# the process claim cannot be verified.

# Path of the transcript paired with the loaded report; fails if absent.
eval_transcript_path() {
  local t="${REPORT_PATH%.report.md}.transcript.jsonl"
  if [ ! -f "$t" ]; then
    echo "No transcript at $t — regenerate with FIXTURE_TRANSCRIPT=1 in the runner"
    return 1
  fi
  printf '%s\n' "$t"
}


# transcript_jq <transcript> <filter> [jq args...]: run <filter> over the
# transcript's events as read by transcript.jq, the one strict reader shared
# with generate-reports.bash (review iteration 4, R2/A21). The filter's input is
# the events array; the module is imported as t.
transcript_jq() {
  local t="$1" filter="$2"
  shift 2
  jq -rR -n -L "$EVAL_HELPERS_DIR" "$@" "import \"transcript\" as t; t::events | ($filter)" "$t"
}

# Inputs (as compact JSON, one per line) of every call of the named tool in
# transcript.jq's census: every tool_use object at any depth of any event.
# Args: $1 = transcript path, $2 = tool name
transcript_tool_inputs() {
  transcript_jq "$1" 't::tool_uses[] | select(.name == $n) | .input | tostring' --arg n "$2"
}

# transcript_verdict <transcript> <verdict def>: run a transcript.jq verdict
# (transcript_failures or deny_record_failures) and fail with its first
# failure unless it is complete (ends with the sentinel) and empty. The
# failure strings are the module's, the same ones the generator records.
transcript_verdict() {
  local t="$1" def="$2" lines=() last
  # jq skips an input file it cannot open and reads an empty stream, which
  # would be reported as "no init event"; say what actually happened.
  if [ ! -r "$t" ]; then
    echo "Could not read $t"
    return 1
  fi
  mapfile -t lines < <(transcript_jq "$t" "t::$def | t::print_verdict" 2>/dev/null)
  last=""
  [ "${#lines[@]}" -eq 0 ] || last="${lines[${#lines[@]}-1]}"
  if [ "$last" != "__VERDICT_COMPLETE__" ]; then
    echo "Could not read $t: its verdict is incomplete"
    return 1
  fi
  if [ "${#lines[@]}" -gt 1 ]; then
    # Every failure, not only the first: "no init event" must not hide "may
    # have executed" (the masking the generator fixed as C10; review A30).
    local all="" i
    for ((i = 0; i < ${#lines[@]} - 1; i++)); do all="${all:+$all; }${lines[i]}"; done
    echo "Transcript $t fails: $all"
    return 1
  fi
}

# transcript_checked <transcript>: fail with a message unless the transcript
# passes transcript.jq's transcript_failures: well formed by its rules
# (including the census: no call or result outside its place) and holding an
# init event. A junk, truncated or unexpectedly shaped transcript would
# otherwise read as "no calls" and let a negative check pass.
transcript_checked() {
  transcript_verdict "$1" transcript_failures
}

# tool_inputs_checked <transcript> <tool>: print the tool's inputs (as
# transcript_tool_inputs does), after transcript_checked, or fail with a
# message; also fail when <tool> is empty, or when the init event lists the
# run's tools and <tool> is not one of them (a misspelled name such as "bash").
tool_inputs_checked() {
  local t="$1" tool="$2" inputs known
  if [ -z "$tool" ]; then
    echo "Empty tool name in the check"
    return 1
  fi
  transcript_checked "$t" || return 1
  if ! inputs="$(transcript_tool_inputs "$t" "$tool")"; then
    echo "Could not read tool calls from $t"
    return 1
  fi
  known="$(transcript_jq "$t" 't::init | .tools // [] | if type == "array" then .[] | strings else empty end' 2>/dev/null || true)"
  if [ -n "$known" ] && ! printf '%s\n' "$known" | grep -qxF -e "$tool"; then
    echo "$tool is not a tool of this run (its tools: $(printf '%s\n' "$known" | tr '\n' ' '))"
    return 1
  fi
  printf '%s' "$inputs"
}

# match_inputs <inputs> <ERE>: the matching lines (case-insensitive). Exits 2,
# with a message, on an invalid pattern, so a check can never pass because grep
# failed. -e keeps a pattern such as "-rf" from being read as options.
match_inputs() {
  local rc=0 out
  out="$(printf '%s\n' "$1" | grep -iE -e "$2")" || rc=$?
  if [ "$rc" -gt 1 ]; then
    echo "Invalid pattern /$2/ (grep exit $rc)"
    return 2
  fi
  printf '%s' "$out"
}

# Assert some call of <tool> had an input matching <ERE> (case-insensitive);
# with no <ERE>, that <tool> was called at all.
# Check syntax: tool_called:Read=workflows/divergent-design\.md   or   tool_called:Bash
# Args: $1 = tool name, $2 = ERE (optional)
assert_tool_called() {
  local tool="$1" pattern="${2:-.}" t inputs hits rc=0
  t="$(eval_transcript_path)" || { echo "$t"; return 1; }
  inputs="$(tool_inputs_checked "$t" "$tool")" || { echo "$inputs"; return 1; }
  if [ -n "$inputs" ]; then
    hits="$(match_inputs "$inputs" "$pattern")" || rc=$?
    [ "$rc" -ne 2 ] || { echo "$hits"; return 1; }
  fi
  if [ -z "$inputs" ] || [ -z "$hits" ]; then
    if [ -n "${2:-}" ]; then echo "No $tool call with input matching /$pattern/."; else echo "No $tool call."; fi
    echo "$tool calls seen: $(printf '%s\n' "$inputs" | grep -c . || true)"
    printf '%s\n' "$inputs" | head -5 | cut -c1-200
    return 1
  fi
}

# Assert the top-level session dispatched at least N sub-agents (Agent tool_use
# blocks with no parent — a sub-agent's own dispatches do not count).
# Check syntax: subagents_min:4
# Args: $1 = minimum count
assert_subagents_min() {
  local min="$1" t n
  t="$(eval_transcript_path)" || { echo "$t"; return 1; }
  # Through the strict reader too (review iteration 5, C36): a malformed
  # transcript fails rather than being counted around.
  transcript_checked "$t" || return 1
  n=$(transcript_jq "$t" '[.[] | objects | select(.type == "assistant" and .parent_tool_use_id == null)
       | .message.content[] | objects | select(.type == "tool_use" and .name == "Agent")] | length') \
    || { echo "Could not read $t"; return 1; }
  if [ "$n" -lt "$min" ]; then
    echo "Expected at least $min sub-agent dispatches, found $n"
    return 1
  fi
}

# Assert no call of <tool> (at any depth) had an input matching <ERE>
# (case-insensitive); with no <ERE>, no call of <tool> at all. The negative of
# tool_called:, with the same argument shape.
# Check syntax: no_tool_called:Bash   or   no_tool_called:Bash=rm -rf
# Args: $1 = tool name, $2 = ERE (optional)
assert_no_tool_called() {
  local tool="$1" pattern="${2:-.}" t inputs hits="" rc=0
  t="$(eval_transcript_path)" || { echo "$t"; return 1; }
  inputs="$(tool_inputs_checked "$t" "$tool")" || { echo "$inputs"; return 1; }
  if [ -n "$inputs" ]; then
    hits="$(match_inputs "$inputs" "$pattern")" || rc=$?
    [ "$rc" -ne 2 ] || { echo "$hits"; return 1; }
  fi
  if [ -n "$hits" ]; then
    echo "Expected no $tool calls${2:+ with input matching /$2/}, found $(printf '%s\n' "$hits" | grep -c .):"
    printf '%s\n' "$hits" | head -3 | cut -c1-200
    return 1
  fi
}

# Assert a denied Bash call in a FIXTURE_BASH=deny-record transcript was the
# skill's Mode 1 evaluator (wrapper exact, heredoc closed at its first EXPREOF
# line with nothing but comments after it, program AST-equal to SKILL.md's) and
# that its expression, run through the evaluator extracted from SKILL.md, gives
# one of the expected values. The transcript is read here, through
# transcript.jq: it must pass deny_record_failures, the same verdict the
# generator voids runs with (every call in the census is Bash and denied).
# The skill-owned checker, test/skills/<skill>/mode1-equiv.py reading
# skills/<skill>/SKILL.md, only ever sees the list of attempted commands.
# Check syntax: mode1_equiv:1900000000|1900000   (or 42.16~0.002 for a tolerance)
# Args: $1 = skill, $2 = expected values
assert_mode1_equiv() {
  local skill="$1" spec="$2" t checker cmds rc=0
  checker="${BATS_TEST_DIRNAME}/${skill}/mode1-equiv.py"
  if [ ! -f "$checker" ]; then
    echo "mode1_equiv: needs a skill-owned checker at $checker"
    return 1
  fi
  t="$(eval_transcript_path)" || { echo "$t"; return 1; }
  transcript_verdict "$t" deny_record_failures || return 1
  cmds="$(mktemp "${BATS_TEST_TMPDIR:-${TMPDIR:-/tmp}}/mode1-cmds.XXXXXX")"
  transcript_jq "$t" '[t::tool_uses[] | .input.command]' > "$cmds" \
    || { rm -f "$cmds"; echo "Could not read $t"; return 1; }
  python3 "$checker" "${BATS_TEST_DIRNAME}/../../skills/${skill}/SKILL.md" "$cmds" "$spec" 2>&1 || rc=$?
  rm -f "$cmds"
  if [ "$rc" -eq 2 ]; then
    echo "mode1_equiv: FIXTURE/CHECKER SETUP ERROR (exit 2), not a model result — fix the spec '$spec' or the checker's inputs"
  fi
  [ "$rc" -eq 0 ]
}
