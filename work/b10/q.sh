#!/bin/sh
# q.sh port seconds: pre + libs + stdin. Captures go to work/b10/cap.
(cat work/b3/hs.js work/b6/lib.js work/b10/lib.js work/b10/steps.js work/b10/grill.js; cat; echo; echo 'return log') | timeout ${2:-110} sh work/b3/run.sh ${1:-8791}
