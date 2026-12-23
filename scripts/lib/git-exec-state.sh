# shellcheck shell=bash
# shellcheck disable=SC2015  # A && B || C reports either failure
# The digest's section 7c and its baseline mode (design C2: docs/working/research-2026-12-07-git-exec-state-c2.md):
# cc-exit-scan.sh's git_exec_snapshot of the main checkout in tag mode (the image's copy, which install.sh stages into
# claude-home/) and this container's global config, standard worktrees dropped by the scan's tags, values and
# path parts with an @ hashed (GES_PERL: a URL can hold a token), against a baseline in the common git dir that only
# ges_baseline writes. The reads run nothing (H1); a failed read, or a death in the scan, is "NOT checked — WHY" (H2).
# Residuals: the research doc's. Caller: dev-cycle.sh after git_harden and resolve_main; uses check_answer (and its
# ANSWER_HEADING), answer_word and rawfile (dev-cycle-read.sh).
GES_HDR='# git-exec-state baseline v1'; GES_HASHLINE='Git exec state hash:'; GES_WHY=""; GES_NC='**Git exec state was NOT checked** —'
GES_SLUG='git-exec-state-'  # a 7c entry's heading is "Q-NNN · " then this and the hash's first 16 digits (ges_baseline)
# By physical path: run through a link to scripts/, a logical ../.. names a dir a session can write.
GES_SCAN="$(cd -P -- "$(dirname -- "${BASH_SOURCE[0]}")/../.." 2>/dev/null && pwd -P)" && GES_SCAN="$GES_SCAN/devcontainer-config/cc-exit-scan.sh" || GES_SCAN=""
ges_load() {  # source the scan and the helper it sources (cc-gitdir.sh)
  local f; [[ -n "$GES_SCAN" ]] || { GES_WHY="the directory above scripts/ could not be found"; return 1; }
  for f in "$GES_SCAN" "${GES_SCAN%/*}/cc-gitdir.sh"; do
    [[ -f "$f" && ! -L "$f" ]] && bash -n -- "$f" 2>/dev/null || { GES_WHY="devcontainer-config/${f##*/} is missing beside scripts/, not a regular file, or does not parse"; return 1; }
  done
  # shellcheck source=../../devcontainer-config/cc-exit-scan.sh
  source "$GES_SCAN" && declare -F git_exec_snapshot scan_diff scan_vis >/dev/null || { GES_WHY="devcontainer-config/cc-exit-scan.sh did not load"; return 1; }
}
# Data-only keys (IDE branch metadata git never runs): a digest line only, outside the hash and the entry order.
GES_DATA='branch\..*\.(vscode-merge-base|github-pr-base-branch|github-pr-owner-number)'
GES_ALLOW="^C	[^	]*	$GES_DATA "
# GES_PERL DATA: tag-mode records in (the scan's header), kept and hashed ones out, untagged. A worktree context P (its private
# git dir, plain bytes) is in git's layout when, under P, it reached only P/commondir holding "../..", P/hooks missing and other
# missing hooks dirs, and at most one .git file (W/.git) names it: then its records under P or W go (a loop worktree's own files).
# The scan's scan_std_worktrees has its own layout test (the exit warning's), stricter but for path bytes; the two are not shared.
# Each config file's entries, in their order, data-only keys left out, become an entry-order record. Values, URL-like key parts,
# W paths, link targets, any /-segment with an @ and missing remote paths become #hash.
# shellcheck disable=SC2016  # perl code
GES_PERL='use strict; use warnings; use Digest::SHA qw(sha256_hex);
my ($data) = @ARGV; sub h16 { substr(sha256_hex($_[0]), 0, 16) } sub hn { "#" . h16($_[0]) }
sub nm { $_[0] =~ m{\A[A-Za-z0-9._/-]+\z} ? $_[0] : hn($_[0]) } sub at { $_[0][0] eq "C" ? $_[0][1] : $_[0][2] }
my (%by, %drop, %seq, %out); my $std = h16("../..\n");
while (<STDIN>) { chomp; my @f = split /\t/, $_, -1;
  die "an unknown record\n" unless ($f[0] eq "F" && @f == 5) || ($f[0] eq "C" && @f == 5 && $f[3] =~ /\A[0-9]+\z/) || ($f[0] eq "W" && @f == 4);
  push @{$by{$f[-1]}}, \@f; }
