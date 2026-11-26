# Shared keyword arrays for critic semantic dimension tests.
# Load with: load ../critic-dimensions  (from a critic subdirectory)
#
# Each array lists keywords that MUST appear in a well-formed critique
# of the corresponding type, except those a *_CONDITIONAL_KEYWORDS array
# names, which must appear only when the report has their section.  These
# are not exhaustive — they represent the semantic dimensions that
# distinguish each critic persona.

# Cowen-style critique: economist reasoning, stress-testing arguments
# shellcheck disable=SC2034  # Used by test files that source this helper
COWEN_DIMENSION_KEYWORDS=(
  "inversion"       # What Survives the Inversion
  "boring"          # The Boring Explanation
  "revealed"        # Revealed vs. Stated preferences
  "analogy"         # Cross-domain analogy
  "contingent"      # Contingent Assumptions
  "market"          # What the Market Says
  "sub-claim"       # Argument decomposition into sub-claims
)

# Yglesias-style critique: policy mechanism, institutional analysis
# shellcheck disable=SC2034  # Used by test files that source this helper
YGLESIAS_DIMENSION_KEYWORDS=(
  "mechanism"       # The Goal vs. the Mechanism
  "lever"           # The Boring Lever
  "money"           # Follow the Money
  "scale"           # The Scale Test
  "adoption"        # Political Survival / Adoption Viability
  "cost disease"    # The Cost Disease Check (conditional: see YGLESIAS_CONDITIONAL_KEYWORDS)
  "org chart"       # The Org Chart — institutional analysis
)

# Yglesias keywords required only when the report has the section, and then in
# the section's body: "<keyword>|<section heading ERE>" (the reverse of
# SECTION_KEYWORDS in yglesias-critique-format.bats, which is "<heading
# ERE>|<keyword ERE>": here the heading ERE goes last so that it may hold a
# "|", and the keyword is a literal). SKILL.md opens The
# Cost Disease Check with "If relevant", so a critique of a draft outside a
# cost-diseased sector may leave the section out; yglesias-critique's
# dimensions.bats reads this array, and dimensions-skill.bats checks that
# SKILL.md still says "If relevant" for each entry. (COWEN_DIMENSION_KEYWORDS
# has no such array: cowen-critique's SKILL.md also opens What the Market Says
# with "If relevant", but its dimensions.bats still requires "market".)
# shellcheck disable=SC2034  # Used by test files that source this helper
YGLESIAS_CONDITIONAL_KEYWORDS=(
  "cost disease|(The )?Cost Disease Check"
)

# dimension_section_body <content> <heading ERE>: print the body of the first
# section whose heading matches (case-insensitively, at any heading level, with
# or without a leading number such as "6. "), up to the next heading of the
# same or a higher level, so its own subsections stay in. Returns 1 when the
# report has no such section.
dimension_section_body() {
  printf '%s\n' "$1" | awk -v title="$2" '
    function level(s) { return match(s, /^#+[ \t]/) ? RLENGTH - 1 : 0 }
    {
      l = level($0)
      if (inside) { if (l > 0 && l <= lv) exit; print; next }
      if (l > 0) {
        h = tolower($0)
        sub(/^#+[ \t]+/, "", h)
        sub(/^[0-9]+[.)]?[ \t]+/, "", h)
        if (h ~ ("^(" tolower(title) ")")) { inside = 1; lv = l; found = 1 }
      }
    }
    END { exit found ? 0 : 1 }'
}

# conditional_keyword_section <keyword> <entry>...: print the section heading
# ERE of the "<keyword>|<heading ERE>" entry for <keyword>; returns 1 when the
# keyword is not conditional.
conditional_keyword_section() {
  local kw="$1" entry
  shift
  for entry in "$@"; do
    if [ "${entry%%|*}" = "$kw" ]; then
      printf '%s\n' "${entry#*|}"
      return 0
    fi
  done
  return 1
}

# Helper: assert that a report contains all keywords from a given array.
# Args: $1 = report content variable name, $2..N = keywords
assert_dimension_keywords_present() {
  local content="$1"; shift
  local missing=()
  for kw in "$@"; do
    if ! echo "$content" | grep -qi "$kw"; then
      missing+=("$kw")
    fi
  done
  if [ ${#missing[@]} -gt 0 ]; then
    echo "Missing dimension keywords: ${missing[*]}" >&2
    return 1
  fi
}
