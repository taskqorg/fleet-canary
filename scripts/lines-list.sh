#!/bin/sh
# Usage: lines-list.sh [DIR]   (default DIR: lines)
# Prints each regular file below DIR as "<relative path><TAB><number of lines>",
# sorted by name in byte order. In a name a backslash is written \\ and every
# byte outside 0x20..0x7e as \ooo (octal), so a name is one line and unique.
# Exit: 0 printed something, 1 nothing to print, 2 error (nothing on stdout).
LC_ALL=C
export LC_ALL

fail() { echo "lines-list.sh: $1" >&2; exit 2; }

[ "$#" -le 1 ] || fail "usage: lines-list.sh [DIR]"
dir=${1-lines}
case $dir in -*) dir=./$dir ;; esac
[ -d "$dir" ] || fail "not a directory or does not exist"
cd "$dir" 2>/dev/null || fail "cannot enter directory"

raw=$(find . -type f -exec sh -c '
  for p; do
    n=$(grep -ac "" < "$p")
    rc=$?
    [ "$rc" -le 1 ] || exit 2
    h=$(printf "%s" "${p#./}" | od -An -v -tx1 | tr -d " \n")
    printf "%s %s\n" "$h" "$n"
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
NF == 2 { printf "%s\t%s\n", dec($1), $2 }') || fail "cannot format output"

[ -n "$out" ] || exit 1
printf '%s\n' "$out"
exit 0