for my $p (grep { $_ ne "-" && m{\A/[A-Za-z0-9._/-]+\z} } keys %by) { my ($c, $h, $odd, @d) = (0, 0, 0);
  for my $f (@{$by{$p}}) { my $x = at($f);
    if ($f->[0] eq "F" && $f->[1] eq "dotgit") { push @d, $x; next } next unless $x eq $p || index($x, "$p/") == 0;
    if ($f->[0] eq "F" && $f->[1] eq "commondir-file" && $x eq "$p/commondir" && $f->[3] =~ /\Afile [0-7]+ \Q$std\E\z/) { $c = 1 }
    elsif ($f->[0] eq "F" && $f->[1] eq "hooksdir" && $f->[3] eq "missing") { $h = 1 if $x eq "$p/hooks" } else { $odd = 1 } }
  next if $odd || !$c || !$h || @d > 1; my $w = "";
  if (@d) { next unless $d[0] =~ m{\A(/[A-Za-z0-9._/-]+)/\.git\z}; $w = $1 } $drop{$p} = $w; }
for my $t (keys %by) { for my $f (@{$by{$t}}) { my $x = at($f); pop @$f;
    next if exists $drop{$t} && ($x eq $t || index($x, "$t/") == 0 || ($drop{$t} ne "" && ($x eq "$drop{$t}/.git" || index($x, "$drop{$t}/") == 0)));
    if ($f->[0] eq "C") { my $n = pop @$f; $seq{"$t\t$x"}{$n} = $f->[2] unless $f->[2] =~ /\A(?:$data) /;
      my ($k, $v) = split / /, $f->[2], 2; $v //= "";
      if (my ($s, $u, $v2) = $k =~ /\A([a-z0-9-]+)\.(.+)\.([a-z0-9-]+)\z/s) { $k = "$s." . nm($u) . ".$v2" } elsif ($k !~ /\A[a-z0-9-]+\.[a-z0-9-]+\z/) { $k = hn($k) }
      $f->[2] = "$k " . hn($v); }
    elsif ($f->[0] eq "W") { $f->[2] = hn($f->[2]) }
    else { $f->[3] =~ s/\Alink -> (.*) (file [0-9a-f]{16}|dir|other|dangling)\z/"link -> " . hn($1) . " $2"/se;
      $f->[3] =~ s/(file(?: [0-7]+)?) [0-9a-f]{16}\z/$1/ if $f->[1] eq "config" || $f->[1] eq "include";  # entry-order stands in
      $f->[2] = hn($f->[2]) if $f->[1] eq "remote" && $f->[3] eq "missing"; }  # a URL an insteadOf base made local: any part may be a token
    $out{join("\t", @$f)} = 1; } }
