#!/bin/sh
# Plays every activity in the staged web build, four browsers at a time. Look at the *score pictures in work/b11/web.
cd "$(dirname "$0")/../.." || exit 1
export NODE_PATH='C:\Users\fishf\Documents\Codex\2026-12-24\is-2\work\node_modules'
run(){ n=$1; shift; timeout 330 node work/b11/web_$n.cjs "$@" > "work/b11/web_$n$(echo "$*" | tr -d ' ').log" 2>&1; echo "$n $* exit $?"; grep -v '^$' "work/b11/web_$n$(echo "$*" | tr -d ' ').log" | head -3; }
(run lot fr) &
(run table en bacon; run table fr fish; run table ja bacon; run egg fr; run sau ja) &
(run table en fish; run table fr bacon; run table ja fish; run hash en; run muf ja) &
(run table en bacon drop; run table en fish drop; run fries_one en; run grill fr ten; run grill ja four; run grill en teri) &
wait
