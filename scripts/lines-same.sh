#!/bin/sh
# Usage: lines-same.sh [DIR]   (default DIR: lines)
# Prints each group of regular files below DIR with the same content (same
# SHA-256): one relative path per line, groups separated by one blank line,
# files without a twin not printed. Names are sorted in byte order, groups by
# their first name. Names are escaped as in lines-list.sh (\\ and \ooo).
# Exit: 0 printed something, 1 nothing to print, 2 error (nothing on stdout).
LC_ALL=C
export LC_ALL

fail() { echo "lines-same.sh: $1" >&2; exit 2; }

[ "$#" -le 1 ] || fail "usage: lines-same.sh [DIR]"
dir=${1-lines}
case $dir in -*) dir=./$dir ;; esac
[ -d "$dir" ] || fail "not a directory or does not exist"
cd "$dir" 2>/dev/null || fail "cannot enter directory"

raw=$(find . -type f -exec sh -c '
  for p; do
    s=$(sha256sum < "$p") || exit 2
    h=$(printf "%s" "${p#./}" | od -An -v -tx1 | tr -d " \n")
    printf "%s %s\n" "$h" "${s%% *}"
  done' sh {} + 2>/dev/null) || fail "cannot read all files"

out=$(printf '%s\n' "$raw" | sort | awk '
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
