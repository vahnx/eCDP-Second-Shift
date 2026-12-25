#!/bin/sh
# q.sh port: pre + lib + stdin
(cat work/b3/hs.js work/b6/lib.js work/b6/steps.js; cat; echo; echo 'return log') | timeout ${2:-75} sh work/b3/run.sh $1