for (keys %seq) { my ($t, $cf) = split /\t/, $_, 2; my $q = $seq{$_}; $out{"F\tentry-order\t$cf\t" . hn(join("\n", map { $q->{$_} } sort { $a <=> $b } keys %$q))} = 1 }
for (keys %out) { (my $o = $_) =~ s{[^/\t]*\@[^/\t]*}{hn($&)}ge; print "$o\n" }'  # an @ anywhere: a path part a URL made
# ges_snapshot OUT: the kept records, sorted, into OUT; 1 with GES_WHY on a read failure.
ges_snapshot() { local c ws; GES_WHY=""
  c="$(ges_base)" && c="${c%/*}" && [[ -d "$c" ]] || { GES_WHY="the common git dir could not be found"; return 1; }
  [[ "${c##*/}" == .git ]] && ws="${c%/.git}" || { GES_WHY="the common git dir is not a checkout's .git (a bare repository), so there is no checkout to scan"; return 1; }
  # This container's own global config and attributes, which a loop can write (hardened git reads none of them).
  git_exec_snapshot "$ws" "$ws" tags config "$HOME/.gitconfig" config "${XDG_CONFIG_HOME:-$HOME/.config}/git/config" \
    attributes "${XDG_CONFIG_HOME:-$HOME/.config}/git/attributes" > "$1.raw" 2> "$1.why" \
    || { GES_WHY="$(tail -n1 -- "$1.why" | scan_vis | sed -E 's#[^/]*@[^/]*#(hidden)#g')"; GES_WHY="${GES_WHY:-a read failed}"; return 1; }
  perl -e "$GES_PERL" "$GES_DATA" < "$1.raw" > "$1.kept" && LC_ALL=C sort -u -- "$1.kept" > "$1" \
    || { GES_WHY="the records could not be filtered"; return 1; }
}
ges_hash() { awk -v re="$GES_ALLOW" '$0 !~ re' "$1" | sha256sum | cut -c1-64; }; ges_base() { local c; c="$(git rev-parse --path-format=absolute --git-common-dir 2>/dev/null)" && printf '%s/cw-git-exec-state' "$c"; }
# ges_split CUR BASE DIR: DIR/cm and cd, the current records off and on the allowlist; bm and bd, the baseline's (header dropped), where a removed branch.* entry is data too.
ges_split() {
  : > "$3/cm" && : > "$3/cd" && : > "$3/bm" && : > "$3/bd" || return 1
  awk -F'\t' -v re="$GES_ALLOW" -v d="$3" '
    FILENAME == ARGV[1] { c[$0] = 1; print > (d "/" ($0 ~ re ? "cd" : "cm")); next }
    FNR == 1 { next }
    { print > (d "/" (($0 ~ re || ($1 == "C" && $3 ~ /^branch\./ && !($0 in c))) ? "bd" : "bm")) }' "$1" "$2"
}
ges_list() { awk -v max=50 'NR <= max { print } END { if (NR > max) print "… " NR - max " more" }'; }  # a cut list says so
GES_DEFAULTS='^ +\+ core\.(repositoryformatversion|filemode|bare|logallrefupdates|ignorecase|precomposeunicode|symlinks) '
# ges_tail HASH ENTRY: the section's closing lines: the hash line and, when the state needs an entry (ENTRY non-empty: a change
# or a first run), the heading to file it under, which ges_baseline requires.
ges_tail() { echo; echo "$GES_HASHLINE $1"; [[ -z "$2" ]] || echo "Entry heading: Q-NNN · $GES_SLUG${1:0:16}"; }
# ges_section RECORDED DIR: the section; RECORDED 1 (a record holds a hash line) makes a missing baseline a change.
ges_section() {
  local D="$2" s="$2/now" b h out e=""
  if ! { ges_load && ges_snapshot "$s"; }; then echo "$GES_NC $GES_WHY"; return 0; fi
  h="$(ges_hash "$s")" && b="$(ges_base)" || { echo "$GES_NC the snapshot could not be hashed, or the common git dir found"; return 0; }
  if [[ ! -e "$b" && ! -L "$b" && "$1" == 1 ]]; then
    echo "changed: the baseline (cw-git-exec-state in the common git dir) is missing, but a cycle record holds a hash line, so this is not a first run."
  elif [[ ! -e "$b" && ! -L "$b" ]]; then
    echo "$GES_HDR" > "$D/empty" && ges_split "$s" "$D/empty" "$D" && out="$(scan_diff "" "$(cat -- "$D/cm")")" || { echo "$GES_NC the records could not be listed"; return 0; }
    echo "no baseline: the first run in this repository. What git reads to decide what to run, outside the core keys git init writes and the data-only keys (values hashed):"
    grep -vE -- "$GES_DEFAULTS" <<<"$out" | scan_vis | ges_list
  fi
  [[ -e "$b" || -L "$b" ]] || { ges_tail "$h" 1; return 0; }
  [[ -f "$b" && ! -L "$b" && -r "$b" ]] && [[ "$(head -n1 -- "$b")" == "$GES_HDR" ]] \
    || { echo "$GES_NC the baseline (cw-git-exec-state in the common git dir) is not a readable file in this script's format"; return 0; }
  # Fail closed: a comparison that did not complete never reads as "unchanged".
  ges_split "$s" "$b" "$D" || { echo "$GES_NC the records could not be compared with the baseline"; return 0; }
  if cmp -s -- "$D/bm" "$D/cm"; then echo "unchanged: every record outside the data-only keys matches the baseline."
  else
    out="$(scan_diff "$(cat -- "$D/bm")" "$(cat -- "$D/cm")")" || { echo "$GES_NC the records could not be compared with the baseline"; return 0; }
    e=1; echo "changed: what git reads to decide what to run differs from the baseline (+ new, - removed, ~ changed; values hashed):"
    if [[ -n "$out" ]]; then scan_vis <<<"$out" | ges_list; else echo "- the records differ but the difference could not be shown; treat it as a change"; fi
    [[ "$out" != *" entry-order "* ]] || echo "(entry-order: a config file's entries changed order or count, which can change the value git uses.)"
  fi
  cmp -s -- "$D/bd" "$D/cd" || { echo "Data-only keys changed (no entry):"; scan_diff "$(cat -- "$D/bd")" "$(cat -- "$D/cd")" | scan_vis | ges_list; }
  ges_tail "$h" "$e"
}
# 0 when a plain cycle record (rawfile: the reader lib) holds a hash line.
ges_recorded() { local f; for f in docs/working/cycles/cycle-*.md; do rawfile "$f" && grep -qE "$GES_HASHLINE [0-9a-f]{64}([^0-9a-f]|\$)" -- "$f" && return 0; done; return 1; }
# The accept rule (brief 2026-12-15-git-exec-state-answer-filter; the research doc's section 9) is a filter on the cycle's
# answer reader, with no reading of its own: for every entry text and history, if ges_baseline writes the baseline, then
# check_answer on the same commit printed "keep ID" for that entry (git-exec-state.bats runs both over one corpus). It is
# the pattern of build-loop.sh's approval() without its answers-file acceptance: check_answer's printed line is compared
# whole here, so "keep ID from PATH:LINE" (an open entry an answers file answers, which approval() takes) refuses until the
# cycle closes the entry; a bare "keep ID" is an entry marked ANSWERED (check_answer's contract says so). The entry's
# heading (ANSWER_HEADING) pins the answer to one state, as a merge entry's pins a tip: "ID · git-exec-state-" and the
# hash's first 16 digits. This lib reads no line of the questions files or the answers files, so an answer is what
# check_answer reads (the option rule is its own: OPTION_AWK's comment in the reader lib): text after an option it takes
# is not read, and "seen" or prose is unrecognized, which declines a closed entry (an open one refuses). The messages below state what was read, never what the
# cycle does next: that is the skill's 7c lines.
ges_refuse() { echo "refuse baseline: $1"; }
ges_decline() { echo "declined: $1, so the state is not accepted"; }
# ges_baseline ID DIR: one line, exit 0. "baseline written: HASH"; "declined: ID's answer ... reads WORD to --check-answer
# ..." (a 7c entry answered, and not keep: WORD is check_answer's drop, done or unrecognized, which the skill routes on); "changed
# again: ..." (the heading pins another state); "refuse baseline: ..." (an entry still open, an answers file's reading of
# one included; a skip, in check_answer's words; a line in no known shape; a heading that is not 7c's; a fault).
ges_baseline() {
  local out w h b t
  # In this shell, to a file: ANSWER_HEADING would not leave a $(...).
  check_answer "$1" > "$2/answer"; out="$(< "$2/answer")"
  case "$out" in
    "keep $1"|"drop $1"|"done $1"|"unrecognized $1")
      # The heading first, so another entry's answer is never read as a reading of this state.
      [[ "$ANSWER_HEADING" =~ ^"$1 · $GES_SLUG"([0123456789abcdef]{16})$ ]] \
        || { ges_refuse "$1 is not a git exec state entry: its heading must read \"$1 · $GES_SLUG\" and 16 hex digits, as section 7c prints it"; return; }
      w="${BASH_REMATCH[1]}"
      [[ "$out" == "keep $1" ]] \
        || { ges_decline "$1's answer on the default branch reads ${out% "$1"} to --check-answer, not keep ([1] accepts; seen or prose picks no option)"; return; } ;;
    "open $1") ges_refuse "$1 is not marked ANSWERED in the questions files on the default branch"; return ;;
    "skip $1: "*) out="${out#"skip $1: "}"; ges_refuse "${out//$'\n'/ }"; return ;;
    *)  # answer_word (the reader lib) is the one classifier of an answers file's " from PATH:LINE" suffix
      out="${out//$'\n'/ }"; w="$(answer_word "$out" "$1")"; b="$1 is not marked ANSWERED in the questions files on the default branch"
      case "$w" in
        "$out") ges_refuse "--check-answer printed a line in no known shape for $1" ;;
        "keep $1"|"drop $1"|"done $1") ges_refuse "$b: an answers file answers it (${out/ "$1" / }), and this mode reads only a closed entry" ;;
        *) ges_refuse "$b, and its answers file line (${out/ "$1" / }) picks no option ([1] accepts)" ;;
      esac; return ;;
  esac
  { ges_load && ges_snapshot "$2/now"; } || { ges_refuse "the state was NOT checked: $GES_WHY"; return; }
  h="$(ges_hash "$2/now")" && [[ "$h" =~ ^[0123456789abcdef]{64}$ ]] || { ges_refuse "the state could not be hashed"; return; }
  [[ "${h:0:16}" == "$w" ]] || { echo "changed again: the state now hashes to $h, not the $w in $1's heading"; return; }
  b="$(ges_base)" && [[ ! -d "$b" ]] && t="$(mktemp -- "$b.XXXXXX")" || { ges_refuse "the baseline path could not be used"; return; }
  { echo "$GES_HDR"; cat -- "$2/now"; } > "$t" && mv -f -- "$t" "$b" || { rm -f -- "$t"; ges_refuse "the baseline could not be written"; return; }
  echo "baseline written: $h"
}
# ges_run FUNCTION ARG: FUNCTION ARG TMPDIR in a subshell (the scan's names stay there), all temp dirs under it; both return 0, so non-zero is a death (set -u): NOT checked.
ges_run() { local d rc=0 w="$GES_NC"; [[ "$1" != ges_baseline ]] || w="refuse baseline: the state was NOT checked:"
  d="$(mktemp -d)" || { echo "$w no temp dir"; return 0; }; ( export TMPDIR="$d"; "$1" "$2" "$d" ) || rc=$?; rm -rf -- "$d"
  [[ "$rc" -eq 0 ]] || echo "$w the check stopped before it finished (exit $rc)"; }
