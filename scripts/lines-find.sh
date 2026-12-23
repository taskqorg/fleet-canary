LC_ALL=C
export LC_ALL

fail() { echo "lines-find.sh: $1" >&2; exit 2; }

{ [ "$#" -ge 1 ] && [ "$#" -le 2 ]; } || fail "usage: lines-find.sh WORD [DIR]"
word=$1
shift
dir=${1-lines}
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

# Reads "name NUL record LF" entries as hex bytes; prints "<hex name> <record>".
# Exits 2 when an entry reports an error or the closing "OK" entry is missing.
stream() {
  od -An -v -tx1 | awk '
  function hv(t) { return (index(D, substr(t, 1, 1)) - 1) * 16 + index(D, substr(t, 2, 1)) - 1 }
  BEGIN { D = "0123456789abcdef"; st = 0 }
  { for (i = 1; i <= NF; i++) {
      t = $i
      if (st == 0) { if (t == "00") { st = 1; rec = "" } else nm = nm t }
      else if (t == "0a") {
        if (nm == "") { if (rec == "OK") ok = 1; else bad = 1 }
        else if (rec == "E") bad = 1
        else print nm, rec
        nm = ""; st = 0
      } else rec = rec sprintf("%c", hv(t))
  } }
  END { if (bad || !ok) exit 2 }'
}

recs=$( ( find . -type f -printf '%P\0' -execdir sh -c '
    if [ "$1" = 1 ]; then
      grep -ac "" < "$3" > /dev/null; rc=$?
      if [ "$rc" -le 1 ]; then echo N; else echo E; fi
    else
      grep -Faqw -e "$2" < "$3"; rc=$?
      case $rc in 0) echo Y ;; 1) echo N ;; *) echo E ;; esac
    fi' sh "$nomatch" "$word" {} \; 2>/dev/null && printf '\0OK\n' 
  ) | stream) || fail "cannot read all files"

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
$2 == "Y" { print dec($1) }') || fail "cannot format output"

[ -n "$out" ] || exit 1
printf '%s\n' "$out"
exit 0
