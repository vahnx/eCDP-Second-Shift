#!/bin/sh
# q.sh port seconds: pre + libs + stdin
(cat work/b3/hs.js work/b6/lib.js work/b8/lib.js work/b8/steps.js; cat; echo; echo 'return log') | timeout ${2:-75} sh work/b3/run.sh ${1:-8791}
