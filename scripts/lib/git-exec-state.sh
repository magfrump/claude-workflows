# shellcheck shell=bash
# shellcheck disable=SC2015  # A && B || C reports either failure
# The digest's section 7c and its baseline mode (design C2: docs/working/research-2026-12-07-git-exec-state-c2.md):
# cc-exit-scan.sh's git_exec_snapshot of the main checkout in tag mode (the image's copy, which install.sh stages into
# claude-home/) and this container's global config, standard worktrees dropped by the scan's tags, values and
# path parts with an @ hashed (GES_PERL: a URL can hold a token), against a baseline in the common git dir that only
# ges_baseline writes. The reads run nothing (H1); a failed read, or a death in the scan, is "NOT checked — WHY" (H2).
# Residuals: the research doc's. Caller: dev-cycle.sh after git_harden; uses check_answer, answers_index (ANS_BAD,
# ANS_WHY), isanswers, nul_list, main_file (FILE_OUT, FILE_WHY), main_entry, FENCE_AWK, rawfile and MAIN_SHA (dev-cycle-read.sh).
GES_HDR='# git-exec-state baseline v1'; GES_HASHLINE='Git exec state hash:'; GES_WHY=""; GES_NC='**Git exec state was NOT checked** —'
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
# ges_section RECORDED DIR: the section; RECORDED 1 (a record holds a hash line) makes a missing baseline a change.
ges_section() {
  local D="$2" s="$2/now" b h out
  if ! { ges_load && ges_snapshot "$s"; }; then echo "$GES_NC $GES_WHY"; return 0; fi
  h="$(ges_hash "$s")" && b="$(ges_base)" || { echo "$GES_NC the snapshot could not be hashed, or the common git dir found"; return 0; }
  if [[ ! -e "$b" && ! -L "$b" && "$1" == 1 ]]; then
    echo "changed: the baseline (cw-git-exec-state in the common git dir) is missing, but a cycle record holds a hash line, so this is not a first run."
  elif [[ ! -e "$b" && ! -L "$b" ]]; then
    echo "$GES_HDR" > "$D/empty" && ges_split "$s" "$D/empty" "$D" && out="$(scan_diff "" "$(cat -- "$D/cm")")" || { echo "$GES_NC the records could not be listed"; return 0; }
    echo "no baseline: the first run in this repository. What git reads to decide what to run, outside the core keys git init writes and the data-only keys (values hashed):"
    grep -vE -- "$GES_DEFAULTS" <<<"$out" | scan_vis | ges_list
  fi
  [[ -e "$b" || -L "$b" ]] || { echo; echo "$GES_HASHLINE $h"; return 0; }
  [[ -f "$b" && ! -L "$b" && -r "$b" ]] && [[ "$(head -n1 -- "$b")" == "$GES_HDR" ]] \
    || { echo "$GES_NC the baseline (cw-git-exec-state in the common git dir) is not a readable file in this script's format"; return 0; }
  # Fail closed: a comparison that did not complete never reads as "unchanged".
  ges_split "$s" "$b" "$D" || { echo "$GES_NC the records could not be compared with the baseline"; return 0; }
  if cmp -s -- "$D/bm" "$D/cm"; then echo "unchanged: every record outside the data-only keys matches the baseline."
  else
    out="$(scan_diff "$(cat -- "$D/bm")" "$(cat -- "$D/cm")")" || { echo "$GES_NC the records could not be compared with the baseline"; return 0; }
    echo "changed: what git reads to decide what to run differs from the baseline (+ new, - removed, ~ changed; values hashed):"
    if [[ -n "$out" ]]; then scan_vis <<<"$out" | ges_list; else echo "- the records differ but the difference could not be shown; treat it as a change"; fi
    [[ "$out" != *" entry-order "* ]] || echo "(entry-order: a config file's entries changed order or count, which can change the value git uses.)"
  fi
  cmp -s -- "$D/bd" "$D/cd" || { echo "Data-only keys changed (no entry):"; scan_diff "$(cat -- "$D/bd")" "$(cat -- "$D/cd")" | scan_vis | ges_list; }
  echo; echo "$GES_HASHLINE $h"
}
# 0 when a plain cycle record (rawfile: the reader lib) holds a hash line.
ges_recorded() { local f; for f in docs/working/cycles/cycle-*.md; do rawfile "$f" && grep -qE "$GES_HASHLINE [0-9a-f]{64}([^0-9a-f]|\$)" -- "$f" && return 0; done; return 1; }
# The accept rule (brief 2026-12-09-git-exec-state-accept-rule, research doc section 8): a line reads ok (reads_ok) when,
# after blanks, an optional "- " and an optional "ID:" (any case), and without a trailing "(from docs/human-author/answers-
# ...:N)" (how the cycle closes an entry an answers file answered; that file line is read too), all that is left is seen,
# [1] or keep (any case); anything else, "seen, but revert it" or a bare "No." included, does not. ges_names: the line
# names ID, in any case, each run of hyphens and non-ASCII bytes (a Unicode hyphen, a soft hyphen) read as one "-", and
# with the hyphen optional or blanks around it ("Q001", "Q 001"), so it declines more.
# shellcheck disable=SC2016  # awk code
GES_OK_AWK='
function reads_ok(l) { sub(/^[ \t]*(- )?/, "", l); if (toupper(substr(l, 1, length(id) + 1)) == id ":") l = substr(l, length(id) + 2)
  sub(/[ \t]*\(from docs\/human-author\/answers-[^)]*:[0123456789]+\)[ \t]*$/, "", l)
  gsub(/^[ \t]+|[ \t]+$/, "", l); l = tolower(l); return l == "seen" || l == "[1]" || l == "keep" }
