#!/bin/sh
# Extract URLs from tmux pane, select with fzf, open in browser.
# Handles URLs that wrap across terminal lines.
# Trailing sentence punctuation (".", ",", ")." ...) is stripped, but closing
# brackets that pair with an opening one inside the URL are kept, so
# https://en.wikipedia.org/wiki/Foo_(bar) survives intact.
#
# Besides URLs it also suggests:
#   CYM-1525  -> https://linear.app/cymo/issue/CYM-1525
#   #1746     -> PR 1746 of the pane's repo (gh pr view 1746 --web, falling
#                back to gh browse for issues)
#   kp#12     -> PR 12 of the repository komrade knows as kp: the codes
#                the komrade daemon writes on startup to
#                $XDG_STATE_HOME/komrade/repo-codes, one "code<TAB>url" per
#                line, from the projects in its config that have a repo

# gh needs to run inside the repo the pane is in.
pane_dir=$(tmux display-message -p '#{pane_current_path}')
export REPO_CODES="${XDG_STATE_HOME:-$HOME/.local/state}/komrade/repo-codes"

tmux capture-pane -J -p \
  | perl -ne '
      BEGIN {
        # Codes come longest first, so kannika-platform# is not read as kannika.
        if (open my $f, "<", $ENV{REPO_CODES}) {
          while (<$f>) {
            next if /^#/;
            chomp;
            my ($code, $url) = split /\t/;
            next unless $code && $url;
            $repo{lc $code} = $url;
            push @codes, quotemeta $code;
          }
        }
        $codes = join "|", @codes;
      }
      while (m{https?://[^\s<>"\x27`]+}g) {
        my $u = $&;
        1 while $u =~ s/[.,;:!?*]+$//
          || ($u =~ /\)$/ && ($u =~ tr/(//) < ($u =~ tr/)//) && $u =~ s/\)$//)
          || ($u =~ /\]$/ && ($u =~ tr/[//) < ($u =~ tr/]//) && $u =~ s/\]$//)
          || ($u =~ /\}$/ && ($u =~ tr/{//) < ($u =~ tr/}//) && $u =~ s/\}$//);
        print "$u\n" unless $seen{$u}++;
      }
      # Drop URLs so their fragments/paths are not matched again below.
      s{https?://[^\s<>"\x27`]+}{ }g;
      # Linear issue keys, also inside branch names like tom/cym-1525-foo.
      while (/(?<![[:alnum:]])(cym-\d+)(?!\d)/gi) {
        my $u = "https://linear.app/cymo/issue/" . uc $1;
        print "$u\n" unless $seen{$u}++;
      }
      # Repo-prefixed PR refs like kp#123, by their repository URL.
      if ($codes) {
        while (/(?<![\w\/-])($codes)#(\d{1,5})(?![\w])/gi) {
          my $u = $repo{lc $1} . "#$2";
          print "$u\n" unless $seen{$u}++;
        }
      }
      # GitHub PR refs; at most 5 digits so hex colours like #000000 are skipped.
      while (/(?<![\w&#\/])#(\d{1,5})(?![\w])/g) {
        my $u = "#$1";
        print "$u\n" unless $seen{$u}++;
      }' \
  | fzf-tmux -d20 --multi --bind alt-a:select-all,alt-d:deselect-all \
  | while IFS= read -r sel; do
      case $sel in
        https://github.com/*\#*)
          repo=${sel%%#*} repo=${repo#https://} n=${sel##*#}
          gh pr view "$n" -R "$repo" --web >/dev/null 2>&1 || gh browse "$n" -R "$repo"
          ;;
        \#*)
          n=${sel#\#}
          (cd "$pane_dir" && { gh pr view "$n" --web >/dev/null 2>&1 || gh browse "$n"; })
          ;;
        *) open "$sel" ;;
      esac
    done
