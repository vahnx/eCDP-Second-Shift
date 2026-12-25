#!/bin/sh
# Plays every activity in the staged web build, four browsers at a time. Look at the *score pictures in work/b12/web.
# web_all.sh [pattern]: only the runs whose line matches the pattern.
cd "$(dirname "$0")/../.." || exit 1
export NODE_PATH='C:\Users\fishf\Documents\Codex\2026-12-24\is-2\work\node_modules'
mkdir -p work/b12/web
grep -E "${1:-.}" <<'L' | xargs -P 4 -I{} sh -c 'set -- {}; n=$1; shift; f="work/b12/web_$n$(echo "$*" | tr -d " ").log"; timeout 330 node work/b12/web_$n.cjs "$@" > $f 2>&1; echo "$n $* exit $?"; grep -v "^$" $f | head -3'
lot fr
table en cheese
table fr cheese
table ja cheese
table en big
table fr big
table ja big
table en mcteri
table fr mcteri
table ja mcteri
table en filet
table fr filet
table ja filet
table en cheese drop
table en big drop
table en mcteri drop
table en filet drop
table en bacon drop
table en fish drop
table en bacon
table fr bacon
table ja bacon
table en fish
table fr fish
table ja fish
egg fr
sau ja
hash en
muf ja
fries_one en
grill fr ten
grill ja four
grill en teri
L