function ges_ids(l) { l = toupper(l); gsub(/(-|[\200-\377])+/, "-", l); return l }
function ges_names(l,   s, t) { s = ges_ids(l); while (match(s, /Q[- \t]*[0123456789]+/)) { t = substr(s, RSTART, RLENGTH); gsub(/[- \t]/, "", t)
    if ("Q-" substr(t, 2) == id) return 1; s = substr(s, RSTART + RLENGTH) } return 0 }
'
# Entry ID's body (after FENCE_AWK; the heading rule and entry end copied from ANSWER_AWK, its "quoted" refusal too):
# "L<TAB>NR<TAB>LINE" per line, the heading and fenced ones too, and "H<TAB>HASH" per unfenced hash line, after an "E" line.
# The header (ANSWER_AWK's: the first unfenced line starting "**Needs:**") gives "S<TAB>STATUS", its last " · "-separated
# "**Status:** " field trimmed, as ANSWER_AWK reads it, and its L record leaves that one field out, so marking the entry
# answered adds no line and any other edit to the header does. Else "odd ...", "unbalanced N" (the whole file is refused,
# entry or not), "quoted" (ANSWER_AWK's "quoted" rule, a question heading inside a fence, and also ID's bare heading
# there, which that rule's "### Q-NNN " does not match) or "dup" (two entries); nothing when FILE holds no entry ID.
# shellcheck disable=SC2016  # awk code
GES_ENTRY_AWK='
{ sub(/\r$/, "") }
infence && (/^### Q-[0123456789]+ / || ((h = substr($0, 5)) == id && substr($0, 1, 4) == "### ")) { quoted = 1 }
{ f = fence($0) }
!f && substr($0, 1, 4) == "### " { h = substr($0, 5); inside = (h == id || index(h, id " ") == 1 || index(h, id "\t") == 1); heads += inside; if (inside) o[++n] = "L\t" NR "\t" $0; next }
!f && /^(#|##) / { inside = 0; next }
!inside { next }
!f && !hdr && /^\*\*Needs:\*\*/ { hdr = 1; m = split($0, fld, " · "); last = 0; st = ""; k = ""
  for (i = 1; i <= m; i++) { g = fld[i]; sub(/^[ \t]+/, "", g); if (substr(g, 1, 12) == "**Status:** ") { last = i; st = substr(g, 13) } }
  for (i = 1; i <= m; i++) if (i != last) k = k (k == "" ? "" : " · ") fld[i]
  sub(/[ \t]+$/, "", st); o[++n] = "S\t" st; o[++n] = "L\t" NR "\t" k; next }
{ o[++n] = "L\t" NR "\t" $0 }
!f && match($0, /Git exec state hash: [0-9a-f]+/) { v = substr($0, RSTART + 21, RLENGTH - 21); if (length(v) == 64) o[++n] = "H\t" v }
END { if (odd) print "odd " odd " " oddwhy; else if (infence) print "unbalanced " fline; else if (quoted) print "quoted"; else if (heads > 1) print "dup"; else if (heads) { print "E"; for (i = 1; i <= n; i++) print o[i] } }'
# Over the filed entry's L records, then the current one's: "ok" when a non-blank line was added (beyond the filed
# copies of it) and every such line reads ok; the first that does not, as its line number; nothing when none was
# added. The header's L record has no Status field (GES_ENTRY_AWK), so marking the entry answered adds no line.
# shellcheck disable=SC2016  # awk code
GES_ADDED_AWK='
$1 != "L" { next }
{ t = $0; sub(/^[^\t]*\t[^\t]*\t/, "", t) }
FNR == NR { c[t]++; next }
c[t] > 0 { c[t]--; next }
t ~ /^[ \t]*$/ { next }
!reads_ok(t) { print $2; bad = 1; exit }
{ ok = 1 }
END { if (!bad && ok) print "ok" }'
# One answers file: the first line that names ID (ges_names), or continues one (the next lines up to a blank one or one
# starting with a question ID), and does not read ok, as its line number; fenced lines too. Nothing when there is none.
# shellcheck disable=SC2016  # awk code
GES_FILE_AWK='
{ sub(/\r$/, ""); fence($0); t = $0; sub(/^[ \t]*(- )?/, "", t) }
pend && (t ~ /^[ \t]*$/ || ges_ids(t) ~ /^Q-[0123456789]+/) { pend = 0 }
ges_names($0) { pend = 1 }
pend && !bad && !reads_ok($0) { bad = NR }
END { if (odd) print "odd " odd " " oddwhy; else if (infence) print "unbalanced " fline; else if (bad) print bad }'
# ges_entry COMMIT FILE: entry GES_ID's records (GES_ENTRY_AWK) in FILE at COMMIT, into GES_OUT (none for an absent file);
# 1 with GES_WHY when it cannot be read.
ges_entry() { local m; GES_OUT=""
  m="$(git ls-tree --full-tree "$1" -- "$2")" || { GES_WHY="$2 could not be listed at ${1:0:12}"; return 1; }
  [[ -n "$m" ]] || return 0
  [[ "$m" == 100644\ blob\ * || "$m" == 100755\ blob\ * ]] || { GES_WHY="$2 is not a regular file at ${1:0:12}"; return 1; }
  GES_OUT="$(git cat-file blob "$1:$2" | env LC_ALL=C awk -v id="$GES_ID" "$FENCE_AWK$GES_ENTRY_AWK")" || { GES_WHY="$2 could not be read at ${1:0:12}"; return 1; }
  [[ "$GES_OUT" != odd\ * && "$GES_OUT" != unbalanced\ * && "$GES_OUT" != dup && "$GES_OUT" != quoted ]] || { GES_WHY="$2 at ${1:0:12} is not read (${GES_OUT%% *})"; return 1; }
}
# ges_at COMMIT: entry GES_ID's records in either questions file at COMMIT into GES_OUT, empty when neither holds it.
ges_at() { local f; for f in docs/working/questions.md docs/working/questions-archive.md; do
  ges_entry "$1" "$f" || return 1; [[ -z "$GES_OUT" ]] || return 0; done; }
# ges_filed: the entry as filed, into GES_OUT: as the newest commit reachable from main that holds it while none of its
# parents does holds it. Candidates: git log -G, the non-merge commits whose diff adds or removes a "### ID" heading line
# (a filing adds one). Merges are not listed: an entry that only a merge's own conflict resolution added is not found,
# so this refuses, or counts from an older filing of the ID. 1 with GES_WHY when no commit files it or a read fails. So an entry re-filed, or moved in two commits, counts from its newest filing.
ges_filed() { local cs=() c p ps f
  mapfile -t cs < <(git log --no-textconv --no-ext-diff --format=%H -G"^### $GES_ID([[:blank:]]|\$)" "$MAIN_SHA" -- docs/working/questions.md docs/working/questions-archive.md && echo ok)
  [[ "${cs[-1]:-}" == ok ]] || { GES_WHY="the default branch's history of the questions files could not be read"; return 1; }
  for c in "${cs[@]:0:${#cs[@]}-1}"; do
    ges_at "$c" || return 1; [[ -n "$GES_OUT" ]] || continue; f="$GES_OUT"
    ps="$(git rev-parse "$c^@")" || { GES_WHY="the parents of ${c:0:12} could not be listed"; return 1; }
    for p in $ps ""; do [[ -n "$p" ]] || { GES_OUT="$f"; return 0; }; ges_at "$p" || return 1; [[ -z "$GES_OUT" ]] || break; done
  done
  GES_WHY="no commit on the default branch files $GES_ID"; return 1
}
# ges_files ID: the first answers-file line on main GES_FILE_AWK flags, as "PATH:LINE", or "none" (exit 0); any other
# exit is a fault (2 printing why; a death in the subshell too). Every answers file, no Opened: window: a line can only decline.
ges_files() {
  local ents=() e p; answers_index || { echo "$ANS_WHY"; return 2; }
  [[ ${#ANS_BAD[@]} -eq 0 ]] || { echo "an answers file cannot be read, and it may object: ${ANS_BAD[0]#*$'\t'}"; return 2; }
  nul_list ents git ls-tree -z --full-tree "$MAIN_SHA" -- docs/human-author/ || { echo "docs/human-author/ could not be listed on the default branch"; return 2; }
  for e in "${ents[@]}"; do
    p="${e#*$'\t'}"; isanswers "$p" "${e%% *}" || continue
    main_file "$p" "$(printf 'BEGIN { id = "%s" }' "$1")$GES_OK_AWK$GES_FILE_AWK" || { echo "$FILE_WHY"; return 2; }
    [[ -z "$FILE_OUT" ]] || { printf '%s:%s\n' "$p" "$FILE_OUT"; return 0; }
  done
  echo none
}
# ges_baseline ID DIR: write the baseline only when entry ID is ANSWERED on main's commit (check_answer refuses a malformed
# or duplicated entry, or an unreadable answers file in its window), a line was added to the entry since the commit that
# filed it and every added line reads seen, [1] or keep (GES_ADDED_AWK), so does every answers-file line naming ID
# (GES_FILE_AWK), and its hash lines (identical copies count once) carry the current hash. check_answer's conflict rows 17
# to 19 (two sources reading different options) go on to that reading; 18 and 19 arise only for an ANSWERED entry. One line, exit 0: written, changed again, declined (revert or explain), or
# refuse (a fault, or an entry not ready).
ges_refuse() { echo "refuse baseline: $1"; }
ges_decline() { echo "declined: $1, so the state is not accepted; revert or explain the change"; }
ges_baseline() {
  local a="" af="" f out l h b t rc hs; GES_ID="$1"
  out="$(check_answer "$1")"
  case "$out" in
    "keep $1"|"done $1"|"drop $1"|"unrecognized $1") ;;
    "open $1"|*" $1 from "*) ges_refuse "$1 is not marked ANSWERED in the questions files on the default branch"; return ;;
    "skip $1: its entry in docs/working/questions"*" reads "*" but docs/human-author/answers-"*) ;;
    "skip $1: docs/human-author/answers-"*" reads "*" but docs/human-author/answers-"*" reads "*) ;;
    *) out="${out#"skip $1: "}"; ges_refuse "${out//$'\n'/ }"; return ;;
  esac
  for f in docs/working/questions.md docs/working/questions-archive.md; do
    [[ "$(main_entry "$f")" == blob ]] || continue
    ges_entry "$MAIN_SHA" "$f" || { ges_refuse "$GES_WHY"; return; }
    [[ -n "$GES_OUT" ]] || continue
    [[ -z "$a" ]] || { ges_refuse "$1 has an entry in both questions files"; return; }
    a="$GES_OUT"; af="$f"
  done
  # check_answer's row 17 skips before its open test, so the Status is read here too, from the header (GES_ENTRY_AWK's S).
  grep -qx $'S\tANSWERED' <<<"$a" \
    || { ges_refuse "$1 is not marked ANSWERED in the questions files on the default branch"; return; }
  ges_filed || { ges_refuse "the entry as filed could not be read: $GES_WHY"; return; }
  printf '%s\n' "$GES_OUT" > "$2/filed" && printf '%s\n' "$a" > "$2/cur" \
    && l="$(env LC_ALL=C awk -F'\t' -v id="$1" "$GES_OK_AWK$GES_ADDED_AWK" "$2/filed" "$2/cur")" \
    || { ges_refuse "$1's entry could not be compared with the entry as filed"; return; }
  [[ "$l" == ok ]] || { [[ -n "$l" ]] && ges_decline "$1's answer at $af:$l, a line added after filing that is not seen, [1] or keep" \
    || ges_decline "no line added to $1's entry after it was filed reads seen, [1] or keep"; return; }
  l="$(ges_files "$1")" && rc=0 || rc=$?
  [[ "$rc" -eq 0 && -n "$l" ]] || { ges_refuse "the owner's answers files could not be read: ${l//$'\n'/ } (exit $rc)"; return; }
  [[ "$l" == none ]] || { ges_decline "$1 is named in the owner's answers files at $l, not as seen, [1] or keep"; return; }
  hs="$(sed -n 's/^H\t//p' <<<"$a" | sort -u)"
  [[ -n "$hs" ]] || { ges_refuse "$1 carries no \"$GES_HASHLINE\" line"; return; }
  [[ "$hs" != *$'\n'* ]] || { ges_refuse "$1 carries more than one hash"; return; }
  { ges_load && ges_snapshot "$2/now"; } || { ges_refuse "the state was NOT checked: $GES_WHY"; return; }
  h="$(ges_hash "$2/now")" || { ges_refuse "the state could not be hashed"; return; }
  [[ "$h" == "$hs" ]] || { echo "changed again: the state now hashes to $h, not $1's $hs; file a new entry"; return; }
  b="$(ges_base)" && [[ ! -d "$b" ]] && t="$(mktemp -- "$b.XXXXXX")" || { ges_refuse "the baseline path could not be used"; return; }
  { echo "$GES_HDR"; cat -- "$2/now"; } > "$t" && mv -f -- "$t" "$b" || { rm -f -- "$t"; ges_refuse "the baseline could not be written"; return; }
  echo "baseline written: $h"
}
# ges_run FUNCTION ARG: FUNCTION ARG TMPDIR in a subshell (the scan's names stay there), all temp dirs under it; both return 0, so non-zero is a death (set -u): NOT checked.
ges_run() { local d rc=0 w="$GES_NC"; [[ "$1" != ges_baseline ]] || w="refuse baseline: the state was NOT checked:"
  d="$(mktemp -d)" || { echo "$w no temp dir"; return 0; }; ( export TMPDIR="$d"; "$1" "$2" "$d" ) || rc=$?; rm -rf -- "$d"
  [[ "$rc" -eq 0 ]] || echo "$w the check stopped before it finished (exit $rc)"; }
