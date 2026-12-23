#!/usr/bin/env bash
# Usage: scripts/check-lines.sh [DIR]
# Checks every regular file directly in DIR (default: lines/ of the repository
# that holds this script). A correct file holds exactly one non-blank line,
# ends with a newline and does not contain RED as a whole word.
# Prints "<file name>: <problem>" per problem. Exit: 0 ok, 1 problems found,
# 2 the check could not be done. Writes no file.

if [ "$#" -gt 1 ]; then
  echo "check-lines.sh: too many arguments (usage: check-lines.sh [DIR])" >&2
  exit 2
fi

if [ "$#" -eq 1 ]; then
  dir=$1
else
  src=${BASH_SOURCE[0]}
  while [ -L "$src" ]; do
    link=$(readlink "$src")
    case $link in
      /*) src=$link ;;
      *) src=$(dirname "$src")/$link ;;
    esac
  done
  here=$(cd "$(dirname "$src")" && pwd) || { echo "check-lines.sh: cannot locate the script" >&2; exit 2; }
  dir=$here/../lines
fi

if [ ! -e "$dir" ]; then
  echo "check-lines.sh: $dir: does not exist" >&2
  exit 2
fi
if [ ! -d "$dir" ]; then
  echo "check-lines.sh: $dir: not a directory" >&2
  exit 2
fi
if [ ! -r "$dir" ] || [ ! -x "$dir" ]; then
  echo "check-lines.sh: $dir: cannot be listed" >&2
  exit 2
fi

# Prefix keeps names like "-x" from being read as options by the tools below.
case $dir in
  -*) dir=./$dir ;;
esac
dir=${dir%/}
[ -n "$dir" ] || dir=/

tab=$(printf '\t')
status=0

# Names are sorted in byte order; a name cannot contain a newline.
while IFS= read -r name; do
  path=$dir/$name
  if ! { : < "$path"; } 2>/dev/null; then
    echo "$name: not readable"
    status=1
    continue
  fi
  if [ ! -s "$path" ]; then
    echo "$name: empty"
    status=1
    continue
  fi
  last=$(tail -c 1 < "$path" | od -An -tx1 | tr -d ' ')
  newlines=$(wc -l < "$path" | tr -d ' ')
  lines=$newlines
  [ "$last" = "0a" ] || lines=$((lines + 1))
  if grep -aq "^[ $tab]*\$" < "$path"; then
    echo "$name: blank line"
    status=1
  fi
  if [ "$lines" -gt 1 ]; then
    echo "$name: more than one line"
    status=1
  fi
  if [ "$last" != "0a" ]; then
    echo "$name: no newline at the end"
    status=1
  fi
  if grep -aqw RED < "$path"; then
    echo "$name: contains RED"
    status=1
  fi
done < <(
  for f in "$dir"/* "$dir"/.[!.]* "$dir"/..?*; do
    if [ -f "$f" ] && [ ! -L "$f" ]; then
      n=${f#"$dir"/}
      [ "$n" = ".gitkeep" ] || printf '%s\n' "$n"
    fi
  done | LC_ALL=C sort
)

exit "$status"
