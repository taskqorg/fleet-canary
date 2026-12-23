#!/bin/sh
# Usage: lines-same.sh [DIR]   (default DIR: lines)
# Prints each group of regular files below DIR with the same content (same
# SHA-256): one relative path per line, groups separated by one blank line,
# files without a twin not printed. Names are sorted in byte order, groups by
# their first name. Names are escaped as in lines-list.sh (\\ and \ooo).
# Exit: 0 printed something, 1 nothing to print, 2 error (nothing on stdout).
PATH=/usr/bin:/bin
export PATH
LC_ALL=C
export LC_ALL

fail() { echo "lines-same.sh: $1" >&2; exit 2; }

[ "$#" -le 1 ] || fail "usage: lines-same.sh [DIR]"
dir=${1-lines}
[ -n "$dir" ] || fail "empty directory name"
case $dir in /*) ;; *) dir=./$dir ;; esac
[ -d "$dir" ] || fail "not a directory or does not exist"
unset CDPATH
cd -P "$dir" >/dev/null 2>&1 || fail "cannot enter directory"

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
      s=$(sha256sum < "./$f") || exit 2
      printf "%s %s\n" "$h" "${s%% *}"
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
NF == 2 {
  s = $2
  if (!(s in cnt)) order[++g] = s
  cnt[s]++
  list[s] = list[s] (cnt[s] > 1 ? "\n" : "") dec($1)
}
END {
  first = 1
  for (i = 1; i <= g; i++) {
    s = order[i]
    if (cnt[s] > 1) { if (!first) print ""; first = 0; print list[s] }
  }
}') || fail "cannot format output"

[ -n "$out" ] || exit 1
printf '%s\n' "$out"
exit 0
