#!/bin/sh
# q.sh port seconds: helpers + stdin into the reference on that port. See HANDOFF.md, Build 13.
cd "$(dirname "$0")/../.." || exit 1
(cat work/b3/hs.js work/b6/lib.js work/b10/lib.js work/b13/act.js; cat; echo; echo 'return log') | timeout ${2:-110} sh work/b3/run.sh ${1:-8791}
