#!/bin/sh
# Usage: lines-find.sh WORD [DIR]   (default DIR: lines)
# Prints the relative path of each regular file below DIR that contains WORD
# (plain text) as a whole word, sorted by name in byte order. Word characters
# are A-Z a-z 0-9 _ in every locale. An empty WORD, or one with a newline,
# matches nothing. Names are escaped as in lines-list.sh (\\ and \ooo).
# Exit: 0 printed something, 1 nothing to print, 2 error (nothing on stdout).
LC_ALL=C
export LC_ALL

fail() { echo "lines-find.sh: $1" >&2; exit 2; }

{ [ "$#" -ge 1 ] && [ "$#" -le 2 ]; } || fail "usage: lines-find.sh WORD [DIR]"
word=$1
dir=${2-lines}
case $dir in -*) dir=./$dir ;; esac
[ -d "$dir" ] || fail "not a directory or does not exist"
cd "$dir" 2>/dev/null || fail "cannot enter directory"

nomatch=0
case $word in
  "") nomatch=1 ;;
  *"
"*) nomatch=1 ;;
esac

raw=$(find . -type f -exec sh -c '
  nm=$1; w=$2; shift 2
  for p; do
    if [ "$nm" = 1 ]; then
      ( : < "$p" ) 2>/dev/null || exit 2
      continue
    fi
    grep -Faqw -e "$w" < "$p"
    rc=$?
    [ "$rc" -le 1 ] || exit 2
    [ "$rc" -eq 0 ] || continue
    printf "%s\n" "$(printf "%s" "${p#./}" | od -An -v -tx1 | tr -d " \n")"
  done' sh "$nomatch" "$word" {} + 2>/dev/null) || fail "cannot read all files"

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
NF == 1 { print dec($1) }') || fail "cannot format output"

[ -n "$out" ] || exit 1
printf '%s\n' "$out"
exit 0
