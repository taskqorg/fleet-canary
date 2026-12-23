#!/bin/sh
# Usage: lines-find.sh WORD [DIR]   (default DIR: lines)
# Prints the relative path of each regular file below DIR that contains WORD
# (plain text) as a whole word, sorted by name in byte order. Word characters
# are A-Z a-z 0-9 _ in every locale. An empty WORD, or one with a newline,
# matches nothing. Names are escaped as in lines-list.sh (\\ and \ooo).
# Exit: 0 printed something, 1 nothing to print, 2 error (nothing on stdout).
PATH=/usr/bin:/bin
export PATH
LC_ALL=C
export LC_ALL

fail() { echo "lines-find.sh: $1" >&2; exit 2; }

{ [ "$#" -ge 1 ] && [ "$#" -le 2 ]; } || fail "usage: lines-find.sh WORD [DIR]"
word=$1
dir=${2-lines}
[ -n "$dir" ] || fail "empty directory name"
case $dir in /*) ;; *) dir=./$dir ;; esac
[ -d "$dir" ] || fail "not a directory or does not exist"
unset CDPATH
cd -P "$dir" >/dev/null 2>&1 || fail "cannot enter directory"
nomatch=0
case $word in
  "") nomatch=1 ;;
  *"
"*) nomatch=1 ;;
esac
# Walks the current directory and below by changing into each directory in
# turn, so no path is ever longer than one name. $1 is the path so far.
walk() {
  ls -a . >/dev/null || exit 2
  for f in * .[!.]* ..?*; do
    [ -L "./$f" ] && continue
    [ -e "./$f" ] || continue
    if [ -d "./$f" ]; then
      ( cd -P "./$f" && walk "$1$f/" ) || exit 2
    elif [ -f "./$f" ]; then
      h=$(printf '%s' "$1$f" | od -An -v -tx1 | tr -d ' \n') || exit 2
      if [ "$nomatch" = 1 ]; then
        grep -ac "" < "./$f" > /dev/null; rc=$?
        [ "$rc" -le 1 ] || exit 2
      else
        grep -Faqw -e "$word" < "./$f"; rc=$?
        [ "$rc" -le 1 ] || exit 2
        [ "$rc" -eq 0 ] && printf "%s\n" "$h"
      fi
    fi
  done
  return 0
}

recs=$( walk "" 2>/dev/null ) || fail "cannot read all files"

out=$(printf '%s\n' "$recs" | sort | awk '
function dec(h,  i, n, b, o) {
  o = ""; n = length(h) / 2
  for (i = 0; i < n; i++) {
    b = (index(D, substr(h, 2 * i + 1, 1)) - 1) * 16 + index(D, substr(h, 2 * i + 2, 1)) - 1
    if (b == 92) o = o "\\\\"
    else if (b >= 32 && b <= 126) o = o sprintf("%c", b)
    else o = o sprintf("\\%03o", b)
  }
  return o
}
BEGIN { D = "0123456789abcdef" }
{ print dec($1) }') || fail "cannot format output"

[ -n "$out" ] || exit 1
printf '%s\n' "$out"
exit 0
