#!/usr/bin/env bash
# The rubric check build-loop.sh --check and --merge run (brief
# docs/working/briefs/2026-11-14-merge-rubric-gate.md; design in
# docs/working/research-2026-11-14-merge-rubric-gate.md). Advisory: its
# "rubric BRIEF: ..." lines never change a verdict or an exit code. Sourced by
# build-loop.sh from its own directory; rubric_lines uses that script's
# gate_git, fp_blob, showpath, MAIN_SHA and GATE_TMP and the reader lib's
# check_answer. dev-cycle.sh also sources it: lib/landings.sh gives gate_git,
# fp_blob, showpath and GATE_TMP over the digest's own git, and the reader
# lib MAIN_SHA and check_answer.

# rubric_parse FILE: one record per line, fields joined by a tab, none empty
# ("-" for no Q-IDs, "(empty)" for an empty Status cell), for the rows of
# FILE's red and amber tables (skills/code-review/references/rubric.md):
#   row TIER ID CLASS STATUS QIDS
#       TIER red or amber; ID the row's first cell; CLASS fixed, closed
#       (a reference that closes it), qref (closed only when one of QIDS is
#       answered on the default branch) or open; STATUS the Status cell as
#       written (markup kept; over 200 bytes, cut to 200 on a character
#       boundary and "..." added); QIDS the Q-NNN IDs in the Status and Author
#       note cells.
#   bad LINE WHY
#       a table or row this parser cannot read by column: no Status column,
#       a cell count that differs from its header's, a Tier cell it cannot
#       read, a carried row naming no row of FILE, or a code fence left open.
#   none
#       FILE has no red or amber table at all.
#   runs STATE ...
#       FILE's "Fact-check runs:" line (brief 2026-11-26-code-review-every-pass):
#       how many fact-check runs each review pass made, as the loop wrote it.
#       skills/code-review/references/rubric.md states the line's grammar,
#       this comment how it is read, and test/scripts/build-loop-check.bats
#       pins the reading. An attempt at the line is any line outside a code
#       fence that starts, after any blanks, ">", "#", "-", "*", "_",
#       backticks or bytes outside ASCII (a no-break or zero-width space
#       pasted in front), with "fact-check runs" and a colon, in any letter
#       case; "*", "_" or backticks, and after them blanks, may stand before
#       the colon. Nothing else is an attempt: a line led by a list mark such
#       as "1." or "+", one with markup after a blank before the colon, one
#       inside a table or a sentence. Such a line is not read, so a rubric
#       whose only try at the line is one of these reads missing.
#       One attempt in the grammar: "runs ok NUMBERS", the numbers as
#       written ("1, 1, 3"; blanks at the line's end are not part of them).
#       One attempt not in it: "runs malformed N", its line number and never
#       its text. Two or more, well formed or not: "runs repeated LINES K",
#       LINES the first five line numbers (", ..." after them when there are
#       more) and K how many there are. No attempt: no runs record.
#       rubric_lines owns every word printed for these.
# A table belongs to a tier when the nearest heading above it names 🔴 or
# "Must Fix" (red), 🟡 or "Must Address" (amber), or when it has its own Tier
# column (red, amber, yellow, a mark or the Must words; green, 🟢 and
# Consider rows are left out). Any other heading at the same or a higher level
# ends the tier, a lower one keeps it; lines inside a ``` or ~~~ fence are not
# read at all (a fence closes only on a line of its own character, at least
# as long, with nothing but blanks after it). A row ID seen twice in one tier keeps its
# last row (multi-pass rubrics append passes). A Tier-column table with no
# Status column but a Now column is rubric.md's "Carried forward" table: its
# rows print as carried:ID with Now read as their Status and Reason as their
# Author note, and a row whose Now is a row ID of FILE in the same tier is
# left to that row (a red carried to an amber row is read on its own, as a
# red, so the amber's closure never stands in for it).
# The words are rubric.md's "Status words" table; this comment owns how the
# parser reads them, and test/scripts/build-loop-check.bats pins each word.
# A Status cell is read by its first word and by whole words, never
# substrings ("Unresolved" is not "resolved"). "Fixed", or "Resolved" in
# older rubrics, is a fix unless the Status cell anywhere says
# unresolved, partly, partially, partial, half, except, remains, "not yet",
# "not fixed", "not resolved", "still open", pending, reopened, "in part",
# mostly, "for the most part", WIP, "work in progress", TBD, "next PR" or
# "follow-up PR" (or PRs, pull request, release, branch, pass, iteration,
# round), "for ... only" within a clause, or "only for" (or its first
# clause alone says not, open or still:
# "Fixed; follow-up still needed" is a fix), or when the cell begins
# "Fixed" or "Resolved", then a colon, dash or "?", then "no" or "nope"
# with no word after it ("Fixed: no early return" is a fix). A
# parenthetical "(bash only)", "on Linux only" and "only in" are not read as
# negations: in docs/reviews/ "(constants only)", "applies on the first review
# only" and "closes only on an answered Q-ID" describe full fixes. The Author note is not read for a fix: the table puts the word
# in the Status cell, and notes use these words for other things ("the
# overshoot half", "not yet on main"): so do 4 of the 6 Fixed rows in
# docs/reviews/ whose note holds one. Any other closure of a red, Split and Carried included,
# is qref: it counts only with a Q-ID the owner has answered. That is the
# orchestrator's correction to the brief's criterion 2 (an agent can write an
# override-log row or a trigger itself, which is how the audit's U2a2 D1 red
# was waived), narrowed by Q-294 [1]: a Split or Carried red reads as open
# until a Q-ID it cites is answered, which over-reports against the table,
# where those two close a red without one.
# An amber, whatever its first word, closes on a qualifying author note
# (rubric.md's definition, which older words such as Stands or Noted also
# carry) in its Status or Author note cell, found by keyword: a Q-ID, an
# override-log row ("override-log", "override row", "row N",
# "Accepted-immutable"), a TODO, "roadmap", or a revisit trigger ("trigger",
# or revisit/reopen then if, when, once or after). Keyword presence is not a
# check that the reference exists or says what it should.
# A row not fixed whose Status names its successor row in this file
# ("superseded by C1", "→ X1") takes that row's class and Q-IDs, followed up
# to 5 hops;
# a red follows only red rows, so it never borrows an amber's closure.
rubric_parse() {
  # shellcheck disable=SC2016  # perl code, not shell
  env -u PERL_UNICODE -u PERL5OPT -u PERLIO LC_ALL=C perl -C0 -e '
    use strict; use warnings;
    binmode STDIN; binmode STDOUT;
    open(my $fh, "<:raw", $ARGV[0]) or exit 3;
    my ($tier, $tlev, $hdr, $six, $nix, $tix, $fence, @order, %rows, %byid, @bad, $tables) = (undef, 0, undef, -1, -1, -1, "");
    my $n = 0;
    my $RED = qr/\xF0\x9F\x94\xB4/; my $AMB = qr/\xF0\x9F\x9F\xA1/; my $GRN = qr/\xF0\x9F\x9F\xA2/;
    my $NEG = qr/\b(unresolved|partly|partially|partial|half|except|remains|not yet|not fixed|not resolved|still open|pending|reopened|in part|mostly|for the most part|wip|work in progress|tbd)\b|\b(next|follow-up) (prs?|pull requests?|releases?|branch|pass|iteration|round)\b|\bfor\b[^;:.,()]*\bonly\b|\bonly for\b|^\W*(fixed|resolved)\s*(:|\?|\xE2\x80\x94|-)\s*(no|nope)\b(?!\s+[a-z])/;
    my $RID = qr/^[A-Z]{1,3}[0-9]+[a-z0-9]*\z/;   # a row ID, as the Now cell of a carried row names one
    my ($carry, $nwix) = (0, -1);
    my $FCA = qr/^[\s>*_`#\x80-\xFF-]*fact-check runs[*_`]*\s*:/i;   # an attempt at the Fact-check runs line
    my $FCG = qr/^Fact-check runs: ((?:0|[1-9][0-9]?)(?:, (?:0|[1-9][0-9]?))*)[ \t]*\z/;   # rubric.md, its grammar
    my (@fcr, $fct);   # the line number of every attempt; the text of the first
    my $SUCC = qr/(?:superseded by|\xE2\x86\x92)\s*\**([A-Z]{1,3}[0-9]+[a-z0-9]*)\b/;
    sub cells { my $l = shift; $l =~ s/\\\|/\//g; $l =~ s/^\s*\|//; $l =~ s/\|\s*$//; return map { my $c = $_; $c =~ s/^\s+|\s+$//g; $c } split(/\|/, $l, -1); }
    sub plain { my $c = lc shift; $c =~ s/[*_`]//g; $c =~ s/^\s+|\s+$//g; return $c; }
    # cut: at most 200 bytes, never ending inside a UTF-8 sequence: a lead
    # byte whose continuation bytes do not all fit is dropped with them.
    sub cut {
      my $s = shift; $s =~ tr/\t/ /; return "(empty)" if $s eq ""; return $s if length($s) <= 200;
      $s = substr($s, 0, 200);
      if ($s =~ /([\xC0-\xFF])([\x80-\xBF]*)\z/) {
        my $need = ord($1) >= 0xF0 ? 3 : ord($1) >= 0xE0 ? 2 : 1;
        substr($s, -(1 + length $2)) = "" if length($2) < $need;
      }
      return $s . "...";
    }
    sub classify {
      my ($tier, $st, $note) = @_;
      my $w = lc $st; $w =~ s/[*_`]//g;
      my $first = ($w =~ /([a-z][a-z-]*)/) ? $1 : "";
      my $head = $w; $head =~ s/(:|;|\.\s|\xE2\x80\x94|\s-\s).*//s;  # the first clause
      my $neg = $w =~ $NEG || $head =~ /\b(not|open|still)\b/;
      return ("fixed", "-") if ($first eq "fixed" || $first eq "resolved") && !$neg;
      my $t = "$st $note";
      my %q; $q{$1} = 1 while $t =~ /\b(Q-[0-9]{3,})\b/g;
      my $qids = join(" ", sort keys %q); $qids = "-" if $qids eq "";
      return ($qids ne "-" ? "qref" : "open", $qids) if $tier eq "red";
      my $ovr = $t =~ /\boverride[- ](log|rows?)\b|\baccepted-immutable\b|\brows? [0-9]+\b/i;
      return ("closed", $qids) if $qids ne "-" || $ovr || $t =~ /\bTODO\b/ || $t =~ /\broadmap\b/i
        || $t =~ /\btrigger(s|ed)?\b/i || $t =~ /\b(revisit|reopen)\s+(if|when|once|after)\b/i;
      return ("open", $qids);
    }
    my @carried;
    while (my $l = <$fh>) {
      $n++; $l =~ s/\r?\n\z//;
      # A fence closes on a line of the same character, at least as long as
      # its opener, with only blanks after it (CommonMark: no info string).
      if ($fence ne "") {
        $fence = "" if $l =~ /^\s{0,3}(`{3,}|~{3,})\s*\z/ && substr($fence, 0, 1) eq substr($1, 0, 1) && length($1) >= index($fence, "\t");
        next;
      }
      if ($l =~ /^\s{0,3}(`{3,}|~{3,})/) { $fence = "$1\t$n"; $hdr = undef; next; }
      if ($l =~ $FCA) { push @fcr, $n; $fct = $l if @fcr == 1; }   # read on: the line is also a heading or prose to the table reader
      if ($l =~ /^(#{1,6})\s/) {
        my $lev = length $1; my $h = lc $l;
        my $t = ($l =~ $RED || $h =~ /must fix/) ? "red" : ($l =~ $AMB || $h =~ /must address/) ? "amber" : undef;
        if (defined $t) { $tier = $t; $tlev = $lev; } elsif (defined $tier && $lev <= $tlev) { $tier = undef; }
        $hdr = undef; next;
      }
      if ($l !~ /^\s*\|/) { $hdr = undef; next; }
      my @c = cells($l);
      if (!defined $hdr) {
        $hdr = scalar @c; $six = -1; $nix = -1; $tix = -1; $nwix = -1;
        for my $i (0 .. $#c) { my $p = plain($c[$i]); $six = $i if $p eq "status"; $nix = $i if $p eq "author note"; $tix = $i if $p eq "tier"; $nwix = $i if $p eq "now"; }
        # A table is read when a heading gives its tier, or its own Tier column does.
        if (!defined $tier && $tix < 0) { $hdr = 0; next; }
        # The Carried forward table of rubric.md (Prior ID, Tier, Now, Reason).
        $carry = ($six < 0 && $tix >= 0 && $nwix >= 0) ? 1 : 0;
        if ($carry) { $six = $nwix; $nix = -1; for my $i (0 .. $#c) { $nix = $i if plain($c[$i]) eq "reason"; } }
        $tables++;
        push @bad, "$n\ta " . ($tix >= 0 ? "Tier" : $tier) . " table has no Status column" if $six < 0;
        next;
      }
      next if !$hdr || $six < 0;
      next if join("", @c) =~ /^[\s:|-]*\z/;          # the separator row
      my $id = plain($c[0]);
      next if $id eq "" || $id =~ /^(\xE2\x80\x94|-|none|n\/a)$/;  # a "\xE2\x80\x94 | None" placeholder row
      if (@c != $hdr) { push @bad, "$n\trow $c[0] has " . scalar(@c) . " cells where its header has $hdr"; next; }
      my $rt = $tier;
      if ($tix >= 0) {
        my $tc = $c[$tix]; my $tp = plain($tc);
        $rt = ($tc =~ $RED || $tp =~ /^(red|must fix)\b/) ? "red" : ($tc =~ $AMB || $tp =~ /^(amber|yellow|must address)\b/) ? "amber" : undef;
        if (!defined $rt) { push @bad, "$n\trow $c[0] has a Tier cell read as no tier" unless $tc =~ $GRN || $tp =~ /^(green|consider)\b/; next; }
      }
      if ($carry) {
        my $now = $c[$six]; $now =~ s/[*_`]//g; $now =~ s/^\s+|\s+$//g;
        if ($now =~ $RID) { push @carried, [$n, $c[0], $now, $rt, $c[$six], $nix >= 0 ? $c[$nix] : ""]; next; }
      }
      my ($cl, $q) = classify($rt, $c[$six], $nix >= 0 ? $c[$nix] : "");
      my $rid = $carry ? "carried:$c[0]" : $c[0];
      my $k = "$rt\t$rid";
      push @order, $k unless exists $rows{$k};
      $rows{$k} = [$rt, $rid, $cl, cut($c[$six]), $q, $c[$six]];
      $byid{$c[0]}{$rt} = $k unless $carry;
    }
    # A carried row whose Now names a row ID of its own tier is reported by
    # that row. Naming a row of the other tier only, it is read on its own,
    # under its own tier (a red so stays open unless a Q-ID it cites is
    # answered); naming no row, it is named.
    for my $cr (@carried) {
      my ($ln, $pid, $now, $rt, $st, $note) = @$cr;
      next if $byid{$now} && $byid{$now}{$rt};
      if (!$byid{$now}) { push @bad, "$ln\tcarried row $pid names $now, which is no red or amber row of this file"; next; }
      my ($cl, $q) = classify($rt, $st, $note);
      my $k = "$rt\tcarried:$pid";
      push @order, $k unless exists $rows{$k};
      $rows{$k} = [$rt, "carried:$pid", $cl, cut($st), $q, $st];
    }
    push @bad, (split /\t/, $fence)[1] . "\ta code fence opened here is never closed, so the lines after it are not read" if $fence ne "";
    for my $k (@order) {
      my $r = $rows{$k}; next if $r->[2] eq "fixed";
      my ($cur, $hops, %seen) = ($r, 0);
      while ($hops++ < 5 && $cur->[5] =~ $SUCC) {
        my $ids = $byid{$1} or last;
        my $t = $r->[0] eq "red" ? $ids->{red} : ($ids->{amber} // $ids->{red});
        last if !defined $t || $seen{$t}++ || $t eq $k;
        $cur = $rows{$t}; last if $cur->[2] ne "open";
      }
      ($r->[2], $r->[4]) = ($cur->[2], $cur->[4]) if $cur != $r;
    }
    print join("\t", "row", @{$rows{$_}}[0 .. 4]), "\n" for @order;
    print "bad\t$_\n" for @bad;
    print "none\n" unless $tables;
    if (@fcr == 1) {
      print "runs\t", ($fct =~ $FCG ? "ok\t$1" : "malformed\t$fcr[0]"), "\n";
    } elsif (@fcr > 1) {
      print "runs\trepeated\t", join(", ", @fcr[0 .. (@fcr > 5 ? 4 : $#fcr)]), (@fcr > 5 ? ", ..." : ""), "\t", scalar(@fcr), "\n";
    }
  ' "$1"
}

# rubric_lines BRIEF BRANCH TIP PATHS STATUSES [BASE]: the advisory "rubric
# BRIEF: ..." lines for check_line, and for the digest's section 6b
# (lib/landings.sh), from committed objects alone. PATHS and STATUSES name the
# caller's arrays of the merge's changed paths and their status letters
# (namerefs). BASE, MAIN_SHA by default, is the commit BRANCH's own commits
# are counted against: a landing already on main passes its first parent (a
# root commit passes itself, so its stale count prints unread). A rubric is a path added or changed directly in
# docs/reviews/ whose name starts "code-review-rubric" or holds
# "-code-review-rubric", ending .md. Of the canonical names
# (code-review-rubric-DATE-SLUG.md) only the newest DATE per SLUG is read, the
# loop's rubric as skills/code-review/SKILL.md finds it. Lines: first one
# "superseded OLD by NEW (not read)" per older file (NEW the file read), then
# per rubric read, in path order:
#   open PATH ID TIER: STATUS   a red or amber row neither fixed nor closed
#   unread PATH[ line N]: WHY   a table, row or file the parser cannot read
#   stale PATH: K fix(...) commits on BRANCH follow its last change in SHA12
#                               (commits on BRANCH, not on BASE, that the last
#                               commit changing PATH does not contain)
#   clean PATH: R red and A amber rows, none open
#   fact-check-runs PATH: RUNS  last for each rubric read that has a red or
#                               amber table: the rubric's "Fact-check runs:"
#                               line, from rubric_parse's runs record. RUNS is
#                               "N, N, ... (the loop's own count, not
#                               checked)", "malformed line N: ...", "repeated
#                               on lines N, M (K lines, where one is
#                               expected)", or, with no runs record, 'missing
#                               (the rubric has no "Fact-check runs:" line)',
#                               which is how a rubric written before the line
#                               existed reads (and one whose only try at the
#                               line is no attempt, as rubric_parse's header
#                               defines one). A fifth form, "unread:
#                               rubric_parse gave a runs record this reader
#                               does not know", names a STATE the reader has
#                               no arm for; the parser prints none today. (A
#                               record kind this reader does not know is
#                               passed over, as it always was; an unknown
#                               STATE of this record is named, since the line
#                               would otherwise read missing.) It changes no
#                               other line here,
#                               and "clean" does not wait on it. A file with
#                               no red or amber table gets no such line: its
#                               unread line stands alone, as before. "No red
#                               or amber table" is rubric_parse's none record,
#                               so a table that has its own Tier column counts
#                               as one whatever its rows hold, green rows
#                               alone included
# or, with no rubric, one "none: WHY" line. A PATH outside pathform's
# characters prints as "?". A failed read is an unread line, never silence.
rubric_lines() {
  local a="$1" br="$2" sha="$3" base="${6:-$MAIN_SHA}" i p b f k d code=0 last nfix out tier id cl st q x ok nred namb fcr notab warm=""
  local -n rl_ps="$4" rl_ss="$5"
  local -A newest=() ndate=() qdone=()
  local files=() rows=() sold=() sslug=()
  for i in "${!rl_ps[@]}"; do
    p="${rl_ps[$i]}"
    [[ "$p" == docs/* ]] || code=$((code + 1))
    [[ "${rl_ss[$i]}" == [AM] && "$p" =~ ^docs/reviews/([^/]*-)?code-review-rubric[^/]*\.md$ ]] || continue
    b="${p##*/}"
    if [[ "$b" =~ ^code-review-rubric-([0-9]{4}-[0-9]{2}-[0-9]{2})-(.+)\.md$ ]]; then
      d="${BASH_REMATCH[1]}"; k="${BASH_REMATCH[2]}"
      if [[ -z "${newest[$k]-}" ]]; then newest[$k]="$p"; ndate[$k]="$d"
      elif [[ "$d" > "${ndate[$k]}" ]]; then sold+=("${newest[$k]}"); sslug+=("$k"); newest[$k]="$p"; ndate[$k]="$d"
      else sold+=("$p"); sslug+=("$k"); fi
    else files+=("$p"); fi
  done
  for k in "${!newest[@]}"; do files+=("${newest[$k]}"); done
  if [[ ${#files[@]} -eq 0 ]]; then
    if [[ ${#rl_ps[@]} -eq 0 ]]; then echo "rubric $a: none: $br changes no path"
    elif [[ "$code" -gt 0 ]]; then echo "rubric $a: none: $br changes $code paths outside docs/ and adds or changes no code-review rubric under docs/reviews/"
    else echo "rubric $a: none: $br changes only docs/, so no rubric is needed"; fi
    return 0
  fi
  x="$(printf '%s\n' "${files[@]}" | LC_ALL=C sort)" || { echo "rubric $a: unread: the rubrics on $br could not be sorted, so none was read"; return 0; }
  mapfile -t files <<< "$x"
  for i in "${!sold[@]}"; do echo "rubric $a: superseded $(showpath "${sold[$i]}") by $(showpath "${newest[${sslug[$i]}]}") (not read)"; done
  for f in "${files[@]}"; do
    p="$(showpath "$f")"
    i=0; fp_blob "$sha" "$f" "$GATE_TMP/rub" || i=$?
    case "$i" in
      0) ;;
      2) echo "rubric $a: unread $p: not a regular file in the tip of $br"; continue ;;
      *) echo "rubric $a: unread $p: could not be read"; continue ;;
    esac
    if ! rubric_parse "$GATE_TMP/rub" > "$GATE_TMP/rubp"; then echo "rubric $a: unread $p: could not be parsed"; continue; fi
    ok=1; nred=0; namb=0; rows=(); notab=""; fcr='missing (the rubric has no "Fact-check runs:" line)'
    while IFS=$'\t' read -r k tier id cl st q; do
      case "$k" in
        row)
          if [[ "$tier" == red ]]; then nred=$((nred + 1)); else namb=$((namb + 1)); fi
          if [[ "$cl" == qref ]]; then
            # Closed only by an entry check_answer reads as answered on main
            # (keep, drop, done, or an answer it cannot read as an option);
            # open, a skip, empty or failed output leaves the row open.
            cl=open
            for x in $q; do
              if [[ -z "${qdone[$x]-}" ]]; then
                # The answers index, built once in this shell so each $(check_answer) reuses it (about 4x
                # per call, measured); || : under build-loop.sh's errexit: a failure leaves no index, and
                # check_answer tries again and prints its own skip, which leaves the row open.
                [[ -n "$warm" ]] || { warm=1; answers_index || :; }
                out="$(check_answer "$x")" || out=""; qdone[$x]=n; out="$(answer_word "$out" "$x")"
                case "$out" in "keep $x"|"drop $x"|"done $x"|"unrecognized $x") qdone[$x]=y ;; esac
              fi
              [[ "${qdone[$x]}" == n ]] || cl=closed
            done
          fi
          [[ "$cl" != open ]] || { ok=""; rows+=("rubric $a: open $p $id $tier: $st"); } ;;
        bad) ok=""; rows+=("rubric $a: unread $p line $tier: $id") ;;
        none) ok=""; notab=1; rows+=("rubric $a: unread $p: no red or amber table (a heading naming 🔴 Must Fix or 🟡 Must Address, or a Tier column)") ;;
        runs)
          # tier, id and cl hold the record's fields after its name: STATE, then its one or two values.
          case "$tier" in
            ok) fcr="$id (the loop's own count, not checked)" ;;
            malformed) fcr="malformed line $id: not \"Fact-check runs: N, N, ...\" (whole numbers from 0 to 99, a comma and one space between them)" ;;
            repeated) fcr="repeated on lines $id ($cl lines, where one is expected)" ;;
            *) fcr="unread: rubric_parse gave a runs record this reader does not know" ;;   # H2: no state the parser prints today
          esac ;;
      esac
    done < "$GATE_TMP/rubp"
    [[ ${#rows[@]} -eq 0 ]] || printf '%s\n' "${rows[@]}"
    if last="$(gate_git rev-list -1 "$sha" "^$base" -- "$f")" && [[ -n "$last" ]] \
      && x="$(gate_git rev-list --no-commit-header --format=%s "$sha" "^$last" "^$base")" \
      && nfix="$(printf '%s\n' "$x" | LC_ALL=C awk '{ if (tolower($0) ~ /^fix[(:!]/) n++ } END { print n + 0 }')"; then
      if [[ "$nfix" -gt 0 ]]; then ok=""; echo "rubric $a: stale $p: $nfix fix(...) commits on $br follow its last change in ${last:0:12}"; fi
    else ok=""; echo "rubric $a: unread $p: its commits on $br could not be listed, so whether fixes follow it is unknown"; fi
    [[ -z "$ok" ]] || echo "rubric $a: clean $p: $nred red and $namb amber rows, none open"
    [[ -n "$notab" ]] || echo "rubric $a: fact-check-runs $p: $fcr"
  done
}
