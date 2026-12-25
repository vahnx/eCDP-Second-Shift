#!/bin/sh
# q.sh port seconds: pre + libs + stdin. Captures go to work/b9/cap.
(cat work/b3/hs.js work/b6/lib.js work/b9/lib.js work/b9/steps.js; cat; echo; echo 'return log') | timeout ${2:-110} sh work/b3/run.sh ${1:-8791}
